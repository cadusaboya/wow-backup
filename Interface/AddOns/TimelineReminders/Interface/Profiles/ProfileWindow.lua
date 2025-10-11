local _, LRP = ...

local windowWidth, windowHeight = 220, 96
local window, confirmButton, cancelButton, nameEditBox, colorPicker, frameCover
local color = CreateColor(1, 1, 1)

-- Information about the currently viewed profile
local isNewProfile -- Whether the user is creating a new profile (if false, they are changing settings for an existing profile)
local isActiveProfile -- Whether the currently viewed profile is the active profile
local viewedProfileNameNoColor -- The name of the profile that is being renamed, without color (if any)
local viewedProfile -- The profile table that is being viewed
local optionsFrame -- Currently viewed profile's options frame (belonging to the timelineData it references)
local optionsSnapshot -- Copy of the profile's options. Only written to the actual options on accept pressed.

function LRP:EmptyProfile()
    return {
        reminders = {},
        options = {}
    }
end

local function HideProfileWindow()
    frameCover:Hide()
    window:Hide()
    
    if optionsFrame then
        optionsFrame:Hide()
    end

    isNewProfile = nil
    isActiveProfile = nil
    viewedProfileNameNoColor = nil
    viewedProfile = nil
    optionsFrame = nil
    optionsSnapshot = nil
end

-- Returns whether the name entered in the edit box is valid
-- Using a slightly hacky method: if the name is not valid, the edit box has a tooltip indicating why
local function IsValidNameEntered()
    return not (nameEditBox.tooltipText and nameEditBox.tooltipText ~= "")
end

-- Called when an option is changed in the profile window
-- This changes the options in the snapshot table of the current options
-- Only when accept/decline is pressed is the actual options table updated (and the timeline potentially rebuilt)
function LRP:UpdateProfileOption(key, value)
    optionsSnapshot[key] = value
end

-- Takes an options table, and applies those options to the widgets shown in the current optionsFrame
-- When creating a new profile, this should be called using the timeline's default options
-- When updating an existing profile, this should be called using the profile's current options
local function ApplyOptionsToOptionsFrame(options)
    for key, value in pairs(options) do
        optionsFrame[key]:SetValue(value)
    end
end

-- Compares the optionsSnapshot to the current options for the viewed profile
-- Returns whether they are different (true) or the same (false)
local function OptionsChanged()
    if optionsSnapshot and not viewedProfile.options then return true end -- New profile

    return not tCompare(optionsSnapshot, viewedProfile.options, 4)
end

-- Called when accept button is pressed after the user changed encounter options
-- Should not be called if encounter options weren't changed, since that would cause an unnecessary rebuild
local function ApplyOptionsToProfile()
    viewedProfile.options = optionsSnapshot

    LRP.handlers.OnProfileOptionsChanged(isActiveProfile)
end

local function RenameReminderProfile(oldProfileName, newProfileName)
    if oldProfileName == newProfileName then return end

    local timelineInfo = LRP:GetCurrentTimelineInfo()
    local encounterID = timelineInfo.encounterID
    local difficulty = timelineInfo.difficulty

    if LiquidRemindersSaved.reminders[encounterID][difficulty][oldProfileName] and not LiquidRemindersSaved.reminders[encounterID][difficulty][newProfileName] then
        LiquidRemindersSaved.reminders[encounterID][difficulty][newProfileName] = LiquidRemindersSaved.reminders[encounterID][difficulty][oldProfileName]
        LiquidRemindersSaved.reminders[encounterID][difficulty][oldProfileName] = nil
    end

    -- If the currently active profile was renamed, set the new profile name as selected
    if isActiveProfile then
        LiquidRemindersSaved.settings.timeline.selectedProfiles[encounterID][difficulty] = newProfileName
    end

    LRP.handlers.OnProfileRenamed(isActiveProfile)
end

-- Adds a profile to the current encounter/difficulty and switches to it
-- This function does not check if the profile name is valid, or if it already exists
local function AddReminderProfile(profileName)
    local timelineInfo = LRP:GetCurrentTimelineInfo()
    local encounterID = timelineInfo.encounterID
    local difficulty = timelineInfo.difficulty
    
    local profile = LRP:EmptyProfile()

    LiquidRemindersSaved.reminders[encounterID][difficulty][profileName] = profile

    LiquidRemindersSaved.settings.timeline.selectedProfiles[encounterID][difficulty] = profileName -- Select the profile

    if optionsFrame then
        viewedProfile = profile -- Necessary for ApplyOptionsToProfile()

        ApplyOptionsToProfile()
    end

    LRP.handlers.OnProfileAdded()
end

-- If viewedProfileName is passed, then the window was opened to rename a profile
-- If it's not passed, then the window was opened to create a new profile
function LRP:ShowProfileWindow(parent, viewedProfileName)
    -- Close reminder config/import/export window
    LRP.reminderConfig:Hide()
    LRP.importExportWindow:Hide()

    -- Populate info about the profile we are viewing in the window
    local timelineInfo = LRP:GetCurrentTimelineInfo()
    local timelineData = timelineInfo.timelineData

    isNewProfile = not viewedProfileName
    isActiveProfile = viewedProfileName and timelineInfo.profileName == viewedProfileName

    viewedProfile = viewedProfileName and LiquidRemindersSaved.reminders[timelineInfo.encounterID][timelineInfo.difficulty][viewedProfileName]
    viewedProfileNameNoColor = viewedProfileName and viewedProfileName:match("^|c%x%x%x%x%x%x%x%x(.+)|r$") or viewedProfileName
    optionsSnapshot = viewedProfile and CopyTable(viewedProfile.options) or timelineData.defaultOptions and CopyTable(timelineData.defaultOptions)

    optionsFrame = timelineData.optionsFrame

    if optionsFrame then
        ApplyOptionsToOptionsFrame(isNewProfile and timelineData.defaultOptions or optionsSnapshot)
    end

    frameCover:Show()
    frameCover:SetParent(parent)
    frameCover:SetAllPoints(parent)

    window:Show()
    window:SetParent(parent)
    window:ClearAllPoints()
    window:SetPoint("CENTER")

    -- If this encounter has an options panel, show it
    if optionsFrame then
        optionsFrame:SetParent(window)
        optionsFrame:ClearAllPoints()
        optionsFrame:SetPoint("BOTTOM", window, "BOTTOM", 0, 10 + confirmButton:GetHeight() + 8)
        optionsFrame:Show()

        window:SetHeight(windowHeight + optionsFrame:GetHeight())
    else
        window:SetHeight(windowHeight)
    end

    if isNewProfile then
        confirmButton:SetText("|cff00ff00Create|r")
        nameEditBox:SetText("")

        confirmButton:SetScript(
            "OnClick",
            function()
                -- If the name entered in the edit box is invalid, don't do anything
                if not IsValidNameEntered() then return end

                local newProfileName = nameEditBox:GetText()
                local hexColor = color:GenerateHexColor()
                
                AddReminderProfile(WrapTextInColorCode(newProfileName, hexColor))

                HideProfileWindow()
            end
        )

        colorPicker:SetColor(1, 1, 1, 1)
    else -- Editing existing profile
        confirmButton:SetText("|cff00ff00Accept|r")
        nameEditBox:SetText(viewedProfileNameNoColor)

        confirmButton:SetScript(
            "OnClick",
            function()
                -- If the name entered in the edit box is invalid, don't do anything
                if not IsValidNameEntered() then return end

                -- Rename profile (or apply a new color)
                local newProfileName = nameEditBox:GetText()
                local hexColor = color:GenerateHexColor()
                
                RenameReminderProfile(viewedProfileName, WrapTextInColorCode(newProfileName, hexColor))

                -- Apply the new options
                if optionsFrame and OptionsChanged() then
                    ApplyOptionsToProfile()
                end

                HideProfileWindow()
            end
        )

        -- Set the color picker to the profile name's color
        local oldColorHex = viewedProfileName:match("^|c(%x%x%x%x%x%x%x%x)") or "ffffffff"
        local oldColor = CreateColorFromHexString(oldColorHex)
        colorPicker:SetColor(oldColor:GetRGBA())
    end
end

function LRP:InitializeProfileWindow()
    -- Frame cover
    frameCover = CreateFrame("Frame")

    frameCover:SetFrameLevel(1000)
    frameCover:SetFixedFrameLevel(true)
    frameCover:Hide()

    frameCover.tex = frameCover:CreateTexture(nil, "OVERLAY", nil, 7)
    frameCover.tex:SetAllPoints()
    frameCover.tex:SetColorTexture(0, 0, 0, 0.5)
    frameCover.tex:SetSnapToPixelGrid(false)
    frameCover.tex:SetTexelSnappingBias(0)

    -- Window
    window = LRP:CreateWindow(nil)
    LRP.profileWindow = window

    window:SetFrameLevel(1001)
    window:SetFixedFrameLevel(true)
    window:SetWidth(windowWidth)
    window:Hide()

    -- Confirm button
    confirmButton = LRP:CreateButton(window, "|cff00ff00Create|r", function() end)
    confirmButton:SetPoint("BOTTOMRIGHT", window, "BOTTOM", -4, 10)
    confirmButton:SetWidth(54)
    confirmButton:SetFixedWidth(true)

    -- Cancel button
    cancelButton = LRP:CreateButton(window, "|cffff0000Cancel|r", function() HideProfileWindow() end)
    cancelButton:SetPoint("BOTTOMLEFT", window, "BOTTOM", 4, 10)
    cancelButton:SetWidth(54)
    cancelButton:SetFixedWidth(true)

    -- Name edit box
    nameEditBox = LRP:CreateEditBox(
        window,
        "Profile name",
        function(text)
            if text == "" then
                nameEditBox:ShowHighlight(1, 0, 0)

                LRP.LiquidUI:AddTooltip(nameEditBox, "|cffff0000Profile name cannot be empty.|r")
                LRP.LiquidUI:RefreshTooltip()

                return
            end

            local timelineInfo = LRP:GetCurrentTimelineInfo()
            local encounterID = timelineInfo.encounterID
            local difficulty = timelineInfo.difficulty
            local profileNames = LiquidRemindersSaved.reminders[encounterID][difficulty]

            for profileName in pairs(profileNames) do
                local profileNameNoColor = profileName:match("^|c%x%x%x%x%x%x%x%x(.+)|r$")

                -- If we are renaming a profile, it's allowed to be the same name as it used to have, just not the same as another existing profile
                -- This makes sense because the user should have the option to just recolor it, and keep the same name
                if text ~= viewedProfileNameNoColor and (text == profileName or text == profileNameNoColor) then
                    nameEditBox:ShowHighlight(1, 0, 0)

                    LRP.LiquidUI:AddTooltip(nameEditBox, "|cffff0000A profile with that name already exists.|r")
                    LRP.LiquidUI:RefreshTooltip()

                    return
                end
            end

            nameEditBox:HideHighlight()

            LRP.LiquidUI:AddTooltip(nameEditBox) -- Input is valid, don't show a tooltip
            LRP.LiquidUI:RefreshTooltip()
        end
    )
    nameEditBox:SetPoint("TOPLEFT", window, "TOPLEFT", 8, -20)
    nameEditBox:SetSize(140, 24)
    nameEditBox:SetMaxLetters(20)

    -- Color picker
    colorPicker = LRP:CreateColorPicker(
        window,
        "Color",
        function(r, g, b)
            color:SetRGB(r, g, b)
        end
    )
    colorPicker:SetPoint("LEFT", nameEditBox, "RIGHT", 8, 0)
    colorPicker:SetSize(20, 20)
end

-- When the user clicks outside the confirm window, hide it
local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("GLOBAL_MOUSE_DOWN")
eventFrame:SetScript(
    "OnEvent",
    function()
        if window:IsShown() then
            local frame = GetMouseFoci()[1]

            for _ = 1, 10 do
                if not frame then break end
                if frame:IsForbidden() then break end
                if frame == window or frame == ColorPickerFrame then return end

                frame = select(2, frame:GetPoint(1))
            end

            HideProfileWindow()
        end
    end
)