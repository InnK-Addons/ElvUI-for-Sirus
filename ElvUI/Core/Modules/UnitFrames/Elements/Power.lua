local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")
local ElvUF = E.oUF

local random = random
local max = math.max

local CreateFrame = CreateFrame
local GetSpellInfo = GetSpellInfo
local UnitCastingInfo = UnitCastingInfo
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local UnitPowerType = UnitPowerType

local POWER_PREDICTION_MULTIPLIER = 0.8

function UF:Construct_PowerBar(frame, bg, text, textPos)
	local power = CreateFrame("StatusBar", nil, frame)
	UF.statusbars[power] = true

	power.RaisedElementParent = CreateFrame("Frame", nil, power)
	power.RaisedElementParent:OffsetFrameLevel(100, power)
	power.RaisedElementParent:SetAllPoints()

	power.PostUpdate = self.PostUpdatePower
	power.PostUpdateColor = self.PostUpdatePowerColor

	if bg then
		power.BG = power:CreateTexture(nil, "BORDER")
		power.BG:SetAllPoints()
		power.BG:SetTexture(E.media.blankTex)
	end

	if text then
		power.value = frame.RaisedElementParent:CreateFontString(nil, "OVERLAY")
		UF:Configure_FontString(power.value)

		local x = -2
		if textPos == "LEFT" then
			x = 2
		end

		power.value:Point(textPos, frame.Health, textPos, x, 0)

		power.value.frequentUpdates = true
	end

	power.colorDisconnected = false
	power.colorTapping = false
	power:CreateBackdrop("Default", nil, nil, self.thinBorders, true)

	local clipFrame = CreateFrame('Frame', nil, power)
	clipFrame:SetAllPoints()
	clipFrame:EnableMouse(false)
	clipFrame.__frame = frame
	power.ClipFrame = clipFrame

	return power
end

function UF:Configure_Power(frame)
	if not frame.VARIABLES_SET then return end
	local db = frame.db
	local power = frame.Power
	power.origParent = frame

	if frame.USE_POWERBAR then
		if not frame:IsElementEnabled("Power") then
			frame:EnableElement("Power")
			power:Show()
		end

		E:SetSmoothing(power, self.db.smoothbars)

		--Text
		local attachPoint = self:GetObjectAnchorPoint(frame, db.power.attachTextTo)
		power.value:ClearAllPoints()
		power.value:Point(db.power.position, attachPoint, db.power.position, db.power.xOffset, db.power.yOffset)
		frame:Tag(power.value, db.power.text_format)

		if db.power.attachTextTo == "Power" then
			power.value:SetParent(power.RaisedElementParent)
		else
			power.value:SetParent(frame.RaisedElementParent)
		end

		--Colors
		power.colorClass = nil
		power.colorReaction = nil
		power.colorPower = nil

		if self.db.colors.powerclass then
			power.colorClass = true
			power.colorReaction = true
		else
			power.colorPower = true
		end

		--Fix height in case it is lower than the theme allows
		local heightChanged = false
		if (not self.thinBorders and not E.PixelMode) and frame.POWERBAR_HEIGHT < 7 then --A height of 7 means 6px for borders and just 1px for the actual power statusbar
			frame.POWERBAR_HEIGHT = 7
			if db.power then db.power.height = 7 end
			heightChanged = true
		elseif (self.thinBorders or E.PixelMode) and frame.POWERBAR_HEIGHT < 3 then --A height of 3 means 2px for borders and just 1px for the actual power statusbar
			frame.POWERBAR_HEIGHT = 3
			if db.power then db.power.height = 3 end
			heightChanged = true
		end
		if heightChanged then
			--Update health size
			frame.BOTTOM_OFFSET = UF:GetHealthBottomOffset(frame)
			UF:Configure_HealthBar(frame)
		end

		--Position
		power:ClearAllPoints()
		if frame.POWERBAR_DETACHED then
			power:Width(frame.POWERBAR_WIDTH - ((frame.BORDER + frame.SPACING)*2))
			power:Height(frame.POWERBAR_HEIGHT - ((frame.BORDER + frame.SPACING)*2))
			if not power.Holder or (power.Holder and not power.Holder.mover) then
				power.Holder = CreateFrame("Frame", nil, power)
				power.Holder:Size(frame.POWERBAR_WIDTH, frame.POWERBAR_HEIGHT)
				power.Holder:Point("BOTTOM", frame, "BOTTOM", 0, -20)
				power:ClearAllPoints()
				power:Point("BOTTOMLEFT", power.Holder, "BOTTOMLEFT", frame.BORDER+frame.SPACING, frame.BORDER+frame.SPACING)
				--Currently only Player and Target can detach power bars, so doing it this way is okay for now
				if frame.unitframeType and frame.unitframeType == "player" then
					E:CreateMover(power.Holder, "PlayerPowerBarMover", L["Player Powerbar"], nil, nil, nil, "ALL,SOLO", nil, "unitframe,player,power")
				elseif frame.unitframeType and frame.unitframeType == "target" then
					E:CreateMover(power.Holder, "TargetPowerBarMover", L["Target Powerbar"], nil, nil, nil, "ALL,SOLO", nil, "unitframe,target,power")
				end
			else
				power.Holder:Size(frame.POWERBAR_WIDTH, frame.POWERBAR_HEIGHT)
				power:ClearAllPoints()
				power:Point("BOTTOMLEFT", power.Holder, "BOTTOMLEFT", frame.BORDER+frame.SPACING, frame.BORDER+frame.SPACING)
				power.Holder.mover:SetScale(1)
				power.Holder.mover:SetAlpha(1)
			end

			power:SetFrameLevel(50) --RaisedElementParent uses 100, we want lower value to allow certain icons and texts to appear above power
		elseif frame.USE_POWERBAR_OFFSET then
			if frame.ORIENTATION == "LEFT" then
				power:Point("TOPRIGHT", frame.Health, "TOPRIGHT", frame.POWERBAR_OFFSET + (frame.HAPPINESS_WIDTH or 0), -frame.POWERBAR_OFFSET)
				power:Point("BOTTOMLEFT", frame.Health, "BOTTOMLEFT", frame.POWERBAR_OFFSET, -frame.POWERBAR_OFFSET)
			elseif frame.ORIENTATION == "MIDDLE" then
				power:Point("TOPLEFT", frame, "TOPLEFT", frame.BORDER + frame.SPACING, -frame.POWERBAR_OFFSET - frame.CLASSBAR_YOFFSET)
				power:Point("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -frame.BORDER - frame.SPACING, frame.BORDER)
			else
				power:Point("TOPLEFT", frame.Health, "TOPLEFT", -frame.POWERBAR_OFFSET - (frame.HAPPINESS_WIDTH or 0), -frame.POWERBAR_OFFSET)
				power:Point("BOTTOMRIGHT", frame.Health, "BOTTOMRIGHT", -frame.POWERBAR_OFFSET, -frame.POWERBAR_OFFSET)
			end
			power:OffsetFrameLevel(-5, frame.Health) --Health uses 10
		elseif frame.USE_INSET_POWERBAR then
			power:Height(frame.POWERBAR_HEIGHT - (frame.BORDER + frame.SPACING) * 2)
			power:Point("BOTTOMLEFT", frame.Health, "BOTTOMLEFT", frame.BORDER + frame.BORDER * 2, frame.BORDER + frame.BORDER * 2)
			power:Point("BOTTOMRIGHT", frame.Health, "BOTTOMRIGHT", -(frame.BORDER + frame.BORDER * 2), frame.BORDER + frame.BORDER * 2)
			power:SetFrameLevel(50)
		elseif frame.USE_MINI_POWERBAR then
			power:Height(frame.POWERBAR_HEIGHT - (frame.BORDER + frame.SPACING) * 2)

			local yOffset = (frame.POWERBAR_HEIGHT - frame.BORDER) / 2 + E:Scale(frame.INFO_PANEL_HEIGHT)
			if frame.ORIENTATION == "LEFT" then
				power:Width(frame.POWERBAR_WIDTH - frame.BORDER * 2)
				power:Point("RIGHT", frame, "BOTTOMRIGHT", -(frame.BORDER * 2 + 4) - (frame.HAPPINESS_WIDTH or 0), yOffset)
			elseif frame.ORIENTATION == "RIGHT" then
				power:Width(frame.POWERBAR_WIDTH - frame.BORDER*2)
				power:Point("LEFT", frame, "BOTTOMLEFT", frame.BORDER * 2 + 4 + (frame.HAPPINESS_WIDTH or 0), yOffset)
			else
				power:Point("LEFT", frame, "BOTTOMLEFT", frame.BORDER * 2 + 4, yOffset)
				power:Point("RIGHT", frame, "BOTTOMRIGHT", -(frame.BORDER * 2 + 4) - (frame.HAPPINESS_WIDTH or 0), yOffset)
			end

			power:SetFrameLevel(50)
		else
			power:Point("TOPRIGHT", frame.Health.backdrop, "BOTTOMRIGHT", -frame.BORDER, -frame.SPACING * 3)
			power:Point("TOPLEFT", frame.Health.backdrop, "BOTTOMLEFT", frame.BORDER, -frame.SPACING * 3)
			power:Height(frame.POWERBAR_HEIGHT - (frame.BORDER + frame.SPACING) * 2)

			power:OffsetFrameLevel(-5, frame.Health)
		end

		--Hide mover until we detach again
		if not frame.POWERBAR_DETACHED then
			if power.Holder and power.Holder.mover then
				power.Holder.mover:SetScale(0.0001)
				power.Holder.mover:SetAlpha(0)
			end
		end

		if db.power.strataAndLevel and db.power.strataAndLevel.useCustomStrata then
			power:SetFrameStrata(db.power.strataAndLevel.frameStrata)
		else
			power:SetFrameStrata("LOW")
		end
		if db.power.strataAndLevel and db.power.strataAndLevel.useCustomLevel then
			power:SetFrameLevel(db.power.strataAndLevel.frameLevel)
			power.backdrop:OffsetFrameLevel(-1, power)
		end

		if frame.POWERBAR_DETACHED and db.power.parent == "UIPARENT" then
			power:SetParent(E.UIParent)
		else
			power:SetParent(frame)
		end
	elseif frame:IsElementEnabled("Power") then
		frame:DisableElement("Power")
		power:Hide()
		frame:Untag(power.value)

		if frame.__mousetags then
			frame.__mousetags[power.value] = nil
		end

		power.value:SetAlpha(1)
		power.value:SetText("")
	end

	power.custom_backdrop = UF.db.colors.custompowerbackdrop and UF.db.colors.power_backdrop

	--Transparency Settings
	UF:ToggleTransparentStatusBar(UF.db.colors.transparentPower, power, power.BG, nil, UF.db.colors.invertPower)

	if frame.PowerPrediction then
		frame.PowerPrediction.bar:SetFrameLevel(power:GetFrameLevel() + 1)
	end
end

function UF:Construct_PowerPrediction(frame)
	local bar = CreateFrame("StatusBar", nil, frame.Power)
	bar:SetStatusBarTexture(E.media.blankTex)
	bar:SetMinMaxValues(0, 1)
	bar:SetValue(1)
	bar:Hide()

	return {
		bar = bar
	}
end

local function PowerPrediction_Clear(frame)
	local prediction = frame.PowerPrediction
	if not prediction then return end

	prediction.cost = nil
	prediction.powerType = nil
	prediction.bar:Hide()
end

local function PowerPrediction_UpdateColor(frame, r, g, b)
	local prediction = frame.PowerPrediction
	if not prediction then return end

	local bar = prediction.bar
	if prediction.usePowerColor then
		r = r or prediction.powerColorR
		g = g or prediction.powerColorG
		b = b or prediction.powerColorB
		if r and g and b then
			bar:SetStatusBarColor(r * POWER_PREDICTION_MULTIPLIER, g * POWER_PREDICTION_MULTIPLIER, b * POWER_PREDICTION_MULTIPLIER)
		end
	else
		local c = prediction.color
		if c then
			bar:SetStatusBarColor(c.r, c.g, c.b)
		end
	end
end

local function PowerPrediction_Start(frame, event, unit, spell, rank)
	local prediction = frame.PowerPrediction
	if not prediction or not prediction.enabled then return end

	if not spell then
		spell, rank = UnitCastingInfo(unit)
	end

	local powerCost, powerType
	if spell then
		if rank and rank ~= "" then
			_, _, _, powerCost, _, powerType = GetSpellInfo(spell, rank)
		else
			_, _, _, powerCost, _, powerType = GetSpellInfo(spell)
		end
	end

	-- 3.3.5a has no spell ID in cast events and no GetSpellPowerCost, so the cost comes from GetSpellInfo.
	if not powerCost or powerCost <= 0 or not powerType or powerType ~= UnitPowerType(unit) then
		PowerPrediction_Clear(frame)
		return
	end

	prediction.cost = powerCost
	prediction.powerType = powerType
	UF:Update_PowerPrediction(frame, unit)
end

function UF:Configure_PowerPrediction(frame)
	local prediction = frame.PowerPrediction
	if not prediction then return end

	local db = frame.db and frame.db.power
	if db then
		prediction.usePowerColor = db.powerPredictionUsePowerColor ~= false
		prediction.color = db.powerPredictionColor
	end

	if db and db.enable and db.powerPrediction then
		if not prediction.enabled then
			prediction.enabled = true

			frame:RegisterEvent("UNIT_SPELLCAST_START", PowerPrediction_Start)
			frame:RegisterEvent("UNIT_SPELLCAST_STOP", PowerPrediction_Clear)
			frame:RegisterEvent("UNIT_SPELLCAST_FAILED", PowerPrediction_Clear)
			frame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED", PowerPrediction_Clear)
			frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", PowerPrediction_Clear)
			frame:RegisterEvent("UNIT_DISPLAYPOWER", PowerPrediction_Clear)
		end

		PowerPrediction_UpdateColor(frame)
		UF:Update_PowerPrediction(frame)
	else
		if prediction.enabled then
			prediction.enabled = nil

			frame:UnregisterEvent("UNIT_SPELLCAST_START", PowerPrediction_Start)
			frame:UnregisterEvent("UNIT_SPELLCAST_STOP", PowerPrediction_Clear)
			frame:UnregisterEvent("UNIT_SPELLCAST_FAILED", PowerPrediction_Clear)
			frame:UnregisterEvent("UNIT_SPELLCAST_INTERRUPTED", PowerPrediction_Clear)
			frame:UnregisterEvent("UNIT_SPELLCAST_SUCCEEDED", PowerPrediction_Clear)
			frame:UnregisterEvent("UNIT_DISPLAYPOWER", PowerPrediction_Clear)
		end

		prediction.cost = nil
		prediction.powerType = nil
		prediction.bar:Hide()
	end
end

function UF:Update_PowerPrediction(frame, unit)
	local prediction = frame.PowerPrediction
	if not prediction then return end

	local bar, power = prediction.bar, frame.Power
	local cost = prediction.cost
	if not cost or not power:IsShown() then
		bar:Hide()
		return
	end

	unit = unit or frame.unit or "player"

	local powerType = UnitPowerType(unit)
	if powerType ~= prediction.powerType then
		bar:Hide()
		return
	end

	local current = UnitPower(unit, powerType)
	local maxPower = UnitPowerMax(unit, powerType)
	local width = power:GetWidth()
	if not current or not maxPower or maxPower <= 0 or current <= 0 or not width or width <= 0 then
		bar:Hide()
		return
	end

	-- The spent part cannot be larger than the power that is currently shown.
	local amount = cost < current and cost or current
	local barWidth = (amount / maxPower) * width
	if barWidth <= 0 then
		bar:Hide()
		return
	end

	local texture = power:GetStatusBarTexture()
	bar:ClearAllPoints()
	bar:SetPoint("TOP", power, "TOP")
	bar:SetPoint("BOTTOM", power, "BOTTOM")
	if texture then
		bar:SetPoint("RIGHT", texture, "RIGHT")
	else
		bar:SetPoint("RIGHT", power, "LEFT", (current / maxPower) * width, 0)
	end

	bar:SetWidth(max(barWidth, 0.001))
	bar:SetMinMaxValues(0, 1)
	bar:SetValue(1)
	PowerPrediction_UpdateColor(frame)
	bar:Show()
end

local tokens = {[0] = "MANA", "RAGE", "FOCUS", "ENERGY", "RUNIC_POWER"}
function UF:PostUpdatePowerColor(unit, r, g, b)
	local parent = self.origParent or self:GetParent()
	local prediction = parent.PowerPrediction

	if parent.isForced then
		local color = ElvUF.colors.power[tokens[random(0, 4)]]
		self:SetValue(random(1, self.max))

		if not self.colorClass then
			self:SetStatusBarColor(color[1], color[2], color[3])

			if prediction then
				r, g, b = color[1], color[2], color[3]
			end
		end
	end

	if prediction then
		if r and g and b then
			prediction.powerColorR, prediction.powerColorG, prediction.powerColorB = r, g, b
		end
		PowerPrediction_UpdateColor(parent, r, g, b)
	end
end

function UF:PostUpdatePower(unit)
	local parent = self.origParent or self:GetParent()
	if parent.isForced then
		self:SetValue(random(1, self.max))
	end

	if parent.db and parent.db.power and parent.db.power.hideonnpc then
		UF:PostNamePosition(parent, unit)
	end

	--Force update to AdditionalPower in order to reposition text if necessary
	if parent:IsElementEnabled("AdditionalPower") then
		E:Delay(0.01, parent.UpdateElement, parent, "AdditionalPower") --Delay it slightly so Power text has a chance to clear itself first
	end

	if parent.PowerPrediction and parent.PowerPrediction.cost then
		UF:Update_PowerPrediction(parent, unit)
	end
end
