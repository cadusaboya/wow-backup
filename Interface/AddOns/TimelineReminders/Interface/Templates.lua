local _, LRP = ...

local WINDOW_MIN_WIDTH = 200
local WINDOW_MAX_WIDTH = 600

local SPACING = 6
local ADD_BUTTON_HEIGHT = 27

local TEMPLATE_BUTTON_HEIGHT = 28
local TEMPLATE_BUTTON_SPACING = 2

local CLASS_SORT_ORDER = tInvert(CLASS_SORT_ORDER) -- Used for ordering dropdowns

local templateButtons = {}
local window, scrollFrame, addButton, helpText
local confirmWindowUpdate, confirmWindowDelete

local flashButton
local flashStartColor = {0.5, 0.5, 0.5}
local flashEndColor = {102/255, 230/255, 255/255}
local flashDuration = 1

local function ReleaseAllTemplateButtons()
    for _, templateButton in ipairs(templateButtons) do
        templateButton:Release()
    end

    templateButtons = {}
end

local function SortTemplateButtons()
    table.sort(
        templateButtons,
        function(buttonA, buttonB)
            local dataA = buttonA.data
            local dataB = buttonB.data

            local loadTypeA = dataA.load.type
            local loadTypeB = dataB.load.type

            local isAllReminderA = loadTypeA == "ALL"
            local isAllReminderB = loadTypeB == "ALL"

            if isAllReminderA ~= isAllReminderB then
                return isAllReminderA
            end

            local isClassReminderA = loadTypeA == "CLASS_SPEC"
            local isClassReminderB = loadTypeB == "CLASS_SPEC"

            if isClassReminderA ~= isClassReminderB then
                return isClassReminderB
            end

            -- Only compare classes/specs if both reminders are class/spec reminders
            -- We only check isClassReminderA, since if isClassReminderB is false (and A is true), we wouldn't be here
            if isClassReminderA then
                local classA = dataA.load.class
                local classB = dataB.load.class

                local classSortIndexA = CLASS_SORT_ORDER[classA]
                local classSortIndexB = CLASS_SORT_ORDER[classB]

                if classSortIndexA ~= classSortIndexB then
                    return classSortIndexA < classSortIndexB
                end

                local specA = dataA.load.spec
                local specB = dataB.load.spec

                local isClassWideA = classA == specA
                local isClassWideB = classB == specB

                if isClassWideA ~= isClassWideB then
                    return isClassWideA
                end

                if specA ~= specB then
                    return specA < specB
                end
            end

            local displayTypeA = dataA.display.type
            local displayTypeB = dataB.display.type

            if displayTypeA ~= displayTypeB then
                return displayTypeA == "TEXT"
            end

            local valueA = displayTypeA == "TEXT" and dataA.display.text or dataA.display.spellID
            local valueB = displayTypeB == "TEXT" and dataB.display.text or dataB.display.spellID

            return valueA < valueB
        end
    )
end

local function PositionTemplateButtons()
    for i, templateButton in ipairs(templateButtons) do
        local yOffset = -(i * TEMPLATE_BUTTON_SPACING + (i - 1) * TEMPLATE_BUTTON_HEIGHT)

        templateButton:SetPoint("TOPLEFT", scrollFrame.contentFrame, "TOPLEFT", TEMPLATE_BUTTON_SPACING, yOffset)
        templateButton:SetPoint("TOPRIGHT", scrollFrame.contentFrame, "TOPRIGHT", -TEMPLATE_BUTTON_SPACING, yOffset)
    end
end

function LRP:BuildTemplateButtons()
    if not scrollFrame then return end

    ReleaseAllTemplateButtons()

    local templates = LiquidRemindersSaved.templates
	local relevantOnly = LiquidRemindersSaved.settings.templates.showRelevantTemplatesOnly

    -- Add template buttons
    for _, reminderData in ipairs(templates) do
		if not relevantOnly or LRP:IsRelevantReminder(reminderData) then
			local templateButton = LRP:CreateTemplateButton(scrollFrame.contentFrame)

			templateButton:SetReminderData(reminderData)

			table.insert(templateButtons, templateButton)
		end
    end

    SortTemplateButtons()
    PositionTemplateButtons()

    scrollFrame.contentFrame:SetHeight(#templateButtons * TEMPLATE_BUTTON_HEIGHT + (#templateButtons + 1) * TEMPLATE_BUTTON_SPACING)

    helpText:SetShown(#templates == 0)

    scrollFrame:FullUpdate()
end

-- For a reminder, return the index/data of the template that matches its value (if any)
-- The value is either the text for text-type reminders, or the spell ID for spell-type reminders
-- The reason this is relevant, is because templates are unique in their values, so if a match if found
-- the new template should override the old one, instead of be added as new
function LRP:GetMatchingTemplate(reminderData)
    local templates = LiquidRemindersSaved.templates
    local reminderType = reminderData.display.type

    if reminderType == "TEXT" then
        local text = reminderData.display.text

        for i, template in ipairs(templates) do
            if template.display.type == "TEXT" and template.display.text == text then
                return i, template
            end
        end
    else
        local spellID = reminderData.display.spellID or 0

        for i, template in ipairs(templates) do
            if template.display.type == "SPELL" and template.display.spellID == spellID then
                return i, template
            end
        end
    end
end

-- Update the text shown on the "add template" button
-- Text should read "add template" if no template matching the current spell ID/text exists
-- Text should read "update template" if it does exist
function LRP:UpdateTemplateAddButton()
    if not addButton then return end

    local reminderData = LRP:GetReminderDataFromConfig()
    local templateExists = LRP:GetMatchingTemplate(reminderData)

    addButton:SetText(templateExists and "Update template" or "Add template")
end

local function UpdateTemplate(template, index)
    LiquidRemindersSaved.templates[index] = template

    LRP:BuildTemplateButtons()
    LRP:UpdateTemplateAddButton()

    LRP.handlers.OnDefaultSettingsUpdate()
end

local function AddTemplate()
    local template = CopyTable(LRP:GetReminderDataFromConfig())
    local matchingTemplateIndex = LRP:GetMatchingTemplate(template)

    -- Remove any data about what this reminder is relative to
    -- This information is not applied when clicking a template, so don't store it
    template.trigger.relativeTo = nil
    template.trigger.time = 0

    if matchingTemplateIndex then
        confirmWindowUpdate:SetOnConfirm(
            function()
                UpdateTemplate(template, matchingTemplateIndex)
            end
        )

        confirmWindowUpdate:Pop(LRP.reminderConfig)

        return
    else
        table.insert(LiquidRemindersSaved.templates, template)
    end

    LRP:BuildTemplateButtons()
    LRP:UpdateTemplateAddButton()

    LRP.handlers.OnDefaultSettingsUpdate()
end

function LRP:DeleteTemplate(templateButton)
    for i, template in ipairs(LiquidRemindersSaved.templates) do
        if template == templateButton.data then
            table.remove(LiquidRemindersSaved.templates, i)
        end
    end

    LRP:BuildTemplateButtons()
    LRP:UpdateTemplateAddButton()

    LRP.handlers.OnDefaultSettingsUpdate()
end

function LRP:ShowTemplateDeletePrompt(templateButton)
    confirmWindowDelete:SetOnConfirm(
        function()
            LRP:DeleteTemplate(templateButton)
        end
    )

    confirmWindowDelete:Pop(LRP.reminderConfig)
end

-- If the user has never opened the template interface before, flash the button for it
local function FlashButton()
    local p = (GetTime() / flashDuration) % 2

    if p > 1 then
        p = 2 - p
    end

    local color = {
        (1 - p) * flashStartColor[1] + p * flashEndColor[1],
        (1 - p) * flashStartColor[2] + p * flashEndColor[2],
        (1 - p) * flashStartColor[3] + p * flashEndColor[3],
    }

    flashButton.tex:SetVertexColor(unpack(color))
end

function LRP:InitializeTemplates()
    window = LRP:CreateWindow("Templates", false, false, true)

    window:SetParent(LRP.reminderConfig)
    window:SetPoint("TOPLEFT", LRP.reminderConfig, "TOPRIGHT", 4, 0)
    window:SetPoint("BOTTOMLEFT", LRP.reminderConfig, "BOTTOMRIGHT", 4, 0)
    window:SetWidth(WINDOW_MIN_WIDTH)
    window:Hide()

    -- Add templates button to reminder config window
    LRP.reminderConfig:AddButton(
        "Interface\\Addons\\TimelineReminders\\Media\\Textures\\Bookmark.png",
        "Templates",
        function()
            LiquidRemindersSaved.settings.templates.flashButton = false

            if flashButton then
                flashButton:SetScript("OnUpdate", nil)
            end

            window:SetShown(not window:IsShown())
        end
    )

    if LiquidRemindersSaved.settings.templates.flashButton then
        flashButton = LRP.reminderConfig.buttons[#LRP.reminderConfig.buttons]

        flashButton:SetScript(
            "OnUpdate",
            function()
                FlashButton()
            end
        )
    end

    -- Always keep the height equal to that of the reminder config
    local windowHeight = LRP.reminderConfig:GetHeight()

    window:SetResizeBounds(WINDOW_MIN_WIDTH, windowHeight, WINDOW_MAX_WIDTH, windowHeight)

    -- The game's StartSizing() function (used for resizing the window) overrides the window's points
    -- Attach the window back to the reminder config after resizing
    window.resizeFrame:HookScript(
        "OnMouseUp",
        function()
            window:ClearAllPoints()

            window:SetPoint("TOPLEFT", LRP.reminderConfig, "TOPRIGHT", 4, 0)
            window:SetPoint("BOTTOMLEFT", LRP.reminderConfig, "BOTTOMRIGHT", 4, 0)
        end
    )

    -- Scroll frame
    scrollFrame = LRP:CreateScrollFrame(window)

    scrollFrame:SetPoint("TOPLEFT", window, "TOPLEFT", SPACING, -SPACING)
    scrollFrame:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", 0, 2 * SPACING + ADD_BUTTON_HEIGHT + 1 + 30) -- The +1 is because the border has 1 px offset
    scrollFrame:SetScrollDistance(TEMPLATE_BUTTON_HEIGHT + TEMPLATE_BUTTON_SPACING) -- Set one "click" of the scroll wheel equal to the height of a single template button

    LRP.templatesWindow = window

    -- Help text
    helpText = window:CreateFontString()
    helpText:SetFontObject(LiquidFont13)
    helpText:SetPoint("TOPLEFT", scrollFrame.contentFrame, "TOPLEFT", 4, -4)
    helpText:SetPoint("TOPRIGHT", scrollFrame.contentFrame, "TOPRIGHT", -4, -4)
    helpText:SetWordWrap(true)

    helpText:SetText(
        "Templates are saved reminders that can be loaded with a single click.|n|n" ..
        "MRT note reminders use the settings of templates matching their text/spell ID, if one exists.|n|n" ..
        "This allows you to customize them on a per spell basis."
    )

	-- Relevant only checkbox
	local relevantOnlyCheckButton = LRP:CreateCheckButton(
        window,
        "Relevant templates only",
        function(checked)
            local shouldRebuild = checked ~= LiquidRemindersSaved.settings.templates.showRelevantTemplatesOnly

            LiquidRemindersSaved.settings.templates.showRelevantTemplatesOnly = checked

            if shouldRebuild then
                LRP:BuildTemplateButtons()
            end
        end
    )

	relevantOnlyCheckButton:SetPoint("TOP", scrollFrame, "BOTTOM", -75, -8)
    relevantOnlyCheckButton:SetChecked(LiquidRemindersSaved.settings.templates.showRelevantTemplatesOnly)

    LRP.LiquidUI:AddTooltip(relevantOnlyCheckButton, "Show only templates that are relevant to the character you are currently playing")
    LRP.LiquidUI:AddTooltip(relevantOnlyCheckButton.title, "Show only templates that are relevant to the character you are currently playing")

    -- Create template button
    addButton = LRP:CreateButton(
        window,
        "Add template",
        AddTemplate
    )

    addButton:SetNormalFontObject(LiquidFont15)
    addButton:SetHighlightFontObject(LiquidFont15)
    addButton:SetDisabledFontObject(LiquidFont15)

    addButton:SetPoint("BOTTOMLEFT", window, "BOTTOMLEFT", SPACING, SPACING)
    addButton:SetPoint("TOPRIGHT", scrollFrame.scrollFrame, "BOTTOMRIGHT", 1, -SPACING - 1 - 30)

    -- Confirm windows
    confirmWindowUpdate = LRP:CreateConfirmWindow()
    confirmWindowUpdate:SetText("Are you sure you want to |cff00ff00update|r this template?")

    confirmWindowDelete = LRP:CreateConfirmWindow()
    confirmWindowDelete:SetText("Are you sure you want to |cffff0000delete|r this template?")

    LRP:BuildTemplateButtons()
end