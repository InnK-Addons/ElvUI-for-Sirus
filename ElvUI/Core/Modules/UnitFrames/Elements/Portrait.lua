local E, L, V, P, G = unpack(ElvUI)
local UF = E:GetModule("UnitFrames")

--Lua functions
--WoW API / Variables
local CreateFrame = CreateFrame

function UF:Construct_Portrait(frame, type)
	local portrait

	if type == "texture" then
		local backdrop = CreateFrame("Frame", nil, frame)
		portrait = frame:CreateTexture(nil, "OVERLAY")
		portrait:SetTexCoord(0.15, 0.85, 0.15, 0.85)
		backdrop:SetOutside(portrait)
		backdrop:OffsetFrameLevel(nil, frame)
		backdrop:SetTemplate("Default")
		portrait.backdrop = backdrop
	else
		portrait = CreateFrame("PlayerModel", nil, frame)
		portrait:CreateBackdrop("Default", nil, nil, self.thinBorders, true)
	end

	portrait.PostUpdate = self.PortraitUpdate

	return portrait
end

local function ConfigurePortraitClip(frame)
	local model = frame.Portrait3D
	if not model or (frame.unitframeType ~= "player" and frame.unitframeType ~= "target") then return end

	local clip = model.overlayClip
	local settings = frame.db.portrait
	local scale = settings.overlayScale
	if not (frame.USE_PORTRAIT_OVERLAY and settings.style == "3D" and type(scale) == "number" and scale > 0 and frame.SetClipsChildren) then
		if clip and model:GetParent() == clip then
			model:SetParent(frame)
			clip:Hide()
			clip:ClearAllPoints()
		end
		return
	end

	if not clip then
		clip = CreateFrame("Frame", nil, frame)
		clip:EnableMouse(false)
		clip:SetClipsChildren(true)
		model.overlayClip = clip
	end

	clip:OffsetFrameLevel(1, frame.Health)
	if model:GetParent() ~= clip then
		model:SetParent(clip)
	end
	clip:ClearAllPoints()
	clip:Show()
	return clip
end

function UF:Configure_Portrait(frame, dontHide)
	if not frame.VARIABLES_SET then return end
	local db = frame.db

	if frame.Portrait and not dontHide then
		frame.Portrait:Hide()
		frame.Portrait:ClearAllPoints()
		frame.Portrait.backdrop:Hide()
	end
	frame.Portrait = db.portrait.style == "2D" and frame.Portrait2D or frame.Portrait3D

	local portrait = frame.Portrait
	local clip = ConfigurePortraitClip(frame)
	if frame.USE_PORTRAIT then
		if not frame:IsElementEnabled("Portrait") then
			frame:EnableElement("Portrait")
		end

		local color = E.db.unitframe.colors.borderColor
		portrait.backdrop:SetBackdropBorderColor(color.r, color.g, color.b)

		portrait:ClearAllPoints()
		portrait.backdrop:ClearAllPoints()
		if frame.USE_PORTRAIT_OVERLAY then
			if db.portrait.style == "3D" then
				portrait:OffsetFrameLevel(1, clip or frame.Health)
			else
				portrait:SetParent(frame.Health)
			end

			local area = clip or portrait
			if db.portrait.fullOverlay then
				area:SetAllPoints(frame.Health)
			else
				local statusBarTex = frame.Health:GetStatusBarTexture()
				if frame.Health:GetOrientation() == "VERTICAL" then
					area:SetPoint("BOTTOMLEFT", frame.Health)
					area:SetPoint("TOPRIGHT", statusBarTex, "TOPRIGHT")
				else
					area:SetPoint("TOPLEFT", frame.Health)
					area:SetPoint("BOTTOMRIGHT", statusBarTex, "BOTTOMRIGHT")
				end
			end

			if clip then
				local size = math.max(1, frame.Health:GetHeight() * math.min(db.portrait.overlayScale, 2))
				portrait:SetSize(size, size)
				portrait:SetPoint("CENTER", clip, "CENTER")
			end

			portrait:SetAlpha(db.portrait.overlayAlpha)
			if not dontHide then
				portrait:Show()
			end
			portrait.backdrop:Hide()
		else
			portrait:ClearAllPoints()
			portrait:SetAllPoints()
			portrait:SetAlpha(1)
			if not dontHide then
				portrait:Show()
			end
			portrait.backdrop:Show()
			if db.portrait.style == "3D" then
				portrait:OffsetFrameLevel(-4, frame.Health) --Make sure portrait is behind Health and Power
			else
				portrait:SetParent(frame)
			end

			if frame.PORTRAIT_DETACHED then
				local holder = frame.PortraitHolder
				if not holder then
					holder = CreateFrame("Frame", nil, frame)
					holder:Size(db.portrait.detachedWidth, db.portrait.detachedHeight)
					if frame.ORIENTATION == "RIGHT" then
						holder:Point("LEFT", frame, "RIGHT", frame.BORDER, 0)
					else
						holder:Point("RIGHT", frame, "LEFT", -frame.BORDER, 0)
					end

					if frame.unitframeType == "player" then
						E:CreateMover(holder, "PlayerPortraitMover", L["Player Portrait"], nil, nil, nil, "ALL,SOLO", nil, "unitframe,player,portrait")
					else
						E:CreateMover(holder, "TargetPortraitMover", L["Target Portrait"], nil, nil, nil, "ALL,SOLO", nil, "unitframe,target,portrait")
					end

					frame.PortraitHolder = holder
				else
					holder:Size(db.portrait.detachedWidth, db.portrait.detachedHeight)
					E:EnableMover(holder.mover.name)
				end

				portrait.backdrop:SetAllPoints(holder)
			elseif frame.ORIENTATION == "LEFT" then
				portrait.backdrop:Point("TOPLEFT", frame, "TOPLEFT", frame.SPACING, frame.USE_MINI_CLASSBAR and -(frame.CLASSBAR_YOFFSET+frame.SPACING) or -frame.SPACING)

				if frame.USE_MINI_POWERBAR or frame.USE_POWERBAR_OFFSET or not frame.USE_POWERBAR or frame.USE_INSET_POWERBAR or frame.POWERBAR_DETACHED then
					portrait.backdrop:Point("BOTTOMRIGHT", frame.Health.backdrop, "BOTTOMLEFT", frame.BORDER - frame.SPACING*3, 0)
				else
					portrait.backdrop:Point("BOTTOMRIGHT", frame.Power.backdrop, "BOTTOMLEFT", frame.BORDER - frame.SPACING*3, 0)
				end
			elseif frame.ORIENTATION == "RIGHT" then
				portrait.backdrop:Point("TOPRIGHT", frame, "TOPRIGHT", -frame.SPACING, frame.USE_MINI_CLASSBAR and -(frame.CLASSBAR_YOFFSET+frame.SPACING) or -frame.SPACING)

				if frame.USE_MINI_POWERBAR or frame.USE_POWERBAR_OFFSET or not frame.USE_POWERBAR or frame.USE_INSET_POWERBAR or frame.POWERBAR_DETACHED then
					portrait.backdrop:Point("BOTTOMLEFT", frame.Health.backdrop, "BOTTOMRIGHT", -frame.BORDER + frame.SPACING*3, 0)
				else
					portrait.backdrop:Point("BOTTOMLEFT", frame.Power.backdrop, "BOTTOMRIGHT", -frame.BORDER + frame.SPACING*3, 0)
				end
			end

			portrait:SetInside(portrait.backdrop, frame.BORDER)
		end
	else
		if frame:IsElementEnabled("Portrait") then
			frame:DisableElement("Portrait")
			portrait:Hide()
			portrait.backdrop:Hide()
		end
	end
	if frame.PortraitHolder and not frame.PORTRAIT_DETACHED then
		E:DisableMover(frame.PortraitHolder.mover.name)
	end
end

function UF:PortraitUpdate()
	local frame = self:GetParent()
	if frame == self.overlayClip then
		frame = frame:GetParent()
	end
	local db = frame.db
	if not db then return end

	local portrait = db.portrait
	if portrait.enable and frame.USE_PORTRAIT_OVERLAY then
		self:SetAlpha(0)
		self:SetAlpha(db.portrait.overlayAlpha)
	else
		self:SetAlpha(1)
	end
end