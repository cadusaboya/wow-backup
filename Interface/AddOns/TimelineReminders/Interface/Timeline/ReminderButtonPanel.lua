local _, LRP = ...

local MAX_BUTTONS = 8 -- Maximum number of reminder button icons to show at once

local LABEL_FONT = LiquidFont15
local LABEL_HEIGHT = 15

local ICON_SIZE = 24
local ICON_SPACING = 4

-- These are used for reminder buttons that cannot be displayed on the timeline
-- Such as when they reference an unknown event, or when they would exceed the length of the timeline
-- The panel takes care of positioning the reminder buttons that belong to it
function LRP:CreateReminderButtonPanel(parent, title, tooltip)
    local reminderButtons = {}

    -- Panel
    local panel = CreateFrame("Frame", nil, parent)

    panel:SetSize(
        MAX_BUTTONS * ICON_SIZE + (MAX_BUTTONS - 1) * ICON_SPACING,
        LABEL_HEIGHT + ICON_SIZE + ICON_SPACING
    )

    -- Panel label
    local label = panel:CreateFontString()

    label:SetFontObject(LABEL_FONT)
    label:SetPoint("TOPLEFT", panel, "TOPLEFT")

    LRP.LiquidUI:AddTooltip(label, tooltip)

    function panel:AddReminderButton(reminderButton)
        table.insert(reminderButtons, reminderButton)

        reminderButton.line:SetParent(panel)
        reminderButton.icon:SetParent(panel)
        
        reminderButton.line:Hide()
    end

    function panel:RemoveReminderButton(reminderID)
        for index, reminderButton in ipairs(reminderButtons) do
            if reminderButton.id == reminderID then
                reminderButton:Release()

                table.remove(reminderButtons, index)
            end
        end
    end

    function panel:RemoveAllReminderButtons()
        for _, reminderButton in ipairs(reminderButtons) do
            reminderButton:Release()
        end

        reminderButtons = {}
    end

    function panel:PositionReminderButtons()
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
        
        local buttonCount = #reminderButtons

        -- Update label
        if buttonCount > MAX_BUTTONS then
            label:SetFormattedText("|cFFFFCC00%s (%d)|r", title, buttonCount)
        else
            label:SetFormattedText("|cFFFFCC00%s|r", title)
        end

        -- Update button positions
        for i, reminderButton in ipairs(reminderButtons) do
            if i <= MAX_BUTTONS then
                reminderButton.icon:Show()

                reminderButton.icon:SetPoint("TOPLEFT", label, "BOTTOMLEFT", (i - 1) * (ICON_SIZE + ICON_SPACING), -ICON_SPACING)
            else
                reminderButton.icon:Hide()
            end
        end

        -- Update panel visibility
        local isShown = panel:IsShown()
        local shouldShow = buttonCount > 0

        panel:SetShown(shouldShow)

        if isShown ~= shouldShow then
            LRP.handlers.OnToggleReminderButtonPanel()
        end
    end

    return panel
end