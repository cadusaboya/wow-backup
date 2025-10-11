local _, LRP = ...

local TEXT_ICON_PATH = "Interface\\Addons\\TimelineReminders\\Media\\Textures\\TextPage.tga"
local SPELL_ICON_HIGHLIGHT_TEXTURE = "Interface\\Buttons\\ButtonHilight-Square"
local UNKNOWN_SPELL_TEXTURE = "Interface\\Icons\\INV_MISC_QUESTIONMARK"

local LINE_WIDTH = 2
local ICON_SIZE = 24

local TEXT_ICON_COLOR = {0.8, 0.8, 0.8}
local HIGHLIGHTED_TEXT_ICON_COLOR = {1.0, 1.0, 1.0}
local LINE_COLOR = {1.0, 1.0, 1.0}
local BORDER_COLOR = {0.0, 0.0, 0.0}

local MRT_TEXT_ICON_COLOR = {0.8, 1.0, 1.0}
local MRT_HIGHLIGHTED_TEXT_ICON_COLOR = {1.0, 1.0, 1.0}
local MRT_LINE_COLOR = {0.5, 1.0, 1.0}
local MRT_BORDER_COLOR = {0.5, 1.0, 1.0}

local reminderButtonPool = {}

-- Constructs (and returns) the tooltip for a reminder button
local function GetReminderTooltip(reminderButton)
    local reminderData = reminderButton.data
    local timelineTime = reminderButton.time

    local timeText = LRP:SecondsToClock(timelineTime)
    local colorString = ConvertRGBtoColorString(reminderData.display.color)
    local ttsText, soundText, countdownText, glowText
    local targetText = ""
    local reminderText = ""

    -- Target
    local targetType = reminderData.load.type

    if targetType == "ALL" then
        targetText = "Everyone"
    elseif targetType == "NAME" then
        local name = reminderData.load.name
        local nameColor = LiquidRemindersSaved.nameColorCache[name]

        if not nameColor and UnitExists(name) then
            local class = UnitClassBase(name)

            if class then
                nameColor = select(4, GetClassColor(class))

                LiquidRemindersSaved.nameColorCache[name] = nameColor
            end
        end

        if nameColor then
            targetText = string.format("|c%s%s|r", nameColor, name)
        else
            targetText = name
        end
    elseif targetType == "POSITION" then
        local position = reminderData.load.position

        if position == "MELEE" then
            targetText = string.format("%s%s", LRP:IconString(LRP.classIcons["WARRIOR"]), "Melee")
        elseif position == "RANGED" then
            targetText = string.format("%s%s", LRP:IconString(LRP.classIcons["HUNTER"]), "Ranged")
        end
    elseif targetType == "CLASS_SPEC" then
        local class = reminderData.load.class
        local specIndex = reminderData.load.spec

        if class == specIndex then -- This is the case for class reminders
            local classIcon = LRP.classIcons[class]
            local coloredClassName = LRP.coloredClasses[class]

            if classIcon and coloredClassName then
                targetText = string.format("%s %s", LRP:IconString(LRP.classIcons[class]), LRP.coloredClasses[class])
            end
        else
            local classColor = select(4, GetClassColor(class))
            local _, specName, _, specIcon = LRP.GetSpecializationInfoForClassID(LRP.classFileToClassID[class], specIndex)
            
            if specName then
                targetText = string.format("%s |c%s%s|r", LRP:IconString(specIcon), classColor, specName)
            end
        end
    elseif targetType == "GROUP" then
        local group = reminderData.load.group

        if group > 0 then
            targetText = string.format("Group %d", group)
        end
    elseif targetType == "ROLE" then
        local role = reminderData.load.role

        if role == "DAMAGER" then
            targetText = "|A:groupfinder-icon-role-large-dps:0:0|aDPS"
        elseif role == "HEALER" then
            targetText = "|A:groupfinder-icon-role-large-heal:0:0|aHealers"
        elseif role == "TANK" then
            targetText = "|A:groupfinder-icon-role-large-tank:0:0|aTanks"
        end
    end

    if reminderData.tts.enabled then
        ttsText = "|A:chatframe-button-icon-TTS:0:0|a"
    end

    if reminderData.sound.enabled then
        soundText = "|A:chatframe-button-icon-voicechat:0:0|a"
    end

    if reminderData.countdown.enabled then
        countdownText = "|A:auctionhouse-icon-clock:0:0|a"
    end

    if reminderData.glow.enabled then
        local r = reminderData.glow.color.r * 255
        local g = reminderData.glow.color.g * 255
        local b = reminderData.glow.color.b * 255

        glowText = CreateAtlasMarkup("AftLevelup-WhiteIconGlow", 0, 0, 0, 0, r, g, b)
    end

    if reminderData.display.type == "TEXT" then
        reminderText = LRP:FormatForDisplay(reminderData.display.text)
    else -- Spell reminder
        local spellInfo = reminderData.display.spellID and LRP.GetSpellInfo(reminderData.display.spellID)

        if spellInfo then
            local icon = LRP:IconString(spellInfo.iconID)

            reminderText = string.format("%s %s", icon, spellInfo.name)
        else
            reminderText = "|TInterface\\Icons\\INV_MISC_QUESTIONMARK:0:0|t Invalid spell ID"
        end
    end

    local icons = string.format(
        "%s%s%s%s",
        ttsText or "",
        soundText or "",
        countdownText or "",
        glowText or ""
    )

    if icons == "" and reminderText == "" then
        return string.format(
            "%s|n%s",
            timeText,
            targetText
        )
    end

    return string.format(
        "%s|n%s|n|n%s%s%s%s|r",
        timeText,
        targetText,
        icons,
        icons == "" and "" or " ",
        colorString,
        reminderText
    )
end

-- Attempts to acquire a reminder button from the pool and returns it
local function AcquireReminderButton()
    local index, reminderButton = next(reminderButtonPool)

    if not reminderButton then return end

    reminderButtonPool[index] = nil

    return reminderButton
end

function LRP:CreateReminderButton()
    local reminderButton = AcquireReminderButton()
    local tooltipText, secondaryTooltipText

    if reminderButton then return reminderButton end

    reminderButton = {}

    -- Icon
    reminderButton.icon = CreateFrame("Button")
    reminderButton.icon:SetSize(ICON_SIZE, ICON_SIZE)

    reminderButton.icon.tex = reminderButton.icon:CreateTexture(nil, "BACKGROUND")
    reminderButton.icon.tex:SetAllPoints(reminderButton.icon)

    reminderButton.icon.tex:SetSnapToPixelGrid(false)
    reminderButton.icon.tex:SetTexelSnappingBias(0)

    LRP.LiquidUI:AddBorder(reminderButton.icon)

    -- Line
    reminderButton.line = CreateFrame("Frame")
    reminderButton.line:SetWidth(LINE_WIDTH)
    reminderButton.line:SetPoint("BOTTOM", reminderButton.icon, "TOP")

    reminderButton.line.tex = reminderButton.line:CreateTexture(nil, "BACKGROUND")
    reminderButton.line.tex:SetAllPoints(reminderButton.line)
    
    reminderButton.line.tex:SetSnapToPixelGrid(false)
    reminderButton.line.tex:SetTexelSnappingBias(0)

    -- Hover
    reminderButton.icon.OnEnter = function() end
    reminderButton.icon.OnLeave = function() end

    reminderButton.icon:SetScript("OnEnter", function(icon) icon.OnEnter(icon) end)
    reminderButton.icon:SetScript("OnLeave", function(icon) icon.OnLeave(icon) end)

    -- Updates the tooltip for this reminder button
    -- Should be called whenever reminder data changes (through the reminder config, default settings, or by dragging the button)
    local function UpdateTooltip()
        tooltipText, secondaryTooltipText = GetReminderTooltip(reminderButton)

        reminderButton:EnableTooltip()

        LRP.LiquidUI:RefreshTooltip()
    end

    -- Enables the tooltip (this is the default state)
    function reminderButton:EnableTooltip()
        LRP.LiquidUI:AddTooltip(reminderButton.icon, tooltipText, secondaryTooltipText)
    end

    -- Disables the tooltip
    -- Useful for when the reminder is being dragged, since you don't want the tooltip to be in the way
    -- The reminder time on the tooltip would also be incorrect while dragging the reminder, since it's on finishing the drag
    function reminderButton:DisableTooltip()
        reminderButton.icon.tooltipText = nil
        reminderButton.icon.seconaryTooltipText = nil
    end

    -- Sets properties unique to text reminder buttons
    local function SetTextButton()
        -- Icon texture/coords
        reminderButton.icon.tex:SetTexture(TEXT_ICON_PATH)
        reminderButton.icon.tex:SetTexCoord(0, 1, 0, 1)

        -- Border
        reminderButton.icon:HideBorder()

        -- Highlight
        reminderButton.icon:ClearHighlightTexture()
        reminderButton.icon.tex:SetVertexColor(unpack(TEXT_ICON_COLOR))

        reminderButton.icon.OnLeave = function(icon)
            icon.tex:SetVertexColor(unpack(TEXT_ICON_COLOR))
        end

        reminderButton.icon.OnEnter = function(icon)
            icon.tex:SetVertexColor(unpack(HIGHLIGHTED_TEXT_ICON_COLOR))
        end
    end

    -- Sets properties unique to spell reminder buttons
    local function SetSpellButton()
        -- Icon texture/coords
        local reminderData = reminderButton.data
        local spellID = reminderData.display.spellID
        local iconID = spellID and C_Spell.GetSpellTexture(spellID)

		if not iconID then
			iconID = UNKNOWN_SPELL_TEXTURE
		end

        reminderButton.icon.tex:SetTexture(iconID)
        reminderButton.icon.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        -- Border
        reminderButton.icon:ShowBorder()

        -- Highlight
        reminderButton.icon:SetHighlightTexture(SPELL_ICON_HIGHLIGHT_TEXTURE, "ADD")
        reminderButton.icon.tex:SetVertexColor(1, 1, 1)

        reminderButton.icon.OnEnter = function() end
        reminderButton.icon.OnLeave = function() end
    end

    -- Sets this reminder button to be a regular reminder
    local function SetRegular()
        reminderButton.MRT = false

        reminderButton.line.tex:SetColorTexture(unpack(LINE_COLOR))
        reminderButton.icon:SetBorderColor(unpack(BORDER_COLOR))

        reminderButton.icon:RegisterForClicks("LeftButtonUp", "MiddleButtonUp")

        reminderButton.icon:SetScript(
            "OnClick",
            function(_, button)
                if button == "MiddleButton" or IsKeyDown("DELETE") then
                    LRP:DeleteReminder(reminderButton.id)
                else
                    LRP:LoadReminderByID(reminderButton.id)

                    LRP.reminderConfig:Show()
                end
            end
        )
    end

    -- Sets this reminder button to be a MRT reminder
    local function SetMRT()
        reminderButton.MRT = true

        reminderButton.line.tex:SetColorTexture(unpack(MRT_LINE_COLOR))
        reminderButton.icon:SetBorderColor(unpack(MRT_BORDER_COLOR))

        if reminderButton.type == "TEXT" then
            reminderButton.icon.tex:SetVertexColor(unpack(MRT_TEXT_ICON_COLOR))

            reminderButton.icon.OnLeave = function(icon)
                icon.tex:SetVertexColor(unpack(MRT_TEXT_ICON_COLOR))
            end

            reminderButton.icon.OnEnter = function(icon)
                icon.tex:SetVertexColor(unpack(MRT_HIGHLIGHTED_TEXT_ICON_COLOR))
            end
        end

        reminderButton.icon:RegisterForClicks() -- MRT reminder buttons cannot be interacted with
        reminderButton.icon:SetScript("OnClick", nil)
    end

    function reminderButton:SetReminderData(reminderID, reminderData, timelineData, isMRT)
        reminderButton.id = reminderID
        reminderButton.data = reminderData
        reminderButton.type = reminderData.display.type

        reminderButton.icon.tex:SetVertexColor(1, 1, 1) -- This is overwritten if the button is specifically a MRT text reminder

        -- Determine whether this is a text or spell reminder
        if reminderButton.type == "TEXT" then
            SetTextButton()
        elseif reminderButton.type == "SPELL" then
            SetSpellButton()
        end

        if isMRT then
            SetMRT()
        else
            SetRegular()
        end

        -- Check if this reminder references an unknown event, or exceeds the timeline time
        local timelineTime = LRP:GetReminderTimelineTime(timelineData, reminderData)

        reminderButton.time = timelineTime or 0
        reminderButton.unknownEvent = not timelineTime
        reminderButton.exceedsTime = reminderButton.time > timelineData.span

        UpdateTooltip()
    end
    
    -- Makes the reminder line visible (as it should be when it's displayed on the timeline)
    function reminderButton:ShowLine()
        reminderButton.line:Show()
    end

    -- Makes the reminder line invisible (as it should be when displayed in the unknown event/exceeds timeline panels)
    function reminderButton:HideLine()
        reminderButton.line:Hide()
    end

    function reminderButton:Release()
        reminderButton.icon:Hide()
        reminderButton.line:Hide()

        table.insert(reminderButtonPool, reminderButton)
    end

    return reminderButton
end
