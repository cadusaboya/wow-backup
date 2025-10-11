local _, LUP = ...

local L = AuraUpdater.L

local TAB_NAME = "Nicknames"
local tab = CreateFrame("Frame")

local initialized = false
local nicknameEditBox
local checkButtons = {}

local addOnNameToCheckButton = {}
local addOnNameToDisplayName = {}

function LUP:UpdateNicknameCheckButtons()
    for addOnName, checkButton in pairs(addOnNameToCheckButton) do
        local isLoaded = addOnName == "Blizzard" or C_AddOns.IsAddOnLoaded(addOnName)

        if isLoaded then
            checkButton.checkmark:SetDesaturated(false)
            checkButton.title:SetText(string.format("|cFFFFCC00%s|r", addOnNameToDisplayName[addOnName]))

            LUP.LiquidUI:AddHoverHighlight(checkButton)
        else
            checkButton.checkmark:SetDesaturated(true)
            checkButton.title:SetText(string.format("|cFFBBBBBB%s|r", addOnNameToDisplayName[addOnName]))

            LUP.LiquidUI:AddHoverHighlight(checkButton, nil, nil, 0.5, 0.5, 0.5)
        end
    end
end

local function AddNicknameCheckbox(addOnName, title)
    title = title or addOnName

    local checkButton = LUP:CreateCheckButton(
        tab,
        L[title] or title,
        function(checked)
            if not initialized then return end

            if checked then
                LUP.nicknameFunctions[addOnName].Enable()
            else
                LUP.nicknameFunctions[addOnName].Disable()
            end
        end
    )

    addOnNameToCheckButton[addOnName] = checkButton
    addOnNameToDisplayName[addOnName] = L[title] or title

    table.insert(checkButtons, checkButton)

    checkButton:SetPoint("TOPLEFT", nicknameEditBox, "BOTTOMLEFT", 0, -4 - (#checkButtons - 1) * (4 + checkButton:GetHeight()))
    checkButton:SetChecked(LiquidUpdaterSaved.settings.nicknames[addOnName])
end

function tab:Initialize()
    tab:SetHeight(260)

    -- Nickname edit box
    nicknameEditBox = LUP:CreateEditBox(
        tab,
        L["Nickname"],
        function(nickname)
            LUP:QueueNicknameUpdate(nickname)
        end
    )

    nicknameEditBox:SetPoint("TOPLEFT", tab, "TOPLEFT", 4, -20)
    nicknameEditBox:SetSize(140, 20)
    nicknameEditBox:SetAlphabeticOnly(true)
    nicknameEditBox:SetMaxLetters(12)

    local nicknameTooltips = L["Set a nickname for yourself that your group members can see."] .. "|n|n" ..
    L["Nicknames show instead of character names in several places, such as WeakAuras, unit frames, and AuraUpdater."] .. "|n|n" ..
    L["They can also be used in MRT assignments, or for MRT reminders."]

    LUP.LiquidUI:AddTooltip(nicknameEditBox, nicknameTooltips)

    nicknameEditBox:SetText(LiquidUpdaterSaved.nickname or "")

    -- Nickname warning
    local warningIcon = CreateFrame("Button", nil, nicknameEditBox)

    warningIcon:SetSize(15, 15)
    warningIcon:SetNormalAtlas("services-icon-warning")
    warningIcon:SetHighlightAtlas("services-icon-warning", "ADD")
    warningIcon:SetPoint("BOTTOMRIGHT", nicknameEditBox, "TOPRIGHT")
    
    LUP.LiquidUI:AddTooltip(
        warningIcon,
        string.format("|cff%s%s|r|n|n", LUP.gs.visual.colorStrings.red, L["Warning"]) ..
        L["Your nickname should be unique within your group. If it's the same as someone else's nickname/character name, it may cause assignment issues."]
    )

    AddNicknameCheckbox("Blizzard")
    AddNicknameCheckbox("Cell")
    AddNicknameCheckbox("CustomNames")
    AddNicknameCheckbox("ElvUI")
    AddNicknameCheckbox("Grid2")
    AddNicknameCheckbox("MRT")
    AddNicknameCheckbox("ShadowedUnitFrames", "SUF")
    AddNicknameCheckbox("VuhDo")
    AddNicknameCheckbox("WeakAuras")

    LUP:UpdateNicknameCheckButtons()

    initialized = true
end

LUP:AddSettingsTab(TAB_NAME, tab)