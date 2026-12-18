local E, L, V = unpack(ElvUI)
local S = E:GetModule("Skins")
local LSM = E.Libs.LSM

local _G = _G
local select, next, ipairs, pairs, tonumber = select, next, ipairs, pairs, tonumber
local abs, floor, max, min = math.abs, math.floor, math.max, math.min
local find, format, gmatch, lower, sub, trim = string.find, string.format, string.gmatch, string.lower, string.sub, string.trim
local tinsert, tremove, sort, wipe = table.insert, table.remove, table.sort, table.wipe
local gsub = string.gsub
local CreateFrame = CreateFrame

local GearManagerDialog = GearManagerDialog
local GetAttackPowerForStat = GetAttackPowerForStat
local GetBlockChance = GetBlockChance
local GetCombatRating = GetCombatRating
local GetCombatRatingBonus = GetCombatRatingBonus
local GetCompanionCooldown = GetCompanionCooldown
local GetCompanionInfo = GetCompanionInfo
local GetCritChance = GetCritChance
local GetCritChanceFromAgility = GetCritChanceFromAgility
local GetCurrentTitle = GetCurrentTitle
local GetCursorPosition = GetCursorPosition
local GetDodgeChance = GetDodgeChance
local GetEquipmentSetInfo = GetEquipmentSetInfo
local GetEquipmentSetInfoByName = GetEquipmentSetInfoByName
local GetInventorySlotInfo = GetInventorySlotInfo
local GetMaxCombatRatingBonus = GetMaxCombatRatingBonus
local GetNumCompanions = GetNumCompanions
local GetNumEquipmentSets = GetNumEquipmentSets
local GetNumTitles = GetNumTitles
local GetParryChance = GetParryChance
local GetScreenHeightScale = GetScreenHeightScale
local GetShieldBlock = GetShieldBlock
local GetSpellCritChanceFromIntellect = GetSpellCritChanceFromIntellect
local GetTitleName = GetTitleName
local GetUnitHealthModifier = GetUnitHealthModifier
local GetUnitHealthRegenRateFromSpirit = GetUnitHealthRegenRateFromSpirit
local GetUnitManaRegenRateFromSpirit = GetUnitManaRegenRateFromSpirit
local GetUnitMaxHealthModifier = GetUnitMaxHealthModifier
local GetUnitPowerModifier = GetUnitPowerModifier

local IsTitleKnown = IsTitleKnown
local PlaySound = PlaySound
local UnitAttackSpeed = UnitAttackSpeed
local UnitClass = UnitClass
local UnitDamage = UnitDamage
local UnitHasMana = UnitHasMana

local UnitLevel = UnitLevel
local UnitRace = UnitRace
local UnitResistance = UnitResistance
local UnitStat = UnitStat

local GetItemInfo = GetItemInfo
local IsEquippedItem = IsEquippedItem
local GetNumFactions = GetNumFactions
local GetPetHappiness = GetPetHappiness
local HasPetUI = HasPetUI
local UnitFactionGroup = UnitFactionGroup
local hooksecurefunc = hooksecurefunc

local CharacterRangedDamageFrame_OnEnter = CharacterRangedDamageFrame_OnEnter
local CharacterSpellCritChance_OnEnter = CharacterSpellCritChance_OnEnter
local CooldownFrame_SetTimer = CooldownFrame_SetTimer
local GameTooltip_Hide = GameTooltip_Hide
local GearManagerDialogSaveSet_OnClick = GearManagerDialogSaveSet_OnClick

local PaperDollFrame_ClearIgnoredSlots = PaperDollFrame_ClearIgnoredSlots
local PaperDollFrame_SetArmor = PaperDollFrame_SetArmor
local PaperDollFrame_SetAttackPower = PaperDollFrame_SetAttackPower
local PaperDollFrame_SetAttackSpeed = PaperDollFrame_SetAttackSpeed
local PaperDollFrame_SetDamage = PaperDollFrame_SetDamage
local PaperDollFrame_SetDefense = PaperDollFrame_SetDefense
local PaperDollFrame_SetExpertise = PaperDollFrame_SetExpertise
local PaperDollFrame_SetManaRegen = PaperDollFrame_SetManaRegen
local PaperDollFrame_SetRangedAttackPower = PaperDollFrame_SetRangedAttackPower
local PaperDollFrame_SetRangedAttackSpeed = PaperDollFrame_SetRangedAttackSpeed
local PaperDollFrame_SetRangedCritChance = PaperDollFrame_SetRangedCritChance
local PaperDollFrame_SetRangedDamage = PaperDollFrame_SetRangedDamage
local PaperDollFrame_SetSpellBonusHealing = PaperDollFrame_SetSpellBonusHealing
local PaperDollFrame_SetSpellCritChance = PaperDollFrame_SetSpellCritChance
local PaperDollFrame_SetSpellHaste = PaperDollFrame_SetSpellHaste
local PetPaperDollFrameCompanionFrame = PetPaperDollFrameCompanionFrame
local PetPaperDollFrame_FindCompanionIndex = PetPaperDollFrame_FindCompanionIndex
local ARMOR_PER_AGILITY = ARMOR_PER_AGILITY
local BLOCK_CHANCE = BLOCK_CHANCE
local BLOCK_PER_STRENGTH = BLOCK_PER_STRENGTH
local CR_BLOCK = CR_BLOCK
local CR_BLOCK_TOOLTIP = CR_BLOCK_TOOLTIP
local CR_CRIT_MELEE = CR_CRIT_MELEE
local CR_CRIT_MELEE_TOOLTIP = CR_CRIT_MELEE_TOOLTIP
local CR_CRIT_TAKEN_MELEE = CR_CRIT_TAKEN_MELEE
local CR_CRIT_TAKEN_RANGED = CR_CRIT_TAKEN_RANGED
local CR_CRIT_TAKEN_SPELL = CR_CRIT_TAKEN_SPELL
local CR_DODGE = CR_DODGE
local CR_DODGE_TOOLTIP = CR_DODGE_TOOLTIP
local CR_HIT_MELEE = CR_HIT_MELEE
local CR_HIT_RANGED = CR_HIT_RANGED
local CR_HIT_SPELL = CR_HIT_SPELL
local CR_PARRY = CR_PARRY
local CR_PARRY_TOOLTIP = CR_PARRY_TOOLTIP
local DAMAGE_PER_SECOND = DAMAGE_PER_SECOND

local DODGE_CHANCE = DODGE_CHANCE
local FONT_COLOR_CODE_CLOSE = FONT_COLOR_CODE_CLOSE
local GREEN_FONT_COLOR = GREEN_FONT_COLOR
local GREEN_FONT_COLOR_CODE = GREEN_FONT_COLOR_CODE
local HEALTH_PER_STAMINA = HEALTH_PER_STAMINA
local HIGHLIGHT_FONT_COLOR_CODE = HIGHLIGHT_FONT_COLOR_CODE
local MANA_PER_INTELLECT = MANA_PER_INTELLECT
local MANA_REGEN_FROM_SPIRIT = MANA_REGEN_FROM_SPIRIT
local MAX_EQUIPMENT_SETS_PER_PLAYER = MAX_EQUIPMENT_SETS_PER_PLAYER
local MELEE_CRIT_CHANCE = MELEE_CRIT_CHANCE
local NONE = NONE
local NORMAL_FONT_COLOR = NORMAL_FONT_COLOR
local PAPERDOLLFRAME_TOOLTIP_FORMAT = PAPERDOLLFRAME_TOOLTIP_FORMAT
local PARRY_CHANCE = PARRY_CHANCE
local PET_BONUS_TOOLTIP_INTELLECT = PET_BONUS_TOOLTIP_INTELLECT
local PET_BONUS_TOOLTIP_RESISTANCE = PET_BONUS_TOOLTIP_RESISTANCE
local PET_BONUS_TOOLTIP_STAMINA = PET_BONUS_TOOLTIP_STAMINA
local RAID_CLASS_COLORS = RAID_CLASS_COLORS
local RED_FONT_COLOR_CODE = RED_FONT_COLOR_CODE
local RESILIENCE_CRIT_CHANCE_TO_CONSTANT_DAMAGE_REDUCTION_MULTIPLIER = RESILIENCE_CRIT_CHANCE_TO_CONSTANT_DAMAGE_REDUCTION_MULTIPLIER
local RESILIENCE_CRIT_CHANCE_TO_DAMAGE_REDUCTION_MULTIPLIER = RESILIENCE_CRIT_CHANCE_TO_DAMAGE_REDUCTION_MULTIPLIER
local RESILIENCE_TOOLTIP = RESILIENCE_TOOLTIP
local RESISTANCE_EXCELLENT = RESISTANCE_EXCELLENT
local RESISTANCE_FAIR = RESISTANCE_FAIR
local RESISTANCE_GOOD = RESISTANCE_GOOD
local RESISTANCE_NONE = RESISTANCE_NONE
local RESISTANCE_POOR = RESISTANCE_POOR
local RESISTANCE_TOOLTIP_SUBTEXT = RESISTANCE_TOOLTIP_SUBTEXT
local RESISTANCE_VERYGOOD = RESISTANCE_VERYGOOD
local STAT_ATTACK_POWER = STAT_ATTACK_POWER
local STAT_BLOCK = STAT_BLOCK
local STAT_BLOCK_TOOLTIP = STAT_BLOCK_TOOLTIP
local STAT_DODGE = STAT_DODGE
local STAT_FORMAT = STAT_FORMAT
local STAT_PARRY = STAT_PARRY
local STAT_RESILIENCE = STAT_RESILIENCE


local C_PlayerInfo = C_PlayerInfo

local SCROLL_WIDTH_SIRUS_STATS = 145
local SCROLL_WIDTH_SIRUS_STATS_CHILD = 245

local STATCATEGORY_MOVING_INDENT = 4
local MOVING_STAT_CATEGORY

local PAPERDOLL_SIDEBARS = {
	{
		name = L["Character Stats"],
		frame = "CharacterStatsPane",
		icon = nil,
		texCoords = {0.109375, 0.890625, 0.09375, 0.90625}
	},
	{
		name = L["Titles"],
		frame = "PaperDollTitlesPane",
		icon = "Interface\\PaperDollInfoFrame\\PaperDollSidebarTabs",
		texCoords = {0.01562500, 0.53125000, 0.32421875, 0.46093750}
	},
	{
		name = L["Equipment Manager"],
		frame = "PaperDollEquipmentManagerPane",
		icon = "Interface\\PaperDollInfoFrame\\PaperDollSidebarTabs",
		texCoords = {0.01562500, 0.53125000, 0.46875000, 0.60546875}
	}
}

V.character = V.character or {}
V.character.character = V.character.character or {}
V.character.character.player = V.character.character.player or {}
V.character.character.player.STRENGTHEN = false

local PAPERDOLL_STATINFO = {
	["STRENGTHEN1"] = {
		updateFunc = function(statFrame, unit) S:StrengthenStat(statFrame, unit, 1) end
	},
	["STRENGTHEN2"] = {
		updateFunc = function(statFrame, unit) S:StrengthenStat(statFrame, unit, 2) end
	},
	["STRENGTHEN3"] = {
		updateFunc = function(statFrame, unit) S:StrengthenStat(statFrame, unit, 3) end
	},
	["STRENGTHEN4"] = {
		updateFunc = function(statFrame, unit) S:StrengthenStat(statFrame, unit, 4) end
	},
	["STRENGTHEN5"] = {
		updateFunc = function(statFrame, unit) S:StrengthenStat(statFrame, unit, 5) end
	},
	["STRENGTHEN6"] = {
		updateFunc = function(statFrame, unit) S:StrengthenStat(statFrame, unit, 6) end
	},
	["STRENGTHEN7"] = {
		updateFunc = function(statFrame, unit) S:StrengthenStat(statFrame, unit, 7) end
	},

	["STRENGTH"] = {
		updateFunc = function(statFrame, unit) S:SetStat(statFrame, unit, 1) end
	},
	["AGILITY"] = {
		updateFunc = function(statFrame, unit) S:SetStat(statFrame, unit, 2) end
	},
	["STAMINA"] = {
		updateFunc = function(statFrame, unit) S:SetStat(statFrame, unit, 3) end
	},
	["INTELLECT"] = {
		updateFunc = function(statFrame, unit) S:SetStat(statFrame, unit, 4) end
	},
	["SPIRIT"] = {
		updateFunc = function(statFrame, unit) S:SetStat(statFrame, unit, 5) end
	},

	["MELEE_DAMAGE"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetDamage(statFrame, unit) end,
		updateFunc2 = function(statFrame) CharacterDamageFrame_OnEnter(statFrame) end
	},
	["MELEE_DPS"] = {
		updateFunc = function(statFrame, unit) S:SetMeleeDPS(statFrame, unit) end
	},
	["MELEE_AP"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetAttackPower(statFrame, unit) end
	},
	["MELEE_ATTACKSPEED"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetAttackSpeed(statFrame, unit) end
	},
	["HITCHANCE"] = {
		updateFunc = function(statFrame) PaperDollFrame_SetRating(statFrame, CR_HIT_MELEE) end
	},
	["CRITCHANCE"] = {
		updateFunc = function(statFrame, unit) S:SetMeleeCritChance(statFrame, unit) end
	},
	["EXPERTISE"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetExpertise(statFrame, unit) end
	},

	["RANGED_COMBAT1"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetRangedDamage(statFrame, unit) end,
		updateFunc2 = function(statFrame) CharacterRangedDamageFrame_OnEnter(statFrame) end
	},
	["RANGED_COMBAT2"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetRangedAttackSpeed(statFrame, unit) end
	},
	["RANGED_COMBAT3"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetRangedAttackPower(statFrame, unit) end
	},
	["RANGED_COMBAT4"] = {
		updateFunc = function(statFrame) PaperDollFrame_SetRating(statFrame, CR_HIT_RANGED) end
	},
	["RANGED_COMBAT5"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetRangedCritChance(statFrame, unit) end
	},

	["SPELL_COMBAT1"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetSpellBonusDamage(statFrame, unit) end,
		updateFunc2 = function(statFrame) CharacterSpellBonusDamage_OnEnter(statFrame) end
	},
	["SPELL_COMBAT2"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetSpellBonusHealing(statFrame, unit) end
	},
	["SPELL_COMBAT3"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetRating(statFrame, CR_HIT_SPELL) end
	},
	["SPELL_COMBAT4"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetSpellCritChance(statFrame, unit) end,
		updateFunc2 = function(statFrame) CharacterSpellCritChance_OnEnter(statFrame) end
	},
	["SPELL_COMBAT5"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetSpellHaste(statFrame, unit) end
	},
	["SPELL_COMBAT6"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetManaRegen(statFrame, unit) end
	},

	["DEFENSES1"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetArmor(statFrame, unit) end
	},
	["DEFENSES2"] = {
		updateFunc = function(statFrame, unit) PaperDollFrame_SetDefense(statFrame, unit) end
	},
	["DEFENSES3"] = {
		updateFunc = function(statFrame, unit) S:SetDodge(statFrame, unit) end
	},
	["DEFENSES4"] = {
		updateFunc = function(statFrame, unit) S:SetParry(statFrame, unit) end
	},
	["DEFENSES5"] = {
		updateFunc = function(statFrame, unit) S:SetBlock(statFrame, unit) end
	},
	["DEFENSES6"] = {
		updateFunc = function(statFrame, unit) S:SetResilience(statFrame, unit) end
	},

	["ARCANE"] = {
		updateFunc = function(statFrame, unit) S:SetResistance(statFrame, unit, 6) end
	},
	["FIRE"] = {
		updateFunc = function(statFrame, unit) S:SetResistance(statFrame, unit, 2) end
	},
	["FROST"] = {
		updateFunc = function(statFrame, unit) S:SetResistance(statFrame, unit, 4) end
	},
	["NATURE"] = {
		updateFunc = function(statFrame, unit) S:SetResistance(statFrame, unit, 3) end
	},
	["SHADOW"] = {
		updateFunc = function(statFrame, unit) S:SetResistance(statFrame, unit, 5) end
	},
}

local PAPERDOLL_STATCATEGORIES = {
	["STRENGTHEN"] = {
		id = 1,
		stats = {
			"STRENGTHEN1",
			"STRENGTHEN2",
			"STRENGTHEN3",
			"STRENGTHEN4",
			"STRENGTHEN5",
			"STRENGTHEN6",
			"STRENGTHEN7",
		}
	},
	["BASE_STATS"] = {
		id = 2,
		stats = {
			"STRENGTH",
			"AGILITY",
			"STAMINA",
			"INTELLECT",
			"SPIRIT"
		}
	},
	["MELEE_COMBAT"] = {
		id = 3,
		stats = {
			"MELEE_DAMAGE",
			"MELEE_DPS",
			"MELEE_AP",
			"MELEE_ATTACKSPEED",
			"HITCHANCE",
			"CRITCHANCE",
			"EXPERTISE"
		}
	},
	["RANGED_COMBAT"] = {
		id = 4,
		stats = {
			"RANGED_COMBAT1",
			"RANGED_COMBAT2",
			"RANGED_COMBAT3",
			"RANGED_COMBAT4",
			"RANGED_COMBAT5"
		}
	},
	["SPELL_COMBAT"] = {
		id = 5,
		stats = {
			"SPELL_COMBAT1",
			"SPELL_COMBAT2",
			"SPELL_COMBAT3",
			"SPELL_COMBAT4",
			"SPELL_COMBAT5",
			"SPELL_COMBAT6"
		}
	},
	["DEFENSES"] = {
		id = 6,
		stats = {
			"DEFENSES1",
			"DEFENSES2",
			"DEFENSES3",
			"DEFENSES4",
			"DEFENSES5",
			"DEFENSES6"
		}
	},
	["RESISTANCE"] = {
		id = 7,
		stats = {
			"ARCANE",
			"FIRE",
			"FROST",
			"NATURE",
			"SHADOW"
		}
	},
}

local PAPERDOLL_STATCATEGORY_DEFAULTORDER = {
	"STRENGTHEN",
	"BASE_STATS",
	"MELEE_COMBAT",
	"RANGED_COMBAT",
	"SPELL_COMBAT",
	"DEFENSES",
	"RESISTANCE"
}
local classTextFormat = L["%2$s%4$s (%3$s)|r Level %1$s"]

local function CenterCharacterHeader()
	local width = CharacterFrame:GetWidth()
	if not width or width <= 0 then return end

	local title = _G.CharacterFrameTitleText or CharacterNamesText
	title:ClearAllPoints()
	title:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 26, -5)
	title:SetPoint("TOPRIGHT", CharacterFrame, "TOPRIGHT", -26, -5)
	title:SetJustifyH("CENTER")
	title:SetWordWrap(false)

	CharacterLevelText:ClearAllPoints()
	CharacterLevelText:SetSize(width, 16)
	CharacterLevelText:SetPoint("TOP", title, "BOTTOM", 0, -3)
	CharacterLevelText:SetJustifyH("CENTER")
	CharacterLevelText:SetWordWrap(false)
end

function S:PaperDollFrame_SetLevel()
	local _, specName = E:GetTalentSpecInfo()
	local classDisplayName, class = UnitClass("player")
	local classColor = E:ClassColor(class) or RAID_CLASS_COLORS[class]
	local classColorString = format("|cFF%02x%02x%02x", classColor.r*255, classColor.g*255, classColor.b*255)

	if specName == NONE then
		CharacterLevelText:SetFormattedText(PLAYER_LEVEL, UnitLevel("player"), classColorString, classDisplayName)
	else
		CharacterLevelText:SetFormattedText(classTextFormat, UnitLevel("player"), classColorString, specName, classDisplayName)
	end

	CenterCharacterHeader()
end

local function HideStatTooltip(self)
	if GameTooltip:GetOwner() == self then
		GameTooltip_Hide()
	end
end

local function PlusButton_OnShow(self)
	self:GetParent().Value:SetPoint("RIGHT", -16, 1)
end

local function PlusButton_OnHide(self)
	self:GetParent().Value:SetPoint("RIGHT", -3, 1)
	HideStatTooltip(self)
end

local function PlusButton_OnEnable(self)
	self.Texture:SetVertexColor(1, 1, 1)
end

local function PlusButton_OnDisable(self)
	self.Texture:SetVertexColor(0.6, 0.6, 0.6)
end

local function StatFrame_OnEnter()
	PaperDollStatTooltip("player")
end


local function OnPlusButtonClick(frame,click)
	local bonusStatIndex = frame.id
	if IsModifiedClick("SHIFT") then
		C_PlayerInfo.InceaseBonusStat(bonusStatIndex, 10)
	elseif IsModifiedClick("CTRL") then
		C_PlayerInfo.InceaseBonusStat(bonusStatIndex, 100)
	elseif IsModifiedClick("ALT") then
		local _, _, availableUps = C_PlayerInfo.GetBonusStatPointInfo()
		C_PlayerInfo.InceaseBonusStat(bonusStatIndex, availableUps)
	else
		C_PlayerInfo.InceaseBonusStat(bonusStatIndex, 1)
	end
end

local function OnPlusButtonEnter(frame)
	GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
	GameTooltip:SetText(PAPERDOLLFRAME_UPS, 1.0, 1.0, 1.0)
	GameTooltip:AddLine(string.format(PAPERDOLLFRAME_UPS_TOOLTIP_HELP_1, frame.multiplier), NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1)
	GameTooltip:AddLine(PAPERDOLLFRAME_UPS_TOOLTIP_HELP_2, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1)
	GameTooltip:AddLine(PAPERDOLLFRAME_UPS_TOOLTIP_HELP_3, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1)
	GameTooltip:AddLine(PAPERDOLLFRAME_UPS_TOOLTIP_HELP_4, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1)
	GameTooltip:AddLine(L["Hold Alt to allocate all available points."], NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1)
	GameTooltip:Show()
end

function S:CharacterStatFrame(button,id)
	if button.isCharacterStatSkinned then return end
	button.isCharacterStatSkinned = true
	button:Size(SCROLL_WIDTH_SIRUS_STATS, 15)

	button.Label = button:CreateFontString("$parentLabel", "OVERLAY", "GameFontNormalSmall")
	button.Label:SetJustifyH("LEFT")
	button.Label:SetSize(122, button:GetHeight())
	button.Label:SetJustifyV("MIDDLE")
	button.Label:SetPoint("LEFT", 7, 1)

	button.Value = button:CreateFontString("$parentStatText", "OVERLAY", "GameFontHighlightSmall")
	button.Value:SetJustifyH("RIGHT")
	button.Value:SetHeight(button:GetHeight())
	button.Value:SetJustifyV("MIDDLE")
	button.Value:SetPoint("RIGHT", -3, 1)

	button.Plus = CreateFrame("Button", nil, button)
	button.Plus.id = id
	local _, _, _, multiplier = C_PlayerInfo.GetBonusStatInfo(id)
	button.Plus.multiplier = multiplier
	button.Plus:Hide()
	button.Plus:Size(16)
	button.Plus:SetPoint("CENTER", button, "RIGHT", -5, 0)

	button.Plus.Texture = button.Plus:CreateTexture()
	button.Plus.Texture:SetAllPoints()
	button.Plus.Texture:SetTexture(E.Media.Textures.Plus)

	button.Plus:SetScript("OnClick", OnPlusButtonClick)
	button.Plus:SetScript("OnShow", PlusButton_OnShow)
	button.Plus:SetScript("OnHide", PlusButton_OnHide)
	button.Plus:SetScript("OnEnter", OnPlusButtonEnter)
	button.Plus:SetScript("OnLeave", HideStatTooltip)
	button.Plus:SetScript("OnEnable", PlusButton_OnEnable)
	button.Plus:SetScript("OnDisable", PlusButton_OnDisable)

	button:SetScript("OnEnter", StatFrame_OnEnter)
	button:SetScript("OnLeave", HideStatTooltip)
	button:SetScript("OnHide", HideStatTooltip)
end

function S:PaperDollSidebarTab_SetSelected(button, selected)
	button.isSelected = selected
	button.Hider:SetShown(not selected)
	button.Highlight:SetShown(not selected)
	button:SetBackdropBorderColor(unpack((selected or button:IsMouseOver()) and E.media.rgbvaluecolor or E.media.bordercolor))
end

function S:PaperDollSidebarTab(button)
	if button.isCharacterSidebarSkinned then return end
	button.isCharacterSidebarSkinned = true
	button:Size(33, 35)

	button:SetTemplate("Default")

	local sidebarID = button.sidebarID or button:GetID()
	local sidebar = PAPERDOLL_SIDEBARS[sidebarID]
	if not sidebar then return end
	button.sidebarID = sidebarID

	button.Icon = button:CreateTexture(nil, "ARTWORK")
	button.Icon:SetInside()
	button.Icon:SetTexture(sidebar.icon)
	local tcoords = sidebar.texCoords
	button.Icon:SetTexCoord(tcoords[1], tcoords[2], tcoords[3], tcoords[4])

	button.Hider = button:CreateTexture(nil, "OVERLAY")
	button.Hider:SetTexture(0.4, 0.4, 0.4, 0.4)
	button.Hider:SetInside()

	button.Highlight = button:CreateTexture(nil, "HIGHLIGHT")
	button.Highlight:SetTexture(1, 1, 1, 0.3)
	button.Highlight:SetInside()

	button:SetScript("OnClick", function(self)
		local id = self.sidebarID
		if id and PAPERDOLL_SIDEBARS[id] then
			S:PaperDollFrame_SetSidebar(self, id)
			PlaySound("igMainMenuOption")
		end
	end)

	button:SetScript("OnEnter", function(self)
		self:SetBackdropBorderColor(unpack(E.media.rgbvaluecolor))
		local sidebar = PAPERDOLL_SIDEBARS[self.sidebarID]
		if sidebar then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(sidebar.name, 1, 1, 1)
			GameTooltip:Show()
		end
	end)

	button:SetScript("OnLeave", function(self)
		S:PaperDollSidebarTab_SetSelected(self, self.isSelected)
		HideStatTooltip(self)
	end)
	button:SetScript("OnHide", HideStatTooltip)
	button:HookScript("OnShow", function() S:PaperDollFrame_UpdateSidebarTabs() end)
	S:PaperDollSidebarTab_SetSelected(button, false)
end

local StatCategoryFrames = {}

function S:SetLabelAndText(statFrame, label, text, isPercentage)
	statFrame.Label:SetFormattedText(STAT_FORMAT, label)
	if isPercentage then
		statFrame.Value:SetFormattedText("%.2F%%", text)
	else
		statFrame.Value:SetText(text)
	end
end

local StrengthenStats = {SPELL_STAT1_NAME, SPELL_STAT2_NAME, SPELL_STAT3_NAME, SPELL_STAT4_NAME, SPELL_STAT5_NAME, PAPERDOLLFRAME_UPS_SPELL_POWER, ATTACK_POWER}

function S:StrengthenStat(statFrame, unit, statIndex)
	statFrame.Label:SetText(StrengthenStats[statIndex])

	local _, value, baseValue, multiplier = C_PlayerInfo.GetBonusStatInfo(statIndex)

	if value then
		if statIndex == 6 then
			statFrame.Value:SetFormattedText(value > 0 and "%.0f (+|cff00FF00%.1f|r)" or "%.0f (+|cff00FF00%.0f|r)", value, baseValue)
		else
			if value == floor(value) and baseValue == floor(baseValue) then
				statFrame.Value:SetFormattedText("%d (+|cff00FF00%d|r)", value, baseValue)
			else
				statFrame.Value:SetFormattedText("%.1f (+|cff00FF00%.1f|r)", value, baseValue)
			end
		end
	else
		statFrame.Value:SetText("0")
	end

	local _, _, availableUps = C_PlayerInfo.GetBonusStatPointInfo()

	if availableUps == 0 then
		statFrame.Plus:Disable()
	else
		statFrame.Plus:Enable()
	end
	statFrame.Plus.multiplier = multiplier
	statFrame.Plus:Show()
end

function S:SetStat(statFrame, unit, statIndex)
	local stat, effectiveStat, posBuff, negBuff = UnitStat(unit, statIndex)
	local statName = _G["SPELL_STAT"..statIndex.."_NAME"]
	statFrame.Label:SetFormattedText(STAT_FORMAT, statName)

	local tooltipText = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, statName).." "
	if posBuff == 0 and negBuff == 0 then
		statFrame.Value:SetText(effectiveStat)
		statFrame.tooltip = tooltipText..effectiveStat..FONT_COLOR_CODE_CLOSE
	else
		tooltipText = tooltipText..effectiveStat
		if posBuff > 0 or negBuff < 0 then
			tooltipText = tooltipText.." ("..(stat - posBuff - negBuff)..FONT_COLOR_CODE_CLOSE
		end
		if posBuff > 0 then
			tooltipText = tooltipText..FONT_COLOR_CODE_CLOSE..GREEN_FONT_COLOR_CODE.."+"..posBuff..FONT_COLOR_CODE_CLOSE
		end
		if negBuff < 0 then
			tooltipText = tooltipText..RED_FONT_COLOR_CODE.." "..negBuff..FONT_COLOR_CODE_CLOSE
		end
		if posBuff > 0 or negBuff < 0 then
			tooltipText = tooltipText..HIGHLIGHT_FONT_COLOR_CODE..")"..FONT_COLOR_CODE_CLOSE
		end
		statFrame.tooltip = tooltipText

		if negBuff < 0 then
			statFrame.Value:SetText(RED_FONT_COLOR_CODE..effectiveStat..FONT_COLOR_CODE_CLOSE)
		else
			statFrame.Value:SetText(GREEN_FONT_COLOR_CODE..effectiveStat..FONT_COLOR_CODE_CLOSE)
		end
	end
	statFrame.tooltip2 = _G["DEFAULT_STAT"..statIndex.."_TOOLTIP"]

	if unit == "player" then
		local _, unitClass = UnitClass("player")
		if statIndex == 1 then
			local attackPower = GetAttackPowerForStat(statIndex, effectiveStat)
			statFrame.tooltip2 = format(statFrame.tooltip2, attackPower)

			if unitClass == "WARRIOR" or unitClass == "SHAMAN" or unitClass == "PALADIN" then
				statFrame.tooltip2 = statFrame.tooltip2.."\n"..format(STAT_BLOCK_TOOLTIP, max(0, effectiveStat * BLOCK_PER_STRENGTH - 10))
			end
		elseif statIndex == 3 then
			local baseStam = min(20, effectiveStat)
			local moreStam = effectiveStat - baseStam
			statFrame.tooltip2 = format(statFrame.tooltip2, (baseStam + (moreStam * HEALTH_PER_STAMINA)) * GetUnitMaxHealthModifier("player"))
			local petStam = ComputePetBonus("PET_BONUS_STAM", effectiveStat)

			if petStam > 0 then
				statFrame.tooltip2 = statFrame.tooltip2.."\n"..format(PET_BONUS_TOOLTIP_STAMINA, petStam)
			end
		elseif statIndex == 2 then
			local attackPower = GetAttackPowerForStat(statIndex, effectiveStat)

			if attackPower > 0 then
				statFrame.tooltip2 = format(STAT_ATTACK_POWER, attackPower)..format(statFrame.tooltip2, GetCritChanceFromAgility("player"), effectiveStat * ARMOR_PER_AGILITY)
			else
				statFrame.tooltip2 = format(statFrame.tooltip2, GetCritChanceFromAgility("player"), effectiveStat * ARMOR_PER_AGILITY)
			end
		elseif statIndex == 4 then
			local baseInt = min(20, effectiveStat)
			local moreInt = effectiveStat - baseInt

			if UnitHasMana("player") then
				statFrame.tooltip2 = format(statFrame.tooltip2, baseInt + moreInt * MANA_PER_INTELLECT, GetSpellCritChanceFromIntellect("player"))
			else
				statFrame.tooltip2 = nil
			end

			local petInt = ComputePetBonus("PET_BONUS_INT", effectiveStat)
			if petInt > 0 then
				if not statFrame.tooltip2 then
					statFrame.tooltip2 = ""
				end

				statFrame.tooltip2 = statFrame.tooltip2.."\n"..format(PET_BONUS_TOOLTIP_INTELLECT, petInt)
			end
		elseif statIndex == 5 then
			statFrame.tooltip2 = format(statFrame.tooltip2, GetUnitHealthRegenRateFromSpirit("player"))

			if UnitHasMana("player") then
				local regen = GetUnitManaRegenRateFromSpirit("player")
				regen = floor(regen * 5.0)
				statFrame.tooltip2 = statFrame.tooltip2.."\n"..format(MANA_REGEN_FROM_SPIRIT, regen)
			end
		end
	elseif unit == "pet" then
		if statIndex == 1 then
			local attackPower = effectiveStat - 20
			statFrame.tooltip2 = format(statFrame.tooltip2, attackPower)
		elseif statIndex == 3 then
			local expectedHealthGain = (((stat - posBuff - negBuff) - 20) * 10 + 20) * GetUnitHealthModifier("pet")
			local realHealthGain = ((effectiveStat - 20) * 10 + 20) * GetUnitHealthModifier("pet")
			local healthGain = (realHealthGain - expectedHealthGain) * GetUnitMaxHealthModifier("pet")
			statFrame.tooltip2 = format(statFrame.tooltip2, healthGain)
		elseif statIndex == 2 then
			local newLineIndex = find(statFrame.tooltip2, "|n") + 1
			statFrame.tooltip2 = sub(statFrame.tooltip2, 1, newLineIndex)
			statFrame.tooltip2 = format(statFrame.tooltip2, GetCritChanceFromAgility("pet"))
		elseif statIndex == 4 then
			if UnitHasMana("pet") then
				local manaGain = ((effectiveStat - 20) * 15 + 20) * GetUnitPowerModifier("pet")
				statFrame.tooltip2 = format(statFrame.tooltip2, manaGain, GetSpellCritChanceFromIntellect("pet"))
			else
				local newLineIndex = find(statFrame.tooltip2, "|n") + 2
				statFrame.tooltip2 = sub(statFrame.tooltip2, newLineIndex)
				statFrame.tooltip2 = format(statFrame.tooltip2, GetSpellCritChanceFromIntellect("pet"))
			end
		elseif statIndex == 5 then
			statFrame.tooltip2 = format(statFrame.tooltip2, GetUnitHealthRegenRateFromSpirit("pet"))
			if UnitHasMana("pet") then
				statFrame.tooltip2 = statFrame.tooltip2.."\n"..format(MANA_REGEN_FROM_SPIRIT, GetUnitManaRegenRateFromSpirit("pet"))
			end
		end
	end
	statFrame:Show()
end

local ResistanceNames = {
	[6] = STRING_SCHOOL_ARCANE,
	[2] = STRING_SCHOOL_FIRE,
	[4] = STRING_SCHOOL_FROST,
	[3] = STRING_SCHOOL_NATURE,
	[5] = STRING_SCHOOL_SHADOW
}

function S:SetResistance(statFrame, unit, resistanceIndex)
	local base, resistance, positive, negative = UnitResistance(unit, resistanceIndex)
	local petBonus = ComputePetBonus("PET_BONUS_RES", resistance)

	local resistanceName = _G["RESISTANCE"..resistanceIndex.."_NAME"]
	local resistanceIconCode = "|TInterface\\PaperDollInfoFrame\\SpellSchoolIcon"..(resistanceIndex + 1)..":16:16:2:0:16:16:2:14:2:14|t"
	statFrame.Label:SetText(resistanceIconCode.." "..format(STAT_FORMAT, ResistanceNames[resistanceIndex]))
	local text = _G[statFrame:GetName().."StatText"]
	PaperDollFormatStat(resistanceName, base, positive, negative, statFrame, text)
	statFrame.tooltip = resistanceIconCode.." "..HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, resistanceName).." "..resistance..FONT_COLOR_CODE_CLOSE

	if positive ~= 0 or negative ~= 0 then
		statFrame.tooltip = statFrame.tooltip.." ( "..HIGHLIGHT_FONT_COLOR_CODE..base
		if positive > 0 then
			statFrame.tooltip = statFrame.tooltip..GREEN_FONT_COLOR_CODE.." +"..positive
		end
		if negative < 0 then
			statFrame.tooltip = statFrame.tooltip.." "..RED_FONT_COLOR_CODE..negative
		end
		statFrame.tooltip = statFrame.tooltip..FONT_COLOR_CODE_CLOSE.." )"
	end

	local resistanceLevel
	local unitLevel = UnitLevel(unit)
	unitLevel = max(unitLevel, 20)

	local magicResistanceNumber = resistance / unitLevel
	if magicResistanceNumber > 5 then
		resistanceLevel = RESISTANCE_EXCELLENT
	elseif magicResistanceNumber > 3.75 then
		resistanceLevel = RESISTANCE_VERYGOOD
	elseif magicResistanceNumber > 2.5 then
		resistanceLevel = RESISTANCE_GOOD
	elseif magicResistanceNumber > 1.25 then
		resistanceLevel = RESISTANCE_FAIR
	elseif magicResistanceNumber > 0 then
		resistanceLevel = RESISTANCE_POOR
	else
		resistanceLevel = RESISTANCE_NONE
	end
	statFrame.tooltip2 = format(RESISTANCE_TOOLTIP_SUBTEXT, _G["RESISTANCE_TYPE"..resistanceIndex], unitLevel, resistanceLevel)

	if unitLevel == 80 then
		statFrame.tooltip2 = statFrame.tooltip2 .. "\n" .. format(RESISTANCE_TOOLTIP_SUBTEXT2, 100 / ((((unitLevel * 675.5) / 83) + unitLevel) / resistance + 1));
	end
	if petBonus > 0 then
		statFrame.tooltip2 = statFrame.tooltip2.."\n"..format(PET_BONUS_TOOLTIP_RESISTANCE, petBonus)
	end
end

function S:SetDodge(statFrame, unit)
	if unit ~= "player" then
		statFrame:Hide()
		return
	end

	local chance = GetDodgeChance()
	S:SetLabelAndText(statFrame, STAT_DODGE, chance, 1)
	statFrame.tooltip = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, DODGE_CHANCE).." "..format("%.02f", chance).."%"..FONT_COLOR_CODE_CLOSE
	statFrame.tooltip2 = format(CR_DODGE_TOOLTIP, GetCombatRating(CR_DODGE), GetCombatRatingBonus(CR_DODGE))
	statFrame:Show()
end

function S:SetBlock(statFrame, unit)
	if unit ~= "player" then
		statFrame:Hide()
		return
	end

	local chance = GetBlockChance()
	S:SetLabelAndText(statFrame, STAT_BLOCK, chance, 1)
	statFrame.tooltip = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, BLOCK_CHANCE).." "..format("%.02f", chance).."%"..FONT_COLOR_CODE_CLOSE
	statFrame.tooltip2 = format(CR_BLOCK_TOOLTIP, GetCombatRating(CR_BLOCK), GetCombatRatingBonus(CR_BLOCK), GetShieldBlock())
	statFrame:Show()
end

function S:SetParry(statFrame, unit)
	if unit ~= "player" then
		statFrame:Hide()
		return
	end

	local chance = GetParryChance()
	S:SetLabelAndText(statFrame, STAT_PARRY, chance, 1)
	statFrame.tooltip = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, PARRY_CHANCE).." "..format("%.02f", chance).."%"..FONT_COLOR_CODE_CLOSE
	statFrame.tooltip2 = format(CR_PARRY_TOOLTIP, GetCombatRating(CR_PARRY), GetCombatRatingBonus(CR_PARRY))
	statFrame:Show()
end

function S:SetResilience(statFrame, unit)
	if unit ~= "player" then
		statFrame:Hide()
		return
	end

	local melee = GetCombatRating(CR_CRIT_TAKEN_MELEE)
	local ranged = GetCombatRating(CR_CRIT_TAKEN_RANGED)
	local spell = GetCombatRating(CR_CRIT_TAKEN_SPELL)

	local minResilience = min(melee, ranged)
	minResilience = min(minResilience, spell)

	local lowestRating
	if melee == minResilience then
		lowestRating = CR_CRIT_TAKEN_MELEE
	elseif ranged == minResilience then
		lowestRating = CR_CRIT_TAKEN_RANGED
	else
		lowestRating = CR_CRIT_TAKEN_SPELL
	end

	local maxRatingBonus = GetMaxCombatRatingBonus(lowestRating)
	local lowestRatingBonus = GetCombatRatingBonus(lowestRating)

	S:SetLabelAndText(statFrame, STAT_RESILIENCE, minResilience)

	statFrame.tooltip = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_RESILIENCE).." "..minResilience..FONT_COLOR_CODE_CLOSE
	statFrame.tooltip2 = format(RESILIENCE_TOOLTIP, lowestRatingBonus, min(lowestRatingBonus * RESILIENCE_CRIT_CHANCE_TO_DAMAGE_REDUCTION_MULTIPLIER, maxRatingBonus), lowestRatingBonus * RESILIENCE_CRIT_CHANCE_TO_CONSTANT_DAMAGE_REDUCTION_MULTIPLIER)
	local onslaughtRating = GetOnslaughtRating();
	if onslaughtRating < 0 then
		statFrame.tooltip2 = statFrame.tooltip2 .. "\n\n" .. format(CR_ONSLAUGHT_RATING_INCREASE_TOOLTIP, onslaughtRating, onslaughtRating);
	else
		statFrame.tooltip2 = statFrame.tooltip2 .. "\n\n" .. format(CR_ONSLAUGHT_RATING_REDUSE_TOOLTIP, onslaughtRating, onslaughtRating);
	end
	statFrame:Show()
end

function S:SetMeleeDPS(statFrame, unit)
	statFrame.Label:SetFormattedText(STAT_FORMAT, L["Damage Per Second"])
	local speed, offhandSpeed = UnitAttackSpeed(unit)
	local minDamage, maxDamage, minOffHandDamage, maxOffHandDamage, physicalBonusPos, physicalBonusNeg, percent = UnitDamage(unit)

	minDamage = (minDamage / percent) - physicalBonusPos - physicalBonusNeg
	maxDamage = (maxDamage / percent) - physicalBonusPos - physicalBonusNeg

	local baseDamage = (minDamage + maxDamage) * 0.5
	local fullDamage = (baseDamage + physicalBonusPos + physicalBonusNeg) * percent
	local totalBonus = (fullDamage - baseDamage)
	local damagePerSecond = (max(fullDamage, 1) / speed)

	local colorPos = "|cff20ff20"
	local colorNeg = "|cffff2020"
	local text

	if totalBonus < 0.1 and totalBonus > -0.1 then
		totalBonus = 0.0
	end

	if totalBonus == 0 then
		text = format("%.1F", damagePerSecond)
	else
		local color
		if totalBonus > 0 then
			color = colorPos
		else
			color = colorNeg
		end
		text = color..format("%.1F", damagePerSecond).."|r"
	end

	if offhandSpeed then
		minOffHandDamage = (minOffHandDamage / percent) - physicalBonusPos - physicalBonusNeg
		maxOffHandDamage = (maxOffHandDamage / percent) - physicalBonusPos - physicalBonusNeg

		local offhandBaseDamage = (minOffHandDamage + maxOffHandDamage) * 0.5
		local offhandFullDamage = (offhandBaseDamage + physicalBonusPos + physicalBonusNeg) * percent
		local offhandDamagePerSecond = (max(offhandFullDamage, 1) / offhandSpeed)
		local offhandTotalBonus = (offhandFullDamage - offhandBaseDamage)

		if offhandTotalBonus < 0.1 and offhandTotalBonus > -0.1 then
			offhandTotalBonus = 0.0
		end
		local separator = " / "
		if damagePerSecond > 1000 and offhandDamagePerSecond > 1000 then
			separator = "/"
		end
		if offhandTotalBonus == 0 then
			text = text..separator..format("%.1F", offhandDamagePerSecond)
		else
			local color
			if offhandTotalBonus > 0 then
				color = colorPos
			else
				color = colorNeg
			end
			text = text..separator..color..format("%.1F", offhandDamagePerSecond).."|r"
		end
	end

	statFrame.Value:SetText(text)
	statFrame.tooltip = HIGHLIGHT_FONT_COLOR_CODE..DAMAGE_PER_SECOND..FONT_COLOR_CODE_CLOSE
	statFrame:Show()
end

function S:SetMeleeCritChance(statFrame, unit)
	if unit ~= "player" then
		statFrame:Hide()
		return
	end

	statFrame.Label:SetFormattedText(STAT_FORMAT, MELEE_CRIT_CHANCE)
	local critChance = GetCritChance()
	statFrame.Value:SetFormattedText("%.2F%%", critChance)
	statFrame.tooltip = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, MELEE_CRIT_CHANCE).." "..format("%.2F%%", critChance)..FONT_COLOR_CODE_CLOSE
	statFrame.tooltip2 = format(CR_CRIT_MELEE_TOOLTIP, GetCombatRating(CR_CRIT_MELEE), GetCombatRatingBonus(CR_CRIT_MELEE))
end

local function UpdateStatCategoryHeader(categoryFrame)
	local isStrengthen = categoryFrame.Category == "STRENGTHEN"
	categoryFrame.NameText:Point("RIGHT", categoryFrame.Toolbar, "RIGHT", isStrengthen and -42 or -20, 0)
	categoryFrame.Toolbar.GripAnchor:Point("LEFT", categoryFrame.NameText, "RIGHT", isStrengthen and 30 or 8, 0)
	categoryFrame.Toolbar.ToggleIcon.Vertical:SetShown(categoryFrame.collapsed)
	categoryFrame.Toolbar.Background:Show()
	categoryFrame.Toolbar.Background:SetAlpha(categoryFrame.collapsed and 0.15 or 0.3)
end

local function PaperDollFrame_CollapseStatCategory(categoryFrame)
	if not categoryFrame.collapsed then
		categoryFrame.collapsed = true
		UpdateStatCategoryHeader(categoryFrame)
		if categoryFrame.ResetStatButton then
			categoryFrame.ResetStatButton:Hide()
		end
		local index = 1
		while categoryFrame.Stats[index] do
			categoryFrame.Stats[index]:Hide()
			index = index + 1
		end
		categoryFrame:Height(categoryFrame.Toolbar:GetHeight())
		S:PaperDollFrame_UpdateStatScrollChildHeight()
	end
end

local function PaperDollFrame_ExpandStatCategory(categoryFrame)
	if categoryFrame.collapsed then
		categoryFrame.collapsed = false
		S:PaperDollFrame_UpdateStatCategory(categoryFrame)
		S:PaperDollFrame_UpdateStatScrollChildHeight()
	end
end

local function StrengthenCategory_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	local total, maxPoints = C_PlayerInfo.GetBonusStatPointInfo()
	GameTooltip:SetText(PAPERDOLLFRAME_UPS_TOOLTIP_1, 1, 1, 1)
	GameTooltip:AddLine(format(PAPERDOLLFRAME_UPS_TOOLTIP_2, total or 0), 1, .82, 0, 1)
	GameTooltip:AddLine(format(PAPERDOLLFRAME_UPS_TOOLTIP_3, maxPoints or 0), 1, .82, 0, 1)
	GameTooltip:Show()
end

local function StatCategory_OnEnter(self)
	if MOVING_STAT_CATEGORY or not self:IsVisible() or not self:IsMouseOver() then return end

	if self.isStatDragHandle then
		local toolbar = self:GetParent()
		for _, dot in ipairs(toolbar.Grip) do
			dot:SetVertexColor(1, 1, 1)
		end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(toolbar:GetParent().NameText:GetText(), 1, 1, 1)
		GameTooltip:AddLine(L["Drag this handle to reorder sections."], .8, .8, .8, true)
	elseif self:GetParent().Category == "STRENGTHEN" then
		StrengthenCategory_OnEnter(self)
	else
		return
	end
	GameTooltip:Show()
end

local function StatCategory_OnLeave(self)
	if self.isStatDragHandle then
		for _, dot in ipairs(self:GetParent().Grip) do
			dot:SetVertexColor(.6, .6, .6)
		end
	end
	HideStatTooltip(self)
end

local function StrengthenCategoryReset_OnClick(self)
	C_PlayerInfo.ResetBonusStats()
end

local function StrengthenCategoryReset_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetText(RESET, 1, 1, 1)
	local cost = C_PlayerInfo.GetResetBonusStatsCost()
	if cost and cost > 0 then
		GameTooltip:AddLine(GetMoneyString(cost), 1, 1, 1)
	end
	GameTooltip:AddLine(L["Reset all bonus stat points."], 1, 0.82, 0)
	GameTooltip:Show()
end
function S:PaperDollFrame_UpdateStatCategory(categoryFrame)
	if not categoryFrame.Category then categoryFrame:Hide() return end

	UpdateStatCategoryHeader(categoryFrame)

	local categoryInfo = PAPERDOLL_STATCATEGORIES[categoryFrame.Category]
	if categoryInfo == PAPERDOLL_STATCATEGORIES["RESISTANCE"] then
		categoryFrame.NameText:SetText(L["Resistance"])
	elseif categoryInfo == PAPERDOLL_STATCATEGORIES["STRENGTHEN"] then
		local _, _, available = C_PlayerInfo.GetBonusStatPointInfo()
		categoryFrame.NameText:SetFormattedText(PAPERDOLLFRAME_UPS_AVAILABLE, available or 0)

		if not categoryFrame.ResetStatButton then
			categoryFrame.ResetStatButton = CreateFrame("Button", nil, categoryFrame)
			categoryFrame.ResetStatButton:Size(14)
			categoryFrame.ResetStatButton:Point("RIGHT", categoryFrame.Toolbar.GripAnchor, "LEFT", -10, 0)
			categoryFrame.ResetStatButton:SetFrameLevel(categoryFrame.Toolbar:GetFrameLevel() + 1)

			categoryFrame.ResetStatButton.Icon = categoryFrame.ResetStatButton:CreateTexture(nil, "ARTWORK")
			categoryFrame.ResetStatButton.Icon:Size(12)
			categoryFrame.ResetStatButton.Icon:Point("CENTER", categoryFrame.ResetStatButton, "CENTER", 0, -2)
			categoryFrame.ResetStatButton.Icon:SetTexture([[Interface\Buttons\UI-RefreshButton]])
			categoryFrame.ResetStatButton.Icon:SetDesaturated(true)
			categoryFrame.ResetStatButton.Icon:SetVertexColor(.6, .6, .6)

			categoryFrame.ResetStatButton:SetScript("OnClick", StrengthenCategoryReset_OnClick)
			categoryFrame.ResetStatButton:SetScript("OnEnter", function(self)
				self.Icon:SetVertexColor(1, 1, 1)
				StrengthenCategoryReset_OnEnter(self)
			end)
			categoryFrame.ResetStatButton:SetScript("OnLeave", function(self)
				self.Icon:SetVertexColor(.6, .6, .6)
				HideStatTooltip(self)
			end)
			categoryFrame.ResetStatButton:SetScript("OnHide", categoryFrame.ResetStatButton:GetScript("OnLeave"))
		end
		if categoryFrame.collapsed then
			categoryFrame.ResetStatButton:Hide()
		else
			categoryFrame.ResetStatButton:Show()
		end
	else
		categoryFrame.NameText:SetText(_G["PLAYERSTAT_"..categoryFrame.Category])
	end

	if categoryInfo ~= PAPERDOLL_STATCATEGORIES["STRENGTHEN"] then
		if categoryFrame.ResetStatButton then
			categoryFrame.ResetStatButton:Hide()
		end
	end

	if categoryFrame.collapsed then return end

	local totalHeight = 25
	local numVisible = 0
	if categoryInfo then
		local prevStatFrame = nil
		for _, stat in ipairs(categoryInfo.stats) do
			local statInfo = PAPERDOLL_STATINFO[stat]
			if statInfo then
				local statFrame = categoryFrame.Stats[numVisible + 1]
				if not statFrame then
					statFrame = CreateFrame("Button", "$parentStat"..numVisible + 1, categoryFrame)
					S:CharacterStatFrame(statFrame,numVisible + 1)
					if prevStatFrame then
						statFrame:SetPoint("TOPLEFT", prevStatFrame, "BOTTOMLEFT")
						statFrame:SetPoint("TOPRIGHT", prevStatFrame, "BOTTOMRIGHT")
					end
					categoryFrame.Stats[numVisible + 1] = statFrame
				end
				statFrame:Show()

				if stat ~= "STRENGTHEN" and statFrame.Plus:IsShown() then
					statFrame.Plus:Hide()
				end

				if statInfo.updateFunc2 then
					statFrame:SetScript("OnEnter", PaperDollStatTooltip)
					statFrame:SetScript("OnEnter", statInfo.updateFunc2)
				else
					statFrame:SetScript("OnEnter", PaperDollStatTooltip)
				end

				statFrame.tooltip = nil
				statFrame.tooltip2 = nil
				statFrame.UpdateTooltip = nil
				statFrame:SetScript("OnUpdate", nil)
				statInfo.updateFunc(statFrame, CharacterStatsPane.unit)

				if statFrame:IsShown() then
					numVisible = numVisible + 1
					statFrame:SetID(numVisible)

					totalHeight = totalHeight + statFrame:GetHeight()
					prevStatFrame = statFrame

					if GameTooltip:IsShown() and GameTooltip:GetOwner() == statFrame and statFrame:IsMouseOver() then
						statFrame:GetScript("OnEnter")(statFrame)
					end
				end
			end
		end
	end

	for index = 1, numVisible do
		local statFrame = categoryFrame.Stats[index]
		local shaded = index % 2 == 0
		if shaded and not statFrame.Background then
			statFrame.Background = statFrame:CreateTexture(nil, "BACKGROUND")
			statFrame.Background:SetAllPoints()
			statFrame.Background:SetTexture(E.media.blankTex)
			statFrame.Background:SetVertexColor(1, 1, 1, .07)
		end
		if statFrame.Background then
			statFrame.Background:SetShown(shaded)
		end
	end

	local index = numVisible + 1
	while categoryFrame.Stats[index] do
		categoryFrame.Stats[index]:Hide()
		index = index + 1
	end

	categoryFrame:Height(totalHeight)
end

function S:PaperDollFrame_UpdateStats()
	local index = 1
	while CharacterStatsPane.Categories[index] do
		self:PaperDollFrame_UpdateStatCategory(CharacterStatsPane.Categories[index])
		index = index + 1
	end
	self:PaperDollFrame_UpdateStatScrollChildHeight()
end

function S:PaperDollFrame_UpdateStatScrollChildHeight()
	local index = 1
	local totalHeight = 0
	while CharacterStatsPane.Categories[index] do
		if CharacterStatsPane.Categories[index]:IsShown() then
			totalHeight = totalHeight + CharacterStatsPane.Categories[index]:GetHeight() + 1
		end
		index = index + 1
	end
	CharacterStatsPaneScrollChild:Height(totalHeight + 10)
end

local function FindCategoryById(id)
	for categoryName, category in pairs(PAPERDOLL_STATCATEGORIES) do
		if category.id == id then
			return categoryName
		end
	end
	return nil
end

function S:PaperDoll_InitStatCategories(defaultOrder, orderData, collapsedData, unit)
	local order = defaultOrder

	local orderString = orderData
	local savedOrder = {}
	if orderString and orderString ~= "" then
		for i in gmatch(orderString, "%d+,?") do
			i = gsub(i, ",", "")
			i = tonumber(i)
			if i then
				local categoryName = FindCategoryById(i)
				if categoryName then
					tinsert(savedOrder, categoryName)
				end
			end
		end

		local valid = true
		if #savedOrder == #defaultOrder then
			for _, category1 in ipairs(defaultOrder) do
				local found = false
				for _, category2 in ipairs(savedOrder) do
					if category1 == category2 then
						found = true
						break
					end
				end
				if not found then
					valid = false
					break
				end
			end
		else
			valid = false
		end

		if valid then
			order = savedOrder
		else
			orderData = ""
		end
	end

	wipe(StatCategoryFrames)
	for index = 1, #order do
		local frame = CharacterStatsPane.Categories[index]
		tinsert(StatCategoryFrames, frame)
		frame.Category = order[index]
		frame:Show()

		local categoryInfo = PAPERDOLL_STATCATEGORIES[frame.Category]
		if categoryInfo and collapsedData[frame.Category] then
			PaperDollFrame_CollapseStatCategory(frame)
		else
			PaperDollFrame_ExpandStatCategory(frame)
		end
	end

	local index = #order + 1
	while CharacterStatsPane.Categories[index] do
		CharacterStatsPane.Categories[index]:Hide()
		CharacterStatsPane.Categories[index].Category = nil
		index = index + 1
	end

	CharacterStatsPane.defaultOrder = defaultOrder
	CharacterStatsPane.orderData = orderData
	CharacterStatsPane.collapsedData = collapsedData
	CharacterStatsPane.unit = unit

	self:PaperDoll_UpdateCategoryPositions()
	self:PaperDollFrame_UpdateStats()
end

local function PaperDoll_GetUnitSettings(unit)
	if E.private.character.character and E.private.character.character[unit] then
		return E.private.character.character[unit]
	end
	return E.private.character[unit]
end

local function PaperDoll_SaveStatCategoryOrder()
	if CharacterStatsPane.defaultOrder and #CharacterStatsPane.defaultOrder == #StatCategoryFrames then
		local same = true
		for index = 1, #StatCategoryFrames do
			if StatCategoryFrames[index].Category ~= CharacterStatsPane.defaultOrder[index] then
				same = false
				break
			end
		end
		if same then
			local settings = PaperDoll_GetUnitSettings(CharacterStatsPane.unit)
			if settings then
				settings.orderName = ""
			end
			return
		end
	end

	local string = ""
	for index = 1, #StatCategoryFrames do
		if index ~= #StatCategoryFrames then
			string = string..PAPERDOLL_STATCATEGORIES[StatCategoryFrames[index].Category].id..","
		else
			string = string..PAPERDOLL_STATCATEGORIES[StatCategoryFrames[index].Category].id
		end
	end
	local settings = PaperDoll_GetUnitSettings(CharacterStatsPane.unit)
	if settings then
		settings.orderName = string
	end
end

function S:PaperDoll_UpdateCategoryPositions()
	local prevFrame = nil
	for index = 1, #StatCategoryFrames do
		local frame = StatCategoryFrames[index]
		frame:ClearAllPoints()
	end

	for index = 1, #StatCategoryFrames do
		local frame = StatCategoryFrames[index]

		local xOffset = 0
		if frame == MOVING_STAT_CATEGORY then
			xOffset = STATCATEGORY_MOVING_INDENT
		elseif prevFrame and prevFrame == MOVING_STAT_CATEGORY then
			xOffset = -STATCATEGORY_MOVING_INDENT
		end

		if prevFrame then
			frame:Point("TOPLEFT", prevFrame, "BOTTOMLEFT", 0 + xOffset, -1)
		else
			frame:Point("TOPLEFT", xOffset, 0)
		end
		prevFrame = frame
	end
end

local function StatCategory_OnDragUpdate(self)
	local _, cursorY = GetCursorPosition()
	cursorY = cursorY * GetScreenHeightScale()

	local myIndex = nil
	local insertIndex = nil
	local closestPos

	for index = 1, #StatCategoryFrames + 1 do
		if StatCategoryFrames[index] == self then
			myIndex = index
		end

		local frameY
		if index <= #StatCategoryFrames then
			frameY = StatCategoryFrames[index]:GetTop()
		else
			frameY = StatCategoryFrames[#StatCategoryFrames]:GetBottom()
		end
		frameY = frameY - 8
		if myIndex and index > myIndex then
			frameY = frameY + self:GetHeight()
		end
		if not closestPos or abs(cursorY - frameY) < closestPos then
			insertIndex = index
			closestPos = abs(cursorY - frameY)
		end
	end

	if insertIndex > myIndex then
		insertIndex = insertIndex - 1
	end

	if myIndex ~= insertIndex then
		tremove(StatCategoryFrames, myIndex)
		tinsert(StatCategoryFrames, insertIndex, self)
		S:PaperDoll_UpdateCategoryPositions()
	end
end

local function PaperDollStatCategory_OnDragStart(self)
	MOVING_STAT_CATEGORY = self
	S:PaperDoll_UpdateCategoryPositions()
	GameTooltip:Hide()
	self:SetScript("OnUpdate", StatCategory_OnDragUpdate)

	for i, frame in next, StatCategoryFrames do
		if frame ~= self then
			E:UIFrameFadeIn(frame, 0.2, 1, 0.6)
		end
	end
end

local function PaperDollStatCategory_OnDragStop(self)
	MOVING_STAT_CATEGORY = nil
	S:PaperDoll_UpdateCategoryPositions()
	self:SetScript("OnUpdate", nil)

	for i, frame in next, StatCategoryFrames do
		if frame ~= self then
			E:UIFrameFadeOut(frame, 0.2, 0.6, 1)
		end
	end
	PaperDoll_SaveStatCategoryOrder()
end

function S:PaperDollFrame_UpdateSidebarTabs()
	local current = PaperDollFrame.currentSideBar
	for i = 1, #PAPERDOLL_SIDEBARS do
		local tab = _G["ElvUI_PaperDollSidebarTab"..i]
		local frame = _G[PAPERDOLL_SIDEBARS[i].frame]
		if tab and frame then
			local selected = frame:IsShown() and (not current or not current:IsShown() or frame == current)
			self:PaperDollSidebarTab_SetSelected(tab, selected)
		end
	end
end

local function SidebarFadeOutFinished(frame)
	frame:Hide()
end

local function DisableStrengthenResetButton()
	local resetButton = PaperDollFrameStrengthenFrame and PaperDollFrameStrengthenFrame.ResetButton
	if resetButton then
		resetButton:Hide()
		resetButton:EnableMouse(false)
	end
end

function S:PaperDollFrame_SetSidebar(button, index)
	local sidebar = PAPERDOLL_SIDEBARS[index]
	if not sidebar then return end
	local selectedFrame = _G[sidebar.frame]
	if not selectedFrame then return end
	if not selectedFrame:IsShown() or PaperDollFrame.currentSideBar ~= selectedFrame then
		for i = 1, #PAPERDOLL_SIDEBARS do
			local frame = _G[PAPERDOLL_SIDEBARS[i].frame]
			local tab = _G["ElvUI_PaperDollSidebarTab"..i]
			if i ~= index and frame and frame:IsShown() then
				E:UIFrameFadeOut(frame, 0.2, 1, 0)
				if frame.fadeInfo then
					frame.fadeInfo.finishedFunc = SidebarFadeOutFinished
					frame.fadeInfo.finishedArg1 = frame
				end

				if tab then
					self:PaperDollSidebarTab_SetSelected(tab, false)
				end
			end
		end

		local newFrame = selectedFrame
		newFrame:Show()
		E:UIFrameFadeIn(newFrame, 0.2, 0, 1)
		if newFrame.fadeInfo then
			newFrame.fadeInfo.finishedFunc = nil
			newFrame.fadeInfo.finishedArg1 = nil
		end
		PaperDollFrame.currentSideBar = newFrame
		DisableStrengthenResetButton()

		local selectedTab = _G["ElvUI_PaperDollSidebarTab"..index]
		if selectedTab then
			self:PaperDollSidebarTab_SetSelected(selectedTab, true)
		end
	end
end

function S:PaperDollTitlesPane_UpdateScrollFrame()
	local pane = PaperDollTitlesPane
	local scrollOffset = HybridScrollFrame_GetOffset(pane)

	for i, button in ipairs(pane.buttons) do
		local playerTitle = pane.titles and pane.titles[i + scrollOffset]
		if playerTitle then
			if button.titleId ~= playerTitle.id or button.text:GetText() ~= playerTitle.name then
				HideStatTooltip(button)
			end
			button.text:SetText(playerTitle.name)
			button.titleId = playerTitle.id
			button.Check:SetAlpha(pane.selected == playerTitle.id and 1 or 0)
			button.SelectedBar:SetShown(pane.selected == playerTitle.id)
			button.Stripe:SetTexture(0.9, 0.9, 1)
			button.Stripe:SetAlpha(0.1)
			button.Stripe:SetShown((i + scrollOffset) % 2 == 0)
			button:Show()
		else
			button.titleId = nil
			button:Hide()
		end
	end
end

local function PlayerTitleSort(a, b)
	if a.id == -1 or b.id == -1 then return a.id == -1 and b.id ~= -1 end
	if a.searchName == b.searchName then return a.id < b.id end
	return a.searchName < b.searchName
end

function S:PaperDollTitlesPane_Filter(resetScroll, revealSelected)
	local pane = PaperDollTitlesPane
	local query = utf8.lower(trim(pane.Search:GetText() or ""))
	pane.searchQuery = query
	local titles = pane.titles or {}
	wipe(titles)
	pane.titles = titles
	local selectedIndex

	for _, title in ipairs(pane.allTitles or {}) do
		if query == "" or find(title.searchName, query, 1, true) then
			tinsert(titles, title)
			if title.id == pane.selected then selectedIndex = #titles end
		end
	end

	pane.EmptyText:SetShown(#titles == 0)
	pane.scrollBar.anim:Stop()
	HybridScrollFrame_Update(pane, #titles * 22 + 8, pane:GetHeight())

	if resetScroll or (revealSelected and query == "") then
		local offset = 0
		if revealSelected and query == "" and selectedIndex then
			offset = max(0, (selectedIndex - 1) * 22 + 4 - (pane:GetHeight() - 22) / 2)
		end
		pane.scrollBar:SetValue(min(offset, max(0, pane.range or 0)))
	end
	_G.HybridScrollFrame_SetOffset(pane, pane.scrollBar:GetValue())
	self:PaperDollTitlesPane_UpdateScrollFrame()
end

function S:PaperDollTitlesPane_Update(revealSelected)
	local pane = PaperDollTitlesPane
	local titles = pane.allTitles or {}
	wipe(titles)
	pane.allTitles = titles
	pane.selected = -1
	local noTitle = _G.PAPERDOLLFRAME_NO_TITLE or NONE
	tinsert(titles, {id = -1, name = noTitle, searchName = utf8.lower(noTitle)})
	local currentTitle = GetCurrentTitle()

	for i = 1, GetNumTitles() do
		local known = IsTitleKnown(i)
		if known and known ~= 0 then
			local name = trim(GetTitleName(i) or "")
			tinsert(titles, {id = i, name = name, searchName = utf8.lower(name)})
			if i == currentTitle then pane.selected = i end
		end
	end

	sort(titles, PlayerTitleSort)
	self:PaperDollTitlesPane_Filter(false, revealSelected)
end
local function UpdateEquipmentSetHover(row, forceHide)
	local hovered = not forceHide and row:IsVisible() and
		(row:IsMouseOver() or row.EditButton:IsMouseOver() or row.DeleteButton:IsMouseOver())
	local showActions = hovered and row.name ~= nil and row.name ~= ""
	row.EditButton:SetShown(showActions)
	row.DeleteButton:SetShown(showActions)
	row.HighlightBar:SetShown(hovered)
end

function S:PaperDollEquipmentManagerPane_Update()

	local _, setID = GetEquipmentSetInfoByName(PaperDollEquipmentManagerPane.selectedSetName or "")
	if setID then
		PaperDollEquipmentManagerPaneSaveSet:Enable()
		PaperDollEquipmentManagerPaneEquipSet:Enable()
	else
		PaperDollEquipmentManagerPaneSaveSet:Disable()
		PaperDollEquipmentManagerPaneEquipSet:Disable()

		if PaperDollEquipmentManagerPane.selectedSetName then
			PaperDollEquipmentManagerPane.selectedSetName = nil
			PaperDollFrame_ClearIgnoredSlots()
		end
	end

	local numSets = GetNumEquipmentSets()
	local numRows = numSets
	if numSets < MAX_EQUIPMENT_SETS_PER_PLAYER then
		numRows = numRows + 1
	end

	HybridScrollFrame_Update(PaperDollEquipmentManagerPane, numRows * 44 + PaperDollEquipmentManagerPaneEquipSet:GetHeight() + 20 , PaperDollEquipmentManagerPane:GetHeight())
	if not PaperDollEquipmentManagerPane.scrollBar.thumbTexture:IsShown() then
		PaperDollEquipmentManagerPane.scrollBar.thumbTexture:Show()
	end

	local scrollOffset = HybridScrollFrame_GetOffset(PaperDollEquipmentManagerPane)
	local buttons = PaperDollEquipmentManagerPane.buttons
	local selectedName = PaperDollEquipmentManagerPane.selectedSetName
	local name, texture, button

	for i = 1, #buttons do
		button = buttons[i]
		if (i + scrollOffset) <= numRows then
			button:Show()
			button:Enable()

			if (i + scrollOffset) <= numSets then
				name, texture = GetEquipmentSetInfo(i + scrollOffset)
				button.name = name
				button.text:SetText(name)
				button.text:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)

				if texture then
					button.icon:SetTexture(texture)
				else
					button.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
				end

				if selectedName and button.name == selectedName then
					button.SelectedBar:Show()
					GearManagerDialog.selectedSet = button
				else
					button.SelectedBar:Hide()
				end
			else
				button.name = nil
				button.text:SetText(L["New Set"])
				button.text:SetTextColor(GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b)
				button.icon:SetTexture("Interface\\Icons\\Spell_ChargePositive")
				button.SelectedBar:Hide()
			end

			UpdateEquipmentSetHover(button)

			if (i + scrollOffset) % 2 == 0 then
				button.Stripe:SetTexture(0.9, 0.9, 1)
				button.Stripe:SetAlpha(0.1)
				button.Stripe:Show()
			else
				button.Stripe:Hide()
			end
		else
			button:Hide()
		end
	end
end

local function SetScrollValue(self, value)
	if self.scrollBar.anim:IsPlaying() then
		self.scrollBar.anim:Stop()
	end
	self.scrollBar.anim.progress:SetChange(value)
	self.scrollBar.anim:Play()
end

local function Animation_OnMouseWheel(self, delta, stepSize)
	if not self.scrollBar:IsVisible() then return end

	self.times = self.times + 1

	if self.direction ~= delta then
		self.direction = delta
		self.times = 1
	end

	local minVal, maxVal = 0, self.range
	stepSize = (stepSize or self.stepSize or self.buttonHeight or self.scrollBar.scrollStep) * self.times

	if delta == 1 then
		SetScrollValue(self, max(minVal, self.scrollBar:GetValue() - stepSize))
	else
		SetScrollValue(self, min(maxVal, self.scrollBar:GetValue() + stepSize))
	end
end

local function CreateSmoothScrollAnimation(scrollBar, hybridScroll)
	local scrollFrame = scrollBar:GetParent()
	scrollFrame.times = 0
	scrollFrame.direction = -1

	scrollBar.anim = CreateAnimationGroup(scrollBar)
	scrollBar.anim.progress = scrollBar.anim:CreateAnimation("Progress")
	scrollBar.anim.progress:SetSmoothing("Out")
	scrollBar.anim.progress:SetDuration(0.5)

	scrollBar.anim.progress:SetScript("OnPlay", function(self)
		if (self:GetChange() >= self.Parent:GetParent().range) or (self:GetChange() <= 0) then
			self.Parent:GetParent().times = self.Parent:GetParent().times - 1
		end
	end)

	scrollBar.anim.progress:SetScript("OnFinished", function(self)
		self.Parent:GetParent().times = 0
	end)

	scrollFrame:SetScript("OnMouseWheel", Animation_OnMouseWheel)

	if not hybridScroll then
		scrollFrame:HookScript("OnScrollRangeChanged", function(self)
			self.range = select(2, self.scrollBar:GetMinMaxValues())
		end)
	end
end

local function PaneFadeFinishedFunc(frame)
	if frame.fadeInfo.mode == "OUT" then
		frame:Hide()
	end
end

local function PaneFadeInfo(frame)
	frame.FadeObject = {
		finishedFuncKeep = true,
		finishedArg1 = frame,
		finishedFunc = PaneFadeFinishedFunc
	}
end

function S:CharacterInit()
	local characterSettings = E.private.character
	if characterSettings and characterSettings.character then
		characterSettings = characterSettings.character
	end
	if not characterSettings or not characterSettings.enable or not E.private.skins.blizzard.enable or not E.private.skins.blizzard.character then return end
	characterSettings.player = characterSettings.player or {}
	characterSettings.pet = characterSettings.pet or {}

	local function UpdateCharacterEquipmentContents(inset)
		CharacterModelFrame:ClearAllPoints()
		CharacterModelFrame:SetPoint("CENTER", inset, "CENTER", 0, 0)
		CharacterModelFrameBackgroundTopLeft:ClearAllPoints()
		CharacterModelFrameBackgroundTopLeft:SetPoint("TOPLEFT", inset, "CENTER", -118, 168)
		local columnHeight = CharacterHeadSlot:GetHeight() * 8 + 4 * 7
		local columnOffset = math.max(0, (inset:GetHeight() - columnHeight) / 2)
		CharacterHeadSlot:ClearAllPoints()
		CharacterHeadSlot:SetPoint("TOPLEFT", inset, "TOPLEFT", 10, -columnOffset)
		CharacterHandsSlot:ClearAllPoints()
		CharacterHandsSlot:SetPoint("TOPRIGHT", inset, "TOPRIGHT", -8, -columnOffset)
		if CharacterItemLevelFrame then
			CharacterItemLevelFrame:ClearAllPoints()
			CharacterItemLevelFrame:SetParent(inset)
			CharacterItemLevelFrame:SetPoint("BOTTOM", CharacterSecondaryHandSlot, "TOP", 0, 6)
		end
	end

	local function UpdateCharacterEquipmentPosition()
		local inset = PaperDollFrame.EquipInset
		local statsInset = PaperDollFrame.showStrengthenStats and PaperDollFrame.StatsInset or PaperDollFrame.NewPanel
		inset:SetPoint("TOPLEFT", PaperDollFrame, "TOPLEFT", 4, -44)
		inset:SetPoint("BOTTOMRIGHT", statsInset, "BOTTOMLEFT", 0, 0)
		UpdateCharacterEquipmentContents(inset)
	end

	PaperDollFrame.EquipInset:HookScript("OnSizeChanged", UpdateCharacterEquipmentContents)

	UpdateCharacterEquipmentPosition()
	hooksecurefunc("PaperDollFrame_SetStrengthenEnabled", UpdateCharacterEquipmentPosition)

	PlayerTitleFrame:Kill()
	PlayerTitlePickerFrame:Kill()
	CharacterAttributesFrame:Kill()
	CharacterResistanceFrame:Kill()
	GearManagerToggleButton:Kill()
	DisableStrengthenFrame:Kill()

	PaperDollSidebarTabs:Kill()
	PaperDollFrameStrengthenFrame:SetAlpha(0)
	DisableStrengthenResetButton()

	for _, frame in next, { PaperDollFrameStrengthenFrame:GetChildren() } do
		frame:Kill()
	end
	PaperDollFrameStatsFrameLeftCategory:Kill()
	PaperDollFrameStatsFrameRightCategory:Kill()
	PaperDollFrameStatsFrameItemLevelCategory:Kill()






	SendServerMessage("GET_ALL_STRENGTHENING_STATS")

	local sidebarTabs = CreateFrame("Frame", "ElvUI_PaperDollSidebarTabs", PaperDollFrame)
	sidebarTabs:SetSize(SCROLL_WIDTH_SIRUS_STATS, 35)
	sidebarTabs:Point("BOTTOMRIGHT", CharacterFrame, "TOPRIGHT", -4, -48)

	local sidebarTabs3 = CreateFrame("Button", "ElvUI_PaperDollSidebarTab3", sidebarTabs)
	sidebarTabs3:SetID(3)
	sidebarTabs3.sidebarID = 3
	sidebarTabs3:Point("BOTTOMRIGHT", -30, 0)		S:PaperDollSidebarTab(sidebarTabs3)

	local sidebarTabs2 = CreateFrame("Button", "ElvUI_PaperDollSidebarTab2", sidebarTabs)
	sidebarTabs2:SetID(2)
	sidebarTabs2.sidebarID = 2
	sidebarTabs2:Point("RIGHT", ElvUI_PaperDollSidebarTab3, "LEFT", -4, 0)		S:PaperDollSidebarTab(sidebarTabs2)

	local sidebarTabs1 = CreateFrame("Button", "ElvUI_PaperDollSidebarTab1", sidebarTabs)
	sidebarTabs1:SetID(1)
	sidebarTabs1.sidebarID = 1
	sidebarTabs1:Point("RIGHT", ElvUI_PaperDollSidebarTab2, "LEFT", -4, 0)		S:PaperDollSidebarTab(sidebarTabs1)

	sidebarTabs1:RegisterEvent("UNIT_PORTRAIT_UPDATE")
	sidebarTabs1:RegisterEvent("UNIT_MODEL_CHANGED")
	sidebarTabs1:RegisterEvent("PLAYER_ENTERING_WORLD")

	sidebarTabs1.Icon:Hide()
	local portrait = CreateFrame("PlayerModel", nil, sidebarTabs1)
	portrait:SetInside(sidebarTabs1)
	portrait:SetFrameLevel(sidebarTabs1:GetFrameLevel() + 1)
	portrait:SetScript("OnUpdate", function(self) self:SetSequenceTime(0, 0) end)
	local hiderHolder = CreateFrame("Frame", nil, sidebarTabs1)
	hiderHolder:SetAllPoints()
	hiderHolder:SetFrameLevel(portrait:GetFrameLevel() + 1)
	sidebarTabs1.Hider:SetParent(hiderHolder)
	sidebarTabs1.Portrait = portrait

	local function UpdateCharacterPortrait(button)
		button.Portrait:SetUnit("player")
		button.Portrait:SetCamera(0)
	end

	UpdateCharacterPortrait(sidebarTabs1)
	sidebarTabs1:SetScript("OnEvent", function(self, _, unit)
		if unit and unit ~= "player" then return end
		UpdateCharacterPortrait(self)
	end)
	local previousOnShow = sidebarTabs1:GetScript("OnShow")
	sidebarTabs1:SetScript("OnShow", function(self)
		if previousOnShow then previousOnShow(self) end
		UpdateCharacterPortrait(self)
	end)

	local titlePane = CreateFrame("ScrollFrame", "PaperDollTitlesPane", PaperDollFrame, "HybridScrollFrameTemplate")
	titlePane:Hide()
	titlePane:SetSize(SCROLL_WIDTH_SIRUS_STATS_CHILD, 333)
	titlePane:Point("TOPRIGHT", CharacterFrame, -24, -85)
	PaneFadeInfo(titlePane)
	titlePane:SetFrameLevel(CharacterFrame:GetFrameLevel() + 1)

	titlePane.Search = CreateFrame("EditBox", "$parentSearch", titlePane)
	titlePane.Search:SetAutoFocus(false)
	titlePane.Search:Height(20)
	titlePane.Search:Point("BOTTOMLEFT", titlePane, "TOPLEFT", 4, 8)
	titlePane.Search:Point("BOTTOMRIGHT", titlePane, "TOPRIGHT", 14, 8)
	titlePane.Search:SetFontObject("GameFontHighlightSmall")
	titlePane.Search:SetMaxLetters(100)
	titlePane.Search:SetFrameLevel(titlePane:GetFrameLevel() + 2)
	S:HandleEditBox(titlePane.Search, nil, true)
	titlePane.Search.backdrop:ClearAllPoints()
	titlePane.Search.backdrop:SetAllPoints()

	titlePane.Search.searchIcon:ClearAllPoints()
	titlePane.Search.searchIcon:SetPoint("LEFT", 4, 0)
	titlePane.Search:SetTextInsets(22, 22, 0, 0)
	titlePane.Search.Instructions:SetPoint("TOPLEFT", titlePane.Search, "TOPLEFT", 22, 0)
	titlePane.Search.Instructions:SetPoint("BOTTOMRIGHT", titlePane.Search, "BOTTOMRIGHT", -22, 0)
	titlePane.Search.Instructions:SetText(L["Search"])
	titlePane.Search.clearButton:Hide()
	titlePane.Search:HookScript("OnTextChanged", function(self)
		local query = utf8.lower(trim(self:GetText() or ""))
		if query ~= titlePane.searchQuery then
			titlePane.revealGeneration = (titlePane.revealGeneration or 0) + 1
			S:PaperDollTitlesPane_Filter(true)
		end
	end)
	titlePane.Search:SetScript("OnEscapePressed", function(self)
		self:SetText("")
		self:ClearFocus()
	end)
	titlePane.Search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	titlePane.Search:SetScript("OnHide", function(self) self:ClearFocus() end)

	titlePane.EmptyText = titlePane:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	titlePane.EmptyText:SetPoint("TOPLEFT", 6, -8)
	titlePane.EmptyText:SetPoint("TOPRIGHT", -6, -8)
	titlePane.EmptyText:SetText(L["No matching titles."])
	titlePane.EmptyText:Hide()

	titlePane.scrollBar = CreateFrame("Slider", "$parentScrollBar", titlePane, "HybridScrollBarTemplate")
	titlePane.scrollBar:Width(20)
	titlePane.scrollBar:ClearAllPoints()
	titlePane.scrollBar:Point("TOPLEFT", titlePane, "TOPRIGHT", 3, -16)
	titlePane.scrollBar:Point("BOTTOMLEFT", titlePane, "BOTTOMRIGHT", 3, 16)
	S:HandleSirusScrollBar(titlePane.scrollBar)
	CreateSmoothScrollAnimation(titlePane.scrollBar, true)

	local function UpdateTitlesLayout()
		local showScrollBar = titlePane.scrollBar:IsShown()
		local width = SCROLL_WIDTH_SIRUS_STATS_CHILD + (showScrollBar and 0 or 18)
		titlePane:Width(width)
		titlePane:Point("TOPRIGHT", CharacterFrame, showScrollBar and -24 or -6, -85)
		titlePane.Search:Point("BOTTOMRIGHT", titlePane, "TOPRIGHT", showScrollBar and 14 or -4, 8)
		if titlePane.scrollChild then titlePane.scrollChild:Width(width) end
		for _, button in ipairs(titlePane.buttons or {}) do button:Width(width) end
		titlePane:UpdateScrollChildRect()
	end

	hooksecurefunc(titlePane.scrollBar, "Show", UpdateTitlesLayout)
	hooksecurefunc(titlePane.scrollBar, "Hide", UpdateTitlesLayout)
	HybridScrollFrame_OnLoad(titlePane)
	titlePane.update = S.PaperDollTitlesPane_UpdateScrollFrame
	HybridScrollFrame_CreateButtons(titlePane, "PlayerTitleButtonTemplate2", 0, -4)
	for _, button in ipairs(titlePane.buttons) do
		button.text:SetWordWrap(false)
		button.SelectedBar:SetAllPoints()
		button:SetScript("OnClick", function(self)
			if not self.titleId then return end
			PlaySound("igMainMenuOptionCheckBoxOff")
			SetCurrentTitle(self.titleId)
			titlePane.selected = self.titleId
			S:PaperDollTitlesPane_UpdateScrollFrame()
		end)
		button:SetScript("OnEnter", function(self)
			if self.titleId and self.text:GetStringWidth() > self.text:GetWidth() then
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:AddLine(self.text:GetText(), 1, 1, 1, true)
				GameTooltip:Show()
			end
		end)
		button:SetScript("OnLeave", HideStatTooltip)
		button:SetScript("OnHide", HideStatTooltip)
	end
	UpdateTitlesLayout()
	titlePane:HookScript("OnMouseWheel", function(self)
		self.revealGeneration = (self.revealGeneration or 0) + 1
	end)
	titlePane.scrollBar:HookScript("OnMouseDown", function()
		titlePane.revealGeneration = (titlePane.revealGeneration or 0) + 1
	end)
	titlePane:SetScript("OnShow", function(self)
		S:PaperDollTitlesPane_Update(true)
		self.revealGeneration = (self.revealGeneration or 0) + 1
		if self.searchQuery ~= "" then return end
		local generation, selected = self.revealGeneration, self.selected
		C_Timer:After(0, function()
			if self:IsVisible() and self.revealGeneration == generation and self.selected == selected and self.searchQuery == "" then
				S:PaperDollTitlesPane_Filter(false, true)
			end
		end)
	end)

	local statsPane = CreateFrame("ScrollFrame", "CharacterStatsPane", PaperDollFrame, "UIPanelScrollFrameTemplate")
	statsPane:SetSize(SCROLL_WIDTH_SIRUS_STATS_CHILD, 363)
	PaneFadeInfo(statsPane)
	statsPane.Categories = {}

	if not CharacterStatsPaneScrollBar then
		CharacterStatsPaneScrollBar = CreateFrame("Slider", "CharacterStatsPaneScrollBar", statsPane, "UIPanelScrollBarTemplate")
		CharacterStatsPaneScrollBar:SetValueStep(1)
		CharacterStatsPaneScrollBar:SetMinMaxValues(0, 0)
	end

	statsPane.scrollBar = CharacterStatsPaneScrollBar
	CharacterStatsPaneScrollBar:ClearAllPoints()
	CharacterStatsPaneScrollBar:Point("TOPLEFT", CharacterStatsPane, "TOPRIGHT", 3, -16)
	CharacterStatsPaneScrollBar:Point("BOTTOMLEFT", CharacterStatsPane, "BOTTOMRIGHT", 3, 16)
	S:HandleSirusScrollBar(CharacterStatsPaneScrollBar)

	CharacterStatsPaneScrollBar.scrollStep = 50
	CharacterStatsPane.scrollBarHideable = 1
	ScrollFrame_OnLoad(statsPane)
	ScrollFrame_OnScrollRangeChanged(statsPane)

	CreateSmoothScrollAnimation(CharacterStatsPaneScrollBar)

	local statsPaneScrollChild = CreateFrame("Frame", "CharacterStatsPaneScrollChild", statsPane)
	statsPaneScrollChild:SetSize(SCROLL_WIDTH_SIRUS_STATS_CHILD + 18, 0)
	statsPaneScrollChild:Point("TOPLEFT")

	for i = 1, 8 do
		local button = CreateFrame("Frame", "CharacterStatsPaneCategory"..i, statsPaneScrollChild)
		button:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD)

		button.Toolbar = CreateFrame("Button", nil, button)
		button.Toolbar:Height(24)
		button.Toolbar:Point("TOPLEFT", button, "TOPLEFT", 0, 0)
		button.Toolbar:Point("TOPRIGHT", button, "TOPRIGHT", 0, 0)

		button.Toolbar.Background = button.Toolbar:CreateTexture(nil, "BACKGROUND")
		button.Toolbar.Background:SetAllPoints()
		button.Toolbar.Background:SetTexture(E.Media.Textures.Highlight)
		button.Toolbar.Background:SetAlpha(0.3)

		button.NameText = button.Toolbar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		button.NameText:FontTemplate(nil, 11)
		button.NameText:Height(button.Toolbar:GetHeight())
		button.NameText:SetJustifyV("MIDDLE")
		button.NameText:Point("LEFT", button.Toolbar, "LEFT", 24, 0)
		button.NameText:Point("RIGHT", button.Toolbar, "RIGHT", -20, 0)
		button.NameText:SetJustifyH("CENTER")
		button.NameText:SetWordWrap(false)

		button.Toolbar.ToggleIcon = CreateFrame("Frame", nil, button.Toolbar)
		button.Toolbar.ToggleIcon:Size(14, 16)
		button.Toolbar.ToggleIcon:Point("RIGHT", button.NameText, "LEFT", -5, 0)
		button.Toolbar.ToggleIcon:EnableMouse(false)

		button.Toolbar.ToggleIcon.Horizontal = button.Toolbar.ToggleIcon:CreateTexture(nil, "ARTWORK")
		button.Toolbar.ToggleIcon.Horizontal:Size(8, 1)
		button.Toolbar.ToggleIcon.Horizontal:Point("CENTER", 0, -1)
		button.Toolbar.ToggleIcon.Horizontal:SetTexture(E.media.blankTex)
		button.Toolbar.ToggleIcon.Horizontal:SetVertexColor(.85, .85, .85)

		button.Toolbar.ToggleIcon.Vertical = button.Toolbar.ToggleIcon:CreateTexture(nil, "ARTWORK")
		button.Toolbar.ToggleIcon.Vertical:Size(1, 8)
		button.Toolbar.ToggleIcon.Vertical:Point("CENTER", 0, -1)
		button.Toolbar.ToggleIcon.Vertical:SetTexture(E.media.blankTex)
		button.Toolbar.ToggleIcon.Vertical:SetVertexColor(.85, .85, .85)

		button.Toolbar.GripAnchor = CreateFrame("Frame", nil, button.Toolbar)
		button.Toolbar.GripAnchor:Size(6, 10)
		button.Toolbar.GripAnchor:Point("LEFT", button.NameText, "RIGHT", 8, 0)

		button.Toolbar.DragHandle = CreateFrame("Button", nil, button.Toolbar)
		button.Toolbar.DragHandle:Size(16, 20)
		button.Toolbar.DragHandle:Point("CENTER", button.Toolbar.GripAnchor, "CENTER", 0, 0)
		button.Toolbar.DragHandle:EnableMouse(true)
		button.Toolbar.DragHandle:RegisterForDrag("LeftButton")
		button.Toolbar.DragHandle.isStatDragHandle = true
		button.Toolbar.DragHandle:SetScript("OnEnter", StatCategory_OnEnter)
		button.Toolbar.DragHandle:SetScript("OnLeave", StatCategory_OnLeave)
		button.Toolbar.DragHandle:SetScript("OnDragStart", function(self)
			self.isDragging = true
			StatCategory_OnLeave(self)
			PaperDollStatCategory_OnDragStart(self:GetParent():GetParent())
		end)
		button.Toolbar.DragHandle:SetScript("OnDragStop", function(self)
			if self.isDragging then
				self.isDragging = nil
				PaperDollStatCategory_OnDragStop(self:GetParent():GetParent())
			end
		end)
		button.Toolbar.DragHandle:SetScript("OnHide", function(self)
			StatCategory_OnLeave(self)
			self:GetScript("OnDragStop")(self)
		end)

		button.Toolbar.Grip = {}
		for row = 1, 3 do
			for column = 1, 2 do
				local dot = button.Toolbar.DragHandle:CreateTexture(nil, "ARTWORK")
				dot:Size(2)
				dot:Point("CENTER", button.Toolbar.GripAnchor, "CENTER", (column - 1) * 4 - 2, 4 - (row - 1) * 4)
				dot:SetTexture(E.media.blankTex)
				dot:SetVertexColor(.6, .6, .6)
				tinsert(button.Toolbar.Grip, dot)
			end
		end

		button.Toolbar:SetHighlightTexture(E.media.blankTex)
		button.Toolbar:GetHighlightTexture():SetAllPoints()
		button.Toolbar:GetHighlightTexture():SetVertexColor(1, 1, 1, .08)
		button.Toolbar:SetScript("OnEnter", StatCategory_OnEnter)
		button.Toolbar:SetScript("OnLeave", StatCategory_OnLeave)
		button.Toolbar:SetScript("OnHide", StatCategory_OnLeave)

		button.Toolbar:SetScript("OnClick", function(self)
			if self:GetParent().collapsed then
				PaperDollFrame_ExpandStatCategory(self:GetParent())
				CharacterStatsPane.collapsedData[self:GetParent().Category] = false
			else
				PaperDollFrame_CollapseStatCategory(self:GetParent())
				CharacterStatsPane.collapsedData[self:GetParent().Category] = true
			end
			if GameTooltip:IsShown() and GameTooltip:GetOwner() == self and self:IsMouseOver() then
				StatCategory_OnEnter(self)
			end
		end)

		button.Stats = {}
		button.Stats[1] = CreateFrame("Button", "$parentStat1", button)
		button.Stats[1]:Point("TOPLEFT", 0, -25)
		button.Stats[1]:Point("RIGHT", -4, 0)
		S:CharacterStatFrame(button.Stats[1],1)

		statsPane.Categories[i] = button
	end

	statsPane:SetScrollChild(statsPaneScrollChild)

	hooksecurefunc(CharacterStatsPaneScrollBar, "Show", function()
		statsPane:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD)
		statsPane:Point("TOPRIGHT", CharacterFrame, -24, -55)
		statsPaneScrollChild:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD)
		for _, button in next, statsPane.Categories do
			button:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD)
		end
	end)

	hooksecurefunc(CharacterStatsPaneScrollBar, "Hide", function()
		statsPane:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD + 18)
		statsPane:Point("TOPRIGHT", CharacterFrame, -6, -55)
		statsPaneScrollChild:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD + 18)
		for _, button in next, statsPane.Categories do
			button:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD + 18)
		end
	end)

	statsPane:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD + 18)
	statsPane:Point("TOPRIGHT", CharacterFrame, -6, -55)
	for _, button in next, statsPane.Categories do
		button:Width(SCROLL_WIDTH_SIRUS_STATS_CHILD + 18)
	end


	local equipmentManagerPane = CreateFrame("ScrollFrame", "PaperDollEquipmentManagerPane", PaperDollFrame, "HybridScrollFrameTemplate")
	equipmentManagerPane:Hide()
	equipmentManagerPane:SetSize(SCROLL_WIDTH_SIRUS_STATS_CHILD, 363)
	equipmentManagerPane:Point("TOPRIGHT", CharacterFrame, -24, -55)
	PaneFadeInfo(equipmentManagerPane)

	local btnsInsets = 4
	local btnSize = (SCROLL_WIDTH_SIRUS_STATS_CHILD - btnsInsets * 2) / 3
	equipmentManagerPane.EquipSet = CreateFrame("Button", "$parentEquipSet", equipmentManagerPane, "UIPanelButtonTemplate")
	equipmentManagerPane.EquipSet:SetText(EQUIPSET_EQUIP)
	equipmentManagerPane.EquipSet:SetSize(btnSize, 22)
	equipmentManagerPane.EquipSet:Point("TOPLEFT", equipmentManagerPane, "TOPLEFT", 0, 0)
	S:HandleButton(equipmentManagerPane.EquipSet)

	equipmentManagerPane.EquipSet:SetScript("OnClick", function()
		local selectedSetName = PaperDollEquipmentManagerPane.selectedSetName
		if selectedSetName and selectedSetName ~= "" then
			PlaySound("igCharacterInfoTab")
			EquipmentManager_EquipSet(selectedSetName)
		end
	end)

	equipmentManagerPane.SaveSet = CreateFrame("Button", "$parentSaveSet", equipmentManagerPane, "UIPanelButtonTemplate")
	equipmentManagerPane.SaveSet:SetText(SAVE)
	equipmentManagerPane.SaveSet:SetSize(btnSize, 22)
	equipmentManagerPane.SaveSet:Point("LEFT", "$parentEquipSet", "RIGHT", 4, 0)
	S:HandleButton(equipmentManagerPane.SaveSet)

	equipmentManagerPane.SaveSet:SetScript("OnClick", GearManagerDialogSaveSet_OnClick)

	equipmentManagerPane.Undress = CreateFrame("Button", "$parentUndressSet", equipmentManagerPane, "UIPanelButtonTemplate")
	equipmentManagerPane.Undress:SetText(L["Undress"])
	equipmentManagerPane.Undress:SetSize(btnSize, 22)
	equipmentManagerPane.Undress:Point("LEFT", "$parentSaveSet", "RIGHT", 4, 0)

	equipmentManagerPane.Undress:SetScript("OnClick", function()
		for i = 1,19 do
			PickupInventoryItem(i)
			PutItemInBackpack()
		end
	end)
	S:HandleButton(equipmentManagerPane.Undress)

	equipmentManagerPane.scrollBar = CreateFrame("Slider", "$parentScrollBar", equipmentManagerPane, "HybridScrollBarTemplate")
	equipmentManagerPane.scrollBar:Width(20)
	equipmentManagerPane.scrollBar:ClearAllPoints()
	equipmentManagerPane.scrollBar:Point("TOPLEFT", equipmentManagerPane, "TOPRIGHT", 3, -16)
	equipmentManagerPane.scrollBar:Point("BOTTOMLEFT", equipmentManagerPane, "BOTTOMRIGHT", 3, 16)
	S:HandleSirusScrollBar(equipmentManagerPane.scrollBar)

	CreateSmoothScrollAnimation(equipmentManagerPane.scrollBar, true)

	local function UpdateEquipmentManagerLayout()
		local showScrollBar = equipmentManagerPane.scrollBar:IsShown()
		local width = SCROLL_WIDTH_SIRUS_STATS_CHILD + (showScrollBar and 0 or 18)
		equipmentManagerPane:Width(width)
		equipmentManagerPane:Point("TOPRIGHT", CharacterFrame, showScrollBar and -24 or -6, -55)

		local buttonWidth = (width - btnsInsets * 2) / 3
		equipmentManagerPane.EquipSet:Width(buttonWidth)
		equipmentManagerPane.SaveSet:Width(buttonWidth)
		equipmentManagerPane.Undress:Width(buttonWidth)

		if equipmentManagerPane.scrollChild then
			equipmentManagerPane.scrollChild:Width(width)
		end
		for _, button in ipairs(equipmentManagerPane.buttons or {}) do
			button:Width(width)
		end
		equipmentManagerPane:UpdateScrollChildRect()
	end

	hooksecurefunc(equipmentManagerPane.scrollBar, "Show", UpdateEquipmentManagerLayout)
	hooksecurefunc(equipmentManagerPane.scrollBar, "Hide", UpdateEquipmentManagerLayout)

	equipmentManagerPane:SetFrameLevel(CharacterFrame:GetFrameLevel() + 1)
	equipmentManagerPane.EquipSet:SetFrameLevel(equipmentManagerPane:GetFrameLevel() + 3)
	equipmentManagerPane.SaveSet:SetFrameLevel(equipmentManagerPane:GetFrameLevel() + 3)
	equipmentManagerPane.Undress:SetFrameLevel(equipmentManagerPane:GetFrameLevel() + 3)

	HybridScrollFrame_OnLoad(equipmentManagerPane)
	equipmentManagerPane.update = S.PaperDollEquipmentManagerPane_Update
	HybridScrollFrame_CreateButtons(equipmentManagerPane, "GearSetButtonTemplate2", 0, -(equipmentManagerPane.EquipSet:GetHeight() + 4))
	UpdateEquipmentManagerLayout()

	local function EquipmentAction_OnEnter(self)
		UpdateEquipmentSetHover(self:GetParent())
		if self.isDeleteAction then
			self.texture:SetVertexColor(1, .25, .25)
		else
			self.texture:SetVertexColor(unpack(E.media.rgbvaluecolor))
		end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(self.isDeleteAction and DELETE or L["Edit Name/Icon"])
		GameTooltip:Show()
	end

	local function EquipmentAction_OnHide(self)
		self.texture:SetVertexColor(.7, .7, .7)
		HideStatTooltip(self)
	end

	local function EquipmentAction_OnLeave(self)
		EquipmentAction_OnHide(self)
		UpdateEquipmentSetHover(self:GetParent())
	end

	for _, button in ipairs(equipmentManagerPane.buttons) do
		button.text:ClearAllPoints()
		button.text:Point("LEFT", button, "LEFT", 44, 0)
		button.text:Point("RIGHT", button, "RIGHT", -56, 0)
		button.text:SetWordWrap(false)
		button.DeleteButton.isDeleteAction = true
		button.DeleteButton:ClearAllPoints()
		button.DeleteButton:Point("RIGHT", button, "RIGHT", -4, 0)
		button.EditButton:ClearAllPoints()
		button.EditButton:Point("RIGHT", button.DeleteButton, "LEFT", -4, 0)

		for _, action in ipairs({button.EditButton, button.DeleteButton}) do
			action:Size(22)
			action.texture:ClearAllPoints()
			action.texture:Point("CENTER", action, "CENTER", 0, 0)
			action.texture:Size(action.isDeleteAction and 12 or 20)
			if action.isDeleteAction then
				action.texture:SetTexture(E.Media.Textures.Close)
			end
			action.texture:SetDesaturated(true)
			action.texture:SetAlpha(1)
			action.texture:SetVertexColor(.7, .7, .7)
			action:SetScript("OnMouseDown", nil)
			action:SetScript("OnMouseUp", nil)
			action:SetScript("OnEnter", EquipmentAction_OnEnter)
			action:SetScript("OnLeave", EquipmentAction_OnLeave)
			action:SetScript("OnHide", EquipmentAction_OnHide)
		end

		button:HookScript("OnEnter", function(self) UpdateEquipmentSetHover(self) end)
		button:HookScript("OnLeave", function(self) UpdateEquipmentSetHover(self) end)
		button:HookScript("OnHide", function(self)
			UpdateEquipmentSetHover(self, true)
			HideStatTooltip(self)
		end)
	end

	local equipmentUpdateTimer
	local function UpdateEquipmentManager()
		if equipmentUpdateTimer then
			E:CancelTimer(equipmentUpdateTimer)
			equipmentUpdateTimer = nil
		end
		if equipmentManagerPane:IsShown() then
			S:PaperDollEquipmentManagerPane_Update()
		end
	end

	equipmentManagerPane:RegisterEvent("EQUIPMENT_SWAP_FINISHED")
	equipmentManagerPane:RegisterEvent("EQUIPMENT_SETS_CHANGED")
	equipmentManagerPane:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	equipmentManagerPane:RegisterEvent("BAG_UPDATE")

	equipmentManagerPane:SetScript("OnShow", UpdateEquipmentManager)

	equipmentManagerPane:SetScript("OnHide", function()
		if equipmentUpdateTimer then
			E:CancelTimer(equipmentUpdateTimer)
			equipmentUpdateTimer = nil
		end
		PaperDollFrame_ClearIgnoredSlots()
		GearManagerDialogPopup:Hide()
		StaticPopup_Hide("CONFIRM_SAVE_EQUIPMENT_SET")
		StaticPopup_Hide("CONFIRM_OVERWRITE_EQUIPMENT_SET")
	end)

	equipmentManagerPane:SetScript("OnEvent", function(self, event, ...)
		if not self:IsShown() then return end

		if event == "EQUIPMENT_SWAP_FINISHED" then
			local completed, setName = ...
			if completed then
				self.selectedSetName = setName
				UpdateEquipmentManager()
			end
		elseif event == "EQUIPMENT_SETS_CHANGED" then
			UpdateEquipmentManager()
		elseif (event == "PLAYER_EQUIPMENT_CHANGED" or event == "BAG_UPDATE") and not equipmentUpdateTimer then
			equipmentUpdateTimer = E:ScheduleTimer(UpdateEquipmentManager, .05)
		end
	end)

	GearManagerDialogPopup:SetParent(PaperDollFrame)
	GearManagerDialogPopup:ClearAllPoints()
	GearManagerDialogPopup:SetPoint("LEFT", CharacterFrame, "RIGHT")

	local playerSettings = E.private.character.character and E.private.character.character.player or E.private.character.player or {}
	S:PaperDoll_InitStatCategories(PAPERDOLL_STATCATEGORY_DEFAULTORDER, playerSettings.orderName or "", playerSettings.collapsedName or {}, "player")

	PaperDollFrame:RegisterEvent("PLAYER_TALENT_UPDATE")

	PaperDollFrame:HookScript("OnEvent", function(self, event, ...)
		if not self:IsVisible() then return end
		if event == "PLAYER_ENTERING_WORLD" or event == "DISPLAY_SIZE_CHANGED" then
			CenterCharacterHeader()
		end

		local unit = ...
		if event == "KNOWN_TITLES_UPDATE" or (event == "UNIT_NAME_UPDATE" and unit == "player") then
			if PaperDollTitlesPane:IsShown() then
				S:PaperDollTitlesPane_Update()
			end

		end

		if unit == "player" then
			if event == "UNIT_LEVEL" then
				S:PaperDollFrame_SetLevel()
			elseif event == "UNIT_DAMAGE" or event == "PLAYER_DAMAGE_DONE_MODS" or event == "UNIT_ATTACK_SPEED" or event == "UNIT_RANGEDDAMAGE" or event == "UNIT_ATTACK" or event == "UNIT_STATS" or event == "UNIT_RANGED_ATTACK_POWER" then
				S:PaperDollFrame_UpdateStats()
			elseif event == "UNIT_RESISTANCES" then
				S:PaperDollFrame_UpdateStats()
			end
		end

		if event == "COMBAT_RATING_UPDATE" then
			S:PaperDollFrame_UpdateStats()
		elseif event == "PLAYER_TALENT_UPDATE" then
			S:PaperDollFrame_SetLevel()
		end
	end)

	PaperDollFrame:HookScript("OnShow", function()
		CenterCharacterHeader()
		local playerSettings = E.private.character.character and E.private.character.character.player or E.private.character.player or {}
	S:PaperDoll_InitStatCategories(PAPERDOLL_STATCATEGORY_DEFAULTORDER, playerSettings.orderName or "", playerSettings.collapsedName or {}, "player")

		S:PaperDollFrame_SetLevel()

	end)


	S:PaperDollFrame_UpdateSidebarTabs()






	PetModelFrameRotateLeftButton:Point("TOPLEFT", PetPaperDollFrame, "TOPLEFT", 27, -80)












end


local Slots = {"HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "ShirtSlot", "TabardSlot", "WristSlot",
		"HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot", "Trinket0Slot", "Trinket1Slot",
		"MainHandSlot", "SecondaryHandSlot", "RangedSlot"
	}

function S:ColorItemCharacterBorder()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.character then return end
	local enabled = E.db.general.characterInfo.highlightBlackDiamonds
	for _, slotName in ipairs(Slots) do
		local link = enabled and GetInventoryItemLink("player", GetInventorySlotInfo(slotName))
		self:UpdateBlackDiamondHighlight(_G["Character"..slotName], link)
	end
end

function S:ColorItemInspectBorder()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.inspect then return end
	local unit = InspectFrame and InspectFrame:IsShown() and InspectFrame.unit
	local enabled = E.db.general.characterInfo.highlightBlackDiamonds
	for _, slotName in ipairs(Slots) do
		local link = enabled and unit and GetInventoryItemLink(unit, GetInventorySlotInfo(slotName))
		self:UpdateBlackDiamondHighlight(_G["Inspect"..slotName], link)
	end
end

function S:ColorizeStatPane(frame)
	if frame.leftGrad then return end

	local r, g, b = 0.8, 0.8, 0.8
	frame.leftGrad = frame:CreateTexture(nil, "BORDER")
	frame.leftGrad:Width(frame:GetWidth() * .5)
	frame.leftGrad:Height(frame:GetHeight())
	frame.leftGrad:Point("LEFT", frame, "CENTER")
	frame.leftGrad:SetTexture(E.media.blankTex)
	frame.leftGrad:SetGradientAlpha("Horizontal", r, g, b, 0.35, r, g, b, 0)

	frame.rightGrad = frame:CreateTexture(nil, "BORDER")
	frame.rightGrad:Width(frame:GetWidth() * .5)
	frame.rightGrad:Height(frame:GetHeight())
	frame.rightGrad:Point("RIGHT", frame, "CENTER")
	frame.rightGrad:SetTexture(E.Media.Textures.White8x8)
	frame.rightGrad:SetGradientAlpha("Horizontal", r, g, b, 0, r, g, b, 0.35)
end

local SetSwap = {overlays = {}}
SetSwap.SPELL = 374135
SetSwap.SLOTS = {"Head", "Shoulder", "Chest", "Hands", "Legs"}
SetSwap.GROUPS = {
	[1] = {{1041, 1043}, {1073, 1074}, {1110, 1111}},
	[3] = {{1044, 1045, 1046}, {1076, 1077, 1078}, {1116, 1117, 1118}},
	[4] = {{1047, 1048, 1049}, {1079, 1080, 1081}, {1119, 1120, 1121}},
	[5] = {{1065, 1066}, {1102, 1103}, {1122, 1123}},
	[6] = {{1058, 1059, 1060}, {1092, 1093, 1094}, {1095, 1096, 1097}, {1125, 1126, 1127}, {1128, 1129, 1130}},
	[8] = {{1050, 1051, 1052}, {1082, 1083, 1084}, {1134, 1135, 1136}},
	[9] = {{1053, 1054, 1055}, {1085, 1086, 1087}, {1137, 1138, 1139}},
	[11] = {{cat = 1056, bear = 1057}, {cat = 1088, bear = 1089}, {cat = 1141, bear = 1142}},
}
SetSwap.LEGACY = {
	[1] = {30118, 30119, 30120, 30121, 30122, 103411, 103412, 103413, 103414, 103415, 151605, 151606, 151607, 151608, 151609},
	[3] = {30139, 30140, 30141, 30142, 30143, 103431, 103432, 103433, 103434, 103435, 151625, 151626, 151627, 151628, 151629},
	[4] = {30144, 30145, 30146, 30148, 30149, 103436, 103437, 103438, 103439, 103440, 151630, 151631, 151632, 151633, 151634},
	[5] = {30150, 30151, 30152, 30153, 30154, 103441, 103442, 103443, 103444, 103445, 151635, 151636, 151637, 151638, 151639},
	[6] = {
		80861, 80867, 80927, 81241, 82812, 87494, 87589, 87601, 87612, 90600,
		103491, 103492, 103493, 103494, 103495, 103496, 103497, 103498, 103499, 103500,
		151685, 151686, 151687, 151688, 151689, 151690, 151691, 151692, 151693, 151694,
	},
	[8] = {30196, 30205, 30206, 30207, 30210, 103466, 103467, 103468, 103469, 103470, 151660, 151661, 151662, 151663, 151664},
	[9] = {30211, 30212, 30213, 30214, 30215, 103471, 103472, 103473, 103474, 103475, 151665, 151666, 151667, 151668, 151669},
	[11] = {30222, 30223, 30228, 30229, 30230, 103481, 103482, 103483, 103484, 103485, 151675, 151676, 151677, 151678, 151679},
}

function SetSwap.SpecName(spec)
	if spec == "cat" then return L["Cat"], "Interface\\Icons\\Ability_Druid_CatForm" end
	if spec == "bear" then return L["Bear"], "Interface\\Icons\\Ability_Racial_BearForm" end
	if spec then return GetTalentTabInfo(spec) end
	return L["Choose manually"]
end

function SetSwap:Selected()
	local spec = E.private.character.itemSetSwapSpec
	if self.isDruid and (spec == "cat" or spec == "bear") then return spec end
	if spec == 1 or spec == 3 or (spec == 2 and not self.isDruid) then return spec end
end

function SetSwap:BuildIndex()
	if self.byItem or not _G.EJ_ITEMSET_DATA then return end
	local classID = select(3, UnitClass("player"))
	self.isDruid = classID == 11
	self.specs = self.isDruid and {1, "cat", "bear", 3} or {1, 2, 3}
	self.byItem, self.groups, self.setIDs, self.loading, self.targets = {}, {}, {}, {}, {}
	for _, group in ipairs(SetSwap.GROUPS[classID] or {}) do
		for _, setID in pairs(group) do
			self.groups[setID] = group
		end
	end
	for _, itemID in ipairs(SetSwap.LEGACY[classID] or {}) do
		self.byItem[itemID] = false
	end
	local buckets = {}
	for _, set in pairs(_G.EJ_ITEMSET_DATA) do
		if set[5] == classID and set[7] == 0 and set[9] == 3 and set[10] == 0 and (find(set[3], "^Т[456]%.") or find(set[3], "^T[456]%.")) then
			for _, itemID in ipairs(set[8]) do
				local slot = select(4, _G.GetItemInfoInstant(itemID))
				if slot == "INVTYPE_ROBE" then slot = "INVTYPE_CHEST" end
				if slot and slot ~= "" then
					local key = set[3].."|"..set[2].."|"..slot
					local bucket = buckets[key] or {}
					buckets[key] = bucket
					bucket[#bucket + 1] = itemID
					self.byItem[itemID] = bucket
				else
					self.byItem[itemID] = false
				end
			end
		end
	end
end

function SetSwap:SetID(itemID)
	if self.setIDs[itemID] then return self.setIDs[itemID] end
	local setID = select(16, GetItemInfoEx(itemID))
	if setID and setID > 0 then
		self.setIDs[itemID] = setID
	elseif not self.loading[itemID] then
		self.loading[itemID] = true
		GetItemInfo(itemID)
	end
	return setID
end

function SetSwap:ItemSpecs(itemID)
	local bucket = self.byItem[itemID]
	if not bucket then return end
	if self.targets[itemID] then return self.targets[itemID] end
	local own = self:SetID(itemID)
	local group = self.groups[own]
	if not group then return end
	local avail, complete = {}, true
	for _, id in ipairs(bucket) do
		local setID = self:SetID(id)
		if not setID or setID == 0 then complete = false end
		for spec, target in pairs(group) do
			if target ~= own and target == setID then
				if avail[spec] then return end
				avail[spec] = id
			end
		end
	end
	if not complete then return end
	for spec, target in pairs(group) do
		if target ~= own and not avail[spec] then return end
	end
	self.targets[itemID] = avail
	return avail
end

function SetSwap:Refresh()
	if InCombatLockdown() then return end
	self:BuildIndex()
	if not self.byItem then return end
	local spec = self:Selected()
	self.anySpec = {}
	for _, overlay in ipairs(self.overlays) do
		overlay.itemID = GetInventoryItemID("player", overlay.slotID)
		overlay.avail = self:ItemSpecs(overlay.itemID)
		if overlay.avail then
			for s in pairs(overlay.avail) do
				self.anySpec[s] = true
			end
		end
		local isSet = overlay.itemID and self.byItem[overlay.itemID] ~= nil
		local active = isSet and (not spec or not overlay.avail or overlay.avail[spec])
		overlay:SetAttribute("type", active and "spell" or nil)
		if not active then
			overlay:SetBackdropBorderColor(0.4, 0.4, 0.4)
		elseif overlay.avail then
			overlay:SetBackdropBorderColor(0.1, 0.9, 0.3)
		else
			overlay:SetBackdropBorderColor(1, 0.8, 0.1)
		end
		overlay:SetShown(self.mode and isSet)
	end
	self.button:SetChecked(self.mode)
end

function SetSwap:Release()
	self.pending = nil
	if self.held then
		self.held = nil
		_G.ChooseItemFrame:RegisterCustomEvent("TOKEN_CHOICE_UPDATE")
	end
end

function SetSwap:SetMode(on)
	if InCombatLockdown() then return end
	self:Release()
	self.mode = on
	self:Refresh()
end

function SetSwap:Hold(overlay)
	if self.pending then
		self:Release()
		return
	end
	local spec = self:Selected()
	local slot = overlay.slotID
	if not (self.mode and spec and overlay.avail and overlay.avail[spec]) or InCombatLockdown() then return end
	if GetInventoryItemID("player", slot) ~= overlay.itemID or _G.ChooseItemFrame:IsShown() then return end
	local guid = C_Item.GetInventoryItemGUID("player", slot)
	if not guid then return end

	local pending = {slot = slot, itemID = overlay.itemID, guid = guid, spec = spec, targets = overlay.avail, expires = GetTime() + 5}
	self.pending = pending
	self.held = true
	_G.ChooseItemFrame:UnregisterCustomEvent("TOKEN_CHOICE_UPDATE")
	C_Timer:After(5, function()
		if self.pending == pending then self:Release() end
	end)
end

function SetSwap:MatchesSource(pending)
	return self.mode and not InCombatLockdown() and GetTime() < pending.expires and self:Selected() == pending.spec
		and GetInventoryItemID("player", pending.slot) == pending.itemID
		and C_Item.GetInventoryItemGUID("player", pending.slot) == pending.guid
end

function SetSwap:MatchChoice(pending)
	if not self:MatchesSource(pending) then return end
	local expected = {}
	local count = 0
	for spec, itemID in pairs(pending.targets) do
		expected[itemID] = spec
		count = count + 1
	end
	if _G.C_ItemChoice.GetNumOptions() ~= count then return end
	local match
	for i = 1, count do
		local itemID, amount, optionSpec = _G.C_ItemChoice.GetOptionInfo(i)
		local spec = expected[itemID]
		if not spec or amount ~= 1 or optionSpec ~= (self.isDruid and 2 or spec) then return end
		expected[itemID] = nil
		if spec == pending.spec then match = i end
	end
	return match
end

function SetSwap:OnChoice()
	if not self.held then return end
	local pending = self.pending
	self.pending = nil
	C_Timer:After(0, function()
		if not self.pending then self:Release() end
	end)
	local index = pending and self:MatchChoice(pending)
	if not index or not _G.C_ItemChoice.RequestOptionReward(index) then
		_G.ChooseItemFrame:OnEvent("TOKEN_CHOICE_UPDATE")
	end
end

function SetSwap:OnEvent(event, arg1, arg2)
	if event == "TOKEN_CHOICE_UPDATE" then
		self:OnChoice()
	elseif event == "TOKEN_CHOICE_CLOSE" then
		self:Release()
		C_Timer:After(0.2, function() SetSwap:Refresh() end)
		C_Timer:After(1, function() SetSwap:Refresh() end)
	elseif event == "ITEM_DATA_LOAD_RESULT" then
		if self.loading and self.loading[arg1] then
			self.loading[arg1] = nil
			if arg2 then self:Refresh() end
		end
	elseif event == "UI_ERROR_MESSAGE" or event == "PLAYER_REGEN_DISABLED" then
		self:Release()
	elseif event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_INTERRUPTED" then
		if arg1 == "player" and arg2 == self.spellName then self:Release() end
	elseif event ~= "UNIT_INVENTORY_CHANGED" or arg1 == "player" then
		if self.pending and not self:MatchesSource(self.pending) then self:Release() end
		self:Refresh()
	end
end

function SetSwap:ShowMenu()
	self:Release()
	self:Refresh()
	if not self.anySpec then return end
	local spec = self:Selected()
	local menu = {{text = L["Item set swap spec"], isTitle = true, notCheckable = true}}
	for _, key in ipairs(self.specs) do
		local name, icon = SetSwap.SpecName(key)
		menu[#menu + 1] = {text = name, icon = icon, checked = spec == key, disabled = not self.anySpec[key], func = function()
			E.private.character.itemSetSwapSpec = key
			SetSwap:Refresh()
		end}
	end
	menu[#menu + 1] = {text = L["Choose manually"], checked = spec == nil, func = function()
		E.private.character.itemSetSwapSpec = nil
		SetSwap:Refresh()
	end}
	self.menu = self.menu or CreateFrame("Frame", "ElvUI_ItemSetSwapMenu", E.UIParent, "UIDropDownMenuTemplate")
	_G.EasyMenu(menu, self.menu, self.button, 0, 0, "MENU")
end

function SetSwap.OverlayOnEnter(overlay)
	if GetInventoryItemID("player", overlay.slotID) ~= overlay.itemID then
		SetSwap:Refresh()
	end
	GameTooltip:SetOwner(overlay, "ANCHOR_RIGHT")
	GameTooltip:SetInventoryItem("player", overlay.slotID)
	local spec = SetSwap:Selected()
	if overlay.avail then
		local names = {}
		for _, key in ipairs(SetSwap.specs) do
			if overlay.avail[key] then names[#names + 1] = SetSwap.SpecName(key) end
		end
		GameTooltip:AddLine(format(L["Can be swapped to: %s"], table.concat(names, ", ")), 0.1, 0.9, 0.3)
	end
	if overlay:GetAttribute("type") then
		GameTooltip:AddLine(format(L["Click: swap (%s)"], SetSwap.SpecName(overlay.avail and spec)), 0.1, 0.9, 0.3)
	elseif spec then
		GameTooltip:AddLine(format(L["Does not swap to %s"], SetSwap.SpecName(spec)), 0.6, 0.6, 0.6)
	end
	GameTooltip:Show()
end

function SetSwap.OverlayPreClick(overlay)
	if overlay:GetAttribute("type") then SetSwap:Hold(overlay) end
end

function SetSwap.Setup(button)
	if SetSwap.button or InCombatLockdown() or not _G.C_ItemChoice or not _G.ChooseItemFrame then return end
	SetSwap.button = button
	SetSwap.spellName = GetSpellInfo(SetSwap.SPELL)
	SetSwap:BuildIndex()
	button:HookScript("OnHide", function() SetSwap:Release() end)

	local toggle = CreateFrame("Button", "ElvUI_ItemSetSwapToggle", button, "SecureActionButtonTemplate")
	toggle:SetAllPoints(button)
	toggle:SetFrameLevel(button:GetFrameLevel() + 2)
	toggle:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	toggle:SetAttribute("shift-type1", "spell")
	toggle:SetAttribute("spell", SetSwap.spellName)
	toggle:SetScript("PostClick", function(_, mouseButton)
		if IsShiftKeyDown() and mouseButton == "LeftButton" then return end
		if mouseButton == "RightButton" then
			SetSwap:ShowMenu()
		else
			SetSwap:SetMode(not SetSwap.mode)
		end
	end)
	toggle:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetHyperlink("spell:"..SetSwap.SPELL)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["Left click: swap mode, right click: spec"], 0.1, 0.9, 0.3)
		GameTooltip:AddLine(format(L["Spec: %s"], SetSwap.SpecName(SetSwap:Selected())), 1, 1, 1)
		GameTooltip:Show()
	end)
	toggle:SetScript("OnLeave", GameTooltip_Hide)

	for _, name in ipairs(SetSwap.SLOTS) do
		local slot = _G["Character"..name.."Slot"]
		local overlay = CreateFrame("Button", "ElvUI_ItemSetSwap"..name, slot, "SecureActionButtonTemplate")
		overlay.slotID = slot:GetID()
		overlay:SetAllPoints(slot)
		overlay:SetFrameLevel(slot:GetFrameLevel() + 5)
		overlay:RegisterForClicks("LeftButtonUp")
		overlay:SetAttribute("spell", SetSwap.spellName)
		overlay:SetAttribute("target-slot", overlay.slotID)
		overlay:SetBackdrop({edgeFile = E.media.blankTex, edgeSize = 2})
		overlay:SetScript("OnEnter", SetSwap.OverlayOnEnter)
		overlay:SetScript("OnLeave", GameTooltip_Hide)
		overlay:SetScript("PreClick", SetSwap.OverlayPreClick)
		overlay:Hide()
		tinsert(SetSwap.overlays, overlay)
	end

	local events = CreateFrame("Frame")
	events:RegisterCustomEvent("TOKEN_CHOICE_UPDATE")
	events:RegisterCustomEvent("TOKEN_CHOICE_CLOSE")
	events:RegisterEvent("ITEM_DATA_LOAD_RESULT")
	events:RegisterEvent("PLAYER_REGEN_DISABLED")
	events:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	events:RegisterEvent("UI_ERROR_MESSAGE")
	events:RegisterEvent("UNIT_SPELLCAST_FAILED")
	events:RegisterEvent("UNIT_INVENTORY_CHANGED")
	events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	events:RegisterEvent("PLAYER_REGEN_ENABLED")
	events:SetScript("OnEvent", function(_, ...) SetSwap:OnEvent(...) end)
	SetSwap:Refresh()
end

local function LoadSkin()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.character then return end

	S:HandlePortraitFrame(CharacterFrame)

	CenterCharacterHeader()
	if PaperDollFrame_UpdateSpellButtons and not CharacterFrame.HeaderPositionHooked then
		hooksecurefunc("PaperDollFrame_UpdateSpellButtons", CenterCharacterHeader)
		CharacterFrame.HeaderPositionHooked = true
	end

	local characterTabs = {}
	for i = 1, #CHARACTERFRAME_SUBFRAMES do
		local tab = _G["CharacterFrameTab"..i]
		if tab then
			S:HandleSirusTab(tab)
			characterTabs[i] = tab
		end
	end
	S:HandleSirusTabFlow(characterTabs, "PetPaperDollFrame_UpdateIsAvailable")

	GearManagerDialog:StripTextures()
	GearManagerDialog:CreateBackdrop("Transparent")
	GearManagerDialog.backdrop:Point("TOPLEFT", 5, -2)
	GearManagerDialog.backdrop:Point("BOTTOMRIGHT", -1, 4)

	S:HandleCloseButton(GearManagerDialogClose)

	for i = 1, 10 do
		_G["GearSetButton"..i]:StripTextures()
		_G["GearSetButton"..i]:StyleButton()
		_G["GearSetButton"..i]:CreateBackdrop("Default")
		_G["GearSetButton"..i].backdrop:SetAllPoints()
		_G["GearSetButton"..i.."Icon"]:SetTexCoords()
		_G["GearSetButton"..i.."Icon"]:SetInside()
	end

	S:HandleButton(GearManagerDialogDeleteSet)
	S:HandleButton(GearManagerDialogEquipSet)
	S:HandleButton(GearManagerDialogSaveSet)

	GearManagerDialogPopup:StripTextures()
	GearManagerDialogPopup:CreateBackdrop("Transparent")
	GearManagerDialogPopup.backdrop:Point("TOPLEFT", 5, -2)
	GearManagerDialogPopup.backdrop:Point("BOTTOMRIGHT", -4, 8)

	GearManagerDialogPopup:Height(287 + 15)
	GearManagerDialogPopupScrollFrame:Height(184 + 15)
	GearManagerDialogPopup.BorderBox:StripTextures()
	S:HandleEditBox(GearManagerDialogPopupSearchBox)

	S:HandleEditBox(GearManagerDialogPopupEditBox)

	GearManagerDialogPopupScrollFrame:StripTextures()
	S:HandleSirusScrollBar(GearManagerDialogPopupScrollFrameScrollBar)

	for i = 1, NUM_GEARSET_ICONS_SHOWN do
		local button = _G["GearManagerDialogPopupButton"..i]

		if button then
			local icon = button.icon
			button:StripTextures()
			button:StyleButton(true)

			icon:SetTexCoords()
			_G["GearManagerDialogPopupButton"..i.."Icon"]:SetTexture(nil)

			icon:SetInside()
			button:SetFrameLevel(button:GetFrameLevel() + 2)
			if not button.backdrop then
				button:CreateBackdrop("Default")
				button.backdrop:SetAllPoints()
			end
		end
	end

	S:HandleButton(GearManagerDialogPopupOkay)
	S:HandleButton(GearManagerDialogPopupCancel)

	PaperDollFrame:StripTextures(true)

	PaperDollFrame.NewPanel:StripTextures()
	S:ColorizeStatPane(PaperDollFrameStrengthenFrame.Title)
	PaperDollFrameStrengthenFrame.Title.Background:SetAlpha(0)

	S:HandleButton(PaperDollFrameStrengthenFrame.ResetButton)

	for i = 1, C_PlayerInfo.GetNumBonusStats() do
		local statPlus = _G["PaperDollFrameStrengthenFrameStat"..i.."Plus"]
		if statPlus then
			statPlus:StripTextures()
			S:HandleButton(statPlus)
			statPlus:SetNormalTexture(E.Media.Textures.Plus)
			statPlus:GetNormalTexture():SetInside()
			statPlus:SetPushedTexture(E.Media.Textures.Plus)
			statPlus:GetPushedTexture():SetInside()
			statPlus:SetDisabledTexture(E.Media.Textures.Plus)
			statPlus:GetDisabledTexture():SetInside()
			statPlus:GetDisabledTexture():SetDesaturated(true)
			statPlus:GetParent().Background:SetTexture(1, 1, 1)
			statPlus:GetParent().Background:SetAlpha(0.07)
		end
	end

	PaperDollSidebarTabs:StripTextures()

	C_Timer:After(0,function()
		if PaperDollFrameItemSetSwapButton then
			PaperDollFrameItemSetSwapButton:StripTextures()
			S:HandleButton(PaperDollFrameItemSetSwapButton)
			PaperDollFrameItemSetSwapButton.Icon:SetTexCoords()
			PaperDollFrameItemSetSwapButton:ClearAllPoints()
			PaperDollFrameItemSetSwapButton:SetParent(ElvUI_PaperDollSidebarTabs and ElvUI_PaperDollSidebarTabs or PaperDollSidebarTabs)
			PaperDollFrameItemSetSwapButton:Size(32)
			local level = ElvUI_PaperDollSidebarTab1 and ElvUI_PaperDollSidebarTab1:GetFrameLevel() or PaperDollSidebarTab1:GetFrameLevel()
			local point = ElvUI_PaperDollSidebarTab1 and ElvUI_PaperDollSidebarTab1 or PaperDollSidebarTab1
			PaperDollFrameItemSetSwapButton:SetFrameLevel(level+1)
			PaperDollFrameItemSetSwapButton:SetPoint("RIGHT",point,"LEFT",-4,0)
			SetSwap.Setup(PaperDollFrameItemSetSwapButton)
		end
	end)
	PaperDollFrame.StatsInset:StripTextures()
	PaperDollFrame.EquipInset:StripTextures()
	CharacterModelFrame:CreateBackdrop()
	CharacterModelFrame.backdrop:SetOutside(CharacterModelFrameBackgroundOverlay)
	local characterSettings = E.private.character.character or E.private.character
	if characterSettings.enable then
		CharacterModelFrame.backdrop:Hide()
	else
		for _, category in ipairs({ PaperDollFrameStatsFrameItemLevelCategory, PaperDollFrameStatsFrameLeftCategory, PaperDollFrameStatsFrameRightCategory }) do
			S:ColorizeStatPane(category)
			category.Background:SetAlpha(0)
			if category.Highlight then
				category.Highlight:SetTexture(1, 1, 1, 0.3)
				category.Highlight:SetAllPoints()
			end
		end
		for i = 1, 6 do
			for _, row in ipairs({ _G["PlayerStatFrameLeft"..i], _G["PlayerStatFrameRight"..i] }) do
				row.Background:SetTexture(1, 1, 1)
				row.Background:SetAlpha(0.07)
				row.Background:SetAllPoints()
			end
		end
	end
	CharacterModelFrame:DisableDrawLayer("OVERLAY")

	S:HandleControlFrame(CharacterModelFrame.controlFrame)

	S:ColorizeStatPane(CharacterItemLevelFrame)
	CharacterItemLevelFrame.ilvlbackground:SetAlpha(0)

	PlayerTitleFrame:StripTextures()
	PlayerTitleFrame:CreateBackdrop("Default")
	PlayerTitleFrame.backdrop:Point("TOPLEFT", 20, 3)
	PlayerTitleFrame.backdrop:Point("BOTTOMRIGHT", -16, 14)
	PlayerTitleFrame.backdrop:SetFrameLevel(PlayerTitleFrame:GetFrameLevel())
	S:HandleNextPrevButton(PlayerTitleFrameButton)
	PlayerTitleFrameButton:ClearAllPoints()
	PlayerTitleFrameButton:Point("RIGHT", PlayerTitleFrame.backdrop, "RIGHT", -2, 0)

	PlayerTitlePickerScrollFrame:StripTextures()
	PlayerTitlePickerScrollFrame:CreateBackdrop("Transparent")

	for i = 1, #PlayerTitlePickerScrollFrame.buttons do
		PlayerTitlePickerScrollFrame.buttons[i].text:FontTemplate()
		PlayerTitlePickerScrollFrame.buttons[i].Stripe:SetTexture(0.9, 0.9, 1)
		PlayerTitlePickerScrollFrame.buttons[i].Stripe:SetAlpha(0.1)
	end

	S:HandleSirusScrollBar(PlayerTitlePickerScrollFrameScrollBar)

	for i = 1, #PAPERDOLL_SIDEBARS do
		local tab = _G["PaperDollSidebarTab"..i]
		if tab then
			tab:CreateBackdrop()
			tab.Icon:SetAllPoints()
			tab.Highlights:SetTexture(1, 1, 1, .3)
			tab.Highlights:SetAllPoints()
			tab.Hider:SetTexture(0.4, 0.4, 0.4, 0.4)
			tab.Hider:SetAllPoints()
			tab.TabBg:Kill()
		end
	end

	if CharacterCustomizationButton then
		CharacterCustomizationButton:ClearAllPoints()
		CharacterCustomizationButton:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 18, -18)

		CharacterCustomizationButton:Size(28, 28)
		CharacterCustomizationButton:CreateBackdrop()

		if CharacterCustomizationButton.NormalTexture then
			CharacterCustomizationButton.NormalTexture:SetInside()
			CharacterCustomizationButton.NormalTexture:SetTexCoords()
		end

		if CharacterCustomizationButton.HighlightTexture then
			CharacterCustomizationButton.HighlightTexture:SetTexture(1, 1, 1, 0.3)
			CharacterCustomizationButton.HighlightTexture:SetInside()
		end

		if CharacterCustomizationButton.DisabledTexture then
			CharacterCustomizationButton.DisabledTexture:SetInside()
			CharacterCustomizationButton.DisabledTexture:SetTexCoords()
		end

		local calendar = _G.CharacterAdventCalendarButton
		if calendar then
			local function PositionCalendarButton()
				calendar:ClearAllPoints()
				if CharacterCustomizationButton:IsShown() then
					calendar:SetPoint("TOPLEFT", CharacterCustomizationButton, "TOPRIGHT", 6, 0)
				else
					calendar:SetPoint("TOPLEFT", CharacterCustomizationButton, "TOPLEFT")
				end
			end

			calendar:Size(28)
			if calendar.UpdateState then
				hooksecurefunc(calendar, "UpdateState", PositionCalendarButton)
			end
			PositionCalendarButton()
		end
	end

	_G["GearManagerToggleButton"]:Size(26, 32)
	_G["GearManagerToggleButton"]:CreateBackdrop("Default")

	GearManagerToggleButton:GetNormalTexture():SetTexCoord(0.1875, 0.8125, 0.125, 0.90625)
	GearManagerToggleButton:GetPushedTexture():SetTexCoord(0.1875, 0.8125, 0.125, 0.90625)
	GearManagerToggleButton:GetHighlightTexture():SetTexture(1, 1, 1, 0.3)
	GearManagerToggleButton:GetHighlightTexture():SetAllPoints()

	local popoutButtonOnEnter = function(btn) btn.icon:SetVertexColor(unpack(E.media.rgbvaluecolor)) end
	local popoutButtonOnLeave = function(btn) btn.icon:SetVertexColor(1, 1, 1) end

	local slots = {
		[1] = "HeadSlot", [2] = "NeckSlot", [3] = "ShoulderSlot", [4] = "ShirtSlot", [5] = "ChestSlot",
		[6] = "WaistSlot", [7] = "LegsSlot", [8] = "FeetSlot", [9] = "WristSlot", [10] = "HandsSlot",
		[11] = "Finger0Slot", [12] = "Finger1Slot", [13] = "Trinket0Slot", [14] = "Trinket1Slot",
		[15] = "BackSlot", [16] = "MainHandSlot", [17] = "SecondaryHandSlot", [18] = "RangedSlot", [19] = "TabardSlot"
	}

	for _, slotName in ipairs(slots) do
		slots[slotName] = GetInventorySlotInfo(slotName)
	end

	local durabilitySlots = {
		HeadSlot = true, ShoulderSlot = true, ChestSlot = true, WristSlot = true, HandsSlot = true,
		WaistSlot = true, LegsSlot = true, FeetSlot = true, MainHandSlot = true, SecondaryHandSlot = true, RangedSlot = true
	}

	local itemLevelExcluded = { ShirtSlot = true, TabardSlot = true }

	for _, slotName in ipairs(slots) do
		local slotFrame = _G["Character"..slotName]
		local icon = _G["Character"..slotName.."IconTexture"]
		local cooldown = _G["Character"..slotName.."Cooldown"]
		local popout = _G["Character"..slotName.."PopoutButton"]

		slotFrame:StripTextures()
		slotFrame:StyleButton(false)
		slotFrame:SetTemplate("Default", true, true)

		if not itemLevelExcluded[slotName] then
			slotFrame.ItemLevel = slotFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		end

		if durabilitySlots[slotName] then
			slotFrame.DurabilityInfo = slotFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		end

		slotFrame.equipmentIcon = icon
		icon:SetTexCoords()
		icon:SetInside()

		slotFrame:SetFrameLevel(PaperDollFrame:GetFrameLevel() + 2)

		if cooldown then
			E:RegisterCooldown(cooldown)
		end

		if popout then
			popout:StripTextures()
			popout:HookScript("OnEnter", popoutButtonOnEnter)
			popout:HookScript("OnLeave", popoutButtonOnLeave)

			popout.icon = popout:CreateTexture(nil, "ARTWORK")
			popout.icon:Size(24)
			popout.icon:Point("CENTER")
			popout.icon:SetTexture(E.Media.Textures.ArrowUp)

			if slotFrame.verticalFlyout then
				popout.icon:SetRotation(S.ArrowRotation.down)
			else
				popout.icon:SetRotation(S.ArrowRotation.right)
			end
		end
	end

	hooksecurefunc("PaperDollItemSlotButton_Update", function(button)
		if button.equipmentIcon then
			S:UpdateEquipmentIcon(button, GetInventoryItemID("player", button:GetID()))
		end
	end)

	local function ColorItemBorder()
		for _, slotName in ipairs(slots) do
			local target = _G["Character"..slotName]
			local slotId = slots[slotName]
			local itemId = GetInventoryItemID("player", slotId)
			local rarity = itemId and GetInventoryItemQuality("player", slotId)
			S:UpdateEquipmentIcon(target, itemId)

			if rarity then
				target:SetBackdropBorderColor(E:GetItemQualityColor(rarity))
			else
				target:SetBackdropBorderColor(unpack(E.media.bordercolor))
			end

			S:UpdateEquipmentGradient(target, slotName, rarity)
		end

		S:ColorItemCharacterBorder()
	end

	local equipmentInfoStyle = {}
	local function UpdateEquipmentInfo()
		local db = E.db.general.characterInfo
		local font = LSM:Fetch("font", db.font)
		local updateStyle = equipmentInfoStyle.font ~= font or
			equipmentInfoStyle.fontSize ~= db.fontSize or
			equipmentInfoStyle.fontOutline ~= db.fontOutline or
			equipmentInfoStyle.itemLevelPosition ~= db.itemLevelPosition or
			equipmentInfoStyle.itemLevelXOffset ~= db.itemLevelXOffset or
			equipmentInfoStyle.itemLevelYOffset ~= db.itemLevelYOffset or
			equipmentInfoStyle.durabilityPosition ~= db.durabilityPosition or
			equipmentInfoStyle.durabilityXOffset ~= db.durabilityXOffset or
			equipmentInfoStyle.durabilityYOffset ~= db.durabilityYOffset
		if updateStyle then
			equipmentInfoStyle.font = font
			equipmentInfoStyle.fontSize = db.fontSize
			equipmentInfoStyle.fontOutline = db.fontOutline
			equipmentInfoStyle.itemLevelPosition = db.itemLevelPosition
			equipmentInfoStyle.itemLevelXOffset = db.itemLevelXOffset
			equipmentInfoStyle.itemLevelYOffset = db.itemLevelYOffset
			equipmentInfoStyle.durabilityPosition = db.durabilityPosition
			equipmentInfoStyle.durabilityXOffset = db.durabilityXOffset
			equipmentInfoStyle.durabilityYOffset = db.durabilityYOffset
		end

		for _, slotName in ipairs(slots) do
			local slotFrame = _G["Character"..slotName]
			local slotId = slots[slotName]

			if slotFrame then
				if slotFrame.ItemLevel then
					local text, r, g, b = ""

					if db.showItemLevel then
						local itemId = GetInventoryItemID("player", slotId)

						if itemId then
							local _, _, rarity, itemLevel = GetItemInfo(itemId)

							if itemLevel then
								text = tostring(itemLevel)

								if db.itemLevelQualityColor then
									r, g, b = E:GetItemQualityColor(rarity)
								end
							end
						end
					end

					if r then
						slotFrame.ItemLevel:SetTextColor(r, g, b)
					else
						slotFrame.ItemLevel:SetTextColor(1, 1, 1)
					end

					if updateStyle then
						slotFrame.ItemLevel:ClearAllPoints()
						slotFrame.ItemLevel:SetPoint(db.itemLevelPosition, slotFrame, db.itemLevelXOffset, db.itemLevelYOffset)
						slotFrame.ItemLevel:FontTemplate(font, db.fontSize, db.fontOutline)
					end
					slotFrame.ItemLevel:SetText(text)
				end

				if slotFrame.DurabilityInfo then
					local text = ""

					if db.showDurability then
						local current, maximum = GetInventoryItemDurability(slotId)

						if current and maximum and maximum > 0 and (not db.durabilityOnlyDamaged or current < maximum) then
							local r, g, b = E:ColorGradient(current / maximum, 1, 0, 0, 1, 1, 0, 0, 1, 0)
							text = format("%s%.0f%%|r", E:RGBToHex(r, g, b), (current / maximum) * 100)
						end
					end

					if updateStyle then
						slotFrame.DurabilityInfo:ClearAllPoints()
						slotFrame.DurabilityInfo:SetPoint(db.durabilityPosition, slotFrame, db.durabilityXOffset, db.durabilityYOffset)
						slotFrame.DurabilityInfo:FontTemplate(font, db.fontSize, db.fontOutline)
					end
					slotFrame.DurabilityInfo:SetText(text)
				end
			end
		end
	end

	local socketUpdateTimer
	local function UpdateCharacterEquipmentSockets()
		if socketUpdateTimer then
			E:CancelTimer(socketUpdateTimer)
			socketUpdateTimer = nil
		end
		if not CharacterFrame:IsShown() then
			S:ResetSocketRetry("character")
			return
		end

		ColorItemBorder()
		UpdateEquipmentInfo()
		S:UpdateModelBackground(CharacterModelFrame, "player")

		S:RetrySocketInfo("character", 10, 0.2, function()
			if not CharacterFrame:IsShown() then return false end

			local dataPending
			for _, slotName in ipairs(slots) do
				if S:HandleSirusEquipmentSocketInfo(_G["Character"..slotName], slots[slotName], S.EquipmentSlotAnchors[slotName], slotName) then
					dataPending = true
				end
			end

			return dataPending
		end)
	end

	S.UpdateCharacterEquipmentSockets = UpdateCharacterEquipmentSockets

	local equipmentWatcher = CreateFrame("Frame")
	equipmentWatcher:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	equipmentWatcher:RegisterEvent("UNIT_INVENTORY_CHANGED")
	equipmentWatcher:RegisterEvent("SOCKET_INFO_CLOSE")
	equipmentWatcher:RegisterEvent("ITEM_DATA_LOAD_RESULT")
	equipmentWatcher:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
	equipmentWatcher:SetScript("OnEvent", function(_, event, arg)
		if (event == "UNIT_INVENTORY_CHANGED" and arg ~= "player") or not CharacterFrame:IsShown() or (event == "ITEM_DATA_LOAD_RESULT" and not IsEquippedItem(arg)) then return end
		if event == "UPDATE_INVENTORY_DURABILITY" then
			if not socketUpdateTimer then UpdateEquipmentInfo() end
			return
		end
		if socketUpdateTimer then return end
		socketUpdateTimer = E:ScheduleTimer(UpdateCharacterEquipmentSockets, 0.1)
	end)

	CharacterFrame:HookScript("OnShow", UpdateCharacterEquipmentSockets)
	hooksecurefunc("PaperDollFrame_SetBackground", function()
		S:UpdateModelBackground(CharacterModelFrame, "player")
	end)

	local function HandleResistanceFrame(frameName)
		for i = 1, 5 do
			local frame = _G[frameName..i]
			frame:Size(24)
			frame:SetTemplate("Default")

			if i ~= 1 then
				frame:ClearAllPoints()
				frame:Point("TOP", _G[frameName..i-1], "BOTTOM", 0, -(E.Border + E.Spacing))
			end

			select(1, _G[frameName..i]:GetRegions()):SetInside()
			select(1, _G[frameName..i]:GetRegions()):SetDrawLayer("ARTWORK")
			select(2, _G[frameName..i]:GetRegions()):SetDrawLayer("OVERLAY")
		end
	end

	HandleResistanceFrame("MagicResFrame")

	select(1, MagicResFrame1:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.25, 0.32421875)
	select(1, MagicResFrame2:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.0234375, 0.09765625)
	select(1, MagicResFrame3:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.13671875, 0.2109375)
	select(1, MagicResFrame4:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.36328125, 0.4375)
	select(1, MagicResFrame5:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.4765625, 0.55078125)

	S:HandleDropDownBox(PlayerStatFrameLeftDropDown, 140)
	S:HandleDropDownBox(PlayerStatFrameRightDropDown, 140)
	CharacterAttributesFrame:StripTextures()

	PetPaperDollFrame:StripTextures(true)

	S:HandleRotateButton(PetModelFrameRotateLeftButton)
	S:HandleRotateButton(PetModelFrameRotateRightButton)
	PetModelFrameRotateRightButton:SetPoint("TOPLEFT", PetModelFrameRotateLeftButton, "TOPRIGHT", 3, 0)

	HandleResistanceFrame("PetMagicResFrame")

	select(1, PetMagicResFrame1:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.25, 0.32421875)
	select(1, PetMagicResFrame2:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.0234375, 0.09765625)
	select(1, PetMagicResFrame3:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.13671875, 0.2109375)
	select(1, PetMagicResFrame4:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.36328125, 0.4375)
	select(1, PetMagicResFrame5:GetRegions()):SetTexCoord(0.21875, 0.8125, 0.4765625, 0.55078125)

	PetAttributesFrame:StripTextures()

	PetPaperDollFrameExpBar:StripTextures()
	PetPaperDollFrameExpBar:SetStatusBarTexture(E.media.normTex)
	E:RegisterStatusBar(PetPaperDollFrameExpBar)
	PetPaperDollFrameExpBar:CreateBackdrop("Default")

	local function updHappiness(self)
		local happiness = GetPetHappiness()
		local _, isHunterPet = HasPetUI()
		if not happiness or not isHunterPet then return end

		local texture = self:GetRegions()
		if happiness == 1 then
			texture:SetTexCoord(0.41, 0.53, 0.06, 0.30)
		elseif happiness == 2 then
			texture:SetTexCoord(0.22, 0.345, 0.06, 0.30)
		elseif happiness == 3 then
			texture:SetTexCoord(0.04, 0.15, 0.06, 0.30)
		end
	end

	PetPaperDollPetInfo:SetPoint("TOPLEFT", PetModelFrameRotateLeftButton, "BOTTOMLEFT", 9, -3)
	PetPaperDollPetInfo:GetRegions():SetTexCoord(0.04, 0.15, 0.06, 0.30)
	PetPaperDollPetInfo:SetFrameLevel(PetModelFrame:GetFrameLevel() + 2)
	PetPaperDollPetInfo:CreateBackdrop("Default")
	PetPaperDollPetInfo:Size(24, 24)
	updHappiness(PetPaperDollPetInfo)

	PetPaperDollPetInfo:RegisterEvent("UNIT_HAPPINESS")
	PetPaperDollPetInfo:SetScript("OnEvent", updHappiness)
	PetPaperDollPetInfo:SetScript("OnShow", updHappiness)

	PetPaperDollFrameCompanionFrame:StripTextures()

	S:HandleRotateButton(CompanionModelFrameRotateLeftButton)
	S:HandleRotateButton(CompanionModelFrameRotateRightButton)
	CompanionModelFrameRotateRightButton:SetPoint("TOPLEFT", CompanionModelFrameRotateLeftButton, "TOPRIGHT", 3, 0)

	S:HandleButton(CompanionSummonButton)

	S:HandleNextPrevButton(CompanionPrevPageButton)
	S:HandleNextPrevButton(CompanionNextPageButton)

	ReputationFrame:StripTextures(true)

	for i = 1, NUM_FACTIONS_DISPLAYED do
		local factionRow = _G["ReputationBar"..i]
		local factionBar = _G["ReputationBar"..i.."ReputationBar"]
		local factionButton = _G["ReputationBar"..i.."ExpandOrCollapseButton"]
		local headerButton = _G["ReputationBar"..i.."HeaderButton"]

		factionRow:StripTextures(true)			S:HandleSirusStatusBar(factionBar)

		factionButton:SetNormalTexture(E.Media.Textures.Minus)
		factionButton:GetNormalTexture():Size(15)
		factionButton:SetHighlightTexture(nil)

		if headerButton then
			if headerButton.HighlightLeft then headerButton.HighlightLeft:Kill() end
			if headerButton.HighlightRight then headerButton.HighlightRight:Kill() end
			if headerButton.HighlightMiddle then headerButton.HighlightMiddle:Kill() end
			if headerButton.Name then headerButton.Name:Kill() end

			local arrow = headerButton:CreateTexture(nil, "ARTWORK")
			arrow:Size(15)
			arrow:SetPoint("LEFT", 5, 0)
			headerButton.collapseArrow = arrow
		end
	end

	local function UpdateFaction()
		local factionOffset = FauxScrollFrame_GetOffset(ReputationListScrollFrame)
		local factionIndex, factionRow, factionButton, headerButton
		local numFactions = GetNumFactions()
		for i = 1, NUM_FACTIONS_DISPLAYED, 1 do
			factionRow = _G["ReputationBar"..i]
			factionButton = _G["ReputationBar"..i.."ExpandOrCollapseButton"]
			headerButton = _G["ReputationBar"..i.."HeaderButton"]
			factionIndex = factionOffset + i
			if factionIndex <= numFactions then
				if headerButton and headerButton:IsShown() then
					if headerButton.Left then headerButton.Left:SetTexture() end
					if headerButton.Right then headerButton.Right:SetTexture() end
					if headerButton.Middle then headerButton.Middle:SetTexture() end

					S:SetSirusCollapseIcon(headerButton, factionRow.isCollapsed)
				end

				S:SetSirusCollapseIcon(factionButton, factionRow.isCollapsed)

				local normal, pushed = factionButton:GetNormalTexture(), factionButton:GetPushedTexture()
				if normal then
					normal:SetTexCoord(0, 1, 0, 1)
					normal:Size(15)
				end
				if pushed then
					pushed:SetTexture(factionRow.isCollapsed and E.Media.Textures.Plus or E.Media.Textures.Minus)
					pushed:SetTexCoord(0, 1, 0, 1)
					pushed:Size(15)
				end
			end
		end
	end
	hooksecurefunc("ReputationFrame_Update", UpdateFaction)

	ReputationListScrollFrame:StripTextures()
	S:HandleSirusScrollBar(ReputationListScrollFrameScrollBar)

	ReputationDetailFrame:StripTextures()
	ReputationDetailFrame:SetTemplate("Transparent")
	ReputationDetailFrame.TextContainer:StripTextures()
	ReputationDetailFrame.TextContainer.ShadowOverlay:StripTextures()

	S:HandleCloseButton(ReputationDetailCloseButton)
	ReputationDetailCloseButton:Point("TOPRIGHT", 3, 4)

	S:HandleCheckBox(ReputationDetailAtWarCheckBox)
	ReputationDetailAtWarCheckBox:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-SwordCheck")
	S:HandleCheckBox(ReputationDetailInactiveCheckBox)
	S:HandleCheckBox(ReputationDetailMainScreenCheckBox)

	TokenFrame:StripTextures(true)

	for _, button in next, { ReputationFrame.TutorialButton, TokenFrame.TutorialButton } do
		button:ClearAllPoints()
		button:SetPoint("TOPLEFT", 6, -2)
		button:SetSize(28, 28)
		S:HandleSirusTutorialButton(button)
	end

	local function SkinTokenButtons()
		local scrollFrame = TokenFrameContainer
		local offset = HybridScrollFrame_GetOffset(scrollFrame)
		local buttons = scrollFrame.buttons
		local numButtons = #buttons
		local _, name, isHeader, isExpanded, extraCurrencyType, icon
		local button, index

		for i = 1, numButtons do
			index = offset+i
			name, isHeader, isExpanded, _, _, _, extraCurrencyType, icon = GetCurrencyListInfo(index)
			button = buttons[i]

			if not button.isSkinned then
				if button.HighlightLeft then button.HighlightLeft:Kill() end
				if button.HighlightRight then button.HighlightRight:Kill() end
				if button.HighlightMiddle then button.HighlightMiddle:Kill() end

				button.SelectedTexture = button:CreateTexture()
				S:HandleSelectedTexture(button.SelectedTexture)

				if button.HeaderButton then
					if button.HeaderButton.HighlightLeft then button.HeaderButton.HighlightLeft:Kill() end
					if button.HeaderButton.HighlightRight then button.HeaderButton.HighlightRight:Kill() end
					if button.HeaderButton.HighlightMiddle then button.HeaderButton.HighlightMiddle:Kill() end

					local arrow = button.HeaderButton:CreateTexture(nil, "ARTWORK")
					arrow:Size(15)
					arrow:SetPoint("LEFT", 5, 0)
					button.HeaderButton.collapseArrow = arrow

					if button.HeaderButton.Name then
						button.HeaderButton.Name:SetPoint("LEFT", 24, 0)
					end
				end

				button.isSkinned = true
			end

			button.SelectedTexture:SetShown(name and not isHeader and name == TokenFrame.selectedToken)

			if isHeader and button.HeaderButton then
				if button.HeaderButton.Left then button.HeaderButton.Left:SetTexture() end
				if button.HeaderButton.Right then button.HeaderButton.Right:SetTexture() end
				if button.HeaderButton.Middle then button.HeaderButton.Middle:SetTexture() end

				local arrow = button.HeaderButton.collapseArrow
				if arrow then
					S:SetSirusCollapseIcon(button.HeaderButton, not isExpanded)
				end
			end

			if name or name == "" then
				if not isHeader then
					if extraCurrencyType == 1 then
						button.icon:SetTexCoords()
					elseif extraCurrencyType == 2 then
						local factionGroup = UnitFactionGroup("player")
						if factionGroup then
							button.icon:SetTexture("Interface\\TargetingFrame\\UI-PVP-"..factionGroup)
							button.icon:SetTexCoord(0.03125, 0.59375, 0.03125, 0.59375)
						else
							button.icon:SetTexCoords()
						end
					else
						button.icon:SetTexture(icon)
						button.icon:SetTexCoords()
					end
				end
			end
		end
	end
	hooksecurefunc("TokenFrame_Update", SkinTokenButtons)
	hooksecurefunc(TokenFrameContainer, "update", SkinTokenButtons)

	S:HandleSirusScrollBar(TokenFrameContainerScrollBar)

	TokenFramePopup:StripTextures()
	TokenFramePopup:SetTemplate("Transparent")

	if TokenFramePopupCloseButton then
		S:HandleCloseButton(TokenFramePopupCloseButton)
	end	S:HandleCheckBox(TokenFramePopupInactiveCheckBox)
	S:HandleCheckBox(TokenFramePopupBackpackCheckBox)

	local flyoutFrame = _G.EquipmentFlyoutFrame
	if flyoutFrame then
		local flyoutHighlight = _G.EquipmentFlyoutFrameHighlight
		if flyoutHighlight then flyoutHighlight:StripTextures() end

		local function UpdateFlyoutLayers()
			local source = flyoutFrame.button
			if not source then return end

			local level = source:GetFrameLevel() + 10
			flyoutFrame:SetFrameStrata("DIALOG")
			flyoutFrame:SetFrameLevel(level)
			local buttons = flyoutFrame.buttonFrame
			if buttons then
				buttons:SetFrameLevel(level + 1)
				buttons:EnableMouse(true)
			end
			local nav = flyoutFrame.NavigationFrame
			if nav then
				nav:SetFrameLevel(level + 1)
				nav:EnableMouse(true)
				for _, button in next, { nav.PrevButton, nav.NextButton } do
					button:SetFrameLevel(level + 2)
				end
			end
			for _, button in next, flyoutFrame.buttons or {} do
				button:SetFrameLevel(level + 2)
				if button.cooldown then button.cooldown:SetFrameLevel(level + 3) end
			end
		end

		local function SkinFlyout()
			local buttons = _G.EquipmentFlyoutFrameButtons
			if buttons then
				for i = 1, buttons.numBGs or 1 do
					local bg = buttons["bg"..i]
					if bg then bg:SetAlpha(0) end
				end
				buttons:DisableDrawLayer("ARTWORK")
				if not buttons.isSkinned then
					buttons:SetTemplate("Transparent")
					buttons.isSkinned = true
				end
			end

			local navFrame = flyoutFrame.NavigationFrame
			if navFrame then
				if not navFrame.isSkinned then
					navFrame:StripTextures()
					navFrame:SetTemplate("Transparent")
					navFrame.isSkinned = true
				end
				if navFrame.PrevButton then
					S:HandleNextPrevButton(navFrame.PrevButton, "left")
				end
				if navFrame.NextButton then
					S:HandleNextPrevButton(navFrame.NextButton, "right")
				end
			end

			if flyoutFrame.buttons then
				for _, button in next, flyoutFrame.buttons do
					if button and not button.isSkinned then
						if button.NormalTexture then button.NormalTexture:SetAlpha(0) end
						if button.HighlightTexture then button.HighlightTexture:SetAlpha(0) end
						button:SetTemplate("Default", true)
						if button.icon then
							button.icon:SetTexCoords()
							button.icon:SetInside()
						end
						button.isSkinned = true
					end
				end
			end
			UpdateFlyoutLayers()
		end

		SkinFlyout()
		hooksecurefunc("EquipmentFlyout_UpdateItems", SkinFlyout)
	end

	if CharacterAmmoSlot then
		S:DisableFrameInteraction(CharacterAmmoSlot)
	end
end

S:AddCallback("Skin_Character", LoadSkin)

S:AddCallback("Character", S.CharacterInit)
