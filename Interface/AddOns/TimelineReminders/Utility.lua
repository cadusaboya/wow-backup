local _, LRP = ...

-- Compatibility
local GetSpecialization = GetSpecialization or C_SpecializationInfo.GetSpecialization

local LCG = LibStub("LibCustomGlow-1.0")
local LS = LibStub("LibSpecialization")

local playerName = UnitName("player")
local liquidNickname = playerName
local auraUpdaterNickname = playerName
local playerClass, playerGroup, playerRole, playerPosition, playerSpecIndex

local bytetoB64 = {
    [0]="a","b","c","d","e","f","g","h",
    "i","j","k","l","m","n","o","p",
    "q","r","s","t","u","v","w","x",
    "y","z","A","B","C","D","E","F",
    "G","H","I","J","K","L","M","N",
    "O","P","Q","R","S","T","U","V",
    "W","X","Y","Z","0","1","2","3",
    "4","5","6","7","8","9","(",")"
}

-- For use in config dropdowns and reminder tooltips
LRP.coloredClasses = {}
LRP.classIcons = {}
LRP.classFileToClassID = {}

for classID = 1, GetNumClasses() do
    local className, classFile = GetClassInfo(classID)
    local colorStr = RAID_CLASS_COLORS[classFile].colorStr

    LRP.coloredClasses[classFile] = string.format("|c%s%s|r", colorStr, className)
    LRP.classFileToClassID[classFile] = classID

    -- For some reason the regular class icon file is missing for cata
    if LRP.isCata and classFile == "DEATHKNIGHT" then
        LRP.classIcons[classFile] = "interface\\icons\\spell_deathknight_classicon.blp"
    else
        LRP.classIcons[classFile] = string.format("interface\\icons\\classicon_%s.blp", classFile:lower())
    end
end

-- Generates a unique random 11 digit number in base64
-- Taken from WeakAuras
function LRP:GenerateUniqueID()
    local s = {}

    for _ = 1, 11 do
        tinsert(s, bytetoB64[math.random(0, 63)])
    end

    return table.concat(s)
end

-- Rounds a value, optionally to a certain number of decimals
function LRP:Round(value, decimals)
    if not decimals then decimals = 0 end
    
    local p = math.pow(10, decimals)
    
    value = value * p
    value = Round(value)
    value = value / p
    
    return value
end

-- Same as the game's SecondsToClock, except adds a single decimal to the seconds
function LRP:SecondsToClock(seconds, displayZeroHours)
	local units = ConvertSecondsToUnits(seconds)

	if units.hours > 0 or displayZeroHours then
		return format("%.2d:%.2d:%04.1f", units.hours, units.minutes, units.seconds + units.milliseconds)
	else
		return format("%.2d:%04.1f", units.minutes, units.seconds + units.milliseconds)
	end
end

-- Takes a creature GUID and returns its npc ID
function LRP:NpcID(GUID)
    if not GUID then return end
    
    local npcID = select(6, strsplit("-", GUID))

    return tonumber(npcID)
end

-- Iterates group units
-- Usage: <for unit in LRP:IterateGroupMembers() do>
-- Taken from WeakAuras
function LRP:IterateGroupMembers(reversed, forceParty)
    local unit = (not forceParty and IsInRaid()) and "raid" or "party"
    local numGroupMembers = unit == "party" and GetNumSubgroupMembers() or GetNumGroupMembers()
    local i = reversed and numGroupMembers or (unit == "party" and 0 or 1)

    return function()
        local ret

        if i == 0 and unit == "party" then
            ret = "player"
        elseif i <= numGroupMembers and i > 0 then
            ret = unit .. i
        end

        i = i + (reversed and -1 or 1)

        return ret
    end
end

-- Takes an icon ID and returns an in-line icon string
function LRP:IconString(icon)
    if icon then
        if C_Texture.GetAtlasInfo(icon) then
            return CreateAtlasMarkup(icon)
        else
            return CreateTextureMarkup(icon, 64, 64, 0, 0, 5/64, 59/64, 5/64, 59/64)
        end
    end
end

-- Caches player info like class, spec, raid group, etc.
-- This is used to compare against the [load] part of reminders, to determine if they are relevant for us
local function UpdatePlayerInfo()
    local newPlayerRole, newPlayerPosition
    local newPlayerClass = UnitClassBase("player")
    local newPlayerSpecIndex = GetSpecialization and GetSpecialization() or GetPrimaryTalentTree and GetPrimaryTalentTree()
    local newLiquidNickname = LiquidAPI and LiquidAPI:GetName("player") or playerName
    local newAuraUpdaterNickname = AuraUpdater and AuraUpdater.GetNickname and AuraUpdater:GetNickname("player")
    local playerRaidIndex = UnitInRaid("player")
    local newPlayerGroup = playerRaidIndex and select(3, GetRaidRosterInfo(playerRaidIndex)) or 1

    local _, role, position = LS:MySpecialization()

    if role and position then
        newPlayerRole = role
        newPlayerPosition = position
    end

    local playerInfoChanged = newPlayerRole ~= playerRole or
        newPlayerPosition ~= playerPosition or
        newPlayerClass ~= playerClass or
        newPlayerSpecIndex ~= playerSpecIndex or
        newLiquidNickname ~= liquidNickname or
        newAuraUpdaterNickname ~= auraUpdaterNickname or
        newPlayerGroup ~= playerGroup
    
    playerRole = newPlayerRole
    playerPosition = newPlayerPosition
    playerClass = newPlayerClass
    playerSpecIndex = newPlayerSpecIndex
    liquidNickname = newLiquidNickname
    auraUpdaterNickname = newAuraUpdaterNickname
    playerGroup = newPlayerGroup

    if playerInfoChanged then
        LRP.handlers.OnPlayerInfoChanged()

        LRP:BuildTemplateButtons()
    end
end

-- Evaluates if a reminder should show for the current player character (based on name, class, spec, role)
function LRP:IsRelevantReminder(reminderData)
    if not playerClass then UpdatePlayerInfo() end
    
    local reminderType = reminderData.load.type

    if reminderType == "ALL" then
        return true
    end

    if reminderType == "NAME" then
        return reminderData.load.name == playerName or reminderData.load.name == liquidNickname or reminderData.load.name == auraUpdaterNickname
    end

    if reminderType == "ROLE" then
        return reminderData.load.role == playerRole
    end

    if reminderType == "POSITION" then
        return reminderData.load.position == playerPosition
    end

    if reminderType == "CLASS_SPEC" then
        if playerClass == reminderData.load.class then
            local specIndex = reminderData.load.spec

            -- Class reminder (specIndex is set to class base name)
            if specIndex == reminderData.load.class  then
                return true
            end

            -- Spec reminder
            if specIndex == playerSpecIndex then
                return true
            end
        end
    end

    if reminderType == "GROUP" then
        return reminderData.load.group == playerGroup
    end

    return false
end

-- Glows a frame
function LRP:StartGlow(frame, id, glowType, glowColor)
    glowColor = {glowColor.r, glowColor.g, glowColor.b, 1}

    if glowType == "PIXEL" then
        LCG.PixelGlow_Start(frame, glowColor, nil, nil, nil, 4, nil, nil, nil, id)
    elseif glowType == "AUTOCAST" then
        LCG.AutoCastGlow_Start(frame, glowColor, 8, nil, 1, nil, nil, id)
    elseif glowType == "BUTTON" then
        LCG.ButtonGlow_Start(frame, glowColor)
    elseif glowType == "PROC" then
        LCG.ProcGlow_Start(frame, {color = glowColor, key = id})
    end
end

-- Removes glow from a frame
function LRP:StopGlow(frame, id, glowType)
    if glowType == "PIXEL" then
        LCG.PixelGlow_Stop(frame, id)
    elseif glowType == "AUTOCAST" then
        LCG.AutoCastGlow_Stop(frame, id)
    elseif glowType == "BUTTON" then
        LCG.ButtonGlow_Stop(frame, id)
    elseif glowType == "PROC" then
        LCG.ProcGlow_Stop(frame, id)
    end
end

function LRP:PlayCountdown(number, voice)
    local soundFile = string.format("Interface\\AddOns\\TimelineReminders\\Media\\TTS\\%s\\%s.mp3", voice, number)

    PlaySoundFile(soundFile, LiquidRemindersSaved.settings.soundChannel)
end

-- Verifies that reminder data is structured correctly
-- Used before importing a reminder
function LRP:VerifyReminderIntegrity(reminderData)
    if type(reminderData) ~= "table" then return end
    if not next(reminderData) then return end

    if not reminderData.trigger then return end
    if not reminderData.trigger.duration then return end
    if not reminderData.trigger.time then return end

    if not reminderData.display then return end
    if not reminderData.load then return end

    return true
end

-- Returns the time that the reminder will show on the timeline
-- This is not necessarily the same as the actual time it will show in-fight, as it may be relative to an event that happens at a variable time
function LRP:GetReminderTimelineTime(timelineData, reminderData)
    local relativeTo = reminderData.trigger.relativeTo

    if not relativeTo then
        return reminderData.trigger.time
    end

    local event = relativeTo.event
    local value = relativeTo.value
    local count = relativeTo.count

    for _, eventInfo in ipairs(timelineData.events) do
        if event == eventInfo.event and value == eventInfo.value then
            return eventInfo.entries[count] and eventInfo.entries[count][1] + reminderData.trigger.time
        end
    end
end

-- Adds a constant time to all entries in a timeline table
-- Use negative time to substract time
function LRP:AddTimeToTimeline(timeline, timeToAdd)
    for _, eventInfo in ipairs(timeline) do
        for _, entry in ipairs(eventInfo.entries) do
            entry[1] = entry[1] + timeToAdd
        end
    end
end

-- Adds entries from one timeline table to another
function LRP:MergeTimeline(fromTimeline, toTimeline)
    for _, fromEventInfo in ipairs(fromTimeline) do
        local inserted = false

        local fromEvent = fromEventInfo.event
        local fromValue = fromEventInfo.value

        for _, toEventInfo in ipairs(toTimeline) do
            local toEvent = toEventInfo.event
            local toValue = toEventInfo.value

            if fromEvent == toEvent and fromValue == toValue then
                tAppendAll(
                    toEventInfo.entries,
                    fromEventInfo.entries
                )

                inserted = true

                break
            end
        end

        if not inserted then
            table.insert(
                toTimeline,
                fromEventInfo
            )
        end
    end
end

-- Repeats a timeline on an interval
-- Phase table may optionally be passed, and will be repeated as well
function LRP:RepeatTimeline(timeline, interval, count, phases)
    local eventsToRepeat = CopyTable(timeline)
    local phaseToRepeat = phases and CopyTable(phases[1])

    for i = 1, count do
        -- Events
        local offset = i * interval

        for eventNumber, eventInfo in ipairs(eventsToRepeat) do
            for _, entry in ipairs(eventInfo.entries) do
                table.insert(
                    timeline[eventNumber].entries,
                    {entry[1] + offset, entry[2]}
                )
            end
        end

        -- Phases
        if phaseToRepeat then
            if not phases[i] then phases[i] = CopyTable(phaseToRepeat) end

            phases[i].count = phaseToRepeat.count + (i - 1) * (phaseToRepeat.count - 1)
            phases[i].name = string.format("Rotation %d", i + 1)
            phases[i].shortName = string.format("R%d", i + 1)
        end
    end
end

-- For the currently set timelineData, find the phase that a reminder is relative to
-- This is used when loading in a reminder to know which phase to select from the dropdown
-- Also used when dragging reminders, to know whether they should be kept relative to the same event
function LRP:GetPhaseFromReminder(reminderData)
    local timelineData = LRP:GetCurrentTimelineInfo().timelineData
    local relativeTo = reminderData.trigger.relativeTo
    
    if not relativeTo then
        return 0 -- Relative to pull
    end

    local event = relativeTo.event
    local value = relativeTo.value
    local count = relativeTo.count

    for phaseCount, phaseInfo in ipairs(timelineData.phases) do
        if phaseInfo.event == event and phaseInfo.value == value and phaseInfo.count == count then
            return phaseCount
        end
    end

    -- If we are here, no phase was matched, even though the reminder is relative to an event (not to pull)
end

-- Returns the number of characters for a Utf8 string
-- Regular # or string.len returns the byte length, but in Utf8 characters can consist of multiple bytes
function LRP:Utf8Len(text)
    local count = 0

    for i = 1, #text do -- # (and string.len) counts byte characters
        local byte = text:byte(i)

        if byte < 128 then -- Single byte value (i.e. ASCII)
            count = count + 1
        elseif byte > 191 and byte < 244 then -- Start byte for a multi-byte sequence
            count = count + 1
        end
    end

    return count
end

function LRP:Utf8Sub(text, first, last)
    if not last then last = math.huge end
    if not type(text) == "string" then return text end

    local count = 0
    local result = ""

    for i = 1, #text do -- # (and string.len) counts byte characters
        local byte = text:byte(i)

        if byte < 128 then -- Single byte value (i.e. ASCII)
            count = count + 1
        elseif byte > 191 and byte < 244 then -- Start byte for a multi-byte sequence
            count = count + 1
        end

        if count > last then break end

        if count >= first then
            result = result .. string.char(byte)
        end
    end

    return result
end

-- Uppercases the first character in a string, and lowercases the rest
function LRP:Utf8CharacterName(text)
    local toUppercase = LRP:Utf8Sub(text, 1, 1)
    local toLowercase = LRP:Utf8Sub(text, 2) 

    return string.upper(toUppercase) .. string.lower(toLowercase)
end

local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("LOADING_SCREEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
eventFrame:SetScript("OnEvent", UpdatePlayerInfo)