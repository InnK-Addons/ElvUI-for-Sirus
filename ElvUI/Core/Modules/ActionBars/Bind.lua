local E, L, V, P, G = unpack(ElvUI)
local AB = E:GetModule('ActionBars')
local S = E:GetModule('Skins')

local _G = _G
local tonumber = tonumber
local next, format = next, format

local CreateFrame = CreateFrame
local GameTooltip = GameTooltip
local GameTooltip_Hide = GameTooltip_Hide
local GetBindingKey = GetBindingKey
local GetCurrentBindingSet = GetCurrentBindingSet
local GetMacroInfo = GetMacroInfo
local InCombatLockdown = InCombatLockdown
local IsAltKeyDown = IsAltKeyDown
local IsControlKeyDown = IsControlKeyDown
local IsShiftKeyDown = IsShiftKeyDown
local SetBinding = SetBinding
local UIParent = UIParent

local LoadBindings, SaveBindings = LoadBindings, SaveBindings

local CHARACTER_SPECIFIC_KEYBINDING_TOOLTIP = CHARACTER_SPECIFIC_KEYBINDING_TOOLTIP
local CHARACTER_SPECIFIC_KEYBINDINGS = CHARACTER_SPECIFIC_KEYBINDINGS

local bind = CreateFrame('Frame', 'ElvUI_KeyBinder', E.UIParent)
AB.KeyBinder = bind

function AB:ActivateBindMode()
	if not bind.Popup or InCombatLockdown() then return end

	bind.active = true
	AB:UpdatePageBindings()
	E:StaticPopupSpecial_Show(bind.Popup)
	bind:RegisterEvent('PLAYER_REGEN_DISABLED')
end

function AB:DeactivateBindMode(save)
	if save then
		SaveBindings(GetCurrentBindingSet())
		E:Print(L["Binds Saved"])
	else
		LoadBindings(GetCurrentBindingSet())
		E:Print(L["Binds Discarded"])
	end

	bind.active = false
	AB:UpdatePageBindings()
	self:BindHide()
	bind:UnregisterEvent('PLAYER_REGEN_DISABLED')
	E:StaticPopupSpecial_Hide(bind.Popup)
	AB.bindingsChanged = false
end

function AB:BindHide()
	bind.name = nil
	GameTooltip.handlingBinds = nil
	bind:ClearAllPoints()
	bind:Hide()
	GameTooltip:Hide()
end

local function BindingTarget(button, kind)
	if kind == 'MACRO' then
		local id = button.selectionIndex or button:GetID()
		if _G.MacroFrame.selectedTab == 2 then id = id + _G.MAX_ACCOUNT_MACROS end
		local name = GetMacroInfo(id)
		if name then return name, 'MACRO '..name end
	elseif kind == 'MICRO' then
		return button.tooltipText, button.commandName
	elseif kind == 'BAG' then
		if button.itemID and button.name then return button.name, 'ITEM item:'..button.itemID end
	else
		local name = button:GetName()
		if not name then return end
		if button == _G.MultiCastSummonSpellButton then
			return name, button.buttonType..button:GetID()
		end

		local command = button.keyBoundTarget or button.commandName
		if command then return name, command end

		local action = tonumber(button.action)
		if not action then return end
		if name == 'ExtraActionButton1' then return name, 'EXTRAACTIONBUTTON1' end

		local index = 1 + (action - 1) % 12
		if action < 25 or action > 72 then return name, 'ACTIONBUTTON'..index end
		if action > 60 then return name, 'MULTIACTIONBAR1BUTTON'..index end
		if action > 48 then return name, 'MULTIACTIONBAR2BUTTON'..index end
		if action > 36 then return name, 'MULTIACTIONBAR4BUTTON'..index end
		return name, 'MULTIACTIONBAR3BUTTON'..index
	end
end

function AB:BindListener(key)
	if not bind.active or not bind:IsShown() or not bind.name or InCombatLockdown() then return end
	if key == 'LSHIFT' or key == 'RSHIFT' or key == 'LCTRL' or key == 'RCTRL'
	or key == 'LALT' or key == 'RALT' or key == 'UNKNOWN' then return end

	local button, kind = bind.button, bind.spellmacro
	local name, command = BindingTarget(button, kind)
	if not command or not name then return self:BindHide() end
	if kind and command ~= bind.command then return self:BindUpdate(button, kind) end

	AB.bindingsChanged = true
	if key == 'ESCAPE' then
		for _, binding in next, { GetBindingKey(command) } do
			SetBinding(binding)
		end

		E:Print(format(L["All keybindings cleared for |cff00ff00%s|r."], name))
	else
		if key == 'MiddleButton' then key = 'BUTTON3' end
		if key:find('Button%d') then key = key:upper() end

		local alt = IsAltKeyDown() and 'ALT-' or ''
		local ctrl = IsControlKeyDown() and 'CTRL-' or ''
		local shift = IsShiftKeyDown() and 'SHIFT-' or ''

		SetBinding(alt..ctrl..shift..key, command)
		E:Print(alt..ctrl..shift..key..L[" |cff00ff00bound to |r"]..name..'.')
	end

	self:BindUpdate(button, kind)
	if kind ~= 'MACRO' then GameTooltip:Hide() end
end

function AB:DisplayBindings(tt)
	tt:SetOwner(bind, 'ANCHOR_TOP')
	tt:Point('BOTTOM', bind, 'TOP', 0, 1)
	tt:AddLine(bind.name, 1, 1, 1)

	local bindings = { GetBindingKey(bind.command) }
	local numBinds = #bindings
	if numBinds == 0 then
		tt:AddLine(L["No bindings set."], .6, .6, .6)
	else
		tt:AddDoubleLine(L["Binding"], L["Key"], .6, .6, .6, .6, .6, .6)

		for i = 1, numBinds do
			tt:AddDoubleLine(L["Binding"]..i, bindings[i], 1, 1, 1)
		end
	end

	tt:Show()
end

function AB:ShowBinds()
	if self.handlingBinds then
		AB:DisplayBindings(self)

		self.handlingBinds = nil
	end
end

function AB:BindTooltip(trigger)
	if trigger then -- this is needed for some tooltip magic, also it helps show a tooltip when a spell isnt there
		GameTooltip:AddLine(L["Trigger"])
		GameTooltip:Show()
		GameTooltip.handlingBinds = true
	else
		AB:DisplayBindings(GameTooltip)
	end
end

function AB:BindUpdate(button, spellmacro)
	if not bind.active or InCombatLockdown() or button.isFlyout or button.isFlyoutButton then return end

	local name, command = BindingTarget(button, spellmacro)
	if not name or not command then
		if bind:IsShown() then self:BindHide() end
		return
	end

	bind.button = button
	bind.spellmacro = spellmacro
	bind.name = name
	bind.command = command
	bind:ClearAllPoints()
	bind:SetAllPoints(button)
	bind:Show()

	_G.ShoppingTooltip1:Hide()
	AB:BindTooltip(spellmacro ~= 'MACRO')
end

function AB:ChangeBindingProfile()
	if bind.Popup.perCharCheck:GetChecked() then
		LoadBindings(2)
		SaveBindings(2)
	else
		LoadBindings(1)
		SaveBindings(1)
	end
end

function AB:LoadKeyBinder()
	bind:SetFrameStrata('DIALOG')
	bind:SetFrameLevel(99)
	bind:EnableMouse(true)
	bind:EnableKeyboard(true)
	bind:EnableMouseWheel(true)
	bind.texture = bind:CreateTexture()
	bind.texture:SetAllPoints(bind)
	bind.texture:SetTexture(0, 0, 0, .25)
	bind:Hide()

	AB:SecureHook(GameTooltip, 'Hide', AB.ShowBinds) -- helper for BindTooltip

	bind:SetScript('OnEnter', function(b) local db = b.button:GetParent().db if db and db.mouseover then AB:Button_OnEnter(b.button) end end)
	bind:SetScript('OnLeave', function(b) AB:BindHide() local db = b.button:GetParent().db if db and db.mouseover then AB:Button_OnLeave(b.button) end end)
	bind:SetScript('OnEvent', function() AB:DeactivateBindMode(false) end)
	bind:SetScript('OnKeyUp', function(_, key) self:BindListener(key) end)
	bind:SetScript('OnMouseUp', function(_, key) self:BindListener(key) end)
	bind:SetScript('OnMouseWheel', function(_, delta) if delta>0 then self:BindListener('MOUSEWHEELUP') else self:BindListener('MOUSEWHEELDOWN') end end)

	local function buttonOnEnter(b) AB:BindUpdate(b) end
	for b in next, self.handledbuttons do
		if b:IsProtected() and b:IsObjectType('CheckButton') then
			b:HookScript('OnEnter', buttonOnEnter)
		end
	end

	--Special Popup
	local Popup = CreateFrame('Frame', 'ElvUIBindPopupWindow', UIParent)
	Popup:SetFrameStrata('DIALOG')
	Popup:EnableMouse(true)
	Popup:SetMovable(true)
	Popup:SetFrameLevel(99)
	Popup:SetClampedToScreen(true)
	Popup:Size(360, 130)
	Popup:SetTemplate('Transparent')
	Popup:SetScript('OnMouseDown', Popup.StartMoving)
	Popup:SetScript('OnMouseUp', Popup.StopMovingOrSizing)
	Popup:Hide()

	bind.Popup = Popup

	Popup.header = CreateFrame('Button', 'ElvUIBindPopupWindowHeader', Popup, 'UIPanelButtonTemplate')
	Popup.header:Size(100, 25)
	Popup.header:Point('CENTER', Popup, 'TOP')
	Popup.header:RegisterForClicks('AnyUp', 'AnyDown')
	Popup.header:SetScript('OnMouseDown', function() Popup:StartMoving() end)
	Popup.header:SetScript('OnMouseUp', function() Popup:StopMovingOrSizing() end)
	Popup.header:SetText('Key Binds')

	Popup.desc = Popup:CreateFontString('ElvUIBindPopupWindowDescription', 'ARTWORK')
	Popup.desc:SetFontObject('GameFontHighlight')
	Popup.desc:SetJustifyV('TOP')
	Popup.desc:SetJustifyH('LEFT')
	Popup.desc:Point('TOPLEFT', 18, -32)
	Popup.desc:Point('BOTTOMRIGHT', -18, 48)
	Popup.desc:SetText(L["BINDINGS_HELP"])

	Popup.save = CreateFrame('Button', 'ElvUIBindPopupWindowSaveButton', Popup, 'OptionsButtonTemplate')
	Popup.save:SetText(L["Save"])
	Popup.save:Width(150)
	Popup.save:SetScript('OnClick', function() AB:DeactivateBindMode(true) end)

	Popup.discard = CreateFrame('Button', 'ElvUIBindPopupWindowDiscardButton', Popup, 'OptionsButtonTemplate')
	Popup.discard:Width(150)
	Popup.discard:SetText(L["Discard"])
	Popup.discard:SetScript('OnClick', function() AB:DeactivateBindMode(false) end)

	Popup.perCharCheck = CreateFrame('CheckButton', 'ElvUIBindPopupWindowCheckButton', Popup, 'UICheckButtonTemplate')
	_G[Popup.perCharCheck:GetName()..'Text']:SetText(CHARACTER_SPECIFIC_KEYBINDINGS)
	Popup.perCharCheck:SetScript('OnLeave', GameTooltip_Hide)
	Popup.perCharCheck:SetScript('OnShow', function(checkBtn) checkBtn:SetChecked(GetCurrentBindingSet() == 2) end)
	Popup.perCharCheck:SetScript('OnClick', function()
		if AB.bindingsChanged then
			E:StaticPopup_Show('CONFIRM_LOSE_BINDING_CHANGES')
		else
			AB:ChangeBindingProfile()
		end
	end)

	Popup.perCharCheck:SetScript('OnEnter', function(checkBtn)
		_G.GameTooltip:SetOwner(checkBtn, 'ANCHOR_RIGHT')
		_G.GameTooltip:SetText(CHARACTER_SPECIFIC_KEYBINDING_TOOLTIP, nil, nil, nil, nil, 1)
	end)

	--position buttons
	Popup.perCharCheck:Point('BOTTOMLEFT', Popup.discard, 'TOPLEFT', 0, 2)
	Popup.save:Point('BOTTOMRIGHT', -14, 10)
	Popup.discard:Point('BOTTOMLEFT', 14, 10)

	S:HandleCheckBox(Popup.perCharCheck)
	S:HandleButton(Popup.discard)
	S:HandleButton(Popup.header)
	S:HandleButton(Popup.save)
end