local E = unpack(ElvUI)
local S = E:GetModule("Skins")

local function PositionButton(button, frame, point, offset)
	button:ClearAllPoints()
	button:SetPoint(point, frame, point, offset, -10)
	button:SetSize(34, 34)
	button:SetHitRectInsets(0, 0, 0, 0)
end

local function LoadSkin()
	local skins = E.private.skins.blizzard
	local frame = _G.AdventCalendarFrame
	if not skins.enable or not skins.adventCalendar or not frame or frame.ElvSkinned then return end
	frame.ElvSkinned = true

	local holder = CreateFrame("Frame", nil, frame:GetParent())
	holder:SetAllPoints()
	holder:SetFrameStrata(frame:GetFrameStrata())
	holder:SetScale(0.8)
	frame:SetParent(holder)

	frame:SetTemplate("Transparent")
	frame.BackgroundArt:SetDrawLayer("BORDER", -1)
	frame.BackgroundArt:SetVertexColor(0.12, 0.17, 0.23)
	frame.DecorFrame:StripTextures()

	local title = frame.TitleRibbon
	title:StripTextures()
	title:ClearAllPoints()
	title:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
	title:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
	title:SetHeight(49)
	title:SetTemplate("Default")
	title.TitleText:ClearAllPoints()
	title.TitleText:SetPoint("CENTER")
	title.TitleText:FontTemplate(nil, 30, "SHADOW")

	local plate = frame.OpenedPlate
	plate:StripTextures()
	plate.OpenedLabel:FontTemplate(nil, 21, "SHADOW")
	plate.OpenedText:FontTemplate(nil, 23, "SHADOW")
	plate.TimerText:FontTemplate(nil, 18, "SHADOW")
	frame.NoticeText:FontTemplate(nil, 21, "SHADOW")
	frame.NoticeText:SetTextColor(0.9, 0.95, 1)
	frame.Banner.MainGiftTitle:FontTemplate(nil, 28, "SHADOW")
	frame.Banner.MainGiftHint:FontTemplate(nil, 20, "SHADOW")

	local help = frame.HelpButton
	S:HandleButton(help, true)
	PositionButton(help, frame, "TOPLEFT", 12)

	local text = help:CreateFontString(nil, "OVERLAY")
	text:FontTemplate(nil, 26, "SHADOW")
	text:SetText("?")
	text:SetPoint("CENTER")
	text:SetTextColor(1, 0.82, 0)

	local close = frame.CloseButton
	S:HandleCloseButton(close)
	close.Texture:SetSize(18, 18)
	close:SetTemplate("Default")
	PositionButton(close, frame, "TOPRIGHT", -12)
end

S:AddCallback("Skin_AdventCalendar", LoadSkin)
