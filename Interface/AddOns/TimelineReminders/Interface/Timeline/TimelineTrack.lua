local _, LRP = ...

local TRACK_HIGHLIGHT_COLOR = {0.8, 0.8, 1.0, 0.12}

local timelineTrackPool = {}

local function AcquireTimelineTrack()
    local index, timelineTrack = next(timelineTrackPool)

    if not timelineTrack then return end

    timelineTrackPool[index] = nil

    timelineTrack:Show()

    return timelineTrack
end

function LRP:CreateTimelineTrack(parent)
    local timelineUnit -- Number of seconds that each pixel spans
    local value, color, entries, title
    local trackEntryPool = {}

    local timelineTrack = AcquireTimelineTrack()

    if timelineTrack then return timelineTrack end

    timelineTrack = CreateFrame("Frame", nil, parent)

    -- Highlight
    local trackHighlight = timelineTrack:CreateTexture(nil, "BACKGROUND")

    trackHighlight:SetAllPoints()
    trackHighlight:SetColorTexture(unpack(TRACK_HIGHLIGHT_COLOR))
    trackHighlight:SetSnapToPixelGrid(false)
    trackHighlight:SetTexelSnappingBias(0)
    trackHighlight:Hide()

    local function AcquireTrackEntry(index)
        local trackEntry = trackEntryPool[index]

        if not trackEntry then
            trackEntry = CreateFrame("Frame", nil, timelineTrack)

            trackEntry.tex = trackEntry:CreateTexture(nil, "BACKGROUND")
            trackEntry.tex:SetAllPoints(trackEntry)

            trackEntry.tex:SetSnapToPixelGrid(false)
            trackEntry.tex:SetTexelSnappingBias(0)

            trackEntryPool[index] = trackEntry
        end

        trackEntry:Show()

        return trackEntry
    end

    function timelineTrack:Rebuild()
        for _, trackEntry in pairs(trackEntryPool) do
            trackEntry:Hide()
        end
    
        local poolIndex = 0
        local r, g, b = unpack(color)

        for _, entry in ipairs(entries) do
            poolIndex = poolIndex + 1

            local trackEntry = AcquireTrackEntry(poolIndex)

            local start, duration = unpack(entry)
            
            local width = duration * timelineUnit -- Width of the entry in pixels
            local offsetX = start * timelineUnit -- Number of pixels from start of the timeline that this entry should show

            trackEntry:SetWidth(width)
            trackEntry:SetPoint("TOPLEFT", timelineTrack, "TOPLEFT", offsetX, 0)
            trackEntry:SetPoint("BOTTOMLEFT", timelineTrack, "BOTTOMLEFT", offsetX, 0)

            trackEntry.tex:SetColorTexture(r, g, b, 1.0)
        end
    end

    function timelineTrack:SetEvent(event)
        value = event.value
        color = event.color
        entries = event.entries

        local spellInfo = LRP.GetSpellInfo(value)

        title = event.nameOverride or spellInfo and spellInfo.name or "Unknown spell"
    end

    function timelineTrack:SetDensity(density)
        timelineUnit = 1.0 / density
    end

    function timelineTrack:GetValue()
        return value
    end

    function timelineTrack:GetTitle()
        return title
    end

    function timelineTrack:Release()
        timelineTrack:Hide()

        table.insert(timelineTrackPool, timelineTrack)
    end

    function timelineTrack:ShowHighlight()
        trackHighlight:Show()
    end

    function timelineTrack:HideHighlight()
        trackHighlight:Hide()
    end

    return timelineTrack
end