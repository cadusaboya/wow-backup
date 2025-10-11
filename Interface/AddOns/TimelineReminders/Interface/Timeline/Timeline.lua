local _, LRP = ...

local MIN_HEIGHT = 8 -- Height when no tracks are active

local REMINDER_BUTTON_SIZE = 24
local REMINDER_BUTTON_MARGIN = 16 -- Space between the bottom of the view, and the top of the icon
local REMINDER_BUTTON_LANE_SPACING = 2
local DEFAULT_DENSITY = 0.15

local TRACK_HEIGHT = 24
local TRACK_SPACING = 2

local BACKGROUND_COLOR = {0.0, 0.0, 0.0, 0.5}

local INTERVAL_LINE_WIDTH = 1
local INTERVAL_LINE_COLOR = {0.3, 0.3, 0.3, 1.0}
local INTERVAL_LINE_INTERVAL = 10

local PHASE_LINE_WIDTH = 2
local PHASE_LINE_COLOR = {0.6, 0.6, 0.6, 1.0}
local PHASE_LINE_FONT_OBJECT = LiquidFont16

local DEATH_LINE_WIDTH = 2
local DEATH_LINE_COLOR = {255/255, 5/255, 40/255, 255/255}

local SIMULATE_LINE_WIDTH = 4
local SIMULATE_LINE_COLOR = {0.0, 1.0, 0.0, 1.0}

local CURSOR_LINE_WIDTH = 1
local CURSOR_LINE_COLOR = {1.0, 1.0, 1.0, 1.0}
local CURSOR_LINE_BOTTOM_MARGIN = 2

local CURSOR_TIME_SIZE = {50, 24}
local CURSOR_TIME_FONT_OBJECT = LiquidFont16

local DRAG_PIXEL_THRESHOLD = 2 -- Number of pixels a reminder needs to be dragged before it starts moving

local FRAME_LEVELS = {
    intervalLine = 1,
    trackHighlight = 2,
    track = 3,
    trackEntry = 4,
    phaseLine = 5,
    deathLine = 6,
    reminderLine = 7,
    reminderLineIcon = 8,
    draggedReminderLineIcon = 9,
    cursorLine = 10,
    cursorTime = 11,
    simulateLine = 12
}

function LRP:CreateTimeline(view)
    local timelineData
    local timelineDensity = DEFAULT_DENSITY

    local clipFrame = view.timelineClipFrame
    local phaseLineTitleClipFrame = view.phaseLineTitleClipFrame

    local tracks = {}
    local reminderButtons = {}

    local intervalLinePool = {}
    local phaseLinePool = {}

    -- Dragging reminders
    local startedDraggingReminderButton
    local draggingReminderButton
    local startDragX
    local keepRelativeToOnDrag -- Whether the reminder should stay relative to the same event on drag, even when dragged into a new phase
    local dragMinTime -- If keepRelativeToOnDrag is true, this is the timeline time of the event the reminder is relative to (don't drag it to the left of it)
    local duplicateDrag -- Whether we duplicated the button before dragging

    -- Timeline
    local timeline = CreateFrame("Button", nil, clipFrame)

    timeline:SetPoint("TOP", clipFrame, "TOP")

    -- Death line
    local deathLine = CreateFrame("Frame", nil, timeline)

    deathLine:SetWidth(DEATH_LINE_WIDTH)
    deathLine:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.deathLine)
    deathLine:Hide()

    deathLine.tex = deathLine:CreateTexture(nil, "BACKGROUND")
    deathLine.tex:SetAllPoints(deathLine)
    deathLine.tex:SetColorTexture(unpack(DEATH_LINE_COLOR))
    deathLine.tex:SetSnapToPixelGrid(false)
    deathLine.tex:SetTexelSnappingBias(0)

    -- Simulate line
    local simulateLine = CreateFrame("Frame", nil, timeline)

    simulateLine:SetWidth(SIMULATE_LINE_WIDTH)
    simulateLine:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.simulateLine)
    simulateLine:Hide()

    simulateLine.tex = simulateLine:CreateTexture(nil, "BACKGROUND")
    simulateLine.tex:SetAllPoints(simulateLine)
    simulateLine.tex:SetColorTexture(unpack(SIMULATE_LINE_COLOR))
    simulateLine.tex:SetSnapToPixelGrid(false)
    simulateLine.tex:SetTexelSnappingBias(0)

    -- Cursor line    
    local cursorLine = CreateFrame("Frame", nil, timeline)

    cursorLine:SetWidth(CURSOR_LINE_WIDTH)
    cursorLine:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.cursorLine)
    cursorLine:Hide()

    cursorLine.tex = cursorLine:CreateTexture(nil, "BACKGROUND")
    cursorLine.tex:SetAllPoints(cursorLine)
    cursorLine.tex:SetColorTexture(unpack(CURSOR_LINE_COLOR))
    cursorLine.tex:SetSnapToPixelGrid(false)
    cursorLine.tex:SetTexelSnappingBias(0)

    -- Cursor time
    local cursorTime = CreateFrame("Frame", nil, view) -- Parent to view (not to the child of a clip frame)

    cursorTime:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.cursorTime)
    cursorTime:SetPoint("TOP", cursorLine, "BOTTOM")
    cursorTime:SetSize(unpack(CURSOR_TIME_SIZE))
    cursorTime:Hide()

    cursorTime.tex = cursorTime:CreateTexture(nil, "BACKGROUND")
    cursorTime.tex:SetAllPoints(cursorTime)
    cursorTime.tex:SetColorTexture(unpack(BACKGROUND_COLOR))
    cursorTime.tex:SetSnapToPixelGrid(false)
    cursorTime.tex:SetTexelSnappingBias(0)

    cursorTime.text = cursorTime:CreateFontString()
    cursorTime.text:SetFontObject(CURSOR_TIME_FONT_OBJECT)
    cursorTime.text:SetPoint("CENTER", cursorTime, "CENTER", 1, -1)

    -- Getters/utility
    function timeline:GetTimelineWidth()
        return timelineData.span / timelineDensity
    end

    function timeline:GetDensity()
        return timelineDensity
    end

    function timeline:GetSpan()
        return timelineData.span
    end

    function timeline:GetEncounterID()
        return timelineData.id
    end

    -- Returns the number of pixels of the cursor's X position relative to the left of the timeline
    local function GetCursorOffsetX()
        local left = timeline:GetLeft()

        -- Can be the case when called on init, like in handlers.OnEncounterChanged when timeline is initialized
        if not left then return 0 end

        local cursorX = GetScaledCursorPosition()
        
        return cursorX - left
    end

    -- Returns the time at the cursor's X position
    -- Cursor does not need to be positioned over the timeline for this to function
    -- Optionally the cursor position can be clamped to the view
    function timeline:GetTimeAtCursor(clampedToView)
        local timelineTime = GetCursorOffsetX() * timelineDensity

        if clampedToView then
            local viewMin, viewMax = view:GetViewTime()
            
            timelineTime = Clamp(timelineTime, viewMin, viewMax)
        end

        return timelineTime
    end

    -- For some time on the timeline, returns the phase that it it's in, and at which time that phase starts
    function timeline:GetPhaseAtTime(timelineTime)
        local phases = timelineData.phases
        local phaseNumber = 0 -- Phase 0 means it's relative to pull

        for i, phase in ipairs(phases) do
            if timelineTime > phase.time then
                phaseNumber = i
            end
        end

        local phaseStartTime = phaseNumber == 0 and 0 or timelineData.phases[phaseNumber].time

        return phaseNumber, phaseStartTime
    end

    -- Converts time (in seconds) to corresponding pixel position on the timeline
    -- Example: the timeline is 1000 pixels wide, and spans 2:00. A time of 1:30 would then correspond to 750 pixels.
    function timeline:TimeToPosition(timelineTime)
        return timelineTime / timelineDensity
    end

    -- Should be called whenever timeline span changes
    -- For now this is just when timeline data itself changes
    -- In the future, phase times may be editable by the user
    local function UpdateWidth()
        timeline:SetWidth(timeline:GetTimelineWidth())
    end

    -- Should be called whenever the number of visible tracks changes
    function timeline:UpdateHeight()
        local visibleTracks = 0

        for _, track in ipairs(tracks) do
            if track:IsShown() then
                visibleTracks = visibleTracks + 1
            end
        end

        local height = visibleTracks * TRACK_HEIGHT + (visibleTracks - 1) * TRACK_SPACING

        height = math.max(height, MIN_HEIGHT)

        timeline:SetHeight(height)
    end

    local function GetReminderButtonByID(reminderID)
        for _, reminderButton in pairs(reminderButtons) do
            if reminderButton.id == reminderID then
                return reminderButton
            end
        end
    end

    -- Dragging
    local function DuplicateReminderButtonForDrag()
        local reminderID = LRP:GenerateUniqueID()
        local reminderData = startedDraggingReminderButton.data

        LRP:CreateReminder(reminderID, reminderData, false)

        local reminderButton = GetReminderButtonByID(reminderID)

        reminderButton.lane = startedDraggingReminderButton.lane

        startedDraggingReminderButton = reminderButton
    
        duplicateDrag = true
    end

    local function DragUpdate()
        local timeAtCursor = timeline:GetTimeAtCursor(true)

        -- Clamp to the phase that the reminder is relative to (if it's fixed)
        timeAtCursor = math.max(timeAtCursor, dragMinTime)

        local pixelOffset = timeline:TimeToPosition(timeAtCursor)

        draggingReminderButton.line:SetPoint("TOP", timeline, "TOPLEFT", pixelOffset, 0)
        draggingReminderButton.icon:SetPoint("TOP", timeline, "BOTTOMLEFT", pixelOffset, -REMINDER_BUTTON_MARGIN - (draggingReminderButton.lane - 1) * (REMINDER_BUTTON_SIZE + REMINDER_BUTTON_LANE_SPACING))
    end

    local function StartDragging()
        draggingReminderButton = startedDraggingReminderButton

        draggingReminderButton.icon:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.draggedReminderLineIcon)
        draggingReminderButton.dragging = true

        startedDraggingReminderButton = nil

        -- Determine if the reminder is relative to the phase it's located in on the timeline
        -- If not, maintain whatever it's relative to even when dragging it past a phase line
        local phaseAtButton = timeline:GetPhaseAtTime(draggingReminderButton.time)
        local relativeToPhase = LRP:GetPhaseFromReminder(draggingReminderButton.data)

        keepRelativeToOnDrag = phaseAtButton ~= relativeToPhase

        -- If keepRelativeToOnDrag is true, the reminder will remain relate to the same event regardless of where we drag it
        -- We obviously do not want the reminder to end up before the event (i.e. have a negative relative time)
        -- Check at what timeline time said event occurs, so we can clamp where the reminder ends up using it
        -- If the reminder is relative to pull, this number is just 0
        local relativeTo = draggingReminderButton.data.trigger.relativeTo

        if relativeTo and keepRelativeToOnDrag then
            local event = relativeTo.event
            local value = relativeTo.value
            local count = relativeTo.count

            for _, eventInfo in ipairs(timelineData.events) do
                if event == eventInfo.event and value == eventInfo.value then
                    dragMinTime = eventInfo.entries[count] and eventInfo.entries[count][1]

                    break
                end
            end
        else
            dragMinTime = 0
        end

        -- Disable all reminder button tooltips while dragging
        -- Make all other reminder buttons transparent
        for _, reminderButton in pairs(reminderButtons) do
            reminderButton:DisableTooltip()

            if not reminderButton.dragging then
                reminderButton.line:SetAlpha(0.5)
                reminderButton.icon:SetAlpha(0.5)
            end
        end

        LRP.LiquidUI:RefreshTooltip()

        DragUpdate() -- Make sure the button is immediately positioned
    end

    local function StopDragging(commitChanges)
        startedDraggingReminderButton = nil
        startDragX = nil

        if not draggingReminderButton then return end

        -- Only commit changes if the drag was stopped by releasing the left mouse button
        if commitChanges then
            local oldReminderTime = draggingReminderButton.time
            local newReminderTime = timeline:GetTimeAtCursor(true)

            newReminderTime = math.max(newReminderTime, dragMinTime)

            draggingReminderButton.time = newReminderTime

            if keepRelativeToOnDrag then -- Reminder should be kept relative to the same phase, regardless of where it's placed on the timeline
                local timeDifference = newReminderTime - oldReminderTime

                draggingReminderButton.data.trigger.time = LRP:Round(draggingReminderButton.data.trigger.time + timeDifference, 1)
            else -- Reminder should be made relative to whatever phase it's in (after the drag) on the timeline
                local phaseNumber, phaseStartTime = timeline:GetPhaseAtTime(newReminderTime)

                -- Update relativeTo table
                if phaseNumber > 0 then
                    local phaseInfo = timelineData.phases[phaseNumber]
                    
                    draggingReminderButton.data.trigger.relativeTo = {
                        event = phaseInfo.event,
                        value = phaseInfo.value,
                        count = phaseInfo.count
                    }
                else
                    draggingReminderButton.data.trigger.relativeTo = nil -- Relative to pull
                end

                -- Update reminder time
                draggingReminderButton.data.trigger.time = LRP:Round(newReminderTime - phaseStartTime, 1)
            end

            -- shouldPosition is false because we explicitly call PositionReminderButtons at the end of this function, regardless of whether we commit changes
            LRP:CreateReminder(draggingReminderButton.id, draggingReminderButton.data, false)
        elseif duplicateDrag then
            -- If we duplicated a reminder before dragging (i.e. the alt key was held down), and we don't want to commit changes
            -- Delete the reminder button that we created
            local reminderID = draggingReminderButton.id

            timeline:RemoveReminderButton(reminderID)
        end

        -- Enable tooltips again (they are disabled while dragging)
        -- Make all reminder buttons opaque again
        for _, reminderButton in pairs(reminderButtons) do
            reminderButton:EnableTooltip()

            reminderButton.line:SetAlpha(1.0)
            reminderButton.icon:SetAlpha(1.0)
        end

        -- Reset drag variables to their defaults
        draggingReminderButton.icon:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.reminderLineIcon)

        draggingReminderButton.dragging = nil
        draggingReminderButton = nil
        keepRelativeToOnDrag = nil
        duplicateDrag = nil
        dragMinTime = 0

        timeline:PositionReminderButtons()
    end

    -- Tracks
    local function ReleaseAllTracks()
        for _, track in ipairs(tracks) do
            track:Release()
        end

        tracks = {}
    end

    local function PositionTracks()
        local index = 0

        for _, track in ipairs(tracks) do
            if track:IsShown() then
                index = index + 1

                track:SetPoint("TOPLEFT", timeline, "TOPLEFT", 0, (index - 1) * -(TRACK_HEIGHT + TRACK_SPACING))
            end
        end
    end

    local function BuildTracks()
        ReleaseAllTracks()

        local timelineWidth = timeline:GetTimelineWidth()

        for _, eventEntry in ipairs(timelineData.events) do
            if eventEntry.show then
                local track = LRP:CreateTimelineTrack(timeline)

                track:SetSize(timelineWidth, TRACK_HEIGHT)
                track:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.track)
                track:SetDensity(timelineDensity)
                track:SetEvent(eventEntry)
                track:Rebuild()
                
                table.insert(tracks, track)
            end
        end

        PositionTracks()
    end

    local function GetTrack(value)
        for _, track in ipairs(tracks) do
            if track:GetValue() == value then
                return track
            end
        end
    end

    function timeline:GetTracks()
        return tracks
    end

    function timeline:ShowTrack(value)
        local track = GetTrack(value)

        track:Show()

        PositionTracks()
    end

    function timeline:HideTrack(value)
        local track = GetTrack(value)

        track:Hide()

        PositionTracks()
    end

    function timeline:SetTrackShown(value, shown)
        if shown then
            timeline:ShowTrack(value)
        else
            timeline:HideTrack(value)
        end
    end

    local function UpdateTrackVisibility()
        local trackVisibility = LiquidRemindersSaved.settings.timeline.trackVisibility[timelineData.id]

        for _, track in ipairs(tracks) do
            local value = track:GetValue()
            local shown = trackVisibility[value]
            
            timeline:SetTrackShown(value, shown)
        end
    end

    -- Interval lines
    local function AcquireIntervalLine(index)
        local intervalLine = intervalLinePool[index]

        if not intervalLine then
            intervalLine = CreateFrame("Frame", nil, timeline)

            intervalLine:SetWidth(INTERVAL_LINE_WIDTH)
            intervalLine:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.intervalLine)
    
            intervalLine.tex = intervalLine:CreateTexture(nil, "BACKGROUND")
            intervalLine.tex:SetAllPoints(intervalLine)
            intervalLine.tex:SetColorTexture(unpack(INTERVAL_LINE_COLOR))
            intervalLine.tex:SetSnapToPixelGrid(false)
            intervalLine.tex:SetTexelSnappingBias(0)

            intervalLinePool[index] = intervalLine
        end

        intervalLine:Show()

        return intervalLine
    end

    local function BuildIntervalLines()
        for _, intervalLine in pairs(intervalLinePool) do
            intervalLine:Hide()
        end

        local poolIndex = 0
    
        for timelineTime = INTERVAL_LINE_INTERVAL, timelineData.span, INTERVAL_LINE_INTERVAL do
            poolIndex = poolIndex + 1

            local intervalLine = AcquireIntervalLine(poolIndex)
            local offsetX = timeline:TimeToPosition(timelineTime)
    
            intervalLine:SetPoint("TOP", timeline, "TOPleft", offsetX, 0)
            intervalLine:SetPoint("BOTTOM", timeline, "BOTTOMLEFT", offsetX, 0)
        end
    end
    
    -- Phase lines
    local function AcquirePhaseLine(index)
        local phaseLine = phaseLinePool[index]

        if not phaseLine then
            phaseLine = CreateFrame("Frame", nil, timeline)

            phaseLine:SetWidth(PHASE_LINE_WIDTH)
            phaseLine:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.phaseLine)

            phaseLine.tex = phaseLine:CreateTexture(nil, "BACKGROUND")
            phaseLine.tex:SetAllPoints(phaseLine)
            phaseLine.tex:SetColorTexture(unpack(PHASE_LINE_COLOR))
            phaseLine.tex:SetSnapToPixelGrid(false)
            phaseLine.tex:SetTexelSnappingBias(0)

            phaseLine.label = phaseLineTitleClipFrame:CreateFontString()
            phaseLine.label:SetFontObject(PHASE_LINE_FONT_OBJECT)
            phaseLine.label:SetPoint("BOTTOM", phaseLine, "TOP", 0, 2)

            phaseLinePool[index] = phaseLine
        end

        phaseLine:Show()
        phaseLine.label:Show()

        return phaseLine
    end

    local function BuildPhaseLines()
        for _, phaseLine in pairs(phaseLinePool) do
            phaseLine:Hide()
            phaseLine.label:Hide() -- This is not parented to phaseLine (see comment in View.lua about phaseLineTitleClipFrame)
        end

        for poolIndex, phaseInfo in ipairs(timelineData.phases) do
            local phaseLine = AcquirePhaseLine(poolIndex)
            local offsetX = timeline:TimeToPosition(phaseInfo.time)

            phaseLine:SetPoint("TOP", timeline, "TOPLEFT", offsetX, 0)
            phaseLine:SetPoint("BOTTOM", timeline, "BOTTOMLEFT", offsetX, 0)

            phaseLine.label:SetText(phaseInfo.shortName)

            LRP.LiquidUI:AddTooltip(phaseLine.label, phaseInfo.name)
        end
    end

    -- Death line
    function timeline:ShowDeathLine()
        deathLine:Show()
    end
    
    function timeline:HideDeathLine()
        deathLine:Hide()
    end

    function timeline:PositionDeathLine()
        local encounterID = timelineData.id
        local deathData = LiquidRemindersSaved.deathData[encounterID]

        -- If there's no death data for this encounter, hide the death line
        if not (deathData and next(deathData))then
            timeline:HideDeathLine()

            return
        end

        local phaseNumber = deathData.phase or 0
        local phase = timelineData.phases[phaseNumber]

        -- If the phase doesn't exist for this encounter, hide the line
        -- The latter can happen when an encounter has more phases on mythic than it does on heroic, since they are not split
        if not phase then
            timeline:HideDeathLine()

            return
        end

        local relativeTime = deathData.time
        local phaseStartTime = phaseNumber == 0 and 0 or timelineData.phases[phaseNumber].time
        local timelineTime = phaseStartTime + relativeTime

        local offset = timeline:TimeToPosition(timelineTime)

        deathLine:SetPoint("TOP", timeline, "TOPLEFT", offset, 0)
        deathLine:SetPoint("BOTTOM", timeline, "BOTTOMLEFT", offset, 0)

        if LiquidRemindersSaved.settings.timeline.showDeathLine then
            timeline:ShowDeathLine()
        else
            timeline:HideDeathLine()
        end
    end

    -- Simulate line
    function timeline:StartSimulateLine(offset)
        simulateLine.startTime = GetTime()
        simulateLine.endTime = simulateLine.startTime + timeline:GetSpan()
        simulateLine.duration = simulateLine.endTime - simulateLine.startTime

        simulateLine:SetScript(
            "OnUpdate",
            function()
                local progress = GetTime() - simulateLine.startTime + offset
                local fraction = progress / simulateLine.duration
                local offsetX = fraction * timeline:GetTimelineWidth()

                simulateLine:SetPoint("TOP", timeline, "TOPLEFT", offsetX, 0)
                simulateLine:SetPoint("BOTTOM", timeline, "BOTTOMLEFT", offsetX, 0)
            end
        )

        simulateLine:Show()
    end

    function timeline:StopSimulateLine()
        simulateLine.startTime = nil
        simulateLine.endTime = nil
        simulateLine.duration = nil

        simulateLine:SetScript("OnUpdate", nil)
        simulateLine:Hide()
    end

    -- Cursor line
    local function ShowCursorLine()
        cursorLine:Show()
        cursorTime:Show()
    end

    local function HideCursorLine()
        cursorLine:Hide()
        cursorTime:Hide()
    end

    local function PositionCursorLine()
        local offsetX = GetCursorOffsetX()

        cursorLine:SetPoint("TOP", timeline, "TOPLEFT", offsetX, 0)
        cursorLine:SetPoint("BOTTOM", timeline, "BOTTOMLEFT", offsetX, -CURSOR_LINE_BOTTOM_MARGIN)
    end
    
    -- Reminder buttons
    function timeline:AddReminderButton(reminderButton)
        table.insert(reminderButtons, reminderButton)

        reminderButton.line:SetParent(timeline)
        reminderButton.icon:SetParent(timeline)

        reminderButton.line:Show()
        reminderButton.icon:Show()

        reminderButton.icon:ClearAllPoints()
        reminderButton.line:ClearAllPoints()
        reminderButton.line:SetPoint("BOTTOM", reminderButton.icon, "TOP")

        reminderButton.line:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.reminderLine)
        reminderButton.icon:SetFrameLevel(timeline:GetFrameLevel() + FRAME_LEVELS.reminderLineIcon)

        reminderButton.icon:SetScript(
            "OnMouseDown",
            function(_, button)
                if LiquidRemindersSaved.settings.timeline.lockReminderButtons then return end
                
                if button == "LeftButton" then
                    if reminderButton.MRT then return end

                    startedDraggingReminderButton = reminderButton
                    startDragX = GetScaledCursorPosition()
                end
            end
        )

        reminderButton.icon:SetScript(
            "OnMouseUp",
            function()
                StopDragging(true)
            end
        )
    end
    
    function timeline:RemoveReminderButton(reminderID)
        for index, reminderButton in ipairs(reminderButtons) do
            if reminderButton.id == reminderID then
                -- Cleanup
                reminderButton.dragging = nil
                reminderButton.lane = nil

                reminderButton.icon:SetScript("OnMouseDown", nil)
                reminderButton.icon:SetScript("OnMouseUp", nil)

                reminderButton:Release()

                table.remove(reminderButtons, index)
            end
        end
    end
    
    function timeline:RemoveAllReminderButtons()
        for _, reminderButton in ipairs(reminderButtons) do
            -- Cleanup
            reminderButton.dragging = nil
            reminderButton.lane = nil

            reminderButton.icon:SetScript("OnMouseDown", nil)
            reminderButton.icon:SetScript("OnMouseUp", nil)
            
            reminderButton:Release()
        end

        reminderButtons = {}
    end

    function timeline:PositionReminderButtons()
        -- Should only happen when a reminder button is added, or has its reminder data changed
        table.sort(
            reminderButtons,
            function(lineA, lineB)
                if lineA.time ~= lineB.time then
                    return lineA.time < lineB.time
                elseif lineA.MRT ~= lineB.MRT then
                    return lineB.MRT
                else
                    return tostring(lineA.id) < tostring(lineB.id)
                end
            end
        )
    
        -- Position reminders on the timeline
        local lanesMax = {} -- Farthest right pixel occupied per lane
        
        for _, reminderButton in ipairs(reminderButtons) do
            -- Reminders that are being dragged shouldn't be positioned this way, since they are being positioned at the cursor
            -- PositionReminderButtons is called when the user stops dragging a reminder button, so it then is positioned correctly
            if not reminderButton.dragging then
                local pixelOffset = timeline:TimeToPosition(reminderButton.time)
                local iconMin = pixelOffset - (REMINDER_BUTTON_SIZE / 2)
                local iconMax = pixelOffset + (REMINDER_BUTTON_SIZE / 2) + 1
                local lane = 1

                -- Find the lowest lane that this reminder icon fits into
                for i, laneMax in ipairs(lanesMax) do
                    if laneMax < iconMin then
                        break
                    else
                        lane = i + 1
                    end
                end
    
                lanesMax[lane] = iconMax

                reminderButton.lane = lane -- Cache this so we can reference it when dragging the reminder
    
                reminderButton.line:SetPoint("TOP", timeline, "TOPLEFT", pixelOffset, 0)
                reminderButton.icon:SetPoint("TOP", timeline, "BOTTOMLEFT", pixelOffset, -REMINDER_BUTTON_MARGIN - (lane - 1) * (REMINDER_BUTTON_SIZE + REMINDER_BUTTON_LANE_SPACING))
            end
        end
    end
    
    -- Timeline data
    function timeline:SetTimelineData(data)
        timelineData = data

        BuildTracks()
        BuildIntervalLines()
        BuildPhaseLines()
        UpdateTrackVisibility()
        UpdateWidth()

        timeline:UpdateHeight()

        -- View height always includes all tracks, visible or not
        local trackCount = #tracks

        view:SetHeight(trackCount * TRACK_HEIGHT + (trackCount - 1) * TRACK_SPACING)
    end

    function timeline:SetDensity(density)
        if density == timelineDensity then return end

        timelineDensity = density

        for _, track in ipairs(tracks) do
            track:SetDensity(density)
            track:Rebuild()
        end

        UpdateWidth()
        BuildIntervalLines()
        BuildPhaseLines()

        timeline:PositionDeathLine()
        timeline:PositionReminderButtons()
    end

    -- Scripts
    timeline:SetScript(
        "OnDoubleClick",
        function(_, button)
            if button == "LeftButton" then
                local timeAtCursor = timeline:GetTimeAtCursor()
                local phaseNumber, phaseStartTime = timeline:GetPhaseAtTime(timeAtCursor)
                local relativeTime = timeAtCursor - phaseStartTime -- Time relative to phase start time

                relativeTime = LRP:Round(relativeTime, 1) -- Round to single decimal

                LRP:CreateReminderFromTimeline(phaseNumber, relativeTime)
            end
        end
    )

    timeline:SetScript(
        "OnEnter",
        function()
            PositionCursorLine()
            ShowCursorLine()
        end
    )

    timeline:SetScript(
        "OnLeave",
        function()
            HideCursorLine()
        end
    )

    timeline:SetScript(
        "OnUpdate",
        function()
            -- If we've moved the mouse far enough after clicking (and holding) the left mouse button on a reminder button, start dragging it
            if startedDraggingReminderButton then
                local cursorX = GetScaledCursorPosition()
                local distance = math.abs(startDragX - cursorX)
                
                if distance > DRAG_PIXEL_THRESHOLD then
                    if IsAltKeyDown() then
                        DuplicateReminderButtonForDrag()
                    end

                    StartDragging()
                end
            end

            if draggingReminderButton then
                DragUpdate()
            end

            if timeline:IsMouseOver() then
                local timelineTime = timeline:GetTimeAtCursor()

                cursorTime.text:SetText(SecondsToClock(timelineTime))

                PositionCursorLine()
            end
        end
    )

    timeline:RegisterEvent("GLOBAL_MOUSE_DOWN")
    timeline:RegisterEvent("GLOBAL_MOUSE_UP")
    timeline:SetScript(
        "OnEvent",
        function(_, event, button)
            if event == "GLOBAL_MOUSE_DOWN" and button == "RightButton" then
                StopDragging(false)
            elseif event == "GLOBAL_MOUSE_UP" and button == "LeftButton" then
                StopDragging(true)
            end
        end
    )

    return timeline
end
