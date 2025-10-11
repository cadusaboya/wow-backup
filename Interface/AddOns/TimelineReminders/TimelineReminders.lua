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
    if LiquidRemindersSaved.reminders == nil then LiquidRemindersSaved.reminders = {} end
    if LiquidRemindersSaved.spellBookData == nil then LiquidRemindersSaved.spellBookData = {} end
    if LiquidRemindersSaved.spellBookData[LRP.flavorNumber] == nil then LiquidRemindersSaved.spellBookData[LRP.flavorNumber] = {} end
    if LiquidRemindersSaved.deathData == nil then LiquidRemindersSaved.deathData = {} end
    if LiquidRemindersSaved.nameColorCache == nil then LiquidRemindersSaved.nameColorCache = {} end
    if LiquidRemindersSaved.specializationInfoCache == nil then LiquidRemindersSaved.specializationInfoCache = {} end
    if LiquidRemindersSaved.settings == nil then LiquidRemindersSaved.settings = {} end
    if LiquidRemindersSaved.templates == nil then LiquidRemindersSaved.templates = {} end

    local settings = LiquidRemindersSaved.settings
    if settings.soundChannel == nil then settings.soundChannel = "Master" end
    if settings.ttsVolume == nil then settings.ttsVolume = 100 end
    if settings.timeline == nil then settings.timeline = {} end
    if settings.reminderTypes == nil then settings.reminderTypes = {} end
    if settings.importOptions == nil then settings.importOptions = {} end
    if settings.templates == nil then settings.templates = {} end
    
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
    if timeline.lockReminderButtons == nil then timeline.lockReminderButtons = false end
    if timeline.trackVisibility == nil then timeline.trackVisibility = {} end

    local reminderTypes = settings.reminderTypes
    if reminderTypes.TEXT == nil then reminderTypes.TEXT = {} end
    if reminderTypes.TEXT.alignment == nil then reminderTypes.TEXT.alignment = "CENTER" end
    if reminderTypes.TEXT.size == nil then reminderTypes.TEXT.size = 40 end
    if reminderTypes.TEXT.font == nil then reminderTypes.TEXT.font = "Interface\\Addons\\TimelineReminders\\LiquidUI\\Media\\Fonts\\PTSansNarrow.ttf" end
    if reminderTypes.TEXT.grow == nil then reminderTypes.TEXT.grow = "UP" end

    if reminderTypes.SPELL == nil then reminderTypes.SPELL = {} end
    if reminderTypes.SPELL.alignment == nil then reminderTypes.SPELL.alignment = "LEFT" end
    if reminderTypes.SPELL.size == nil then reminderTypes.SPELL.size = 60 end
    if reminderTypes.SPELL.font == nil then reminderTypes.SPELL.font = "Interface\\Addons\\TimelineReminders\\LiquidUI\\Media\\Fonts\\PTSansNarrow.ttf" end
    if reminderTypes.SPELL.grow == nil then reminderTypes.SPELL.grow = "UP" end
    if reminderTypes.SPELL.showAsText == nil then reminderTypes.SPELL.showAsText = false end

    local importOptions = settings.importOptions
    if importOptions.duration == nil then importOptions.duration = true end
    if importOptions.color == nil then importOptions.color = true end
    if importOptions.tts == nil then importOptions.tts = true end
    if importOptions.sound == nil then importOptions.sound = true end
    if importOptions.countdown == nil then importOptions.countdown = true end
    if importOptions.glow == nil then importOptions.glow = true end

    local templates = settings.templates
    if templates.showRelevantTemplatesOnly == nil then templates.showRelevantTemplatesOnly = true end
    if templates.flashButton == nil then templates.flashButton = true end
end

-- Ensure every timeline has an accompanying reminder table, and at least one profile
local function EnsureProfileExists()
	local reminderTable = LiquidRemindersSaved.reminders

	for _, instances in pairs(LRP.timelineData) do
        for _, instanceInfo in ipairs(instances) do
            for _, encounterInfo in ipairs(instanceInfo.encounters) do
				local encounterID = encounterInfo.id

				if not reminderTable[encounterID] then
					reminderTable[encounterID] = {}
				end

				if not reminderTable[encounterID][1] then
					reminderTable[encounterID][1] = {}
				end

				if not reminderTable[encounterID][2] then
					reminderTable[encounterID][2] = {}
				end

				if not next(reminderTable[encounterID][1]) then
					reminderTable[encounterID][1]["Default profile"] = LRP:EmptyProfile()
				end

				if not next(reminderTable[encounterID][2]) then
					reminderTable[encounterID][2]["Default profile"] = LRP:EmptyProfile()
				end
			end
		end
	end
end

-- Ensures profile tables (and every reminder in there) is structured properly
-- Improperly structured reminders are removed
local function EnsureReminderIntegrity()
    local emptyProfile = LRP:EmptyProfile()

    for _, encounterReminders in pairs(LiquidRemindersSaved.reminders) do
        for _, difficultyReminders in pairs(encounterReminders) do
            for _, profile in pairs(difficultyReminders) do
                if not profile.reminders then profile.reminders = {} end

                -- If there are reminders outside of the reminders table, move them into it
                for id, reminderData in pairs(profile) do
                    -- If it's an intended profile subtable, don't do anything
                    if not emptyProfile[id] then
                        profile.reminders[id] = reminderData
                        profile[id] = nil
                    end
                end

                -- Remove any invalid reminders from the reminder table
                for key, reminderData in pairs(profile.reminders) do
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
                        profile.reminders[key] = nil
                    end
                end
            end
        end
    end
end

-- Ensures that every profile contains an appropriate options table for the encounter it belongs to
-- Each encounter's data has a defaultOptions table
-- This function makes sure that every key in that table is also present in the profile's options table
-- If the key didn't exist before, it's set to its default value
local function EnsureProfileOptions()
    for _, instances in pairs(LRP.timelineData) do
        for _, instance in pairs(instances) do
            for _, encounter in pairs(instance.encounters) do
                local encounterID = encounter.id

                for difficulty, data in ipairs(encounter) do
                    local defaultOptions = data.defaultOptions or {}
                    local profiles = LiquidRemindersSaved.reminders[encounterID][difficulty]

                    for _, profile in pairs(profiles) do
                        if not profile.options then profile.options = {} end

                        -- Remove keys that are not in default options
                        for key in pairs(profile.options) do
                            if not defaultOptions[key] then
                                profile.options[key] = nil
                            end
                        end

                        -- Add keys that are not present in the profile
                        for key, defaultValue in pairs(defaultOptions) do
                            if not profile.options[key] then
                                profile.options[key] = defaultValue
                            end
                        end
                    end
                end
            end
        end
    end
end

local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("ADDON_LOADED")

eventFrame:SetScript(
    "OnEvent",
    function(_, event, ...)
        if event == "ADDON_LOADED" then
            local addOnName = ...

            if addOnName == "TimelineReminders" then
                SharedMedia:Register("font", "PT Sans Narrow", "Interface\\Addons\\TimelineReminders\\LiquidUI\\Media\\Fonts\\PTSansNarrow.ttf")

                if not InCombatLockdown() then
                    SetCVar("Sound_NumChannels", 128)
                end

                EnsureSettings()
                EnsureProfileExists()
                EnsureReminderIntegrity()
                EnsureProfileOptions()

                LRP:Modernize()

                LRP.LiquidUI:Initialize(LiquidRemindersSaved)

                LRP:InitializeTimelineData()
                LRP:InitializeTextFormatter()
                LRP:InitializeProfileWindow()
                LRP:InitializeNoteInterpreter()
                LRP:InitializeInterface()
                LRP:InitializeDisplay()
            end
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