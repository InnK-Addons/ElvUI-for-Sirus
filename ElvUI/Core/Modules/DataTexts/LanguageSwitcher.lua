local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local _G = _G
local strjoin, wipe = strjoin, wipe
local hooksecurefunc = hooksecurefunc

local GetNumLanguages = GetNumLanguages
local GetLanguageByIndex = GetLanguageByIndex
local C_Chat = C_Chat

local displayString = ''
local menuList = {}

local function GetCurrentLanguage()
	return _G.DEFAULT_CHAT_FRAME.editBox.language or C_Chat.GetActiveLanguage()
end

local function SelectLanguage(_, language)
	if C_Chat.SetSelectedLanguage(language) then
		_G.SetLanguageForAllChatTabs(language)
	end
end

local function OnEvent(self)
	self.text:SetFormattedText(displayString, GetCurrentLanguage())
end

local function OnEnter()
	DT.tooltip:ClearLines()
	DT.tooltip:AddLine(L["Language Switcher"], 1, 1, 1)
	DT.tooltip:AddLine(' ')
	DT.tooltip:AddDoubleLine(L["Left Click:"], L["Select language from the list"], 1, 1, 1, 1, 1, 0)
	DT.tooltip:Show()
end

local function OnClick(self)
	wipe(menuList)

	local current = GetCurrentLanguage()
	for i = 1, GetNumLanguages() do
		local language = GetLanguageByIndex(i)
		menuList[i] = { text = language, arg1 = language, func = SelectLanguage, checked = language == current }
	end

	E:SetEasyMenuAnchor(E.EasyMenu, self)
	_G.EasyMenu(menuList, E.EasyMenu, nil, nil, nil, 'MENU')
end

local function ApplySettings(_, hex)
	displayString = strjoin('', hex, '%s|r')
end

hooksecurefunc('SetLanguageForAllChatTabs', function()
	DT:ForceUpdate_DataText('LanguageSwitcher')
end)

DT:RegisterDatatext('LanguageSwitcher', nil, { 'PLAYER_ENTERING_WORLD' }, OnEvent, nil, OnClick, OnEnter, nil, L["Language Switcher"], nil, ApplySettings)
