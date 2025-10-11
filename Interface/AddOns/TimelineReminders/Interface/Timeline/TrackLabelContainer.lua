local _, LRP = ...

local TRACK_HEIGHT = 24
local TRACK_SPACING = 2

function LRP:CreateTrackLabelContainer(parent)
    local trackLabels = {}

    local trackLabelContainer = CreateFrame("Frame", nil, parent)

    local function ReleaseAllTrackLabels()
        for _, trackLabel in ipairs(trackLabels) do
            trackLabel:Release()
        end

        trackLabels = {}
    end

    local function PositionTrackLabels()
        table.sort(
            trackLabels,
            function(labelA, labelB)
                local activeA = labelA:IsActive()
                local activeB = labelB:IsActive()

                local indexA = labelA.index
                local indexB = labelB.index

                if activeA ~= activeB then
                    return activeA
                else
                    return indexA < indexB
                end
            end
        )

        local height = TRACK_HEIGHT + TRACK_SPACING

        for i, trackLabel in ipairs(trackLabels) do
            trackLabel:SetPoint("TOPLEFT", trackLabelContainer, "TOPLEFT", 0, -(i - 1) * height)
            trackLabel:SetPoint("TOPRIGHT", trackLabelContainer, "TOPRIGHT", 0, -(i - 1) * height)
        end
    end

    function trackLabelContainer:Rebuild(timeline)
        ReleaseAllTrackLabels()

        local tracks = timeline:GetTracks()
        local encounterID = timeline:GetEncounterID()
        local trackVisibility = LiquidRemindersSaved.settings.timeline.trackVisibility[encounterID]
        local maxWidth = 0

        for index, track in ipairs(tracks) do
            local value = track:GetValue()
            local trackLabel = LRP:CreateTrackLabel(trackLabelContainer, track)

            -- Labels are sorted based on their index in timeline data
            trackLabel.index = index

            -- Keep track of width
            -- We resize the container according to the maximum label width later
            local width = trackLabel:GetMinimumWidth()

            maxWidth = math.max(maxWidth, width)

            -- Saturate/desaturate the label based on whether the corresponding track is visible
            local active = trackVisibility[value]

            trackLabel:SetActive(active)
            trackLabel.checkButton:SetChecked(active)

            trackLabel.checkButton.OnValueChanged = function(checked)
                trackLabel:SetActive(checked)
                
                trackVisibility[value] = checked

                PositionTrackLabels()

                timeline:SetTrackShown(value, checked)
                timeline:UpdateHeight()
            end

            table.insert(trackLabels, trackLabel)
        end

        trackLabelContainer:SetWidth(maxWidth)
        trackLabelContainer:SetHeight(#trackLabels * TRACK_HEIGHT + (#trackLabels - 1) * TRACK_SPACING)

        PositionTrackLabels()
    end

    return trackLabelContainer
end