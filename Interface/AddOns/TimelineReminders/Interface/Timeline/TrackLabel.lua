local _, LRP = ...

local TRACK_HEIGHT = 24
local TRACK_SPACING = 2

local TITLE_MIN_WIDTH = 128 -- Encounter/profile dropdowns are sized according to this, and we don't want them to be too small

local TITLE_FONT_OBJECT = LiquidFont16
local TITLE_MARGIN = 6

local ACTIVE_TITLE_COLOR = {1.0, 1.0, 1.0}
local INACTIVE_TITLE_COLOR = {133/255, 133/255, 133/255}

local BACKGROUND_COLOR = {0.0, 0.0, 0.0, 0.5}

local trackLabelPool = {}

local function AcquireTrackLabel()
    local index, trackLabel = next(trackLabelPool)

    if not trackLabel then return end

    trackLabelPool[index] = nil

    return trackLabel
end

function LRP:CreateTrackLabel(parent, track)
    local spellID = track:GetValue()
    local spellName = track:GetTitle()

    local active = true

    local trackLabel = AcquireTrackLabel()

    if not trackLabel then
        trackLabel = CreateFrame("Frame", nil, parent)

        trackLabel:SetHeight(TRACK_HEIGHT)

        -- Check button
        trackLabel.checkButton = LRP:CreateCheckButton(trackLabel, "", function() end)

        trackLabel.checkButton:SetPoint("LEFT", trackLabel, "LEFT", TRACK_SPACING, 0)
        trackLabel.checkButton:SetBackgroundColor(0, 0, 0, 0)

        -- Icon
        trackLabel.icon = LRP:CreateSpellIcon(trackLabel)

        trackLabel.icon:SetPoint("RIGHT", trackLabel, "RIGHT")
        trackLabel.icon:SetSize(TRACK_HEIGHT, TRACK_HEIGHT)

        -- Title frame
        trackLabel.titleFrame = CreateFrame("Frame", nil, trackLabel)

        trackLabel.titleFrame:SetPoint("LEFT", trackLabel.checkButton, "RIGHT", TRACK_SPACING, 0)
        trackLabel.titleFrame:SetPoint("RIGHT", trackLabel.icon, "LEFT", -TRACK_SPACING, 0)
        trackLabel.titleFrame:SetHeight(TRACK_HEIGHT)

        trackLabel.titleFrame:SetScript("OnEnter", function() trackLabel.track:ShowHighlight() end)
        trackLabel.titleFrame:SetScript("OnLeave", function() trackLabel.track:HideHighlight() end)

        -- Title
        trackLabel.title = trackLabel.titleFrame:CreateFontString()

        trackLabel.title:SetFontObject(TITLE_FONT_OBJECT)
        trackLabel.title:SetPoint("RIGHT", trackLabel.titleFrame, "RIGHT", -TITLE_MARGIN, 0)

        -- Background
        trackLabel.background = trackLabel:CreateTexture(nil, "BACKGROUND")

        trackLabel.background:SetColorTexture(unpack(BACKGROUND_COLOR))
        trackLabel.background:SetPoint("TOPLEFT", trackLabel, "TOPLEFT")
        trackLabel.background:SetPoint("BOTTOMRIGHT", trackLabel.titleFrame, "BOTTOMRIGHT")
        trackLabel.background:SetSnapToPixelGrid(false)
        trackLabel.background:SetTexelSnappingBias(0)

        function trackLabel:Activate()
            active = true

            trackLabel.title:SetTextColor(unpack(ACTIVE_TITLE_COLOR))

            trackLabel.icon.tex:SetDesaturated(false)
        end

        function trackLabel:Deactivate()
            active = false

            trackLabel.title:SetTextColor(unpack(INACTIVE_TITLE_COLOR))

            trackLabel.icon.tex:SetDesaturated(true)
        end

        function trackLabel:SetActive(isActive)
            if isActive then
                trackLabel:Activate()
            else
                trackLabel:Deactivate()
            end
        end

        function trackLabel:IsActive()
            return active
        end

        -- Returns the minimum width this label should have to be displayed properly
        -- Used because track labels are resized according to the largest one
        -- The 1.07 is because GetUnboundedStringWidth "underestimates" the width a little when called in the same frame as SetText()
        function trackLabel:GetMinimumWidth()
            return TRACK_SPACING
                + trackLabel.checkButton:GetWidth()
                + TITLE_MARGIN
                + math.max(trackLabel.title:GetUnboundedStringWidth() * 1.07, TITLE_MIN_WIDTH)
                + TITLE_MARGIN
                + TRACK_SPACING
                + trackLabel.icon:GetWidth()
        end

        function trackLabel:Release()
            trackLabel:Hide()

            table.insert(trackLabelPool, trackLabel)
        end
    end

    trackLabel.track = track
    trackLabel.checkButton.OnValueChanged = function() end
    trackLabel.checkButton:SetChecked(true)
    trackLabel.icon:SetSpellID(spellID)
    trackLabel.title:SetTextToFit(spellName)
    trackLabel:Show()

    return trackLabel
end