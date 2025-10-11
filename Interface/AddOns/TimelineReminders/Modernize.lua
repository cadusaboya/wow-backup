local _, LRP = ...

local version = 25

function LRP:Modernize()
    local internalVersion = LiquidRemindersSaved.internalVersion

    -- If this is the first time the addon is used, don't run modernize
    if not internalVersion then internalVersion = version end

    -- Only mythic used to be supported, and all the reminders were in a single table
    -- Now that two difficulties per game version are supported (heroic/mythic for retail, normal/heroic for classic), split them up
    if internalVersion < 4 then
        for encounterID, encounterReminders in pairs(LiquidRemindersSaved.reminders) do
            if not (encounterReminders[1] or encounterReminders[2]) then
                local copyReminders = CopyTable(encounterReminders)

                LiquidRemindersSaved.reminders[encounterID] = {
                    [1] = {}, -- Heroic
                    [2] = copyReminders
                }
            end
        end
    end

    if internalVersion < 5 then
        local classNames = {
            DEATHKNIGHT = true,
            DEMONHUNTER = true,
            DRUID = true,
            EVOKER = true,
            HUNTER = true,
            MAGE = true,
            MONK = true,
            PALADIN = true,
            PRIEST = true,
            ROGUE = true,
            SHAMAN = true,
            WARLOCK = true,
            WARRIOR = true
        }

        if not LiquidRemindersSaved.spellBookData[10] then -- TWW
            LiquidRemindersSaved.spellBookData[10] = {}
        end

        for class in pairs(classNames) do
            if LiquidRemindersSaved.spellBookData[class] then
                LiquidRemindersSaved.spellBookData[10][class] = CopyTable(LiquidRemindersSaved.spellBookData[class])

                LiquidRemindersSaved.spellBookData[class] = nil
            end
        end
    end

    -- Some users were reporting Lua errors due to encounter reminder tables not having difficulty subtables
    -- This should have been taken care of in version 4, but somehow maybe have failed
    if internalVersion < 6 then
        for _, encounterReminders in pairs(LiquidRemindersSaved.reminders) do
            if not encounterReminders[1] then
                encounterReminders[1] = {}
            end

            if not encounterReminders[2] then
                encounterReminders[2] = {}
            end
        end
    end

    -- spellID field in timeline changed to value
    if internalVersion < 7 then
        for _, difficultyReminders in pairs(LiquidRemindersSaved.reminders) do
            for _, encounterReminders in pairs(difficultyReminders) do
                for _, reminderData in pairs(encounterReminders) do
                    if reminderData.trigger and reminderData.trigger.relativeTo and reminderData.trigger.relativeTo.spellID then
                        reminderData.trigger.relativeTo.value = reminderData.trigger.relativeTo.spellID

                        reminderData.trigger.relativeTo.spellID = nil
                    end
                end
            end
        end
    end

    if internalVersion < 9 then
        if LiquidRemindersSaved.settings.defaultReminder and not LiquidRemindersSaved.settings.defaultReminder.sound then
            LiquidRemindersSaved.settings.defaultReminder.sound = {
                enabled = false,
                time = 0,
                file = "Interface\\Addons\\TimelineReminders\\Media\\Sounds\\TR_Beep.mp3"
            }
        end
    end

    -- Countdown got introduced to reminders
    if internalVersion < 10 then
        if LiquidRemindersSaved.settings.defaultReminder and not LiquidRemindersSaved.settings.defaultReminder.countdown then
            LiquidRemindersSaved.settings.defaultReminder.countdown = {
                enabled = false,
                start = 3,
                voice = "Sara"
            }
        end
    end

    -- Public/personal MRT note toggle now shows/hides them in-fight as well (rather than just on the timeline)
    if internalVersion < 11 then
        if LiquidRemindersSaved.settings.timeline.showNoteReminders ~= nil then
            LiquidRemindersSaved.settings.timeline.personalNoteReminders = true
            LiquidRemindersSaved.settings.timeline.publicNoteReminders = true

            LiquidRemindersSaved.settings.timeline.showNoteReminders = nil
        end
    end

    if internalVersion < 12 then
        if LiquidRemindersSaved.settings.timeline.ignoreNoteInDungeon == nil then
            LiquidRemindersSaved.settings.timeline.ignoreNoteInDungeon = false
        end
    end

    if internalVersion < 13 then
        if not LiquidRemindersSaved.settings.soundChannel then
            LiquidRemindersSaved.settings.soundChannel = "Master"
        end

        if not LiquidRemindersSaved.settings.ttsVolume then
            LiquidRemindersSaved.settings.ttsVolume = 100
        end
    end

    if internalVersion < 15 then
        if not LiquidRemindersSaved.settings.importOptions then
            LiquidRemindersSaved.settings.importOptions = {
                duration = true,
                color = true,
                tts = true,
                sound = true,
                countdown = true,
                glow = true
            }
        end
    end

    -- Somehow users ended up with reminders that are not inside a difficulty (or a profile) table
    -- By this time, the reminder data is gone and it'll be overwritten by "default profile"
    -- Just delete these
    if internalVersion < 19 then
        for _, encounterReminders in pairs(LiquidRemindersSaved.reminders) do
            for difficulty in pairs(encounterReminders) do
                if difficulty ~= 1 and difficulty ~= 2 then
                    encounterReminders[difficulty] = nil
                end
            end
        end
    end

    -- Backup for profiles
    if internalVersion < 20 then
        LiquidRemindersSaved.remindersBackup = CopyTable(LiquidRemindersSaved.reminders) or {}
    end

    -- Linger option got added
    if internalVersion < 21 then
        if LiquidRemindersSaved.settings.defaultReminder and not LiquidRemindersSaved.settings.defaultReminder.trigger.linger then
            LiquidRemindersSaved.settings.defaultReminder.trigger.linger = 0
        end
    end

    -- Mug'Zee was using Head Honcho buffs as phase changes, but the very first one doesn't always happen on pull
    -- Change to their Uncontrolled Destruction/Elemental Carnage buffs instead
    if internalVersion < 22 then
        if not LiquidRemindersSaved.reminders[3015] then return end

        for _, difficultyReminders in pairs(LiquidRemindersSaved.reminders[3015]) do
            for _, profileReminders in pairs(difficultyReminders) do
                for _, reminderData in pairs(profileReminders.reminders) do
                    local relativeTo = reminderData.trigger.relativeTo

                    if reminderData.trigger.relativeTo then
                        local event = relativeTo.event
                        local value = relativeTo.value

                        if event == "SPELL_AURA_APPLIED" then
                            if value == 466460 then -- Head Honcho: Zee
                                relativeTo.value = 468694 -- Uncontrolled Destruction
                            elseif value == 466459 then -- Head Honcho: Mug
                                relativeTo.value = 468658 -- Elemental Carnage
                            end
                        end
                    end
                end
            end
        end
    end

    if internalVersion < 23 then
        for _, encounterReminders in pairs(LiquidRemindersSaved.reminders) do
            for _, difficultyReminders in pairs(encounterReminders) do
                for _, profileReminders in pairs(difficultyReminders) do
                    for i, reminderData in pairs(profileReminders) do
                        if type(reminderData) ~= "table" then
                            profileReminders[i] = nil
                        end
                    end
                end
            end
        end
    end

    -- Profile options are introduced, and a bunch of new ways to verify reminder integrity
    if internalVersion < 24 then
        LiquidRemindersSaved.remindersBackup = CopyTable(LiquidRemindersSaved.reminders) or {}
    end

    -- LiquidUI is introduced
    if internalVersion < 25 then
        if not LiquidRemindersSaved.LiquidUI then LiquidRemindersSaved.LiquidUI = {} end

        -- spellDescriptionCache is moved into the LiquidUI SavedVariables table
        if not LiquidRemindersSaved.LiquidUI.spellDescriptionCache then
            LiquidRemindersSaved.LiquidUI.spellDescriptionCache = LiquidRemindersSaved.spellDescriptionCache

            LiquidRemindersSaved.spellDescriptionCache = nil
        end

        -- Frame size/position settings are moved into the Liquid UI SavedVariables table
        if not LiquidRemindersSaved.LiquidUI.frameSettings then
            LiquidRemindersSaved.LiquidUI.frameSettings = LiquidRemindersSaved.settings.frames

            LiquidRemindersSaved.settings.frames = nil
        end
    end

    LiquidRemindersSaved.internalVersion = version
end
