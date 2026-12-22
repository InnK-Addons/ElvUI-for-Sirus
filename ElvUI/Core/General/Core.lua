local ElvUI = select(2, ...)
ElvUI[2] = ElvUI[1].Libs.ACL:GetLocale('ElvUI', ElvUI[1]:GetLocale()) -- Locale doesn't exist yet, make it exist.
local E, L, V, P, G = unpack(ElvUI)

local _G = _G
local tonumber, pairs, ipairs, error, unpack, select, tostring = tonumber, pairs, ipairs, error, unpack, select, tostring
local strjoin, wipe, sort, tinsert, tremove, tContains = strjoin, wipe, sort, tinsert, tremove, tContains
local format, strfind, strrep, gsub, strupper = format, strfind, strrep, gsub, strupper
local type, pcall, xpcall, next, print = type, pcall, xpcall, next, print
local rawget, rawset, setmetatable = rawget, rawset, setmetatable

local CreateFrame = CreateFrame
local GetBindingKey = GetBindingKey
local GetCVar = GetCVar
local GetCurrentBindingSet = GetCurrentBindingSet
local InCombatLockdown = InCombatLockdown
local IsInGuild = IsInGuild
local IsInInstance = IsInInstance
local ReloadUI = ReloadUI
local SaveBindings = SaveBindings
local SetBinding = SetBinding
local UIParent = UIParent
local UnitFactionGroup = UnitFactionGroup
local UnitGUID = UnitGUID

local IsInRaid = IsInRaid
local IsInGroup = IsInGroup
local GetNumGroupMembers = GetNumGroupMembers
local GetSpecialization = E.GetSpecialization
local GetPhysicalScreenSize = GetPhysicalScreenSize

local DisableAddOn = DisableAddOn
local SendAddonMessage = SendAddonMessage
-- GLOBALS: ElvCharacterDB

--Modules
local ActionBars = E:GetModule('ActionBars')
local AFK = E:GetModule('AFK')
local Auras = E:GetModule('Auras')
local Bags = E:GetModule('Bags')
local Blizzard = E:GetModule('Blizzard')
local Chat = E:GetModule('Chat')
local DataBars = E:GetModule('DataBars')
local DataTexts = E:GetModule('DataTexts')
local Layout = E:GetModule('Layout')
local Minimap = E:GetModule('Minimap')
local MinimapButtonGrabber = E:GetModule('MinimapButtonGrabber')
local NamePlates = E:GetModule('NamePlates')
local Tooltip = E:GetModule('Tooltip')
local TotemTracker = E:GetModule('TotemTracker')
local UnitFrames = E:GetModule('UnitFrames')
local LSM = E.Libs.LSM

--Constants
E.noop = function() end
E.isMacClient = IsMacClient()
E.title = format('%s%s|r', E.InfoColor, 'ElvUI')
E.version, E.versionString = E:ParseVersionString('ElvUI')
E.myfaction, E.myLocalizedFaction = UnitFactionGroup('player')
E.myLocalizedClass, E.myclass = UnitClass('player')
E.myLocalizedRace, E.myrace = UnitRace('player')
E.mygender = UnitSex('player')
E.mylevel = UnitLevel('player')
E.myname = UnitName('player')
E.myrealm = GetRealmName()
E.mynameRealm = format('%s - %s', E.myname, E.myrealm) -- contains spaces/dashes in realm (for profile keys)
E.physicalWidth, E.physicalHeight = GetPhysicalScreenSize()
E.screenWidth, E.screenHeight = GetScreenWidth(), GetScreenHeight()
E.resolution = format('%dx%d', E.physicalWidth, E.physicalHeight)
E.perfect = 768 / E.physicalHeight
E.NewSign = [[|TInterface\OptionsFrame\UI-OptionsFrame-NewFeatureIcon:14:14|t]]
E.TexturePath = [[Interface\AddOns\ElvUI\Core\Media\Textures\]] -- for plugins?
E.ClearTexture = '' -- used to clear: Set (Normal, Disabled, Checked, Pushed, Highlight) Texture
E.UserList = {}

E.DrawLayers = { 'BACKGROUND', 'BORDER', 'ARTWORK', 'OVERLAY', 'HIGHLIGHT' }
E.DrawLayerLevel = { BACKGROUND = -2, BORDER = -1, ARTWORK = 0, OVERLAY = 1, HIGHLIGHT = 2 }

function E:GetDrawLayerLevel(layer)
	return E.DrawLayerLevel[layer] or E.DrawLayerLevel.OVERLAY
end

E.RaidIconStyles = {
	elvui = { title = 'ElvUI', texture = E.TexturePath..'RaidIcons' },
	flat = { title = 'Flat', texture = E.TexturePath..'RaidIconsFlat' },
	blizzard = { title = 'Blizzard', texture = [[Interface\TargetingFrame\UI-RaidTargetingIcons]] },
}

function E:SetRaidIconTexture(texture, index)
	local style = E.RaidIconStyles[E.db.general.raidIconStyle] or E.RaidIconStyles.blizzard

	texture:SetTexture(style.texture)
	SetRaidTargetIconTexture(texture, index)
end

function E:GetRaidIconStyleValues()
	local values = {}

	for key, style in pairs(E.RaidIconStyles) do
		local preview = ''
		for i = 0, 7 do
			local left, top = (i % 4) * 64, math.floor(i / 4) * 64
			preview = preview..format('|T%s:14:14:0:0:256:256:%d:%d:%d:%d|t', style.texture, left, left + 64, top, top + 64)
		end

		values[key] = preview..' '..style.title
	end

	return values
end

function E:UpdateRaidIcons()
	NamePlates:ConfigureAll()
	UnitFrames:UpdateRaidIcons()
end

-- oUF Defines
E.oUF.Tags.Vars.E = E
E.oUF.Tags.Vars.L = L

--Tables
E.media = {}
E.frames = {}
E.unitFrameElements = {}
E.statusBars = {}
E.texts = {}
E.snapBars = {}
E.RegisteredModules = {}
E.RegisteredInitialModules = {}
E.valueColorUpdateFuncs = setmetatable({}, {
	__newindex = function(_, key, value)
		if type(key) == 'function' then return end
		rawset(E.valueColorUpdateFuncs, key, value)
	end
})

E.TexCoords = {0, 1, 0, 1}
E.VehicleLocks = {}
E.CreditsList = {}
E.ReverseTimer = {} -- Spells that we want to show the duration backwards (oUF_RaidDebuffs, ???)
E.InversePoints = {
	BOTTOM = 'TOP',
	BOTTOMLEFT = 'TOPLEFT',
	BOTTOMRIGHT = 'TOPRIGHT',
	CENTER = 'CENTER',
	LEFT = 'RIGHT',
	RIGHT = 'LEFT',
	TOP = 'BOTTOM',
	TOPLEFT = 'BOTTOMLEFT',
	TOPRIGHT = 'BOTTOMRIGHT'
}

E.InverseAnchors = {
	BOTTOM = 'TOP',
	BOTTOMLEFT = 'TOPRIGHT',
	BOTTOMRIGHT = 'TOPLEFT',
	CENTER = 'CENTER',
	LEFT = 'RIGHT',
	RIGHT = 'LEFT',
	TOP = 'BOTTOM',
	TOPLEFT = 'BOTTOMRIGHT',
	TOPRIGHT = 'BOTTOMLEFT'
}

E.HealingClasses = {
	PALADIN = 1,
	SHAMAN = 3,
	DRUID = 3,
	PRIEST = {1, 2}
}

--Workaround for people wanting to use white and it reverting to their class color.
E.PriestColors = { r = 0.99, g = 0.99, b = 0.99, colorStr = 'fffcfcfc' }

E.DispelClasses = {
	PRIEST = {Magic = true, Disease = true},
	SHAMAN = {Magic = false, Curse = true},
	PALADIN = {Poison = true, Magic = false, Disease = true},
	MAGE = {Curse = true},
	DRUID = {Magic = false, Curse = true, Poison = true}
}

--This frame everything in ElvUI should be anchored to for Eyefinity support.
E.UIParent = CreateFrame('Frame', 'ElvUIParent', UIParent)
E.UIParent:SetFrameLevel(UIParent:GetFrameLevel())
E.UIParent:SetSize(E.screenWidth, E.screenHeight)
E.UIParent:SetPoint('BOTTOM')
E.UIParent.origHeight = E.UIParent:GetHeight()
E.snapBars[#E.snapBars + 1] = E.UIParent

E.UFParent = _G.ElvUFParent -- created in oUF
E.UFParent:SetParent(E.UIParent)
E.UFParent:SetFrameStrata('LOW')

E.HiddenFrame = CreateFrame('Frame', nil, UIParent)
E.HiddenFrame:SetPoint('BOTTOM')
E.HiddenFrame:SetSize(1,1)
E.HiddenFrame:Hide()

do
	local a1, a2 = '', '[%s%-]'
	function E:ShortenRealm(realm)
		return gsub(realm, a2, a1)
	end

	local a3 = format('%%-%s', E:ShortenRealm(E.myrealm))
	function E:StripMyRealm(name)
		return gsub(name, a3, a1)
	end
end

function E:Print(...)
	local frame = E.db and _G[E.db.general.messageRedirect] or _G.DEFAULT_CHAT_FRAME
	local msg = strjoin('', E.media.hexvaluecolor or '|cff00b3ff', 'ElvUI:|r ', ...)
	frame:AddMessage(msg)
end

function E:GrabColorPickerValues(r, g, b)
	-- we must block the execution path to `ColorCallback` in `AceGUIWidget-ColorPicker-ElvUI`
	-- in order to prevent an infinite loop from `OnValueChanged` when passing into `E.UpdateMedia` which eventually leads here again.
	_G.ColorPickerFrame.noColorCallback = true

	-- grab old values
	local oldR, oldG, oldB = _G.ColorPickerFrame:GetColorRGB()

	-- set and define the new values
	_G.ColorPickerFrame:SetColorRGB(r, g, b)
	r, g, b = _G.ColorPickerFrame:GetColorRGB()

	-- swap back to the old values
	if oldR then _G.ColorPickerFrame:SetColorRGB(oldR, oldG, oldB) end

	-- free it up..
	_G.ColorPickerFrame.noColorCallback = nil

	return r, g, b
end

--Basically check if another class border is being used on a class that doesn't match. And then return true if a match is found.
function E:CheckClassColor(r, g, b)
	r, g, b = E:GrabColorPickerValues(r, g, b)

	for class in pairs(_G.RAID_CLASS_COLORS) do
		if class ~= E.myclass then
			local color = E:ClassColor(class, true)
			local red, green, blue = E:GrabColorPickerValues(color.r, color.g, color.b)
			if red == r and green == g and blue == b then
				return true
			end
		end
	end
end

function E:UpdateClassColor(db)
	if E:CheckClassColor(db.r, db.g, db.b) then
		local color = E.myClassColor
		if color then
			db.r, db.g, db.b = color.r, color.g, color.b
		end
	end

	return db
end

function E:SetColorTable(t, data)
	if not data.r or not data.g or not data.b then
		error('SetColorTable: Could not unpack color values.')
	end

	if t and (type(t) == 'table') then
		local r, g, b, a = E:UpdateColorTable(data)

		t.r, t.g, t.b, t.a = r, g, b, a
		t[1], t[2], t[3], t[4] = r, g, b, a
	else
		t = E:GetColorTable(data)
	end

	return t
end

function E:VerifyColorTable(data)
	if data.r > 1 or data.r < 0 then data.r = 1 end
	if data.g > 1 or data.g < 0 then data.g = 1 end
	if data.b > 1 or data.b < 0 then data.b = 1 end
	if data.a and (data.a > 1 or data.a < 0) then data.a = 1 end
end

function E:UpdateColorTable(data)
	if not data.r or not data.g or not data.b then
		error('UpdateColorTable: Could not unpack color values.')
	end

	E:VerifyColorTable(data)

	return data.r, data.g, data.b, data.a
end

function E:GetColorTable(data)
	if not data.r or not data.g or not data.b then
		error('GetColorTable: Could not unpack color values.')
	end

	E:VerifyColorTable(data)

	local r, g, b, a = data.r, data.g, data.b, data.a
	return { r, g, b, a, r = r, g = g, b = b, a = a }
end

function E:UpdateMedia(mediaType)
	if not E.db.general or not E.private.general then return end

	E.media.normFont = LSM:Fetch('font', E.db.general.font)
	E.media.combatFont = LSM:Fetch('font', E.private.general.dmgfont)
	E.media.blankTex = LSM:Fetch('background', 'ElvUI Blank')
	E.media.normTex = LSM:Fetch('statusbar', E.private.general.normTex)
	E.media.glossTex = LSM:Fetch('statusbar', E.private.general.glossTex)

	if mediaType then -- callback from SharedMedia: LSM.Register
		if mediaType == 'font' then
			E:UpdateBlizzardFonts()
		end

		return
	end

	-- Colors
	E.media.bordercolor = E:SetColorTable(E.media.bordercolor, E:UpdateClassColor(E.db.general.bordercolor))
	E.media.unitframeBorderColor = E:SetColorTable(E.media.unitframeBorderColor, E:UpdateClassColor(E.db.unitframe.colors.borderColor))
	E.media.backdropcolor = E:SetColorTable(E.media.backdropcolor, E:UpdateClassColor(E.db.general.backdropcolor))
	E.media.backdropfadecolor = E:SetColorTable(E.media.backdropfadecolor, E:UpdateClassColor(E.db.general.backdropfadecolor))

	-- Custom Glow Color
	E.media.customGlowColor = E:SetColorTable(E.media.customGlowColor, E:UpdateClassColor(E.db.general.customGlow.color))

	local value = E:UpdateClassColor(E.db.general.valuecolor)
	E.media.rgbvaluecolor = E:SetColorTable(E.media.rgbvaluecolor, value)
	E.media.hexvaluecolor = E:RGBToHex(value.r, value.g, value.b)

	if E.private.chat.enable then
		-- Chat Tab Selector Color
		E:UpdateClassColor(E.db.chat.tabSelectorColor)
		E:UpdateClassColor(E.db.chat.tabSelectedTextColor)

		-- Chat Panel Background Texture
		local LeftChatPanel, RightChatPanel = _G.LeftChatPanel, _G.RightChatPanel
		if LeftChatPanel and LeftChatPanel.tex and RightChatPanel and RightChatPanel.tex then
			LeftChatPanel.tex:SetTexture(E.db.chat.panelBackdropNameLeft)
			RightChatPanel.tex:SetTexture(E.db.chat.panelBackdropNameRight)

			local a = E.db.general.backdropfadecolor.a or 0.5
			LeftChatPanel.tex:SetAlpha(a)
			RightChatPanel.tex:SetAlpha(a)
		end
	end

	E:ValueFuncCall()
	E:UpdateBlizzardFonts()
end

function E:GeneralMedia_ApplyToAll()
	local font = E.db.general.font
	local fontSize = E.db.general.fontSize

	E.db.bags.itemLevelFont = font
	E.db.bags.itemLevelFontSize = fontSize
	E.db.bags.countFont = font
	E.db.bags.countFontSize = fontSize
	E.db.nameplates.font = font
	E.db.actionbar.font = font
	E.db.auras.buffs.countFont = font
	E.db.auras.buffs.countFontSize = fontSize
	E.db.auras.buffs.timeFont = font
	E.db.auras.buffs.timeFontSize = fontSize
	E.db.auras.debuffs.countFont = font
	E.db.auras.debuffs.countFontSize = fontSize
	E.db.auras.debuffs.timeFont = font
	E.db.auras.debuffs.timeFontSize = fontSize
	E.db.chat.font = font
	E.db.chat.fontSize = fontSize
	E.db.chat.tabFont = font
	E.db.chat.tabFontSize = fontSize
	E.db.datatexts.font = font
	E.db.datatexts.fontSize = fontSize
	E.db.general.minimap.locationFont = font
	E.db.tooltip.font = font
	E.db.tooltip.fontSize = fontSize
	E.db.tooltip.headerFont = font
	E.db.tooltip.headerFontSize = fontSize
	E.db.tooltip.textFontSize = fontSize
	E.db.tooltip.smallTextFontSize = fontSize
	E.db.tooltip.healthBar.font = font
	E.db.unitframe.font = font
	E.db.unitframe.units.party.rdebuffs.font = font
	E.db.unitframe.units.raid.rdebuffs.font = font
	E.db.unitframe.units.raid40.rdebuffs.font = font

	E:StaggeredUpdateAll()
end

function E:ValueFuncCall()
	local hex, r, g, b = E.media.hexvaluecolor, unpack(E.media.rgbvaluecolor)
	for obj, func in pairs(E.valueColorUpdateFuncs) do
		func(obj, hex, r, g, b)
	end
end

local function ForEachTemplateFrame(registry, callback, ...)
	for frame in pairs(registry) do
		if frame and frame.template then
			callback(frame, ...)
		else
			registry[frame] = nil
		end
	end
end

local function ApplyTemplate(frame, isUnitFrameElement)
	if frame.ignoreUpdates or frame.ignoreFrameTemplates then return end

	frame:SetTemplate(frame.template, frame.glossTex, nil, frame.forcePixelMode, isUnitFrameElement and frame.isUnitFrameElement)
end

local function ApplyBorderColor(frame, r, g, b)
	if frame.ignoreUpdates or frame.forcedBorderColors or frame.ignoreBorderColors then return end
	if frame.template ~= 'Default' and frame.template ~= 'Transparent' then return end

	frame:SetBackdropBorderColor(r, g, b)
end

local function ApplyBackdropColor(frame, r, g, b, r2, g2, b2, a2)
	if frame.ignoreUpdates then return end

	if frame.callbackBackdropColor then
		frame:callbackBackdropColor()
	elseif frame.template == 'Default' then
		frame:SetBackdropColor(r, g, b)
	elseif frame.template == 'Transparent' then
		frame:SetBackdropColor(r2, g2, b2, frame.customBackdropAlpha or a2)
	end
end

function E:UpdateFrameTemplates()
	ForEachTemplateFrame(E.frames, ApplyTemplate)
	ForEachTemplateFrame(E.unitFrameElements, ApplyTemplate, true)
end

function E:UpdateBorderColors()
	ForEachTemplateFrame(E.frames, ApplyBorderColor, unpack(E.media.bordercolor))
	ForEachTemplateFrame(E.unitFrameElements, ApplyBorderColor, unpack(E.media.unitframeBorderColor))
end

function E:UpdateBackdropColors()
	local r, g, b = unpack(E.media.backdropcolor)
	local r2, g2, b2, a2 = unpack(E.media.backdropfadecolor)

	ForEachTemplateFrame(E.frames, ApplyBackdropColor, r, g, b, r2, g2, b2, a2)
	ForEachTemplateFrame(E.unitFrameElements, ApplyBackdropColor, r, g, b, r2, g2, b2, a2)
end

function E:UpdateFontTemplates()
	for text in pairs(E.texts) do
		if text then
			text:FontTemplate(text.font, text.fontSize, text.fontStyle, true)
		else
			E.texts[text] = nil
		end
	end
end

function E:RegisterStatusBar(statusBar)
	E.statusBars[statusBar] = true
end

function E:UnregisterStatusBar(statusBar)
	E.statusBars[statusBar] = nil
end

function E:UpdateStatusBars()
	for statusBar in pairs(E.statusBars) do
		if statusBar and statusBar:IsObjectType('StatusBar') then
			statusBar:SetStatusBarTexture(E.media.normTex)
		elseif statusBar and statusBar:IsObjectType('Texture') then
			statusBar:SetTexture(E.media.normTex)
		end
	end
end

do
	local cancel = function(popup)
		DisableAddOn(popup.addon)
		ReloadUI()
	end

	function E:IncompatibleAddOn(addon, module, info)
		local popup = E.PopupDialogs.INCOMPATIBLE_ADDON
		popup.button2 = info.name or module
		popup.button1 = addon
		popup.module = module
		popup.addon = addon
		popup.accept = info.accept
		popup.cancel = info.cancel or cancel

		E:StaticPopup_Show('INCOMPATIBLE_ADDON', popup.button1, popup.button2)
	end
end

function E:IsIncompatible(module, addons)
	for _, addon in ipairs(addons) do
		local incompatible
		if addon == 'Leatrix_Plus' then
			local db = _G.LeaPlusDB
			incompatible = db and db.MinimapMod == 'On'
		else
			incompatible = E:IsAddOnEnabled(addon)
		end

		if incompatible then
			E:IncompatibleAddOn(addon, module, addons.info)
			return true
		end
	end
end

do
	local ADDONS = {
		ActionBar = {
			info = {
				enabled = function() return E.private.actionbar.enable end,
				accept = function() E.private.actionbar.enable = false; ReloadUI() end,
				name = 'ElvUI ActionBars'
			},
			'Bartender4',
			'Dominos'
		},
		Bags = {
			info = {
				enabled = function() return E.private.bags.enable end,
				accept = function() E.private.bags.enable = false; ReloadUI() end,
				name = 'ElvUI Bags'
			},
			'AdiBags'
		},
		Chat = {
			info = {
				enabled = function() return E.private.chat.enable end,
				accept = function() E.private.chat.enable = false; ReloadUI() end,
				name = 'ElvUI Chat'
			},
			'Prat-3.0',
			'Chatter',
			'Glass'
		},
		NamePlates = {
			info = {
				enabled = function() return E.private.nameplates.enable end,
				accept = function() E.private.nameplates.enable = false; ReloadUI() end,
				name = 'ElvUI NamePlates'
			},
			'TidyPlates',
			'Healers-Have-To-Die',
			'Kui_Nameplates',
			'Aloft'
		},
		RaidFrames = {
			info = {
				enabled = function()
					if not E.private.unitframe.enable then return false end
					local units = E.db.unitframe.units
					return units.party.enable or units.raid.enable or units.raid40.enable
				end,
				accept = function()
					local units = E.db.unitframe.units
					units.party.enable = false
					units.raid.enable = false
					units.raid40.enable = false
					ReloadUI()
				end,
				name = 'ElvUI Raid Frames'
			},
			'Cell'
		},
		AddonManager = {
			info = {
				enabled = function() return E.private.general.addonManager end,
				accept = function() E.private.general.addonManager = false; ReloadUI() end,
				name = 'ElvUI AddOn Manager'
			},
			'ACP'
		},
		ToolTip = {
			info = {
				enabled = function() return E.private.tooltip.enable end,
				accept = function() E.private.tooltip.enable = false; ReloadUI() end,
				name = 'ElvUI ToolTip'
			},
			'TipTac'
		},
		Minimap = {
			info = {
				enabled = function() return E.private.general.minimap.enable end,
				accept = function() E.private.general.minimap.enable = false; ReloadUI() end,
				name = 'ElvUI Minimap',
			},
			'Leatrix_Plus', -- has custom check in IsIncompatible
			'SexyMap'
		},
	}

	E.INCOMPATIBLE_ADDONS = ADDONS -- let addons have the ability to alter this list to trigger our popup if they want

	function E:AddIncompatible(module, addonName)
		if ADDONS[module] then
			tinsert(ADDONS[module], addonName)
		else
			print(module, 'is not in the incompatibility list.')
		end
	end

	function E:CheckIncompatible()
		if E.global.ignoreIncompatible then return end

		for module, addons in pairs(ADDONS) do
			if addons[1] and addons.info.enabled() and E:IsIncompatible(module, addons) then
				break
			end
		end
	end
end

function E:CopyTable(current, default, merge)
	if type(current) ~= 'table' then
		current = {}
	end

	if type(default) == 'table' then
		for option, value in pairs(default) do
			local isTable = type(value) == 'table'
			if not merge or (isTable or current[option] == nil) then
				current[option] = (isTable and E:CopyTable(current[option], value, merge)) or value
			end
		end
	end

	return current
end

function E:RemoveEmptySubTables(tbl)
	if type(tbl) ~= 'table' then
		E:Print('Bad argument #1 to \'RemoveEmptySubTables\' (table expected)')
		return
	end

	for k, v in pairs(tbl) do
		if type(v) == 'table' then
			if next(v) == nil then
				tbl[k] = nil
			else
				E:RemoveEmptySubTables(v)
			end
		end
	end
end

--Compare 2 tables and remove duplicate key/value pairs
--param cleanTable : table you want cleaned
--param checkTable : table you want to check against.
--param generatedKeys : table defined in `Distributor.lua` to allow user generated tables to be exported (customTexts, customCurrencies, etc).
--return : a copy of cleanTable with duplicate key/value pairs removed
function E:RemoveTableDuplicates(cleanTable, checkTable, generatedKeys)
	if type(cleanTable) ~= 'table' then
		E:Print('Bad argument #1 to \'RemoveTableDuplicates\' (table expected)')
		return
	end
	if type(checkTable) ~= 'table' then
		E:Print('Bad argument #2 to \'RemoveTableDuplicates\' (table expected)')
		return
	end

	local rtdCleaned = {}
	local keyed = type(generatedKeys) == 'table'
	for option, value in pairs(cleanTable) do
		local default, genTable, genOption = checkTable[option]
		if keyed then genTable = generatedKeys[option] else genOption = generatedKeys end

		-- we only want to add settings which are existing in the default table, unless it's allowed by generatedKeys
		if default ~= nil or (genTable or genOption ~= nil) then
			if type(value) == 'table' and type(default) == 'table' then
				if genOption ~= nil then
					rtdCleaned[option] = E:RemoveTableDuplicates(value, default, genOption)
				else
					rtdCleaned[option] = E:RemoveTableDuplicates(value, default, genTable or nil)
				end
			elseif cleanTable[option] ~= default then
				-- add unique data to our clean table
				rtdCleaned[option] = value
			end
		end
	end

	--Clean out empty sub-tables
	E:RemoveEmptySubTables(rtdCleaned)

	return rtdCleaned
end

--Compare 2 tables and remove blacklisted key/value pairs
--param cleanTable : table you want cleaned
--param blacklistTable : table you want to check against.
--return : a copy of cleanTable with blacklisted key/value pairs removed
function E:FilterTableFromBlacklist(cleanTable, blacklistTable)
	if type(cleanTable) ~= 'table' then
		E:Print('Bad argument #1 to \'FilterTableFromBlacklist\' (table expected)')
		return
	end
	if type(blacklistTable) ~= 'table' then
		E:Print('Bad argument #2 to \'FilterTableFromBlacklist\' (table expected)')
		return
	end

	local tfbCleaned = {}
	for option, value in pairs(cleanTable) do
		if type(value) == 'table' and blacklistTable[option] and type(blacklistTable[option]) == 'table' then
			tfbCleaned[option] = E:FilterTableFromBlacklist(value, blacklistTable[option])
		else
			-- Filter out blacklisted keys
			if blacklistTable[option] ~= true then
				tfbCleaned[option] = value
			end
		end
	end

	--Clean out empty sub-tables
	E:RemoveEmptySubTables(tfbCleaned)

	return tfbCleaned
end

local function KeySort(a, b)
	local A, B = type(a), type(b)

	if A == B then
		if A == 'number' or A == 'string' then
			return a < b
		elseif A == 'boolean' then
			return (a and 1 or 0) > (b and 1 or 0)
		end
	end

	return A < B
end

local function LuaString(str)
	return '"'..str:gsub('\\', '\\\\'):gsub('\n', '\\n'):gsub('\r', '\\r'):gsub('"', '\\"'):gsub('\124', '\124\124')..'"'
end

local function LuaValue(value)
	local valueType = type(value)
	if valueType == 'string' then
		return LuaString(value)
	elseif valueType == 'number' then
		local str = tostring(value)
		return (tonumber(str) == value and str) or format('%.17g', value)
	elseif valueType == 'boolean' then
		return tostring(value)
	end

	return LuaString(tostring(value))
end

do	--The code in this function is from WeakAuras, credit goes to Mirrored and the WeakAuras Team
	--Code slightly modified by Simpy, sorting from @sighol
	local function Recurse(tbl, level, ret)
		local tkeys = {}
		for i in pairs(tbl) do tinsert(tkeys, i) end
		sort(tkeys, KeySort)

		for _, i in ipairs(tkeys) do
			local v = tbl[i]

			tinsert(ret, strrep('    ', level)..'['..LuaValue(i)..'] = ')

			if type(v) == 'table' then
				tinsert(ret, '{\n')
				Recurse(v, level + 1, ret)
				tinsert(ret, strrep('    ', level)..'},\n')
			else
				tinsert(ret, LuaValue(v)..',\n')
			end
		end
	end

	function E:TableToLuaString(inTable)
		if type(inTable) ~= 'table' then
			E:Print('Invalid argument #1 to E:TableToLuaString (table expected)')
			return
		end

		local ret = {'{\n'}
		Recurse(inTable, 1, ret)
		tinsert(ret, '}')

		return table.concat(ret)
	end
end

do	--The code in this function is from WeakAuras, credit goes to Mirrored and the WeakAuras Team
	--Code slightly modified by Simpy, sorting from @sighol
	local lineStructureTable, profileFormat = {}, {
		profile = 'E.db',
		private = 'E.private',
		global = 'E.global',
		filters = 'E.global',
		styleFilters = 'E.global'
	}

	local function BuildLineStructure(str) -- str is profileText
		for _, v in ipairs(lineStructureTable) do
			str = str..'['..LuaValue(v)..']'
		end

		return str
	end

	local sameLine
	local function Recurse(tbl, ret, profileText)
		local tkeys = {}
		for i in pairs(tbl) do tinsert(tkeys, i) end
		sort(tkeys, KeySort)

		local lineStructure = BuildLineStructure(profileText)
		for _, k in ipairs(tkeys) do
			local v = tbl[k]

			if not sameLine then
				tinsert(ret, lineStructure)
			end

			tinsert(ret, '['..LuaValue(k))

			if type(v) == 'table' then
				tinsert(lineStructureTable, k)
				sameLine = true
				tinsert(ret, ']')
				Recurse(v, ret, profileText)
			else
				sameLine = false
				tinsert(ret, '] = '..LuaValue(v)..'\n')
			end
		end

		tremove(lineStructureTable)
	end

	function E:ProfileTableToPluginFormat(inTable, profileType)
		local profileText = profileFormat[profileType]
		if not profileText then return end

		wipe(lineStructureTable)

		local ret = {}
		if inTable and profileType then
			sameLine = false
			Recurse(inTable, ret, profileText)
		end

		return table.concat(ret)
	end
end

do
	local AceComm = _G.LibStub('AceComm-3.0')
	local SendMessageWaiting -- only allow 1 delay at a time regardless of eventing
	local VERSION_PREFIX = 'ELVUI_VERSIONCHK9'
	function E:SendVersionCheck()
		if IsInRaid() then
			local _, instanceType = IsInInstance()
			SendAddonMessage(VERSION_PREFIX, E.version, (instanceType == 'pvp' and 'BATTLEGROUND') or 'RAID')
		elseif IsInGroup() then
			SendAddonMessage(VERSION_PREFIX, E.version, 'PARTY')
		elseif IsInGuild() then
			SendAddonMessage(VERSION_PREFIX, E.version, 'GUILD')
		end

		SendMessageWaiting = nil
	end

	local PLAYER_NAME = E.myname
	local PLAYER_NAME_REALM = format('%s-%s', E.myname, E:ShortenRealm(E.myrealm))
	local function VersionCheckRecieved(_, message, _, sender)
		if not sender or sender == PLAYER_NAME or sender == PLAYER_NAME_REALM then return end

		local ver, msg, inCombat = E.version, tonumber(message), InCombatLockdown()

		E.UserList[E:StripMyRealm(sender)] = msg

		if msg and (msg > ver) and not E.recievedOutOfDateMessage then -- you're outdated D:
			E:Print(L["ElvUI is out of date. You can download the newest version from https://github.com/InnK-Addons/ElvUI-for-Sirus."])

			if msg and ((msg - ver) >= 0.05) and not inCombat then
				E.PopupDialogs.ELVUI_UPDATE_AVAILABLE.text = L["ElvUI is five or more revisions out of date. You can download the newest version from https://github.com/InnK-Addons/ElvUI-for-Sirus."]..format('|n|nSender %s : Version %s', sender, E:FormatVersion(msg))

				E:StaticPopup_Show('ELVUI_UPDATE_AVAILABLE')
			end

			E.recievedOutOfDateMessage = true
		end
	end

	AceComm.RegisterComm(E, VERSION_PREFIX, VersionCheckRecieved)

	local SendRecieveGroupSize = 0
	local function SendRecieve(_, event)
		if event == 'PARTY_MEMBERS_CHANGED' or event == 'RAID_ROSTER_UPDATE' then
			local num = GetNumGroupMembers()
			if num ~= SendRecieveGroupSize then
				if num > 1 and num > SendRecieveGroupSize then
					if not SendMessageWaiting then
						SendMessageWaiting = E:Delay(10, E.SendVersionCheck)
					end
				end
				SendRecieveGroupSize = num
			end
		elseif event == 'PLAYER_ENTERING_WORLD' then
			if not SendMessageWaiting then
				SendMessageWaiting = E:Delay(10, E.SendVersionCheck)
			end
		end
	end

	local f = CreateFrame('Frame')
	f:RegisterEvent('RAID_ROSTER_UPDATE')
	f:RegisterEvent('PARTY_MEMBERS_CHANGED')
	f:RegisterEvent('PLAYER_ENTERING_WORLD')
	f:SetScript('OnEvent', SendRecieve)
end

function E:UpdateStart(skipCallback, skipUpdateDB)
	if not skipUpdateDB then
		E:UpdateDB()
	end

	E:UpdateMoverPositions()
	E:UpdateMediaItems()
	E:UpdateUnitFrames()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

do
	local function ConvertAurawatch(spell)
		if spell.sizeOverride then spell.sizeOverride = nil end
		if spell.size then spell.size = nil end

		if not spell.sizeOffset then
			spell.sizeOffset = 0
		end

		if spell.styleOverride then
			spell.style = spell.styleOverride
			spell.styleOverride = nil
		elseif not spell.style then
			spell.style = 'coloredIcon'
		end
	end

	local ttModSwap
	do -- tooltip convert
		local swap = {ALL = 'HIDE', NONE = 'SHOW'}
		ttModSwap = function(val) return swap[val] end
	end

	function E:DBConvert()
		--Fix issue where UIScale was incorrectly stored as string
		E.global.general.UIScale = tonumber(E.global.general.UIScale)

		--Not sure how this one happens, but prevent it in any case
		if E.global.general.UIScale <= 0 then
			E.global.general.UIScale = G.general.UIScale
		end

		--Combat & Resting Icon options update
		if E.db.unitframe.units.player.combatIcon ~= nil then
			E.db.unitframe.units.player.CombatIcon.enable = E.db.unitframe.units.player.combatIcon
			E.db.unitframe.units.player.combatIcon = nil
		end
		if E.db.unitframe.units.player.restIcon ~= nil then
			E.db.unitframe.units.player.RestIcon.enable = E.db.unitframe.units.player.restIcon
			E.db.unitframe.units.player.restIcon = nil
		end

		-- [Fader] Combat Fade options for Player
		if E.db.unitframe.units.player.combatfade ~= nil then
			local enabled = E.db.unitframe.units.player.combatfade
			E.db.unitframe.units.player.fader.enable = enabled

			if enabled then -- use the old min alpha too
				E.db.unitframe.units.player.fader.minAlpha = 0
			end

			E.db.unitframe.units.player.combatfade = nil
		end

		-- [Fader] Range check options for Units
		do
			local outsideAlpha
			if E.db.unitframe.OORAlpha ~= nil then
				outsideAlpha = E.db.unitframe.OORAlpha
				E.db.unitframe.OORAlpha = nil
			end

			for _, unit in pairs({'target', 'targettarget', 'targettargettarget', 'focus', 'focustarget', 'pet', 'pettarget', 'boss', 'arena', 'party', 'raid', 'raid40', 'raidpet', 'tank', 'assist'}) do
				if E.db.unitframe.units[unit].rangeCheck ~= nil then
					local enabled = E.db.unitframe.units[unit].rangeCheck
					E.db.unitframe.units[unit].fader.enable = enabled
					E.db.unitframe.units[unit].fader.range = enabled

					if outsideAlpha then
						E.db.unitframe.units[unit].fader.minAlpha = outsideAlpha
					end

					E.db.unitframe.units[unit].rangeCheck = nil
				end
			end
		end

		--Convert old 'Buffs and Debuffs' font size option to individual options
		if E.db.auras.fontSize then
			local fontSize = E.db.auras.fontSize
			E.db.auras.buffs.countFontSize = fontSize
			E.db.auras.buffs.timeFontSize = fontSize
			E.db.auras.debuffs.countFontSize = fontSize
			E.db.auras.debuffs.timeFontSize = fontSize
			E.db.auras.fontSize = nil
		end

		--Remove stale font settings from Cooldown system for top auras
		if E.db.auras.cooldown.fonts then
			E.db.auras.cooldown.fonts = nil
		end

		--Convert old private cooldown setting to profile setting
		if E.private.cooldown and (E.private.cooldown.enable ~= nil) then
			E.db.cooldown.enable = E.private.cooldown.enable
			E.private.cooldown.enable = nil
			E.private.cooldown = nil
		end

		--Convert cropIcon to tristate
		local cropIcon = E.db.general.cropIcon
		if type(cropIcon) == 'boolean' then
			E.db.general.cropIcon = (cropIcon and 2) or 0
		end

		--Vendor Greys option is now in bags table
		if E.db.general.vendorGrays ~= nil then
			E.db.bags.vendorGrays.enable = E.db.general.vendorGrays
			E.db.general.vendorGraysDetails = nil
			E.db.general.vendorGrays = nil
		end

		--Heal Prediction is now a table instead of a bool
		for _, unit in ipairs({'player', 'target', 'focus', 'pet', 'arena', 'party', 'raid', 'raid40', 'raidpet'}) do
			if type(E.db.unitframe.units[unit].healPrediction) ~= 'table' then
				local enabled = E.db.unitframe.units[unit].healPrediction
				E.db.unitframe.units[unit].healPrediction = E:CopyTable({}, P.unitframe.units[unit].healPrediction)
				E.db.unitframe.units[unit].healPrediction.enable = enabled
			end
		end

		--Castbar text color (new setting, keep the old default color)
		if not E.db.unitframe.colors.castbarTextColor then
			E.db.unitframe.colors.castbarTextColor = E:CopyTable({}, P.unitframe.colors.castbarTextColor)
		end

		--Health Backdrop Multiplier
		if E.db.unitframe.colors.healthmultiplier ~= nil then
			if E.db.unitframe.colors.healthmultiplier > 0.75 then
				E.db.unitframe.colors.healthMultiplier = 0.75
			else
				E.db.unitframe.colors.healthMultiplier = E.db.unitframe.colors.healthmultiplier
			end

			E.db.unitframe.colors.healthmultiplier = nil
		end

		--Tooltip FactionColors Setting
		for i = 1, 8 do
			local oldTable = E.db.tooltip.factionColors[''..i]
			if oldTable then
				local newTable = E:CopyTable({}, P.tooltip.factionColors[i]) -- import full table
				E.db.tooltip.factionColors[i] = E:CopyTable(newTable, oldTable)
				E.db.tooltip.factionColors[''..i] = nil
			end
		end

		-- Wipe some old variables off profiles
		if E.global.uiScaleInformed then E.global.uiScaleInformed = nil end
		if E.global.nameplatesResetInformed then E.global.nameplatesResetInformed = nil end
		if E.global.userInformedNewChanges1 then E.global.userInformedNewChanges1 = nil end

		-- removed override stuff from aurawatch
		if E.global.unitframe.buffwatch then
			for _, spells in pairs(E.global.unitframe.buffwatch) do
				for _, spell in pairs(spells) do
					ConvertAurawatch(spell)
				end
			end
		end

		if E.db.unitframe.filters.buffwatch then
			for _, spell in pairs(E.db.unitframe.filters.buffwatch) do
				ConvertAurawatch(spell)
			end
		end

		-- fix aurabars colors
		local auraBarColors = E.global.unitframe.AuraBarColors
		local renamedColors = {}
		for spell in pairs(auraBarColors) do
			local spellID = type(spell) == 'string' and tonumber(spell)
			if spellID and not auraBarColors[spellID] then
				renamedColors[spell] = spellID
			end
		end

		for spell, spellID in pairs(renamedColors) do
			auraBarColors[spellID] = auraBarColors[spell]
			auraBarColors[spell] = nil
		end

		for spell, info in pairs(auraBarColors) do
			if type(info) == 'boolean' then
				auraBarColors[spell] = { color = { r = 1, g = 1, b = 1 }, enable = info }
			elseif type(info) == 'table' then
				if info.r or info.g or info.b then
					auraBarColors[spell] = { color = { r = info.r or 1, g = info.g or 1, b = info.b or 1 }, enable = true }
				elseif info.color then -- azil created a void hole, delete it -x-
					if info.color.color then info.color.color = nil end
					if info.color.enable then info.color.enable = nil end
					if info.color.a then info.color.a = nil end -- alpha isnt supported by this
				end
			end
		end

		if E.db.unitframe.colors.debuffHighlight.blendMode == 'MOD' then
			E.db.unitframe.colors.debuffHighlight.blendMode = P.unitframe.colors.debuffHighlight.blendMode
		end

		do -- tooltip modifier code was dumb, change it but keep the past setting
			local swap = ttModSwap(E.db.tooltip.modifierID)
			if swap then E.db.tooltip.modifierID = swap end

			swap = ttModSwap(E.db.tooltip.visibility.bags)
			if swap then E.db.tooltip.visibility.bags = swap end

			swap = ttModSwap(E.db.tooltip.visibility.unitFrames)
			if swap then E.db.tooltip.visibility.unitFrames = swap end

			swap = ttModSwap(E.db.tooltip.visibility.actionbars)
			if swap then E.db.tooltip.visibility.actionbars = swap end

			swap = ttModSwap(E.db.tooltip.visibility.combatOverride)
			if swap then E.db.tooltip.visibility.combatOverride = swap end

			-- remove the old combat variable and just use the mod since it supports show/hide states
			local hideInCombat = E.db.tooltip.visibility.combat
			if hideInCombat ~= nil then
				E.db.tooltip.visibility.combat = nil

				local override = E.db.tooltip.visibility.combatOverride
				if hideInCombat and (override ~= 'SHIFT' and override ~= 'CTRL' and override ~= 'ALT') then -- wouldve been NONE but now it would be HIDE
					E.db.tooltip.visibility.combatOverride = 'HIDE'
				end
			end
		end

		for i = 1, 10 do
			local bar = E.db.actionbar['bar'..i]
			if bar.buttonsize then
				bar.buttonSize = bar.buttonsize
				bar.buttonsize = nil
			end
			if bar.buttonspacing then
				bar.buttonSpacing = bar.buttonspacing
				bar.buttonspacing = nil
			end
		end
		if E.db.actionbar.stanceBar.buttonsize then
			E.db.actionbar.stanceBar.buttonSize = E.db.actionbar.stanceBar.buttonsize
			E.db.actionbar.stanceBar.buttonsize = nil
		end
		if E.db.actionbar.stanceBar.buttonspacing then
			E.db.actionbar.stanceBar.buttonSpacing = E.db.actionbar.stanceBar.buttonspacing
			E.db.actionbar.stanceBar.buttonspacing = nil
		end
		if E.db.actionbar.barPet.buttonsize then
			E.db.actionbar.barPet.buttonSize = E.db.actionbar.barPet.buttonsize
			E.db.actionbar.barPet.buttonsize = nil
		end
		if E.db.actionbar.barPet.buttonspacing then
			E.db.actionbar.barPet.buttonSpacing = E.db.actionbar.barPet.buttonspacing
			E.db.actionbar.barPet.buttonspacing = nil
		end

		if not E.db.convertPages and E.db.movers then
			local movers = E.db.movers
			for _, rename in ipairs({{'TotemBarMover', 'TotemTrackerMover'}, {'ElvBar_Totem', 'TotemBarMover'}, {'ElvBar_Pet', 'PetAB'}, {'ElvTooltipMover', 'TooltipMover'}, {'MirrorTimer1Mover', 'MirrorTimerMover'}}) do
				local old, new = movers[rename[1]], rename[2]
				if old then
					if not movers[new] then movers[new] = old end
					movers[rename[1]] = nil
				end
			end
		end

		local panels = E.db.datatexts.panels
		for _, name in ipairs({'LeftChatDataPanel', 'RightChatDataPanel'}) do
			local panel = panels[name]
			if type(panel) == 'table' and (panel.left or panel.middle or panel.right) then
				panel[1], panel[2], panel[3] = panel.left or panel[1], panel.middle or panel[2], panel.right or panel[3]
				panel.left, panel.middle, panel.right = nil, nil, nil
			end
		end
		if type(panels.MinimapPanel) == 'table' then
			if type(panels.LeftMiniPanel) == 'string' then panels.MinimapPanel[1] = panels.LeftMiniPanel end
			if type(panels.RightMiniPanel) == 'string' then panels.MinimapPanel[2] = panels.RightMiniPanel end
		end
		for _, name in ipairs({'LeftMiniPanel', 'RightMiniPanel', 'TopMiniPanel', 'TopLeftMiniPanel', 'TopRightMiniPanel', 'BottomMiniPanel', 'BottomLeftMiniPanel', 'BottomRightMiniPanel'}) do
			if type(panels[name]) == 'string' then panels[name] = nil end
		end

		-- Convert Pages
		if E.db.actionbar.convertPages then
			E.db.convertPages = E.db.actionbar.convertPages
			E.db.actionbar.convertPages = nil
		end
		if not E.db.convertPages then
			local bar2, bar3, bar5, bar6 = E.db.actionbar.bar2, E.db.actionbar.bar3, E.db.actionbar.bar5, E.db.actionbar.bar6
			E.db.actionbar.bar2, E.db.actionbar.bar3, E.db.actionbar.bar5, E.db.actionbar.bar6 = E:CopyTable({}, bar6), E:CopyTable({}, bar5), E:CopyTable({}, bar2), E:CopyTable({}, bar3)

			if E.db.movers then
				local bar2mover, bar3mover, bar5mover, bar6mover = E.db.movers.ElvAB_2, E.db.movers.ElvAB_3, E.db.movers.ElvAB_5, E.db.movers.ElvAB_6
				if bar6mover == 'BOTTOM,ElvUI_Bar2,TOP,0,2' then bar6mover = 'BOTTOM,ElvUI_Bar5,TOP,0,2' end
				E.db.movers.ElvAB_2, E.db.movers.ElvAB_3, E.db.movers.ElvAB_5, E.db.movers.ElvAB_6 = bar6mover, bar5mover, bar2mover, bar3mover
			end

			E.db.convertPages = true
		end

		-- Chat
		if E.db.chat.numAllowedCombatRepeat == 0 then
			E.db.chat.enableCombatRepeat = false
		end

		-- tooltip item count to be more optional
		local itemCount = E.db.tooltip.itemCount
		if type(itemCount) == 'string' then
			local db = E:CopyTable({}, P.tooltip.itemCount)
			if itemCount == 'BAGS_ONLY' then
				db.bags = true
				db.bank = false
			elseif itemCount == 'BANK_ONLY' then
				db.bags = false
				db.bank = true
			elseif itemCount == 'BOTH' then
				db.bags = true
				db.bank = true
			elseif itemCount == 'NONE' then
				db.bags = false
				db.bank = false
			end

			E.db.tooltip.itemCount = db
		end

		local currency = E.global.datatexts.customCurrencies
		if currency then
			for id, data in next, E.global.datatexts.customCurrencies do
				local info = {
					name = data.NAME or nil,
					showMax = data.SHOW_MAX or nil,
					currencyTooltip = data.DISPLAY_IN_MAIN_TOOLTIP or nil,
					nameStyle = data.DISPLAY_STYLE and (strfind(data.DISPLAY_STYLE, 'ABBR') and 'abbr' or strfind(data.DISPLAY_STYLE, 'TEXT') and 'full' or 'none') or nil
				}

				if next(info) then
					E.global.datatexts.customCurrencies[id] = info
				end
			end
		end

		if E.private.general.gameMenuScale ~= nil then
			E.db.general.gameMenuScale = E.private.general.gameMenuScale
			E.private.general.gameMenuScale = nil
		end
	end
end

function E:DBConvertDev()
	if not ElvCharacterDB.ConvertKeybindings then
		E:ConvertActionBarKeybinds()
		ElvCharacterDB.ConvertKeybindings = true
	end

	E.db.actionbar.microbar.useIcons = nil

	-- hide text -> hide name & hide time
	for _, unit in ipairs({'player','target','focus','pet','boss','arena','party'}) do
		local db = E.db.unitframe.units[unit].castbar
		local previous = db.hidetext
		if previous ~= nil then
			db.hideName = previous
			db.hideTime = previous

			db.hidetext = nil
		end
	end
end

function E:UpdateDB()
	E.private = E.charSettings.profile
	E.db = E.data.profile
	E.global = E.data.global

	E:DBConversions()
	E:SetupDB()

	-- default the non thing pixel border color to 191919, otherwise its 000000
	if not E.PixelMode then P.general.bordercolor = { r = 0.1, g = 0.1, b = 0.1 } end
	if not E.db.unitframe.thinBorders then P.unitframe.colors.borderColor = { r = 0.1, g = 0.1, b = 0.1 } end
end

function E:UpdateMoverPositions()
	--The mover is positioned before it is resized, which causes issues for unitframes
	--Allow movers to be 'pushed' outside the screen, when they are resized they should be back in the screen area.
	--We set movers to be clamped again at the bottom of this function.
	E:SetMoversClampedToScreen(false)
	E:SetMoversPositions()

	--Not part of staggered update
end

function E:UpdateUnitFrames()
	if E.private.unitframe.enable then
		UnitFrames:Update_AllFrames()
	end

	--Not part of staggered update
end

function E:UpdateMediaItems(skipCallback)
	E:UpdateMedia()
	E:UpdateDispelColors()
	E:UpdateCustomClassColors()
	E:UpdateFrameTemplates()
	E:UpdateStatusBars()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateLayout(skipCallback)
	Layout:ToggleChatPanels()
	Layout:UpdateBottomPanel()
	Layout:UpdateTopPanel()
	Layout:SetDataPanelStyle()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateActionBars(skipCallback)
	ActionBars:ToggleCooldownOptions()
	ActionBars:UpdateButtonSettings()
	ActionBars:UpdateMicroButtons()
	ActionBars:UpdatePetCooldownSettings()

	if ActionBars:TotemBarEnabled() then
		ActionBars:UpdateTotemBindings()
	end

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateNamePlates(skipCallback)
	NamePlates:ConfigureAll()
	NamePlates:StyleFilterInitialize()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateTooltip()
	Tooltip:SetTooltipFonts()
end

function E:UpdateBags(skipCallback)
	Bags:SizeAndPositionBagBar()
	Bags:UpdateItemDisplay()
	Bags:UpdateLayouts()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateChat(skipCallback)
	Chat:SetupChat()
	Chat:UpdateSettings()
	Chat:UpdateChatKeywords()
	Chat:ToggleCopyChatButtons()
	Chat:UpdateEditboxAnchors()
	Chat:UpdateDPSLinks()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateDataBars(skipCallback)
	DataBars:ToggleAll()
	DataBars:UpdateAll()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateDataTexts(skipCallback)
	DataTexts:LoadDataTexts()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateMinimap(skipCallback)
	Minimap:UpdateSettings()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateAuras(skipCallback)
	if Auras.BuffFrame then Auras:UpdateHeader(Auras.BuffFrame) end
	if Auras.DebuffFrame then Auras:UpdateHeader(Auras.DebuffFrame) end

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateMisc(skipCallback)
	AFK:Toggle()
	Blizzard:QuestLevelToggle()
	if Blizzard.UpdateMythicPlus then Blizzard:UpdateMythicPlus() end
	Blizzard:UndressButtonToggle()
	TotemTracker:PositionAndSize()

	if ActionBars:TotemBarEnabled() then
		ActionBars:PositionAndSizeTotemBar()
	end

	MinimapButtonGrabber:UpdateSettings()

	if not skipCallback then
		E.callbacks:Fire('StaggeredUpdate')
	end
end

function E:UpdateEnd()
	E:UpdateCooldownSettings('all')

	if E.RefreshGUI then
		E:RefreshGUI()
	end

	E:SetMoversClampedToScreen(true) -- Go back to using clamp after resizing has taken place.

	if E.staggerUpdateRunning then
		--We're doing a staggered update, but plugins expect the old UpdateAll to be called
		--So call it, but skip updates inside it
		E:UpdateAll(false)
	elseif not E.private.install_complete then
		E:Install()
	end

	--Done updating, let code now
	E.staggerUpdateRunning = false
end

do
	local staggerDelay = 0.02
	local staggerTable = {}
	local function CallStaggeredUpdate()
		local nextUpdate, nextDelay = staggerTable[1]
		if nextUpdate then
			tremove(staggerTable, 1)

			if nextUpdate == 'UpdateNamePlates' or nextUpdate == 'UpdateBags' then
				nextDelay = 0.05
			end

			E:Delay(nextDelay or staggerDelay, E[nextUpdate])
		end
	end
	E:RegisterCallback('StaggeredUpdate', CallStaggeredUpdate)

	function E:StaggeredUpdateAll(event)
		if not E.initialized then
			E:Delay(1, E.StaggeredUpdateAll, E, event)
			return
		end

		if (not event or event == 'OnProfileChanged' or event == 'OnProfileCopied') and not E.staggerUpdateRunning then
			tinsert(staggerTable, 'UpdateLayout')
			if ActionBars.Initialized then
				tinsert(staggerTable, 'UpdateActionBars')
			end
			if NamePlates.Initialized then
				tinsert(staggerTable, 'UpdateNamePlates')
			end
			if Bags.Initialized then
				tinsert(staggerTable, 'UpdateBags')
			end
			if Chat.Initialized then
				tinsert(staggerTable, 'UpdateChat')
			end
			if Tooltip.Initialized then
				tinsert(staggerTable, 'UpdateTooltip')
			end
			tinsert(staggerTable, 'UpdateDataBars')
			tinsert(staggerTable, 'UpdateDataTexts')
			if Minimap.Initialized then
				tinsert(staggerTable, 'UpdateMinimap')
			end
			if Auras.BuffFrame or Auras.DebuffFrame then
				tinsert(staggerTable, 'UpdateAuras')
			end
			tinsert(staggerTable, 'UpdateMisc')
			tinsert(staggerTable, 'UpdateEnd')

			--Stagger updates
			E.staggerUpdateRunning = true
			E:UpdateStart()
		else
			--Fire away
			E:UpdateAll(true)
		end
	end
end

function E:UpdateAll(doUpdates)
	if doUpdates then
		E:UpdateStart(true)

		E:UpdateLayout()
		if ActionBars.Initialized then
			E:UpdateActionBars()
		end
		if NamePlates.Initialized then
			E:UpdateNamePlates()
		end
		if Bags.Initialized then
			E:UpdateBags()
		end
		if Chat.Initialized then
			E:UpdateChat()
		end
		if Tooltip.Initialized then
			E:UpdateTooltip()
		end
		E:UpdateDataBars()
		E:UpdateDataTexts()
		if Minimap.Initialized then
			E:UpdateMinimap()
		end
		if Auras.BuffFrame or Auras.DebuffFrame then
			E:UpdateAuras()
		end
		E:UpdateMisc()
		E:UpdateEnd()
	end
end

do
	E.ObjectEventTable, E.ObjectEventFrame = {}, CreateFrame('Frame')
	local eventFrame, eventTable = E.ObjectEventFrame, E.ObjectEventTable
	local customEvents = {}

	eventFrame:SetScript('OnEvent', function(_, event, ...)
		local objs = eventTable[event]
		if objs then
			for object, funcs in pairs(objs) do
				for _, func in ipairs(funcs) do
					func(object, event, ...)
				end
			end
		end
	end)

	function E:HasFunctionForObject(event, object, func)
		if not (event and object and func) then
			E:Print('Error. Usage: HasFunctionForObject(event, object, func)')
			return
		end

		local objs = eventTable[event]
		local funcs = objs and objs[object]
		return funcs and tContains(funcs, func)
	end

	function E:IsEventRegisteredForObject(event, object)
		if not (event and object) then
			E:Print('Error. Usage: IsEventRegisteredForObject(event, object)')
			return
		end

		local objs = eventTable[event]
		local funcs = objs and objs[object]
		return funcs ~= nil, funcs
	end

	--- Registers specified event and adds specified func to be called for the specified object.
	-- Unless all parameters are supplied it will not register.
	-- If the specified object has already been registered for the specified event
	-- then it will just add the specified func to a table of functions that should be called.
	-- When a registered event is triggered, then the registered function is called with
	-- the object as first parameter, then event, and then all the parameters for the event itself.
	-- @param event The event you want to register.
	-- @param object The object you want to register the event for.
	-- @param func The function you want executed for this object.
	function E:RegisterEventForObject(event, object, func)
		if not (event and object and func) then
			E:Print('Error. Usage: RegisterEventForObject(event, object, func)')
			return
		end

		local objs = eventTable[event]
		if not objs then
			objs = {}
			eventTable[event] = objs
			pcall(eventFrame.RegisterEvent, eventFrame, event)

			if eventFrame.RegisterCustomEvent and not eventFrame:IsEventRegistered(event) then
				customEvents[event] = true
				eventFrame:RegisterCustomEvent(event)
			end
		end

		local funcs = objs[object]
		if not funcs then
			objs[object] = {func}
		elseif not tContains(funcs, func) then
			tinsert(funcs, func)
		end
	end

	--- Unregisters specified function for the specified object on the specified event.
	-- Unless all parameters are supplied it will not unregister.
	-- @param event The event you want to unregister an object from.
	-- @param object The object you want to unregister a func from.
	-- @param func The function you want unregistered for the object.
	function E:UnregisterEventForObject(event, object, func)
		if not (event and object and func) then
			E:Print('Error. Usage: UnregisterEventForObject(event, object, func)')
			return
		end

		local objs = eventTable[event]
		local funcs = objs and objs[object]
		if funcs then
			for index, fnc in ipairs(funcs) do
				if func == fnc then
					tremove(funcs, index)
					break
				end
			end

			if #funcs == 0 then
				objs[object] = nil
			end

			if not next(objs) then
				eventFrame:UnregisterEvent(event)
				eventTable[event] = nil

				if customEvents[event] then
					customEvents[event] = nil

					if eventFrame.UnregisterCustomEvent then
						eventFrame:UnregisterCustomEvent(event)
					end
				end
			end
		end
	end

	function E:UnregisterAllEventsForObject(object, func)
		if not (object and func) then
			E:Print('Error. Usage: UnregisterAllEventsForObject(object, func)')
			return
		end

		for event in pairs(eventTable) do
			if E:IsEventRegisteredForObject(event, object) then
				E:UnregisterEventForObject(event, object, func)
			end
		end
	end
end

function E:ResetUI(...)
	if E:AlertCombat() then return end

	if ... == '' or ... == ' ' or ... == nil then
		E:StaticPopup_Show('RESETUI_CHECK')
		return
	end

	E:ResetMovers(...)
end

do
	local function Errorhandler(err)
		local handler = _G.geterrorhandler()
		if handler then
			return handler(err)
		end
	end

	function E:CallLoadFunc(func, ...)
		local args = {...}
		local count = select('#', ...)

		xpcall(function() return func(unpack(args, 1, count)) end, Errorhandler)
	end
end

function E:CallLoadedModule(obj, silent, object, index)
	local name, func = obj.name, obj.func

	local module = name and E:GetModule(name, silent)
	if not module then return end

	if func and type(func) == 'string' then
		E:CallLoadFunc(module[func], module)
	elseif func and type(func) == 'function' then
		E:CallLoadFunc(func, module)
	elseif module.Initialize then
		E:CallLoadFunc(module.Initialize, module)
	end

	if object and index then
		object[index] = nil
	end
end

function E:RegisterInitialModule(name, func)
	E.RegisteredInitialModules[#E.RegisteredInitialModules + 1] = { name = name, func = func }
end

do
	local loaded = {}
	function E:RegisterModule(name, func)
		if E.initialized then
			loaded.name = name
			loaded.func = func

			E:CallLoadedModule(loaded)
		else
			E.RegisteredModules[#E.RegisteredModules + 1] = { name = name, func = func }
		end
	end
end

function E:InitializeInitialModules()
	for index, object in ipairs(E.RegisteredInitialModules) do
		E:CallLoadedModule(object, true, E.RegisteredInitialModules, index)
	end
end

function E:InitializeModules()
	for index, object in ipairs(E.RegisteredModules) do
		E:CallLoadedModule(object, true, E.RegisteredModules, index)
	end
end

local function MoveEnhancedKeys(from, to, map)
	if type(from) ~= 'table' or type(to) ~= 'table' then return end

	for old, new in next, map do
		local value = from[old]
		if value ~= nil then
			if type(value) == 'table' then
				to[new] = E:CopyTable(to[new], value)
			else
				to[new] = value
			end
			from[old] = nil
		end
	end
end

local function KeepForWindTools(owner, key, enh, group, name)
	local value = owner[key]
	if type(value) ~= 'table' then return enh end

	enh = type(enh) == 'table' and enh or {}
	if name then
		enh[group] = type(enh[group]) == 'table' and enh[group] or {}
		if enh[group][name] == nil then enh[group][name] = value end
	elseif enh[group] == nil then
		enh[group] = value
	end
	owner[key] = nil

	return enh
end

function E:DBConvertEnhanced()
	local db, private = E.db, E.private
	local progress = db.tooltip.progressInfo
	if type(progress) == 'table' and progress.modifier == 'SHOW' then progress.modifier = 'ALL' end

	E.db.enhanced = KeepForWindTools(db.general, 'fogClear', E.db.enhanced, 'map', 'fogClear')
	E.db.enhanced = KeepForWindTools(db.tooltip, 'progressInfo', E.db.enhanced, 'tooltip', 'progressInfo')
	E.db.enhanced = KeepForWindTools(db.general, 'interruptTracker', E.db.enhanced, 'interruptTracker')
	E.private.enhanced = KeepForWindTools(private.general, 'interruptTracker', E.private.enhanced, 'interruptTracker')

	local enh = E.db.enhanced
	if type(enh) == 'table' then
		local general = enh.general
		if type(general) == 'table' then
			if general.autoRepChange then db.general.autoTrackReputation = true end
			MoveEnhancedKeys(general, db.general, { pvpAutoRelease = 'pvpAutoRelease', declineduel = 'declineDuel', showQuestLevel = 'showQuestLevel', undressButton = 'undressButton', moverTransparancy = 'moverTransparency' })
			MoveEnhancedKeys(general, db.bags.vendorGrays, { deleteFortuneCookie = 'deleteFortuneCookie' })
		end

		MoveEnhancedKeys(enh.chat, db.chat, { dpsLinks = 'dpsLinks' })

		local minimap = enh.minimap
		if type(minimap) == 'table' then
			if db.general.minimap.locationText == 'ABOVE' and not minimap.location then
				db.general.minimap.locationText = 'HIDE'
			end
			MoveEnhancedKeys(minimap, db.general.minimap, { showlocationdigits = 'locationCoords', locationdigits = 'locationDigits', hideincombat = 'hideInCombat', fadeindelay = 'fadeInDelay' })
		end

		MoveEnhancedKeys(enh.actionbar, db.actionbar, { keyPressAnimation = 'keyPressAnimation' })

		local uf = enh.unitframe
		if type(uf) == 'table' then
			local detach = uf.detachPortrait
			if type(detach) == 'table' then
				for _, unit in ipairs({ 'player', 'target' }) do
					MoveEnhancedKeys(detach[unit], db.unitframe.units[unit].portrait, { enable = 'detachFromFrame', width = 'detachedWidth', height = 'detachedHeight' })
				end
			end
			local target = type(uf.units) == 'table' and uf.units.target
			MoveEnhancedKeys(target, db.unitframe.units.target, { classicon = 'classIcon' })
		end

		local np = enh.nameplates
		if type(np) == 'table' then
			local units = db.nameplates.units
			local npcUnits = { units.FRIENDLY_NPC, units.ENEMY_NPC }
			if np.titleCache ~= nil then
				units.FRIENDLY_PLAYER.title.enable = np.titleCache
				for _, unit in ipairs(npcUnits) do unit.title.enable = np.titleCache end
			end
			if type(np.guild) == 'table' then
				E:CopyTable(units.FRIENDLY_PLAYER.title, np.guild)
			end
			if type(np.npc) == 'table' then
				for _, unit in ipairs(npcUnits) do E:CopyTable(unit.title, np.npc) end
			end
			if np.chatBubblesEnable ~= nil then db.nameplates.chatBubbles.enable = np.chatBubblesEnable end
			if type(np.chatBubblesTypes) == 'table' then
				E:CopyTable(db.nameplates.chatBubbles, np.chatBubblesTypes)
			end
		end

		local renames = { ['Combat Indicator'] = 'CombatIndicator', [INVTYPE_AMMO] = 'Ammo' }
		for _, panel in next, db.datatexts.panels do
			if type(panel) == 'table' then
				for slot, name in next, panel do
					if renames[name] then panel[slot] = renames[name] end
				end
			end
		end

		local keep = {}
		for _, key in ipairs({ 'watchframe', 'loseControl', 'map', 'tooltip', 'interruptTracker' }) do keep[key] = enh[key] end
		E.db.enhanced = next(keep) and keep or nil
	end

	local penh = E.private.enhanced
	MoveEnhancedKeys(private.general, db.general, { selectQuestReward = 'questRewardSelect' })

	if type(penh) == 'table' then
		MoveEnhancedKeys(penh, private.skins, { animatedAchievementBars = 'animatedAchievementBars' })
		MoveEnhancedKeys(penh.actionbar, private.actionbar, { keyPressAnimation = 'keyPressAnimation' })

		local character = penh.character
		if type(character) == 'table' then
			MoveEnhancedKeys(character, private.general, { modelFrames = 'modelControls' })
			MoveEnhancedKeys(character, db.general.characterInfo, { GearTexturesEnable = 'gearGradient', selectedBGTexture = 'modelBackground', customTexture = 'modelBackgroundCustom' })
		end

		E.private.enhanced = (penh.loseControl or penh.interruptTracker) and { loseControl = penh.loseControl, interruptTracker = penh.interruptTracker } or nil
	end
end

local nameplateHealthFormats = { ['[health:current]'] = 'CURRENT', ['[health:percent]'] = 'PERCENT', ['[health:current-percent]'] = 'CURRENT_PERCENT', ['[health:current-max]'] = 'CURRENT_MAX', ['[health:current-max-percent]'] = 'CURRENT_MAX_PERCENT', ['[health:deficit]'] = 'DEFICIT' }

function E:ConvertLegacyProfile(db)
	if type(db) ~= 'table' then return end

	local function Get(tbl, key)
		local sub = tbl[key]
		if type(sub) ~= 'table' then
			sub = {}
			tbl[key] = sub
		end
		return sub
	end

	local function Fill(dst, src)
		for key, value in next, src do
			if type(value) == 'table' then
				Fill(Get(dst, key), value)
			elseif dst[key] == nil then
				dst[key] = value
			end
		end
	end

	local chat, plates = Get(db, 'chat'), Get(db, 'nameplates')
	local legacy = chat.panelColorConverted or plates.fpClassColorConverted or plates.npNameClassColorConverted
	chat.panelColorConverted, plates.fpClassColorConverted, plates.npNameClassColorConverted = nil, nil, nil
	if not legacy or db.dbConverted then return end

	local actionbar = Get(db, 'actionbar')
	local keepRatio = actionbar.keepButtonSizeRatio
	for _, name in ipairs({ 'bar1', 'bar2', 'bar3', 'bar4', 'bar5', 'bar6', 'barPet', 'stanceBar' }) do
		local bar = Get(actionbar, name)
		if bar.buttonheight ~= nil then bar.buttonHeight, bar.buttonheight = bar.buttonheight, nil end
		if keepRatio ~= nil then bar.keepSizeRatio = keepRatio end
	end
	actionbar.keepButtonSizeRatio = nil

	local bars = {
		bar1 = { enabled = true, buttons = 12, buttonsPerRow = 12, point = 'BOTTOMLEFT', backdrop = false },
		bar2 = { enabled = false, buttons = 12, buttonsPerRow = 12, point = 'BOTTOMLEFT', backdrop = false },
		bar3 = { enabled = true, buttons = 6, buttonsPerRow = 6, point = 'BOTTOMLEFT', backdrop = false },
		bar4 = { enabled = true, buttons = 12, buttonsPerRow = 1, point = 'TOPRIGHT', backdrop = true },
		bar5 = { enabled = true, buttons = 6, buttonsPerRow = 6, point = 'BOTTOMLEFT', backdrop = false },
		bar6 = { enabled = false, buttons = 12, buttonsPerRow = 12, point = 'BOTTOMLEFT', backdrop = false },
	}
	Fill(actionbar, bars)

	local castbarY = E.Spacing - E.Border
	local movers = Get(db, 'movers')
	Fill(movers, {
		ElvAB_1 = 'BOTTOM,ElvUIParent,BOTTOM,0,4',
		ElvAB_2 = 'BOTTOM,ElvUI_Bar1,TOP,0,2',
		ElvAB_3 = 'LEFT,ElvUI_Bar1,RIGHT,4,0',
		ElvAB_5 = 'RIGHT,ElvUI_Bar1,LEFT,-4,0',
		ElvAB_6 = 'BOTTOM,ElvUI_Bar2,TOP,0,2',
		ElvBar_Pet = actionbar.bar4.enabled and 'RIGHT,ElvUI_Bar4,LEFT,-4,0' or 'RIGHT,ElvUIParent,RIGHT,-4,0',
		ShiftAB = 'TOPLEFT,ElvUIParent,TOPLEFT,4,-4',
		TotemBarMover = 'TOPLEFT,LeftChatPanel,TOPRIGHT,14,0',
		BNETMover = 'TOPRIGHT,ElvUI_MinimapHolder,BOTTOMRIGHT,0,-10',
		LootFrameMover = 'TOP,ElvUIParent,TOP,0,-50',
		ThreatBarMover = 'TOPRIGHT,ElvUIParent,TOPRIGHT,-3,-245',
		ExperienceBarMover = format('LEFT,LeftChatPanel,RIGHT,%d,0', 3 * E.Spacing - E.Border),
		ReputationBarMover = format('RIGHT,RightChatPanel,LEFT,%d,0', E.Border - 3 * E.Spacing),
		HonorBarMover = format('RIGHT,ElvUI_ReputationBar,LEFT,%d,0', E.Border - 3 * E.Spacing),
		ElvUF_PlayerMover = 'BOTTOMLEFT,ElvUIParent,BOTTOM,-413,68',
		ElvUF_TargetMover = 'BOTTOMRIGHT,ElvUIParent,BOTTOM,413,68',
		ElvUF_FocusMover = 'BOTTOMRIGHT,ElvUF_Target,TOPRIGHT,0,220',
		ElvUF_PetMover = 'BOTTOM,ElvUIParent,BOTTOM,0,118',
		ElvUF_TargetTargetMover = 'BOTTOM,ElvUIParent,BOTTOM,0,75',
		ElvUF_PlayerCastbarMover = format('TOPLEFT,ElvUF_Player,BOTTOMLEFT,0,%d', castbarY),
		ElvUF_TargetCastbarMover = format('TOPLEFT,ElvUF_Target,BOTTOMLEFT,0,%d', castbarY),
		ElvUF_PartyMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,195',
		ElvUF_Raid40Mover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,195',
	})
	if not (movers.ElvUF_Raid10Mover or movers.ElvUF_Raid25Mover or movers.ElvUF_RaidMover) then
		movers.ElvUF_RaidMover = 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,4,195'
	end

	local cooldown = { expiringColor = { g = 0, b = 0 } }
	for _, name in ipairs({ 'daysIndicator', 'hoursIndicator', 'minutesIndicator', 'secondsIndicator', 'expireIndicator' }) do
		cooldown[name] = { r = 1, g = 1, b = 1 }
	end
	for _, owner in ipairs({ db, actionbar, Get(db, 'auras'), Get(db, 'bags'), plates, Get(db, 'unitframe') }) do
		Fill(Get(owner, 'cooldown'), cooldown)
	end

	local databar = { orientation = 'VERTICAL', width = 10, height = 180, fontOutline = 'NONE' }
	Fill(db, {
		cooldown = { secondsColor = { b = 0 } },
		general = {
			valuecolor = { r = 0.99, g = 0.48, b = 0.17 },
			minimap = { size = 176, locationFont = 'PT Sans Narrow', locationFontSize = 12 },
			totems = { sortDirection = 'ASCENDING' },
		},
		actionbar = { keyDown = true, microbar = { buttonsPerRow = 12 } },
		bags = { junkDesaturate = true, strata = 'DIALOG' },
		chat = { fontOutline = 'NONE', tabFontOutline = 'NONE', tabSelector = 'NONE', tabSelectedTextEnabled = false, fadeUndockedTabs = true, maxLines = 999, inactivityTimer = 120, throttleInterval = 30 },
		datatexts = { fontOutline = 'NONE', panels = { LeftChatDataPanel = { left = 'Armor', middle = 'Durability', right = 'Avoidance' } } },
		databars = { experience = databar, reputation = databar, honor = databar, petExperience = databar },
		tooltip = { fontOutline = 'NONE', headerFontSize = 12, showElvUIUsers = false, healthBar = { font = 'Homespun', fontOutline = 'OUTLINE', fontSize = 10, height = 7 } },
		unitframe = { colors = { borderColor = { r = 0, g = 0, b = 0 } } },
		nameplates = {
			filters = { ElvUI_Target = { triggers = { enable = true } } },
			colors = { threat = {
				goodColor = { r = 0.2, g = 0.71, b = 0 },
				badColor = { r = 1, g = 0.18, b = 0.18 },
				goodTransition = { r = 1, g = 0.85, b = 0.2 },
				badTransition = { r = 1, g = 0.51, b = 0.2 },
			} },
			units = { TARGET = { glowStyle = 'style4' } },
		},
	})

	for _, unit in ipairs({ 'ENEMY_NPC', 'ENEMY_PLAYER', 'FRIENDLY_NPC', 'FRIENDLY_PLAYER' }) do
		local data = Get(Get(plates, 'units'), unit)
		local isPlayer, isFriend = strfind(unit, 'PLAYER') ~= nil, strfind(unit, 'FRIENDLY') ~= nil

		for _, auraType in ipairs({ 'buffs', 'debuffs' }) do
			local auras = Get(data, auraType)
			for _, key in ipairs({ 'priority', 'minDuration', 'maxDuration' }) do
				if auras[key] ~= nil then Get(auras, 'filters')[key], auras[key] = auras[key], nil end
			end
		end

		if data.nameOnly then Get(data, 'health').enable = false end
		data.nameOnly = nil

		local text = Get(Get(data, 'health'), 'text')
		if type(text.format) == 'string' and strfind(text.format, '^%[') then text.format = nameplateHealthFormats[text.format] end

		Fill(data, {
			buffs = { anchorPoint = 'TOPLEFT', growthX = 'RIGHT', size = 27, xOffset = 0, yOffset = 5, countFontSize = 9, countXOffset = 0, countYOffset = 2 },
			debuffs = { anchorPoint = isPlayer and 'TOPRIGHT' or nil, growthX = isPlayer and 'LEFT' or nil, size = 27, countFontSize = 9, countXOffset = 0, countYOffset = 2 },
			castbar = { yOffset = -4 },
			eliteIcon = not isPlayer and { size = 20, xOffset = 15 } or nil,
			iconFrame = not isPlayer and { enable = true } or nil,
			level = (isPlayer and isFriend) and { enable = true } or nil,
			name = isPlayer and { useClassColor = false } or nil,
			health = { enable = isFriend or nil, text = { enable = true, format = 'CURRENT', parent = 'Nameplate' } },
		})
	end

	local names = { Achievement = 'Achievements', BlockAmount = 'Block', BlockChance = 'Block', ['Combat Indicator'] = 'CombatIndicator', ['Combat Time'] = 'Combat', ['Crit Chance'] = 'Crit', ['ElvUI Config'] = 'ElvUI', ['Spell/Heal Power'] = 'SpellPower', ['Боевой пропуск'] = 'BattlePass', ['Звук'] = 'Volume', ['Специализации'] = 'Talent Specialization', ['Профессии'] = '' }
	for _, name in ipairs({ 'Agility', 'Ammo', 'ArenaRating', 'Armor', 'Armor Penetration', 'Attack Power', 'Avoidance', 'Bags', 'CallToArms', 'CombatIndicator', 'Coords', 'Currencies', 'Date', 'Defense', 'Difficulty', 'Dodge', 'DPS', 'Durability', 'EnergyRegen', 'Equipment Sets', 'Experience', 'Expertise', 'Friends', 'Gold', 'Guild', 'Haste', 'HealPower', 'Hit', 'Honorable Kills', 'HPS', 'Intellect', 'Item Level', 'Location', 'Mail', 'Mana Regen', 'Micro Bar', 'MovementSpeed', 'Onslaught', 'Parry', 'Primary Stat', 'Quests', 'Reputation', 'Resilience', 'Speed', 'Spell Haste', 'Spell Hit', 'Spirit', 'Stamina', 'Strength', 'System', 'Time' }) do
		names[name] = name
	end
	local function Rename(name)
		if type(name) ~= 'string' or name == '' or strfind(name, '^LDB_') then return name end
		return names[name] or 'LDB_'..name
	end

	local datatexts = Get(db, 'datatexts')
	local panels = Get(datatexts, 'panels')
	for key, panel in next, panels do
		if type(panel) == 'table' then
			for slot, name in next, panel do
				panel[slot] = Rename(name)
			end
		else
			panels[key] = Rename(panel)
		end
	end

	for old, name in next, { leftChatPanel = 'LeftChatDataPanel', rightChatPanel = 'RightChatDataPanel', minimapPanels = 'MinimapPanel' } do
		if datatexts[old] ~= nil then Get(panels, name).enable, datatexts[old] = datatexts[old], nil end
	end
	for old, new in next, { panelBackdrop = 'backdrop', panelTransparency = 'panelTransparency' } do
		if datatexts[old] ~= nil then
			for _, name in ipairs({ 'LeftChatDataPanel', 'RightChatDataPanel', 'MinimapPanel' }) do Get(panels, name)[new] = datatexts[old] end
			datatexts[old] = nil
		end
	end

	local auras = Get(db, 'auras')
	for _, auraType in ipairs({ 'buffs', 'debuffs' }) do
		local data = Get(auras, auraType)
		if auras.font ~= nil then data.countFont, data.timeFont = auras.font, auras.font end
		if auras.fontOutline ~= nil then data.countFontOutline, data.timeFontOutline = auras.fontOutline, auras.fontOutline end
		if data.countFontsize ~= nil then data.countFontSize, data.countFontsize = data.countFontsize, nil end
		if data.durationFontSize ~= nil then data.timeFontSize, data.durationFontSize = data.durationFontSize, nil end
	end
	auras.font, auras.fontOutline = nil, nil
end

function E:DBConversions()
	E:DBConvertEnhanced()

	local units = E.db.unitframe.units
	local splitRaid = units.raid25 or units.raid10
	if splitRaid then
		splitRaid.numGroups, splitRaid.visibility = nil, nil
		E:CopyTable(units.raid, splitRaid)
		units.raid10, units.raid25 = nil, nil
	end

	local movers = E.db.movers
	local splitMover = movers and (movers.ElvUF_Raid25Mover or movers.ElvUF_Raid10Mover)
	if splitMover then
		if not movers.ElvUF_RaidMover then movers.ElvUF_RaidMover = splitMover end
		movers.ElvUF_Raid10Mover, movers.ElvUF_Raid25Mover = nil, nil
	end

	local skins = E.private.skins
	if type(skins.ace3) == 'table' then
		if skins.ace3.enable ~= nil then skins.ace3Enable = skins.ace3.enable end
		skins.ace3 = nil
	end
	if type(skins.parchmentRemover) == 'table' then
		if skins.parchmentRemover.enable ~= nil then skins.parchmentRemoverEnable = skins.parchmentRemover.enable end
		skins.parchmentRemover = nil
	end
	if skins.blizzard.BlizzardOptions ~= nil then
		skins.blizzard.blizzardOptions, skins.blizzard.BlizzardOptions = skins.blizzard.BlizzardOptions, nil
	end
	if skins.blizzard.WorldStateFrame ~= nil then
		skins.blizzard.worldState, skins.blizzard.WorldStateFrame = skins.blizzard.WorldStateFrame, nil
	end

	for unit, data in next, E.db.nameplates.units do
		local text = data.health and data.health.text
		if text and nameplateHealthFormats[text.format] then
			text.format = nameplateHealthFormats[text.format]
		elseif text and text.format == '' then
			local default = P.nameplates.units[unit]
			text.format = default and default.health.text.format or nil
		end
	end

	if E.db.general.lootRoll.statusBarTexture == 'Clean' then
		E.db.general.lootRoll.statusBarTexture = P.general.lootRoll.statusBarTexture
	end

	if E.db.datatexts.panels.MinimapPanel[1] == 'DurabilityItemLevel' then
		E.db.datatexts.panels.MinimapPanel[1] = 'Durability'
	end

	-- release converts, only one call per version
	if E.db.dbConverted ~= E.version then
		E.db.dbConverted = E.version

		E:DBConvert()
	end

	-- development convert always
	E:DBConvertDev()
end

function E:ConvertActionBarKeybinds()
	for oldcmd, newcmd in pairs({ ELVUIBAR6BUTTON = 'ELVUIBAR2BUTTON', EXTRABAR7BUTTON = 'ELVUIBAR7BUTTON', EXTRABAR8BUTTON = 'ELVUIBAR8BUTTON', EXTRABAR9BUTTON = 'ELVUIBAR9BUTTON', EXTRABAR10BUTTON = 'ELVUIBAR10BUTTON' }) do
		for i = 1, 12 do
			local oldkey, newkey = format('%s%d', oldcmd, i), format('%s%d', newcmd, i)
			for _, key in next, { GetBindingKey(oldkey) } do
				SetBinding(key, newkey)
			end
		end
	end

	local cur = GetCurrentBindingSet()
	if cur and cur > 0 then
		SaveBindings(cur)
	end
end

do
	-- Shamelessly taken from AceDB-3.0 and stripped down by Simpy
	function E:CopyDefaults(dest, src)
		for k, v in pairs(src) do
			if type(v) == 'table' then
				if not rawget(dest, k) then rawset(dest, k, {}) end
				if type(dest[k]) == 'table' then E:CopyDefaults(dest[k], v) end
			elseif rawget(dest, k) == nil then
				rawset(dest, k, v)
			end
		end

		return dest
	end

	function E:RemoveDefaults(db, defaults)
		setmetatable(db, nil)

		for k, v in pairs(defaults) do
			if type(v) == 'table' and type(db[k]) == 'table' then
				E:RemoveDefaults(db[k], v)
				if next(db[k]) == nil then db[k] = nil end
			elseif db[k] == defaults[k] then
				db[k] = nil
			end
		end

		return db
	end
end

local delayedTimer
local delayedFuncs = {}
function E:DelayedUpdate(func, ...)
	delayedFuncs[func] = {...}

	if delayedTimer then return end

	delayedTimer = E:ScheduleTimer(function()
		for f in pairs(delayedFuncs) do
			f(unpack(delayedFuncs[f]))
		end

		wipe(delayedFuncs)
		delayedTimer = nil
	end, 0.05)
end

function E:UpdatePlayerFaction()
	local factionID = _G.C_FactionManager and _G.C_FactionManager.GetOriginalFaction and _G.C_FactionManager.GetOriginalFaction()
	local faction = factionID and _G.PLAYER_FACTION_GROUP and _G.PLAYER_FACTION_GROUP[factionID]
	if not faction or faction == E.myfaction then return end

	E.myfaction = faction
	E.myLocalizedFaction = _G['FACTION_'..strupper(faction)] or E.myLocalizedFaction

	local DT = E:GetModule('DataTexts')
	if DT.Initialized then
		DT:BuildTables()
		DT:ForceUpdate_DataText('Gold')
	end
end

function E:Initialize()
	wipe(E.db)
	wipe(E.global)
	wipe(E.private)

	E.myspec = GetSpecialization()
	E.myguid = UnitGUID('player')

	if type(ElvDB) == 'table' and type(ElvDB.profiles) == 'table' then
		for _, profile in next, ElvDB.profiles do
			E:ConvertLegacyProfile(profile)
		end
	end

	E.data = E.Libs.AceDB:New('ElvDB', E.DF, true)
	E.data.RegisterCallback(E, 'OnProfileChanged', 'StaggeredUpdateAll')
	E.data.RegisterCallback(E, 'OnProfileCopied', 'StaggeredUpdateAll')
	E.data.RegisterCallback(E, 'OnProfileReset', 'OnProfileReset')

	E.charSettings = E.Libs.AceDB:New('ElvPrivateDB', E.privateVars)
	E.charSettings.RegisterCallback(E, 'OnProfileChanged', ReloadUI)
	E.charSettings.RegisterCallback(E, 'OnProfileCopied', ReloadUI)
	E.charSettings.RegisterCallback(E, 'OnProfileReset', 'OnPrivateProfileReset')

	E:UpdateDB()
	E:UIScale()
	E:LoadStaticPopups()

	if not _G.EditModeManagerFrame then
		local warn = CreateFrame('Frame', 'ElvUI_DFUIRequired', UIParent)
		warn:SetFrameStrata('FULLSCREEN_DIALOG')
		warn:SetPoint('CENTER', 0, 120)
		warn:SetSize(720, 120)
		warn:SetTemplate('Transparent')
		local text = warn:CreateFontString(nil, 'OVERLAY')
		text:FontTemplate(nil, 16, 'OUTLINE')
		text:SetPoint('TOPLEFT', 12, -12)
		text:SetPoint('BOTTOMRIGHT', -12, 12)
		text:SetText('|cffff3333ElvUI for Sirus работает только с Dragonflight UI.|r\n\nВ лаунчере откройте Настройки -> Эксперт -> Канал патчей,\nвыберите «Dragonflight UI», обновите клиент и перезапустите игру.')
	end

	if E.OtherAddons.Tukui then
		E:StaticPopup_Show('TUKUI_ELVUI_INCOMPATIBLE')
	else
		E:BuildPrefixValues()
		E:LoadAPI()
		E:LoadCommands()
		E:InitializeModules()

		if _G.C_FactionManager and _G.C_FactionManager.RegisterCallback then
			_G.C_FactionManager.RegisterCallback(function() E:UpdatePlayerFaction() end, true, true)
		end

		E:UpdateMedia()
		E:UpdateDispelColors()
		E:UpdateCustomClassColors()
		E:UpdateCooldownSettings('all')
		E:UpdateFrameTemplates()

		E.initialized = true

		E:Tutorials()

		if E.db.general.tagUpdateRate and (E.db.general.tagUpdateRate ~= P.general.tagUpdateRate) then
			E:TagUpdateRate(E.db.general.tagUpdateRate)
		end

		if E.db.general.smoothingAmount and (E.db.general.smoothingAmount ~= P.general.smoothingAmount) then
			E:SetSmoothingAmount(E.db.general.smoothingAmount)
		end

		if not E.private.install_complete then
			E:Install()
		end

		if format('%.4f', E.version or 0):sub(1, -3) ~= format('%.4f', E.Libs.version or 0):sub(1, -3) then
			E.updateRequestTriggered = true
			E:StaticPopup_Show('UPDATE_REQUEST')
		end

		if GetCVar('scriptProfile') == '1' then
			E:StaticPopup_Show('SCRIPT_PROFILE')
		end

		if E.db.general.loginmessage then
			local msg = format(L["LOGIN_MSG"], E.versionString)

			if Chat.Initialized then -- setup the link
				msg = select(2, Chat:FindURL('CHAT_MSG_DUMMY', msg))
			end

			print(msg)
			print(L["LOGIN_MSG_HELP"])
		end
	end
end
