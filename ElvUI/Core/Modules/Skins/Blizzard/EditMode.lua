local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")

local _G = _G
local next = next
local type = type
local unpack = unpack
local hooksecurefunc = hooksecurefunc

local SELECTION_PIECES = { "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner", "TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center" }

local function ActionBarsEnabled()
	return E.private.actionbar.enable
end

local RAID_MOVERS = { "ElvUF_RaidMover", "ElvUF_Raid40Mover" }

local SYSTEM_OWNERS = {
	MinimapCluster = "MinimapMover",
	GameTooltipDefaultContainer = "TooltipMover",
	MirrorTimerContainer = "MirrorTimerMover",
	MicroMenuContainer = "MicrobarMover",
	VehicleSeatIndicator = "VehicleSeatMover",
	MainMenuBarVehicleLeaveButton = "VehicleLeaveButton",
	BuffFrame = "BuffsMover",
	DebuffFrame = "DebuffsMover",
	CastingBarFrame = "ElvUF_PlayerCastbarMover",
	MainMenuBar = ActionBarsEnabled,
	MultiBarBottomLeft = ActionBarsEnabled,
	MultiBarBottomRight = ActionBarsEnabled,
	MultiBarRight = ActionBarsEnabled,
	MultiBarLeft = ActionBarsEnabled,
	MultiBar5 = ActionBarsEnabled,
	MultiBar6 = ActionBarsEnabled,
	MultiBar7 = ActionBarsEnabled,
	PossessActionBar = ActionBarsEnabled,
	StanceBar = "ShiftAB",
	PetActionBarFrame = "PetAB",
	MultiCastActionBarFrame = "TotemBarMover",
	BagsBar = "BagsMover",
	MainStatusTrackingBarContainer = "ExperienceBarMover",
	SecondaryStatusTrackingBarContainer = "ReputationBarMover",
	PlayerFrame = "ElvUF_PlayerMover",
	TargetFrame = "ElvUF_TargetMover",
	TargetFrameToT = "ElvUF_TargetTargetMover",
	FocusFrame = "ElvUF_FocusMover",
	FocusFrameToT = "ElvUF_FocusTargetMover",
	PetFrame = "ElvUF_PetMover",
	PartyFrame = "ElvUF_PartyMover",
	BossTargetFrameContainer = "BossHeaderMover",
	CompactArenaFrame = "ArenaHeaderMover",
	CompactRaidFrameContainer = RAID_MOVERS,
	CompactRaidFrameManager = RAID_MOVERS,
}

local ACCOUNT_SETTING_OWNERS = {
	TargetAndFocus = "ElvUF_TargetMover",
	PetFrame = "ElvUF_PetMover",
	PartyFrames = "ElvUF_PartyMover",
	BossFrames = "BossHeaderMover",
	RaidFrames = RAID_MOVERS,
	RaidFrameManager = RAID_MOVERS,
	ArenaFrames = "ArenaHeaderMover",
	BuffsAndDebuffs = "BuffsMover",
	CastBar = "ElvUF_PlayerCastbarMover",
	StanceBar = "ShiftAB",
	PetActionBarFrame = "PetAB",
	PossessActionBar = ActionBarsEnabled,
	TotemActionBar = "TotemBarMover",
	StatusTrackingBar2 = "ReputationBarMover",
	VehicleLeaveButton = "VehicleLeaveButton",
	HudTooltip = "TooltipMover",
	TimerBars = "MirrorTimerMover",
	VehicleSeatIndicator = "VehicleSeatMover",
}

local function IsOwnedByElvUI(owner)
	if type(owner) == "function" then
		return owner()
	elseif type(owner) == "table" then
		for _, mover in next, owner do
			if E.CreatedMovers[mover] then return true end
		end
		return false
	end

	return E.CreatedMovers[owner] ~= nil
end

local function HideOwnedFrame(frame)
	if frame.elvOwner and IsOwnedByElvUI(frame.elvOwner) then
		frame:Hide()
	end
end

local function UpdateSelectionColor(selection)
	local backdrop = selection.backdrop
	if not backdrop then return end

	for _, key in next, SELECTION_PIECES do
		if selection[key] then selection[key]:SetAlpha(0) end
	end

	local r, g, b
	if selection.isSelected then
		r, g, b = 1, 0.82, 0
	else
		r, g, b = unpack(E.media.rgbvaluecolor)
	end

	backdrop:SetBackdropBorderColor(r, g, b)
	backdrop:SetBackdropColor(r, g, b, GetMouseFocus() == selection and 0.35 or 0.2)
end

local function SkinSelection(selection)
	if not selection or selection.elvSkinned then return end
	selection.elvSkinned = true

	if selection.MouseOverHighlight then
		selection.MouseOverHighlight:SetAlpha(0)
	end

	selection:CreateBackdrop(nil, nil, true)
	selection.backdrop:SetAllPoints()

	if selection.Label then
		selection.Label:FontTemplate(nil, 14, "OUTLINE")
	end

	hooksecurefunc(selection, "ShowHighlighted", UpdateSelectionColor)
	hooksecurefunc(selection, "ShowSelected", UpdateSelectionColor)
	selection:HookScript("OnEnter", UpdateSelectionColor)
	selection:HookScript("OnLeave", UpdateSelectionColor)
	UpdateSelectionColor(selection)
end

local function HandleStepSlider(frame)
	if not frame or frame.elvSkinned then return end
	frame.elvSkinned = true

	if frame.Slider then S:HandleSliderFrame(frame.Slider) end

	if frame.Back then
		S:HandleNextPrevButton(frame.Back, "left")
		frame.Back:Size(16)
	end

	if frame.Forward then
		S:HandleNextPrevButton(frame.Forward, "right")
		frame.Forward:Size(16)
	end
end

local function HandleCheckButton(frame, inScrollFrame)
	if frame and frame.Button and not frame.Button.isSkinned then
		S:HandleCheckBox(frame.Button)
		if inScrollFrame then S:MoveBackdropFillToFrame(frame.Button) end
	end
end

local function HandleDialogButton(button)
	if button and not button.elvSkinned then
		button.elvSkinned = true
		S:HandleButton(button)
	end
end

local function SkinSetting(setting)
	if setting.elvSkinned then return end
	setting.elvSkinned = true

	if setting.Dropdown then
		S:HandleDropDownBox(setting.Dropdown, setting.Dropdown:GetWidth())
	end

	if setting.Slider then
		HandleStepSlider(setting.Slider)
	end

	if setting.Button and setting.Button:IsObjectType("CheckButton") then
		S:HandleCheckBox(setting.Button)
	end
end

local function SkinDialog(dialog)
	if not dialog then return end

	dialog:SetTemplate("Transparent")
	if dialog.Border then dialog.Border:StripTextures() end
	if dialog.CloseButton then S:HandleCloseButton(dialog.CloseButton) end

	for _, key in next, { "AcceptButton", "CancelButton", "SaveAndProceedButton", "ProceedButton" } do
		HandleDialogButton(dialog[key])
	end

	if dialog.LayoutNameEditBox then S:HandleEditBox(dialog.LayoutNameEditBox) end
	HandleCheckButton(dialog.CharacterSpecificLayoutCheckButton)

	local importBox = dialog.ImportBox
	if importBox then
		importBox:StripTextures()
		importBox:CreateBackdrop("Transparent")
		if importBox.ScrollBar then S:HandleScrollBar(importBox.ScrollBar) end
	end
end

local function HideOwnedPreview(account, key, mover)
	local checkButton = account and account.settingsCheckButtons and account.settingsCheckButtons[key]
	if not checkButton or not checkButton.Button or not E:GetMoverHolder(mover) then return end

	checkButton:HookScript("OnShow", function(self) self:Hide() end)
	checkButton:Hide()
	E:LockMethod(checkButton.Button, "SetChecked", false)
end

local function LoadSkin()
	local manager = _G.EditModeManagerFrame
	if not manager then return end

	local account = manager.AccountSettings
	HideOwnedPreview(account, "GroupFinder", "QueueStatusMover")
	HideOwnedPreview(account, "LootFrame", "LootFrameMover")

	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.editMode then return end

	manager:SetTemplate("Transparent")
	if manager.Border then manager.Border:StripTextures() end
	if manager.CloseButton then S:HandleCloseButton(manager.CloseButton) end
	if manager.LayoutDropdown then S:HandleDropDownBox(manager.LayoutDropdown, manager.LayoutDropdown:GetWidth()) end

	HandleCheckButton(manager.ShowGridCheckButton)
	HandleCheckButton(manager.EnableSnapCheckButton)
	HandleCheckButton(manager.EnableAdvancedOptionsCheckButton)

	if manager.GridSpacingSlider then HandleStepSlider(manager.GridSpacingSlider.Slider) end

	HandleDialogButton(manager.SaveChangesButton)
	HandleDialogButton(manager.RevertAllChangesButton)

	local container = account and account.SettingsContainer
	if container then
		if container.BorderArt then container.BorderArt:StripTextures() end
		container:CreateBackdrop("Transparent")
		if container.ScrollBar then S:HandleSirusScrollBar(container.ScrollBar) end

		for key, owner in next, ACCOUNT_SETTING_OWNERS do
			local checkButton = container[key]
			if checkButton then
				checkButton.elvOwner = owner
				checkButton:HookScript("OnShow", HideOwnedFrame)
				HideOwnedFrame(checkButton)
			end
		end
	end

	for _, checkButton in next, (account and account.settingsCheckButtons) or {} do
		HandleCheckButton(checkButton, true)
	end

	for _, system in next, manager.registeredSystemFrames or {} do
		SkinSelection(system.Selection)
	end

	for name, owner in next, SYSTEM_OWNERS do
		local system = _G[name]
		local selection = system and system.Selection
		if selection then
			selection.elvOwner = owner
			selection:HookScript("OnShow", HideOwnedFrame)
			HideOwnedFrame(selection)
		end
	end

	for _, name in next, { "EditModeNewLayoutDialog", "EditModeImportLayoutDialog", "EditModeImportLayoutLinkDialog", "EditModeUnsavedChangesDialog" } do
		SkinDialog(_G[name])
	end

	local settingsDialog = _G.EditModeSystemSettingsDialog
	if settingsDialog then
		SkinDialog(settingsDialog)

		if settingsDialog.Buttons and settingsDialog.Buttons.RevertChangesButton then
			HandleDialogButton(settingsDialog.Buttons.RevertChangesButton)
		end

		hooksecurefunc(settingsDialog, "UpdateSettings", function(self)
			for _, child in next, { self.Settings:GetChildren() } do
				SkinSetting(child)
			end
		end)

		hooksecurefunc(settingsDialog, "UpdateExtraButtons", function(self)
			for _, child in next, { self.Buttons:GetChildren() } do
				if child:IsObjectType("Button") then
					HandleDialogButton(child)
				end
			end
		end)
	end
end

S:AddCallback("Skin_EditMode", LoadSkin)
