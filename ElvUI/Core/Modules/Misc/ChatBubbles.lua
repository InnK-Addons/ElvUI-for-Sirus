local E, L, V, P, G = unpack(ElvUI)
local M = E:GetModule('Misc')
local CH = E:GetModule('Chat')
local LSM = E.Libs.LSM

local select, unpack, min, max = select, unpack, min, max
local format = format
local strmatch, strlower, gmatch, gsub = strmatch, strlower, gmatch, gsub

local CreateFrame = CreateFrame
local PRIEST_COLOR = RAID_CLASS_COLORS.PRIEST
local UIParent = UIParent
local WorldFrame = WorldFrame
local GetAllChatBubbles = _G.C_ChatBubbles and _G.C_ChatBubbles.GetAllChatBubbles
local GetTime = GetTime

-- [SIRUS] Keep only recent message owners; chat text is not a permanent identity.
local messageCache, messageOrder = {}, {}
local messageIndex, MESSAGE_LIMIT, MESSAGE_TTL, COLLISION_WINDOW = 1, 128, 30, 0.5
local BUBBLE_PADDING = 5

local function ReplaceIconTags(value)
    local index = _G.ICON_TAG_LIST[strlower(value)]
    local icon = index and _G.ICON_LIST[index]
    if icon then
        return format('%s0|t', icon)
    end
end

local function FormatBubbleText(str, text)
    local rebuiltString
    if E.private.chat.enable and E.private.general.classColorMentionsSpeech then
        local isFirstWord
        if strmatch(text, '%s-%S+%s*') then
            for word in gmatch(text, '%s-%S+%s*') do
                local tempWord = gsub(word, '^[%s%p]-([^%s%p]+)([%-]?[^%s%p]-)[%s%p]*$', '%1%2')
                local lowerCaseWord = strlower(tempWord)

                local classMatch = CH.ClassNames[lowerCaseWord]
                local wordMatch = classMatch and lowerCaseWord

                if wordMatch and not E.global.chat.classColorMentionExcludedNames[wordMatch] then
                    local classColorTable = E:ClassColor(classMatch)
                    if classColorTable then
                        word = gsub(word, gsub(tempWord, '%-','%%-'), format('|cff%.2x%.2x%.2x%s|r', classColorTable.r*255, classColorTable.g*255, classColorTable.b*255, tempWord))
                    end
                end

                if not isFirstWord then
                    rebuiltString = word
                    isFirstWord = true
                else
                    rebuiltString = format('%s%s', rebuiltString, word)
                end
            end
        end
    end

    rebuiltString = gsub(rebuiltString or text, '{([^}]+)}', ReplaceIconTags)

    if rebuiltString ~= text then
        str:SetText(E:RemoveExtraSpaces(rebuiltString))
    end
end

local function SizeBubbleName(frame)
    frame.Name:SetWidth(max(frame:GetWidth() - 10, frame.Name:GetStringWidth()))
end

local function RefreshBubble(frame, force)
    local str = frame.text
    local text = str:GetText()
    local changed = text ~= frame.elvBubbleText
    if changed then
        frame.elvBubbleSource = text
        if text then FormatBubbleText(str, text) end
        frame.elvBubbleText = str:GetText()
    end

    local db = E.private.general
    if db.chatBubbles == 'backdrop' then
        local r, g, b, a = str:GetTextColor()
        if force or frame.elvBubbleR ~= r or frame.elvBubbleG ~= g or frame.elvBubbleB ~= b or frame.elvBubbleA ~= a then
            frame.elvBubbleR, frame.elvBubbleG, frame.elvBubbleB, frame.elvBubbleA = r, g, b, a
            if frame.elvBubbleBorder then
                frame.elvBubbleBorder:SetTexture(r, g, b, a or 1)
            else
                frame:SetBackdropBorderColor(r, g, b, a or 1)
            end
        end
    end

    local halfWidth = text and min(str:GetStringWidth(), str:GetWidth()) * 0.5 + BUBBLE_PADDING
    local resized = halfWidth and (force or frame.elvBubbleHalfWidth ~= halfWidth)
    if resized then
        frame.elvBubbleHalfWidth = halfWidth
        frame:ClearAllPoints()
        frame:SetPoint('TOPLEFT', str, 'TOP', -halfWidth, BUBBLE_PADDING)
        frame:SetPoint('BOTTOMRIGHT', str, 'BOTTOM', halfWidth, -BUBBLE_PADDING)
    end

    if not frame.String and db.chatBubbleName then return end
    local now = db.chatBubbleName and GetTime()
    local message = now and frame.elvBubbleMessage
    if force or changed then
        message = nil
        frame.elvBubbleWait = now and now + COLLISION_WINDOW
    end
    if now and frame.elvBubbleWait then
        local pending = messageCache[frame.elvBubbleSource]
        if now > frame.elvBubbleWait then
            frame.elvBubbleWait = nil
        elseif pending and pending.remaining > 0 and now - pending.time <= COLLISION_WINDOW then
            message = pending
            message.remaining = message.remaining - 1
            frame.elvBubbleWait = nil
        end
    end
    if message and now - message.time > MESSAGE_TTL then message = nil end
    if force or frame.elvBubbleMessage ~= message then
        frame.elvBubbleMessage = message
        if message and message.sender and not message.ambiguous then
            M:AddChatBubbleName(frame, message.guid, message.sender)
        elseif frame.Name:GetText() then
            frame.Name:SetText()
        end
    elseif resized and frame.Name:GetText() then
        SizeBubbleName(frame)
    end
end

function M:UpdateBubbleBorder()
    if E.private.general.chatBubbles ~= 'disabled' and not self:IsForbidden() and self.text then
        RefreshBubble(self, true)
    end
end

function M:AddChatBubbleName(chatBubble, guid, name)
    if not name then return end

    local color = PRIEST_COLOR
    local data = guid and guid ~= '' and CH:GetPlayerInfoByGUID(guid)
    if data and data.classColor then
        color = data.classColor
    end

    chatBubble.Name:SetFormattedText('|c%s%s|r', color.colorStr, name)
    SizeBubbleName(chatBubble)
end

local function PrepareBubbleRegions(frame, ...)
    frame.text = frame.String or frame.text
    for i = 1, select('#', ...) do
        local region = select(i, ...)
        if region:IsObjectType('Texture') then
            region:SetTexture(nil)
        elseif not frame.text and region:IsObjectType('FontString') then
            frame.text = region
        end
    end
end

local function SetFontTemplate(name, db)
	if db and db.replaceBubbleFont then
		local font, size, outline = LSM:Fetch('font', db.chatBubbleFont), db.chatBubbleFontSize, db.chatBubbleFontOutline
		name:FontTemplate(font, size * 0.85, outline)
	else
		local font, size, outline = name:GetFont()
		name:FontTemplate(font, size, outline)
	end
end

local yOffset --Value set in M:LoadChatBubbles()
function M:SkinBubble(frame)
    local db, mult, bubbleType = E.private.general, E.mult * UIParent:GetScale(), E.private.general.chatBubbles
    PrepareBubbleRegions(frame, frame:GetRegions())

	if not frame.Name then
		local name = frame:CreateFontString(nil, 'BORDER')
		name:Height(10) --Width set in M:AddChatBubbleName()
		name:Point('BOTTOM', frame, 'TOP', 0, yOffset)
		name:SetFontObject('GameFontNormal')
		name:SetJustifyH('LEFT')

		SetFontTemplate(name, db)

		frame.Name = name
	end

    if bubbleType == 'backdrop' then
        if E.PixelMode then
            frame:SetBackdrop({
                bgFile = E.media.blankTex,
                edgeFile = E.media.blankTex,
                edgeSize = mult,
                insets = {left = 0, right = 0, top = 0, bottom = 0}
            })
            frame:SetBackdropColor(unpack(E.media.backdropfadecolor))
            frame:SetBackdropBorderColor(0, 0, 0)
        else
            frame.backdrop = frame.backdrop or frame:CreateTexture(nil, 'ARTWORK')
            frame.backdrop:SetAllPoints(frame)
            frame.backdrop:SetTexture(unpack(E.media.backdropfadecolor))

			local border = frame:CreateTexture(nil, 'BORDER')
			border:SetPoint('TOPLEFT', -mult * 2, mult * 2)
			border:SetPoint('BOTTOMRIGHT', mult * 2, -mult * 2)
			frame.elvBubbleBorder = border

			local backdrop = frame:CreateTexture(nil, 'BACKGROUND')
			backdrop:SetPoint('TOPLEFT', border, -mult, mult)
			backdrop:SetPoint('BOTTOMRIGHT', border, mult, -mult)
			backdrop:SetTexture(0, 0, 0)
        end
    elseif bubbleType == 'backdrop_noborder' then
        frame:SetBackdrop(nil)
        frame.backdrop = frame.backdrop or frame:CreateTexture(nil, 'ARTWORK')
        frame.backdrop:SetAllPoints(frame)
        frame.backdrop:SetTexture(unpack(E.media.backdropfadecolor))
        frame:SetClampedToScreen(false)
    else
        frame:SetBackdrop(nil)
        frame:SetClampedToScreen(false)
    end

	SetFontTemplate(frame.text, db)

    frame:HookScript('OnShow', M.UpdateBubbleBorder)
    frame:SetFrameStrata('BACKGROUND')
    M.UpdateBubbleBorder(frame)

    frame.isSkinnedElvUI = true
end

function M:IsChatBubble(frame)
    return frame.String and frame.Tail and frame.layoutType == 'ChatBubble'
end

local function ChatBubble_OnEvent(self, event, msg, sender, _, _, _, _, _, _, _, _, _, guid)
    if E.private.general.chatBubbles == 'disabled' then return end

    if not self:IsShown() then self.worldScanDelay = 0 end
    self.scanFrames = 10
    self:Show()

    if not E.private.general.chatBubbleName or not msg then return end

    local previous = messageOrder[messageIndex]
    if previous and messageCache[previous.text] == previous then
        messageCache[previous.text] = nil
    end
    local message = {text = msg, guid = guid, sender = sender, time = GetTime(), remaining = 1}
    local pending = messageCache[msg]
    if pending and pending.remaining > 0 and message.time - pending.time < COLLISION_WINDOW then
        message.remaining = pending.remaining + 1
        message.ambiguous = pending.ambiguous or pending.sender ~= sender or pending.guid ~= guid
    end
    messageCache[msg], messageOrder[messageIndex] = message, message
    messageIndex = messageIndex % MESSAGE_LIMIT + 1
end

local function StyleBubbles(depth, ...)
    for i = 1, select('#', ...) do
        local frame = select(i, ...)
        if not frame:IsForbidden() and frame:IsShown() then
            if M:IsChatBubble(frame) then
                if frame.isSkinnedElvUI then
                    RefreshBubble(frame)
                else
                    M:SkinBubble(frame)
                end
            elseif depth > 0 then
                StyleBubbles(depth - 1, frame:GetChildren())
            end
        end
    end
end

local function ChatBubble_OnUpdate(scanWorld)
    if E.private.general.chatBubbles == 'disabled' then return end

    local bubbles = GetAllChatBubbles and GetAllChatBubbles(false)
    if bubbles and #bubbles > 0 then
        StyleBubbles(2, unpack(bubbles))
    elseif scanWorld then
        StyleBubbles(1, WorldFrame:GetChildren())
    elseif not bubbles and not M.BubbleFrame:IsShown() then
        StyleBubbles(0, WorldFrame:GetChildren())
    end
end

local function ChatBubble_OnFrame(self)
    local scanWorld = self.worldScanDelay == 0 or self.scanFrames == 1
    self.worldScanDelay = scanWorld and 4 or self.worldScanDelay - 1
    ChatBubble_OnUpdate(scanWorld)
    self.scanFrames = self.scanFrames - 1
    if self.scanFrames <= 0 then self:Hide() end
end

function M:LoadChatBubbles()
	yOffset = (E.private.general.chatBubbles == 'backdrop' and 2) or (E.private.general.chatBubbles == 'backdrop_noborder' and -2) or 0

    if M.BubbleTimer then
        M:CancelTimer(M.BubbleTimer)
        M.BubbleTimer = nil
    end
    if E.private.general.chatBubbles == 'disabled' then
        if M.BubbleFrame then
            M.BubbleFrame:UnregisterAllEvents()
            M.BubbleFrame:SetScript('OnEvent', nil)
            M.BubbleFrame:Hide()
        end
        wipe(messageCache)
        wipe(messageOrder)
        messageIndex = 1
        return
    end

    M.BubbleFrame = M.BubbleFrame or CreateFrame('Frame')
    M.BubbleFrame:RegisterEvent('CHAT_MSG_SAY')
    M.BubbleFrame:RegisterEvent('CHAT_MSG_YELL')
    M.BubbleFrame:RegisterEvent('CHAT_MSG_PARTY')
    M.BubbleFrame:RegisterEvent('CHAT_MSG_PARTY_LEADER')
    M.BubbleFrame:RegisterEvent('CHAT_MSG_MONSTER_SAY')
    M.BubbleFrame:RegisterEvent('CHAT_MSG_MONSTER_YELL')

    M.BubbleFrame:SetScript('OnEvent', ChatBubble_OnEvent)
    M.BubbleFrame:SetScript('OnUpdate', ChatBubble_OnFrame)
    M.BubbleFrame:Hide()
    local timer
    timer = M:ScheduleRepeatingTimer(function()
        if M.BubbleTimer == timer and not M.BubbleFrame:IsShown() then ChatBubble_OnUpdate() end
    end, 0.1)
    M.BubbleTimer = timer
end
