local E, L, V, P, G = unpack(ElvUI)
local M = E:GetModule('Minimap')
local AB = E:GetModule('ActionBars')
local LSM = E.Libs.LSM

local _G = _G
local next = next
local sort = sort
local ipairs = ipairs
local unpack = unpack
local tinsert = tinsert
local hooksecurefunc = hooksecurefunc
local utf8sub = utf8.sub

local CloseAllWindows = CloseAllWindows
local CloseMenus = CloseMenus
local CreateFrame = CreateFrame
local GetInstanceInfo = _G.GetInstanceInfo
local GetMinimapZoneText = GetMinimapZoneText
local GetZonePVPInfo = GetZonePVPInfo
local HideUIPanel = HideUIPanel
local InCombatLockdown = InCombatLockdown
local IsShiftKeyDown = IsShiftKeyDown
local PlaySound = PlaySound
local ShowUIPanel = ShowUIPanel
local ToggleFrame = ToggleFrame
local UIParent = UIParent
local EasyMenu = EasyMenu


local MinimapCluster = _G.MinimapCluster
local Minimap = _G.Minimap

local IconParents = {}
local IconPoints = {}
local LOCATION_HEIGHT = 22

--Create the minimap micro menu
local menuFrame = CreateFrame('Frame', 'MinimapRightClickMenu', E.UIParent, 'UIDropDownMenuTemplate')
local menuList = {
	{ text = _G.CHARACTER_BUTTON, microOffset = 'CharacterMicroButton', func = function() _G.ToggleCharacter('PaperDollFrame') end },
	{ text = _G.SPELLBOOK_ABILITIES_BUTTON, microOffset = 'SpellbookMicroButton', func = function() ToggleFrame(_G.SpellBookFrame) end },
	{ text = _G.TIMEMANAGER_TITLE, func = _G.ToggleTimeManager, icon = [[Interface\ICONS\INV_Misc_PocketWatch_01]], cropIcon = 2 },
	{ text = _G.CHAT_CHANNELS, func = function() _G.ToggleFriendsFrame(3) end, icon = [[Interface\ChatFrame\UI-ChatIcon-Chat-Up]], cropIcon = 1 },
	{ text = _G.SOCIAL_BUTTON, func = function() _G.ToggleFriendsFrame(1) end, icon = [[Interface\FriendsFrame\PlusManz-PlusManz]], cropIcon = 10 },
	{ text = _G.TALENTS_BUTTON, microOffset = 'TalentMicroButton', func = _G.ToggleTalentFrame },
	{ text = _G.GUILD, microOffset = 'SocialsMicroButton', func = _G.ToggleGuildFrame },
	{ text = _G.ACHIEVEMENT_BUTTON, microOffset = 'AchievementMicroButton', func = _G.ToggleAchievementFrame, icon = E.Media.Textures.GoldCoins },
	{ text = _G.LFG_TITLE, microOffset = 'LFDMicroButton', func = _G.ToggleLFDParentFrame },
	{ text = L["Calendar"], func = function() _G.GameTimeFrame:Click() end, icon = [[Interface\Calendar\MeetingIcon]], cropIcon = 1 },
	{ text = _G.BATTLEFIELD_MINIMAP, func = _G.ToggleBattlefieldMinimap, icon = [[Interface\ICONS\Inv_Misc_Map_01]], cropIcon = 1 },
	{ text = _G.LOOKING_FOR_RAID, func = _G.ToggleRaidBrowser, icon = [[Interface\LFGFrame\LFGIcon-Raid]], cropIcon = 1 },
	{ text = _G.QUEST_LOG, microOffset = 'QuestLogMicroButton', func = function() ToggleFrame(_G.QuestLogFrame) end },
}

if E.mylevel >= _G.SHOW_PVP_LEVEL then
	tinsert(menuList, { text = _G.PLAYER_V_PLAYER, microOffset = 'PVPMicroButton', func = function() _G.TogglePVPUI() end })
end

if _G.GetNumCompanions('MOUNT') > 0 or _G.GetNumCompanions('CRITTER') > 0 then
	tinsert(menuList, { text = _G.MOUNTS..' & '.._G.COMPANIONS, func = function() _G.ToggleCollectionsJournal(_G.COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS) end, icon = [[Interface\ICONS\ability_mount_ridinghorse]], cropIcon = 2 })
end

sort(menuList, function(a, b) if a and b and a.text and b.text then return a.text < b.text end end)

tinsert(menuList, {
	text = _G.MAINMENU_BUTTON,
	microOffset = 'MainMenuMicroButton',
	func = function()
		if not _G.GameMenuFrame:IsShown() then
			local settings = _G.SettingsPanel
			if settings:IsShown() then
				settings:Close(true)
				if settings:IsShown() then return end
			end

			CloseMenus()
			CloseAllWindows()
			PlaySound(850) -- IG_MAINMENU_OPEN
			ShowUIPanel(_G.GameMenuFrame)
		else
			PlaySound(854) -- IG_MAINMENU_QUIT
			HideUIPanel(_G.GameMenuFrame)

			_G.MainMenuMicroButton:SetNormal()
		end
	end
})

tinsert(menuList, { text = _G.HELP_BUTTON, microOffset = 'HelpMicroButton', bottom = true, func = function() _G.ToggleHelpFrame() end, icon = [[Interface\HelpFrame\OpenTicketIcon]], cropIcon = 8 })

M.RightClickMenu = menuFrame
M.RightClickMenuList = menuList

function M:SetScale(frame, scale)
	frame:SetScale(scale)
end

function M:HandleTrackingButton(cluster)
	local tracking = _G.MiniMapTracking
	if not tracking then return end

	M:SaveIconParent(tracking)

	if cluster then
		M:SetIconParent(tracking)
		M:SetScale(tracking, 1)

		tracking:ClearAllPoints()
		tracking:SetPoint('LEFT', M.ClusterHolder, 'LEFT', E:PixelSize(1, tracking), 0)

		return
	end

	tracking:ClearAllPoints()

	local hidden = not Minimap:IsShown()
	if hidden or E.private.general.minimap.hideTracking then
		tracking:Point('TOP', UIParent, 'BOTTOM') -- retail cant hide the parent otherwise the menu will error
	else
		local scale, position, xOffset, yOffset = M:GetIconSettings('tracking')

		tracking:Point(position, Minimap, xOffset, yOffset)
		M:SetScale(tracking, scale)

		if _G.MiniMapTrackingButtonBorder then
			_G.MiniMapTrackingButtonBorder:Hide()
		end

		if _G.MiniMapTrackingBorder then
			_G.MiniMapTrackingBorder:Hide()
		end

		if _G.MiniMapTrackingBackground then
			_G.MiniMapTrackingBackground:Hide()
		end

		if tracking.Button and not tracking.template then
			tracking:SetTemplate()
		end

		if _G.MiniMapTrackingIcon then
			_G.MiniMapTrackingIcon:SetDrawLayer('ARTWORK')
			_G.MiniMapTrackingIcon:SetTexCoords()
			_G.MiniMapTrackingIcon:SetInside()
		end
	end
end

function M:ADDON_LOADED(event, addon)
	if addon == 'Blizzard_TimeManager' then
		M:UnregisterEvent(event)
		_G.TimeManagerClockButton:Kill()
	end
end

function M:Minimap_OnShow()
	M:UpdateIcons()
end

function M:Minimap_OnHide()
	if not M.hiddenForCombat then M:UpdateIcons() end
end

function M:Minimap_OnEnter()
	M:Minimap_EnterLeave(self, true)
end

function M:Minimap_OnLeave()
	M:Minimap_EnterLeave(self)
end

function M:Minimap_EnterLeave(minimap, show)
	if M.db.locationText == 'MOUSEOVER' and M.db.clusterDisable then
		minimap.location:SetShown(show)
	end
end

function M:Minimap_OnMouseDown(btn)
	menuFrame:Hide()

	local position = M.MapHolder.mover:GetPoint()
	if btn == 'MiddleButton' or (btn == 'RightButton' and IsShiftKeyDown()) then
		if not E:AlertCombat() then
			EasyMenu(menuList, menuFrame, 'cursor', position:match('LEFT') and 0 or -160, 0, 'MENU')
			menuFrame:Show()

			PlaySound('UChatScrollButton')
		end
	elseif btn == 'RightButton' then
		local button = _G.MiniMapTrackingButton
		if button then
			if E.private.general.minimap.hideTracking then
				_G.MenuUtil.CreateContextMenu(self, button.menuGenerator)
			else
				button:SetMenuOpen(not button:IsMenuOpen())
			end
		end
	else
		_G.Minimap_OnClick(self)
	end
end

function M:Minimap_OnMouseWheel(d)
	local zoomIn = _G.MinimapZoomIn
	local zoomOut = _G.MinimapZoomOut

	if d > 0 then
		zoomIn:Click()
	elseif d < 0 then
		zoomOut:Click()
	end
end

function M:GetLocTextColor()
	local pvpType = GetZonePVPInfo()
	if pvpType == 'arena' then
		return 0.84, 0.03, 0.03
	elseif pvpType == 'friendly' then
		return 0.05, 0.85, 0.03
	elseif pvpType == 'contested' then
		return 0.9, 0.85, 0.05
	elseif pvpType == 'hostile' then
		return 0.84, 0.03, 0.03
	elseif pvpType == 'sanctuary' then
		return 0.035, 0.58, 0.84
	elseif pvpType == 'combat' then
		return 0.84, 0.03, 0.03
	else
		return 0.9, 0.85, 0.05
	end
end

function M:Update_ZoneText()
	if E.db.general.minimap.locationText == 'HIDE' then return end

	Minimap.location:SetText(utf8sub(GetMinimapZoneText(), 1, 46))
	Minimap.location:SetTextColor(M:GetLocTextColor())
end

function M:LocationPanel_OnUpdate(elapsed)
	self.elapsed = (self.elapsed or 0) + elapsed
	if self.elapsed < 0.1 then return end
	self.elapsed = 0

	local x, y = E:GetPlayerMapPos()
	if x and y then
		self.coordX.text:SetFormattedText(self.coordFormat, x * 100)
		self.coordY.text:SetFormattedText(self.coordFormat, y * 100)
	else
		self.coordX.text:SetText('-')
		self.coordY.text:SetText('-')
	end
end

function M:CreateLocationBox(parent)
	local box = CreateFrame('Frame', nil, parent)
	box:SetTemplate('Transparent')

	box.text = box:CreateFontString(nil, 'OVERLAY')
	box.text:SetAllPoints()

	return box
end

function M:UpdateLocationPanel(font, size, outline)
	local panel, location = M.LocationPanel, Minimap.location
	local above = M.db.clusterDisable and M.db.locationText == 'ABOVE'
	panel:SetShown(above)

	location:ClearAllPoints()
	if not above then
		location:Point('TOP', Minimap, 0, -2)
		location:Width(E.MinimapSize)
		panel:SetScript('OnUpdate', nil)
		return
	end

	local zone, coords = panel.zone, M.db.locationCoords and E.MinimapSize >= 112
	location:SetAllPoints(zone)
	panel.coordX:SetShown(coords)
	panel.coordY:SetShown(coords)

	zone:ClearAllPoints()
	if coords then
		local gap = E.PixelMode and -1 or 1
		zone:Point('TOPLEFT', panel.coordX, 'TOPRIGHT', gap, 0)
		zone:Point('BOTTOMRIGHT', panel.coordY, 'BOTTOMLEFT', -gap, 0)

		panel.coordX.text:FontTemplate(font, size, outline)
		panel.coordY.text:FontTemplate(font, size, outline)
		panel.coordFormat = '%.'..M.db.locationDigits..'f'
		M.LocationPanel_OnUpdate(panel, 0.1)
		panel:SetScript('OnUpdate', M.LocationPanel_OnUpdate)
	else
		zone:SetAllPoints()
		panel:SetScript('OnUpdate', nil)
	end
end

local function CancelMinimapTimer()
	if M.fadeTimer then
		M:CancelTimer(M.fadeTimer)
		M.fadeTimer = nil
	end
end

local function HideMinimap()
	CancelMinimapTimer()
	if not MinimapCluster:IsShown() or (InCombatLockdown() and MinimapCluster:IsProtected()) then return end

	M.hiddenForCombat = true
	MinimapCluster:Hide()
end

local function ShowMinimap()
	M.fadeTimer = nil
	if not M.hiddenForCombat or InCombatLockdown() then return end

	M.hiddenForCombat = nil
	MinimapCluster:Show()
	if M.db.hideInCombat then
		E:UIFrameFadeIn(MinimapCluster, 0.5, 0, 1)
	end
end

local function CombatEnded()
	CancelMinimapTimer()
	if M.hiddenForCombat then
		M.fadeTimer = M:ScheduleTimer(ShowMinimap, M.db.fadeInDelay)
	end
end

function M:UpdateCombatHide()
	if M.db.hideInCombat then
		E:RegisterEventForObject('PLAYER_REGEN_DISABLED', M, HideMinimap)
		E:RegisterEventForObject('PLAYER_REGEN_ENABLED', M, CombatEnded)
		if InCombatLockdown() then HideMinimap() end
	else
		E:UnregisterEventForObject('PLAYER_REGEN_DISABLED', M, HideMinimap)
		E:UnregisterEventForObject('PLAYER_REGEN_ENABLED', M, CombatEnded)
		CancelMinimapTimer()
		if M.hiddenForCombat then
			if InCombatLockdown() then
				M:RegisterEvent('PLAYER_REGEN_ENABLED', 'RestoreClusterSize')
			else
				ShowMinimap()
			end
		end
	end
end

do
	local isResetting
	local function ResetZoom()
		Minimap:SetZoom(0)

		local zoomIn = _G.MinimapZoomIn
		local zoomOut = _G.MinimapZoomOut

		zoomIn:Enable() -- Reset enabled state of buttons
		zoomOut:Disable()

		isResetting = false
	end

	local function SetupZoomReset()
		if E.db.general.minimap.resetZoom.enable and not isResetting then
			isResetting = true

			E:Delay(M.db.resetZoom.time, ResetZoom)
		end
	end

	hooksecurefunc(Minimap, 'SetZoom', SetupZoomReset)
end

function M:GetIconSettings(button)
	local defaults = P.general.minimap.icons[button]
	local profile = M.db.icons[button]

	return profile.scale or defaults.scale, profile.position or defaults.position, profile.xOffset or defaults.xOffset, profile.yOffset or defaults.yOffset
end

function M:SaveIconParent(frame)
	if not IconParents[frame] then -- only want the first one
		IconParents[frame] = frame:GetParent()

		if frame:GetNumPoints() > 0 then
			IconPoints[frame] = { frame:GetPoint() }
		end
	end
end

function M:SetIconParent(frame)
	local parent = IconParents[frame]
	if parent then -- this is unlikely
		frame:SetParent(parent)
	end
end

function M:RestoreIcon(frame)
	M:SetIconParent(frame)

	local point = IconPoints[frame]
	if point then
		frame:ClearAllPoints()
		frame:SetPoint(unpack(point))
	end

	M:SetScale(frame, 1)
end

function M:HandleDifficulty(difficulty, cluster, hidden)
	if not difficulty then return end

	if not difficulty.classicArt then
		difficulty.classicArt = true
		difficulty:SetSize(38, 46)
		if difficulty.Background then difficulty.Background:Kill() end
		if difficulty.Border then difficulty.Border:Kill() end
	end

	local text = _G.MiniMapInstanceDifficultyText or difficulty.Text
	if text then
		text:FontTemplate(LSM:Fetch("font", E.db.general.minimap.locationFont), E.db.general.minimap.locationFontSize, E.db.general.minimap.locationFontOutline)
		text:SetTextColor(1, 1, 1)
	end

	if cluster then
		difficulty:ClearAllPoints()
		difficulty:SetPoint('TOPRIGHT', MinimapCluster, 0, -25)
		M:SetIconParent(difficulty)
		M:SetScale(difficulty, 1)
	elseif hidden then
		difficulty:SetParent(E.HiddenFrame)
	else
		local scale, position, xOffset, yOffset = M:GetIconSettings('difficulty')
		difficulty:ClearAllPoints()
		difficulty:Point(position, Minimap, xOffset, yOffset)
		M:SetIconParent(difficulty)
		M:SetScale(difficulty, scale)
	end
end

function M:UpdateIcons()
	local gameTime = _G.GameTimeFrame
	local mailFrame = _G.MiniMapMailFrame
	local difficulty = _G.MiniMapInstanceDifficulty

	if not next(IconParents) then
		if gameTime then M:SaveIconParent(gameTime) end
		if mailFrame then M:SaveIconParent(mailFrame) end
		if difficulty then M:SaveIconParent(difficulty) end
	end

	local noCluster = E.db.general.minimap.clusterDisable
	if not noCluster then
		if M.ClusterHolder then
			E:EnableMover(M.ClusterHolder.mover.name)
		end

		if difficulty then M:HandleDifficulty(difficulty, true) end

		M:HandleTrackingButton(true)

		if gameTime then M:RestoreIcon(gameTime) end
		if mailFrame then M:RestoreIcon(mailFrame) end
	else
		if M.ClusterHolder then
			E:DisableMover(M.ClusterHolder.mover.name)
		end

		M:HandleTrackingButton()

		local hidden = not Minimap:IsShown()
		if gameTime then
			if hidden or E.private.general.minimap.hideCalendar then
				gameTime:SetParent(E.HiddenFrame)
			else
				local scale, position, xOffset, yOffset = M:GetIconSettings('calendar')
				gameTime:ClearAllPoints()
				gameTime:Point(position, Minimap, xOffset, yOffset)
				gameTime:SetParent(Minimap)
				gameTime:OffsetFrameLevel(2, _G.MinimapBackdrop)
				M:SetIconParent(gameTime)
				M:SetScale(gameTime, scale)
			end
		end

		if mailFrame then
			if hidden then
				mailFrame:SetParent(E.HiddenFrame)
			else
				local scale, position, xOffset, yOffset = M:GetIconSettings('mail')
				mailFrame:ClearAllPoints()
				mailFrame:Point(position, Minimap, xOffset, yOffset)
				M:SetIconParent(mailFrame)
				M:SetScale(mailFrame, scale)
			end
		end

		if difficulty then
			M:HandleDifficulty(difficulty, false, hidden)
		end
	end
end

function M:UpdateSettings()
	if not M.Initialized then return end

	local noCluster = M.db.clusterDisable
	E.MinimapSize = M.db.size or Minimap:GetWidth()

	-- handle the icons placed around the minimap (also the cluster)
	M:UpdateIcons()

	local panel, holder = _G.MinimapPanel, M.MapHolder
	panel:SetShown(E.db.datatexts.panels.MinimapPanel.enable)

	local locationFont, locationSize, locationOutline = LSM:Fetch('font', M.db.locationFont), M.db.locationFontSize, M.db.locationFontOutline
	M:UpdateLocationPanel(locationFont, locationSize, locationOutline)
	M:UpdateCombatHide()

	local joinPanel = E:Scale(1)
	local aboveSize = M.LocationPanel:IsShown() and (E:Scale(LOCATION_HEIGHT) - joinPanel) or 0
	local mmOffset = E.PixelMode and 1 or 3
	local mmScale = M.db.scale
	Minimap:ClearAllPoints()
	Minimap:Point('TOPRIGHT', holder, -mmOffset / mmScale, -mmOffset / mmScale - aboveSize)
	Minimap:Size(E.MinimapSize)

	local mWidth, mHeight = Minimap:GetSize()
	local bWidth, bHeight = E:Scale(E.PixelMode and 2 or 6), E:Scale(E.PixelMode and 2 or 8)
	local panelSize = (panel:IsShown() and panel:GetHeight()) or E:Scale(E.PixelMode and 1 or -1)
	local HEIGHT, WIDTH = (mHeight * mmScale) + (panelSize - joinPanel) + aboveSize * mmScale, mWidth * mmScale
	holder:SetSize(WIDTH + bWidth, HEIGHT + bHeight)

	if Minimap.location then
		Minimap.location:FontTemplate(locationFont, locationSize, locationOutline)
		M:Update_ZoneText()
		Minimap.location:SetShown(noCluster and (M.db.locationText == 'SHOW' or M.db.locationText == 'ABOVE'))
	end

	local classicBorder = _G.MinimapBorder and _G.MinimapBorder:GetTexture() and _G.MinimapBorder
	local compassBorder = _G.MinimapCompassTexture
	if classicBorder then
		classicBorder:ClearAllPoints()
		classicBorder:SetPoint('TOPRIGHT', Minimap, 0, 0)
		classicBorder:SetTexCoord(0.165, 0.945, 0.125, 0.90)

		if compassBorder then
			compassBorder:SetAlpha(0)
		end
	end

	local compass = classicBorder or compassBorder
	if M.db.circle then
		Minimap.backdrop:Hide()

		if compass then
			compass:Show()

			if not classicBorder then
				compass:Size(M.db.size, M.db.size * 1.05)
			else
				compass:Size(M.db.size)
			end
		end
	else
		Minimap.backdrop:Show()

		if compass then
			compass:Hide()

			if not classicBorder then
				compass:Size(215, 226)
			else
				compass:Size(192, 192)
			end
		end
	end

	if _G.MiniMapMailIcon then
		_G.MiniMapMailIcon:SetTexture(E.Media.MailIcons[M.db.icons.mail.texture] or E.Media.MailIcons.Mail3)
		_G.MiniMapMailIcon:SetTexCoord(0, 1, 0, 1)
		_G.MiniMapMailIcon:Size(20)
	end

	local setScale = MinimapCluster.SetScaleBase or MinimapCluster.SetScale
	setScale(MinimapCluster, mmScale)

	local height, width = 20 * mmScale, mWidth
	M.ClusterHolder:SetSize(width, height)
	M.ClusterBackdrop:SetSize(width, height)
	M.ClusterBackdrop:SetShown(M.db.clusterBackdrop and not noCluster)

	_G.MinimapZoneText:FontTemplate(locationFont, locationSize, locationOutline)

	if _G.TimeManagerClockTicker then
		_G.TimeManagerClockTicker:FontTemplate(LSM:Fetch('font', E.db.general.minimap.timeFont), E.db.general.minimap.timeFontSize, E.db.general.minimap.timeFontOutline)
	end

	if noCluster then
		_G.MinimapZoneTextButton:Kill()
		if _G.TimeManagerClockButton then
			_G.TimeManagerClockButton:Kill()
		else
			M:RegisterEvent('ADDON_LOADED')
		end
	else
		_G.MinimapZoneTextButton:SetParent(MinimapCluster)
		_G.MinimapZoneTextButton:RegisterEvent('UPDATE_BINDINGS')
		_G.MinimapZoneTextButton:Show()

		if _G.TimeManagerClockButton then
			_G.TimeManagerClockButton:SetParent(MinimapCluster)
			_G.TimeManagerClockButton:Show()
		else
			M:RegisterEvent('ADDON_LOADED')
		end
	end
end

function M:Minimap_PostDrag()
	_G.MinimapBackdrop:ClearAllPoints()
	_G.MinimapBackdrop:SetAllPoints(Minimap)
end

function M:ClusterSize(width, height)
	local holder = M.ClusterHolder
	if not holder or (width == holder.savedWidth and height == holder.savedHeight) then return end

	if InCombatLockdown() then
		M:RegisterEvent('PLAYER_REGEN_ENABLED', 'RestoreClusterSize')
	else
		self:SetSize(holder.savedWidth, holder.savedHeight)
	end
end

function M:RestoreClusterSize()
	M:UnregisterEvent('PLAYER_REGEN_ENABLED')
	M.ClusterSize(MinimapCluster, MinimapCluster:GetSize())
	if not M.db.hideInCombat then ShowMinimap() end
end

function M:ClusterPoint(_, anchor)
	local noCluster = M.db.clusterDisable
	local frame = (noCluster and UIParent) or M.ClusterHolder

	if anchor ~= frame then
		local clearAllPoints = MinimapCluster.ClearAllPointsBase or MinimapCluster.ClearAllPoints
		local setPoint = MinimapCluster.SetPointBase or MinimapCluster.SetPoint

		clearAllPoints(MinimapCluster)
		setPoint(MinimapCluster, 'TOPRIGHT', frame, E:Scale(0, MinimapCluster), E:Scale(noCluster and 0 or 1, MinimapCluster))
	end
end

function M:SetMinimapMask(square)
	if square then
		Minimap:SetMaskTexture([[interface\chatframe\chatframebackground]])
	else
		Minimap:SetMaskTexture([[textures\minimapmask]])
	end
end

function M:SetMinimapRotate()
	E:SetCVar('rotateMinimap', M.db.rotate and 1 or 0)
end

function M:RaiseAddOnButtons()
	local level = Minimap:GetFrameLevel()

	for _, child in next, { Minimap:GetChildren() } do
		if child.GetFrameLevel and child:GetFrameLevel() <= level then
			child:SetFrameLevel(level + 2)
		end
	end
end

function M:PLAYER_ENTERING_WORLD()
	M:SetMinimapRotate()

	M:Update_ZoneText()
	M:RaiseAddOnButtons()
end

function M:GetMinimapShape()
	return (M.db.circle and 'ROUND') or 'SQUARE'
end

function M:SetGetMinimapShape()
	GetMinimapShape = M.GetMinimapShape

	if M.db.size then
		Minimap:Size(M.db.size)
	end
end

function M:Initialize()
	if not E.private.general.minimap.enable then
		M:SetMinimapMask(false)

		return
	end

	M.Initialized = true

	for _, menu in ipairs(menuList) do
		menu.notCheckable = true

		if menu.microOffset then
			local left, right, top, bottom, file = AB:GetMicroCoords(menu.microOffset)
			menu.tCoordLeft, menu.tCoordRight, menu.tCoordTop, menu.tCoordBottom = left, right, top, bottom
			if file then
				menu.icon = file
			elseif menu.microOffset == 'PVPMicroButton' then
				local tex = E.Media.Textures
				local pvpTex = (E.myfaction == 'Horde' and tex.PVPHorde) or (E.myfaction == 'Renegade' and tex.PVPRenegade)
				menu.icon = pvpTex or tex.PVPAlliance
			else
				menu.icon = E.Media.Textures.MicroBar
			end
			menu.microOffset = nil
		elseif menu.cropIcon then
			local left = 0.02 * menu.cropIcon
			local right = 1 - left
			menu.tCoordLeft, menu.tCoordRight, menu.tCoordTop, menu.tCoordBottom = left, right, left, right
			menu.cropIcon = nil
		end
	end

	menuFrame:SetTemplate('Transparent')

	local mapHolder = CreateFrame('Frame', 'ElvUI_MinimapHolder', Minimap)
	mapHolder:Point('TOPRIGHT', E.UIParent, -3, -3)
	mapHolder:Size(Minimap:GetSize())
	E:CreateMover(mapHolder, 'MinimapMover', L["Minimap"], nil, nil, M.Minimap_PostDrag, nil, nil, 'maps,minimap')
	M.MapHolder = mapHolder
	M:SetScale(mapHolder, 1)

	local clusterHolder = CreateFrame('Frame', 'ElvUI_MinimapClusterHolder', MinimapCluster)
	clusterHolder.savedWidth, clusterHolder.savedHeight = MinimapCluster:GetSize()
	clusterHolder:Point('TOPRIGHT', E.UIParent, -3, -3)
	clusterHolder:SetSize(clusterHolder.savedWidth, clusterHolder.savedHeight)
	clusterHolder:SetFrameLevel(10) -- over minimap mover
	E:CreateMover(clusterHolder, 'MinimapClusterMover', L["Minimap Cluster"], nil, nil, nil, nil, nil, 'maps,minimap')
	M.ClusterHolder = clusterHolder

	local clusterBackdrop = CreateFrame('Frame', 'ElvUI_MinimapClusterBackdrop', MinimapCluster)
	clusterBackdrop:Point('TOPRIGHT', 0, -1)
	clusterBackdrop:SetTemplate()
	M:SetScale(clusterBackdrop, 1)
	M.ClusterBackdrop = clusterBackdrop

	M:ClusterPoint()
	MinimapCluster:SetIgnoreParentAlpha(true)
	MinimapCluster:EnableMouse(false)
	MinimapCluster:SetFrameStrata('LOW')
	MinimapCluster:SetFrameLevel(20) -- set before minimap itself
	hooksecurefunc(MinimapCluster, 'SetPoint', M.ClusterPoint)
	hooksecurefunc(MinimapCluster, 'SetSize', M.ClusterSize)

	Minimap:EnableMouseWheel(true)
	Minimap:SetFrameLevel(10)
	Minimap:SetFrameStrata('LOW')
	Minimap:CreateBackdrop()

	if Minimap.backdrop then -- level to hybrid maps fixed values
		Minimap.backdrop:SetFrameLevel(99)
		Minimap.backdrop:SetFrameStrata('BACKGROUND')
		M:SetScale(Minimap.backdrop, 1)
	end

	Minimap.location = Minimap:CreateFontString(nil, 'OVERLAY')
	Minimap.location:SetJustifyH('CENTER')
	Minimap.location:SetJustifyV('MIDDLE')
	Minimap.location:SetWordWrap(false)
	Minimap.location:Hide()
	M:SetMinimapMask(not M.db.circle)

	local locationPanel = CreateFrame('Frame', 'ElvUI_MinimapLocationPanel', Minimap)
	locationPanel:SetFrameStrata('BACKGROUND')
	locationPanel:Point('BOTTOMLEFT', Minimap, 'TOPLEFT', -E.Border, E.PixelMode and 0 or 3)
	locationPanel:Point('TOPRIGHT', Minimap, 'TOPRIGHT', E.Border, LOCATION_HEIGHT)
	locationPanel:Hide()
	M.LocationPanel = locationPanel

	locationPanel.zone = M:CreateLocationBox(locationPanel)
	locationPanel.coordX = M:CreateLocationBox(locationPanel)
	locationPanel.coordX:Point('TOPLEFT')
	locationPanel.coordX:Point('BOTTOMLEFT')
	locationPanel.coordX:Width(40)
	locationPanel.coordY = M:CreateLocationBox(locationPanel)
	locationPanel.coordY:Point('TOPRIGHT')
	locationPanel.coordY:Point('BOTTOMRIGHT')
	locationPanel.coordY:Width(40)

	M:RegisterEvent('PLAYER_ENTERING_WORLD')
	M:RegisterEvent('ZONE_CHANGED_NEW_AREA', 'Update_ZoneText')
	M:RegisterEvent('ZONE_CHANGED_INDOORS', 'Update_ZoneText')
	M:RegisterEvent('ZONE_CHANGED', 'Update_ZoneText')

	Minimap:SetScript('OnMouseWheel', M.Minimap_OnMouseWheel)
	Minimap:SetScript('OnMouseDown', M.Minimap_OnMouseDown)
	Minimap:SetScript('OnMouseUp', E.noop)

	Minimap:HookScript('OnShow', M.Minimap_OnShow)
	Minimap:HookScript('OnHide', M.Minimap_OnHide)

	Minimap:HookScript('OnEnter', M.Minimap_OnEnter)
	Minimap:HookScript('OnLeave', M.Minimap_OnLeave)

	local killFrames = {
		_G.MinimapBorderTop,
		_G.MinimapCompassTexture,
		_G.MiniMapMailBorder,
		_G.MinimapNorthTag,
		_G.MiniMapWorldMapButton,
		_G.MinimapZoneTextButton,
		_G.MinimapZoomIn,
		_G.MinimapZoomOut,
	}


	--Create the new minimap tracking dropdown frame and initialize it

	if _G.TimeManagerClockButton then
		tinsert(killFrames, _G.TimeManagerClockButton)
	end

	for _, frame in next, killFrames do
		frame:Kill()
	end

	M:RegisterEvent('ADDON_LOADED')

	M:UpdateSettings()
end

E:RegisterModule(M:GetName())
