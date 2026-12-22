local E, L, V, P, G = unpack(ElvUI)
local B = E:GetModule('Bags')
local TT = E:GetModule('Tooltip')
local S = E:GetModule('Skins')
local AB = E:GetModule('ActionBars')
local LSM = E.Libs.LSM
local LIS = E.Libs.ItemSearch

local _G = _G
local gsub = string.gsub
local tinsert, tremove, wipe = tinsert, tremove, wipe
local type, pairs, ipairs, unpack, select = type, pairs, ipairs, unpack, select
local ceil, next, max, floor, format, strsub = ceil, next, max, floor, format, strsub
local pcall = pcall
local band = bit.band

local CreateFrame = CreateFrame
local CursorHasItem = CursorHasItem
local GetContainerItemGUID = _G.GetContainerItemGUID
local GetContainerItemID = GetContainerItemID
local GetItemFamily = GetItemFamily
local IsItemLockedByGUID = _G.IsItemLockedByGUID
local IsModifiedClick = IsModifiedClick
local IsReagentItem = IsReagentItem
local SpellIsTargeting = SpellIsTargeting
local GameTooltip = GameTooltip
local GameTooltip_Hide = GameTooltip_Hide
local GetBindingKey = GetBindingKey
local GetCursorInfo = GetCursorInfo
local GetCursorMoney = GetCursorMoney
local GetCVarBool = GetCVarBool
local GetInventoryItemTexture = GetInventoryItemTexture
local GetItemInfoInstant = GetItemInfoInstant
local GetItemSpell = GetItemSpell
local GetKeyRingSize = GetKeyRingSize
local GetMoney = GetMoney
local GetNumBankSlots = GetNumBankSlots
local GetPlayerTradeMoney = GetPlayerTradeMoney
local PickupBagFromSlot = PickupBagFromSlot
local PickupContainerItem = PickupContainerItem
local PlaySound = PlaySound
local PutItemInBackpack = PutItemInBackpack
local PutItemInBag = PutItemInBag
local PutKeyInKeyRing = PutKeyInKeyRing
local SetItemButtonCount = SetItemButtonCount
local SetItemButtonDesaturated = SetItemButtonDesaturated
local SetItemButtonTexture = SetItemButtonTexture
local SetItemButtonTextureVertexColor = SetItemButtonTextureVertexColor
local ToggleFrame = ToggleFrame
local UnitAffectingCombat = UnitAffectingCombat
local UnitGUID = UnitGUID

local BreakUpLargeNumbers = BreakUpLargeNumbers

local GetCurrentGuildBankTab = GetCurrentGuildBankTab
local GetGuildBankItemLink = GetGuildBankItemLink
local GetGuildBankTabInfo = GetGuildBankTabInfo

local IsBagOpen = IsBagOpen
local IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown = IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown
local CloseBag, CloseBackpack, CloseBankFrame = CloseBag, CloseBackpack, CloseBankFrame

local C_Item_GetItemInfo = C_Item.GetItemInfo
local C_NewItems_IsNewItem = C_NewItems.IsNewItem
local C_NewItems_RemoveNewItem = C_NewItems.RemoveNewItem

local EditBox_HighlightText = EditBox_HighlightText
local BankFrameItemButton_UpdateLocked = BankFrameItemButton_UpdateLocked
local BankFrame_UpdateCooldown = BankFrame_UpdateCooldown

local ContainerIDToInventoryID = ContainerIDToInventoryID
local GetContainerItemCooldown = GetContainerItemCooldown
local GetContainerNumFreeSlots = GetContainerNumFreeSlots
local GetContainerNumSlots = GetContainerNumSlots
local GetInventorySlotInfo = GetInventorySlotInfo
local UseContainerItem = UseContainerItem
local StaticPopup_Show = StaticPopup_Show
local DepositReagentBank = DepositReagentBank
local SortReagentBankBags = SortReagentBankBags
local IsReagentBankUnlocked = IsReagentBankUnlocked
local GetReagentBankCost = GetReagentBankCost

local CONTAINER_OFFSET_X, CONTAINER_OFFSET_Y = CONTAINER_OFFSET_X, CONTAINER_OFFSET_Y

local BINDING_NAME_TOGGLEKEYRING = BINDING_NAME_TOGGLEKEYRING
local IG_BACKPACK_CLOSE = 863
local IG_BACKPACK_OPEN = 862
local IG_MAINMENU_OPTION = 852
local ITEM_BIND_ON_PICKUP = ITEM_BIND_ON_PICKUP
local BANK, REAGENT_BANK, REAGENTBANK_DEPOSIT = BANK, REAGENT_BANK, REAGENTBANK_DEPOSIT
local ITEM_BIND_ON_EQUIP = ITEM_BIND_ON_EQUIP
local ITEM_BIND_ON_USE = ITEM_BIND_ON_USE
local ITEM_SPELL_KNOWN = ITEM_SPELL_KNOWN
local LE_ITEM_CLASS_RECIPE = LE_ITEM_CLASS_RECIPE
local NUM_BANKGENERIC_SLOTS = NUM_BANKGENERIC_SLOTS
local MAX_WATCHED_TOKENS = MAX_WATCHED_TOKENS
local NUM_BAG_FRAMES = NUM_BAG_FRAMES
local NUM_CONTAINER_FRAMES = NUM_CONTAINER_FRAMES

local BANK_CONTAINER = BANK_CONTAINER
local REAGENTBANK_CONTAINER = REAGENTBANK_CONTAINER
local BACKPACK_CONTAINER = BACKPACK_CONTAINER
local KEYRING_CONTAINER = KEYRING_CONTAINER

local DEFAULT_ICON = [[Interface\PaperDoll\UI-PaperDoll-Slot-Bag]]

local READY_TEX = [[Interface\RaidFrame\ReadyCheck-Ready]]
local NOT_READY_TEX = [[Interface\RaidFrame\ReadyCheck-NotReady]]

local honorID, arenaID = 43308, 43307 -- itemid for Honor and Arena points
local honorTex = [[Interface\TargetingFrame\UI-PVP-]]..E.myfaction
local arenaTex = [[Interface\PVPFrame\PVP-ArenaPoints-Icon]]

do
	local GetContainerItemInfo = GetContainerItemInfo
	local GetContainerItemQuestInfo = GetContainerItemQuestInfo
	local GetBackpackCurrencyInfo = GetBackpackCurrencyInfo

	function B:GetBackpackCurrencyInfo(index)
		local info = {}

		info.name, info.quantity, info.currencyTypesID, info.iconFileID, info.itemID = GetBackpackCurrencyInfo(index)
		info.iconFileID = (info.itemID == honorID and honorTex) or (info.itemID == arenaID and arenaTex) or info.iconFileID

		return info
	end

	function B:GetContainerItemInfo(containerIndex, slotIndex)
		local info, _ = {}

		info.iconFileID, info.stackCount, info.isLocked, _, _, _, info.hyperlink = GetContainerItemInfo(containerIndex, slotIndex)
		info.itemID = B:GetItemID(containerIndex, slotIndex)
		if info.itemID then
			info.name, _, info.quality, info.itemLevel, _, _, _, _, info.itemEquipLoc, _, info.itemPrice, _, info.itemClassID, info.itemSubClassID = C_Item_GetItemInfo(info.hyperlink)
			info.hasNoValue = (info.itemPrice and info.itemPrice == 0)
		end

		return info
	end

	function B:GetContainerItemQuestInfo(containerIndex, slotIndex)
		local info = {}

		info.isQuestItem, info.questID, info.isActive = GetContainerItemQuestInfo(containerIndex, slotIndex)

		return info
	end
end

-- GLOBALS: ElvUIBags, ElvUIBagMover, ElvUIBankMover

local MAX_CONTAINER_ITEMS = 38
local CONTAINER_SPACING = 0
local CONTAINER_SCALE = 0.75
local BOTTOM_OFFSET = 8
local TOP_OFFSET = 50
local BANK_TAB_OFFSET = 28
local REAGENT_BORDER = {0.6, 0.6, 0.6}
local REAGENTBANK_NUM_SLOTS = 98
local KEYRING_ITEM_FAMILY = 256
local BIND

B.numTrackedTokens = 0
B.QuestSlots = {}

B.BindText = {
	[ITEM_BIND_ON_PICKUP] = L["BoP"],
	[ITEM_BIND_ON_EQUIP] = L["BoE"],
	[ITEM_BIND_ON_USE] = L["BoU"],
}

B.IsEquipmentSlot = {
	INVTYPE_HEAD = true,
	INVTYPE_NECK = true,
	INVTYPE_SHOULDER = true,
	INVTYPE_BODY = true,
	INVTYPE_CHEST = true,
	INVTYPE_WAIST = true,
	INVTYPE_LEGS = true,
	INVTYPE_FEET = true,
	INVTYPE_WRIST = true,
	INVTYPE_HAND = true,
	INVTYPE_FINGER = true,
	INVTYPE_TRINKET = true,
	INVTYPE_WEAPON = true,
	INVTYPE_SHIELD = true,
	INVTYPE_RANGED = true,
	INVTYPE_CLOAK = true,
	INVTYPE_2HWEAPON = true,
	INVTYPE_TABARD = true,
	INVTYPE_ROBE = true,
	INVTYPE_WEAPONMAINHAND = true,
	INVTYPE_WEAPONOFFHAND = true,
	INVTYPE_HOLDABLE = true,
	INVTYPE_THROWN = true,
	INVTYPE_RANGEDRIGHT = true,
	INVTYPE_RELIC = true
}

local bagIDs, bankIDs = {KEYRING_CONTAINER, 0, 1, 2, 3, 4}, { -1 }
local bankOffset, maxBankSlots = 4, 11
local bankEvents = {'BAG_UPDATE', 'BAG_CLOSED', 'ITEM_LOCK_CHANGED', 'PLAYERBANKBAGSLOTS_CHANGED', 'PLAYERBANKSLOTS_CHANGED'}
local bagEvents = {'BAG_UPDATE', 'BAG_CLOSED', 'ITEM_LOCK_CHANGED', 'QUEST_ACCEPTED', 'QUEST_LOG_UPDATE'}
local presistentEvents = {
	PLAYERBANKSLOTS_CHANGED = true,
	BAG_UPDATE = true,
	BAG_CLOSED = true
}

for bankID = bankOffset + 1, maxBankSlots do
	tinsert(bankIDs, bankID)
end

tinsert(bankIDs, REAGENTBANK_CONTAINER)

function B:SetSlotSearch(button, bagID, slotID)
	local query = B.SearchQuery
	if not query and not button.searchOverlay:IsShown() then return end

	local match = not query

	if not match then
		local success, result = pcall(LIS.Matches, LIS, B:GetItemLink(bagID, slotID), query)
		match = success and result
	end

	if match then
		SetItemButtonDesaturated(button, button.locked or button.junkDesaturate)
	else
		SetItemButtonDesaturated(button, 1)
	end

	button.searchOverlay:SetShown(not match)
	button:SetAlpha(match and 1 or 0.5)
end

function B:RefreshSearch(bagFrame)
	for _, bagID in ipairs(bagFrame.BagIDs) do
		for slotID = 1, B:GetContainerNumSlots(bagID) do
			local button = bagFrame.Bags[bagID][slotID]
			if not button then break end

			B:SetSlotSearch(button, bagID, slotID)
		end
	end
end

function B:SetItemSearch(query)
	B.SearchQuery = ((gsub(query, '%s+', '')) ~= '') and query or nil

	for _, bagFrame in pairs(B.BagFrames) do
		B:RefreshSearch(bagFrame)
	end

	B:SetGuildBankSearch(query)
end

function B:SetGuildBankSearch(query)
	if _G.GuildBankFrame and _G.GuildBankFrame:IsShown() then
		local tab = GetCurrentGuildBankTab()
		local _, _, isViewable = GetGuildBankTabInfo(tab)

		if isViewable then
			local empty = (gsub(query, '%s+', '')) == ''

			for slotID = 1, MAX_GUILDBANK_SLOTS_PER_TAB do
				local link = GetGuildBankItemLink(tab, slotID)
				--A column goes from 1-14, e.g. GuildBankColumn1Button14 (slotID 14) or GuildBankColumn2Button3 (slotID 17)
				local col = ceil(slotID / 14)
				local btn = (slotID % 14)
				if col == 0 then col = 1 end
				if btn == 0 then btn = 14 end

				local button = _G['GuildBankColumn'..col..'Button'..btn]
				local success, result = pcall(LIS.Matches, LIS, link, query)

				if empty or (success and result) then
					SetItemButtonDesaturated(button, button.locked or button.junkDesaturate)
					button:SetAlpha(1)
				else
					SetItemButtonDesaturated(button, 1)
					button:SetAlpha(0.5)
				end
			end
		end
	end
end

function B:GetContainerFrame(arg)
	if arg == true then
		return B.BankFrame
	elseif type(arg) == 'number' then
		for _, bagID in next, B.BankFrame.BagIDs do
			if bagID == arg then
				return B.BankFrame
			end
		end
	end

	return B.BagFrame
end

function B:Tooltip_Show()
	GameTooltip:SetOwner(self)
	GameTooltip:ClearLines()
	GameTooltip:AddLine(self.ttText)

	if self.ttText2 then
		if self.ttText2desc then
			GameTooltip:AddLine(' ')
			GameTooltip:AddDoubleLine(self.ttText2, self.ttText2desc, 1, 1, 1)
		else
			GameTooltip:AddLine(self.ttText2)
		end
	end

	if self.ttValue and self.ttValue() > 0 then
		GameTooltip:AddLine(E:FormatMoney(self.ttValue(), B.db.moneyFormat, not B.db.moneyCoins), 1, 1, 1)
	end

	GameTooltip:Show()
end

do
	local function GiveZero() return 0 end
	function B:DisableFrame(frame, noRight)
		frame:SetScript('OnShow', nil)
		frame:SetScript('OnHide', nil)
		frame:UnregisterAllEvents()
		frame:ClearAllPoints()

		frame.GetRight = (noRight and GiveZero) or nil

		hooksecurefunc(frame, 'SetPoint', frame.ClearAllPoints)
	end
end

function B:DisableBlizzard()
	B:DisableFrame(_G.BankFrame, true)

	for i = 1, NUM_CONTAINER_FRAMES do
		B:DisableFrame(_G['ContainerFrame'..i])
	end

	if _G.ContainerFrameCombinedBags then
		B:DisableFrame(_G.ContainerFrameCombinedBags)
	end
end

do
	local MIN_REPEAT_CHARACTERS = 3
	function B:SearchUpdate()
		local search = self:GetText()
		if self.Instructions then
			self.Instructions:SetShown(search == '')
		end
		if #search > MIN_REPEAT_CHARACTERS then
			local repeating = true
			for i = 1, MIN_REPEAT_CHARACTERS do
				local x, y = 0-i, -1-i
				if strsub(search, x, x) ~= strsub(search, y, y) then
					repeating = false
					break
				end
			end

			if repeating then
				B:SearchClear()
				return
			end
		end

		B:SetItemSearch(search)
	end
end

function B:SearchRefresh()
	local text = B.BagFrame.editBox:GetText()

	B:SearchClear()

	B.BagFrame.editBox:SetText(text)
end

function B:SearchClear()
	B.BagFrame.editBox:SetText('')
	B.BagFrame.editBox:ClearFocus()

	B.BankFrame.editBox:SetText('')
	B.BankFrame.editBox:ClearFocus()

	B:SetItemSearch('')
end

local function UpdateCountPosition(slot)
	local mark = slot.knownRecipeMark
	local shift = mark and mark:IsShown() and B.db.countPosition == 'BOTTOMRIGHT' and mark:GetWidth() or 0

	slot.Count:ClearAllPoints()
	slot.Count:Point(B.db.countPosition, B.db.countxOffset - shift, B.db.countyOffset)
end

function B:UpdateItemDisplay()
	if not E.private.bags.enable then return end

	for _, bagFrame in next, B.BagFrames do
		for _, bag in next, bagFrame.Bags do
			for _, slot in ipairs(bag) do
				if B.db.itemLevel then
					B:UpdateItemLevel(slot)
				else
					slot.itemLevel:SetText('')
				end

				slot.itemLevel:ClearAllPoints()
				slot.itemLevel:Point(B.db.itemLevelPosition, B.db.itemLevelxOffset, B.db.itemLevelyOffset)
				slot.itemLevel:FontTemplate(LSM:Fetch('font', B.db.itemLevelFont), B.db.itemLevelFontSize, B.db.itemLevelFontOutline)

				if B.db.itemLevelCustomColorEnable then
					slot.itemLevel:SetTextColor(B.db.itemLevelCustomColor.r, B.db.itemLevelCustomColor.g, B.db.itemLevelCustomColor.b)
				else
					local r, g, b = E:GetItemQualityColor(slot.rarity)
					slot.itemLevel:SetTextColor(r, g, b)
				end

				slot.bindType:FontTemplate(LSM:Fetch('font', B.db.itemLevelFont), B.db.itemLevelFontSize, B.db.itemLevelFontOutline)

				UpdateCountPosition(slot)
				slot.Count:FontTemplate(LSM:Fetch('font', B.db.countFont), B.db.countFontSize, B.db.countFontOutline)
			end
		end
	end
end

function B:UpdateAllSlots(frame, first)
	for _, bagID in next, frame.BagIDs do
		local holder = first and frame.ContainerHolderByBagID[bagID]
		if holder then -- updates the slot icons on first open
			B:SetBagAssignments(holder)
		end

		B:UpdateBagSlots(frame, bagID)
	end
end

function B:UpdateAllBagSlots()
	if not E.private.bags.enable then return end

	for _, bagFrame in pairs(B.BagFrames) do
		B:UpdateAllSlots(bagFrame)
	end
end

function B:IsItemEligibleForItemLevelDisplay(classID, subClassID, equipLoc, rarity)
	return (B.IsEquipmentSlot[equipLoc] or (classID == 11 and subClassID == 2)) and (rarity and rarity > 1)
end

function B:NewItemGlowSlotSwitch(slot, show)
	if slot and slot.newItemGlow then
		if show then
			slot.newItemGlow:Show()

			local bank = slot.bagFrame.isBank and B.BankFrame
			B:ShowItemGlow(bank or B.BagFrame, slot.newItemGlow)
		else
			slot.newItemGlow:Hide()

			-- also clear them on blizzard's side
			C_NewItems_RemoveNewItem(slot.BagID, slot.SlotID)
		end
	end
end

function B:BagFrameHidden(bagFrame)
	if not (bagFrame and bagFrame.BagIDs) then return end

	for _, bagID in next, bagFrame.BagIDs do
		local bag = bagFrame.Bags[bagID]
		local slotMax = B:GetContainerNumSlots(bagID)
		for slotID = 1, slotMax do
			local slot = bag and bag[slotID]
			if not slot then break end

			B:NewItemGlowSlotSwitch(slot)
		end
	end
end

function B:HideSlotItemGlow()
	B:NewItemGlowSlotSwitch(self)
end

function B:CheckSlotNewItem(slot, bagID, slotID)
	B:NewItemGlowSlotSwitch(slot, C_NewItems_IsNewItem(bagID, slotID))
end

function B:UpdateSlotColors(slot, isQuestItem, questId, isActiveQuest)
	local questColors, r, g, b, a = B.db.qualityColors and (questId or isQuestItem) and B.QuestColors[not isActiveQuest and 'questStarter' or 'questItem']
	local qR, qG, qB = E:GetItemQualityColor(slot.rarity)

	if slot.itemLevel then
		if B.db.itemLevelCustomColorEnable then
			slot.itemLevel:SetTextColor(B.db.itemLevelCustomColor.r, B.db.itemLevelCustomColor.g, B.db.itemLevelCustomColor.b)
		else
			slot.itemLevel:SetTextColor(qR, qG, qB)
		end
	end

	if slot.bindType then
		slot.bindType:SetTextColor(qR, qG, qB)
	end

	if questColors then
		r, g, b, a = unpack(questColors)
	elseif B.db.qualityColors and (slot.rarity and slot.rarity > 1) then
		r, g, b = qR, qG, qB
	else
		local bag = slot.bagFrame.Bags[slot.BagID]
		local colors = bag and (B.db.specialtyColors and B.ProfessionColors[bag.type])
		if colors then
			r, g, b, a = colors.r, colors.g, colors.b, colors.a
		end
	end

	if slot.BagID == REAGENTBANK_CONTAINER then
		r, g, b, a = REAGENT_BORDER[1], REAGENT_BORDER[2], REAGENT_BORDER[3], 1
	end

	if not a then a = 1 end
	slot.forcedBorderColors = r and {r, g, b, a}
	if not r then r, g, b = unpack(E.media.bordercolor) end

	slot.newItemGlow:SetVertexColor(r, g, b, a)
	slot:SetBackdropBorderColor(r, g, b, a)

	if B.db.colorBackdrop then
		local fadeAlpha = B.db.transparent and E.media.backdropfadecolor[4]
		slot:SetBackdropColor(r, g, b, fadeAlpha or a)
	else
		slot:SetBackdropColor(unpack(B.db.transparent and E.media.backdropfadecolor or E.media.backdropcolor))
	end
end

B.BindTypeCache = {}

function B:GetBindTypeText(itemLink)
	local cached = B.BindTypeCache[itemLink]
	if cached ~= nil then
		return cached or nil
	end

	local bindType
	local itemInfo = E.ScanTooltip:GetHyperlinkInfo(itemLink)
	if itemInfo then
		for i = 2, BIND do
			local line = itemInfo.lines[i]
			bindType = line and line.leftText
			if B.BindText[bindType] then break end
		end

		local text = B.BindText[bindType]
		B.BindTypeCache[itemLink] = text or false

		E.ScanTooltip:Hide()

		return text
	end
end

function B:GetItemQuestInfo(itemLink, classID)
	if classID == 12 then
		return true, true
	else
		local isQuestItem, isStarterItem
		local info = E.ScanTooltip:GetHyperlinkInfo(itemLink)
		if info then
			for i = 1, BIND do
				local line = info.lines[i]
				local text = line and line.leftText

				if not text or text == '' then break end
				if not isQuestItem and text == _G.ITEM_BIND_QUEST then isQuestItem = true end
				if not isStarterItem and text == _G.ITEM_STARTS_QUEST then isStarterItem = true end
			end
		end

		E.ScanTooltip:Hide()

		return isQuestItem or isStarterItem, not isStarterItem
	end
end

B.KnownRecipeCache = {}

function B:IsKnownRecipe(itemLink)
	if B.KnownRecipeCache[itemLink] then return true end

	local info = E.ScanTooltip:GetHyperlinkInfo(itemLink)
	if info then
		for _, line in next, info.lines do
			if line.leftText == ITEM_SPELL_KNOWN then
				B.KnownRecipeCache[itemLink] = true
				break
			end
		end
	end

	E.ScanTooltip:Hide()

	return B.KnownRecipeCache[itemLink]
end

function B:IsKnownRecipeLink(link)
	return link and select(6, GetItemInfoInstant(link)) == LE_ITEM_CLASS_RECIPE and B:IsKnownRecipe(link)
end

function B:SetKnownRecipeMark(button, anchor, shown)
	local mark = button.knownRecipeMark
	if not mark then
		if not shown then return end

		mark = button:CreateTexture(nil, 'OVERLAY')
		mark:SetTexture(READY_TEX)
		mark:SetVertexColor(0.2, 1, 0.2)
		mark:Size(24)
		mark:Point('BOTTOMRIGHT', anchor)

		button.knownRecipeMark = mark
	end

	mark:SetShown(shown)
end

function B:UpdateItemLevel(slot)
	if slot.itemLink and B.db.itemLevel then
		local canShowItemLevel = B:IsItemEligibleForItemLevelDisplay(slot.itemClassID, slot.itemSubClassID, slot.itemEquipLoc, slot.rarity)
		local iLvl = canShowItemLevel and slot.iLvL

		if iLvl and iLvl >= B.db.itemLevelThreshold then
			slot.itemLevel:SetText(iLvl)
		end
	end
end

function B:UpdateSlot(frame, bagID, slotID)
	local bag = frame.Bags[bagID]
	local slot = bag and bag[slotID]
	if not slot then return end

	local keyring = bagID == KEYRING_CONTAINER
	local info = B:GetContainerItemInfo(bagID, slotID)

	slot.name, slot.spellID, slot.itemID, slot.rarity, slot.locked, slot.itemLink = nil, nil, info.itemID, info.quality, info.isLocked, info.hyperlink
	slot.isJunk = (slot.rarity and slot.rarity == 0) and not info.hasNoValue
	slot.junkDesaturate = slot.isJunk and B.db.junkDesaturate
	slot.knownRecipe = info.itemClassID == LE_ITEM_CLASS_RECIPE and (B.db.knownRecipeDesaturate or B.db.knownRecipeMark) and B:IsKnownRecipe(slot.itemLink)
	slot.hasItem = (info.iconFileID and 1) or nil -- used for ShowInspectCursor

	SetItemButtonTexture(slot, info.iconFileID)
	SetItemButtonCount(slot, info.stackCount)
	SetItemButtonDesaturated(slot, slot.locked or slot.junkDesaturate or (slot.knownRecipe and B.db.knownRecipeDesaturate))

	slot.Count:SetTextColor(B.db.countFontColor.r, B.db.countFontColor.g, B.db.countFontColor.b)
	slot.itemLevel:SetText('')
	slot.bindType:SetText('')

	if keyring then
		slot.keyringTexture:SetShown(not info.iconFileID)
	end

	local isQuestItem, questId, isActiveQuest
	if slot.itemLink then
		local _, spellID = GetItemSpell(slot.itemLink)
		slot.name, slot.spellID, slot.itemEquipLoc, slot.itemClassID, slot.itemSubClassID, slot.iLvL = info.name, spellID, info.itemEquipLoc, info.itemClassID, info.itemSubClassID, info.itemLevel

		local questInfo = B:GetContainerItemQuestInfo(bagID, slotID)
		isQuestItem, questId, isActiveQuest = questInfo.isQuestItem, questInfo.questID, questInfo.isActive

		if B.db.showBindType then
			local bindType = B:GetBindTypeText(slot.itemLink)
			if bindType and bindType ~= L["BoP"] then slot.bindType:SetText(bindType) end
		end
	end

	if slot.Cooldown then
		if slot.spellID then
			B:UpdateCooldown(slot)
			slot:RegisterEvent('SPELL_UPDATE_COOLDOWN')
		else
			slot.Cooldown:Hide()
			slot:UnregisterEvent('SPELL_UPDATE_COOLDOWN')
			SetItemButtonTextureVertexColor(slot, 1, 1, 1)
		end
	end

	B:UpdateItemLevel(slot)
	B:UpdateSlotColors(slot, isQuestItem, questId, isActiveQuest)

	if not frame.sortingSlots then
		B:SetSlotSearch(slot, bagID, slotID)
	end

	if slot.questIcon then slot.questIcon:SetShown(B.db.questIcon and ((isQuestItem or questId) and not isActiveQuest)) end
	if slot.JunkIcon then slot.JunkIcon:SetShown(slot.isJunk and B.db.junkIcon) end
	if slot.knownRecipe or slot.knownRecipeMark then
		B:SetKnownRecipeMark(slot, slot.icon, slot.knownRecipe and B.db.knownRecipeMark)
		UpdateCountPosition(slot)
	end

	if B.db.newItemGlow and (info.iconFileID or slot.newItemGlow:IsShown()) then
		E:Delay(0.1, B.CheckSlotNewItem, B, slot, bagID, slotID)
	end

	if not frame.isBank then
		B.QuestSlots[slot] = questId or nil
	end

	if not slot.hasItem and GameTooltip:GetOwner() == slot then
		GameTooltip:Hide()
	end
end

function B:GetContainerNumSlots(bagID)
	return (bagID == KEYRING_CONTAINER and GetKeyRingSize()) or GetContainerNumSlots(bagID)
end

function B:UpdateBagButtons()
	local playerCombat = UnitAffectingCombat('player')
	B.BagFrame.bagsButton:SetEnabled(not playerCombat)
	B.BagFrame.bagsButton:GetNormalTexture():SetDesaturated(playerCombat)
end

function B:UpdateBagSlots(frame, bagID)
	local slotMax = B:GetContainerNumSlots(bagID)
	for slotID = 1, slotMax do
		B:UpdateSlot(frame, bagID, slotID)
	end
end

function B:SortingFadeBags(bagFrame, sortingSlots)
	if not (bagFrame and bagFrame.BagIDs) then return end
	bagFrame.sortingSlots = sortingSlots

	if bagFrame.spinnerIcon and B.db.spinner.enable then
		local color = E:UpdateClassColor(B.db.spinner.color)
		E:StartSpinner(bagFrame.spinnerIcon, nil, nil, nil, nil, B.db.spinner.size, color.r, color.g, color.b)
	end

	for _, bagID in next, bagFrame.BagIDs do
		local bag = bagFrame.Bags[bagID]
		local slotMax = B:GetContainerNumSlots(bagID)
		for slotID = 1, slotMax do
			local slot = bag and bag[slotID]
			if not slot then break end

			slot.searchOverlay:SetShown(true)
		end
	end
end

function B:Slot_OnEvent(event)
	if event == 'SPELL_UPDATE_COOLDOWN' then
		B:UpdateCooldown(self)
	end
end

function B:Slot_OnEnter()
	B.HideSlotItemGlow(self)

	-- bag keybind support from actionbar module
	if E.private.actionbar.enable then
		AB:BindUpdate(self, 'BAG')
	end
end

function B:Slot_OnLeave() end

function B:Slot_PreClick(button)
	if button ~= 'RightButton' then return end
	if not B.BankFrame or not B.BankFrame:IsShown() then return end
	if IsModifiedClick() or CursorHasItem() or SpellIsTargeting() then return end

	local itemID = GetContainerItemID(self.BagID, self.SlotID)
	if not itemID or not IsReagentItem(itemID) then return end
	if B:GetReagentFreeSlots() == 0 then return end

	UseContainerItem(self.BagID, self.SlotID, nil, true)
end

function B:ReagentSlot_UpdateTooltip()
	local right = self:GetRight()
	GameTooltip:SetOwner(self, right and right >= GetScreenWidth() / 2 and 'ANCHOR_LEFT' or 'ANCHOR_RIGHT')

	local link = B:GetItemLink(REAGENTBANK_CONTAINER, self:GetID())
	if link then
		GameTooltip:SetHyperlink(link)
		GameTooltip:Show()
	else
		GameTooltip:Hide()
	end

	ResetCursor()
end

function B:ReagentSlot_OnEnter()
	B.Slot_OnEnter(self)
	B.ReagentSlot_UpdateTooltip(self)
end

local function PutCursorInKeyRing()
	local kind, _, link = GetCursorInfo()
	if kind ~= 'item' or not link then return end

	local family = GetItemFamily(link)
	if family and band(family, KEYRING_ITEM_FAMILY) ~= 0 then
		PutKeyInKeyRing()
	end
end

local function PutItemInBankContainer()
	for slotID = 1, B:GetContainerNumSlots(BANK_CONTAINER) do
		if not GetContainerItemID(BANK_CONTAINER, slotID) then
			PickupContainerItem(BANK_CONTAINER, slotID)
			return
		end
	end
end

function B:Holder_OnReceiveDrag()
	if self.BagID == BANK_CONTAINER then
		PutItemInBankContainer()
	else
		PutItemInBag(self.isBank and ContainerIDToInventoryID(self.BagID) or self:GetID())
	end
end

function B:Holder_OnDragStart()
	if self.BagID == BANK_CONTAINER then return end

	PickupBagFromSlot(self.isBank and ContainerIDToInventoryID(self.BagID) or self:GetID())
end

function B:Holder_OnClick()
	if self.BagID == BACKPACK_CONTAINER then
		B:BagItemAction(self, PutItemInBackpack)
	elseif self.BagID == KEYRING_CONTAINER then
		B:BagItemAction(self, PutCursorInKeyRing)
	elseif self.BagID == BANK_CONTAINER then
		B:BagItemAction(self, PutItemInBankContainer)
	elseif self.isBank then
		B:BagItemAction(self, PutItemInBag, ContainerIDToInventoryID(self.BagID))
	else
		B:BagItemAction(self, PutItemInBag, self:GetID())
	end
end

function B:Holder_SetItemButtonTexture(texture)
	self.icon:SetTexture(texture)
end

function B:Holder_OnEnter()
	if not self.bagFrame then return end

	B:SetSlotAlphaForBag(self.bagFrame, self.BagID)

	GameTooltip:SetOwner(self, 'ANCHOR_LEFT')

	if self.BagID == BACKPACK_CONTAINER then
		local kb = GetBindingKey('TOGGLEBACKPACK')
		GameTooltip:AddLine(kb and format('%s |cffffd200(%s)|r', _G.BACKPACK_TOOLTIP, kb) or _G.BACKPACK_TOOLTIP, 1, 1, 1)
	elseif self.BagID == BANK_CONTAINER then
		GameTooltip:AddLine(L["Bank"], 1, 1, 1)
	elseif self.BagID == KEYRING_CONTAINER then
		GameTooltip:AddLine(_G.KEYRING, 1, 1, 1)
	elseif self.BagID == REAGENTBANK_CONTAINER then
		local free, total = B:GetReagentFreeSlots()
		GameTooltip:AddDoubleLine(REAGENT_BANK, format('%d/%d', total - free, total), 1, 1, 1, 1, 1, 1)
	elseif self.bag.numSlots == 0 then
		GameTooltip:AddLine(_G.EQUIP_CONTAINER, 1, 1, 1)
	elseif self.isBank then
		GameTooltip:SetInventoryItem('player', ContainerIDToInventoryID(self.BagID))
	else
		GameTooltip:SetInventoryItem('player', self:GetID())
	end

	GameTooltip:AddLine(' ')
	GameTooltip:AddLine(L["Shift + Left Click to Toggle Bag"], .8, .8, .8)

	GameTooltip:Show()
end

function B:Holder_OnLeave()
	if not self.bagFrame then return end

	B:ResetSlotAlphaForBags(self.bagFrame)

	GameTooltip:Hide()
end

function B:Cooldown_OnHide()
	self.start = nil
	self.duration = nil
end

function B:UpdateCooldown(slot)
	local start, duration, enabled = GetContainerItemCooldown(slot.BagID, slot.SlotID)
	if duration and duration > 0 and enabled == 0 then
		SetItemButtonTextureVertexColor(slot, 0.4, 0.4, 0.4)
	else
		SetItemButtonTextureVertexColor(slot, 1, 1, 1)
	end

	local cd = slot.Cooldown
	if not cd then return end

	if duration and duration > 0 and enabled == 1 then
		local newStart, newDuration = not cd.start or cd.start ~= start, not cd.duration or cd.duration ~= duration
		if newStart or newDuration then
			cd:SetCooldown(start, duration)

			cd.start = start
			cd.duration = duration
		end
	else
		cd:Hide()
	end
end

function B:SetSlotAlphaForBag(f, bagID)
	for id, bag in next, f.Bags do
		bag:SetAlpha(bagID == id and 1 or .1)
	end
end

function B:ResetSlotAlphaForBags(f)
	for _, bag in next, f.Bags do
		bag:SetAlpha(1)
	end
end

function B:IsReagentMerged()
	return B.db.reagentMode == 'MERGED'
end

function B:IsReagentCompact()
	return B:IsReagentMerged() and B.db.reagentCompact
end

function B:CanUseReagentBank()
	return IsReagentBankUnlocked() and B:GetContainerNumSlots(REAGENTBANK_CONTAINER) > 0
end

function B:GetReagentFreeSlots()
	local numSlots = B:GetContainerNumSlots(REAGENTBANK_CONTAINER)
	local used = 0

	for slotID = 1, numSlots do
		if GetContainerItemID(REAGENTBANK_CONTAINER, slotID) then
			used = used + 1
		end
	end

	return numSlots - used, numSlots
end

function B:BankBagShown(bagID, numSlots)
	if bagID == REAGENTBANK_CONTAINER then
		if not B:IsReagentMerged() then
			return B.BankTab == 2
		end

		return numSlots > 0 and B.db.shownBags['bag'..bagID]
	end

	if not B:IsReagentMerged() and B.BankTab == 2 then
		return false
	end

	return numSlots > 0 and B.db.shownBags['bag'..bagID]
end

function B:Layout(isBank)
	if not E.private.bags.enable then return end

	local f = B:GetContainerFrame(isBank)
	if not f then return end

	local lastButton, lastRowButton, newBag
	local numContainerRows, numBags, numBagSlots = 0, 0, 0
	local buttonSpacing = isBank and B.db.bankButtonSpacing or B.db.bagButtonSpacing
	local buttonSize = E:Scale(isBank and B.db.bankSize or B.db.bagSize)
	local containerWidth = ((isBank and B.db.bankWidth) or B.db.bagWidth)
	local numContainerColumns = floor(containerWidth / (buttonSize + buttonSpacing))
	local holderWidth = ((buttonSize + buttonSpacing) * numContainerColumns) - buttonSpacing
	local bagSpacing = isBank and B.db.split.bankSpacing or B.db.split.bagSpacing
	local isSplit = B.db.split[isBank and 'bank' or 'player']
	local reverseSlots = B.db.reverseSlots

	f.totalSlots = 0
	f.holderFrame:SetWidth(holderWidth)

	if isBank and not f.fullBank then
		f.fullBank = select(2, GetNumBankSlots())
		f.purchaseBagButton:SetShown(not f.fullBank)
	end

	if not isBank then
		local currencies = f.currencyButton
		if B.numTrackedTokens == 0 then
			if f.bottomOffset > BOTTOM_OFFSET then
				f.bottomOffset = BOTTOM_OFFSET
			end
		else
			local currentRow = 1
			local rowWidth = 0
			for i = 1, B.numTrackedTokens do
				local token = currencies[i]
				if not token then return end

				local tokenWidth = token.text:GetWidth() + 28
				rowWidth = rowWidth + tokenWidth
				if rowWidth > (B.db.bagWidth - (B.db.bagButtonSpacing * 4)) then
					currentRow = currentRow + 1
					rowWidth = tokenWidth
				end

				token:ClearAllPoints()

				if i == 1 then
					token:Point('TOPLEFT', currencies, 1, -3)
				elseif rowWidth == tokenWidth then
					token:Point('TOPLEFT', currencies, 1 , -3 -(24 * (currentRow - 1)))
				else
					token:Point('TOPLEFT', currencies, rowWidth - tokenWidth , -3 - (24 * (currentRow - 1)))
				end
			end

			local height = 24 * currentRow
			currencies:Height(height)

			local offset = height + BOTTOM_OFFSET
			if f.bottomOffset ~= offset then
				f.bottomOffset = offset
			end
		end
	end

	local rowsByBag, splitBag

	local function PlaceButton(button, startBag)
		if button:GetPoint() then
			button:ClearAllPoints()
		end

		if lastButton then
			local anchorPoint, relativePoint = (reverseSlots and 'BOTTOM' or 'TOP'), (reverseSlots and 'TOP' or 'BOTTOM')
			if startBag then
				button:Point(anchorPoint, lastRowButton, relativePoint, 0, reverseSlots and (buttonSpacing + bagSpacing) or -(buttonSpacing + bagSpacing))
				lastRowButton = button
				numContainerRows = numContainerRows + 1
				numBags = numBags + 1
				numBagSlots = 0
			elseif rowsByBag and numBagSlots % numContainerColumns == 0 then
				button:Point(anchorPoint, lastRowButton, relativePoint, 0, reverseSlots and buttonSpacing or -buttonSpacing)
				lastRowButton = button
				numContainerRows = numContainerRows + 1
			elseif (not rowsByBag) and (f.totalSlots - 1) % numContainerColumns == 0 then
				button:Point(anchorPoint, lastRowButton, relativePoint, 0, reverseSlots and buttonSpacing or -buttonSpacing)
				lastRowButton = button
				numContainerRows = numContainerRows + 1
			else
				anchorPoint, relativePoint = (reverseSlots and 'RIGHT' or 'LEFT'), (reverseSlots and 'LEFT' or 'RIGHT')
				button:Point(anchorPoint, lastButton, relativePoint, reverseSlots and -buttonSpacing or buttonSpacing, 0)
			end
		else
			local anchorPoint = reverseSlots and 'BOTTOMRIGHT' or 'TOPLEFT'
			button:Point(anchorPoint, f.holderFrame, anchorPoint, 0, (reverseSlots and f.bottomOffset - BOTTOM_OFFSET or 0) - (reverseSlots and 2 or 0))
			lastRowButton = button
			numContainerRows = numContainerRows + 1
		end

		lastButton = button
		numBagSlots = numBagSlots + 1
	end

	local showCompact = false

	for _, bagID in next, f.BagIDs do
		local bag = f.Bags[bagID]
		local numSlots = B:GetContainerNumSlots(bagID)
		local bagShown = (isBank and B:BankBagShown(bagID, numSlots)) or (not isBank and numSlots > 0 and B.db.shownBags['bag'..bagID])

		bag.numSlots = numSlots
		bag:SetShown(bagShown)

		if bagShown then
			for slotID, slot in ipairs(bag) do
				slot:SetShown(slotID <= numSlots)
			end

			local mainBag = bagID ~= BANK_CONTAINER and bagID ~= BACKPACK_CONTAINER
			local doSplit = B.db.split['bag'..bagID]
			local reagentBag = isBank and B:IsReagentMerged() and bagID == REAGENTBANK_CONTAINER
			local compactBag = reagentBag and B.db.reagentCompact and not f.reagentCompactExpanded

			splitBag = reagentBag or (isSplit and not not (mainBag and doSplit))
			rowsByBag = isSplit or reagentBag

			local placed = 0
			for slotID = 1, numSlots do
				local slot = bag[slotID]

				if compactBag and not GetContainerItemID(bagID, slotID) then
					slot:Hide()
				else
					f.totalSlots = f.totalSlots + 1
					placed = placed + 1

					slot:SetID(slotID)
					slot:SetSize(buttonSize, buttonSize)
					slot.JunkIcon:SetSize(buttonSize * 0.5, buttonSize * 0.5)

					PlaceButton(slot, splitBag and placed == 1)
				end
			end

			if compactBag then
				local free = B:GetReagentFreeSlots()
				showCompact = free > 0

				if showCompact then
					f.reagentCompact:SetSize(buttonSize, buttonSize)
					PlaceButton(f.reagentCompact, splitBag and placed == 0)
				end
			end
		end
	end

	if isBank then
		f.reagentCompact:SetShown(showCompact)

		if showCompact then
			B:UpdateReagentCount()
		end
	end

	local splitOffset = numBags * bagSpacing
	local buttonsHeight = (numContainerRows > 0 and (((buttonSize + buttonSpacing) * numContainerRows) - buttonSpacing)) or 0
	f:SetSize(containerWidth, buttonsHeight + f.topOffset + f.bottomOffset + splitOffset + ((isBank and not B:IsReagentMerged()) and BANK_TAB_OFFSET or 0))
	f:SetFrameStrata(B.db.strata or 'HIGH')
end

function B:TotalSlotsChanged(bagFrame)
	local total = 0
	for _, bagID in next, bagFrame.BagIDs do
		if not bagFrame.isBank or B:IsReagentMerged() or ((bagID == REAGENTBANK_CONTAINER) == (B.BankTab == 2)) then
			total = total + B:GetContainerNumSlots(bagID)
		end
	end

	return bagFrame.totalSlots ~= total
end

function B:UpdateLayouts()
	B:Layout()
	B:Layout(true)
end

function B:UpdateLayout(frame)
	for index in next, frame.BagIDs do
		B:SetBagAssignments(frame.ContainerHolder[index])
	end
end

-- Taken from WoW API, modified by Crum
function B:BankFrameItemButton_Update(holder)
    local inventoryID = ContainerIDToInventoryID(holder.BagID)
    local buttonID = holder:GetID()
    local textureName = GetInventoryItemTexture('player', inventoryID)
    local _, slotTextureName = GetInventorySlotInfo('Bag'..buttonID)
	holder.hasItem = false

    if textureName then
        holder.icon:SetTexture(textureName)
        holder.icon:Show()
        holder.hasItem = true
    elseif slotTextureName and holder.isBag then
        holder.icon:SetTexture(slotTextureName)
        holder.icon:Show()
        holder.hasItem = false
    else
        holder.icon:Hide()
        holder.hasItem = false
    end

    BankFrameItemButton_UpdateLocked(holder)
    BankFrame_UpdateCooldown(holder.BagID, holder)
end

function B:UpdateBankBagIcon(holder)
	if not holder then return end

	B:BankFrameItemButton_Update(holder)

	local numSlots = GetNumBankSlots()
	local color = ((holder.index - 1) <= numSlots) and 1 or 0.1
	holder.icon:SetVertexColor(1, color, color)
end

function B:SetBagAssignments(holder, skip)
	if not holder then return true end

	if holder.BagID == REAGENTBANK_CONTAINER then
		holder:Size(B.db.bankSize)

		return true
	end

	local frame, bag = holder.frame, holder.bag
	holder:Size(frame.isBank and B.db.bankSize or B.db.bagSize)

	if holder.BagID == KEYRING_CONTAINER then
		bag.type = B.BagIndice.keyring
	else
		bag.type = select(2, GetContainerNumFreeSlots(holder.BagID))
	end

	if not skip and B:TotalSlotsChanged(frame) then
		B:Layout(frame.isBank)
	end

	if frame.isBank and frame:IsShown() then
		if holder.BagID ~= BANK_CONTAINER then
			B:UpdateBankBagIcon(holder)
		end

		local containerID = holder.index - 1
		local purchased = containerID <= GetNumBankSlots()

		holder.shownIcon:SetShown(purchased)

		if purchased then
			SetItemButtonTextureVertexColor(holder, 1, 1, 1)
			holder.tooltipText = ''

			B:SetBagShownTexture(holder.shownIcon, B:IsBagShown(holder.BagID))
		else
			SetItemButtonTextureVertexColor(holder, 1, .1, .1)
			holder.tooltipText = _G.BANK_BAG_PURCHASE

			if not frame.notPurchased[containerID] then
				frame.notPurchased[containerID] = holder
			end
		end
	end
end

function B:UpdateDelayedContainer(frame)
	for bagID, container in next, frame.DelayedContainers do
		if bagID ~= BACKPACK_CONTAINER then
			B:SetBagAssignments(container)
		end

		local bag = frame.Bags[bagID]
		if bag and bag.needsUpdate then
			B:UpdateBagSlots(frame, bagID)
			bag.needsUpdate = nil
		end

		frame.DelayedContainers[bagID] = nil
	end
end

function B:DelayedContainer(bagFrame, event, bagID)
	local container = bagID and bagFrame.ContainerHolderByBagID[bagID]
	if container then
		bagFrame.DelayedContainers[bagID] = container

		if event == 'BAG_CLOSED' then -- let it call layout
			bagFrame.totalSlots = 0
		else
			bagFrame.Bags[bagID].needsUpdate = true
		end
	end
end

function B:Container_OnEvent(event, ...)
	if event == 'PLAYERBANKBAGSLOTS_CHANGED' then
		for containerID, holder in next, self.notPurchased do
			self.notPurchased[containerID] = nil

			B:SetBagAssignments(holder, true)
		end
	elseif event == 'PLAYERBANKSLOTS_CHANGED' then
		local slotID = ...
		local index = (slotID <= NUM_BANKGENERIC_SLOTS) and BANK_CONTAINER or (slotID - NUM_BANKGENERIC_SLOTS)
		local default = index == BANK_CONTAINER
		local bagID = self.BagIDs[default and 1 or index+1]
		if not bagID then return end

		if self:IsShown() then -- when its shown we only want to update the default bank bags slot
			if default then -- the other bags are handled by BAG_UPDATE
				B:UpdateSlot(B.BankFrame, bagID, slotID)
			end
		else
			local bag = self.Bags[bagID]
			self.staleBags[bagID] = bag

			if default then
				bag.staleSlots[slotID] = true
			end
		end
	elseif event == 'BAG_UPDATE' then
		local id = ...
		if not self.Bags[id] then return end

		if not self.isBank and not self:IsShown() then
			self.staleBags[id] = self.Bags[id]
			return
		end

		B:UpdateContainerIcons()
		B:SetBagAssignments(self.ContainerHolderByBagID[id])
		B:UpdateBagSlots(self, id)
	elseif event == 'BAG_CLOSED' then
		E:Delay(0.01, B.UpdateDelayedContainer, B, self) --Delay it to next frame to allow other addons to update their bag frames first. hook B:UpdateDelayedContainer(self)
	elseif (event == 'QUEST_ACCEPTED' or event == 'QUEST_LOG_UPDATE') and self:IsShown() then
		for slot in next, B.QuestSlots do
			B:UpdateSlot(self, slot.BagID, slot.SlotID)
		end
	elseif event == 'ITEM_LOCK_CHANGED' then
		B:UpdateSlot(self, ...)
	elseif event == 'PLAYERREAGENTBANKSLOTS_CHANGED' then
		local slotID = ...
		B:UpdateReagentCompact()
		if self:IsShown() then
			if slotID then
				B:UpdateSlot(self, REAGENTBANK_CONTAINER, slotID)
			else
				B:UpdateBagSlots(self, REAGENTBANK_CONTAINER)
			end
		else
			local bag = self.Bags[REAGENTBANK_CONTAINER]
			if bag then
				self.staleBags[REAGENTBANK_CONTAINER] = bag
				bag.needsUpdate = true
			end
		end
	elseif event == 'REAGENTBANK_UPDATE' then
		B:UpdateReagentCompact()

		if self:IsShown() then
			B:UpdateBagSlots(self, REAGENTBANK_CONTAINER)
		else
			local bag = self.Bags[REAGENTBANK_CONTAINER]
			if bag then
				self.staleBags[REAGENTBANK_CONTAINER] = bag
				bag.needsUpdate = true
			end
		end
	end
end

function B:UpdateTokensIfVisible()
	if B.BagFrame:IsVisible() then
		B:UpdateTokens()
	end
end

function B:UpdateTokens()
	local bagFrame = B.BagFrame
	local currencies = bagFrame.currencyButton
	for _, button in ipairs(currencies) do
		button:Hide()
	end

	local currencyFormat = B.db.currencyFormat
	local numCurrencies = currencyFormat ~= 'NONE' and MAX_WATCHED_TOKENS or 0

	local numTokens = 0
	for i = 1, numCurrencies do
		local info = B:GetBackpackCurrencyInfo(i)
		if not (info and info.name) then break end

		local button = currencies[i]
		button.extraCurrencyType = info.currencyTypesID
		button.itemID = info.itemID
		button:Show()

		local icon = button.icon or button.Icon
		icon:SetTexture(info.iconFileID)

		if info.name == _G.HONOR_POINTS then
			icon:SetTexCoord(0.06325, 0.59375, 0.03125, 0.57375)
		elseif info.name == _G.ARENA_POINTS then
			icon:SetTexCoord(0.06325, 1, 0.03125, 1)
		end

		if B.db.currencyFormat == 'ICON_TEXT' then
			button.text:SetText(info.name..': '..BreakUpLargeNumbers(info.quantity))
		elseif B.db.currencyFormat == 'ICON_TEXT_ABBR' then
			button.text:SetText(E:AbbreviateString(info.name)..': '..BreakUpLargeNumbers(info.quantity))
		elseif B.db.currencyFormat == 'ICON' then
			button.text:SetText(BreakUpLargeNumbers(info.quantity))
		end

		numTokens = numTokens + 1
	end

	if numTokens ~= B.numTrackedTokens then
		B.numTrackedTokens = numTokens
		B:Layout()
	end
end

function B:UpdateGoldText()
	B.BagFrame.goldText:SetShown(B.db.moneyFormat ~= 'HIDE')
	B.BagFrame.goldText:SetText(E:FormatMoney(GetMoney() - GetCursorMoney() - GetPlayerTradeMoney(), B.db.moneyFormat, not B.db.moneyCoins))
end

B.ExcludeGrays = {
	[3300] = "Rabbit's Foot",
	[32888] = "The Relics of Terokk",
	[28664] = "Nitrin's Instructions",
}

local FORTUNE_COOKIE_FIRST_ID, FORTUNE_COOKIE_LAST_ID = 109196, 109961

function B:IsFortuneCookie(info)
	if not info.itemID or info.quality ~= 1 then return end

	return (info.itemID >= FORTUNE_COOKIE_FIRST_ID and info.itemID <= FORTUNE_COOKIE_LAST_ID) or info.name == L["Fortune Cookie Prediction"]
end

local function IsVendorGray(info)
	return info.itemID and not B.ExcludeGrays[info.itemID] and info.quality == 0
		and info.itemClassID and info.itemClassID ~= 12 and not info.hasNoValue
		and info.itemPrice and info.itemPrice > 0
end

function B:GetGrays(vendor, delete)
	local value, cookies = 0, 0
	local deleteCookies = B.db.vendorGrays.deleteFortuneCookie

	for _, bagID in next, (B.BagFrame and B.BagFrame.BagIDs) or bagIDs do
		if bagID ~= KEYRING_CONTAINER then
			for slotID = 1, B:GetContainerNumSlots(bagID) do
				local info = B:GetContainerItemInfo(bagID, slotID)
				local itemLink = info.hyperlink
				if itemLink then
					local stackCount = info.stackCount or 1

					if deleteCookies and B:IsFortuneCookie(info) then
						cookies = cookies + 1

						if delete then
							tinsert(B.SellFrame.Info.itemList, {bagID, slotID, itemLink, stackCount, 0})
						end
					elseif IsVendorGray(info) then
						local stackPrice = info.itemPrice * stackCount

						if vendor then
							local guid = not delete and GetContainerItemGUID and GetContainerItemGUID(bagID, slotID)
							tinsert(B.SellFrame.Info.itemList, {bagID, slotID, itemLink, stackCount, stackPrice, guid})
						else
							value = value + stackPrice
						end
					end
				end
			end
		end
	end

	return value, cookies
end

function B:GetGraysValue()
	return B:GetGrays()
end

local function HasVendorGraysButton()
	local button = B.BagFrame and B.BagFrame.vendorGraysButton
	if button and button:IsShown() then return true end

	local addon = E.Libs.AceAddon:GetAddon('AdiBags', true)
	local backpack = addon and addon:IsEnabled() and addon:GetModule('Backpack', true)
	local frame = backpack and backpack:IsEnabled() and backpack.frame
	return frame and frame.vendorGraysButton and frame.vendorGraysButton:IsShown()
end

local function BlockConcurrentSale()
	local button = _G.MerchantSellAllJunkButton
	if button and (B.vendorTimer or B.SellFrame:IsShown()) then
		button:Disable()
	end
end

local function RefreshJunkButton()
	local button = _G.MerchantSellAllJunkButton
	if button and button:IsShown() and _G.MerchantFrame:IsShown() then
		_G.MerchantFrame.updateJunkItems = true
	end
end

local function SetupJunkButton()
	local button = _G.MerchantSellAllJunkButton
	if not button then return end

	hooksecurefunc(button, 'SetShown', function(self, shown)
		if shown and HasVendorGraysButton() then self:Hide() end
	end)
	hooksecurefunc(button, 'SetEnabled', BlockConcurrentSale)
	B:RegisterMessage('AdiBags_BagFrameCreated', function()
		if button:IsVisible() and HasVendorGraysButton() then
			button:Hide()
			_G.MerchantFrame_UpdateRepairButtons()
		end
	end)
end

local function CancelVendorTimer()
	if B.vendorTimer then
		B:CancelTimer(B.vendorTimer)
		B.vendorTimer = nil
	end
end

local function IsCurrentMerchant(merchant)
	local frame = _G.MerchantFrame
	return merchant and frame and frame:IsShown() and frame.selectedTab ~= 2 and UnitGUID('npc') == merchant
end

function B:ScheduleVendorGrays()
	if B.vendorTimer or B.SellFrame:IsShown() then return end

	local merchant = UnitGUID('npc')
	B.vendorTimer = B:ScheduleTimer(function()
		B.vendorTimer = nil
		if IsCurrentMerchant(merchant) and B.db.vendorGrays.enable then
			B:VendorGrays()
		end
		if not B.SellFrame:IsShown() then RefreshJunkButton() end
	end, 0.5)
	BlockConcurrentSale()
end

function B:VendorGrays(delete)
	if B.SellFrame:IsShown() then return end

	local merchant = not delete and UnitGUID('npc')
	if not delete and not IsCurrentMerchant(merchant) then
		if not _G.MerchantFrame or not _G.MerchantFrame:IsShown() then E:Print(L["You must be at a vendor."]) end
		return
	end

	-- our sell grays
	B:GetGrays(true, delete)

	local numItems = #B.SellFrame.Info.itemList
	if numItems < 1 then return end

	-- Resetting stuff
	B.SellFrame.Info.delete = delete or false
	B.SellFrame.Info.ProgressTimer = 0
	B.SellFrame.Info.SellInterval = B.db.vendorGrays.interval
	B.SellFrame.Info.merchant = merchant
	B.SellFrame.Info.ProgressMax = numItems
	B.SellFrame.Info.goldGained = 0
	B.SellFrame.Info.itemsSold = 0

	B.SellFrame.statusbar:SetValue(0)
	B.SellFrame.statusbar:SetMinMaxValues(0, B.SellFrame.Info.ProgressMax)
	B.SellFrame.statusbar.ValueText:SetText('0 / '..B.SellFrame.Info.ProgressMax)

	if not delete then -- Time to sell
		CancelVendorTimer()
		B.SellFrame:Show()
		BlockConcurrentSale()
	end
end

function B:VendorGrayCheck()
	local value, cookies = B:GetGraysValue()
	local atVendor = _G.MerchantFrame:IsShown()
	if value == 0 and (atVendor or cookies == 0) then
		E:Print(L["No gray items to sell."])
	elseif not atVendor then
		E.PopupDialogs.DELETE_GRAYS.Money = value
		E:StaticPopup_Show('DELETE_GRAYS')
	else
		B:VendorGrays()
	end
end

function B:SetButtonTexture(button, texture, left, right, top, bottom)
	button:SetNormalTexture(texture)
	button:SetPushedTexture(texture)
	button:SetDisabledTexture(texture)

	local Normal, Pushed, Disabled = button:GetNormalTexture(), button:GetPushedTexture(), button:GetDisabledTexture()

	Normal:SetInside()
	Pushed:SetInside()
	Disabled:SetInside()
	Disabled:SetDesaturated(true)

	if not left then
		left, right, top, bottom = unpack(E.TexCoords)
	end

	Normal:SetTexCoord(left, right, top, bottom)
	Pushed:SetTexCoord(left, right, top, bottom)
	Disabled:SetTexCoord(left, right, top, bottom)
end

function B:BagItemAction(holder, func, id)
	if CursorHasItem() then
		if func then func(id) end
	elseif IsShiftKeyDown() then
		B:ToggleContainer(holder)
	end
end

function B:SetBagShownTexture(icon, shown)
	local texture = shown and (_G.READY_CHECK_READY_TEXTURE or READY_TEX) or (_G.READY_CHECK_NOT_READY_TEXTURE or NOT_READY_TEX)
	icon:SetTexture(texture)
end

function B:IsBagShown(bagID)
	return bagID and B.db.shownBags['bag'..bagID]
end

function B:SetBagShown(bagID, shown)
	B.db.shownBags['bag'..bagID] = shown
end

function B:ToggleContainer(holder)
	if not holder then return end

	local swap = not B:IsBagShown(holder.BagID)

	B:SetBagShown(holder.BagID, swap)
	B:SetBagShownTexture(holder.shownIcon, swap)

	if B:AnyBagsShown() then
		B:Layout(holder.isBank) -- Only call Layout if the frame is staying open.

		return true
	else
		B:CloseAllBags()
	end
end

function B:UpdateContainerIcons()
	if not B.BagFrame then return end

	-- this only executes for the main bag, the bank bag doesn't use this
	for bagID, holder in next, B.BagFrame.ContainerHolderByBagID do
		B:UpdateContainerIcon(holder, bagID)
	end
end

function B:UpdateContainerIcon(holder, bagID)
	if not holder or not bagID or bagID == BACKPACK_CONTAINER or bagID == KEYRING_CONTAINER then return end

	holder.icon:SetTexture(GetInventoryItemTexture('player', holder:GetID()) or DEFAULT_ICON)
end

function B:UnregisterBagEvents(bagFrame)
	bagFrame:UnregisterAllEvents() -- Unregister to prevent unnecessary updates during sorting
end

function B:ConstructContainerName(isBank, bagNum)
	return format('ElvUI%sBag%d%s', isBank and 'Bank' or 'Main', bagNum, 'Slot')
end

function B:ConstructContainerHolder(f, bagID, isBank, name, index)
	local bagNum = isBank and (bagID == BANK_CONTAINER and 0 or (bagID - bankOffset)) or (bagID - 1)
	local holderName = bagID == BACKPACK_CONTAINER and 'ElvUIMainBagBackpack' or bagID == KEYRING_CONTAINER and 'ElvUIKeyRing' or B:ConstructContainerName(isBank, bagNum)
	local inherit = isBank and 'BankItemButtonBagTemplate' or 'ItemButtonTemplate'

	local holder = CreateFrame('CheckButton', holderName, f.ContainerHolder, inherit)
	f.ContainerHolderByBagID[bagID] = holder
	f.ContainerHolder[index] = holder

	holder.isBank = isBank
	holder.bagFrame = f
	holder.UpdateTooltip = nil -- This is needed to stop constant updates. It will still get updated by OnEnter.

	holder:SetTemplate(B.db.transparent and 'Transparent', true)
	holder:StyleButton()

	holder:SetNormalTexture(E.ClearTexture)
	holder:SetPushedTexture(E.ClearTexture)
	if holder.SetCheckedTexture then
		holder:SetCheckedTexture(E.ClearTexture)
	end

	holder:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
	holder:SetScript('OnEnter', B.Holder_OnEnter)
	holder:SetScript('OnLeave', B.Holder_OnLeave)
	holder:SetScript('OnClick', B.Holder_OnClick)

	if not holder.animIcon then
		holder.animIcon = CreateFrame('Model', '$parentItemAnim', holder, 'ItemAnimTemplate')
		holder.animIcon:SetPoint('BOTTOMRIGHT', -10, 0)
	end

	holder.icon = holder:CreateTexture(nil, 'ARTWORK')
	holder.icon:SetTexCoords()
	holder.icon:SetTexture(bagID == KEYRING_CONTAINER and [[Interface\ICONS\INV_Misc_Key_03]] or E.Media.Textures.Backpack)
	holder.icon:SetInside()

	if holder.UpdateTextures then
		holder.UpdateTextures = E.noop
		holder.SetItemButtonQuality = E.noop
		holder.SetItemButtonTexture = B.Holder_SetItemButtonTexture
	end

	if holder.IconBorder then -- added by HD Interface patch
		holder.IconBorder:SetAlpha(0)
	end

	local iconTexture = _G[holder:GetName()..'IconTexture']
	iconTexture:SetDrawLayer('BACKGROUND')
	iconTexture:SetTexture(nil)

	if holder.backgroundTextureName then -- added by HD Interface patch
		holder.backgroundTextureName = nil
	end

	holder.shownIcon = holder:CreateTexture(nil, 'OVERLAY', nil, 1)
	holder.shownIcon:Size(16)
	holder.shownIcon:Point('BOTTOMLEFT', 1, 1)

	B:SetBagShownTexture(holder.shownIcon, B.db.shownBags['bag'..bagID])

	if bagID == BACKPACK_CONTAINER then
		holder:SetScript('OnReceiveDrag', PutItemInBackpack)
	elseif bagID == KEYRING_CONTAINER then
		holder:SetScript('OnReceiveDrag', PutCursorInKeyRing)
	else
		holder:RegisterForDrag('LeftButton')
		holder:SetScript('OnDragStart', B.Holder_OnDragStart)
		holder:SetScript('OnReceiveDrag', B.Holder_OnReceiveDrag)

		if isBank then
			if bagID == REAGENTBANK_CONTAINER then
				holder:SetScript('OnClick', B.ReagentHolder_OnClick)
				holder:SetScript('OnDragStart', nil)
				holder:SetScript('OnReceiveDrag', nil)
				holder:SetShown(B:IsReagentMerged())
				holder.icon:SetTexture([[Interface\ICONS\INV_Enchant_DustArcane]])
			else
				holder:SetID(index == 1 and BANK_CONTAINER or (bagID - bankOffset))
				holder:RegisterEvent('PLAYERBANKSLOTS_CHANGED')
				holder:SetScript('OnEvent', BankFrameItemButton_UpdateLocked)
			end
		else
			holder:SetID(ContainerIDToInventoryID(bagID))

			B:UpdateContainerIcon(holder, bagID)
		end
	end

	if index == 1 then
		holder:Point('BOTTOMLEFT', f, 'TOPLEFT', 4, 5)
	else
		holder:Point('LEFT', f.ContainerHolder[index - 1], 'RIGHT', 4, 0)
	end

	if index == f.ContainerHolder.totalBags then
		local anchor = (bagID == REAGENTBANK_CONTAINER and f.ContainerHolder[index - 1]) or holder
		if anchor then
			f.ContainerHolder:Point('TOPRIGHT', anchor, 4, 4)
		end
	end

	local bagName = format('%sBag%d', name, bagNum)
	local bag = CreateFrame('Frame', bagName, f.holderFrame)

	bag.holder = holder
	bag.name = bagName
	bag:SetID(bagID)

	holder.BagID = bagID
	holder.bag = bag
	holder.frame = f
	holder.index = index

	f.Bags[bagID] = bag

	if bagID == BANK_CONTAINER or bagID == REAGENTBANK_CONTAINER then
		bag.staleSlots = {}
	end

	local containerSlots = (bagID == REAGENTBANK_CONTAINER and REAGENTBANK_NUM_SLOTS) or MAX_CONTAINER_ITEMS

	for slotID = 1, containerSlots do
		bag[slotID] = B:ConstructContainerButton(f, bagID, slotID)
	end

	return holder
end

function B:CoverButton_ClickBank()
	local _, full = GetNumBankSlots()
	if full then
		E:StaticPopup_Show('CANNOT_BUY_BANK_SLOT')
	else
		E:StaticPopup_Show('BUY_BANK_SLOT')
	end
end

function B:BagsButton_ClickBank()
	B:ClickSound()

	local f = self.bagFrame
	ToggleFrame(f.ContainerHolder)
end

function B:BagsButton_ClickBag()
	local frame = self.bagFrame
	ToggleFrame(frame.ContainerHolder)
end

function B:ConstructPurchaseButton(frame, text, texture, template)
	local button = CreateFrame('Button', nil, frame, template)
	button:Size(20)
	button:SetTemplate()
	button:Point('RIGHT', frame.bagsButton, 'LEFT', -5, 0)

	B:SetButtonTexture(button, texture or [[Interface\ICONS\INV_Misc_Coin_01]])
	button:StyleButton(nil, true)

	button.ttText = text

	button:SetScript('OnEnter', B.Tooltip_Show)
	button:SetScript('OnLeave', GameTooltip_Hide)

	return button
end

function B:IsMoveKeyDown()
	local key = B.db.bagMoveModifier or 'SHIFT'

	return key == 'NONE' or (key == 'SHIFT' and IsShiftKeyDown()) or (key == 'CTRL' and IsControlKeyDown()) or (key == 'ALT' and IsAltKeyDown()) or false
end

function B:Container_OnDragStart()
	if B:IsMoveKeyDown() then
		self:StartMoving()
	end
end

function B:Container_OnDragStop()
	self:StopMovingOrSizing()
end

function B:Container_OnClick()
	if IsControlKeyDown() then
		B.PostBagMove(self.mover)
	end
end

function B:Container_HelpTooltip()
	GameTooltip:SetOwner(self, 'ANCHOR_TOPLEFT', 0, 4)
	GameTooltip:ClearLines()
	local key = B.db.bagMoveModifier or 'SHIFT'
	local keyText = (key == 'CTRL' and L["CTRL_KEY_TEXT"]) or (key == 'ALT' and L["ALT_KEY_TEXT"]) or L["SHIFT_KEY_TEXT"]

	if key == 'NONE' then
		GameTooltip:AddDoubleLine(L["Drag:"], L["Temporary Move"], 1, 1, 1)
	else
		GameTooltip:AddDoubleLine(format(L["Hold %s + Drag:"], keyText), L["Temporary Move"], 1, 1, 1)
	end
	GameTooltip:AddDoubleLine(L["Hold Control + Right Click:"], L["Reset Position"], 1, 1, 1)
	GameTooltip:Show()
end

function B:Container_ClickStackBag()
	if B.SortUpdateTimer:IsShown() then return end

	local bagFrame = self.bagFrame
	local gather = IsShiftKeyDown()

	B:UnregisterBagEvents(bagFrame)
	bagFrame.sortingSlots = true

	local sorting = (gather and B:CommandDecorator(B.Stack, 'bank bags')) or B:CommandDecorator(B.Compress, 'bags')
	local moves = gather and B:StackReagentsToBags() or 0

	if moves > 0 then
		E:Delay((moves * 0.1) + 0.3, sorting)
	else
		sorting()
	end
end

function B:Container_ClickStackBank()
	local store = IsShiftKeyDown()

	local sorting = (store and B:CommandDecorator(B.Stack, 'bags bank')) or B:CommandDecorator(B.Compress, 'bank')
	local moves = store and B:PushReagentsToBank({ B.BagFrame, B.BankFrame }, true) or 0

	if moves > 0 then
		E:Delay((moves * 0.1) + 0.3, sorting)
	else
		sorting()
	end
end

function B:Container_ClickSortBag()
	local bagFrame = self.bagFrame
	B:UnregisterBagEvents(bagFrame)

	if not bagFrame.sortingSlots then
		B:SortingFadeBags(bagFrame, true)
	end

	local sorting = B:CommandDecorator(B.SortBags, 'bags')
	sorting()
end

function B:Container_ClickSortBank()
	local bagFrame = self.bagFrame
	if not bagFrame.holderFrame:IsShown() or bagFrame.sortingSlots or B.SortUpdateTimer:IsShown() then return end

	local moves = B:PushReagentsToBank({ bagFrame })
	if moves > 0 then
		bagFrame.sortingSlots = true
		E:Delay((moves * 0.1) + 0.3, B.SortBankBags, B, bagFrame)
	else
		B:SortBankBags(bagFrame)
	end
end

function B:BankTab_OnEnter()
	self:SetBackdropBorderColor(unpack(E.media.rgbvaluecolor))
end

function B:BankTab_OnLeave()
	if B.BankTab ~= self.index then
		self:SetBackdropBorderColor(unpack(E.media.bordercolor))
	end
end

function B:ConstructBankTab(frame, name, index, text, width)
	local tab = CreateFrame('Button', name..'Tab'..index, frame)
	tab:Size(width, 24)
	tab:SetTemplate()
	tab:SetText(text)
	tab:GetFontString():FontTemplate(nil, 12)

	tab.index = index

	tab:SetScript('OnClick', function() B:ShowBankTab(frame, index) end)
	tab:SetScript('OnEnter', B.BankTab_OnEnter)
	tab:SetScript('OnLeave', B.BankTab_OnLeave)

	return tab
end

function B:Container_ClickSortReagent()
	SortReagentBankBags()
end

function B:UpdateReagentCount()
	local f = B.BankFrame
	if not f or not f.reagentCompact then return end

	local free, total = B:GetReagentFreeSlots()
	local used = total - free
	f.reagentCompact.free, f.reagentCompact.total = free, total
	f.reagentCompact.used = used
	f.reagentCompact.Count:SetText(free)
end

function B:LayoutBank()
	B:Layout(true)
end

function B:UpdateReagentCompact()
	local f = B.BankFrame
	if not f or not f.reagentCompact then return end

	local used = f.reagentCompact.used

	B:UpdateReagentCount()

	if B:IsReagentCompact() and used ~= f.reagentCompact.used then
		E:DelayedUpdate(B.LayoutBank)
	end
end

function B:ReagentCompact_OnEnter()
	GameTooltip:SetOwner(self, 'ANCHOR_LEFT')
	GameTooltip:AddDoubleLine(REAGENT_BANK, format('%d/%d', self.used or 0, self.total or 0), 1, 1, 1, 1, 1, 1)
	GameTooltip:AddLine(' ')
	GameTooltip:AddLine(L["Left Click: Deposit Reagents"], .8, .8, .8)
	GameTooltip:AddLine(L["Right Click: Expand"], .8, .8, .8)
	GameTooltip:Show()
end

function B:ReagentCompact_OnClick(button)
	if button == 'RightButton' then
		B.BankFrame.reagentCompactExpanded = true
		B:Layout(true)
	else
		DepositReagentBank()
	end
end

function B:ReagentHolder_OnClick()
	B:BagItemAction(self)
end

function B:UpdateReagentHolder(f)
	local holder = f.ContainerHolderByBagID[REAGENTBANK_CONTAINER]
	if not holder then return end

	local merged = B:IsReagentMerged()
	holder:SetShown(merged)

	local anchor = (merged and holder) or f.ContainerHolder[holder.index - 1]
	if anchor then
		f.ContainerHolder:Point('TOPRIGHT', anchor, 4, 4)
	end
end

function B:PushReagentsToBank(frames, stackedOnly)
	if not B:CanUseReagentBank() then return 0 end

	local stacked
	if stackedOnly then
		stacked = {}

		for slotID = 1, B:GetContainerNumSlots(REAGENTBANK_CONTAINER) do
			local itemID = GetContainerItemID(REAGENTBANK_CONTAINER, slotID)
			if itemID then
				stacked[itemID] = true
			end
		end
	end

	local moves = 0
	for _, frame in next, frames do
		for _, bagID in next, frame.BagIDs do
			if bagID ~= REAGENTBANK_CONTAINER and bagID ~= KEYRING_CONTAINER then
				for slotID = 1, B:GetContainerNumSlots(bagID) do
					local itemID = GetContainerItemID(bagID, slotID)
					local wanted = itemID and ((stacked and stacked[itemID]) or (not stacked and IsReagentItem(itemID)))

					if wanted then
						moves = moves + 1
						E:Delay(moves * 0.1, UseContainerItem, bagID, slotID, nil, true)
					end
				end
			end
		end
	end

	return moves
end

function B:StackReagentsToBags()
	if not B:CanUseReagentBank() then return 0 end

	local stacked = {}
	for _, bagID in next, B.BagFrame.BagIDs do
		if bagID >= 0 then
			for slotID = 1, B:GetContainerNumSlots(bagID) do
				local itemID = GetContainerItemID(bagID, slotID)
				if itemID then
					stacked[itemID] = true
				end
			end
		end
	end

	local moves = 0
	for slotID = 1, B:GetContainerNumSlots(REAGENTBANK_CONTAINER) do
		local itemID = GetContainerItemID(REAGENTBANK_CONTAINER, slotID)
		if itemID and stacked[itemID] then
			moves = moves + 1
			E:Delay(moves * 0.1, UseContainerItem, REAGENTBANK_CONTAINER, slotID)
		end
	end

	return moves
end

function B:SortBankBags(frame)
	B:UnregisterBagEvents(frame)
	B:SortingFadeBags(frame, true)

	local sorting = B:CommandDecorator(B.SortBags, 'bank')
	sorting()
end

function B:Container_ClickDepositReagent()
	DepositReagentBank()
end

function B:Container_ClickPurchaseReagent()
	PlaySound(IG_MAINMENU_OPTION)
	StaticPopup_Show('CONFIRM_BUY_REAGENTBANK_TAB')
end

function B:Container_ClickGold()
	E:StaticPopup_Show('PICKUP_MONEY')
end

function B:Container_ToggleKeyring()
	local bagFrame = self.bagFrame
	local holder = bagFrame.ContainerHolderByBagID
	local keyring = holder and holder[KEYRING_CONTAINER]
	if keyring then
		B:ToggleContainer(keyring)
	end
end

function B:ConstructContainerFrame(name, isBank)
	local strata = B.db.strata or 'HIGH'

	local f = CreateFrame('Button', name, E.UIParent)
	f:SetTemplate('Transparent')
	f:SetFrameStrata(strata)
	B:SetupItemGlow(f)

	f.events = (isBank and bankEvents) or bagEvents
	f.DelayedContainers = {}
	f.firstOpen = true
	f:Hide()

	f.isBank = isBank
	f.topOffset = TOP_OFFSET
	f.bottomOffset = BOTTOM_OFFSET
	f.BagIDs = (isBank and bankIDs) or bagIDs
	f.staleBags = {} -- bags to refresh on next open
	f.Bags = {}

	local mover = (isBank and _G.ElvUIBankMover) or _G.ElvUIBagMover
	if mover then
		f:Point(mover.POINT, mover)
		f.mover = mover
	end

	--Allow dragging the frame around
	f:SetMovable(true)
	f:RegisterForDrag('LeftButton', 'RightButton')
	f:RegisterForClicks('AnyUp')
	f:SetScript('OnEvent', B.Container_OnEvent)
	f:SetScript('OnShow', B.Container_OnShow)
	f:SetScript('OnHide', B.Container_OnHide)
	f:SetScript('OnDragStart', B.Container_OnDragStart)
	f:SetScript('OnDragStop', B.Container_OnDragStop)
	f:SetScript('OnClick', B.Container_OnClick)

	f.closeButton = CreateFrame('Button', name..'CloseButton', f, 'UIPanelCloseButton')
	f.closeButton:Point('TOPRIGHT', 5, 5)

	f.helpButton = CreateFrame('Button', name..'HelpButton', f)
	f.helpButton:Point('RIGHT', f.closeButton, 'LEFT', 0, 0)
	f.helpButton:Size(16)
	B:SetButtonTexture(f.helpButton, E.Media.Textures.Help)
	f.helpButton:SetScript('OnLeave', GameTooltip_Hide)
	f.helpButton:SetScript('OnEnter', B.Container_HelpTooltip)

	S:HandleCloseButton(f.closeButton)

	f.holderFrame = CreateFrame('Frame', nil, f)
	f.holderFrame:Point('TOP', f, 'TOP', 0, -f.topOffset)
	f.holderFrame:Point('BOTTOM', f, 'BOTTOM', 0, BOTTOM_OFFSET + (isBank and BANK_TAB_OFFSET or 0))

	f.ContainerHolder = CreateFrame('Button', name..'ContainerHolder', f)
	f.ContainerHolder:Point('BOTTOMLEFT', f, 'TOPLEFT', 0, 1)
	f.ContainerHolder:SetTemplate('Transparent')
	f.ContainerHolder:Hide()
	f.ContainerHolder.totalBags = #f.BagIDs
	f.ContainerHolderByBagID = {}

	for index, bagID in next, f.BagIDs do
		B:ConstructContainerHolder(f, bagID, isBank, name, index)
	end

	--Stack/Transfer Button
	f.stackButton = CreateFrame('Button', name..'StackButton', f.holderFrame)
	f.stackButton.bagFrame = f
	f.stackButton:Size(20)
	f.stackButton:SetTemplate()
	B:SetButtonTexture(f.stackButton, E.Media.Textures.Planks)
	f.stackButton:StyleButton(nil, true)
	f.stackButton:SetScript('OnEnter', B.Tooltip_Show)
	f.stackButton:SetScript('OnLeave', GameTooltip_Hide)

	--Sort Button
	f.sortButton = CreateFrame('Button', name..'SortButton', f)
	f.sortButton.bagFrame = f
	f.sortButton:Point('RIGHT', f.stackButton, 'LEFT', -5, 0)
	f.sortButton:Size(20)
	f.sortButton:SetTemplate()
	B:SetButtonTexture(f.sortButton, E.Media.Textures.PetBroom)
	f.sortButton:StyleButton(nil, true)
	f.sortButton.ttText = L["Sort Bags"]
	f.sortButton:SetScript('OnEnter', B.Tooltip_Show)
	f.sortButton:SetScript('OnLeave', GameTooltip_Hide)

	if isBank and B.db.disableBankSort or (not isBank and B.db.disableBagSort) then
		f.sortButton:Disable()
	end

	--Toggle Bags Button
	f.bagsButton = CreateFrame('Button', name..'BagsButton', f.holderFrame)
	f.bagsButton.bagFrame = f
	f.bagsButton:Size(20)
	f.bagsButton:Point('RIGHT', f.sortButton, 'LEFT', -5, 0)
	f.bagsButton:SetTemplate()
	B:SetButtonTexture(f.bagsButton, E.Media.Textures.Backpack)
	f.bagsButton:StyleButton(nil, true)
	f.bagsButton.ttText = L["Toggle Bags"]
	f.bagsButton:SetScript('OnEnter', B.Tooltip_Show)
	f.bagsButton:SetScript('OnLeave', GameTooltip_Hide)

	--Search
	f.editBox = CreateFrame('EditBox', name..'EditBox', f)
	S:HandleEditBox(f.editBox, nil, true)
	f.editBox.backdrop:PointXY(-1)
	f.editBox:FontTemplate()
	f.editBox:Height(20)
	f.editBox:SetAutoFocus(false)
	f.editBox:SetFrameLevel(10)
	f.editBox:SetScript('OnEditFocusGained', EditBox_HighlightText)
	f.editBox:HookScript('OnTextChanged', B.SearchUpdate)
	f.editBox:SetScript('OnEscapePressed', B.SearchClear)
	f.editBox.clearButton:HookScript('OnClick', B.SearchClear)

	--Spinner
	f.spinnerIcon = CreateFrame('Frame', name..'SpinnerIcon', f.holderFrame)
	f.spinnerIcon:SetFrameLevel(20)
	f.spinnerIcon:EnableMouse(false)
	f.spinnerIcon:Hide()

	--Gold Text
	f.goldText = f:CreateFontString(nil, 'OVERLAY')
	f.goldText:FontTemplate()
	f.goldText:Point('RIGHT', f.helpButton, 'LEFT', -10, -2)
	f.goldText:SetJustifyH('RIGHT')

	f.pickupGold = CreateFrame('Button', nil, f)
	f.pickupGold:SetAllPoints(f.goldText)

	if isBank then
		f.notPurchased = {}
		f.fullBank = select(2, GetNumBankSlots())

		f.stackButton.ttText = L["Stack Items In Bank"]
		f.stackButton.ttText2 = L["Hold Shift:"]
		f.stackButton.ttText2desc = L["Move Stacks To Reagent Bank And Bank"]
		f.stackButton:Point('BOTTOMRIGHT', f.holderFrame, 'TOPRIGHT', -2, 4)
		f.stackButton:SetScript('OnClick', B.Container_ClickStackBank)

		--Sort Button
		f.sortButton:SetScript('OnClick', B.Container_ClickSortBank)

		f.bagsButton:SetScript('OnClick', B.BagsButton_ClickBank)

		f.purchaseBagButton = B:ConstructPurchaseButton(f, L["Purchase Bags"])
		f.purchaseBagButton:SetScript('OnClick', B.CoverButton_ClickBank)
		f.purchaseBagButton:SetShown(not f.fullBank)

		--Search
		f.editBox:Point('BOTTOMLEFT', f.holderFrame, 'TOPLEFT', E.Border, 4)
		f.editBox.backdrop:Point('BOTTOMRIGHT', 1, -1)

		f.bankTab = B:ConstructBankTab(f, name, 1, BANK, 80)
		f.bankTab:Point('BOTTOMLEFT', f, 'BOTTOMLEFT', 6, 3)

		f.reagentTab = B:ConstructBankTab(f, name, 2, REAGENT_BANK, 120)
		f.reagentTab:Point('LEFT', f.bankTab, 'RIGHT', 2, 0)

		f.depositReagentButton = B:ConstructPurchaseButton(f, REAGENTBANK_DEPOSIT, [[Interface\ICONS\INV_Enchant_DustArcane]])
		f.depositReagentButton:SetScript('OnClick', B.Container_ClickDepositReagent)
		f.depositReagentButton:Hide()

		f.reagentPurchaseButton = B:ConstructPurchaseButton(f, REAGENT_BANK, [[Interface\ICONS\INV_Misc_Coin_02]])
		f.reagentPurchaseButton.ttValue = GetReagentBankCost
		f.reagentPurchaseButton:SetScript('OnClick', B.Container_ClickPurchaseReagent)
		f.reagentPurchaseButton:Hide()

		f.reagentCompact = CreateFrame('Button', name..'ReagentCompact', f.holderFrame)
		f.reagentCompact:SetTemplate(B.db.transparent and 'Transparent', true)
		f.reagentCompact:StyleButton(nil, true)
		f.reagentCompact:SetBackdropBorderColor(unpack(REAGENT_BORDER))
		f.reagentCompact.forcedBorderColors = REAGENT_BORDER
		f.reagentCompact:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
		f.reagentCompact:SetScript('OnEnter', B.ReagentCompact_OnEnter)
		f.reagentCompact:SetScript('OnLeave', GameTooltip_Hide)
		f.reagentCompact:SetScript('OnClick', B.ReagentCompact_OnClick)

		f.reagentCompact.Count = f.reagentCompact:CreateFontString(nil, 'OVERLAY')
		f.reagentCompact.Count:Point('CENTER')
		f.reagentCompact.Count:FontTemplate(LSM:Fetch('font', B.db.countFont), B.db.countFontSize, B.db.countFontOutline)
		f.reagentCompact:Hide()
	else
		f.pickupGold:SetScript('OnClick', B.Container_ClickGold)

		--Stack/Transfer Button
		f.stackButton.ttText = L["Stack Items In Bags"]
		f.stackButton.ttText2 = L["Hold Shift:"]
		f.stackButton.ttText2desc = L["Pull Stacks From Bank And Reagent Bank"]
		f.stackButton:Point('BOTTOMRIGHT', f.holderFrame, 'TOPRIGHT', 0, 3)
		f.stackButton:SetScript('OnClick', B.Container_ClickStackBag)

		--Sort Button
		f.sortButton:SetScript('OnClick', B.Container_ClickSortBag)

		--Bags Button
		f.bagsButton:SetScript('OnClick', B.BagsButton_ClickBag)

		--Keyring Button
		f.keyButton = CreateFrame('Button', name..'KeyButton', f.holderFrame)
		f.keyButton.bagFrame = f
		f.keyButton:Size(20)
		f.keyButton:SetTemplate()
		f.keyButton:Point('RIGHT', f.bagsButton, 'LEFT', -5, 0)
		B:SetButtonTexture(f.keyButton, [[Interface\ICONS\INV_Misc_Key_03]])
		f.keyButton:StyleButton(nil, true)
		f.keyButton.ttText = BINDING_NAME_TOGGLEKEYRING
		f.keyButton:SetScript('OnEnter', B.Tooltip_Show)
		f.keyButton:SetScript('OnLeave', GameTooltip_Hide)
		f.keyButton:SetScript('OnClick', B.Container_ToggleKeyring)

		--Vendor Grays
		f.vendorGraysButton = CreateFrame('Button', nil, f.holderFrame)
		f.vendorGraysButton.bagFrame = f
		f.vendorGraysButton:Size(20)
		f.vendorGraysButton:SetTemplate()
		f.vendorGraysButton:Point('RIGHT', f.keyButton, 'LEFT', -5, 0)
		B:SetButtonTexture(f.vendorGraysButton, [[Interface\ICONS\INV_Misc_Coin_01]])
		f.vendorGraysButton:StyleButton(nil, true)
		f.vendorGraysButton.ttText = L["Vendor/Delete Grays"]
		f.vendorGraysButton.ttValue = B.GetGraysValue
		f.vendorGraysButton:SetScript('OnEnter', B.Tooltip_Show)
		f.vendorGraysButton:SetScript('OnLeave', GameTooltip_Hide)
		f.vendorGraysButton:SetScript('OnClick', B.VendorGrayCheck)

		--Search
		f.editBox:Point('BOTTOMLEFT', f.holderFrame, 'TOPLEFT', E.Border, 4)
		f.editBox:Point('RIGHT', f.vendorGraysButton, 'LEFT', -7, 0)
		f.editBox.backdrop:Point('BOTTOMRIGHT', 3, -1)

		--Currency
		f.currencyButton = CreateFrame('Frame', nil, f)
		f.currencyButton:Point('BOTTOM', 0, -6)
		f.currencyButton:Point('BOTTOMLEFT', f.holderFrame, 'BOTTOMLEFT', 0, -6)
		f.currencyButton:Point('BOTTOMRIGHT', f.holderFrame, 'BOTTOMRIGHT', 0, -6)
		f.currencyButton:Height(22)

		for i = 1, MAX_WATCHED_TOKENS do
			local currency = CreateFrame('Button', format('%sCurrencyButton%d', name, i), f.currencyButton, 'BackpackTokenTemplate')
			currency:Size(20)
			currency:SetTemplate()
			currency:SetID(i)

			local icon = (currency.icon or currency.Icon)
			icon:SetInside()
			icon:SetTexCoords()
			icon:SetDrawLayer('ARTWORK', 7)

			currency.text = currency:CreateFontString(nil, 'OVERLAY')
			currency.text:Point('LEFT', currency, 'RIGHT', 2, 0)
			currency.text:FontTemplate()
			currency:Hide()

			f.currencyButton[i] = currency
		end
	end

	tinsert(_G.UISpecialFrames, name)
	tinsert(B.BagFrames, f)

	return f
end

function B:GetBagSlotInfo(f, bagID, slotID)
	local name, parent, inherit
	local bag = f.Bags[bagID]

	parent = bag
	name = bag.name..'Slot'..slotID
	inherit = (bagID == BANK_CONTAINER) and 'BankItemButtonGenericTemplate' or 'ContainerFrameItemButtonTemplate'

	return name, parent, inherit
end

function B:ConstructContainerButton(f, bagID, slotID)
	local slotName, parent, inherit = B:GetBagSlotInfo(f, bagID, slotID)

	local slot = CreateFrame('CheckButton', slotName, parent, inherit)
	slot:StyleButton()
	slot:SetTemplate(B.db.transparent and 'Transparent', true)
	slot:SetScript('OnEvent', B.Slot_OnEvent)
	slot:HookScript('OnEnter', B.Slot_OnEnter)
	slot:HookScript('OnLeave', B.Slot_OnLeave)
	slot:SetID(slotID)

	slot:SetNormalTexture(E.ClearTexture)
	slot.emptyBackgroundAtlas = nil
	slot.emptyBackgroundTexture = nil

	if slot.Background then
		slot.Background:SetTexture(nil)
	end

	if slot.SetCheckedTexture then
		slot:SetCheckedTexture(E.ClearTexture)
	end

	slot.bagFrame = f
	slot.BagID = bagID
	slot.SlotID = slotID
	slot.name = slotName

	if bagID == REAGENTBANK_CONTAINER then
		slot:SetScript('OnEnter', B.ReagentSlot_OnEnter)
		slot.UpdateTooltip = B.ReagentSlot_UpdateTooltip
	elseif bagID >= 0 then
		slot:SetScript('PreClick', B.Slot_PreClick)
	end

	local newItemTexture = _G[slotName..'NewItemTexture']
	if newItemTexture then
		newItemTexture:Hide()
	end

	slot.Count = _G[slotName..'Count']
	UpdateCountPosition(slot)
	slot.Count:FontTemplate(LSM:Fetch('font', B.db.countFont), B.db.countFontSize, B.db.countFontOutline)

	if not slot.questIcon then
		slot.questIcon = _G[slotName..'IconQuestTexture'] or _G[slotName].IconQuestTexture
		slot.questIcon:SetTexture(E.Media.Textures.BagQuestIcon)
		slot.questIcon:SetTexCoord(0, 1, 0, 1)
		slot.questIcon:SetInside()
		slot.questIcon:Hide()
	end

	if not slot.JunkIcon then
		slot.JunkIcon = slot:CreateTexture(nil, 'OVERLAY')
		slot.JunkIcon:SetTexture(E.Media.Textures.BagJunkIcon)
		slot.JunkIcon:Point('TOPRIGHT', -1, -1)
		slot.JunkIcon:Hide()
	end

	if bagID == KEYRING_CONTAINER then
		slot.keyringTexture = slot:CreateTexture(nil, 'BORDER')
		slot.keyringTexture:SetAlpha(0.5)
		slot.keyringTexture:SetInside(slot)
		slot.keyringTexture:SetTexture([[Interface\ContainerFrame\KeyRing-Bag-Icon]])
		slot.keyringTexture:SetTexCoords()
		slot.keyringTexture:SetDesaturated(true)
	end

	if not slot.searchOverlay then
		slot.searchOverlay = slot:CreateTexture(nil, 'OVERLAY')
		slot.searchOverlay:SetTexture(0, 0, 0, 0.6)
		slot.searchOverlay:SetVertexColor(0, 0, 0)
		slot.searchOverlay:SetAllPoints()
		slot.searchOverlay:Hide()
	end

	slot.Cooldown = _G[slotName..'Cooldown']
	if slot.Cooldown then
		slot.Cooldown:HookScript('OnHide', B.Cooldown_OnHide)
		E:RegisterCooldown(slot.Cooldown, 'bags')
	end

	slot.icon = _G[slotName..'IconTexture']
	slot.icon:SetInside()
	slot.icon:SetTexCoords()

	slot.itemLevel = slot:CreateFontString(nil, 'ARTWORK', nil, 1)
	slot.itemLevel:Point(B.db.itemLevelPosition, B.db.itemLevelxOffset, B.db.itemLevelyOffset)
	slot.itemLevel:FontTemplate(LSM:Fetch('font', B.db.itemLevelFont), B.db.itemLevelFontSize, B.db.itemLevelFontOutline)

	slot.bindType = slot:CreateFontString(nil, 'ARTWORK', nil, 1)
	slot.bindType:Point('TOP', 0, -2)
	slot.bindType:FontTemplate(LSM:Fetch('font', B.db.itemLevelFont), B.db.itemLevelFontSize, B.db.itemLevelFontOutline)

	if not slot.newItemGlow then
		slot.newItemGlow = slot:CreateTexture(nil, 'OVERLAY')
		slot.newItemGlow:SetInside()
		slot.newItemGlow:SetTexture(E.Media.Textures.BagNewItemGlow)
		slot.newItemGlow:Hide()
		f.NewItemGlow.Fade:AddChild(slot.newItemGlow)
	end

	return slot
end

function B:IsMerchantOpening()
	local merchant = _G.MerchantFrame
	return merchant and merchant:IsShown() and not B.MerchantShown
end

function B:ToggleBag(bagID)
	if not bagID or B:GetContainerNumSlots(bagID) == 0 or B:IsMerchantOpening() then return end
	local shown = B.BagFrame:IsShown()
	local closed = not shown

	if B.BagBar then
		local justBackpack = B.BagBar.db.justBackpack
		if closed then -- reset shown
			local allShown = B:AllBagsShown()
			B:SetBagsShown(justBackpack)

			if justBackpack and not allShown then
				B:Layout() -- not all were shown
			end
		end

		local holder = B.BagFrame.ContainerHolderByBagID[bagID] or B.BankFrame.ContainerHolderByBagID[bagID]
		if (justBackpack or B:ToggleContainer(holder)) and (bagID ~= BACKPACK_CONTAINER or IsBagOpen(BACKPACK_CONTAINER)) then
			if closed then
				B:OpenBags()
			else
				B:BagBar_UpdateDesaturated()
			end
		else
			B:CloseAllBags()
		end
	elseif shown then
		B:CloseAllBags()
	elseif closed then
		B:OpenBags()
	end
end

function B:ToggleBackpack()
	if B:IsMerchantOpening() then return end

	B:ToggleAllBags(IsBagOpen(BACKPACK_CONTAINER))
end

function B:ToggleAllBags(show)
	if show == nil then
		show = not B.BagFrame:IsShown()
	end

	if not show then
		B:CloseAllBags()
	elseif B.BagBar then
		B:SetBagsShown(true)
		B:Layout()
		B:OpenBags()
		B:BagBar_UpdateDesaturated(false) -- force this when showing all
	else
		B:OpenBags()
	end
end

function B:AllBagsShown()
	for bagID in next, B.BagFrame.ContainerHolderByBagID do
		if not B:IsBagShown(bagID) then
			return false
		end
	end

	return true
end

function B:AnyBagsShown()
	for bagID in next, B.BagFrame.ContainerHolderByBagID do
		if B:IsBagShown(bagID) then
			return true
		end
	end
end

function B:SetBagsShown(show)
	for bagID, holder in next, B.BagFrame.ContainerHolderByBagID do
		if bagID ~= KEYRING_CONTAINER then
			B:SetBagShown(bagID, show)
			B:SetBagShownTexture(holder.shownIcon, show)
		end
	end
end

function B:OpenAllBags(frame)
	if not frame then return end

	local mail = frame == _G.MailFrame and frame:IsShown()
	local vendor = frame == _G.MerchantFrame and frame:IsShown()

	if (not mail and not vendor) or (mail and B.db.autoToggle.mail) or (vendor and B.db.autoToggle.vendor) then
		if B.BagBar then
			B:SetBagsShown(true)
			B:Layout()
			B:OpenBags()
			B:BagBar_UpdateDesaturated(false) -- force this when opening all
		else
			B:OpenBags()
		end
	else
		B:CloseAllBags()
	end
end

function B:Merchant_OnShow()
	B.MerchantShown = true

	if B.db.autoToggle.vendor then
		B:OpenBags()
	end

	if not B.BagFrame:IsShown() then
		CloseBackpack()
	end
end

function B:Merchant_OnHide()
	B.MerchantShown = nil
end

function B:ToggleSortButtonState(isBank)
	local button = (isBank and B.BankFrame.sortButton) or B.BagFrame.sortButton
	button:SetEnabled(not B.db[isBank and 'disableBankSort' or 'disableBagSort'])
end

function B:Container_OnShow()
	if not self.sortingSlots then
		B:SetListeners(self)
	end
end

function B:Container_OnHide()
	B:ClearListeners(self)
	B:BagFrameHidden(self)
	B:HideItemGlow(self)

	if self.isBank then
		CloseBankFrame()
	else
		CloseBackpack()

		for i = 1, NUM_BAG_FRAMES do
			CloseBag(i)
		end
	end

	if B.db.clearSearchOnClose and (B.BankFrame.editBox:GetText() ~= '' or B.BagFrame.editBox:GetText() ~= '') then
		B:SearchClear()
	end
end

function B:SetListeners(frame)
	for _, event in next, frame.events do
		frame:RegisterEvent(event)
	end

	if frame.isBank and frame.RegisterCustomEvent then
		frame:RegisterCustomEvent('PLAYERREAGENTBANKSLOTS_CHANGED')
		frame:RegisterCustomEvent('REAGENTBANK_UPDATE')
	end
end

function B:ClearListeners(frame)
	for _, event in next, frame.events do
		if not presistentEvents[event] then
			frame:UnregisterEvent(event)
		end
	end

	if frame.isBank and frame.UnregisterCustomEvent then
		frame:UnregisterCustomEvent('PLAYERREAGENTBANKSLOTS_CHANGED')
		frame:UnregisterCustomEvent('REAGENTBANK_UPDATE')
	end
end

function B:OpenSound()
	PlaySound(IG_BACKPACK_OPEN)
end

function B:CloseSound()
	PlaySound(IG_BACKPACK_CLOSE)
end

function B:ClickSound()
	PlaySound(IG_MAINMENU_OPTION)
end

function B:OpenBags()
	if B.BagFrame:IsShown() then return end

	local frame = B.BagFrame
	if frame.firstOpen or next(frame.staleBags) then
		B:UpdateContainerIcons()
		if frame.firstOpen then
			B:UpdateAllSlots(frame, true)
			frame.firstOpen = nil
		else
			for id in next, frame.staleBags do
				B:SetBagAssignments(frame.ContainerHolderByBagID[id])
				B:UpdateBagSlots(frame, id)
			end
		end
		wipe(frame.staleBags)
	end

	frame:Show()

	if B.BagBar then
		B:BagBar_UpdateDesaturated()
	end

	B:UpdateTokensIfVisible()

	B:OpenSound()

	TT:GameTooltip_SetDefaultAnchor(GameTooltip)
end
function B:CloseAllBags()
	if not B.BagFrame:IsShown() then
		return true -- for when the bank closes
	end

	B.BagFrame:Hide()

	if B.BagBar then
		B:BagBar_UpdateDesaturated(false) -- force this when closing
	end

	B:CloseSound()

	TT:GameTooltip_SetDefaultAnchor(GameTooltip)
end

function B:PanelShow(panel)
	if panel and not panel:IsShown() then
		panel:Show()
	end
end

function B:PanelHide(panel)
	if panel and panel:IsShown() then
		panel:Hide()
	end
end

function B:ShowBankTab(f, bankTab)
	local previousTab = B.BankTab
	local merged = B:IsReagentMerged()

	B.BankTab = (not merged and bankTab) or 1

	f.bankTab:SetShown(not merged)
	f.reagentTab:SetShown(not merged)
	f.holderFrame:Point('BOTTOM', f, 'BOTTOM', 0, BOTTOM_OFFSET + (merged and 0 or BANK_TAB_OFFSET))

	if not merged then
		f.bankTab:SetBackdropBorderColor(unpack(B.BankTab == 1 and E.media.rgbvaluecolor or E.media.bordercolor))
		f.reagentTab:SetBackdropBorderColor(unpack(B.BankTab == 2 and E.media.rgbvaluecolor or E.media.bordercolor))
	end

	B:UpdateReagentHolder(f)

	f.ContainerHolder:Hide()
	f.editBox:Show()

	local canUseReagent = B:CanUseReagentBank()

	if B.BankTab == 2 then
		f.bagsButton:Hide()
		f.purchaseBagButton:Hide()
		f.stackButton:Hide()

		f.sortButton:Show()
		f.sortButton:ClearAllPoints()
		f.sortButton:Point('BOTTOMRIGHT', f.holderFrame, 'TOPRIGHT', -2, 4)
		f.sortButton:SetScript('OnClick', B.Container_ClickSortReagent)
		f.sortButton:SetEnabled(canUseReagent and not B.db.disableBankSort)
		f.sortButton.ttText = REAGENT_BANK

		f.depositReagentButton:Show()
		f.depositReagentButton:ClearAllPoints()
		f.depositReagentButton:Point('BOTTOMRIGHT', f.sortButton, 'BOTTOMLEFT', -5, 0)
		f.depositReagentButton:SetEnabled(canUseReagent)

		f.reagentPurchaseButton:ClearAllPoints()
		f.reagentPurchaseButton:Point('BOTTOMRIGHT', f.depositReagentButton, 'BOTTOMLEFT', -5, 0)
		f.reagentPurchaseButton:SetShown(not canUseReagent)

		f.editBox:Point('RIGHT', canUseReagent and f.depositReagentButton or f.reagentPurchaseButton, 'LEFT', -5, 0)
	else
		f.bagsButton:Show()
		f.purchaseBagButton:SetShown(not f.fullBank)
		f.stackButton:Show()

		f.sortButton:Show()
		f.sortButton:ClearAllPoints()
		f.sortButton:Point('RIGHT', f.stackButton, 'LEFT', -5, 0)
		f.sortButton:SetScript('OnClick', B.Container_ClickSortBank)
		f.sortButton:SetEnabled(not B.db.disableBankSort)
		f.sortButton.ttText = L["Sort Bags"]

		local anchor = (f.fullBank and f.bagsButton) or f.purchaseBagButton

		if merged then
			f.depositReagentButton:Show()
			f.depositReagentButton:ClearAllPoints()
			f.depositReagentButton:Point('RIGHT', anchor, 'LEFT', -5, 0)
			f.depositReagentButton:SetEnabled(canUseReagent)
			anchor = f.depositReagentButton

			f.reagentPurchaseButton:ClearAllPoints()
			f.reagentPurchaseButton:Point('RIGHT', anchor, 'LEFT', -5, 0)
			f.reagentPurchaseButton:SetShown(not canUseReagent)

			if not canUseReagent then
				anchor = f.reagentPurchaseButton
			end
		else
			f.depositReagentButton:Hide()
			f.reagentPurchaseButton:Hide()
		end

		f.editBox:Point('RIGHT', anchor, 'LEFT', -5, 0)
	end

	f.holderFrame:Show()

	if not f.sortingSlots then
		B:RefreshSearch(f)
	end

	if previousTab ~= B.BankTab then
		B:Layout(true)
	else
		B:UpdateLayout(f)
	end
end

function B:ItemGlowOnFinished()
	if self:GetChange() == 1 then
		self:SetChange(0)
	else
		self:SetChange(1)
	end
end

function B:ShowItemGlow(bag, newItemGlow)
	if newItemGlow then
		newItemGlow:SetAlpha(1)
	end

	if not bag.NewItemGlow:IsPlaying() then
		bag.NewItemGlow:Play()
	end
end

function B:HideItemGlow(bag)
	if bag.NewItemGlow:IsPlaying() then
		bag.NewItemGlow:Stop()

		for _, itemGlow in next, bag.NewItemGlow.Fade.children do
			itemGlow:SetAlpha(0)
		end
	end
end

function B:SetupItemGlow(frame)
	frame.NewItemGlow = _G.CreateAnimationGroup(frame)
	frame.NewItemGlow:SetLooping(true)

	frame.NewItemGlow.Fade = frame.NewItemGlow:CreateAnimation('fade')
	frame.NewItemGlow.Fade:SetDuration(0.7)
	frame.NewItemGlow.Fade:SetChange(0)
	frame.NewItemGlow.Fade:SetEasing('in')
	frame.NewItemGlow.Fade:SetScript('OnFinished', B.ItemGlowOnFinished)
end

function B:OpenBank()
	B.BankFrame.reagentCompactExpanded = nil
	B.BankFrame:Show()
	B:PanelShow(_G.BankFrame)

	B:ShowBankTab(B.BankFrame)
	B:Layout(true)

	if B.BankFrame.firstOpen then
		B:UpdateAllSlots(B.BankFrame, true)

		B.BankFrame.firstOpen = nil
	elseif next(B.BankFrame.staleBags) then
		for bagID, bag in next, B.BankFrame.staleBags do
			if bagID == BANK_CONTAINER then
				for slotID in next, bag.staleSlots do
					B:UpdateSlot(B.BankFrame, bagID, slotID)
					bag.staleSlots[slotID] = nil
				end
			else
				B:UpdateBagSlots(B.BankFrame, bagID)
			end

			B.BankFrame.staleBags[bagID] = nil
		end
	end

	if B.db.autoToggle.bank then
		B:OpenBags()
	end
end

function B:CloseBank()
	B.BankFrame.reagentCompactExpanded = nil
	B:PanelHide(_G.BankFrame)

	if B.BankFrame:IsShown() then
		B.BankFrame:Hide()
	end

	if B:CloseAllBags() then
		B:CloseSound() -- the bags werent open but we should play the sound
	end
end

function B:GetInitialContainerFrameOffsetX()
	return CONTAINER_OFFSET_X
end

function B:GetContainerFrameBags()
	return _G.ContainerFrameSettingsManager:GetBagsShown()
end

function B:GetContainerFrameScale()
	local containerFrameOffsetX = B:GetInitialContainerFrameOffsetX()
	local xOffset, yOffset, screenHeight, freeScreenHeight, leftMostPoint, column
	local screenWidth = E.screenWidth
	local containerScale = 1
	local leftLimit = 0
	if _G.BankFrame:IsShown() then
		leftLimit = _G.BankFrame:GetRight() - 25
	end

	while containerScale > CONTAINER_SCALE do
		screenHeight = E.screenHeight / containerScale
		-- Adjust the start anchor for bags depending on the multibars
		xOffset = containerFrameOffsetX / containerScale
		yOffset = CONTAINER_OFFSET_Y / containerScale
		-- freeScreenHeight determines when to start a new column of bags
		freeScreenHeight = screenHeight - yOffset
		leftMostPoint = screenWidth - xOffset
		column = 1

		local frameHeight
		local framesInColumn = 0
		local forceScaleDecrease = false
		for _, frame in ipairs(B:GetContainerFrameBags()) do
			framesInColumn = framesInColumn + 1
			frameHeight = frame:GetHeight(true)
			if freeScreenHeight < frameHeight then
				if framesInColumn == 1 then -- If this is the only frame in the column and it doesn't fit, then scale must be reduced and the iteration restarted
					forceScaleDecrease = true
					break
				else -- Start a new column
					column = column + 1
					framesInColumn = 0 -- kind of a lie, at this point there's actually a single frame in the new column, but this simplifies where to increment.
					leftMostPoint = screenWidth - ( column * frame:GetWidth(true) * containerScale ) - xOffset
					freeScreenHeight = screenHeight - yOffset
				end
			end

			freeScreenHeight = freeScreenHeight - frameHeight
		end

		if forceScaleDecrease or (leftMostPoint < leftLimit) then
			containerScale = containerScale - 0.01
		else
			break
		end
	end

	return max(containerScale, CONTAINER_SCALE)
end

function B:updateContainerFrameAnchors()
	local containerScale = B:GetContainerFrameScale()
	local screenHeight = E.screenHeight / containerScale

	-- Adjust the start anchor for bags depending on the multibars
	--local xOffset = GetInitialContainerFrameOffsetX() / containerScale
	local yOffset = CONTAINER_OFFSET_Y / containerScale
	-- freeScreenHeight determines when to start a new column of bags
	local freeScreenHeight = screenHeight - yOffset
	local previousBag, recentBagColumn

	for index, frame in ipairs(B:GetContainerFrameBags()) do
		frame:SetScale(containerScale)

		if index == 1 then -- First bag
			frame:SetPoint('BOTTOMRIGHT', _G.ElvUIBagMover, 'BOTTOMRIGHT', E.Spacing, -E.Border)
			recentBagColumn = frame
		elseif (freeScreenHeight < frame:GetHeight()) then -- Start a new column
			freeScreenHeight = screenHeight - yOffset
			frame:SetPoint('BOTTOMRIGHT', recentBagColumn, 'BOTTOMLEFT', -11, 0)
			recentBagColumn = frame
		else -- Anchor to the previous bag
			frame:SetPoint('BOTTOMRIGHT', previousBag, 'TOPRIGHT', 0, CONTAINER_SPACING)
		end

		previousBag = frame
		freeScreenHeight = freeScreenHeight - frame:GetHeight()
	end
end

function B:PostBagMove()
	if not E.private.bags.enable then return end

	local x, y = self:GetCenter() -- self refers to the mover (bag or bank)
	if not x or not y then return end

	if y > (E.screenHeight * 0.5) then
		self:SetText(self.textGrowDown)
		self.POINT = x > (E.screenWidth * 0.5) and 'TOPRIGHT' or 'TOPLEFT'
	else
		self:SetText(self.textGrowUp)
		self.POINT = x > (E.screenWidth * 0.5) and 'BOTTOMRIGHT' or 'BOTTOMLEFT'
	end

	local bagFrame = (self.name == 'ElvUIBankMover' and B.BankFrame) or B.BagFrame
	bagFrame:ClearAllPoints()
	bagFrame:Point(self.POINT, self)
end

function B:MERCHANT_CLOSED()
	CancelVendorTimer()
	B.SellFrame:Hide()
	RefreshJunkButton()

	wipe(B.SellFrame.Info.itemList)

	B.SellFrame.Info.merchant = nil
	B.SellFrame.Info.delete = false
	B.SellFrame.Info.ProgressTimer = 0
	B.SellFrame.Info.SellInterval = B.db.vendorGrays.interval
	B.SellFrame.Info.ProgressMax = 0
	B.SellFrame.Info.goldGained = 0
	B.SellFrame.Info.itemsSold = 0
end

function B:ProgressQuickVendor()
	local item = tremove(B.SellFrame.Info.itemList, 1)
	if not item then return end

	local bagID, slotID, itemLink, stackCount, stackPrice, guid = unpack(item)
	local info = B:GetContainerItemInfo(bagID, slotID)
	if info.isLocked or info.hyperlink ~= itemLink or info.stackCount ~= stackCount or not IsVendorGray(info)
		or info.itemPrice * stackCount ~= stackPrice
		or (GetContainerItemGUID and (not guid or GetContainerItemGUID(bagID, slotID) ~= guid))
		or (guid and IsItemLockedByGUID and IsItemLockedByGUID(guid)) then return end

	UseContainerItem(bagID, slotID)
	if B.db.vendorGrays.details then
		E:Print(format('%s|cFF00DDDDx%d|r %s', itemLink, stackCount, E:FormatMoney(stackPrice, B.db.moneyFormat, not B.db.moneyCoins)))
	end

	return stackPrice
end

function B:VendorGrays_OnUpdate(elapsed)
	local sale = B.SellFrame.Info
	sale.ProgressTimer = sale.ProgressTimer - elapsed
	if sale.ProgressTimer > 0 then return end
	if not IsCurrentMerchant(sale.merchant) then
		B:MERCHANT_CLOSED()
		return
	end
	sale.ProgressTimer = sale.SellInterval

	local goldGained = B:ProgressQuickVendor()
	if goldGained then
		sale.goldGained = sale.goldGained + goldGained
		sale.itemsSold = sale.itemsSold + 1
	end

	local processed = sale.ProgressMax - #sale.itemList
	B.SellFrame.statusbar:SetValue(processed)
	B.SellFrame.statusbar.ValueText:SetText(processed..' / '..sale.ProgressMax)
	if #sale.itemList == 0 then
		B.SellFrame:Hide()
		RefreshJunkButton()

		if sale.goldGained > 0 then
			E:Print((L["Vendored gray items for: %s"]):format(E:FormatMoney(sale.goldGained, B.db.moneyFormat, not B.db.moneyCoins)))
		end
	end
end

function B:CreateSellFrame()
	B.SellFrame = CreateFrame('Frame', 'ElvUIVendorGraysFrame', E.UIParent)
	B.SellFrame:Size(200, 40)
	B.SellFrame:Point('CENTER', E.UIParent)
	B.SellFrame:CreateBackdrop('Transparent')
	B.SellFrame:SetAlpha(B.db.vendorGrays.progressBar and 1 or 0)

	B.SellFrame.title = B.SellFrame:CreateFontString(nil, 'OVERLAY')
	B.SellFrame.title:FontTemplate(nil, 12, 'OUTLINE')
	B.SellFrame.title:Point('TOP', B.SellFrame, 'TOP', 0, -2)
	B.SellFrame.title:SetText(L["Vendoring Grays"])

	B.SellFrame.statusbar = CreateFrame('StatusBar', 'ElvUIVendorGraysFrameStatusbar', B.SellFrame)
	B.SellFrame.statusbar:Size(180, 16)
	B.SellFrame.statusbar:Point('BOTTOM', B.SellFrame, 'BOTTOM', 0, 4)
	B.SellFrame.statusbar:SetStatusBarTexture(E.media.normTex)
	B.SellFrame.statusbar:SetStatusBarColor(1, 0, 0)
	B.SellFrame.statusbar:CreateBackdrop('Transparent')

	B.SellFrame.statusbar.anim = _G.CreateAnimationGroup(B.SellFrame.statusbar)
	B.SellFrame.statusbar.anim.progress = B.SellFrame.statusbar.anim:CreateAnimation('Progress')
	B.SellFrame.statusbar.anim.progress:SetEasing('Out')
	B.SellFrame.statusbar.anim.progress:SetDuration(.3)

	B.SellFrame.statusbar.ValueText = B.SellFrame.statusbar:CreateFontString(nil, 'OVERLAY')
	B.SellFrame.statusbar.ValueText:FontTemplate(nil, 12, 'OUTLINE')
	B.SellFrame.statusbar.ValueText:Point('CENTER', B.SellFrame.statusbar)
	B.SellFrame.statusbar.ValueText:SetText('0 / 0 ( 0s )')

	B.SellFrame.Info = {
		delete = false,
		ProgressTimer = 0,
		SellInterval = B.db.vendorGrays.interval,
		ProgressMax = 0,
		goldGained = 0,
		itemsSold = 0,
		itemList = {},
	}

	B.SellFrame:SetScript('OnUpdate', B.VendorGrays_OnUpdate)
	B.SellFrame:Hide()
end

function B:UpdateSellFrameSettings()
	if not B.SellFrame or not B.SellFrame.Info then return end

	B.SellFrame.Info.SellInterval = B.db.vendorGrays.interval
	B.SellFrame:SetAlpha(B.db.vendorGrays.progressBar and 1 or 0)
end

B.BagIndice = {
	quiver = 0x1,
	ammoPouch = 0x2,
	soulBag = 0x4,
	leatherworking = 0x8,
	inscription = 0x10,
	herbs = 0x20,
	enchanting = 0x40,
	engineering = 0x80,
	keyring = 0x100,
	gems = 0x200,
	mining = 0x400,
}

B.AutoToggleEvents = {
	AUCTION_HOUSE_SHOW = 'auctionHouse',
	AUCTION_HOUSE_CLOSED = 'auctionHouse',
	TRADE_SKILL_SHOW = 'professions',
	TRADE_SKILL_CLOSE = 'professions',
	TRADE_SHOW = 'trade',
	TRADE_CLOSED = 'trade'
}

B.AutoToggleClose = {
	AUCTION_HOUSE_CLOSED = true,
	TRADE_SKILL_CLOSE = true,
	TRADE_CLOSED = true,
}

function B:AutoToggleFunction()
	local option = B.AutoToggleEvents[self]
	if not option then return end

	if B.db.autoToggle[option] and not B.AutoToggleClose[self] then
		B:OpenBags()
	else
		B:CloseAllBags()
	end
end

function B:SetupAutoToggle()
	for event in next, B.AutoToggleEvents do
		if B.db.autoToggle.enable then
			B:RegisterEvent(event, B.AutoToggleFunction)
		else
			B:UnregisterEvent(event)
		end
	end
end

function B:UpdateBagColors(table, indice, r, g, b)
	local colorTable
	if table == 'items' then
		colorTable = B.QuestColors[indice]
	else
		if table == 'profession' then table = 'ProfessionColors' end
		colorTable = B[table][B.BagIndice[indice]]
	end

	colorTable.r, colorTable.g, colorTable.b = r, g, b
end

function B:GetBindLines()
	local c = GetCVarBool('colorblindmode')
	return c and 8 or 7
end

function B:UpdateBindLines(_, cvar)
	if cvar == 'USE_COLORBLIND_MODE' then
		BIND = B:GetBindLines()
	end
end

function B:GuildBankShow()
	local frame = _G.GuildBankFrame
	if frame and frame:IsShown() and B.db.autoToggle.guildBank then
		B:OpenBags()
	end
end

function B:ADDON_LOADED(_, addon)
	if addon == 'Blizzard_GuildBankUI' then
		_G.GuildBankFrame:HookScript('OnShow', B.GuildBankShow)
	end
end

local function ToggleAllBags()
	if not UIParent:IsShown() then
		return
	end

	if B.Initialized then
		B:ToggleAllBags()
	else
		_G.OpenAllBags()
	end
end
_G.ToggleAllBags = ToggleAllBags

function B:Initialize()
	BIND = B:GetBindLines()

	B.ProfessionColors = {
		[0x1]		= E:GetColorTable(B.db.colors.profession.quiver),
		[0x2]		= E:GetColorTable(B.db.colors.profession.ammoPouch),
		[0x4]		= E:GetColorTable(B.db.colors.profession.soulBag),
		[0x8]		= E:GetColorTable(B.db.colors.profession.leatherworking),
		[0x10]		= E:GetColorTable(B.db.colors.profession.inscription),
		[0x20]		= E:GetColorTable(B.db.colors.profession.herbs),
		[0x40]		= E:GetColorTable(B.db.colors.profession.enchanting),
		[0x80]		= E:GetColorTable(B.db.colors.profession.engineering),
		[0x100]		= E:GetColorTable(B.db.colors.profession.keyring),
		[0x200]		= E:GetColorTable(B.db.colors.profession.gems),
		[0x400]		= E:GetColorTable(B.db.colors.profession.mining),
	}

	B.QuestColors = {
		questStarter = E:GetColorTable(B.db.colors.items.questStarter),
		questItem = E:GetColorTable(B.db.colors.items.questItem),
	}

	B:LoadBagBar()

	--Creating vendor grays frame
	B:CreateSellFrame()
	SetupJunkButton()
	B:RegisterEvent('MERCHANT_CLOSED')

	B.BagFrames = {}

	--Bag Mover (We want it created even if Bags module is disabled, so we can use it for default bags too)
	local BagFrameHolder = CreateFrame('Frame', nil, E.UIParent)
	BagFrameHolder:Width(200)
	BagFrameHolder:Height(22)
	BagFrameHolder:SetFrameLevel(400)

	if not E.private.bags.enable then
		-- Set a different default anchor
		BagFrameHolder:Point('BOTTOMRIGHT', _G.RightChatPanel, 'BOTTOMRIGHT', -(E.Border*2), 22 + E.Border*4 - E.Spacing*2)
		E:CreateMover(BagFrameHolder, 'ElvUIBagMover', L["Bags"], nil, nil, B.PostBagMove, nil, nil, 'bags,general')
		CONTAINER_SPACING = E.private.skins.blizzard.enable and E.private.skins.blizzard.bags and (E.Border*2) or 0
		B:SecureHook('UpdateContainerFrameAnchors', 'updateContainerFrameAnchors')
		return
	end

	B.Initialized = true

	--Bag Mover: Set default anchor point and create mover
	BagFrameHolder:Point('BOTTOMRIGHT', _G.RightChatPanel, 'BOTTOMRIGHT', 0, 22 + E.Border*4 - E.Spacing*2)
	E:CreateMover(BagFrameHolder, 'ElvUIBagMover', L["Bags (Grow Up)"], nil, nil, B.PostBagMove, nil, nil, 'bags,general')

	--Bank Mover
	local BankFrameHolder = CreateFrame('Frame', nil, E.UIParent)
	BankFrameHolder:Width(200)
	BankFrameHolder:Height(22)
	BankFrameHolder:Point('BOTTOMLEFT', _G.LeftChatPanel, 'BOTTOMLEFT', 0, 22 + E.Border*4 - E.Spacing*2)
	BankFrameHolder:SetFrameLevel(400)
	E:CreateMover(BankFrameHolder, 'ElvUIBankMover', L["Bank (Grow Up)"], nil, nil, B.PostBagMove, nil, nil, 'bags,general')

	--Set some variables on movers
	_G.ElvUIBagMover.textGrowUp = L["Bags (Grow Up)"]
	_G.ElvUIBagMover.textGrowDown = L["Bags (Grow Down)"]
	_G.ElvUIBagMover.POINT = 'BOTTOM'
	_G.ElvUIBankMover.textGrowUp = L["Bank (Grow Up)"]
	_G.ElvUIBankMover.textGrowDown = L["Bank (Grow Down)"]
	_G.ElvUIBankMover.POINT = 'BOTTOM'

	--Create Containers
	B.BagFrame = B:ConstructContainerFrame('ElvUI_ContainerFrame')
	B.BankFrame = B:ConstructContainerFrame('ElvUI_BankContainerFrame', true)

	B:SecureHook('BackpackTokenFrame_Update', 'UpdateTokens')
	B:SecureHook('ToggleBag')
	B:SecureHook('ToggleBackpack')
	B:SecureHook('CloseAllBags')
	B:SecureHook('OpenAllBags')
	_G.MerchantFrame:HookScript('OnShow', B.Merchant_OnShow)
	_G.MerchantFrame:HookScript('OnHide', B.Merchant_OnHide)

	B:SetupAutoToggle()
	B:DisableBlizzard()
	B:UpdateGoldText()

	B:RegisterEvent('ADDON_LOADED')
	B:RegisterEvent('PLAYER_MONEY', 'UpdateGoldText')
	B:RegisterEvent('PLAYER_TRADE_MONEY', 'UpdateGoldText')
	B:RegisterEvent('TRADE_MONEY_CHANGED', 'UpdateGoldText')
	B:RegisterEvent('PLAYER_REGEN_ENABLED', 'UpdateBagButtons')
	B:RegisterEvent('PLAYER_REGEN_DISABLED', 'UpdateBagButtons')
	B:RegisterEvent('BANKFRAME_OPENED', 'OpenBank')
	B:RegisterEvent('BANKFRAME_CLOSED', 'CloseBank')
	B:RegisterEvent('CVAR_UPDATE', 'UpdateBindLines')

	E:RegisterEventForObject('REAGENTBANK_PURCHASED', B, function()
		if B.BankFrame:IsShown() then
			B:ShowBankTab(B.BankFrame, B.BankTab)
		end
	end)
end

E:RegisterModule(B:GetName())
