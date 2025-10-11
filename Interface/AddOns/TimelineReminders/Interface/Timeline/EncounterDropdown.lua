local _, LRP = ...

local WARNING_ICON_ATLAS = "services-icon-warning"
local WARNING_ICON_SIZE = 20

function LRP:CreateEncounterDropdown(parent)
    local encounterDropdown
    local warningIcon = CreateFrame("Button", nil, parent)

    encounterDropdown = LRP:CreateDropdown(
        parent,
        "",
        LRP.timelineDataInfoTable,
        function(instanceType, instance, encounter, difficulty)
            if not encounterDropdown then return end

            -- Slightly hacky implementation: the "difficulty" value for raids is actually in the format <difficulty icon><encounter icon><encounter name>
            -- This is used to set the dropdown text after selecting it, since by default it would just become "<heroic icon> Heroic" (or similar for mythic)
            local dropdownText = difficulty

            difficulty = difficulty and (difficulty:match("Mythic") or difficulty:match("DungeonSkull")) and 2 or 1

            -- Dungeons are mythic-only
            if instanceType == 2 then
                difficulty = 2
            end

            LiquidRemindersSaved.settings.timeline.selectedInstanceType = instanceType
            LiquidRemindersSaved.settings.timeline.selectedInstance = instance
            LiquidRemindersSaved.settings.timeline.selectedEncounter = encounter
            LiquidRemindersSaved.settings.timeline.selectedDifficulty = difficulty

            if encounterDropdown and dropdownText then
                encounterDropdown:OverrideText(dropdownText)
            end

            LRP.handlers:OnEncounterChanged()

            -- Toggle warning icon
            local timelineInfo = LRP:GetCurrentTimelineInfo()
            local warning = timelineInfo.warning

            if warning then
                warningIcon:Show()

                LRP.LiquidUI:AddTooltip(warningIcon, warning)
            else
                warningIcon:Hide()
            end
        end
    )

    warningIcon:SetSize(WARNING_ICON_SIZE, WARNING_ICON_SIZE)
    warningIcon:SetNormalAtlas(WARNING_ICON_ATLAS)
    warningIcon:SetHighlightAtlas(WARNING_ICON_ATLAS, "ADD")
    warningIcon:SetPoint("BOTTOMRIGHT", encounterDropdown, "TOPRIGHT")

    return encounterDropdown
end