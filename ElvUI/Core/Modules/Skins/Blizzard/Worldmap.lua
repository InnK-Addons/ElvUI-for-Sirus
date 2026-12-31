local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")

local _G = _G
local next = next
local hooksecurefunc = hooksecurefunc

local function HandleScrollFrameBar(scrollBar)
	S:HandleSirusScrollBar(scrollBar)

	if scrollBar.Track and scrollBar.Track.backdrop then
		S:ClearSirusBackdropFill(scrollBar.Track)
	end
end

local function UpdateCollapseIcon(button, collapsed)
	button.Icon:SetTexture(collapsed and E.Media.Textures.PlusButton or E.Media.Textures.MinusButton)
	button.Icon:Size(16)
	button:SetHighlightTexture(E.ClearTexture)
end

local function HandleQuestHeaders()
	for header in _G.QuestScrollFrame.headerFramePool:EnumerateActive() do
		if not header.isSkinned then
			S:HandleButton(header)
			header:GetTitleRegion():FontTemplate()

			local collapse = header.CollapseButton
			hooksecurefunc(collapse, "UpdateCollapsedState", UpdateCollapseIcon)
			UpdateCollapseIcon(collapse, collapse.collapsed)
		end
	end
end

local function HandleSideTab(tab)
	tab.Background:SetAlpha(0)
	tab:SetTemplate()

	for _, region in next, { tab.SelectedTexture, tab.TabGlow, tab.HighlightTexture } do
		region:SetInside()
	end

	tab.SelectedTexture:SetTexture(1, 0.82, 0, 0.3)
	tab.TabGlow:SetTexture(1, 0.82, 0, 0.3)
	tab.HighlightTexture:SetTexture(1, 1, 1, 0.2)
end

local function HandleQuestLog()
	local questMap = _G.QuestMapFrame
	questMap:CreateBackdrop()

	for _, tab in next, questMap.TabButtons do
		HandleSideTab(tab)
	end

	local questScroll = _G.QuestScrollFrame
	questScroll.Background:SetAlpha(0)
	questScroll.BorderFrame:StripTextures()

	S:HandleEditBox(questScroll.SearchBox)
	S:ClearSirusBackdropFill(questScroll.SearchBox)

	questScroll.QuestCount:StripTextures()
	questScroll.QuestCount:SetTemplate()

	HandleScrollFrameBar(questScroll.ScrollBar)
	hooksecurefunc("QuestLogQuests_Update", HandleQuestHeaders)
	HandleQuestHeaders()

	local details = questMap.DetailsFrame
	details.Bg:SetAlpha(0)
	details.BorderFrame:StripTextures()
	details.BackFrame:StripTextures()
	HandleScrollFrameBar(details.ScrollFrame.ScrollBar)

	for _, button in next, { details.BackFrame.BackButton, details.AbandonButton, details.ShareButton, details.TrackButton } do
		S:HandleButton(button, true)
	end

	local legend = questMap.MapLegend
	legend.BorderFrame:StripTextures()
	legend.ScrollFrame.Background:SetAlpha(0)
	HandleScrollFrameBar(legend.ScrollFrame.ScrollBar)
end

S:AddCallback("Skin_WorldMap", function()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.worldmap then return end

	local map = _G.WorldMapFrame
	map:CreateBackdrop("Transparent")

	local border = map.BorderFrame
	border.NineSlice:Hide()
	border.Bg:Hide()
	border.InsetBorderTop:Hide()
	border.portrait:SetAlpha(0)
	border.portraitFrame:SetAlpha(0)

	border.TitleText:FontTemplate(nil, nil, "NONE")
	border.TitleText:SetTextColor(1, 1, 1)

	S:HandleCloseButton(border.CloseButton)
	S:HandleMaxMinFrame(border.MaximizeMinimizeFrame)

	border.Tutorial.Ring:Hide()
	border.Tutorial:ClearAllPoints()
	border.Tutorial:Point("TOPLEFT", map, "TOPLEFT", -12, 12)

	map.ScrollContainer:CreateBackdrop()
	map.ScrollContainer.backdrop:SetParent(map)
	map.ScrollContainer.backdrop:OffsetFrameLevel(-1, map.ScrollContainer)

	S:HandleSirusNavBar(map.NavBar)

	for _, frame in next, map.overlayFrames do
		if frame.Arrow and frame.Background then
			frame.Background:SetAlpha(0)
			frame:CreateBackdrop()
		elseif frame.FilterCounter then
			S:HandleButton(frame)
		end
	end

	S:HandleNextPrevButton(map.SidePanelToggle.CloseButton, "left")
	S:HandleNextPrevButton(map.SidePanelToggle.OpenButton, "right")

	HandleQuestLog()
end)
