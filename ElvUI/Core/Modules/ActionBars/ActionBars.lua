local E, L, V, P, G = unpack(ElvUI)
local AB = E:GetModule('ActionBars')

local _G = _G
local tinsert, tremove = tinsert, tremove
local ipairs, pairs, next, pcall, unpack = ipairs, pairs, next, pcall, unpack
local format, gsub, strmatch, strsplit, strupper = format, gsub, strmatch, strsplit, strupper

local ClearOverrideBindings = ClearOverrideBindings
local CreateFrame = CreateFrame
local GetActionBarToggles = GetActionBarToggles
local GetBindingKey = GetBindingKey
local GetOverrideBarIndex = GetOverrideBarIndex
local GetTempShapeshiftBarIndex = GetTempShapeshiftBarIndex
local GetVehicleBarIndex = GetVehicleBarIndex
local hooksecurefunc = hooksecurefunc
local InCombatLockdown = InCombatLockdown
local IsPossessBarVisible = IsPossessBarVisible
local PetDismiss = PetDismiss
local RegisterStateDriver = RegisterStateDriver
local SecureHandlerExecute = SecureHandlerExecute
local SecureHandlerSetFrameRef = SecureHandlerSetFrameRef
local SetActionBarToggles = SetActionBarToggles
local SetModifiedClick = SetModifiedClick
local SetOverrideBindingClick = SetOverrideBindingClick
local UnitAffectingCombat = UnitAffectingCombat
local UnitCastingInfo = UnitCastingInfo
local UnitChannelInfo = UnitChannelInfo
local UnitExists = UnitExists
local UnitHealth = UnitHealth
local UnitHealthMax = UnitHealthMax
local UnregisterStateDriver = UnregisterStateDriver
local VehicleExit = VehicleExit
local UIParent = UIParent

local NUM_ACTIONBAR_BUTTONS = NUM_ACTIONBAR_BUTTONS

local LAB = E.Libs.LAB
local LSM = E.Libs.LSM
local Masque = E.Masque
local VehicleMasqueGroup = Masque and Masque:Group('ElvUI', 'ActionBar Leave Vehicle')

local buttonDefaults = {
	hideElements = {},
	colors = {},
	text = {
		hotkey = { font = {}, color = {}, position = {} },
		count = { font = {}, color = {}, position = {} },
		macro = { font = {}, color = {}, position = {} },
	},
}

AB.handledBars = {} --List of all bars
AB.handledbuttons = {} --List of all buttons that have been modified.
AB.barDefaults = {
	bar1 = { page = 1, bindButtons = 'ACTIONBUTTON', position = 'BOTTOM,ElvUIParent,BOTTOM,-1,191' },
	bar2 = { page = 2, bindButtons = 'ELVUIBAR2BUTTON', position = 'BOTTOM,ElvUIParent,BOTTOM,0,4' },
	bar3 = { page = 3, bindButtons = 'MULTIACTIONBAR3BUTTON', position = 'BOTTOM,ElvUIParent,BOTTOM,-1,139' },
	bar4 = { page = 4, bindButtons = 'MULTIACTIONBAR4BUTTON', position = 'RIGHT,ElvUIParent,RIGHT,-4,0' },
	bar5 = { page = 5, bindButtons = 'MULTIACTIONBAR2BUTTON', position = 'BOTTOM,ElvUIParent,BOTTOM,-279,4' },
	bar6 = { page = 6, bindButtons = 'MULTIACTIONBAR1BUTTON', position = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,264' },
	bar7 = { page = 7, bindButtons = 'ELVUIBAR7BUTTON', position = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,298' },
	bar8 = { page = 8, bindButtons = 'ELVUIBAR8BUTTON', position = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,332' },
	bar9 = { page = 9, bindButtons = 'ELVUIBAR9BUTTON', position = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,366' },
	bar10 = { page = 10, bindButtons = 'ELVUIBAR10BUTTON', position = 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,400' }
}

local function IsPageEnabled(page)
	return AB.db.bar1.pageEnabledBars ~= false or not AB.db['bar'..page].enabled
end

function AB:UpdateBar1Paging()
	local conditions = format('[overridebar] %d; [vehicleui] %d; [possessbar] %d; [shapeshift] %d; [bonusbar:5] 11;', GetOverrideBarIndex(), GetVehicleBarIndex(), GetVehicleBarIndex(), GetTempShapeshiftBarIndex())
	for page = 2, 6 do
		if IsPageEnabled(page) then
			conditions = format('%s [bar:%d] %d;', conditions, page, page)
		end
	end

	local changed = conditions ~= AB.barDefaults.bar1.conditions
	AB.barDefaults.bar1.conditions = conditions
	return changed
end

AB.customExitButton = {
	func = function()
		if UnitExists('vehicle') then
			VehicleExit()
		else
			PetDismiss()
		end
	end,
	texture = [[Interface\Icons\Spell_Shadow_SacrificialShield]],
	tooltip = _G.LEAVE_VEHICLE
}

function AB:HandleBackdropMultiplier(bar, backdropSpacing, buttonSpacing, widthMult, heightMult, anchorUp, anchorLeft, horizontal, lastShownButton, anchorRowButton)
	if not bar.backdrop:IsShown() then return end

	local useWidthMult = widthMult > 1
	local useHeightMult = heightMult > 1
	if useWidthMult or useHeightMult then
		local oldWidth, oldHeight = bar.backdrop:GetSize()
		if useHeightMult then
			local offset = ((oldHeight - backdropSpacing + buttonSpacing) * (heightMult - 1)) - (backdropSpacing * (heightMult - 2))
			local anchorPoint = anchorUp and 'TOP' or 'BOTTOM'
			bar.backdrop:Point(anchorPoint, lastShownButton, anchorPoint, 0, anchorUp and offset or -offset)
		end
		if useWidthMult then
			local offset = ((oldWidth - backdropSpacing + buttonSpacing) * (widthMult - 1)) - (backdropSpacing * (widthMult - 2))
			bar.backdrop:Point(horizontal, anchorRowButton, horizontal, anchorLeft and -offset or offset, 0)
		end
	end
end

function AB:HandleBackdropMover(bar, backdropSpacing)
	local width, height = bar.backdrop:GetSize()
	if not bar.backdrop:IsShown() then
		local spacing = backdropSpacing * 2
		bar:SetSize(E:Scale(width - spacing, bar), E:Scale(height - spacing, bar))
	else
		bar:SetSize(E:Scale(width, bar), E:Scale(height, bar))
	end
end

function AB:HandleButton(bar, button, index, lastButton, lastColumnButton)
	local db = bar.db

	local numButtons = db.buttons
	local buttonsPerRow = db.buttonsPerRow
	local buttonWidth = db.buttonSize
	local buttonHeight = db.keepSizeRatio and db.buttonSize or db.buttonHeight

	if bar.LastButton then
		if numButtons > bar.LastButton then numButtons = bar.LastButton end
		if buttonsPerRow > bar.LastButton then buttonsPerRow = bar.LastButton end
	end

	if numButtons < buttonsPerRow then buttonsPerRow = numButtons end

	local _, horizontal, anchorUp, anchorLeft = AB:GetGrowth(db.point)
	local point, relativeFrame, relativePoint, x, y
	if index == 1 then
		local firstButtonSpacing = db.backdrop and (E.Border + db.backdropSpacing) or E.Spacing
		if db.point == 'BOTTOMLEFT' then
			x, y = firstButtonSpacing, firstButtonSpacing
		elseif db.point == 'TOPRIGHT' then
			x, y = -firstButtonSpacing, -firstButtonSpacing
		elseif db.point == 'TOPLEFT' then
			x, y = firstButtonSpacing, -firstButtonSpacing
		else
			x, y = -firstButtonSpacing, firstButtonSpacing
		end

		point, relativeFrame, relativePoint = db.point, bar, db.point
	elseif (index - 1) % buttonsPerRow == 0 then
		point, relativeFrame, relativePoint, x, y = 'TOP', lastColumnButton, 'BOTTOM', 0, -db.buttonSpacing
		if anchorUp then
			point, relativePoint, y = 'BOTTOM', 'TOP', db.buttonSpacing
		end
	else
		point, relativeFrame, relativePoint, x, y = 'LEFT', lastButton, 'RIGHT', db.buttonSpacing, 0
		if anchorLeft then
			point, relativePoint, x = 'RIGHT', 'LEFT', -db.buttonSpacing
		end
	end

	button:SetParent(bar)
	button:ClearAllPoints()
	button:SetAttribute('showgrid', 1)
	button:EnableMouse(not db.clickThrough)
	button:Size(buttonWidth, buttonHeight)
	button:Point(point, relativeFrame, relativePoint, x, y)

	if index == 1 then
		bar.backdrop:Point(point, button, point, anchorLeft and db.backdropSpacing or -db.backdropSpacing, anchorUp and -db.backdropSpacing or db.backdropSpacing)
	elseif index == buttonsPerRow then
		bar.backdrop:Point(horizontal, button, horizontal, anchorLeft and -db.backdropSpacing or db.backdropSpacing, 0)
	end

	if button.handleBackdrop then
		local anchorPoint = anchorUp and 'TOP' or 'BOTTOM'
		bar.backdrop:Point(anchorPoint, button, anchorPoint, 0, anchorUp and db.backdropSpacing or -db.backdropSpacing)
	end
end

function AB:TrimIcon(button, masque)
	local icon = button.icon or button.Icon or _G[button:GetName()..'Icon']
	if not icon then return end

	if button.db and not button.db.keepSizeRatio then
		local width, height = button:GetSize()
		local left, right, top, bottom = E:CropRatio(width, height)
		icon:SetTexCoord(left, right, top, bottom)
	elseif not masque then
		icon:SetTexCoords()
	end
end

function AB:GetGrowth(point)
	local vertical = (point == 'TOPLEFT' or point == 'TOPRIGHT') and 'DOWN' or 'UP'
	local horizontal = (point == 'BOTTOMLEFT' or point == 'TOPLEFT') and 'RIGHT' or 'LEFT'
	local anchorUp, anchorLeft = vertical == 'UP', horizontal == 'LEFT'

	return vertical, horizontal, anchorUp, anchorLeft
end

function AB:MoverMagic(bar) -- ~Simpy
	if not (bar.backdrop and bar.mover) then return end

	local _, _, anchorUp, anchorLeft = AB:GetGrowth(bar.db.point)

	bar:ClearAllPoints()
	if not bar.backdrop:IsShown() then
		bar:SetPoint('BOTTOMLEFT', bar.mover)
	elseif anchorUp then
		bar:SetPoint('BOTTOMLEFT', bar.mover, 'BOTTOMLEFT', anchorLeft and E.Border or -E.Border, -E.Border)
	else
		bar:SetPoint('TOPLEFT', bar.mover, 'TOPLEFT', anchorLeft and E.Border or -E.Border, E.Border)
	end
end

function AB:ActivePages(page)
	local pages = {}
	local clean = gsub(page, '%[.-]', '')

	for _, index in next, { strsplit(';', clean) } do
		local num = tonumber(index)
		if num then
			pages[num] = true
		end
	end

	return pages
end

function AB:HandleButtonState(button, index, vehicleIndex, pages)
	for k = 1, GetOverrideBarIndex() do
		if pages and pages[k] then
			button:SetState(k, 'action', (k - 1) * 12 + index)
		else
			button:SetState(k, 'empty')
		end
	end

	if pages and vehicleIndex and index == 12 then
		button:SetState(vehicleIndex, 'custom', AB.customExitButton)
	end
end

local shouldUseOnKeyDown = _G.SecureActionButton_ShouldUseOnKeyDown
local nativeBars = {
	[1] = 'MainMenuBar',
	[3] = 'MultiBarRight',
	[4] = 'MultiBarLeft',
	[5] = 'MultiBarBottomRight',
	[6] = 'MultiBarBottomLeft'
}

local nativePages = '[overridebar][vehicleui][possessbar][shapeshift] 0; [bar:2] 2; [bar:3] 3; [bar:4] 4; [bar:5] 5; [bar:6] 6; [bonusbar:1] 7; [bonusbar:2] 8; [bonusbar:3] 9; [bonusbar:4] 10; [bonusbar:5] 11; 1'
local updateHeldKeys = [[
	local count = self:GetAttribute('heldCount')
	if not count then return end

	self:ClearBindings()
	local expected = self:GetAttribute('state-nativepage')
	for i = 1, count do
		local key = self:GetAttribute('heldKey'..i)
		local target = self:GetFrameRef('heldTarget'..i)
		local prefix = self:GetAttribute('heldPrefix'..i)
		local useNative = false
		if expected ~= 0 and prefix and target:GetEffectiveAttribute('type', 'LeftButton', prefix) == 'action' then
			local source = self:GetFrameRef('heldSource'..i)
			local page = source:GetEffectiveAttribute('actionpage', 'LeftButton', prefix) or GetActionBarPage()
			local slot = (page - 1) * 12 + source:GetID()
			if (not expected or expected == page) and slot == target:GetEffectiveAttribute('action', 'LeftButton', prefix) then
				local kind, spell = GetActionInfo(slot)
				local press = source:GetAttribute('pressAndHoldAction')
				useNative = kind == 'spell' and (press or self:GetAttribute('heldDown'..i))
					and spell and (not IsPressHoldReleaseSpell or (not not IsPressHoldReleaseSpell(spell)) == (not not press))
			end
		end
		if not useNative then
			self:SetBindingClick(false, key, target:GetName())
		end
	end
]]

local function NativeKeyPrefix(source, button, key, index)
	if not source or source:GetID() ~= index or not source:IsProtected() or not source:IsEnabled() or source:GetAttribute('modifiers') then return end
	if strmatch(key, 'BUTTON%d+$') or strmatch(key, 'MOUSEWHEEL') or strmatch(key, '^PAD') or strmatch(key, '%-PAD') then return end

	local prefix = (strmatch(key, 'ALT%-') and 'alt-' or '')..(strmatch(key, 'CTRL%-') and 'ctrl-' or '')..(strmatch(key, 'SHIFT%-') and 'shift-' or '')
	if SecureButton_GetModifiedAttribute(source, 'type', 'LeftButton', prefix) ~= 'action'
		or SecureButton_GetModifiedAttribute(source, 'typerelease', 'LeftButton', prefix) ~= 'actionrelease'
		or SecureButton_GetModifiedAttribute(source, 'downbutton', 'LeftButton', prefix)
		or SecureButton_GetModifiedAttribute(source, 'unit', 'LeftButton', prefix) ~= SecureButton_GetModifiedAttribute(button, 'unit', 'LeftButton', prefix) then return end

	if not AB.db.checkSelfCast and strmatch(key, (GetModifiedClick('SELFCAST') or 'NONE')..'%-') then return end
	if not AB.db.checkFocusCast and strmatch(key, (GetModifiedClick('FOCUSCAST') or 'NONE')..'%-') then return end
	if GetCVarBool('enableMouseoverCast') and not button:GetAttribute('checkmouseovercast') then
		local modifier = GetModifiedClick('MOUSEOVERCAST')
		if not modifier or modifier == 'NONE' or strmatch(key, modifier..'%-') then return end
	end

	return prefix
end

local function SetHeldCount(bar, count)
	local previous = bar:GetAttribute('heldCount') or 0
	if count == 0 and previous == 0 then return end

	for i = count + 1, previous do
		bar:SetAttribute('heldKey'..i, nil)
		bar:SetAttribute('heldPrefix'..i, nil)
		bar:SetAttribute('heldDown'..i, nil)
	end

	local active = count > 0
	bar:SetAttribute('heldCount', active and count or nil)
	if bar.id == 1 and (previous == 0 or not active) then
		if active then
			bar:SetAttribute('_onstate-nativepage', updateHeldKeys)
			RegisterStateDriver(bar, 'nativepage', nativePages)
		else
			UnregisterStateDriver(bar, 'nativepage')
			bar:SetAttribute('_onstate-nativepage', nil)
			bar:SetAttribute('state-nativepage', nil)
		end
	end
	if active then SecureHandlerExecute(bar, updateHeldKeys) end
end

local function AssignBarBindings(bar)
	ClearOverrideBindings(bar)
	local native = AB.heldKeys and shouldUseOnKeyDown and _G[nativeBars[bar.id]]
	local count = 0

	for index, button in ipairs(bar.buttons) do
		local command = button.keyBoundTarget
		if command then
			for _, key in next, { GetBindingKey(command) } do
				if key ~= '' then
					if native and native.actionButtons then
						local source = native.actionButtons[index]
						local prefix = command == AB.barDefaults['bar'..bar.id].bindButtons..index
							and (bar.id ~= 1 or source == _G['ActionButton'..index]) and NativeKeyPrefix(source, button, key, index)
						count = count + 1
						bar:SetAttribute('heldKey'..count, key)
						bar:SetAttribute('heldPrefix'..count, prefix or nil)
						bar:SetAttribute('heldDown'..count, prefix and shouldUseOnKeyDown(source) or nil)
						SecureHandlerSetFrameRef(bar, 'heldTarget'..count, button)
						if prefix then SecureHandlerSetFrameRef(bar, 'heldSource'..count, source) end
					else
						SetOverrideBindingClick(bar, false, key, button:GetName())
					end
				end
			end
		end
	end

	SetHeldCount(bar, count)
end

function AB:HeldActionChanged(_, slot)
	if AB:DeferOutOfCombat('NeedsReassignBindings') then return end

	local page = type(slot) == 'number' and slot > 0 and math.ceil(slot / NUM_ACTIONBAR_BUTTONS)
	for _, bar in pairs(AB.handledBars) do
		if bar:GetAttribute('heldCount') and (not page or bar:GetAttribute('state') == page) then
			SecureHandlerExecute(bar, updateHeldKeys)
		end
	end
end

function AB:BindingCVarChanged(_, name)
	local cvar = strupper(name or '')
	if cvar == 'ACTIONBUTTONUSEKEYHELDSPELL' or (AB.heldKeys and (cvar == 'ACTIONBUTTONUSEKEYDOWN' or cvar == 'ENABLEMOUSEOVERCAST')) then
		AB:ReassignBindings()
	end
end

local function BindPageKeys(pager, command, button)
	for _, key in next, { GetBindingKey(command) } do
		SetOverrideBindingClick(pager, false, key, pager:GetName(), button)
	end
end

function AB:UpdatePageBindings()
	local db = AB.db.bar1
	local pager = AB.pageButton
	local enabled = db.enabled and db.pageEnabledBars == false
	if not (enabled or pager) or AB:DeferOutOfCombat('NeedsReassignBindings') then return end

	if pager then ClearOverrideBindings(pager) end
	if not enabled then return end
	if not pager then
		pager = CreateFrame('Button', 'ElvUI_Bar1Pager', UIParent, 'SecureActionButtonTemplate')
		AB.pageButton = pager
		pager:RegisterForClicks('AnyDown')
		pager:SetAttribute('useOnKeyDown', true)
		pager:SetAttribute('type', 'actionbar')
		SecureHandlerWrapScript(pager, 'OnClick', AB.handledBars.bar1, [[
			local forward = button == 'LeftButton'
			if SecureCmdOptionParse('[overridebar][vehicleui][possessbar][shapeshift][bonusbar:5] special') == 'special' then
				self:SetAttribute('action', forward and 'increment' or 'decrement')
				return
			end
			local current = GetActionBarPage()
			local step = forward and 1 or -1
			for i = 1, 6 do
				local page = (current - 1 + step * i) % 6 + 1
				if page == 1 or self:GetAttribute('allow'..page) then
					if page == current then return false end
					self:SetAttribute('action', page)
					return
				end
			end
		]])
		EventRegistry:RegisterCallback('QuickKeybindFrame.QuickKeybindModeEnabled', AB.UpdatePageBindings, AB)
		EventRegistry:RegisterCallback('QuickKeybindFrame.QuickKeybindModeDisabled', AB.UpdatePageBindings, AB)
	end

	if AB.KeyBinder.active or KeybindFrames_InQuickKeybindMode() then return end
	for page = 2, 6 do
		pager:SetAttribute('allow'..page, IsPageEnabled(page) and _G.VIEWABLE_ACTION_BAR_PAGES[page] or nil)
	end
	BindPageKeys(pager, 'NEXTACTIONPAGE', 'LeftButton')
	BindPageKeys(pager, 'PREVIOUSACTIONPAGE', 'RightButton')
end

function AB:PositionAndSizeBar(barName)
	if AB:DeferOutOfCombat('NeedsUpdateButtonSettings') then return end
	local db = AB.db[barName]
	local bar = AB.handledBars[barName]

	local enabled = db.enabled
	local buttonSpacing = db.buttonSpacing
	local backdropSpacing = db.backdropSpacing
	local buttonsPerRow = db.buttonsPerRow
	local numButtons = db.buttons
	local point = db.point

	bar.db = db
	bar.mouseover = db.mouseover

	if numButtons < buttonsPerRow then buttonsPerRow = numButtons end

	bar:SetParent(db.inheritGlobalFade and AB.fadeParent or E.UIParent)
	bar:EnableMouse(not db.clickThrough)
	bar:SetAlpha(bar.mouseover and 0 or db.alpha)
	bar:SetFrameStrata(db.frameStrata or 'LOW')
	bar:SetFrameLevel(db.frameLevel)

	bar.backdrop:SetShown(db.backdrop)
	bar.backdrop:SetFrameStrata(db.frameStrata or 'LOW')
	bar.backdrop:SetFrameLevel(db.frameLevel - 1)
	bar.backdrop:ClearAllPoints()

	AB:MoverMagic(bar)

	local _, horizontal, anchorUp, anchorLeft = AB:GetGrowth(point)
	local button, lastButton, lastColumnButton, anchorRowButton, lastShownButton

	-- paging needs to be updated even if the bar is disabled
	if bar.id == 1 then
		AB:UpdateBar1Paging()
		AB:UpdatePageBindings()
	end
	local defaults = AB.barDefaults[barName]
	local page = AB:GetPage(barName, defaults.page, defaults.conditions)
	RegisterStateDriver(bar, 'page', page)
	bar:SetAttribute('page', page)

	local pages = enabled and AB:ActivePages(page) or nil
	for i = 1, NUM_ACTIONBAR_BUTTONS do
		lastButton = bar.buttons[i-1]
		lastColumnButton = bar.buttons[i-buttonsPerRow]
		button = bar.buttons[i]
		button.db = db

		if i == 1 or i == buttonsPerRow then
			anchorRowButton = button
		end

		if i > numButtons then
			button:Hide()
			button.handleBackdrop = nil
		else
			button:Show()
			button.handleBackdrop = true -- keep over HandleButton
			lastShownButton = button
		end

		AB:HandleButtonState(button, i, GetVehicleBarIndex(), pages)
		AB:HandleButton(bar, button, i, lastButton, lastColumnButton)
		AB:StyleButton(button, nil, bar.MasqueGroup and E.private.actionbar.masque.actionbars)
	end

	AB:HandleBackdropMultiplier(bar, backdropSpacing, buttonSpacing, db.widthMult, db.heightMult, anchorUp, anchorLeft, horizontal, lastShownButton, anchorRowButton)
	AB:HandleBackdropMover(bar, backdropSpacing)

	if Masque and E.private.actionbar.masque.actionbars then
		AB:UpdateMasque(bar)
	end

	if enabled then
		E:EnableMover(bar.mover.name)
		bar:Show()

		local visibility = gsub(db.visibility, '[\n\r]', '')
		RegisterStateDriver(bar, 'visibility', visibility)
	else
		E:DisableMover(bar.mover.name)
		bar:Hide()

		UnregisterStateDriver(bar, 'visibility')
	end

	E:SetMoverSnapOffset('ElvAB_'..bar.id, db.buttonSpacing * 0.5)

	if AB.heldKeys then AssignBarBindings(bar) end

	if bar.id > 1 and bar.id < 7 and AB:UpdateBar1Paging() then
		AB:PositionAndSizeBar('bar1')
	end
end

function AB:CreateBar(id)
	local barName = 'ElvUI_Bar'..id
	local bar = CreateFrame('Frame', barName, E.UIParent, 'SecureHandlerStateTemplate')

	bar.MasqueGroup = Masque and Masque:Group('ElvUI', format('ActionBar %d', id))

	local barKey = 'bar'..id
	AB.handledBars[barKey] = bar

	local defaults = AB.barDefaults[barKey]
	local point, anchor, attachTo, x, y = strsplit(',', defaults.position)
	bar:Point(point, anchor, attachTo, x, y)
	bar.id = id

	bar:CreateBackdrop(AB.db.transparent and 'Transparent', nil, nil, nil, nil, nil, nil, nil, 0)

	bar.buttons = {}
	bar.bindButtons = defaults.bindButtons
	AB:HookScript(bar, 'OnEnter', 'Bar_OnEnter')
	AB:HookScript(bar, 'OnLeave', 'Bar_OnLeave')

	for i = 1, 12 do
		local button = LAB:CreateButton(i, format('%sButton%d', barName, i), bar)

		button.cooldown.targetAura = true
		E:RegisterCooldown(button.cooldown, 'actionbar')

		button.MasqueSkinned = true -- skip LAB styling (we handle it and masque as well)

		if Masque and E.private.actionbar.masque.actionbars then
			button:AddToMasque(bar.MasqueGroup)
		end

		AB:HookScript(button, 'OnEnter', 'Button_OnEnter')
		AB:HookScript(button, 'OnLeave', 'Button_OnLeave')

		button.parentName = barName
		bar.buttons[i] = button
	end

	bar:SetAttribute('updateHeldKeys', updateHeldKeys)
	bar:SetAttribute('_onstate-page', [[
		self:SetAttribute('state', newstate)
		control:ChildUpdate('state', newstate)
		if self:GetAttribute('heldCount') then self:RunAttribute('updateHeldKeys') end
	]])

	E:CreateMover(bar, 'ElvAB_'..id, L["Bar "]..id, nil, nil, function() AB:UpdateButtonConfig(barKey) end, 'ALL,ACTIONBARS', nil, 'actionbar,playerBars,bar'..id)

	return bar
end

function AB:DeferOutOfCombat(flag, value)
	if not InCombatLockdown() then return false end

	AB[flag] = value or true
	AB:RegisterEvent('PLAYER_REGEN_ENABLED')

	return true
end

function AB:PLAYER_REGEN_ENABLED()
	if AB.NeedsUpdateButtonSettings then
		AB:UpdateButtonSettings()
		AB.NeedsUpdateButtonSettings = nil
	end
	if AB.NeedsUpdateMicroBarVisibility then
		AB:UpdateMicroBarVisibility()
		AB.NeedsUpdateMicroBarVisibility = nil
	end
	if AB.NeedsAdjustMaxStanceButtons then
		AB:AdjustMaxStanceButtons(AB.NeedsAdjustMaxStanceButtons) --sometimes it holds the event, otherwise true. pass it before we nil it.
		AB.NeedsAdjustMaxStanceButtons = nil
	end
	if AB.NeedsTotemBarReanchor then
		AB.NeedsTotemBarReanchor = nil
		AB:ReanchorTotemBar()
	end
	if AB.NeedsPositionAndSizeTotemBar then
		if AB:TotemBarEnabled() then
			AB:PositionAndSizeTotemBar()
		end
		AB.NeedsPositionAndSizeTotemBar = nil
	end
	if AB.NeedsRecallButtonUpdate then
		AB:MultiCastRecallSpellButton_Update()
		AB.NeedsRecallButtonUpdate = nil
	end
	if AB.NeedsExtraActionUpdate then
		AB:UpdateExtraActionBar()
		AB.NeedsExtraActionUpdate = nil
	end

	AB:UnregisterEvent('PLAYER_REGEN_ENABLED')
	if AB.NeedsReassignBindings then
		AB.NeedsReassignBindings = nil
		AB:ReassignBindings()
	end
end

function AB:CreateVehicleLeave()
	local db = E.db.actionbar.vehicleExitButton
	if not db.enable then return end

	local button = _G.MainMenuBarVehicleLeaveButton
	local holder = CreateFrame('Frame', 'VehicleLeaveButtonHolder', E.UIParent)
	holder:Point('BOTTOM', E.UIParent, 0, 300)
	holder:Size(button:GetSize())
	E:CreateMover(holder, 'VehicleLeaveButton', L["VehicleLeaveButton"], nil, nil, nil, 'ALL,ACTIONBARS', nil, 'actionbar,extraButtons,vehicleExitButton')

	button:ClearAllPoints()
	button:SetParent(UIParent)
	button:Point('CENTER', holder)

	-- taints because of EditModeManager, in UpdateBottomActionBarPositions
	button:SetScript('OnShow', nil)
	button:SetScript('OnHide', nil)

	if Masque and E.private.actionbar.masque.actionbars then
		button:StyleButton(true, true, true)
		VehicleMasqueGroup:AddButton(button)
	else
		button:CreateBackdrop(nil, true)
		button:GetNormalTexture():SetTexCoord(0.140625 + .08, 0.859375 - .06, 0.140625 + .08, 0.859375 - .08)
		button:GetPushedTexture():SetTexCoord(0.140625, 0.859375, 0.140625, 0.859375)
		button:StyleButton(nil, true, true)

		hooksecurefunc(button, 'SetHighlightTexture', function(btn, tex)
			if tex ~= btn.hover then
				button:SetHighlightTexture(btn.hover)
			end
		end)
	end

	hooksecurefunc(button, 'SetPoint', function(_, _, parent)
		if parent ~= holder then
			button:ClearAllPoints()
			button:SetParent(UIParent)
			button:Point('CENTER', holder)
		end
	end)

	AB:UpdateVehicleLeave()
end

function AB:UpdateVehicleLeave()
	local db = E.db.actionbar.vehicleExitButton
	_G.MainMenuBarVehicleLeaveButton:Size(db.size)
	_G.MainMenuBarVehicleLeaveButton:SetFrameStrata(db.strata)
	_G.MainMenuBarVehicleLeaveButton:SetFrameLevel(db.level)
	_G.VehicleLeaveButtonHolder:Size(db.size)

	if Masque and E.private.actionbar.masque.actionbars then
		AB:UpdateMasque(nil, VehicleMasqueGroup)
	end
end

function AB:CreateExtraActionBar()
	if not _G.ExtraAbilityContainer then return end

	for _, button in ipairs(_G.ExtraActionBarFrame.Buttons) do
		button.icon:SetTexCoords()
		button:CreateBackdrop()
		button.backdrop:SetOutside(button.icon)

		button:SetHighlightTexture(nil)
		button:SetPushedTexture(nil)
		if button.SetCheckedTexture then button:SetCheckedTexture(nil) end
		button:HookScript('OnEnter', function(btn) btn.backdrop:SetBackdropBorderColor(unpack(E.media.rgbvaluecolor)) end)
		button:HookScript('OnLeave', function(btn) btn.backdrop:SetBackdropBorderColor(unpack(E.media.bordercolor)) end)
	end

	AB:UpdateExtraActionBar()
end

function AB:UpdateExtraActionBar()
	if AB:DeferOutOfCombat('NeedsExtraActionUpdate') then return end

	local db = E.db.actionbar.extraActionButton
	local container = _G.ExtraAbilityContainer
	local scale = db.size / 52

	container:SetScaleBase(scale)
	container:SetFrameStrata(db.strata)

	local alpha = db.hideTexture and 0 or 1
	for _, button in ipairs(_G.ExtraActionBarFrame.Buttons) do
		if button.style then button.style:SetAlpha(alpha) end

		local normal = button.GetNormalTexture and button:GetNormalTexture()
		if normal then normal:SetAlpha(alpha) end
	end
end

function AB:UpdateVehicleShown(event, unit)
	if unit ~= 'player' then return end

	local button = _G.MainMenuBarVehicleLeaveButton
	if event == "UNIT_ENTERED_VEHICLE" then
		button:Show()
	elseif event == "UNIT_EXITED_VEHICLE" then
		button:Hide()
	end
end

function AB:ReassignBindings(event)
	if event == 'UPDATE_BINDINGS' then
		AB:UpdatePetBindings()
		AB:UpdateStanceBindings()

		if AB:TotemBarEnabled() then
			AB:UpdateTotemBindings()
		end
	end

	AB:UnregisterEvent('PLAYER_REGEN_DISABLED')

	if AB:DeferOutOfCombat('NeedsReassignBindings') then return end

	local held = GetCVarBool('ActionButtonUseKeyHeldSpell')
	if held ~= AB.heldKeys then
		AB.heldKeys = held
		if held then
			AB:RegisterEvent('ACTIONBAR_SLOT_CHANGED', 'HeldActionChanged')
		else
			AB:UnregisterEvent('ACTIONBAR_SLOT_CHANGED')
		end
	end

	for _, bar in pairs(AB.handledBars) do
		AssignBarBindings(bar)
	end
	AB:UpdatePageBindings()
end

function AB:RemoveBindings()
	if InCombatLockdown() then return end

	for _, bar in pairs(AB.handledBars) do
		SetHeldCount(bar, 0)
		ClearOverrideBindings(bar)
	end

	if AB.pageButton then ClearOverrideBindings(AB.pageButton) end
	AB:RegisterEvent('PLAYER_REGEN_DISABLED', 'ReassignBindings')
end

do
	local texts = { 'hotkey', 'macro', 'count' }
	local bars = { 'barPet', 'stanceBar', 'vehicleExitButton' }

	local function saveSetting(option, value)
		for i = 1, 10 do
			E.db.actionbar['bar'..i][option] = value
		end

		for _, bar in pairs(bars) do
			E.db.actionbar[bar][option] = value
		end
	end

	function AB:ApplyTextOption(option, value, fonts)
		if fonts then
			local upperOption = gsub(option, '^%w', strupper) -- font>Font, fontSize>FontSize, fontOutline>FontOutline
			for _, object in pairs(texts) do
				saveSetting(object..upperOption, value)
			end
		else
			saveSetting(option, value)
		end

		AB:UpdateButtonSettings()
	end
end

function AB:UpdateButtonSettings(specific)
	if not E.private.actionbar.enable then return end

	if AB:DeferOutOfCombat('NeedsUpdateButtonSettings') then return end

	for barName, bar in pairs(AB.handledBars) do
		if not specific or specific == barName then
			AB:UpdateButtonConfig(barName, bar.bindButtons) -- config them first
			AB:PositionAndSizeBar(barName) -- db is set here, button style also runs here
		end
	end

	if not specific then
		AB:AdjustMaxStanceButtons()
		AB:PositionAndSizeBarPet()
		AB:PositionAndSizeBarShapeShift()

		AB:UpdatePetBindings()
		AB:UpdateStanceBindings() -- call after AdjustMaxStanceButtons

		if AB:TotemBarEnabled() then
			AB:PositionAndSizeTotemBar()
		end
		AB.SetupSpellOverlay()
	end
end

function AB:GetPage(bar, defaultPage, condition)
	if not condition then condition = '' end

	local page = AB.db[bar].paging[E.myclass]
	if page then condition = condition..' '..gsub(page, '[\n\r]', '') end

	return condition..' '..defaultPage
end

function AB:StyleButton(button, noBackdrop, useMasque, ignoreNormal)
	local name = button:GetName()
	local icon = button.icon or _G[name..'Icon']
	local hotkey = button.HotKey or _G[name..'HotKey']
	local shine = button.AutoCastShine or _G[name..'Shine']
	local flash = button.Flash or _G[name..'Flash']
	local border = button.Border or _G[name..'Border']
	local normal = button.NormalTexture or _G[name..'NormalTexture']
	local normal2 = button:GetNormalTexture()
	local cooldown = _G[name..'Cooldown']

	button.noBackdrop = noBackdrop
	button.useMasque = useMasque
	button.ignoreNormal = ignoreNormal

	icon:SetDrawLayer('ARTWORK', -1)
	hotkey:SetDrawLayer('OVERLAY')
	hotkey:SetParent(button) -- otherwise its on level 500 thanks to ActionButtonTextOverlayContainerMixin

	if normal and not ignoreNormal then normal:SetTexture() normal:Hide() normal:SetAlpha(0) end
	if normal2 then normal2:SetTexture() normal2:Hide() normal2:SetAlpha(0) end
	if border and not button.useMasque then border:Kill() end

	if not button.noBackdrop and not button.useMasque then
		button:SetTemplate(AB.db.transparent and 'Transparent', true)
	end

	if flash then
		if AB.db.flashAnimation then
			local flashOffset = E.PixelMode and 2 or 4

			flash:SetTexture(1.0, 0.2, 0.2, 0.45)
			flash:ClearAllPoints()
			flash:SetOutside(icon, flashOffset, flashOffset)
			flash:SetDrawLayer('BACKGROUND', -1)
		else
			flash:SetTexture()
		end
	end

	if useMasque then -- note: trim handled after masque messes with it
		button:StyleButton(true, true, true)
	else
		button:StyleButton()
		AB:TrimIcon(button)
		icon:SetInside()
	end

	if shine then
		shine:SetAllPoints()
	end

	if not AB.handledbuttons[button] then
		E:RegisterCooldown(cooldown, 'actionbar')
		AB.handledbuttons[button] = true
	end

	AB:FixKeybindText(button)
end

function AB:UpdateMasque(bar, masqueGroup)
	local masque = (bar and bar.MasqueGroup) or masqueGroup
	masque:ReSkin()

	if bar and bar.buttons then -- masque retrims them all so we have to too
		for _, btn in next, bar.buttons do
			AB:TrimIcon(btn, true)
		end
	end
end

function AB:ColorSwipeTexture(cooldown, start, duration)
	if not cooldown then return end

	local color = AB.db.colorSwipeNormal
	cooldown:SetSwipeColor(color.r, color.g, color.b, color.a)
	if start and duration then E.UpdateCooldownSwipe(cooldown, start, duration) end
end

function AB:Bar_OnEnter(bar)
	if bar:GetParent() == AB.fadeParent and not AB.fadeParent.mouseLock then
		E:UIFrameFadeIn(AB.fadeParent, 0.2, AB.fadeParent:GetAlpha(), 1)
	end

	if bar.mouseover then
		E:UIFrameFadeIn(bar, 0.2, bar:GetAlpha(), bar.db.alpha or 1)
	end
end

function AB:Bar_OnLeave(bar)
	if bar == AB.flyoutBar then return end

	if bar:GetParent() == AB.fadeParent and not AB.fadeParent.mouseLock then
		local a = 1 - (AB.db.globalFadeAlpha or 0)
		E:UIFrameFadeOut(AB.fadeParent, 0.2, AB.fadeParent:GetAlpha(), a)
	end

	if bar.mouseover then
		E:UIFrameFadeOut(bar, 0.2, bar:GetAlpha(), 0)
	end
end

function AB:Button_OnEnter(button)
	AB:Bar_OnEnter(button:GetParent())
end

function AB:Button_OnLeave(button)
	AB:Bar_OnLeave(button:GetParent())
end

function AB:GetFlyoutDirection(bar, direction)
	if direction ~= 'AUTOMATIC' then return direction or 'UP' end

	local point = E:GetScreenQuadrant(bar.mover or bar)
	if point == 'LEFT' then return 'RIGHT' end
	if point == 'RIGHT' then return 'LEFT' end
	return strmatch(point, 'TOP') and 'DOWN' or 'UP'
end

function AB:SpellFlyout_Update(flyout)
	local button = flyout:IsShown() and flyout:GetParent()
	local bar = button and button.parentName and button:GetParent() or nil
	if bar and (not bar.id or AB.handledBars['bar'..bar.id] ~= bar) then bar = nil end
	if bar == AB.flyoutBar then return end

	local old = AB.flyoutBar
	AB.flyoutBar = bar
	if old and not old:IsMouseOver() then
		AB:Bar_OnLeave(old)
	end
	if bar then
		AB:Bar_OnEnter(bar)
	end
end

local function RegisterFadeUnitEvent(frame, event, unit1, unit2)
	if not pcall(frame.RegisterUnitEvent, frame, event, unit1, unit2) then
		frame:RegisterEvent(event)
	end
end

do
	function AB:FadeParent_OnEvent(event, unit)
		if unit and unit ~= 'player' then return end

		if UnitCastingInfo('player') or UnitChannelInfo('player') or UnitExists('target') or UnitExists('focus') or UnitExists('vehicle')
		or UnitAffectingCombat('player') or (UnitHealth('player') ~= UnitHealthMax('player')) or IsPossessBarVisible() then
			self.mouseLock = true
			E:UIFrameFadeIn(self, 0.2, self:GetAlpha(), 1)
		else
			self.mouseLock = false
			local a = 1 - (AB.db.globalFadeAlpha or 0)
			E:UIFrameFadeOut(self, 0.2, self:GetAlpha(), a)
		end
	end
end

function AB:CheckRightActionBarLimits()
	local EMM = _G.EditModeManagerFrame
	if AB.RightActionBarLimitFixed or not (EMM and EMM.GetRightActionBarTopLimit and EMM.GetRightActionBarBottomLimit) then return end

	local right, left = _G.MultiBarRight, _G.MultiBarLeft
	if not ((right and right:IsShown()) or (left and left:IsShown())) then return end

	local topOK, top = pcall(EMM.GetRightActionBarTopLimit, EMM)
	local bottomOK, bottom = pcall(EMM.GetRightActionBarBottomLimit, EMM)
	if not (topOK and bottomOK and top and bottom) or (top - bottom) > 0 then return end

	AB.RightActionBarLimitFixed = true

	local GetRightActionBarTopLimit = EMM.GetRightActionBarTopLimit
	function EMM:GetRightActionBarTopLimit()
		local limitTop = GetRightActionBarTopLimit(self)
		local limitBottom = self:GetRightActionBarBottomLimit()

		if limitTop and limitBottom and ((limitTop - limitBottom) <= 0) then
			limitTop = UIParent:GetTop()
		end

		return limitTop
	end
end

do
	local untaint = {
		'StanceBar',
		'MainMenuBarArtFrame',
		'ReputationWatchBar',
		'MainMenuExpBar',
		'MultiBarLeft',
		'OverrideActionBar',
		'MultiBarRight',
		'MultiBarBottomLeft',
		'MultiBarBottomRight',
		'MultiBar5',
		'MultiBar6',
		'MultiBar7',
		'MainMenuBar',
		'PetActionBarFrame',
		'PossessActionBar'
	}

	function AB:ButtonEventsRegisterFrame(added)
		local frames = _G.ActionBarButtonEventsFrame.frames
		for index = #frames, 1, -1 do
			local frame = frames[index]
			local wasAdded = frame == added
			if not added or wasAdded then
				if not strmatch(frame:GetName(), 'ExtraActionButton%d') then
					frames[index] = nil
				end

				if wasAdded then
					break
				end
			end
		end
	end

	local secureHider

	local function SecureHideButton(button)
		button:SetAttribute('_ignore', true)
		SecureHandlerSetFrameRef(secureHider, 'button', button)
		SecureHandlerExecute(secureHider, [[
			local b = self:GetFrameRef('button')
			b:Hide()
			b:SetAttribute('statehidden', true)
		]])
	end

	local function SecureHideBar(bar)
		if not bar then return end

		SecureHandlerSetFrameRef(secureHider, 'bar', bar)
		SecureHandlerExecute(secureHider, [[
			self:GetFrameRef('bar'):Hide()
		]])
	end

	function AB:DisableBlizzard()
		for _, name in ipairs(untaint) do
			local frame = _G[name]
			if frame then
				frame:SetParent(E.HiddenFrame)
				frame:UnregisterAllEvents()
			end
		end

		local currencyFrame = _G.MainMenuBarArtFrame
		if currencyFrame then
			currencyFrame:RegisterEvent('KNOWN_CURRENCY_TYPES_UPDATE')
			currencyFrame:RegisterEvent('CURRENCY_DISPLAY_UPDATE')
		end

		local bottomLeft, bottomRight = GetActionBarToggles()
		SetActionBarToggles(bottomLeft, bottomRight, false, false)

		if _G.ActionBarButtonEventsFrame then
			hooksecurefunc(_G.ActionBarButtonEventsFrame, 'RegisterFrame', AB.ButtonEventsRegisterFrame)
			AB.ButtonEventsRegisterFrame()
		end

		-- MultiActionBar_*AllGrids не занулять: SpellBookFrame_OnShow читает эти глобалы,
		-- тейнт уходит в spellbookCustomRender и блокирует CastSpell по клику в книге

		-- Hide MultiBar Buttons, but keep the bars alive
		local buttons = {
			'ActionButton',
			'MultiBarBottomLeftButton',
			'MultiBarBottomRightButton',
			'MultiBarRightButton',
			'MultiBarLeftButton',
			'MultiBar5Button',
			'MultiBar6Button',
			'MultiBar7Button',
		}

		if not secureHider then
			secureHider = CreateFrame('Frame', nil, nil, 'SecureHandlerBaseTemplate')
		end

		if not InCombatLockdown() then
			SecureHideBar(_G.MultiBarRight)
			SecureHideBar(_G.MultiBarLeft)
		end

		for i = 1, 12 do
			for _, buttonPrefix in ipairs(buttons) do
				local button = _G[buttonPrefix..i]
				if button then
					button:UnregisterAllEvents()
					SecureHideButton(button)
				end
			end
		end

		if E.myclass ~= 'SHAMAN' then
			for i = 1, 12 do
				local button = _G['MultiCastActionButton'..i]
				button:UnregisterAllEvents()
				SecureHideButton(button)
			end
		end

		if _G.PlayerTalentFrame then
			_G.PlayerTalentFrame:UnregisterEvent('ACTIVE_TALENT_GROUP_CHANGED')
		else
			hooksecurefunc('TalentFrame_LoadUI', function()
				_G.PlayerTalentFrame:UnregisterEvent('ACTIVE_TALENT_GROUP_CHANGED')
			end)
		end
	end
end

function AB:GetTextJustify(anchor)
	return (anchor == 'TOPLEFT' or anchor == 'BOTTOMLEFT') and 'LEFT' or (anchor == 'TOP' or anchor == 'BOTTOM') and 'CENTER' or 'RIGHT'
end

function AB:GetHotkeyConfig(db)
	local font = LSM:Fetch('font', db and db.hotkeyFont or AB.db.font)
	local size = db and db.hotkeyFontSize or AB.db.fontSize
	local flags = db and db.hotkeyFontOutline or AB.db.fontOutline

	local anchor = db and db.hotkeyTextPosition or 'TOPRIGHT'
	local offsetX = db and db.hotkeyTextXOffset or 0
	local offsetY = db and db.hotkeyTextYOffset or -3

	local color = db and db.useHotkeyColor and db.hotkeyColor or AB.db.fontColor
	local show = not (db and not db.hotkeytext)

	return font, size, flags, anchor, offsetX, offsetY, AB:GetTextJustify(anchor), { color.r or 1, color.g or 1, color.b or 1 }, show
end

local function PostKeybind(_, button)
	AB:FixKeybindText(button)
end

function AB:UpdateButtonConfig(barName, buttonName)
	if AB:DeferOutOfCombat('NeedsUpdateButtonSettings') then return end

	local bar = AB.handledBars[barName]
	if not bar.buttonConfig then
		bar.buttonConfig = E:CopyTable({}, buttonDefaults)
	end

	local config = bar.buttonConfig
	local text = config.text
	local db = AB.db[barName]

	do -- hotkey text
		local font, size, flags, anchor, offsetX, offsetY, justify, color = AB:GetHotkeyConfig(db)
		text.hotkey.color = color
		text.hotkey.font.font = font
		text.hotkey.font.size = size
		text.hotkey.font.flags = flags
		text.hotkey.position.anchor = anchor
		text.hotkey.position.relAnchor = false
		text.hotkey.position.offsetX = offsetX
		text.hotkey.position.offsetY = offsetY
		text.hotkey.justifyH = justify
	end

	do -- count text
		text.count.font.font = LSM:Fetch('font', db and db.countFont or AB.db.font)
		text.count.font.size = db and db.countFontSize or AB.db.fontSize
		text.count.font.flags = db and db.countFontOutline or AB.db.fontOutline
		text.count.position.anchor = db and db.countTextPosition or 'BOTTOMRIGHT'
		text.count.position.relAnchor = false
		text.count.position.offsetX = db and db.countTextXOffset or 0
		text.count.position.offsetY = db and db.countTextYOffset or 2
		text.count.justifyH = AB:GetTextJustify(text.count.position.anchor)

		local c = db and db.useCountColor and db.countColor or AB.db.fontColor
		text.count.color = { c.r, c.g, c.b }
	end

	do -- macro text
		text.macro.font.font = LSM:Fetch('font', db and db.macroFont or AB.db.font)
		text.macro.font.size = db and db.macroFontSize or AB.db.fontSize
		text.macro.font.flags = db and db.macroFontOutline or AB.db.fontOutline
		text.macro.position.anchor = db and db.macroTextPosition or 'BOTTOM'
		text.macro.position.relAnchor = false
		text.macro.position.offsetX = db and db.macroTextXOffset or 0
		text.macro.position.offsetY = db and db.macroTextYOffset or 1
		text.macro.justifyH = AB:GetTextJustify(text.macro.position.anchor)

		local c = db and db.useMacroColor and db.macroColor or AB.db.fontColor
		text.macro.color = { c.r, c.g, c.b }
	end

	config.hideElements.count = not db.counttext
	config.hideElements.macro = not db.macrotext
	config.hideElements.hotkey = not db.hotkeytext

	config.showGrid = db.showGrid
	config.clickOnDown = AB.db.keyDown
	config.outOfRangeColoring = (AB.db.useRangeColorText and 'hotkey') or 'button'
	config.colors.range = E:SetColorTable(config.colors.range, AB.db.noRangeColor)
	config.colors.mana = E:SetColorTable(config.colors.mana, AB.db.noPowerColor)
	config.colors.usable = E:SetColorTable(config.colors.usable, AB.db.usableColor)
	config.colors.notUsable = E:SetColorTable(config.colors.notUsable, AB.db.notUsableColor)
	config.handleOverlay = AB.db.handleOverlay
	config.flyoutDirection = AB:GetFlyoutDirection(bar, db.flyoutDirection)
	SetModifiedClick('PICKUPACTION', AB.db.movementModifier)

	if not buttonName then
		buttonName = bar.bindButtons
	end

	for i, button in ipairs(bar.buttons) do
		local keyTarget = format('%s%d', buttonName, i)
		config.keyBoundTarget = keyTarget -- for LAB
		button.keyBoundTarget = keyTarget -- for bind mode
		button.postKeybind = PostKeybind

		button:SetAttribute('buttonlock', AB.db.lockActionBars or nil)
		button:SetAttribute('checkselfcast', AB.db.checkSelfCast or nil)
		button:SetAttribute('checkfocuscast', AB.db.checkFocusCast or nil)
		button:SetAttribute('unit2', AB.db.rightClickSelfCast and 'player' or nil)

		button:UpdateConfig(bar.buttonConfig)
	end
end

do
	local stockFont, stockFontSize, stockFontOutline
	stockFont, stockFontSize, stockFontOutline = [[Fonts\ARIALN.TTF]], 12, 'MONOCHROME, THICKOUTLINE'

	-- handle for pet/stance/etc not main bars
	function AB:FixKeybindColor(button)
		local hotkey = _G[button:GetName()..'HotKey']
		if not hotkey then return end

		local font, size, flags, anchor, offsetX, offsetY, justify, color, show = AB:GetHotkeyConfig(button:GetParent().db)

		hotkey:SetShown(show)

		local text = hotkey:GetText()
		if text == _G.RANGE_INDICATOR then
			hotkey:SetFont(stockFont, stockFontSize, stockFontOutline)
			hotkey:SetTextColor(0.9, 0.9, 0.9)
		elseif text then
			hotkey:FontTemplate(font, size, flags)
			hotkey:SetTextColor(unpack(color))
		end

		if not button.useMasque then
			hotkey:SetJustifyH(justify)
			hotkey:ClearAllPoints()
			hotkey:Point(anchor, offsetX, offsetY)
		end
	end
end

function AB:FixKeybindText(button)
	local hotkey = _G[button:GetName()..'HotKey']
	local text = hotkey:GetText()
	if text and text ~= _G.RANGE_INDICATOR then
		text = gsub(text, 'SHIFT%-', L["KEY_SHIFT"])
		text = gsub(text, 'ALT%-', L["KEY_ALT"])
		text = gsub(text, 'CTRL%-', L["KEY_CTRL"])
		text = gsub(text, 'BUTTON', L["KEY_MOUSEBUTTON"])
		text = gsub(text, 'MOUSEWHEELUP', L["KEY_MOUSEWHEELUP"])
		text = gsub(text, 'MOUSEWHEELDOWN', L["KEY_MOUSEWHEELDOWN"])
		text = gsub(text, 'NUMPAD', L["KEY_NUMPAD"])
		text = gsub(text, 'PAGEUP', L["KEY_PAGEUP"])
		text = gsub(text, 'PAGEDOWN', L["KEY_PAGEDOWN"])
		text = gsub(text, 'SPACE', L["KEY_SPACE"])
		text = gsub(text, 'INSERT', L["KEY_INSERT"])
		text = gsub(text, 'HOME', L["KEY_HOME"])
		text = gsub(text, 'DELETE', L["KEY_DELETE"])
		text = gsub(text, 'NMULTIPLY', L["KEY_NMULTIPLY"])
		text = gsub(text, 'NMINUS', L["KEY_NMINUS"])
		text = gsub(text, 'NPLUS', L["KEY_NPLUS"])
		text = gsub(text, 'NEQUALS', L["KEY_NEQUALS"])

		hotkey:SetText(text)
	end
end

function AB:UpdateAuraCooldown(button, duration)
	local cd = button and button.AuraCooldown
	if not cd then return end

	local oldstate = cd.hideText
	cd.hideText = (not E.db.cooldown.targetAura) or (duration and duration > 1.5) or nil
	if cd.timer and (oldstate ~= cd.hideText) then
		E:Cooldown_TimerUpdate(cd.timer)
	end
end

function AB:SetAuraCooldownDuration(value)
	LAB:SetAuraCooldownDuration(value)
end

function AB:SetAuraCooldowns(enabled)
	local enable, reverse = E.db.cooldown.enable, E.db.actionbar.cooldown.reverse
	LAB:SetAuraCooldowns(enabled and (enable and not reverse) or (not enable and reverse))
end

function AB:ToggleCooldownOptions()
	for button in pairs(LAB.actionButtons) do
		if button._state_type == 'action' then
			local _, duration = button:GetCooldown()
			AB:SetButtonDesaturation(button, duration)
			AB:UpdateAuraCooldown(button, duration)
		end
	end
end

do
	local LCG = E.Libs.CustomGlow
	local isOverlayed = C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed or IsSpellOverlayed
	local ticker
	local active, wanted = {}, {}

	local usableHighlight = {
		[5308] = true, [6572] = true, [6574] = true, [6785] = true, [6787] = true, [7379] = true, [7384] = true,
		[9866] = true, [9867] = true, [11600] = true, [11601] = true, [20658] = true, [20660] = true, [20661] = true,
		[20662] = true, [25234] = true, [25236] = true, [25269] = true, [25288] = true, [27005] = true, [30357] = true,
		[47470] = true, [47471] = true, [48578] = true, [48579] = true, [56815] = true, [57823] = true,
		[307935] = true, [307972] = true, [308044] = true, [308086] = true, [308087] = true,
	}

	local function IsHighlighted(action)
		local spellID = C_ActionBar.GetSpellID(action)
		if not spellID then return end

		if usableHighlight[spellID] then
			local usable, noMana = IsUsableAction(action)
			return usable or noMana
		end

		return isOverlayed(spellID)
	end

	-- The glow settings can stop all effects without changing the action slots.
	hooksecurefunc(E, 'StopAllCustomGlows', function() wipe(active) end)

	local function UpdateSpellOverlay()
		if not AB.db.handleOverlay then return AB.SetupSpellOverlay() end

		local style = E.db.general.customGlow.style
		for _, bar in pairs(AB.handledBars) do
			if bar:IsVisible() and bar:GetEffectiveAlpha() > 0 then
				for _, button in ipairs(bar.buttons) do
					if button:IsVisible() and button._state_type == 'action' and button._state_action then
						if IsHighlighted(button._state_action) then wanted[button] = true end
					end
				end
			end
		end

		for button, previous in next, active do
			if not wanted[button] or previous ~= style then
				LCG.HideOverlayGlow(button, previous)
				active[button] = nil
			end
		end
		for button in next, wanted do
			if not active[button] then
				LCG.ShowOverlayGlow(button)
				active[button] = style
			end
			wanted[button] = nil
		end
	end

	function AB.SetupSpellOverlay()
		if AB.db.handleOverlay and isOverlayed and C_ActionBar and C_ActionBar.GetSpellID then
			if not ticker then
				ticker = C_Timer.NewTicker(0.25, UpdateSpellOverlay)
			end
		elseif ticker then
			ticker:Cancel()
			ticker = nil
			for button, previous in next, active do
				LCG.HideOverlayGlow(button, previous)
				active[button] = nil
			end
		end
	end
end

function AB:SetButtonDesaturation(button, duration)
	if AB.db.desaturateOnCooldown and (duration and duration > 1.5) then
		button.icon:SetDesaturated(true)
		AB:LAB_CooldownDone(button)
	else
		button.icon:SetDesaturated(false)
	end
end

function AB:LAB_MouseUp()
	if self.config.clickOnDown then
		self:GetPushedTexture():SetAlpha(0)
	end
end

function AB:LAB_MouseDown()
	if self.config.clickOnDown then
		self:GetPushedTexture():SetAlpha(1)
	end
end

local keyPressPool = {}

local function KeyPress_OnFinished(anim)
	anim.frame:Hide()
	anim.frame:ClearAllPoints()
	tinsert(keyPressPool, anim.frame)
end

local function KeyPress_Create()
	local frame = CreateFrame('Frame', nil, UIParent)

	local texture = frame:CreateTexture()
	texture:SetTexture([[Interface\Cooldown\star4]])
	texture:SetAlpha(0)
	texture:SetAllPoints()
	texture:SetBlendMode('ADD')
	frame.texture = texture

	local anim = texture:CreateAnimationGroup()
	anim:SetScript('OnFinished', KeyPress_OnFinished)
	anim.frame = frame
	frame.anim = anim

	local alpha = anim:CreateAnimation('Alpha')
	alpha:SetChange(1)
	alpha:SetDuration(0)
	alpha:SetOrder(1)

	frame.scale = anim:CreateAnimation('Scale')
	frame.scale:SetDuration(0.2)
	frame.scale:SetOrder(2)

	frame.rotation = anim:CreateAnimation('Rotation')
	frame.rotation:SetDuration(0.2)
	frame.rotation:SetOrder(2)

	return frame
end

function AB:KeyPress_PreClick()
	if not self:IsVisible() or self:GetEffectiveAlpha() == 0 then return end

	local db = AB.db.keyPressAnimation
	local frame = tremove(keyPressPool) or KeyPress_Create()
	frame.texture:SetVertexColor(db.color.r, db.color.g, db.color.b)
	frame.scale:SetScale(db.scale, db.scale)
	frame.rotation:SetDegrees(db.rotation)
	frame:SetFrameStrata(self:GetFrameStrata())
	frame:SetFrameLevel(self:GetFrameLevel() + 10)
	frame:SetAllPoints(self)
	frame:Show()
	frame.anim:Play()
end

function AB:LAB_ButtonCreated(button)
	-- this fixes Key Down getting the pushed texture stuck
	button:HookScript('OnMouseUp', AB.LAB_MouseUp)
	button:HookScript('OnMouseDown', AB.LAB_MouseDown)
	if E.private.actionbar.keyPressAnimation then
		button:HookScript('PreClick', AB.KeyPress_PreClick)
	end
end

function AB:LAB_ButtonUpdate(button)
	if button.SetBackdropBorderColor then
		local border = (AB.db.equippedItem and button:IsEquipped() and AB.db.equippedItemColor) or E.db.general.bordercolor
		button:SetBackdropBorderColor(border.r, border.g, border.b)
	end
end

function AB:LAB_CooldownDone(button)
	local cd = button.cooldown
	if not cd then return end

	if not cd.cooldownDoneHooked then
		cd:HookScript("OnHide", function(self)
			local parent = self:GetParent()
			if parent and parent.icon then
				parent.icon:SetDesaturated(false)
			end
		end)

		cd.cooldownDoneHooked = true
	end
end

function AB:LAB_CooldownUpdate(button, start, duration)
	if button._state_type == 'action' then
		AB:SetButtonDesaturation(button, duration)
		AB:UpdateAuraCooldown(button, duration)
	end

	if button.cooldown then
		AB:ColorSwipeTexture(button.cooldown, start, duration)
	end
end

function AB:PLAYER_ENTERING_WORLD(event)
	if AB.heldKeys then AB:ReassignBindings() end
	AB:CheckRightActionBarLimits()
	AB:AdjustMaxStanceButtons(event)
	AB:UpdatePet(event)

	if not AB:IsHooked('ShowMultiCastActionBar') and AB:TotemBarEnabled() then
		AB:SecureHook('ShowMultiCastActionBar', 'PositionAndSizeTotemBar')
		AB:PositionAndSizeTotemBar()
	end
end

function AB:RegisterMacro(addon)
	if addon == 'Blizzard_MacroUI' then
		if AB:IsHooked('LoadAddOn') then
			AB:Unhook('LoadAddOn')
		end

		for i = 1, MAX_ACCOUNT_MACROS do
			local button = _G['MacroButton'..i]
			button:HookScript('OnEnter', function(b) AB:BindUpdate(b, 'MACRO') end)
		end
	end
end

function AB:Initialize()
	_G.BINDING_HEADER_ELVUI = E.title

	for _, barNumber in pairs({2, 7, 8, 9, 10}) do
		for slot = 1, 12 do
			_G[format('BINDING_NAME_ELVUIBAR%dBUTTON%d', barNumber, slot)] = format('ActionBar %d Button %d', barNumber, slot)
		end
	end

	if not E.private.actionbar.enable then return end
	AB.Initialized = true

	LAB.RegisterCallback(AB, 'OnButtonUpdate', AB.LAB_ButtonUpdate)
	LAB.RegisterCallback(AB, 'OnButtonCreated', AB.LAB_ButtonCreated)
	LAB.RegisterCallback(AB, 'OnCooldownUpdate', AB.LAB_CooldownUpdate)

	AB.fadeParent = CreateFrame('Frame', 'Elv_ABFade', UIParent)
	AB.fadeParent:SetAlpha(1 - AB.db.globalFadeAlpha)
	AB.fadeParent:RegisterEvent('PLAYER_REGEN_DISABLED')
	AB.fadeParent:RegisterEvent('PLAYER_REGEN_ENABLED')
	AB.fadeParent:RegisterEvent('PLAYER_TARGET_CHANGED')
	RegisterFadeUnitEvent(AB.fadeParent, 'UNIT_SPELLCAST_START', 'player')
	RegisterFadeUnitEvent(AB.fadeParent, 'UNIT_SPELLCAST_STOP', 'player')
	RegisterFadeUnitEvent(AB.fadeParent, 'UNIT_SPELLCAST_CHANNEL_START', 'player')
	RegisterFadeUnitEvent(AB.fadeParent, 'UNIT_SPELLCAST_CHANNEL_STOP', 'player')
	RegisterFadeUnitEvent(AB.fadeParent, 'UNIT_HEALTH', 'player')
	AB.fadeParent:RegisterEvent('PLAYER_FOCUS_CHANGED')
	AB.fadeParent:RegisterEvent('VEHICLE_UPDATE')

	AB.fadeParent:SetScript('OnEvent', AB.FadeParent_OnEvent)

	AB:DisableBlizzard()
	AB:SetupMicroBar()

	for i = 1, 10 do
		AB:CreateBar(i)
	end

	AB:CreateBarPet()
	AB:CreateBarShapeShift()
	AB:CreateVehicleLeave()
	AB:CreateExtraActionBar()
	AB:UpdateButtonSettings()
	AB:UpdatePetCooldownSettings()
	AB:ToggleCooldownOptions()
	AB:LoadKeyBinder()

	if _G.SpellFlyout then
		AB:HookScript(_G.SpellFlyout, 'OnShow', 'SpellFlyout_Update')
		AB:HookScript(_G.SpellFlyout, 'OnHide', 'SpellFlyout_Update')
	end

	if not IsAddOnLoaded('Blizzard_MacroUI') then
		AB:SecureHook('LoadAddOn', 'RegisterMacro')
	else
		AB:RegisterMacro('Blizzard_MacroUI')
	end

	AB:RegisterEvent('PLAYER_ENTERING_WORLD')
	AB:RegisterEvent('UI_SCALE_CHANGED', 'CheckRightActionBarLimits')
	AB:RegisterEvent('DISPLAY_SIZE_CHANGED', 'CheckRightActionBarLimits')
	AB:SecureHook(E, 'SaveMoverPosition', 'CheckRightActionBarLimits')
	AB:SecureHook(E, 'SetMoversPositions', 'CheckRightActionBarLimits')
	AB:SecureHook('MultiActionBar_Update', function()
		AB:CheckRightActionBarLimits()
		AB:UpdatePageBindings()
	end)
	AB:RegisterEvent('UPDATE_BINDINGS', 'ReassignBindings')
	AB:RegisterEvent('CVAR_UPDATE', 'BindingCVarChanged')
	AB:RegisterEvent('UNIT_ENTERED_VEHICLE', 'UpdateVehicleShown')
	AB:RegisterEvent('UNIT_EXITED_VEHICLE', 'UpdateVehicleShown')

	if AB:TotemBarEnabled(true) then
		AB:CreateTotemBar()
	end

	AB:ReassignBindings()

	-- We handle actionbar lock for regular bars, but the lock on PetBar needs to be handled by WoW so make some necessary updates
	E:SetCVar('lockActionBars', (AB.db.lockActionBars == true and 1 or 0))
end

E:RegisterModule(AB:GetName())
