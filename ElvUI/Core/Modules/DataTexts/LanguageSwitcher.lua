local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local _G = _G
local ipairs = ipairs
local tinsert = tinsert

local GetNumLanguages = _G.GetNumLanguages
local GetLanguageByIndex = _G.GetLanguageByIndex

-- Оригинальная функция отправки чата (сохраняем до переопределения)
local originalSendChatMessage = _G.SendChatMessage

-- Типы чата, для которых имеет смысл подменять язык
local LANGUAGE_CHAT_TYPES = {
	SAY = true,
	YELL = true,
	PARTY = true,
	PARTY_LEADER = true,
	RAID = true,
	RAID_LEADER = true,
	GUILD = true,
	OFFICER = true,
	WHISPER = true,
	CHANNEL = true,
	INSTANCE_CHAT = true,
	INSTANCE_CHAT_LEADER = true,
	EMOTE = true,
	TEXT_EMOTE = true,
}

local selectedLanguage -- nil = язык клиента по умолчанию
local db
local frame
local hex = '|cff00b3ff'

-- Обёртка отправки: подставляем выбранный язык в исходящие сообщения
_G.SendChatMessage = function(msg, chatType, language, target)
	if selectedLanguage and LANGUAGE_CHAT_TYPES[chatType] then
		language = selectedLanguage
	end
	return originalSendChatMessage(msg, chatType, language, target)
end

local function GetLanguages()
	local list = {}
	local num = GetNumLanguages and GetNumLanguages() or 0

	for i = 1, num do
		local name = GetLanguageByIndex(i)
		if name then
			tinsert(list, name)
		end
	end

	return list
end

local function OnEvent(self)
	frame = self
	db = E.global.datatexts.settings[self.name]

	if db and db.selectedLanguage then
		selectedLanguage = db.selectedLanguage
	end

	self.text:SetText(hex .. (selectedLanguage or L["Default"]) .. '|r')
end

local function SelectLanguage(name)
	selectedLanguage = name
	if db then
		db.selectedLanguage = name
	end

	if frame then
		OnEvent(frame)
	end
end

local function BuildMenu()
	local menu = { { text = L["Language Switcher"], isTitle = true, notCheckable = true } }

	tinsert(menu, {
		text = L["Default"],
		checked = function() return selectedLanguage == nil end,
		func = function() SelectLanguage(nil) end,
	})

	for _, name in ipairs(GetLanguages()) do
		tinsert(menu, {
			text = name,
			checked = function() return selectedLanguage == name end,
			func = function() SelectLanguage(name) end,
		})
	end

	return menu
end

local function OnEnter()
	DT.tooltip:ClearLines()
	DT.tooltip:AddLine(L["Language Switcher"], 1, 1, 1)
	DT.tooltip:AddLine(' ')
	DT.tooltip:AddDoubleLine(L["Current language:"], selectedLanguage or L["Default"], 1, 1, 1, 1, 1, 0)
	DT.tooltip:AddLine(' ')
	DT.tooltip:AddLine('|cFFffffff' .. L["Left Click:"] .. '|r ' .. L["Select language from the list"])
	DT.tooltip:AddLine('|cFFffffff' .. L["Right Click:"] .. '|r ' .. L["Reset to default language"])

	DT.tooltip:Show()
end

local function OnClick(self, button)
	if button == 'RightButton' then
		SelectLanguage(nil)
		return
	end

	E:SetEasyMenuAnchor(E.EasyMenu, self)
	_G.EasyMenu(BuildMenu(), E.EasyMenu, nil, nil, nil, 'MENU')
end

local function ApplySettings(_, value)
	hex = value or '|cff00b3ff'
end

DT:RegisterDatatext('LanguageSwitcher', nil, { 'PLAYER_ENTERING_WORLD' }, OnEvent, nil, OnClick, OnEnter, nil, L["Language Switcher"], nil, ApplySettings)
