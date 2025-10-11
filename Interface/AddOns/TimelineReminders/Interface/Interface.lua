local _, LRP = ...

local INFO_TOOLTIP = [[Timeline
|cff29ff62Right click drag|r to move
|cff29ff62Scroll|r to zoom
|cff29ff62Double click|r to create a new reminder

Reminders
|cff29ff62Left click|r to edit
|cff29ff62Middle mouse click|r to quick-delete
|cff29ff62Left click drag|r to move
|cff29ff62Alt + left click drag|r to duplicate]]

-- Main window
local windowDefaultWidth = 1200

function LRP:InitializeInterface()
    LRP.window = LRP:CreateWindow("Main", true, true, true)

    LRP.window:RaiseOnClick()
    LRP.window:SetFrameStrata("HIGH")
    LRP.window:SetPoint("CENTER")
    LRP.window:Hide()

    LRP.window:SetScript("OnHide", LRP.handlers.OnWindowClosed)

    -- If there's no saved position/size settings for the main window yet, apply some default values
    local success = LRP.window:RestoreSize()

    if not success then
        LRP.window:SetWidth(windowDefaultWidth)
    end

    -- Discord button
    local discordButton = CreateFrame("Button", nil, LRP.window)

    discordButton:SetSize(24, 24)
    discordButton:SetPoint("BOTTOMLEFT", LRP.window, "BOTTOMLEFT", 10, 6)
    discordButton:SetHighlightTexture("Interface\\AddOns\\TimelineReminders\\Media\\Textures\\DiscordHighlight.tga", "ADD")

    discordButton.tex = discordButton:CreateTexture(nil, "BACKGROUND")
    discordButton.tex:SetTexture("Interface\\AddOns\\TimelineReminders\\Media\\Textures\\Discord.tga")
    discordButton.tex:SetSnapToPixelGrid(false)
    discordButton.tex:SetTexelSnappingBias(0)
    discordButton.tex:SetAllPoints()

    local discordEditBox = LRP:CreateEditBox(
        discordButton,
        "",
        function() end
    )

    discordEditBox:SetSize(150, 20)
    discordEditBox:SetPoint("LEFT", discordButton, "RIGHT", 8, 0)
    discordEditBox:SetText("discord.gg/wFt6h3qpP6")
    discordEditBox:Hide()
    discordEditBox:RegisterEvent("GLOBAL_MOUSE_DOWN")

    discordEditBox:SetScript(
        "OnCursorChanged",
        function()
            discordEditBox:HighlightText()
        end
    )

    discordEditBox:SetScript(
        "OnTextChanged",
        function()
            discordEditBox:SetText("discord.gg/wFt6h3qpP6")
            discordEditBox:HighlightText()
        end
    )

    discordEditBox:SetScript(
        "OnEvent",
        function()
            if not (discordEditBox:IsMouseOver() or discordButton:IsMouseOver()) then
                discordEditBox:Hide()
            end
        end
    )

    discordButton:SetScript(
        "OnClick",
        function()
            if discordEditBox:IsShown() then
                discordEditBox:Hide()
            else
                discordEditBox:Show()
                discordEditBox:HighlightText()
                discordEditBox:SetFocus()
            end
        end
    )

    LRP.LiquidUI:AddTooltip(discordButton, "Join the Discord to receive updates about new features")
    
    -- Settings button
    LRP.window:AddButton(
        "Interface\\Addons\\TimelineReminders\\Media\\Textures\\Cogwheel.tga",
        "Settings",
        function()
            LRP.settingsWindow:SetShown(not LRP.settingsWindow:IsShown())
        end
    )

    -- Anchors button
    LRP.window:AddButton(
        "Interface\\Addons\\TimelineReminders\\Media\\Textures\\Anchor.tga",
        "Toggle anchors",
        function()
            LRP.anchors.TEXT:SetShown(not LRP.anchors.TEXT:IsShown())
            LRP.anchors.SPELL:SetShown(not LRP.anchors.SPELL:IsShown())
        end
    )

    -- Information icon
    local infoButton = LRP:CreateInfoButton(
        LRP.window.moverFrame,
        INFO_TOOLTIP
    )

    infoButton:SetPoint("RIGHT", LRP.window.buttons[3], "LEFT", -2, 0)

    -- Timeline
    LRP:InitializeTimeline()

    -- Reminder config
    LRP:InitializeConfig()
    LRP:InitializeTemplates()
    LRP:InitializeSingleExport()
    LRP:InitializeImportExport()
    LRP:InitializeSettings()
end