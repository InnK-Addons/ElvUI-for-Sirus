local E, L = unpack(ElvUI)
local BL = E:GetModule('Blizzard')

local _G = _G
local CreateFrame, InCombatLockdown = CreateFrame, InCombatLockdown
local C_ChallengeMode, C_InstanceEncounters = C_ChallengeMode, C_InstanceEncounters
local GetWorldElapsedTimers, GetWorldElapsedTime = GetWorldElapsedTimers, GetWorldElapsedTime
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local format = string.format
local WIDTH, PAD, ROW = 280, 10, 19
local INNER = WIDTH - 2 * PAD
local panel, hidden, trackerAnchor, timerID, preview, questsOpen, collapsed

local function Clock(seconds)
	seconds = floor(abs(seconds))
	return format('%02d:%02d', floor(seconds / 60), seconds % 60)
end

local function Label(parent, side, x, y, size)
	local text = parent:CreateFontString(nil, 'OVERLAY')
	text:FontTemplate(nil, size, 'SHADOWOUTLINE')
	text:SetShadowColor(0, 0, 0, 1)
	text:SetPoint(side, parent, side, x, y)
	text:SetWordWrap(false)
	return text
end

local function Bar(side, y, height, r, g, b)
	local bar = CreateFrame('StatusBar', nil, panel)
	bar:SetPoint(side, PAD, y)
	bar:SetSize(INNER, height)
	bar:SetStatusBarTexture(E.media.normTex)
	bar:SetStatusBarColor(r, g, b)
	bar:CreateBackdrop('Default')
	bar.backdrop:SetBackdropColor(.075, .085, .10, 1)
	return bar
end

local function Marker(bar, r, g, b)
	local mark = bar:CreateTexture(nil, 'OVERLAY')
	mark:SetTexture(E.media.blankTex)
	mark:SetVertexColor(r, g, b)
	mark:SetSize(2, 9)
	return mark
end

local function PositionMarker(mark, limit, threshold)
	if threshold and threshold > 0 and threshold < limit then
		mark:ClearAllPoints()
		mark:SetPoint('CENTER', panel.timeBar, 'LEFT', INNER * threshold / limit, 0)
		mark:Show()
	else
		mark:Hide()
	end
end

local function AffixEnter(self)
	local name, description = C_ChallengeMode.GetAffixInfo(self.id)
	if not name then return end
	_G.GameTooltip:SetOwner(self, 'ANCHOR_LEFT')
	_G.GameTooltip:SetText(name)
	_G.GameTooltip:AddLine(description, 1, 1, 1, true)
	_G.GameTooltip:Show()
end

local function Icon(size)
	local icon = CreateFrame('Frame', nil, panel)
	icon:SetSize(size, size)
	icon:SetTemplate('Default')
	icon:CreateShadow(4)
	icon.image = icon:CreateTexture(nil, 'ARTWORK')
	icon.image:SetInside()
	icon.image:SetTexCoord(unpack(E.TexCoords))
	return icon
end

local function SetAffixes(ids)
	for i, id in ipairs(ids) do
		local icon = panel.affixes[i]
		if not icon then
			icon = Icon(20)
			icon:SetPoint('TOPLEFT', PAD + (i - 1) * 24, -31)
			icon:EnableMouse(true)
			icon:SetScript('OnEnter', AffixEnter)
			icon:SetScript('OnLeave', function() _G.GameTooltip:Hide() end)
			panel.affixes[i] = icon
		end
		local _, _, texture = C_ChallengeMode.GetAffixInfo(id)
		icon.id = id
		icon.image:SetTexture(texture or [[Interface\Icons\INV_Misc_QuestionMark]])
		icon:Show()
	end
	for i = #ids + 1, #panel.affixes do panel.affixes[i]:Hide() end
end

local function SetDungeon(name, level, ids, bronze, silver, gold)
	panel.title:SetText(name)
	panel.level:SetFormattedText('+%d', level)
	SetAffixes(ids)
	panel.limit, panel.silver, panel.gold = bronze, silver, gold
	panel.timeBar:SetMinMaxValues(0, bronze)
	PositionMarker(panel.timeBar.silver, bronze, silver)
	PositionMarker(panel.timeBar.gold, bronze, gold)
end

local function SetTimer(elapsed, paused)
	local seconds = floor(elapsed)
	local left = panel.limit - seconds
	panel.timeBar:SetValue(min(panel.limit, max(0, elapsed)))
	panel.time:SetText((left < 0 and '+' or '') .. Clock(left))
	if left <= 0 then
		panel.time:SetTextColor(1, .32, .28)
	elseif left <= 60 then
		panel.time:SetTextColor(1, .74, .22)
	else
		panel.time:SetTextColor(1, 1, 1)
	end

	local gold, silver = panel.gold, panel.silver
	if paused then
		panel.splits:SetText(_G.CHALLENGE_MODE_PAUSE)
	elseif not silver or seconds >= silver then
		panel.splits:SetText(Clock(seconds) .. ' / ' .. Clock(panel.limit))
	else
		local three = gold and seconds < gold and '|cffffce55+3|r ' .. Clock(gold - seconds) or ''
		local two = '|cffc1d6ee+2|r ' .. Clock(silver - seconds)
		panel.splits:SetText(three .. (three ~= '' and '     ' or '') .. two)
	end
end

local deaths = {}
local demoDeaths = {
	{ name = 'Алира', class = 'MAGE', time = 184 },
	{ name = 'Морвин', class = 'PALADIN', time = 465 },
	{ name = 'Алира', class = 'MAGE', time = 782 },
}

local function RestoreDeaths(mapID, level, elapsed)
	local modules = _G.SMPLoader and _G.SMPLoader._modules
	local state = modules and modules.SMPState
	local run = state and state.GetLive and state:GetLive()
	if not run or not run.inChallenge or run.preStart or run.completed or run.mapId ~= mapID or run.level ~= level then return end
	if not run.deathLog or (run.timer or 0) > elapsed + 1 then return end

	for _, entry in ipairs(run.deathLog) do
		if entry.name and entry.time and entry.time <= elapsed then
			deaths[#deaths + 1] = { name = entry.name, class = entry.class, time = entry.time }
		end
	end
end

local function DeathTooltip()
	local tip = _G.GameTooltip
	local log = preview and demoDeaths or deaths
	local count = max(panel.deathCount, #log)
	tip:SetText(format(_G.CHALLENGE_MODE_DEATH_COUNT_TITLE, count), 1, .82, 0)
	for _, entry in ipairs(log) do
		local color = E:ClassColor(entry.class)
		tip:AddDoubleLine(entry.name, Clock(entry.time), color and color.r or 1, color and color.g or 1, color and color.b or 1, .9, .92, 1)
	end
	if count > #log then
		tip:AddDoubleLine(L['Not recorded'], tostring(count - #log), .7, .7, .7, .7, .7, .7)
	end
	if panel.penalty > 0 then
		tip:AddLine(format(_G.CHALLENGE_MODE_DEATH_COUNT_DESCRIPTION, Clock(panel.penalty)))
	end
	tip:Show()
end

local partyUnits = { 'player', 'party1', 'party2', 'party3', 'party4' }
local function RecordDeath(guid, name)
	if not timerID or not guid or not name then return end
	for _, unit in ipairs(partyUnits) do
		if UnitGUID(unit) == guid then
			if UnitIsFeignDeath(unit) then return end
			local exists, elapsed, _, paused = GetWorldElapsedTime(timerID)
			if exists ~= 1 or paused then return end
			local _, class = UnitClass(unit)
			deaths[#deaths + 1] = { name = name, class = class, time = elapsed }
			if _G.GameTooltip:IsOwned(panel.deathIcon) then DeathTooltip() end
			return
		end
	end
end

local function ResTooltip()
	local charges, capacity, start, duration
	if preview then
		charges, capacity, start, duration = 1, 2, panel.demoRecharge, 135
	else
		charges, capacity, start, duration = GetSpellCharges(20484)
	end
	if not charges then return end

	local tip = _G.GameTooltip
	local remaining = start and duration and math.ceil(start + duration - GetTime())
	if preview and remaining <= 0 then
		charges = capacity
		panel.resCount:SetText(charges)
	end
	tip:SetText(format(_G.CHALLENGE_MODE_BATTLE_RESS_TITLE or 'Battle resurrections: %d', charges), 1, .82, 0)
	if capacity and charges >= capacity then
		tip:AddLine(_G.READY, .4, 1, .6)
	elseif remaining and remaining > 0 then
		tip:AddLine(format(_G.CHALLENGE_MODE_BATTLE_RESS_DESCRIPTION or 'Next charge: %s', Clock(remaining)))
	end
	tip:Show()
end

local function RefreshResTooltip(self, delta)
	if not _G.GameTooltip:IsOwned(self) then
		self:SetScript('OnUpdate', nil)
		return
	end
	self.refresh = self.refresh - delta
	if self.refresh <= 0 then
		self.refresh = 1
		ResTooltip()
	end
end

local function HideTooltip(self)
	self:SetScript('OnUpdate', nil)
	if _G.GameTooltip:IsOwned(self) then _G.GameTooltip:Hide() end
end

local function AttachTooltip(icon, render)
	icon:EnableMouse(true)
	icon:SetScript('OnEnter', function(self)
		_G.GameTooltip:SetOwner(self, 'ANCHOR_LEFT')
		render()
		if self == panel.resIcon then
			self.refresh = 1
			self:SetScript('OnUpdate', RefreshResTooltip)
		end
	end)
	icon:SetScript('OnLeave', HideTooltip)
	icon:SetScript('OnHide', HideTooltip)
end

local function SetCounters(count, penalty, charges)
	panel.deathCount, panel.penalty = count, penalty
	local loss = penalty > 0 and '  |cffff8378-' .. Clock(penalty) .. '|r' or ''
	panel.resCount:SetText(charges or '')
	panel.resIcon:SetShown(charges ~= nil)
	panel.counters:ClearAllPoints()
	if charges then
		panel.counters:SetPoint('RIGHT', panel.resIcon, 'LEFT', -14, 0)
	else
		panel.counters:SetPoint('TOPRIGHT', -PAD, -34)
	end
	panel.counters:SetFormattedText('%d%s', count, loss)
	panel.deathIcon:SetHitRectInsets(-2, -panel.counters:GetStringWidth() - 6, -2, -2)
	if charges then panel.resIcon:SetHitRectInsets(-2, -panel.resCount:GetStringWidth() - 6, -2, -2) end
	if _G.GameTooltip:IsOwned(panel.deathIcon) then DeathTooltip() end
	if _G.GameTooltip:IsOwned(panel.resIcon) then ResTooltip() end
end

local function SetBosses(count, encounter)
	local done = 0
	for i = 1, count do
		local name, dead = encounter(i)
		local row = panel.rows[i]
		if not row then
			row = Label(panel, 'TOPLEFT', PAD, -118 - (i - 1) * ROW, 13)
			row:SetWidth(INNER)
			row:SetJustifyH('LEFT')
			panel.rows[i] = row
		end
		if dead then
			done = done + 1
			row:SetFormattedText([[|TInterface\RaidFrame\ReadyCheck-Ready:17|t  %s]], name)
			row:SetTextColor(.48, .85, .66)
		else
			row:SetFormattedText(' |cff97a5b5%02d|r  %s', i, name)
			row:SetTextColor(.95, .96, 1)
		end
		row:Show()
	end
	for i = count + 1, #panel.rows do panel.rows[i]:Hide() end
	panel.bosses:SetFormattedText('%s  |cffffffff%d / %d|r', _G.BOSSES, done, count)
	panel.bosses:SetShown(count > 0)
	local height = (count > 0 and 173 or 151) + count * ROW
	if panel.height ~= height then
		panel.height = height
		panel:SetHeight(height)
	end
end

local function SetForces(percent)
	percent = min(100, max(0, percent))
	local display = floor(percent * 100 + .000001) / 100
	panel.forces:SetValue(percent)
	panel.percent:SetFormattedText('%.2f%%', display)
	panel.remaining:SetFormattedText('%s %.2f%%', L['Remaining:'], 100 - display)
	panel.remaining:SetShown(percent < 100)
end

local function Button(parent, width, text, callback)
	local button = CreateFrame('Button', nil, parent)
	button:SetSize(width, 20)
	button.text = Label(button, 'CENTER', 0, 0, 12)
	button.text:SetText(text)
	button.text:SetTextColor(.8, .87, .96)
	button:SetScript('OnEnter', function(self) self.text:SetTextColor(1, .8, .3) end)
	button:SetScript('OnLeave', function(self) self.text:SetTextColor(.8, .87, .96) end)
	button:SetScript('OnClick', callback)
	return button
end

local function CreatePanel()
	trackerAnchor = CreateFrame('Frame', 'ElvUI_MythicPlusAnchor', E.UIParent)
	trackerAnchor:SetPoint('TOPRIGHT')
	trackerAnchor:SetSize(WIDTH, 1)

	panel = CreateFrame('Frame', 'ElvUI_MythicPlus', E.UIParent)
	panel:Hide()
	panel:SetSize(WIDTH, 173 + 4 * ROW)
	panel:SetPoint('TOPRIGHT', trackerAnchor, 'TOPRIGHT')
	panel:SetFrameStrata('MEDIUM')
	panel:SetClampedToScreen(true)
	panel:SetClampRectInsets(0, 0, 0, -16)
	panel.rows, panel.affixes = {}, {}

	panel.title = Label(panel, 'TOPLEFT', PAD, -9, 15)
	panel.title:SetWidth(INNER - 42)
	panel.title:SetJustifyH('LEFT')
	panel.level = Label(panel, 'TOPRIGHT', -PAD, -7, 18)
	panel.level:SetTextColor(1, .79, .29)
	panel.resCount = Label(panel, 'TOPRIGHT', -PAD, -34, 13)
	panel.resIcon = Icon(17)
	panel.resIcon:SetPoint('RIGHT', panel.resCount, 'LEFT', -4, 0)
	panel.resIcon.image:SetTexture([[Interface\Icons\Spell_Nature_Reincarnation]])
	panel.counters = Label(panel, 'TOPRIGHT', -PAD, -34, 13)
	panel.deathIcon = Icon(17)
	panel.deathIcon:SetPoint('RIGHT', panel.counters, 'LEFT', -4, 0)
	panel.deathIcon.image:SetTexture([[Interface\TargetingFrame\UI-RaidTargetingIcon_8]])
	AttachTooltip(panel.deathIcon, DeathTooltip)
	AttachTooltip(panel.resIcon, ResTooltip)
	panel.time = Label(panel, 'TOPLEFT', PAD, -55, 22)
	panel.splits = Label(panel, 'TOPRIGHT', -PAD, -61, 13)
	panel.timeBar = Bar('TOPLEFT', -83, 6, .24, .58, .92)
	panel.timeBar.gold = Marker(panel.timeBar, 1, .8, .26)
	panel.timeBar.silver = Marker(panel.timeBar, .85, .92, 1)

	panel.bosses = Label(panel, 'TOPLEFT', PAD, -98, 13)
	panel.bosses:SetTextColor(1, .79, .29)
	panel.enemies = Label(panel, 'BOTTOMLEFT', PAD, 35, 13)
	panel.enemies:SetText(_G.CHALLENGE_MODE_ENEMY_FORCES or 'Enemy Forces')
	panel.enemies:SetTextColor(1, .79, .29)
	panel.remaining = Label(panel, 'BOTTOMRIGHT', -PAD, 35, 12)
	panel.remaining:SetTextColor(.83, .88, .95)
	panel.forces = Bar('BOTTOMLEFT', PAD, 19, .08, .65, .49)
	panel.forces:SetMinMaxValues(0, 100)

	local overlay = CreateFrame('Frame', nil, panel.forces)
	overlay:SetAllPoints()
	overlay:SetFrameLevel(panel.forces:GetFrameLevel() + 2)
	panel.percent = Label(overlay, 'CENTER', 0, 0, 14)
	panel.quests = Button(panel, 120, L['Show Quests'], BL.ToggleMythicPlusQuests)
	panel.quests:SetPoint('BOTTOMLEFT', PAD, -13)
	panel.close = Button(panel, 62, _G.CLOSE, BL.ToggleMythicPlusPreview)
	panel.close:SetPoint('BOTTOMRIGHT', -PAD, -13)
	panel.collapse = Button(panel, 74, L['Collapse Keystone'], BL.ToggleMythicPlusCollapsed)

	E:CreateMover(panel, 'MythicPlusMover', L['Mythic+ Tracker'], nil, nil, nil, nil, nil, 'general,blizzardImprovements')
	panel.expand = Button(E.UIParent, 120, L['Expand Keystone'], BL.ToggleMythicPlusCollapsed)
	panel.expand:Hide()
	panel.expand:SetFrameStrata('MEDIUM')
	panel.expand:SetClampedToScreen(true)
	panel.expand:SetPoint('TOPRIGHT', panel.mover, 'TOPRIGHT', -PAD, -6)
end

local previewNames = { 'Кровотролль', 'Новос Призыватель', 'Король Дред', "Пророк Тарон'джа" }
local function PreviewEncounter(i)
	return previewNames[i], i <= 2
end

local function ShowPreview()
	local name, _, bronze, silver, gold = C_ChallengeMode.GetMapUIInfo(8)
	SetDungeon(name or "Крепость Драк'Тарон", 14, { 10, 3, 7 }, bronze or 2100, silver or 1680, gold or 1344)
	panel.demoRecharge = GetTime()
	SetCounters(3, 15, 1)
	SetTimer(987)
	SetBosses(4, PreviewEncounter)
	SetForces(68.35)
	panel.title:SetText('|cff75c5ff' .. L['Demo'] .. '|r  ' .. panel.title:GetText())
end

local trackerParent, restoreCollapsed
local function SetTrackerHidden(tracker, hide)
	if hide then
		if tracker:GetParent() ~= hidden then
			trackerParent = tracker:GetParent()
			tracker:SetParent(hidden)
		end
	elseif trackerParent then
		if tracker:GetParent() == hidden then
			tracker:SetParent(trackerParent)
		end
		trackerParent = nil
	end
end

local function PlacePanel()
	local tracker = trackerAnchor
	local mover = panel.mover
	local scale = tracker:GetEffectiveScale() / mover:GetEffectiveScale()
	local overlaps = questsOpen and mover:GetRight() and tracker:GetRight()
		and mover:GetRight() > tracker:GetLeft() * scale and mover:GetLeft() < tracker:GetRight() * scale
		and mover:GetTop() > tracker:GetBottom() * scale and mover:GetBottom() - 16 < tracker:GetTop() * scale
	panel:ClearAllPoints()
	if not overlaps then
		panel:SetPoint('TOPRIGHT', mover)
	elseif tracker:GetTop() * scale + panel:GetHeight() + 16 <= _G.UIParent:GetTop() * _G.UIParent:GetEffectiveScale() / mover:GetEffectiveScale() then
		panel:SetPoint('BOTTOMRIGHT', tracker, 'TOPRIGHT', 0, 16)
	elseif tracker:GetLeft() * scale > WIDTH + 8 then
		panel:SetPoint('TOPRIGHT', tracker, 'TOPLEFT', -8, 0)
	else
		panel:SetPoint('TOPLEFT', tracker, 'TOPRIGHT', 8, 0)
	end
end

local collapseButton, visualCollapse, adjusted, layoutPending
local function UpdateCollapseButton(tracker, fold)
	local header = tracker.Header
	header:SetCollapsed(fold)
	collapseButton:Hide()
	if visualCollapse == nil or not tracker:IsVisible() then return end

	local button = header.MinimizeButton
	local x, y = button:GetCenter()
	if not x then return end
	local scale = button:GetEffectiveScale() / collapseButton:GetEffectiveScale()
	collapseButton:SetFrameStrata(button:GetFrameStrata())
	collapseButton:SetFrameLevel(button:GetFrameLevel() + 1)
	collapseButton:SetSize(button:GetWidth() * scale, button:GetHeight() * scale)
	collapseButton:SetPoint('CENTER', _G.UIParent, 'BOTTOMLEFT', x * scale, y * scale)
	collapseButton:Show()
end

local function LayoutTracker(tracker)
	local scenario = _G.ScenarioObjectiveTracker
	local skipScenario = timerID and questsOpen and scenario and tracker:HasModule(scenario) and scenario:GetContentsHeight() > 0
	local native = not not tracker:IsCollapsed()
	if visualCollapse == native then visualCollapse = nil end
	if not adjusted and visualCollapse == nil and not skipScenario then return end

	local fold = native
	if visualCollapse ~= nil then fold = visualCollapse end
	local scroll, last, previous, height = tracker.ScrollFrame, nil, nil, 0
	for _, module in ipairs(tracker.modules) do
		local size = module:GetContentsHeight()
		if size > 0 then
			local show = not fold and not (skipScenario and module == scenario)
			if show then
				if previous and previous == scenario then
					if skipScenario then
						module:SetPoint('TOP', 0, 0)
					else
						module:SetPoint('TOP', scenario, 'BOTTOM', 0, -tracker.moduleSpacing)
					end
				end
				if not module:IsShown() then
					module:UpdateHeight()
					module:Show()
				end
				if last then height = height + tracker.moduleSpacing end
				last, height = module, height + size
			elseif module:IsShown() then
				module:Hide()
			end
			previous = module
		end
	end
	scroll.ScrollChild:SetHeight(height)
	scroll:UpdateScrollChildRect()
	if last then
		tracker.NineSlice:SetPoint('BOTTOM', height > scroll:GetHeight() and tracker or last, 'BOTTOM', 0, -tracker.bottomModulePadding - 6)
	else
		tracker.NineSlice:SetPoint('BOTTOM', tracker.Header, 'BOTTOM', 0, 1)
	end
	UpdateCollapseButton(tracker, fold)
	adjusted = visualCollapse ~= nil or skipScenario
end

local function RefreshLayout()
	layoutPending = nil
	local tracker = _G.ObjectiveTrackerFrame
	if not (InCombatLockdown() and tracker:IsProtected()) then
		LayoutTracker(tracker)
	else
		panel:RegisterEvent('PLAYER_REGEN_ENABLED')
	end

	if not (timerID or preview or panel.mover:IsShown()) then
		if panel:IsShown() then PlacePanel() end
		return
	end
	local x, y = tracker:GetRight(), tracker:GetTop()
	if not x or not y then return end
	local scale = tracker:GetEffectiveScale() / trackerAnchor:GetEffectiveScale()
	trackerAnchor:SetSize(tracker:GetWidth() * scale, tracker:GetHeight() * scale)
	trackerAnchor:SetPoint('TOPRIGHT', _G.UIParent, 'BOTTOMLEFT', x * scale, y * scale)
	PlacePanel()
end

local function ScheduleLayout()
	if layoutPending or not (timerID or preview or adjusted or panel.mover:IsShown()) then return end
	layoutPending = true
	RunNextFrame(RefreshLayout)
end

local function UpdateVisibility()
	local tracker = _G.ObjectiveTrackerFrame
	local active = not not (timerID or preview)
	if active and restoreCollapsed == nil then
		restoreCollapsed = not not (visualCollapse or tracker:IsCollapsed() or (timerID and tracker.collapseType and GetCVarBitfield('objectiveTrackerCollapsedState', tracker.collapseType)))
	end

	if InCombatLockdown() and tracker:IsProtected() then
		panel:RegisterEvent('PLAYER_REGEN_ENABLED')
	else
		SetTrackerHidden(tracker, active and not questsOpen)
		if not active then
			if restoreCollapsed ~= nil then visualCollapse = restoreCollapsed or nil end
			restoreCollapsed = nil
		elseif questsOpen then
			visualCollapse = false
		end
	end
	panel.quests.text:SetText(questsOpen and L['Hide Quests'] or L['Show Quests'])
	panel.close:SetShown(not not preview)
	panel.collapse:SetPoint('BOTTOMRIGHT', preview and -PAD - 64 or -PAD, -13)
	RefreshLayout()
	panel:SetShown(active and not collapsed)
	panel.expand:SetShown(active and collapsed)
end

function BL:ToggleMythicPlusCollapsed()
	if not (timerID or preview) then return end
	collapsed = not collapsed
	questsOpen = nil
	if timerID and not collapsed then
		BL:UpdateMythicPlus()
	else
		UpdateVisibility()
	end
end

function BL:ToggleMythicPlusQuests()
	if not panel or not panel:IsShown() then return end
	if InCombatLockdown() and _G.ObjectiveTrackerFrame:IsProtected() then return end
	questsOpen = not questsOpen
	UpdateVisibility()
end

local function FindTimer()
	for _, id in ipairs({ GetWorldElapsedTimers() }) do
		local exists, elapsed, kind, paused = GetWorldElapsedTime(id)
		if exists == 1 and kind == _G.LE_WORLD_ELAPSED_TIMER_TYPE_CHALLENGE_MODE then
			return id, elapsed, paused
		end
	end
end

local resetForces, resetDeaths
local function UpdateCounters()
	local deaths, penalty = C_ChallengeMode.GetDeathCount()
	SetCounters(resetDeaths and 0 or deaths or 0, resetDeaths and 0 or penalty or 0, GetSpellCharges(20484))
end

local function UpdateBosses()
	SetBosses(C_InstanceEncounters.GetNumEncounters(), C_InstanceEncounters.GetEncounterInfo)
end

local pending, retry
local function ScheduleUpdate()
	if pending then return end
	pending = true
	RunNextFrame(BL.UpdateMythicPlus)
end

local function Tick(self, delta)
	self.untilTick = self.untilTick - delta
	if self.untilTick > 0 then return end

	local exists, elapsed, kind, paused = GetWorldElapsedTime(timerID)
	if exists ~= 1 or kind ~= _G.LE_WORLD_ELAPSED_TIMER_TYPE_CHALLENGE_MODE or paused then
		ScheduleUpdate()
		return
	end
	self.untilTick = 1 - elapsed % 1
	SetTimer(elapsed)
end

local function Stop()
	timerID, preview, questsOpen, collapsed = nil, nil, nil, nil
	panel:SetScript('OnUpdate', nil)
	panel:UnregisterEvent('SPELL_CHARGES')
	panel:UnregisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
	wipe(deaths)
	UpdateVisibility()
end

function BL:UpdateMythicPlus()
	pending = nil
	if not panel then return end
	local _, instanceType, difficulty = GetInstanceInfo()
	local inDungeon = instanceType == 'party' and difficulty == 3
	local mapID = inDungeon and C_ChallengeMode.GetActiveChallengeMapID()
	local id, elapsed, paused
	if mapID then id, elapsed, paused = FindTimer() end
	if not id then
		if timerID then Stop() end
		return
	end
	if E.db.general.mythicPlusTracker == false then
		Stop()
		return
	end

	local name, _, bronze, silver, gold = C_ChallengeMode.GetMapUIInfo(mapID)
	local level, ids = C_ChallengeMode.GetActiveKeystoneInfo()
	if not name or not bronze or bronze <= 0 or not level then
		Stop()
		if not retry then
			retry = true
			E:Delay(1, function() retry = nil ScheduleUpdate() end)
		end
		return
	end

	if not timerID then
		questsOpen = nil
		collapsed = not not IsAddOnLoaded('SirusMythicPlus')
		RestoreDeaths(mapID, level, elapsed)
		if #deaths > 0 then resetDeaths = nil end
	end
	preview = nil
	timerID = id
	SetDungeon(name, level, ids, bronze, silver, gold)
	UpdateBosses()
	SetForces(resetForces and 0 or C_ChallengeMode.GetEnemyForcesProgress())
	UpdateCounters()
	SetTimer(elapsed, paused)
	panel.untilTick = 1 - elapsed % 1
	panel:RegisterEvent('SPELL_CHARGES')
	panel:RegisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
	if paused then
		panel:SetScript('OnUpdate', nil)
	else
		panel:SetScript('OnUpdate', Tick)
	end
	UpdateVisibility()
end

function BL:ToggleMythicPlusPreview()
	if not panel or timerID then return end
	if preview then
		Stop()
	elseif not InCombatLockdown() then
		ShowPreview()
		preview = true
		collapsed = false
		UpdateVisibility()
	end
end

local function OnEvent(self, event, arg, subevent, _, _, _, destGUID, destName)
	if event == 'COMBAT_LOG_EVENT_UNFILTERED' then
		if subevent == 'UNIT_DIED' then RecordDeath(destGUID, destName) end
	elseif event == 'INSTANCE_ENCOUNTERS_UPDATE' then
		if arg then
			resetForces = nil
			if timerID then SetForces(C_ChallengeMode.GetEnemyForcesProgress()) end
		elseif timerID then
			UpdateBosses()
		end
	elseif event == 'CHALLENGE_MODE_DEATH_COUNT_UPDATED' or event == 'SPELL_CHARGES' then
		if event == 'CHALLENGE_MODE_DEATH_COUNT_UPDATED' then resetDeaths = nil end
		if timerID then UpdateCounters() end
	elseif event == 'PLAYER_REGEN_ENABLED' then
		self:UnregisterEvent(event)
		UpdateVisibility()
	elseif event == 'PLAYER_REGEN_DISABLED' then
		if preview then Stop() end
	elseif event == 'DISPLAY_SIZE_CHANGED' or event == 'UI_SCALE_CHANGED' then
		ScheduleLayout()
	elseif event == 'CHALLENGE_MODE_COMPLETED' or event == 'CHALLENGE_MODE_CANCEL' or event == 'CHALLENGE_MODE_RESET' then
		resetForces, resetDeaths = true, true
		Stop()
	else
		if event == 'PLAYER_ENTERING_WORLD' or event == 'ZONE_CHANGED_NEW_AREA' then
			if preview then Stop() end
			if not FindTimer() then resetForces, resetDeaths = true, true end
		elseif event == 'WORLD_STATE_TIMER_STOP' and arg ~= timerID then
			return
		end
		ScheduleUpdate()
	end
end

function BL:InitializeMythicPlus()
	if panel or not C_ChallengeMode or not C_InstanceEncounters or not _G.ObjectiveTrackerFrame then return end
	hidden = CreateFrame('Frame', nil, _G.UIParent)
	hidden:Hide()
	hidden:SetAllPoints()
	CreatePanel()
	panel:SetScript('OnEvent', OnEvent)
	local tracker = _G.ObjectiveTrackerFrame
	collapseButton = CreateFrame('Button', nil, E.UIParent)
	collapseButton:Hide()
	collapseButton:SetScript('OnClick', function()
		visualCollapse = nil
		RefreshLayout()
	end)
	tracker:HookScript('OnHide', function() collapseButton:Hide() end)
	tracker:HookScript('OnShow', ScheduleLayout)
	tracker:HookScript('OnSizeChanged', ScheduleLayout)
	hooksecurefunc(tracker, 'Show', ScheduleLayout)
	hooksecurefunc(tracker, 'SetPoint', ScheduleLayout)
	hooksecurefunc(tracker, 'SetScale', ScheduleLayout)
	panel.mover:HookScript('OnShow', function()
		if questsOpen then BL:ToggleMythicPlusQuests() end
		ScheduleLayout()
	end)
	for _, event in ipairs({ 'PLAYER_ENTERING_WORLD', 'ZONE_CHANGED_NEW_AREA', 'PLAYER_REGEN_DISABLED', 'DISPLAY_SIZE_CHANGED', 'UI_SCALE_CHANGED' }) do
		panel:RegisterEvent(event)
	end
	for _, event in ipairs({
		'CHALLENGE_MODE_START', 'CHALLENGE_MODE_RESET', 'CHALLENGE_MODE_CANCEL', 'CHALLENGE_MODE_COMPLETED',
		'CHALLENGE_MODE_DEATH_COUNT_UPDATED', 'INSTANCE_ENCOUNTERS_UPDATE', 'WORLD_STATE_TIMER_START',
		'WORLD_STATE_TIMER_STOP', 'MYTHIC_PLUS_CURRENT_AFFIX_UPDATE', 'CHALLENGE_MODE_MAPS_UPDATE',
	}) do
		panel:RegisterCustomEvent(event)
	end
	E:RegisterChatCommand('ekey', BL.ToggleMythicPlusPreview)
	ScheduleUpdate()
end
