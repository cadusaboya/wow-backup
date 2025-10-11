local _, LRP = ...

local TIMELINE_TOP_MARGIN = 155 -- Distance between the top of the timeline and the window's top edge
local WINDOW_PADDING = 16
local WINDOW_MIN_WIDTH = 800
local WINDOW_MAX_WIDTH = 2000
local SPACING = 2

local REMINDER_BUTTON_PANEL_MARGIN = 8
local REMINDER_BUTTON_PANEL_SPACING = 16

LRP.handlers = {}

local view, timeline, trackLabelContainer, exceedsTimePanel, unknownEventPanel, encounterDropdown, profileDropdown, simulateButton, importExportButton

local oldTimelineData -- Used to check if the viewed encounter actually changed OnEncounterChanged
local timelineInfo = {}
local remindersMRT = {} -- TODO: make sure these are populated before ever calling AddAllReminderButtons()

-- Updates the timelineInfo table
-- This table effectively serves as a global utility/reference for which encounter/etc. is selected
-- Should be called whenever the selected encounter or profile changes
local function UpdateTimelineInfo()
    local instanceType = LiquidRemindersSaved.settings.timeline.selectedInstanceType
    local instance = LiquidRemindersSaved.settings.timeline.selectedInstance
    local encounter = LiquidRemindersSaved.settings.timeline.selectedEncounter
    local difficulty = LiquidRemindersSaved.settings.timeline.selectedDifficulty
    
    local encounterInfo = LRP.timelineData[instanceType][instance].encounters[encounter]
    local encounterID = encounterInfo.id
    local timelineData = LRP.timelineData[instanceType][instance].encounters[encounter][difficulty]
    local warning = timelineData.warning
    local profileName = LiquidRemindersSaved.settings.timeline.selectedProfiles[encounterID][difficulty]
    local profile = LiquidRemindersSaved.reminders[encounterID][difficulty][profileName]
    local reminders = profile.reminders
    local options = profile.options

    if timelineData.Rebuild then
        timelineData:Rebuild(options)

        LRP:PrepareDifficultyData(timelineData)
    end

    timelineInfo = {
        timelineData = timelineData,
        warning = warning,
        reminders = reminders,
        instanceType = instanceType,
        encounterInfo = encounterInfo,
        encounterID = encounterID,
        profileName = profileName,
        profile = profile,
        options = options,
        difficulty = difficulty
    }
end

local function UpdateWindowHeight()
    local height = 2 * TIMELINE_TOP_MARGIN + trackLabelContainer:GetHeight()

    LRP.window:SetHeight(height)
    LRP.window:SetResizeBounds(WINDOW_MIN_WIDTH, height, WINDOW_MAX_WIDTH, height)
end

function LRP:GetCurrentTimelineInfo()
    return timelineInfo
end

local function AddReminderButton(reminderButton, shouldPosition)
    if reminderButton.exceedsTime then
        exceedsTimePanel:AddReminderButton(reminderButton)

        if shouldPosition then exceedsTimePanel:PositionReminderButtons() end
    elseif reminderButton.unknownEvent then
        unknownEventPanel:AddReminderButton(reminderButton)

        if shouldPosition then unknownEventPanel:PositionReminderButtons() end
    else
        timeline:AddReminderButton(reminderButton)

        if shouldPosition then timeline:PositionReminderButtons() end
    end
end

local function AddAllReminderButtons()
    local showRelevantRemindersOnly = LiquidRemindersSaved.settings.timeline.showRelevantRemindersOnly
    local combinedReminderData = {timelineInfo.reminders}
    
    tAppendAll(combinedReminderData, remindersMRT)

    for i, reminderTable in ipairs(combinedReminderData) do
        local isMRT = i > 1

        for id, reminder in pairs(reminderTable) do
            local isRelevant = LRP:IsRelevantReminder(reminder)
            local shouldShow = isRelevant or not showRelevantRemindersOnly

            if shouldShow then
                local reminderButton = LRP:CreateReminderButton()

                reminderButton:SetReminderData(id, reminder, timelineInfo.timelineData, isMRT)

                AddReminderButton(reminderButton)
            end
        end
    end

    timeline:PositionReminderButtons()
    exceedsTimePanel:PositionReminderButtons()
    unknownEventPanel:PositionReminderButtons()
end

-- Updates the remindersMRT table according to the MRT note/visibility options
local function UpdateNoteReminders()
    remindersMRT = {}

    -- If no MRT reminders are available, return
    if not LRP.MRTReminders then return end

    -- If we are viewing a dungeon timeline, and the user is ignoring note in dungeon, return
    local ignoreNoteInDungeon = LiquidRemindersSaved.settings.timeline.ignoreNoteInDungeon
    local isDungeon = timelineInfo.instanceType == "DUNGEON"

    if ignoreNoteInDungeon and isDungeon then return end

    -- Add MRT note sources that the user wants to see
    local encounterID = timelineInfo.encounterID

    if LiquidRemindersSaved.settings.timeline.personalNoteReminders then
        table.insert(remindersMRT, LRP.MRTReminders.personal.ALL)
        table.insert(remindersMRT, LRP.MRTReminders.personal[encounterID])
    end

    if LiquidRemindersSaved.settings.timeline.publicNoteReminders then
        table.insert(remindersMRT, LRP.MRTReminders.public.ALL)
        table.insert(remindersMRT, LRP.MRTReminders.public[encounterID])
    end
end

-- TODO: only delete from the appropriate place, or check if it actually existed before positioning
local function RemoveReminderButton(reminderID, shouldPosition)
    timeline:RemoveReminderButton(reminderID)
    if shouldPosition then timeline:PositionReminderButtons() end

    exceedsTimePanel:RemoveReminderButton(reminderID)
    if shouldPosition then exceedsTimePanel:PositionReminderButtons() end

    unknownEventPanel:RemoveReminderButton(reminderID)
    if shouldPosition then unknownEventPanel:PositionReminderButtons() end
end

local function RemoveAllReminderButtons()
    timeline:RemoveAllReminderButtons()
    exceedsTimePanel:RemoveAllReminderButtons()
    unknownEventPanel:RemoveAllReminderButtons()
end

-- Handlers
function LRP.handlers.OnAddReminder(reminderID, shouldPosition)
    local reminderData = timelineInfo.reminders[reminderID]
    local isRelevant = LRP:IsRelevantReminder(reminderData)

    if isRelevant or not LiquidRemindersSaved.settings.timeline.showRelevantRemindersOnly then
        local reminderButton = LRP:CreateReminderButton()

        reminderButton:SetReminderData(reminderID, reminderData, timelineInfo.timelineData)

        AddReminderButton(reminderButton, shouldPosition)
    end

    LRP:SetExportStale()
end

function LRP.handlers.OnDeleteReminder(reminderID)
    RemoveReminderButton(reminderID, true)

    LRP:SetExportStale()
end

function LRP.handlers.OnUpdateReminder(reminderID)
    -- Remove old reminder button
    RemoveReminderButton(reminderID)

    LRP.handlers.OnAddReminder(reminderID, true)
end

function LRP.handlers.OnNoteVisibilityUpdate()
    RemoveAllReminderButtons()
    UpdateNoteReminders()
    AddAllReminderButtons()
end

function LRP.handlers.OnNoteUpdate()
    RemoveAllReminderButtons()
    UpdateNoteReminders()
    AddAllReminderButtons()
end

function LRP.handlers.OnDefaultSettingsUpdate()
    LRP:ApplyDefaultSettingsToNote()

    RemoveAllReminderButtons()
    AddAllReminderButtons()
end

function LRP.handlers.OnPlayerInfoChanged()
    RemoveAllReminderButtons()
    AddAllReminderButtons()
end

function LRP.handlers.OnSimulateStart(simulationOffset)
    timeline:StartSimulateLine(simulationOffset)

    simulateButton:SetText("|cff00ff00Stop|r")
end

function LRP.handlers.OnSimulateStop()
    timeline:StopSimulateLine()

    simulateButton:SetText("|cff00ff00Simulate|r")
end

function LRP.handlers.OnWindowClosed()
    LRP:StopSimulation()
end

function LRP.handlers.OnImportReminders()
    RemoveAllReminderButtons()
    AddAllReminderButtons()

    LRP:SetExportStale()
end

-- Called whenever the "show relevant reminders only" option is (un)checked
function LRP.handlers.OnRelevanceToggle()
    RemoveAllReminderButtons()
    AddAllReminderButtons()
end

-- Called when the selected profile for the currently viewed encounter changes
-- This is naturally called as a result of the viewed encounter changing, since that always results in a profile swap
function LRP.handlers.OnProfileSelected()
    UpdateTimelineInfo()

    timeline:SetTimelineData(timelineInfo.timelineData)
    timeline:PositionDeathLine()

    trackLabelContainer:Rebuild(timeline)

    -- Rebuild all reminder buttons
    RemoveAllReminderButtons()
    UpdateNoteReminders()
    AddAllReminderButtons()

    LRP:SetExportStale()

    -- Close config/export/simulation
    if LRP.reminderConfig then
        LRP.reminderConfig:Hide()
    end

    if LRP.importExportWindow then
        LRP.importExportWindow:Hide()
    end

    if LRP.simulation then
        LRP:StopSimulation()
    end

    UpdateWindowHeight()

    -- Some safety measures in case timeline options changed, resulting in being zoomed out to far
    -- or viewing the timeline at a time that is beyond the timeline span
    view:ZoomTimeline(0)
    view:SetViewTime(0)
end

function LRP.handlers.OnProfileRenamed(isSelectedProfile)
    UpdateTimelineInfo()

    if isSelectedProfile then
        local encounterID = timelineInfo.encounterID
        local difficulty = timelineInfo.difficulty
        local selectedProfile = LiquidRemindersSaved.settings.timeline.selectedProfiles[encounterID][difficulty]

        profileDropdown:SetValue(selectedProfile)
    else
        profileDropdown:Rebuild()
    end
end

function LRP.handlers.OnProfileAdded()
    LRP.handlers.OnProfileRenamed(true) -- This forces a rebuild
end

function LRP.handlers.OnProfileOptionsChanged(isSelectedProfile)
    if not isSelectedProfile then return end

    local currentViewTime = view:GetViewTime()

    LRP.handlers.OnProfileSelected()

    view:SetViewTime(currentViewTime)
end

-- Called when selectedInstance/type/encounter/difficulty in LiquidRemindersSaved.settings.timeline changes
function LRP.handlers.OnEncounterChanged()
    UpdateTimelineInfo()

    if timelineInfo.timelineData == oldTimelineData then return end -- Don't rebuild if we "changed" to the same encounter

    oldTimelineData = timelineInfo.timelineData

    -- Select profile for this encounter (this results in OnProfileSelected being run)
    profileDropdown:SetValue(timelineInfo.profileName)

    view:SetViewTime(0)
end

function LRP.handlers.OnPlayerDeath()
    timeline:PositionDeathLine()
end

function LRP.handlers.OnToggleDeathLine()
    if LiquidRemindersSaved.settings.timeline.showDeathLine then
        timeline:ShowDeathLine()
    else
        timeline:HideDeathLine()
    end
end

-- Called when reminder button panels show/hide
function LRP.handlers.OnToggleReminderButtonPanel()
    local exceedsTimePanelShown = exceedsTimePanel:IsShown()

    if exceedsTimePanelShown then
        unknownEventPanel:SetPoint("TOPLEFT", exceedsTimePanel, "TOPRIGHT", REMINDER_BUTTON_PANEL_SPACING, 0)
    else
        unknownEventPanel:SetPoint("TOPLEFT", exceedsTimePanel, "TOPLEFT")
    end
end

-- Init
function LRP:InitializeTimeline()
    UpdateTimelineInfo()

    -- Labels
    trackLabelContainer = LRP:CreateTrackLabelContainer(LRP.window)

    -- View
    view = LRP:CreateView(LRP.window)
    timeline = view.timeline

    -- Exceeds timeline span panel
    exceedsTimePanel = LRP:CreateReminderButtonPanel(
        LRP.window,
        "Exceeds timeline maximum",
        "These reminders are set to show up after the maximum time on the timeline. As such, they cannot be displayed.|n|n" ..
        "|cff29ff62These reminders may still show up during an encounter, if it lasts long enough!|r"
    )

    exceedsTimePanel:SetPoint("TOPLEFT", LRP.window.moverFrame, "BOTTOMLEFT", REMINDER_BUTTON_PANEL_MARGIN, -REMINDER_BUTTON_PANEL_MARGIN)

    -- References unknown events panel
    unknownEventPanel = LRP:CreateReminderButtonPanel(
        LRP.window,
        "References unknown event",
        "These reminders are relative to events that are not on the timeline. As such, the the addon doesn't know where to display them.|n|n" ..
        "|cff29ff62These reminders may still show up during an encounter, if the event does occur!|r"
    )

    -- Profile dropdown
    profileDropdown = LRP:CreateProfileDropdown(LRP.window)

    -- Encounter dropdown
    encounterDropdown = LRP:CreateEncounterDropdown(LRP.window)

    encounterDropdown:SetValue(
        {
            -- Dungeons don't have a heroic/mythic choice in the dropdown, so if we previously had a dungeon timeline suggested, don't supply a difficulty
            LiquidRemindersSaved.settings.timeline.selectedInstanceType or 1,
            LiquidRemindersSaved.settings.timeline.selectedInstance or 1,
            LiquidRemindersSaved.settings.timeline.selectedEncounter or 1,
            LiquidRemindersSaved.settings.timeline.selectedInstanceType ~= 2 and (LiquidRemindersSaved.settings.timeline.selectedDifficulty or 2) or nil
        }
    )

    -- Simulate button
    simulateButton = LRP:CreateButton(
        LRP.window,
        "|cff00ff00Simulate|r",
        function()
            if LRP.simulation then
                LRP:StopSimulation()
            else
                LRP:StartSimulation(timeline:GetSpan(), view:GetViewTime())
            end
        end
    )

    LRP.LiquidUI:AddTooltip(simulateButton, "Simulates the fight and shows all relevant reminders. Simulation progression is indicated by the green line.|n|nSimulation starts where you are currently viewing the timeline.")

    -- Import/export button
    importExportButton = LRP:CreateButton(
        LRP.window,
        "Import/export",
        function()
            LRP.importExportWindow:SetShown(not LRP.importExportWindow:IsShown())
            LRP:ExportTimelineToMRT()
        end
    )

    -- Positioning
    trackLabelContainer:SetPoint("TOPLEFT", LRP.window, "TOPLEFT", WINDOW_PADDING, -TIMELINE_TOP_MARGIN)
    
    view:SetPoint("TOPLEFT", trackLabelContainer, "TOPRIGHT", SPACING, 0)
    view:SetPoint("BOTTOMLEFT", trackLabelContainer, "BOTTOMRIGHT", SPACING, 0)
    view:SetPoint("RIGHT", LRP.window, "RIGHT", -WINDOW_PADDING, 0)

    profileDropdown:SetPoint("BOTTOMLEFT", trackLabelContainer, "TOPLEFT", 0, SPACING)
    profileDropdown:SetPoint("BOTTOMRIGHT", trackLabelContainer, "TOPRIGHT", -26, SPACING)

    encounterDropdown:SetPoint("BOTTOMLEFT", profileDropdown, "TOPLEFT", 0, SPACING)
    encounterDropdown:SetPoint("BOTTOMRIGHT", profileDropdown, "TOPRIGHT", 0, SPACING)

    simulateButton:SetPoint("TOPLEFT", trackLabelContainer, "BOTTOMLEFT", 0, -SPACING)

    importExportButton:SetPoint("LEFT", simulateButton, "RIGHT", SPACING, 0)

    LRP.handlers.OnEncounterChanged()
end