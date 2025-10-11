local _, LRP = ...

local ICON_SIZE = 22
local DELETE_BUTTON_SIZE = 18

local BUTTON_HEIGHT = 28
local SPACING = 2

local templateButtonPool = {}

local function AcquireTemplateButton()
    local index, templateButton = next(templateButtonPool)

    if not templateButton then return end

    templateButtonPool[index] = nil

    templateButton:Show()

    return templateButton
end

function LRP:CreateTemplateButton(parent)
    local backgroundColor
    local templateButton = AcquireTemplateButton()

    if not templateButton then
        templateButton = CreateFrame("Button", nil, parent)

        templateButton:RegisterForClicks("LeftButtonUp", "MiddleButtonUp")
        templateButton:SetHeight(BUTTON_HEIGHT)

        LRP.LiquidUI:AddBorder(templateButton)

        -- Background
        templateButton.background = templateButton:CreateTexture(nil, "BACKGROUND")
        templateButton.background:SetAllPoints()
        templateButton.background:SetSnapToPixelGrid(false)
        templateButton.background:SetTexelSnappingBias(0)

        -- Inner frame
        -- This frame is offset when the mouse is held down on the template button
        local innerFrame = CreateFrame("Frame", nil, templateButton)

        innerFrame:SetPoint("TOPLEFT", templateButton, "TOPLEFT")
        innerFrame:SetPoint("BOTTOMRIGHT", templateButton, "BOTTOMRIGHT")

        templateButton:SetScript(
            "OnMouseDown",
            function(_, button)
                if button == "LeftButton" then
                    innerFrame:SetPoint("TOPLEFT", templateButton, "TOPLEFT", 1, -1)
                    innerFrame:SetPoint("BOTTOMRIGHT", templateButton, "BOTTOMRIGHT", 1, -1)
                end
            end
        )

        templateButton:SetScript(
            "OnMouseUp",
            function(_, button)
                if button == "LeftButton" then
                    innerFrame:SetPoint("TOPLEFT", templateButton, "TOPLEFT")
                    innerFrame:SetPoint("BOTTOMRIGHT", templateButton, "BOTTOMRIGHT")
                end
            end
        )

        -- Icon
        local icon = LRP:CreateSpellIcon(templateButton)

        icon:SetSize(ICON_SIZE, ICON_SIZE)
        icon:SetPoint("LEFT", innerFrame, "LEFT", SPACING + 1, 0)

        -- Delete button
        local deleteButton = CreateFrame("Button", nil, templateButton)

        deleteButton:SetSize(DELETE_BUTTON_SIZE, DELETE_BUTTON_SIZE)
        deleteButton:SetPoint("RIGHT", innerFrame, "RIGHT", -4, 0)
        deleteButton:SetNormalAtlas("common-icon-redx")
        deleteButton:SetHighlightAtlas("common-icon-redx", "ADD")
        deleteButton:Hide()

        -- Text clip frame
        local textClipFrame = CreateFrame("Frame", nil, templateButton)

        textClipFrame:SetHeight(ICON_SIZE)
        textClipFrame:SetPoint("RIGHT", innerFrame, "RIGHT", -4, 3)
        textClipFrame:SetClipsChildren(true)

        -- Text
        local text = textClipFrame:CreateFontString()

        text:SetFontObject(LiquidFont15)
        text:SetShadowOffset(1, -1)
        text:SetPoint("LEFT", textClipFrame, "LEFT")

        -- Overlay frame
        -- Used for checking if the mouse is over the template button, and showing the delete button if so
        local overlayFrame = CreateFrame("Frame", nil, templateButton)

        overlayFrame:SetAllPoints()
        overlayFrame:SetPropagateMouseMotion(true)
        overlayFrame:SetPropagateMouseClicks(true)

        overlayFrame:SetScript(
            "OnEnter",
            function()
                deleteButton:Show()
    
                textClipFrame:SetPoint("RIGHT", deleteButton, "LEFT", -1, 3)

                templateButton.background:SetColorTexture(backgroundColor.r, backgroundColor.g, backgroundColor.b, backgroundColor.a + 0.1)
            end
        )

        overlayFrame:SetScript(
            "OnLeave",
            function()
                deleteButton:Hide()
    
                textClipFrame:SetPoint("RIGHT", innerFrame, "RIGHT", -4, 3)

                templateButton.background:SetColorTexture(backgroundColor.r, backgroundColor.g, backgroundColor.b, backgroundColor.a)
            end
        )

        function templateButton:Release()
            templateButton:Hide()
    
            table.insert(templateButtonPool, templateButton)
        end

        local function SetSpellTemplate(reminderData)
            -- Icon
            icon:SetSpellID(reminderData.display.spellID)
            icon:Show()

            -- Text
            local spellInfo = LRP.GetSpellInfo(reminderData.display.spellID)
            local spellName = spellInfo and spellInfo.name or "Invalid spell ID"
            local textColor = reminderData.display.color

            text:SetText(spellName)
            text:SetTextColor(textColor.r, textColor.g, textColor.b)

            textClipFrame:SetPoint("LEFT", icon, "RIGHT", 4, 0)
        end

        local function SetTextTemplate(reminderData)
            -- Icon
            icon:Hide()

            -- Text
            local textColor = reminderData.display.color

            text:SetText(LRP:FormatForDisplay(reminderData.display.text))
            text:SetTextColor(textColor.r, textColor.g, textColor.b)

            textClipFrame:SetPoint("LEFT", innerFrame, "LEFT", 5, 0)
        end

        function templateButton:SetReminderData(reminderData)
            templateButton.data = reminderData

            -- Reminder type
            if reminderData.display.type == "SPELL" then
                SetSpellTemplate(reminderData)
            else
                SetTextTemplate(reminderData)
            end

            -- Background color
            local class = reminderData.load.type == "CLASS_SPEC" and reminderData.load.class

            if class then
                local classColor = RAID_CLASS_COLORS[class]

                backgroundColor = {
                    r = classColor.r,
                    g = classColor.g,
                    b = classColor.b,
                    a = 0.65
                }
            else
                backgroundColor = {
                    r = 0,
                    g = 0,
                    b = 0,
                    a = 0.5
                }
            end

            templateButton.background:SetColorTexture(backgroundColor.r, backgroundColor.g, backgroundColor.b, backgroundColor.a)
        end

        templateButton:SetScript(
            "OnClick",
            function(_, button)
                if button == "LeftButton" then
                    LRP:LoadReminder(templateButton.data, true)
                elseif button == "MiddleButton" then
                    LRP:DeleteTemplate(templateButton)
                end
            end
        )

        deleteButton:SetScript(
            "OnClick",
            function()
                LRP:ShowTemplateDeletePrompt(templateButton)
            end
        )
    end

    return templateButton
end