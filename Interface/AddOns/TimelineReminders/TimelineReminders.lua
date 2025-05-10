local _, LRP = ...

local SharedMedia = LibStub("LibSharedMedia-3.0")

if LRP.isRetail then
	AddonCompartmentFrame:RegisterAddon({
		text = "Timeline Reminders",
		icon = "Interface\\AddOns\\TimelineReminders\\Media\\Textures\\logo_secondary.blp",
		registerForAnyClick = true,
		notCheckable = true,
		func = function()
			LRP.window:SetShown(not LRP.window:IsShown())
		end,
	})
end

local function EnsureSettings()
    if LiquidRemindersSaved == nil then LiquidRemindersSaved = {} end
    if LiquidRemindersSaved.spellDescriptionCache == nil then LiquidRemindersSaved.spellDescriptionCache = {} end
    if LiquidRemindersSaved.reminders == nil then LiquidRemindersSaved.reminders = {} end
    if LiquidRemindersSaved.spellBookData == nil then LiquidRemindersSaved.spellBookData = {} end
    if LiquidRemindersSaved.spellBookData[LRP.flavorNumber] == nil then LiquidRemindersSaved.spellBookData[LRP.flavorNumber] = {} end
    if LiquidRemindersSaved.deathData == nil then LiquidRemindersSaved.deathData = {} end
    if LiquidRemindersSaved.nameColorCache == nil then LiquidRemindersSaved.nameColorCache = {} end
    if LiquidRemindersSaved.specializationInfoCache == nil then LiquidRemindersSaved.specializationInfoCache = {} end
    if LiquidRemindersSaved.settings == nil then LiquidRemindersSaved.settings = {} end

    local settings = LiquidRemindersSaved.settings
    if settings.frames == nil then settings.frames = {} end
    if settings.soundChannel == nil then settings.soundChannel = "Master" end
    if settings.ttsVolume == nil then settings.ttsVolume = 100 end
    if settings.timeline == nil then settings.timeline = {} end
    if settings.reminderTypes == nil then settings.reminderTypes = {} end
    if settings.importOptions == nil then settings.importOptions = {} end

    local timeline = settings.timeline
    if timeline.selectedInstanceType == nil then timeline.selectedInstanceType = 1 end
    if timeline.selectedInstance == nil then timeline.selectedInstance = 1 end
    if timeline.selectedEncounter == nil then timeline.selectedEncounter = 1 end
    if timeline.selectedDifficulty == nil then timeline.selectedDifficulty = 2 end
    if timeline.selectedProfiles == nil then timeline.selectedProfiles = {} end
    if timeline.showRelevantRemindersOnly == nil then timeline.showRelevantRemindersOnly = false end
    if timeline.publicNoteReminders == nil then timeline.publicNoteReminders = true end
    if timeline.personalNoteReminders == nil then timeline.personalNoteReminders = true end
    if timeline.ignoreNoteInDungeon == nil then timeline.ignoreNoteInDungeon = false end
    if timeline.showDeathLine == nil then timeline.showDeathLine = true end
    if timeline.trackVisibility == nil then timeline.trackVisibility = {} end

    local reminderTypes = settings.reminderTypes
    if reminderTypes.TEXT == nil then reminderTypes.TEXT = {} end
    if reminderTypes.TEXT.alignment == nil then reminderTypes.TEXT.alignment = "CENTER" end
    if reminderTypes.TEXT.size == nil then reminderTypes.TEXT.size = 40 end
    if reminderTypes.TEXT.font == nil then reminderTypes.TEXT.font = LRP.gs.visual.font end
    if reminderTypes.TEXT.grow == nil then reminderTypes.TEXT.grow = "UP" end

    if reminderTypes.SPELL == nil then reminderTypes.SPELL = {} end
    if reminderTypes.SPELL.alignment == nil then reminderTypes.SPELL.alignment = "LEFT" end
    if reminderTypes.SPELL.size == nil then reminderTypes.SPELL.size = 60 end
    if reminderTypes.SPELL.font == nil then reminderTypes.SPELL.font = LRP.gs.visual.font end
    if reminderTypes.SPELL.grow == nil then reminderTypes.SPELL.grow = "UP" end
    if reminderTypes.SPELL.showAsText == nil then reminderTypes.SPELL.showAsText = false end

    local importOptions = settings.importOptions
    if importOptions.duration == nil then importOptions.duration = true end
    if importOptions.color == nil then importOptions.color = true end
    if importOptions.tts == nil then importOptions.tts = true end
    if importOptions.sound == nil then importOptions.sound = true end
    if importOptions.countdown == nil then importOptions.countdown = true end
    if importOptions.glow == nil then importOptions.glow = true end
end

local function EnsureReminderIntegrity()
    for _, encounterReminders in pairs(LiquidRemindersSaved.reminders) do
        for _, difficultyReminders in pairs(encounterReminders) do
            for _, profileReminders in pairs(difficultyReminders) do
                for key, reminderData in pairs(profileReminders) do
                    local valid = LRP:VerifyReminderIntegrity(reminderData)

                    if valid then
                        if not reminderData.sound then
                            reminderData.sound = {
                                enabled = false,
                                time = 0,
                                file = "Interface\\Addons\\TimelineReminders\\Media\\Sounds\\TR_Beep.mp3"
                            }
                        end

                        if not reminderData.countdown then
                            reminderData.countdown = {
                                enabled = false,
                                start = 3,
                                voice = "Sara"
                            }
                        end

                        if not reminderData.export then
                            reminderData.export = {}

                            local triggerText, rest = LRP:ExportReminderToMRT(reminderData)

                            reminderData.export.mrt = {
                                trigger = triggerText,
                                rest = rest
                            }
                        end

                        if not reminderData.trigger.linger then
                            reminderData.trigger.linger = 0
                        end
                    else
                        profileReminders[key] = nil
                    end
                end
            end
        end
    end
end

local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")

eventFrame:SetScript(
    "OnEvent",
    function(_, event, ...)
        if event == "ADDON_LOADED" then
            local addOnName = ...

            if addOnName == "TimelineReminders" then
                SharedMedia:Register("font", "PT Sans Narrow", "Interface\\Addons\\TimelineReminders\\Media\\Fonts\\PTSansNarrow.ttf")

                if not InCombatLockdown() then
                    SetCVar("Sound_NumChannels", 128)
                end

                EnsureSettings()
                EnsureReminderIntegrity()

                LRP:Modernize()
                LRP:InitializeTextFormatter()
                LRP:InitializeConfirmWindow()
                LRP:InitializeProfileWindow()
                LRP:InitializeTimelineData()
                LRP:InitializeNoteInterpreter()
                LRP:InitializeInterface()
                LRP:InitializeDisplay()
            end
        elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_SPECIALIZATION_CHANGED" then
            -- Specialization info is not available on ADDON_LOADED, so role/spec-based reminders don't show when "showRelevantRemindersOnly" is enabled.
            -- As a band-aid fix, rebuild the reminder lines on PLAYER_ENTERING_WORLD (as well as on PLAYER_SPECIALIZATION_CHANGED).

            LRP:BuildReminderLines()
        end
    end
)

SLASH_TIMELINEREMINDERS1 = "/lr"
SLASH_TIMELINEREMINDERS2 = "/tr"
SLASH_TIMELINEREMINDERS3 = "/timelinereminder"
SLASH_TIMELINEREMINDERS4 = "/timelinereminders"

function SlashCmdList.TIMELINEREMINDERS()
    LRP.window:SetShown(not LRP.window:IsShown())
end