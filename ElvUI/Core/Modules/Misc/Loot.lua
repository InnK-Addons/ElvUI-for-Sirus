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
local frame = _G.LootFrame
local buttons = {}
local holder, empty, titleText
local rowHeight = 30

local function LayoutLoot()
	if not frame:IsShown() then return end

	local width, rows, quality = 180, 0, 0
	for i = 1, #buttons do
		local button = buttons[i]
		if button:IsShown() then
			button:ClearAllPoints()
			button:Point('TOPRIGHT', frame, 'TOPRIGHT', -8, -26 - rows * rowHeight)
			rows = rows + 1
			width = max(width, button.lootText:GetStringWidth() + 56)
			quality = max(quality, button.quality or 0)
		end
	end

	local paged = frame.numLootItems > _G.LOOTFRAME_NUMBUTTONS
	empty:SetShown(rows == 0 and not paged)
	frame:Size(width, 32 + max(1, rows) * rowHeight + (paged and 32 or 0))
	frame.backdrop:SetBackdropBorderColor(E:GetItemQualityColor(quality))
	for i = 1, #buttons do
		buttons[i]:SetHitRectInsets(16 + buttons[i]:GetWidth() - frame:GetWidth(), 0, 0, 0)
	end
end

local function UpdateLootButton(index)
	local button = buttons[index]
	if not button or not button:IsShown() or not button.slot then return end

	local _, _, _, _, _, isQuestItem, questID, isActive = E.GetLootSlotInfo(button.slot)
	button.questTexture:SetShown(questID and not isActive)
	if questID or isQuestItem then
		LCG.ShowOverlayGlow(button)
	else
		LCG.HideOverlayGlow(button)
	end
end

local function PositionLoot()
	if _G.GetCVar('lootUnderMouse') == '1' then
		E:DisableMover('LootFrameMover')
		local x, y = _G.GetCursorPosition()
		local scale = frame:GetEffectiveScale()
		frame:ClearAllPoints()
		frame:SetPoint('TOPLEFT', _G.UIParent, 'BOTTOMLEFT', x / scale - 40, y / scale + 40)
	else
		E:EnableMover('LootFrameMover')
		frame:ClearAllPoints()
		frame:SetPoint('TOPLEFT', holder)
	end

	local title = _G.LOOT
	if _G.IsFishingLoot() then
		title = L["Fishy Loot"]
	elseif not _G.UnitIsFriend('player', 'target') and _G.UnitIsDead('target') then
		title = _G.UnitName('target')
	end
	titleText:SetText(title)
end

function M:LoadLoot()
	if not E.private.general.loot then return end

	holder = _G.CreateFrame('Frame', 'ElvLootFrameHolder', E.UIParent)
	holder:Point('TOPLEFT', E.UIParent, 'TOPLEFT', 418, -186)
	holder:Size(150, 22)
	E:CreateMover(holder, 'LootFrameMover', L["Loot Frame"], nil, nil, nil, nil, nil, 'general,blizzardImprovements')

	S:HandleFrame(frame, true)
	frame:SetHitRectInsets(0, 0, 0, 0)
	titleText = frame.TitleText
	if not titleText then
		for _, region in ipairs({ frame:GetRegions() }) do
			if region:IsObjectType('FontString') and not region:GetName() then
				titleText = region
				break
			end
		end
		titleText = titleText or frame:CreateFontString(nil, 'OVERLAY')
		if _G.LootCloseButton then
			_G.LootCloseButton:ClearAllPoints()
			S:HandleCloseButton(_G.LootCloseButton, frame)
		end
	end
	titleText:ClearAllPoints()
	titleText:Point('TOPLEFT', frame, 'TOPLEFT', 8, -6)
	titleText:Point('RIGHT', frame, 'RIGHT', -26, 0)
	titleText:SetJustifyH('LEFT')
	titleText:FontTemplate(nil, nil, 'OUTLINE')

	empty = frame:CreateFontString(nil, 'OVERLAY')
	empty:FontTemplate()
	empty:Point('TOPLEFT', frame, 'TOPLEFT', 8, -30)
	empty:SetText(L["No Loot"])
	empty:Hide()

	-- Keep the native slot, click handler and master-loot events together.
	for i = 1, _G.LOOTFRAME_NUMBUTTONS do
		local name = 'LootButton'..i
		local button = _G[name]
		buttons[i] = button
		_G[name..'NameFrame']:Hide()
		S:HandleItemButton(button, true)
		button:Size(rowHeight - 2)

		local text = _G[name..'Text']
		text:ClearAllPoints()
		text:Point('RIGHT', button, 'LEFT', -6, 0)
		text:SetSize(0, 0)
		text:FontTemplate(nil, nil, 'OUTLINE')
		button.lootText = text

		local quest = button:CreateTexture(nil, 'OVERLAY')
		quest:SetInside()
		quest:SetTexture(_G.TEXTURE_ITEM_QUEST_BANG)
		quest:SetTexCoords()
		quest:Hide()
		button.questTexture = quest
	end

	S:HandleNextPrevButton(_G.LootFrameUpButton, 'up')
	S:HandleNextPrevButton(_G.LootFrameDownButton, 'down')
	frame:HookScript('OnEvent', function(_, event)
		if event == 'LOOT_SLOT_CLEARED' or event == 'LOOT_SLOT_CHANGED' then
			LayoutLoot()
		end
	end)
	_G.hooksecurefunc('LootFrame_UpdateButton', UpdateLootButton)
	_G.hooksecurefunc('LootFrame_Update', LayoutLoot)
	_G.hooksecurefunc('LootFrame_Show', PositionLoot)
end
