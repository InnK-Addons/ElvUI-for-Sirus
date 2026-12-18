local E, L, V, P, G = unpack(ElvUI)
local M = E:GetModule("Misc")
local B = E:GetModule("Bags")

local _G = _G
local next = next
local select = select
local format = format
local strmatch = strmatch
local hooksecurefunc = hooksecurefunc

local CreateFrame = CreateFrame
local AcceptGroup = AcceptGroup
local CanGuildBankRepair = CanGuildBankRepair
local CanMerchantRepair = CanMerchantRepair
local GetGuildBankWithdrawMoney = GetGuildBankWithdrawMoney
local GetInstanceInfo = GetInstanceInfo
local GetItemInfo = GetItemInfo
local GetFriendInfo = GetFriendInfo
local GetGuildRosterInfo = GetGuildRosterInfo
local GetNumQuestChoices = GetNumQuestChoices
local GetNumFriends = GetNumFriends
local GetQuestItemInfo = GetQuestItemInfo
local GetNumGuildMembers = GetNumGuildMembers
local GetRaidRosterInfo = GetRaidRosterInfo
local GetRepairAllCost = GetRepairAllCost
local HideUIPanel = HideUIPanel
local InCombatLockdown = InCombatLockdown
local IsShiftKeyDown = IsShiftKeyDown
local LeaveParty = LeaveParty
local RaidNotice_AddMessage = RaidNotice_AddMessage
local RepairAllItems = RepairAllItems
local SendChatMessage = SendChatMessage
local StaticPopup_Hide = StaticPopup_Hide
local UninviteUnit = UninviteUnit
local UnitGUID = UnitGUID
local UnitInRaid = UnitInRaid
local UnitName = UnitName
local IsInGuild = IsInGuild
local PlaySoundFile = PlaySoundFile
local SetCVar = SetCVar
local GetNumFactions = GetNumFactions
local GetFactionInfo = GetFactionInfo
local ExpandAllFactionHeaders = ExpandAllFactionHeaders
local SetWatchedFactionIndex = SetWatchedFactionIndex
local IsFactionInactive = IsFactionInactive
local CancelDuel = CancelDuel
local HasSoulstone = HasSoulstone
local IsInInstance = IsInInstance
local RepopMe = RepopMe

local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local GetNumGroupMembers = GetNumGroupMembers
local IsRaidLeader, IsPartyLeader = IsRaidLeader, IsPartyLeader

local ERR_GUILD_NOT_ENOUGH_MONEY = ERR_GUILD_NOT_ENOUGH_MONEY
local ERR_NOT_ENOUGH_MONEY = ERR_NOT_ENOUGH_MONEY
local MAX_PARTY_MEMBERS = MAX_PARTY_MEMBERS
local UNKNOWN = UNKNOWN

local INTERRUPT_MSG = L["Interrupted %s's |cff71d5ff|Hspell:%d:0|h[%s]|h|r!"]

function M:ErrorFrameToggle(event)
	if not E.db.general.hideErrorFrame then return end

	if event == 'PLAYER_REGEN_DISABLED' then
		_G.UIErrorsFrame:UnregisterEvent('UI_ERROR_MESSAGE')
	else
		_G.UIErrorsFrame:RegisterEvent('UI_ERROR_MESSAGE')
	end
end

function M:ZoneTextToggle()
	if E.db.general.hideZoneText then
		_G.ZoneTextFrame:UnregisterAllEvents()
	else
		_G.ZoneTextFrame:RegisterEvent('ZONE_CHANGED')
		_G.ZoneTextFrame:RegisterEvent('ZONE_CHANGED_INDOORS')
		_G.ZoneTextFrame:RegisterEvent('ZONE_CHANGED_NEW_AREA')
	end
end

do
	function M:COMBAT_LOG_EVENT_UNFILTERED(_, _, event, sourceGUID, _, _, destGUID, destName, _, _, _, _, spellID, spellName)
		local inGroup = IsInGroup()
		if not inGroup then return end

		local announce = spellName and (destGUID ~= E.myguid) and (sourceGUID == E.myguid or sourceGUID == UnitGUID('pet')) and strmatch(event, '_INTERRUPT')
		if not announce then return end -- No announce-able interrupt from player or pet, exit.

		local inRaid = IsInRaid()

		--Skirmish/non-rated arenas need to use INSTANCE_CHAT but IsPartyLFG() returns 'false'
		local _, instanceType = GetInstanceInfo()
		if instanceType == 'arena' then
			inRaid = false --IsInRaid() returns true for arenas and they should not be considered a raid
		end

		local name = destName or UNKNOWN
		local msg = format(INTERRUPT_MSG, name, spellID, spellName)

		local channel = E.db.general.interruptAnnounce
		if channel == 'PARTY' then
			SendChatMessage(msg, 'PARTY')
		elseif channel == 'RAID' then
			SendChatMessage(msg, inRaid and 'RAID' or 'PARTY')
		elseif channel == 'RAID_ONLY' and inRaid then
			SendChatMessage(msg, 'RAID')
		elseif channel == 'SAY' and instanceType ~= 'none' then
			SendChatMessage(msg, 'SAY')
		elseif channel == 'YELL' and instanceType ~= 'none' then
			SendChatMessage(msg, 'YELL')
		elseif channel == 'EMOTE' then
			SendChatMessage(msg, 'EMOTE')
		end
	end
end

function M:COMBAT_TEXT_UPDATE(_, messagetype, faction, rep)
	if not E.db.general.autoTrackReputation then return end

	if messagetype == 'FACTION' then
		local data = (rep and rep ~= 0) and E:GetWatchedFactionInfo()
		if data and faction ~= data.name then
			ExpandAllFactionHeaders()

			for i = 1, GetNumFactions() do
				if faction == GetFactionInfo(i) then
					if not IsFactionInactive(i) then
						SetWatchedFactionIndex(i)
					end
					break
				end
			end
		end
	end
end

function M:PLAYER_DEAD()
	if not E.db.general.pvpAutoRelease then return end

	local _, instanceType = IsInInstance()
	if instanceType == 'pvp' and not HasSoulstone() then
		RepopMe()
	end
end

function M:DUEL_REQUESTED(_, name)
	if not E.db.general.declineDuel then return end

	StaticPopup_Hide('DUEL_REQUESTED')
	CancelDuel()
	E:Print(format(L["Declined duel request from %s"], name))
end

do -- Auto Repair Functions
	local STATUS, TYPE, COST, canRepair
	function M:AttemptAutoRepair(playerOverride)
		STATUS, TYPE, COST, canRepair = '', E.db.general.autoRepair, GetRepairAllCost()

		if canRepair and COST > 0 then
			local tryGuild = not playerOverride and TYPE == 'GUILD' and IsInGuild()
			local useGuild = tryGuild and CanGuildBankRepair() and COST <= GetGuildBankWithdrawMoney()
			if not useGuild then TYPE = 'PLAYER' end

			RepairAllItems(useGuild)

			--Delay this a bit so we have time to catch the outcome of first repair attempt
			E:Delay(0.5, M.AutoRepairOutput)
		end
	end

	function M:AutoRepairOutput()
		if TYPE == 'GUILD' then
			if STATUS == 'GUILD_REPAIR_FAILED' then
				M:AttemptAutoRepair(true) --Try using player money instead
			else
				E:Print(L["Your items have been repaired using guild bank funds for: "]..E:FormatMoney(COST, B.db.moneyFormat, not B.db.moneyCoins))
			end
		elseif TYPE == 'PLAYER' then
			if STATUS == 'PLAYER_REPAIR_FAILED' then
				E:Print(L["You don't have enough money to repair."])
			else
				E:Print(L["Your items have been repaired for: "]..E:FormatMoney(COST, B.db.moneyFormat, not B.db.moneyCoins))
			end
		end
	end

	function M:UI_ERROR_MESSAGE(_, messageType)
		if messageType == ERR_GUILD_NOT_ENOUGH_MONEY then
			STATUS = 'GUILD_REPAIR_FAILED'
		elseif messageType == ERR_NOT_ENOUGH_MONEY then
			STATUS = 'PLAYER_REPAIR_FAILED'
		end
	end
end

function M:MERCHANT_CLOSED()
	M:UnregisterEvent('UI_ERROR_MESSAGE')
	M:UnregisterEvent('MERCHANT_CLOSED')
end

function M:MERCHANT_SHOW()
	if E.db.bags.vendorGrays.enable then B:ScheduleVendorGrays() end

	if E.db.general.autoRepair == 'NONE' or IsShiftKeyDown() or not CanMerchantRepair() then return end

	--Prepare to catch 'not enough money' messages
	M:RegisterEvent('UI_ERROR_MESSAGE')

	--Use this to unregister events afterwards
	M:RegisterEvent('MERCHANT_CLOSED')

	M:AttemptAutoRepair()
end

function M:DisbandRaidGroup()
	if InCombatLockdown() then return end -- Prevent user error in combat

	local myIndex = UnitInRaid('player')
	if myIndex then
		local _, myRank = GetRaidRosterInfo(myIndex)
		if myRank == 2 then -- real raid leader
			for i = 1, GetNumGroupMembers() do
				if i ~= myIndex then -- dont kick yourself
					local name = GetRaidRosterInfo(i)
					if name then
						UninviteUnit(name)
					end
				end
			end
		end
	elseif not myIndex and (IsInRaid() and IsRaidLeader() or IsPartyLeader()) then
		for i = MAX_PARTY_MEMBERS, 1, -1 do
			local name = UnitName('party'..i)
			if name then
				UninviteUnit(name)
			end
		end
	end

	LeaveParty()
end

function M:PVPMessageEnhancement(_, msg)
	if not E.db.general.enhancedPvpMessages then return end
	local _, instanceType = GetInstanceInfo()
	if instanceType == 'pvp' or instanceType == 'arena' then
		RaidNotice_AddMessage(_G.RaidBossEmoteFrame, msg, _G.ChatTypeInfo.RAID_BOSS_EMOTE)
	end
end

function M:AutoInvite(_, leaderName)
	if not E.db.general.autoAcceptInvite or not leaderName then return end

	local queueButton = M:GetQueueStatusButton()
	if queueButton and queueButton:IsShown() then return end
	if IsInGroup() or IsInRaid() then return end

	local numFriends = GetNumFriends()

	if numFriends > 0 then
		_G.ShowFriends()

		for i = 1, numFriends do
			if GetFriendInfo(i) == leaderName then
				AcceptGroup()
				StaticPopup_Hide('PARTY_INVITE')
				return
			end
		end
	end

	if not IsInGuild() then return end

	_G.GuildRoster()

	for i = 1, GetNumGuildMembers() do
		if GetGuildRosterInfo(i) == leaderName then
			AcceptGroup()
			StaticPopup_Hide('PARTY_INVITE')
			return
		end
	end
end

function M:RESURRECT_REQUEST()
	if E.db.general.resurrectSound then
		PlaySoundFile(E.Media.Sounds.Resurrect, 'Master')
	end
end

local QuestRewardValue = { [45724] = 100000 }

function M:GetQuestRewardChoice()
	local numChoices = GetNumQuestChoices()
	if numChoices < 2 then
		return numChoices == 1 and 1 or nil
	end

	local bestValue, bestItem, pending = 0, nil, false
	for i = 1, numChoices do
		local _, _, amount, _, _, itemID = GetQuestItemInfo('choice', i)
		local sellPrice = itemID and (QuestRewardValue[itemID] or select(11, GetItemInfo(itemID)))
		if not sellPrice then
			pending = true
		else
			local totalValue = (amount and amount > 0) and (sellPrice * amount) or 0
			if totalValue > bestValue then
				bestValue = totalValue
				bestItem = i
			end
		end
	end

	if pending then
		return nil, true
	end

	return bestItem
end

function M:QuestRewardUpdate()
	local icon = M.QuestRewardGoldIconFrame
	icon:Hide()

	local showIcon, autoSelect = E.db.general.questRewardMostValueIcon, E.db.general.questRewardSelect
	local numChoices = GetNumQuestChoices()
	local bestItem, pending
	if (showIcon or autoSelect) and (numChoices > 1 or (numChoices == 1 and autoSelect)) and _G.QuestFrameRewardPanel:IsShown() and _G.QuestInfoFrame.chooseItems then
		bestItem, pending = M:GetQuestRewardChoice()
	end

	if pending then
		E:RegisterEventForObject('GET_ITEM_INFO_RECEIVED', M, M.QuestRewardUpdate)
		return
	end

	E:UnregisterEventForObject('GET_ITEM_INFO_RECEIVED', M, M.QuestRewardUpdate)

	local btn = bestItem and _G['QuestInfoItem'..bestItem]
	if not btn or btn.type ~= 'choice' then return end

	if showIcon and numChoices > 1 then
		icon:ClearAllPoints()
		icon:Point('TOPRIGHT', btn, 'TOPRIGHT', -2, -2)
		icon:Show()
	end

	if autoSelect and _G.QuestInfoFrame.itemChoice == 0 then
		_G.QuestInfoItem_OnClick(btn)
	end
end

local function TutorialPointer_Update()
	local pointer = _G.NPE_TutorialPointerFrame
	local parent = E.db.general.hideTutorialFrames and E.HiddenFrame or _G.UIParent
	for i = 1, pointer.FrameCount or 0 do
		local frame = _G['NPE_PointerFrame_'..i]
		if frame and frame:GetParent() ~= parent then
			frame:SetParent(parent)
		end
	end
end

function M:HideTutorialFrames()
	local enabled = E.db.general.hideTutorialFrames
	local pointer = _G.NPE_TutorialPointerFrame

	if pointer then
		if enabled and not M.TutorialPointerHooked then
			M.TutorialPointerHooked = true
			hooksecurefunc(pointer, 'Show', TutorialPointer_Update)
		end

		TutorialPointer_Update()
	end

	if not enabled then return end

	SetCVar('hideHelptips', 1)

	local splash = _G.BattlePassSplashFrame
	if splash and splash.IsShown and splash.Hide then
		if splash:IsShown() then
			splash:Hide()
		end

		if not M.BattlePassSplashHooked then
			M.BattlePassSplashHooked = true

			hooksecurefunc(splash, 'Show', function(frame)
				if E.db.general.hideTutorialFrames then
					frame:Hide()
				end
			end)
		end
	end
end

function M:DelayTutorialFrames()
	E:Delay(2, M.HideTutorialFrames, M)
end

local ServerNewsPanels = { 'ServerNewsFrame', 'GameMenuFrameServerAnnounces', 'GameMenuFrameServerChanges', 'StoreToastFrame' }

local function AutoCloseServerNews(frame)
	if not E.db.general.hideServerNews or frame.elvAutoClose then return end

	frame.elvAutoClose = true

	E:Delay(2, function()
		frame.elvAutoClose = nil

		if not M.serverNewsUserOpened then
			HideUIPanel(frame)
		end
	end)
end

function M:HideServerNews()
	if _G.ServerNewsFrame:IsShown() then
		AutoCloseServerNews(_G.ServerNewsFrame)
	end
end

function M:Initialize()
	M.Initialized = true

	M:LoadRaidMarker()
	M:LoadLootRoll()
	M:LoadChatBubbles()
	M:LoadLoot()
	M:ZoneTextToggle()
	M:LoadQueueStatus()

	M:RegisterEvent('MERCHANT_SHOW')
	M:RegisterEvent('RESURRECT_REQUEST')
	M:RegisterEvent('PLAYER_REGEN_DISABLED', 'ErrorFrameToggle')
	M:RegisterEvent('PLAYER_REGEN_ENABLED', 'ErrorFrameToggle')
	M:RegisterEvent('CHAT_MSG_BG_SYSTEM_HORDE', 'PVPMessageEnhancement')
	M:RegisterEvent('CHAT_MSG_BG_SYSTEM_ALLIANCE', 'PVPMessageEnhancement')
	M:RegisterEvent('CHAT_MSG_BG_SYSTEM_NEUTRAL', 'PVPMessageEnhancement')
	M:RegisterEvent('PARTY_INVITE_REQUEST', 'AutoInvite')
	M:RegisterEvent('COMBAT_TEXT_UPDATE')
	M:RegisterEvent('PLAYER_DEAD')
	M:RegisterEvent('DUEL_REQUESTED')

	M:DelayTutorialFrames()

	for _, name in next, ServerNewsPanels do
		hooksecurefunc(_G[name], 'Show', AutoCloseServerNews)
	end

	hooksecurefunc(_G.ServerNewsFrame, 'Hide', function()
		M.serverNewsUserOpened = nil
	end)

	local whatsNew = _G.GameMenuButtonWhatsNew
	if whatsNew then
		whatsNew:HookScript('OnClick', function()
			M.serverNewsUserOpened = true
		end)
	end

	M:HideServerNews()

	do	-- questRewardMostValueIcon
		local MostValue = CreateFrame('Frame', 'ElvUI_QuestRewardGoldIconFrame', _G.QuestInfoRewardsFrame)
		MostValue:SetFrameStrata('HIGH')
		MostValue:Size(19)
		MostValue:Hide()

		MostValue.Icon = MostValue:CreateTexture(nil, 'OVERLAY')
		MostValue.Icon:SetAllPoints(MostValue)
		MostValue.Icon:SetTexture(E.Media.Textures.Coins)
		if not pcall(MostValue.Icon.SetTexCoord, MostValue.Icon, 0.33, 0.66, 0.022, 0.66) then
			E:Delay(1, function() MostValue.Icon:SetTexCoord(0.33, 0.66, 0.022, 0.66) end)
		end

		M.QuestRewardGoldIconFrame = MostValue

		hooksecurefunc(_G.QuestFrameRewardPanel, 'Hide', function()
			if M.QuestRewardGoldIconFrame then
				M.QuestRewardGoldIconFrame:Hide()
			end
		end)

		_G.QuestFrame:HookScript('OnEvent', function(_, event)
			if event == 'QUEST_COMPLETE' or event == 'QUEST_ITEM_UPDATE' then
				M:QuestRewardUpdate()
			end
		end)
	end

	if E.db.general.interruptAnnounce ~= 'NONE' then
		M:RegisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
	end
end

E:RegisterModule(M:GetName())
