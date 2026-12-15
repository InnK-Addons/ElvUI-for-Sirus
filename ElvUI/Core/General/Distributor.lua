local E, L, V, P, G = unpack(ElvUI)
local D = E:GetModule('Distributor')
local NP = E:GetModule('NamePlates')
local LibDeflate = E.Libs.Deflate

local _G = _G
local tonumber, type, gsub, pairs, pcall, loadstring, setfenv = tonumber, type, gsub, pairs, pcall, loadstring, setfenv
local strlen, format, split, strmatch, strfind, strsub, gmatch = strlen, format, strsplit, strmatch, strfind, strsub, gmatch

local ReloadUI = ReloadUI
local CreateFrame = CreateFrame
local IsInRaid, UnitInRaid = IsInRaid, UnitInRaid
local IsInGroup, UnitInParty = IsInGroup, UnitInParty
local ACCEPT, CANCEL, YES, NO = ACCEPT, CANCEL, YES, NO
-- GLOBALS: ElvDB, ElvPrivateDB

local EXPORT_PREFIX = '!E1!' -- also in Options StyleFilters
local REQUEST_PREFIX = 'ELVUI_REQUEST'
local REPLY_PREFIX = 'ELVUI_REPLY'
local TRANSFER_PREFIX = 'ELVUI_TRANSFER'
local TRANSFER_LENGTH_PREFIX = 'ELVUI_LENGTH'
local TRANSFER_COMPLETE_PREFIX = 'ELVUI_COMPLETE'

local DEFLATE_TOKEN = 'D'
local DEFLATE_LENGTH = '^'..DEFLATE_TOKEN..'(%d+)$'

local ACECOMMPREFIXES = {
	[TRANSFER_PREFIX.."\001"] = true,
	[TRANSFER_PREFIX.."\002"] = true,
	[TRANSFER_PREFIX.."\003"] = true,
}

-- Set compression
D.CompressLevel = { level = 5 }

-- The active downloads
local Downloads = {}
local Uploads = {}
local Receiving

--Keys that should not be exported
D.blacklistedKeys = {
	profile = {
		gridSize = true,
		general = {
			cropIcon = true,
			numberPrefixStyle = true
		},
		bags = {
			shownBags = true
		}
	},
	private = {},
	global = {
		profileCopy = true,
		general = {
			AceGUI = true,
			UIScale = true,
			locale = true,
			version = true,
			eyefinity = true,
			ultrawide = true,
			allowDistributor = true
		},
		chat = {
			classColorMentionExcludedNames = true
		},
		datatexts = {
			newPanelInfo = true,
			settings = {
				Currencies = {
					tooltipData = true
				}
			}
		},
		nameplates = {
			filters = true
		},
		unitframe = {
			aurafilters = true,
			buffwatch = true,
			newCustomText = true,
		}
	},
}

--Keys that auto or user generated tables.
D.GeneratedKeys = {
	profile = {
		convertPages = true,
		layoutSet = true,
		movers = true,
		actionbar = {
			microbar = {
				hiddenButtons = true
			}
		},
		bags = {
			ignoredItems = true,
			deconstructBlacklist = true,
			lockBlacklist = true
		},
		nameplates = { -- this is supposed to have an 's' because yeah, oh well
			filters = true,
			units = {}
		},
		datatexts = {
			panels = true,
			battlePanel = true
		},
		chat = {
			channelAlerts = {
				CHANNEL = true
			}
		},
		unitframe = {
			filters = {
				buffwatch = true
			},
			units = {} -- required for the scope below for customTexts
		}
	},
	private = {
		theme = true,
		install_complete = true
	},
	global = {
		bags = {
			ignoredItems = true,
			deconstructBlacklist = true,
			lockBlacklist = true
		},
		datatexts = {
			customPanels = true,
			customCurrencies = true
		},
		unitframe = {
			AuraBarColors = true,
			aurafilters = true,
			buffwatch = true
		},
		nameplates = {
			filters = true
		}
	}
}

do
	local units = D.GeneratedKeys.profile.unitframe.units
	for unit in pairs(P.unitframe.units) do
		units[unit] = {customTexts = true}
	end

	units = D.GeneratedKeys.profile.nameplates.units
	for unit in pairs(P.nameplates.units) do
		units[unit] = {customTexts = true}
	end

	for i = 1, 10 do
		D.GeneratedKeys.profile.actionbar['bar'..i] = { paging = true }
	end
end

function D:Initialize()
	D.Initialized = true

	D:UpdateSettings()

	D.StatusBar = CreateFrame('StatusBar', 'ElvUI_Distributor_StatusBar', E.UIParent)
	D.StatusBar:CreateBackdrop()
	D.StatusBar:SetStatusBarTexture(E.media.normTex)
	D.StatusBar:SetStatusBarColor(0.95, 0.15, 0.15)
	D.StatusBar:Size(250, 18)
	D.StatusBar:Hide()

	D.StatusBar.text = D.StatusBar:CreateFontString(nil, 'OVERLAY')
	D.StatusBar.text:FontTemplate()
	D.StatusBar.text:Point('CENTER')

	E:RegisterStatusBar(D.StatusBar)
end

function D:UpdateSettings()
	if E.global.general.allowDistributor then
		D:RegisterComm(REQUEST_PREFIX)
		D:RegisterEvent('CHAT_MSG_ADDON')
	else
		D:UnregisterComm(REQUEST_PREFIX)
		D:UnregisterEvent('CHAT_MSG_ADDON')
	end
end


-- Used to start uploads
function D:Distribute(target, otherServer, dataKey)
	local profileKey, data
	if dataKey == 'global' then
		profileKey = dataKey
		data = ElvDB.global
	elseif dataKey == 'private' then
		profileKey = ElvPrivateDB.profileKeys and ElvPrivateDB.profileKeys[E.mynameRealm]
		data = ElvPrivateDB.profiles[profileKey]
	else
		profileKey = ElvDB.profileKeys and ElvDB.profileKeys[E.mynameRealm]
		data = ElvDB.profiles[profileKey]
	end

	if not data then return end
	data = E:CopyTable({}, data)
	if dataKey == 'global' then
		data = E:RemoveTableDuplicates(data, G, D.GeneratedKeys.global)
		data = E:FilterTableFromBlacklist(data, D.blacklistedKeys.global)
	elseif dataKey == 'private' then
		data = E:RemoveTableDuplicates(data, V, D.GeneratedKeys.private)
		data = E:FilterTableFromBlacklist(data, D.blacklistedKeys.private)
	else
		data = E:RemoveTableDuplicates(data, P, D.GeneratedKeys.profile)
		data = E:FilterTableFromBlacklist(data, D.blacklistedKeys.profile)
	end

	local serialString = D:Serialize(data)
	local length = strlen(serialString)

	local message = format('%s:%d:%s:%s:%s', profileKey, length, target, dataKey or 'profile', DEFLATE_TOKEN)

	Uploads[profileKey] = { serialString = serialString, target = target }

	if otherServer then
		if IsInRaid() and UnitInRaid('target') then
			D:SendCommMessage(REQUEST_PREFIX, message, 'RAID')
		elseif IsInGroup() and UnitInParty('target') then
			D:SendCommMessage(REQUEST_PREFIX, message, 'PARTY')
		else
			E:Print(L["Must be in group with the player if he isn't on the same server as you."])
			return
		end
	else
		D:SendCommMessage(REQUEST_PREFIX, message, 'WHISPER', target)
	end

	D:RegisterComm(REPLY_PREFIX)
	E:StaticPopup_Show('DISTRIBUTOR_WAITING')
end

function D:CHAT_MSG_ADDON(_, prefix, message, _, sender)
	local download = ACECOMMPREFIXES[prefix] and Downloads[sender]
	if not download then return end

	local cur, max = strlen(message), download.length
	local current = download.current + cur
	if current > max then current = max end
	download.current = current

	D.StatusBar:SetValue(current)
end

local function UploadProgress(_, sent, total)
	if not (total and total > 0) then return end

	D.StatusBar:SetValue(sent)

	if sent >= total then
		E:StaticPopupSpecial_Hide(D.StatusBar)
	end
end

function D:OnCommReceived(prefix, msg, dist, sender)
	if prefix == REQUEST_PREFIX then
		local profile, length, sendTo, dataKey, deflate = split(':', msg)
		if dist ~= 'WHISPER' and sendTo ~= E.myname then return end

		if Receiving then
			D:SendCommMessage(REPLY_PREFIX, profile..':NO', dist, sender)

			return
		end

		local textString
		if dataKey == 'global' then
			textString = format(L["%s is attempting to share the Global Profile with you. Would you like to accept the request?"], sender)
		elseif dataKey == 'private' then
			textString = format(L["%s is attempting to share the Private Profile (%s) with you. Would you like to accept the request?"], sender, profile)
		elseif dataKey == 'profile' then
			textString = format(L["%s is attempting to share the Profile (%s) with you. Would you like to accept the request?"], sender, profile)
		end

		if not textString then return end

		local deflateLength = deflate and tonumber(strmatch(deflate, DEFLATE_LENGTH))
		local useDeflate = deflateLength ~= nil or deflate == DEFLATE_TOKEN
		local transferLength = deflateLength or tonumber(length)

		local response = E.PopupDialogs.DISTRIBUTOR_RESPONSE
		response.text = textString
		response.OnAccept = function()
			Receiving = sender

			D.StatusBar:SetMinMaxValues(0, transferLength)
			D.StatusBar:SetValue(0)
			D.StatusBar.text:SetFormattedText(L["Data From: %s"], sender)
			E:StaticPopupSpecial_Show(D.StatusBar)
			D:SendCommMessage(REPLY_PREFIX, (useDeflate and format('%s:YES:%s', profile, DEFLATE_TOKEN)) or (profile..':YES'), dist, sender)
		end
		response.OnCancel = function()
			D:SendCommMessage(REPLY_PREFIX, profile..':NO', dist, sender)
		end

		E:StaticPopup_Show('DISTRIBUTOR_RESPONSE')

		Downloads[sender] = {
			current = 0,
			length = transferLength,
			profile = profile,
			dataKey = dataKey,
			deflate = useDeflate
		}

		D:RegisterComm(TRANSFER_PREFIX)
		D:RegisterComm(TRANSFER_LENGTH_PREFIX)
	elseif prefix == REPLY_PREFIX then
		D:UnregisterComm(REPLY_PREFIX)
		E:StaticPopup_Hide('DISTRIBUTOR_WAITING')

		local profileKey, response, deflate = split(':', msg)
		local upload = Uploads[profileKey]
		if upload and response == 'YES' then
			D:RegisterComm(TRANSFER_COMPLETE_PREFIX)

			local transferString, deflated = upload.serialString, false
			if deflate == DEFLATE_TOKEN then
				local compressed = LibDeflate:CompressDeflate(transferString, D.CompressLevel)
				local encoded = compressed and LibDeflate:EncodeForWoWAddonChannel(compressed)

				if encoded then
					transferString, deflated = encoded, true
				end
			end

			local transferLength = strlen(transferString)

			D.StatusBar:SetMinMaxValues(0, transferLength)
			D.StatusBar:SetValue(0)
			D.StatusBar.text:SetFormattedText(L["Data To: %s"], upload.target)
			E:StaticPopupSpecial_Show(D.StatusBar)

			D:SendCommMessage(TRANSFER_LENGTH_PREFIX, (deflated and format('%s%d', DEFLATE_TOKEN, transferLength)) or format('%d', transferLength), dist, upload.target)
			D:SendCommMessage(TRANSFER_PREFIX, transferString, dist, upload.target, 'BULK', UploadProgress)
		else
			E:StaticPopup_Show('DISTRIBUTOR_REQUEST_DENIED')
		end

		Uploads[profileKey] = nil
	elseif prefix == TRANSFER_LENGTH_PREFIX then
		local download = Downloads[sender]
		if not download then return end

		local deflateLength = tonumber(strmatch(msg, DEFLATE_LENGTH))
		local transferLength = deflateLength or tonumber(msg)
		if not transferLength then return end

		download.deflate = deflateLength ~= nil
		download.length = transferLength
		download.current = 0

		D.StatusBar:SetMinMaxValues(0, transferLength)
		D.StatusBar:SetValue(0)
	elseif prefix == TRANSFER_PREFIX then
		D:UnregisterComm(TRANSFER_PREFIX)
		D:UnregisterComm(TRANSFER_LENGTH_PREFIX)
		E:StaticPopupSpecial_Hide(D.StatusBar)

		Receiving = nil

		local download, success, data = Downloads[sender]
		local profileKey = download and download.profile
		if profileKey then -- verify sender first before trying to handle the msg
			local serialString = msg
			if download.deflate then
				local decoded = LibDeflate:DecodeForWoWAddonChannel(msg)
				serialString = decoded and LibDeflate:DecompressDeflate(decoded)
			end

			if serialString then
				success, data = D:Deserialize(serialString)
			end
		end

		if success and type(data) == 'table' then
			local textString = format(L["Profile download complete from %s, would you like to load the profile %s now?"], sender, profileKey)

			local confirm = E.PopupDialogs.DISTRIBUTOR_CONFIRM

			if download.dataKey == 'global' then
				textString = format(L["Download complete from %s, would you like to apply changes now?"], sender)
			elseif (download.dataKey == 'private' and ElvPrivateDB.profiles[profileKey]) or (download.dataKey == 'profile' and ElvDB.profiles[profileKey]) then
				textString = format(L["Profile download complete from %s, but the profile %s already exists. Change the name or else it will overwrite the existing profile."], sender, profileKey)

				confirm.text = textString
				confirm.button1 = ACCEPT
				confirm.button2 = nil
				confirm.hasEditBox = 1
				confirm.editBoxWidth = 350
				confirm.maxLetters = 127
				confirm.timeout = 0
				confirm.exclusive = 1
				confirm.preferredIndex = 3

				confirm.OnAccept = function(frame)
					local name = frame.editBox:GetText()
					D:SetImportedProfile(download.dataKey, (name ~= '' and name) or profileKey, data, true)

					Downloads[sender] = nil
				end
				confirm.OnShow = function(frame)
					frame.editBox:SetText(profileKey)
					frame.editBox:SetFocus()
				end
				confirm.OnCancel = nil

				E:StaticPopup_Show('DISTRIBUTOR_CONFIRM')
				D:SendCommMessage(TRANSFER_COMPLETE_PREFIX, 'COMPLETE', dist, sender)

				return
			end

			confirm.text = textString
			confirm.button1 = YES
			confirm.button2 = NO
			confirm.hasEditBox = nil
			confirm.editBoxWidth = nil
			confirm.maxLetters = nil
			confirm.timeout = nil
			confirm.exclusive = nil
			confirm.preferredIndex = nil

			confirm.OnAccept = function()
				D:SetImportedProfile(download.dataKey, profileKey, data, true)

				Downloads[sender] = nil
			end
			confirm.OnShow = nil
			confirm.OnCancel = function()
				Downloads[sender] = nil
			end

			E:StaticPopup_Show('DISTRIBUTOR_CONFIRM')
			D:SendCommMessage(TRANSFER_COMPLETE_PREFIX, 'COMPLETE', dist, sender)
		else
			E:StaticPopup_Show('DISTRIBUTOR_FAILED')
			D:SendCommMessage(TRANSFER_COMPLETE_PREFIX, 'FAILED', dist, sender)
		end
	elseif prefix == TRANSFER_COMPLETE_PREFIX then
		D:UnregisterComm(TRANSFER_COMPLETE_PREFIX)
		E:StaticPopupSpecial_Hide(D.StatusBar)

		if msg == 'COMPLETE' then
			E:StaticPopup_Show('DISTRIBUTOR_SUCCESS')
		else
			E:StaticPopup_Show('DISTRIBUTOR_FAILED')
		end
	end
end

function D:KeepFilterNames(data, group, list, names)
	local parent = data[group] or {}
	local filters = parent[list] or {}
	for name in pairs(names) do
		if filters[name] == nil then
			filters[name] = {}
		end
	end

	parent[list] = filters
	data[group] = parent
end

function D:GetProfileData(dataType, dataKey, keepNames)
	if not dataType or type(dataType) ~= 'string' then return end

	local profileData, profileKey = {}
	if dataType == 'profile' then
		--Copy current profile data
		profileKey = dataKey or (ElvDB.profileKeys and ElvDB.profileKeys[E.mynameRealm])

		local data = ElvDB.profiles[profileKey]
		if not data then return end -- bad dataKey

		profileData = E:CopyTable(profileData, data)

		--This table will also hold all default values, not just the changed settings.
		--This makes the table huge, and will cause the WoW client to lock up for several seconds.
		--We compare against the default table and remove all duplicates from our table. The table is now much smaller.
		profileData = E:RemoveTableDuplicates(profileData, P, D.GeneratedKeys.profile)
		profileData = E:FilterTableFromBlacklist(profileData, D.blacklistedKeys.profile)
	elseif dataType == 'private' then
		local privateKey = ElvPrivateDB.profileKeys and ElvPrivateDB.profileKeys[E.mynameRealm]
		profileData = E:CopyTable(profileData, ElvPrivateDB.profiles[privateKey])
		profileData = E:RemoveTableDuplicates(profileData, V, D.GeneratedKeys.private)
		profileData = E:FilterTableFromBlacklist(profileData, D.blacklistedKeys.private)
		profileKey = 'private'
	elseif dataType == 'global' then
		profileData = E:CopyTable(profileData, ElvDB.global)
		profileData = E:RemoveTableDuplicates(profileData, G, D.GeneratedKeys.global)
		profileData = E:FilterTableFromBlacklist(profileData, D.blacklistedKeys.global)
		profileKey = 'global'
	elseif dataType == 'filters' then
		profileData.unitframe = {}
		profileData.unitframe.aurafilters = E:CopyTable({}, ElvDB.global.unitframe.aurafilters)
		profileData.unitframe.buffwatch = E:CopyTable({}, ElvDB.global.unitframe.buffwatch)
		profileData = E:RemoveTableDuplicates(profileData, G, D.GeneratedKeys.global)
		profileKey = 'filters'

		if keepNames then
			D:KeepFilterNames(profileData, 'unitframe', 'aurafilters', ElvDB.global.unitframe.aurafilters)
			D:KeepFilterNames(profileData, 'unitframe', 'buffwatch', ElvDB.global.unitframe.buffwatch)
		end
	elseif dataType == 'styleFilters' then
		profileKey = 'styleFilters'
		profileData.nameplates = {}
		profileData.nameplates.filters = E:CopyTable({}, ElvDB.global.nameplates.filters)
		NP:StyleFilterClearDefaults(profileData.nameplates.filters)
		profileData = E:RemoveTableDuplicates(profileData, G, D.GeneratedKeys.global)

		if keepNames then
			D:KeepFilterNames(profileData, 'nameplates', 'filters', ElvDB.global.nameplates.filters)
		end
	end

	return profileKey, profileData
end

function D:GetProfileExport(dataType, dataKey, dataFormat)
	local profileKey, profileData = D:GetProfileData(dataType, dataKey, dataFormat ~= 'luaPlugin')
	if not profileKey or not profileData or (profileData and type(profileData) ~= 'table') then return end

	local profileExport
	if dataFormat == 'text' then
		local serialString = D:Serialize(profileData)
		local exportString = D:CreateProfileExport(dataType, profileKey, serialString)
		local compressedData = LibDeflate:CompressDeflate(exportString, D.CompressLevel)
		local printableString = LibDeflate:EncodeForPrint(compressedData)
		profileExport = printableString and format('%s%s', EXPORT_PREFIX, printableString) or nil
	elseif dataFormat == 'luaTable' then
		local exportString = E:TableToLuaString(profileData)
		profileExport = D:CreateProfileExport(dataType, profileKey, exportString)
	elseif dataFormat == 'luaPlugin' then
		profileExport = E:ProfileTableToPluginFormat(profileData, dataType)
	end

	return profileKey, profileExport
end

function D:CreateProfileExport(dataType, dataKey, dataString)
	return (dataType == 'profile' and format('%s::%s::%s', dataString, dataType, dataKey)) or (dataType and format('%s::%s', dataString, dataType))
end

function D:GetImportStringType(dataString)
	return (strmatch(dataString, '^%s*'..EXPORT_PREFIX) and 'Deflate') or (strmatch(dataString, '^%s*{') and 'Table') or ''
end

local function SplitProfileInfo(profileInfo)
	local profileType, profileKey = strmatch(profileInfo, '^(.-)::(.+)$')
	return profileType or profileInfo, profileKey
end

local function IsDataTable(str)
	local pos = 1
	while true do
		local start, _, char = strfind(str, '(["\'%[%-])', pos)
		local code = strsub(str, pos, (start or 0) - 1)
		if strfind(code, '[%(:]') then return end

		for word in gmatch(code, '%f[%w_][%a_][%w_]*') do
			if word ~= 'true' and word ~= 'false' and word ~= 'nil' then return end
		end

		if not start then return true end

		if char == '-' then
			if strsub(str, start + 1, start + 1) == '-' then return end
			pos = start + 1
		elseif char == '[' then
			local level = strmatch(str, '^%[(=*)%[', start)
			if level then
				local _, stop = strfind(str, ']'..level..']', start, true)
				if not stop then return end
				pos = stop + 1
			else
				pos = start + 1
			end
		else
			local stop = start + 1
			while true do
				local found, _, hit = strfind(str, '([\\\n\r'..char..'])', stop)
				if not found or hit == '\n' or hit == '\r' then return end
				if hit == char then
					pos = found + 1
					break
				end
				stop = found + 2
			end
		end
	end
end

function D:Decode(dataString)
	local stringType = D:GetImportStringType(dataString)
	local profileInfo, profileType, profileKey, profileData

	if stringType == 'Deflate' then
		local data = gsub(gsub(dataString, '%s', ''), '^'..EXPORT_PREFIX, '')
		local decodedData = LibDeflate:DecodeForPrint(data)
		local decompressed = decodedData and LibDeflate:DecompressDeflate(decodedData)

		if not decompressed then
			E:Print('Error decompressing data.')
			return
		end

		local serializedData, success
		serializedData, profileInfo = strmatch(decompressed, '^(.-)%^%^::(.*)$') -- '^^' indicates the end of the AceSerializer string

		if not profileInfo then
			E:Print('Error importing profile. String is invalid or corrupted!')
			return
		end

		serializedData = format('%s%s', serializedData, '^^') --Add back the AceSerializer terminator
		profileType, profileKey = SplitProfileInfo(profileInfo)
		success, profileData = D:Deserialize(serializedData)

		if not success then
			E:Print('Error deserializing:', profileData)
			return
		end
	elseif stringType == 'Table' then
		local profileDataAsString
		profileDataAsString, profileInfo = strmatch(dataString, '^(.*)}::(profile::.*)$') -- '}::' indicates the end of the table
		if not profileInfo then
			profileDataAsString, profileInfo = strmatch(dataString, '^(.*)}::(.-)$')
		end

		if not profileInfo then
			E:Print('Error extracting profile info. Invalid import string!')
			return
		end

		if not profileDataAsString then
			E:Print('Error extracting profile data. Invalid import string!')
			return
		end

		profileDataAsString = format('%s%s', profileDataAsString, '}') --Add back the missing '}'
		profileDataAsString = gsub(profileDataAsString, '\124\124', '\124') --Remove escape pipe characters
		profileType, profileKey = SplitProfileInfo(profileInfo)

		local profileMessage
		local profileToTable = IsDataTable(profileDataAsString) and loadstring(format('%s %s', 'return', profileDataAsString))
		if profileToTable then
			setfenv(profileToTable, {})
			profileMessage, profileData = pcall(profileToTable)
		end

		if not profileMessage or type(profileData) ~= 'table' then
			E:Print('Error converting lua string to table:', profileData)
			return
		end
	end

	return profileType, profileKey, profileData
end

local function ReplaceImported(current, defaults, imported, base)
	if type(imported) ~= 'table' then return end

	for name, data in pairs(imported) do
		current[name] = E:CopyTable(E:CopyTable({}, defaults[name] or base), data)
	end
end

function D:SetImportedProfile(dataType, dataKey, dataProfile, force)
	if dataType == 'profile' then
		local profileData = E:FilterTableFromBlacklist(dataProfile, D.blacklistedKeys.profile) --Remove unwanted options from import
		E:ConvertLegacyProfile(profileData)
		if not ElvDB.profiles[dataKey] or force then
			if force and E.data.keys.profile == dataKey then
				--Overwriting an active profile doesn't update when calling SetProfile
				--So make it look like we use a different profile
				E.data.keys.profile = dataKey..'_Temp'
			end

			ElvDB.profiles[dataKey] = profileData

			--Calling SetProfile will now update all settings correctly
			E.data:SetProfile(dataKey)
		else
			E:StaticPopup_Show('IMPORT_PROFILE_EXISTS', nil, nil, { profileKey = dataKey, profileType = dataType, profileData = profileData })
		end
	elseif dataType == 'private' then
		local privateKey = dataKey or E.charSettings:GetCurrentProfile()
		local profileData = E:FilterTableFromBlacklist(dataProfile, D.blacklistedKeys.private) --Remove unwanted options from import
		if privateKey == E.charSettings:GetCurrentProfile() then
			E.charSettings:ResetProfile(nil, true)
			E:CopyTable(E.private, profileData)
		else
			ElvPrivateDB.profiles[privateKey] = profileData
		end

		E.db.dbConverted = nil
		E:StaticPopup_Show('IMPORT_RL', nil, nil, privateKey)
	elseif dataType == 'global' then
		local profileData = E:FilterTableFromBlacklist(dataProfile, D.blacklistedKeys.global) --Remove unwanted options from import
		E:CopyTable(ElvDB.global, E:FilterTableFromBlacklist(E:CopyTable({}, G), D.blacklistedKeys.global))
		E:CopyTable(ElvDB.global, profileData)
		E.db.dbConverted = nil
		E:StaggeredUpdateAll()
	elseif dataType == 'filters' then
		local data = dataProfile.unitframe or {}
		ReplaceImported(ElvDB.global.unitframe.aurafilters, G.unitframe.aurafilters, data.aurafilters, { spells = {} })
		ReplaceImported(ElvDB.global.unitframe.buffwatch, G.unitframe.buffwatch, data.buffwatch)
		E.db.dbConverted = nil
		E:StaggeredUpdateAll()
	elseif dataType == 'styleFilters' then
		local data = dataProfile.nameplates or dataProfile.nameplate or {}
		ReplaceImported(ElvDB.global.nameplates.filters, G.nameplates.filters, data.filters)
		NP:StyleFilterInitialize()
		E:UpdateNamePlates()
	else
		return
	end

	return true
end

function D:ExportProfile(dataType, dataKey, dataFormat) -- dataKey can be nil
	if not dataType or not dataFormat then
		E:Print('Bad argument to "ExportProfile" (string expected)')
		return
	end

	return D:GetProfileExport(dataType, dataKey, dataFormat)
end

function D:ImportProfile(dataString)
	local profileType, profileKey, profileData = D:Decode(dataString)
	if not profileData or type(profileData) ~= 'table' then
		E:Print('Error: something went wrong when converting string to table!')
		return
	end

	if profileType ~= 'profile' or profileKey then
		return D:SetImportedProfile(profileType, profileType ~= 'private' and profileKey or nil, profileData)
	end
end

E.PopupDialogs.DISTRIBUTOR_SUCCESS = {
	text = L["Your profile was successfully recieved by the player."],
	whileDead = 1,
	hideOnEscape = 1,
	button1 = _G.OKAY,
}

E.PopupDialogs.DISTRIBUTOR_WAITING = {
	text = L["Profile request sent. Waiting for response from player."],
	whileDead = 1,
	hideOnEscape = 1,
	timeout = 20,
}

E.PopupDialogs.DISTRIBUTOR_REQUEST_DENIED = {
	text = L["Request was denied by user."],
	whileDead = 1,
	hideOnEscape = 1,
	button1 = _G.OKAY,
}

E.PopupDialogs.DISTRIBUTOR_FAILED = {
	text = L["Lord! It's a miracle! The download up and vanished like a fart in the wind! Try Again!"],
	whileDead = 1,
	hideOnEscape = 1,
	button1 = _G.OKAY,
}

E.PopupDialogs.DISTRIBUTOR_RESPONSE = {
	button1 = ACCEPT,
	button2 = CANCEL,
	timeout = 30,
	whileDead = 1,
	hideOnEscape = 1
}

E.PopupDialogs.DISTRIBUTOR_CONFIRM = {
	whileDead = 1,
	hideOnEscape = 1
}

E.PopupDialogs.IMPORT_PROFILE_EXISTS = {
	text = L["The profile you tried to import already exists. Choose a new name or accept to overwrite the existing profile."],
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = 1,
	editBoxWidth = 350,
	maxLetters = 127,
	OnAccept = function(frame, data)
		D:SetImportedProfile(data.profileType, frame.editBox:GetText(), data.profileData, true)
	end,
	EditBoxOnTextChanged = function(frame)
		frame:GetParent().button1:SetEnabled(frame:GetText() ~= '')
	end,
	OnShow = function(frame, data)
		frame.editBox:SetText(data.profileKey)
		frame.editBox:SetFocus()
	end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = true,
	preferredIndex = 3
}

E.PopupDialogs.IMPORT_RL = {
	text = L["You have imported settings which may require a UI reload to take effect. Reload now?"],
	button1 = ACCEPT,
	button2 = CANCEL,
	OnAccept = function(_, privateKey)
		if privateKey and privateKey ~= E.charSettings:GetCurrentProfile() then
			E.charSettings:SetProfile(privateKey)
		else
			ReloadUI()
		end
	end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = false,
	preferredIndex = 3
}

E:RegisterModule(D:GetName())