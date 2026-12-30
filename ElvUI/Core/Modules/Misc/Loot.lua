--[[
	Copyright (c) 2007-2012 Trond A Ekseth troeks@gmail.com

	Permission is hereby granted, free of charge, to any person
	obtaining a copy of this software and associated documentation
	files (the "Software"), to deal in the Software without
	restriction, including without limitation the rights to use,
	copy, modify, merge, publish, distribute, sublicense, and/or sell
	copies of the Software, and to permit persons to whom the
	Software is furnished to do so, subject to the following
	conditions:

	The above copyright notice and this permission notice shall be
	included in all copies or substantial portions of the Software.
]]

-- Code heavily modified by Elv, Simpy, and Blazeflack
-- Original code by Haste from https://github.com/haste/Butsu

local E, L = unpack(ElvUI)
local M = E:GetModule('Misc')
local S = E:GetModule('Skins')
local LCG = E.Libs.CustomGlow

local _G = _G
local max = math.max
local GetLootSlotInfo = _G.GetLootSlotInfo
local frame = _G.LootFrame
local buttons = {}
local holder, empty
local inset, iconSize, gap = 5, 28, 2
local headerHeight = 21
local topInset = headerHeight + inset
local rowHeight = iconSize + gap
local textSpace = 2 * inset + iconSize + 6

local nativeCount = _G.LOOTFRAME_NUMBUTTONS
local expanded
local ceil, floor, min = math.ceil, math.floor, math.min

local function SkinButton(button)
	local name = button:GetName()
	buttons[#buttons + 1] = button
	_G[name..'NameFrame']:Hide()
	S:HandleItemButton(button, true)
	button:Size(iconSize)

	local text = _G[name..'Text']
	text:ClearAllPoints()
	text:Point('RIGHT', button, 'LEFT', -6, 0)
	text:SetSize(0, 0)
	text:SetJustifyH('RIGHT')
	text:SetWordWrap(false)
	text:FontTemplate(nil, nil, 'OUTLINE')
	button.lootText = text

	local quest = _G[name..'IconQuestTexture']
	quest:SetInside()
	quest:Hide()
	button.questTexture = quest
end

local function SetQuest(button, isQuestItem, questID, isActive)
	if questID and not isActive then
		button.questTexture:SetTexture(_G.TEXTURE_ITEM_QUEST_BANG)
		button.questTexture:Show()
	else
		button.questTexture:Hide()
	end
	if questID or isQuestItem then
		LCG.ShowOverlayGlow(button)
	else
		LCG.HideOverlayGlow(button)
	end
end

local function UpdateLootButton(index)
	local button = buttons[index]
	if not button or not button:IsShown() then return end
	if not button:IsEnabled() or not button.slot then
		SetQuest(button)
		return
	end

	local _, _, _, _, _, isQuestItem, questID, isActive = GetLootSlotInfo(button.slot)
	SetQuest(button, isQuestItem, questID, isActive)
end

-- The last native button is reserved for pagination on a multi-page list.
-- Additional buttons keep their real slot as both ID (tooltip) and .slot (click).
local function UpdateExtra(slot)
	local button = buttons[slot + 1]
	if not button then
		local name = 'ElvLootButton'..slot
		button = _G.CreateFrame('Button', name, frame, 'LootButtonTemplate')
		button:SetID(slot)
		SkinButton(button)
		button.lootIcon = _G[name..'IconTexture']
		button.lootCount = _G[name..'Count']
	end

	if not _G.LootSlotHasItem(slot) then
		button:Hide()
		return
	end

	local texture, item, count, quality, locked, isQuestItem, questID, isActive = GetLootSlotInfo(slot)
	button.slot = slot
	button.quality = quality or 0
	if not texture then
		button:Disable()
		frame:SetScript('OnUpdate', _G.LootFrame_OnUpdate)
	else
		button:Enable()
	end
	local icon = button.lootIcon
	icon:SetTexture(texture)
	if locked then
		icon:SetVertexColor(0.9, 0, 0)
	else
		icon:SetVertexColor(1, 1, 1)
	end
	button.lootText:SetText(item or '')
	button.lootText:SetVertexColor(E:GetItemQualityColor(button.quality))
	local quantity = button.lootCount
	quantity:SetText(count or '')
	quantity:SetShown(texture and count and count > 1)
	SetQuest(button, isQuestItem, questID, isActive)
	button:Show()
end

local function LayoutLoot()
	if not frame:IsShown() then return end

	local paged = not expanded and frame.numLootItems > nativeCount
	local width, rows, quality = max(paged and 180 or 150, ceil(frame.TitleText:GetStringWidth()) + 36), 0, 0
	for i = 1, #buttons do
		local button = buttons[i]
		if button:IsShown() then
			rows = rows + 1
			width = max(width, ceil(button.lootText:GetStringWidth()) + textSpace + 2)
			quality = max(quality, button.quality or 0)
		end
	end

	local padding = topInset + inset - gap + (paged and 32 or 0)
	local scale = _G.UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
	local limit = max(1, floor((_G.UIParent:GetHeight() * scale - padding - 16) / rowHeight))
	local columns = max(1, ceil(rows / limit))
	local perColumn = max(1, ceil(rows / columns))
	width = max(textSpace + 1, min(width, floor((_G.UIParent:GetWidth() * scale - 16) / columns)))
	empty:SetShown(rows == 0 and not paged)
	frame:Size(width * columns, padding + perColumn * rowHeight)
	frame.backdrop:SetBackdropBorderColor(E:GetItemQualityColor(quality))

	local index = 0
	for i = 1, #buttons do
		local button = buttons[i]
		if button:IsShown() then
			local column = floor(index / perColumn)
			button:ClearAllPoints()
			button:Point('TOPRIGHT', frame, 'TOPLEFT', (column + 1) * width - inset, -topInset - (index % perColumn) * rowHeight)
			button.lootText:SetWidth(width - textSpace)
			button:SetHitRectInsets(2 * inset + button:GetWidth() - width, 0, 0, 0)
			index = index + 1
		end
	end
end

local function RefreshLoot(_, event)
	if not frame:IsShown() then return end
	if event and (frame.numLootItems <= nativeCount or frame.page ~= 1) then return end

	local canExpand = frame.numLootItems > nativeCount and frame.page == 1 and event ~= 'PLAYER_REGEN_DISABLED' and not _G.InCombatLockdown()
	if canExpand then
		_G.LootFrameDownButton:Hide()
		_G.LootFrameNext:Hide()
	elseif expanded and frame.page == 1 and frame.numLootItems > nativeCount then
		_G.LootFrameDownButton:Show()
		_G.LootFrameNext:Show()
	end
	expanded = canExpand

	local last = expanded and frame.numLootItems + 1 or nativeCount
	for i = nativeCount + 1, last do
		UpdateExtra(i - 1)
	end
	for i = last + 1, #buttons do
		buttons[i]:Hide()
	end
	LayoutLoot()
end

local function PositionLoot()
	if frame.ApplySystemAnchor then E:UnlockPoints(frame) end

	if _G.GetCVar('lootUnderMouse') == '1' then
		E:DisableMover('LootFrameMover')
		local x, y = _G.GetCursorPosition()
		local scale = frame:GetEffectiveScale()
		frame:ClearAllPoints()
		frame:SetPoint('TOPLEFT', _G.UIParent, 'BOTTOMLEFT', x / scale - 40, y / scale + topInset + iconSize / 2)
	else
		E:EnableMover('LootFrameMover')
		frame:ClearAllPoints()
		frame:SetPoint('TOPLEFT', holder)
	end

	if frame.ApplySystemAnchor and frame:IsShown() then E:LockPoints(frame) end

	local title = _G.LOOT
	if _G.IsFishingLoot() then
		title = L["Fishy Loot"]
	elseif not _G.UnitIsFriend('player', 'target') and _G.UnitIsDead('target') then
		title = _G.UnitName('target')
	end
	frame.TitleText:SetText(title or _G.LOOT)
	LayoutLoot()
end

function M:LoadLoot()
	if not E.private.general.loot or holder then return end

	if not _G.tContains(_G.UISpecialFrames, 'LootFrame') then
		_G.tinsert(_G.UISpecialFrames, 'LootFrame')
	end

	holder = _G.CreateFrame('Frame', 'ElvLootFrameHolder', E.UIParent)
	holder:Point('TOPLEFT', E.UIParent, 'TOPLEFT', 418, -186)
	holder:Size(150, 22)
	E:CreateMover(holder, 'LootFrameMover', L["Loot Frame"], nil, nil, nil, nil, nil, 'general,blizzardImprovements')

	S:HandleFrame(frame, true)
	frame:SetHitRectInsets(0, 0, 0, 0)
	if frame.NineSlice then frame.NineSlice:Hide() end
	if frame.Inset then frame.Inset:Hide() end

	local title = frame.TitleText
	title:SetParent(frame)
	title:ClearAllPoints()
	title:Point('TOPLEFT', frame, 'TOPLEFT', 8, -6)
	title:Point('TOPRIGHT', frame, 'TOPRIGHT', -26, -6)
	title:SetJustifyH('LEFT')
	title:FontTemplate(nil, nil, 'OUTLINE')

	empty = frame:CreateFontString(nil, 'OVERLAY')
	empty:FontTemplate()
	empty:Point('CENTER', frame, 'CENTER', 0, -headerHeight / 2)
	empty:SetText(L["No Loot"])
	empty:Hide()

	for i = 1, nativeCount do
		SkinButton(_G['LootButton'..i])
	end

	S:HandleNextPrevButton(_G.LootFrameUpButton, 'up')
	S:HandleNextPrevButton(_G.LootFrameDownButton, 'down')
	holder:RegisterEvent('PLAYER_REGEN_DISABLED')
	holder:RegisterEvent('PLAYER_REGEN_ENABLED')
	holder:SetScript('OnEvent', RefreshLoot)
	frame:HookScript('OnEvent', function(_, event, slot)
		if not frame:IsShown() then return end
		if event == 'LOOT_SLOT_CLEARED' or event == 'LOOT_SLOT_CHANGED' then
			if expanded and slot and slot >= nativeCount and slot <= frame.numLootItems and buttons[slot + 1] then
				if event == 'LOOT_SLOT_CLEARED' then
					buttons[slot + 1]:Hide()
				else
					UpdateExtra(slot)
				end
			end
			LayoutLoot()
		end
	end)
	frame:HookScript('OnHide', function()
		if frame.ApplySystemAnchor then E:UnlockPoints(frame) end
		expanded = nil
		for i = nativeCount + 1, #buttons do
			buttons[i]:Hide()
		end
	end)
	_G.hooksecurefunc('LootFrame_UpdateButton', UpdateLootButton)
	_G.hooksecurefunc('LootFrame_Update', RefreshLoot)
	_G.hooksecurefunc('LootFrame_Show', PositionLoot)
end
