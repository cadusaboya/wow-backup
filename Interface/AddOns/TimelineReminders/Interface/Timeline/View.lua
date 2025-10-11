local _, LRP = ...

local SPACING = 2

local CLIP_FRAME_HEIGHT = 2000

local LEFT_RIGHT_TIME_HEIGHT = 24
local LEFT_RIGHT_TIME_WIDTH = 50
local LEFT_RIGHT_TIME_FONT_OBJECT = LiquidFont16

local BACKGROUND_COLOR = {0.0, 0.0, 0.0, 0.5}

local ZOOM_SPEED = 0.02

local DENSITY_MIN = 0.05
local DENSITY_MAX = 4

local function CreateLeftRightTime(parent)
    local timeFrame = CreateFrame("Frame", nil, parent)

    timeFrame:SetSize(LEFT_RIGHT_TIME_WIDTH, LEFT_RIGHT_TIME_HEIGHT)
    
    -- Background texture
    local background = timeFrame:CreateTexture(nil, "BACKGROUND")

    background:SetAllPoints(timeFrame)
    background:SetColorTexture(unpack(BACKGROUND_COLOR))
    background:SetSnapToPixelGrid(false)
    background:SetTexelSnappingBias(0)

    -- Text
    local text = timeFrame:CreateFontString()

    text:SetFontObject(LEFT_RIGHT_TIME_FONT_OBJECT)
    text:SetPoint("CENTER", timeFrame, "CENTER", 0, -1)

    function timeFrame:SetTime(newTime)
        text:SetText(SecondsToClock(newTime))
    end

    return timeFrame
end

function LRP:CreateView(parent)
    local dragging
    local viewTime = 0
    local viewWidth = 0

    -- View
    local view = CreateFrame("Button", nil, parent)

    -- Left/right time
    local leftTime = CreateLeftRightTime(view)

    leftTime:SetPoint("BOTTOMLEFT", view, "TOPLEFT", 0, SPACING)
    leftTime:SetTime(0)

    local rightTime = CreateLeftRightTime(view)

    rightTime:SetPoint("BOTTOMRIGHT", view, "TOPRIGHT", 0, SPACING)
    rightTime:SetTime(0)

    -- Timeline clip frame
    view.timelineClipFrame = CreateFrame("Frame", nil, view)

    view.timelineClipFrame:SetHeight(CLIP_FRAME_HEIGHT)
    view.timelineClipFrame:SetPoint("TOPLEFT", view, "TOPLEFT")
    view.timelineClipFrame:SetPoint("TOPRIGHT", view, "TOPRIGHT")    
    view.timelineClipFrame:SetClipsChildren(true)

    -- Phase line title clip frame
    -- Simply extending timelineClipFrame upwards would allow phase line titles to overlap with left/right time frames
    -- Use a separate clip frame for these that is positioned between the left/right time frames
    view.phaseLineTitleClipFrame = CreateFrame("Frame", nil, view)

    view.phaseLineTitleClipFrame:SetHeight(LEFT_RIGHT_TIME_HEIGHT + SPACING)
    view.phaseLineTitleClipFrame:SetPoint("TOPLEFT", leftTime, "TOPRIGHT", SPACING, 0)
    view.phaseLineTitleClipFrame:SetPoint("TOPRIGHT", rightTime, "TOPLEFT", -SPACING, 0)    
    view.phaseLineTitleClipFrame:SetClipsChildren(true)

    -- Timeline
    local timeline = LRP:CreateTimeline(view)

    timeline:SetPoint("TOPLEFT", view.timelineClipFrame, "TOPLEFT")
    timeline:SetPropagateMouseClicks(true)
    timeline:SetPropagateMouseMotion(true)

    view.timeline = timeline

    -- Background
    -- The reason that the background belongs to the view, rather than the timeline, is because the timeline background
    -- would be clipped by the view. This results in it not being properly aligned with the pixel grid.
    view.tex = view:CreateTexture(nil, "BACKGROUND")
    view.tex:SetPoint("TOPLEFT", view, "TOPLEFT")
    view.tex:SetPoint("TOPRIGHT", view, "TOPRIGHT")
    view.tex:SetPoint("BOTTOM", timeline, "BOTTOM")
    view.tex:SetColorTexture(unpack(BACKGROUND_COLOR))
    view.tex:SetSnapToPixelGrid(false)
    view.tex:SetTexelSnappingBias(0)

    local function TimelineIsMouseover()
        return view:IsMouseOver() and timeline:IsMouseOver()
    end

    local function UpdateLeftRightTime()
        leftTime:SetTime(viewTime)
        rightTime:SetTime(viewTime + viewWidth * timeline:GetDensity())
    end

    function view:GetViewTime()
        return viewTime, viewTime + viewWidth * timeline:GetDensity()
    end

    function view:SetViewTime(timelineTime)
        local span = timeline:GetSpan()
        local width = timeline:GetTimelineWidth()

        timelineTime = math.max(timelineTime, 0)
        timelineTime = math.min(span - (viewWidth / width) * span, timelineTime)

        viewTime = timelineTime

        local offset = -timeline:TimeToPosition(timelineTime)

        timeline:SetPoint("TOPLEFT", view.timelineClipFrame, "TOPLEFT", offset, 0)

        UpdateLeftRightTime()
    end

    function view:AddViewTime(delta)
        view:SetViewTime(viewTime + delta)
    end

    function view:ZoomTimeline(delta)
        if viewWidth == 0 then return end -- Can happen if we try to zoom before OnSizeChanged ever fired

        -- The time below the cursor should remain "stationary" when zooming
        -- Save the X position of the mouse relative to timeline start, and the time at that position
        local mouseoverTime = timeline:GetTimeAtCursor()
        local timelineDensity = timeline:GetDensity()
        local timelineSpan = timeline:GetSpan()

        -- We use this later in SetViewTime() to accomplish the above
        local zoomX = (mouseoverTime - viewTime) / timelineDensity
        local zoomTime = mouseoverTime

        timelineDensity = timelineDensity - delta * ZOOM_SPEED
        timelineDensity = math.max(DENSITY_MIN, timelineDensity)
        timelineDensity = math.min(DENSITY_MAX, timelineDensity) -- Constrain the minimum/maximum zoom level
        timelineDensity = math.min(timelineSpan / viewWidth, timelineDensity) -- Make sure we don't zoom out to a point where the timeline is smaller than the view

        timeline:SetDensity(timelineDensity)

        view:SetViewTime(zoomTime - zoomX * timelineDensity)
    end

    -- Scripts
    view:SetScript(
        "OnSizeChanged",
        function(_, width)
            viewWidth = width

            local timelineSpan = timeline:GetSpan()
            local timelineDensity = timeline:GetDensity()

            -- Make sure the view doesn't grow beyond the end of the timeline
            -- If this happens, increase the view time (i.e. move the timeline right)
            local maxViewTime = math.max(timelineSpan - width * timelineDensity, 0)

            if viewTime > maxViewTime then
                view:SetViewTime(viewTime)
            end

            -- Make sure the view doesn't become larger than the timeline. If it does, lower the density.
            local timelineWidth = timeline:GetTimelineWidth()

            if timelineWidth < viewWidth then
                local newDensity = timelineSpan / viewWidth

                timeline:SetDensity(newDensity)
            end

            UpdateLeftRightTime()
        end
    )

    view:SetScript(
        "OnMouseDown",
        function(_, button)
            if button == "RightButton" then
                if TimelineIsMouseover() then
                    dragging = true
                end
            end
        end
    )

    view:SetScript(
        "OnMouseUp",
        function(_, button)
            if button == "RightButton" then
                dragging = false
            end
        end
    )

    view:SetScript(
        "OnUpdate",
        function()
            if dragging then
                local deltaX = GetScaledCursorDelta()

                if deltaX ~= 0 then
                    local difference = -deltaX * timeline:GetDensity()

                    view:AddViewTime(difference)
                end
            end
        end
    )

    view:SetScript(
        "OnMouseWheel",
        function(_, delta)
            view:ZoomTimeline(delta)
        end
    )

    return view
end