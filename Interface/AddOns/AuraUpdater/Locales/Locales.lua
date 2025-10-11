local _, LUP = ...

if not LiquidUpdaterSaved then LiquidUpdaterSaved = {} end

local previousLocale -- For restoring locale if user presses "cancel"
local reloadConfirmWindow, fontConfirmWindow

LUP.locales = {
    enUS = {},
    zhCN = {},
    zhTW = {},
}

local localeNames = {
    enUS = "English",
    zhCN = "Chinese (simplified)",
    zhTW = "Chinese (traditional)"
}

local CHINESE_FONT = "AR CrystalzcuheiGBK Demibold"
local LATIN_FONT = "PT Sans Narrow Bold"

local localeToFont = {
    enUS = LATIN_FONT,
    zhCN = CHINESE_FONT,
    zhTW = CHINESE_FONT
}

local function ApplyFontToAura(auraData, font)
    if auraData.font then
        auraData.font = font
    end

    if auraData.subRegions then
        for _, subRegion in ipairs(auraData.subRegions) do
            if subRegion.text_font then
                subRegion.text_font = font
            end
        end
    end
end

local function ApplyFontToAnchors(font)
    local uid = "NhHE87l0W2n"
    local groupDisplayName = LUP:AuraUIDToID(uid) or "Liquid Anchors (don't rename these)"
    local groupData = WeakAuras.GetData(groupDisplayName)
    
    if not groupData then return end

    for _, subGroupDisplayName in ipairs(groupData.controlledChildren) do
        local subGroupData = WeakAuras.GetData(subGroupDisplayName)
        local isPrivateAuraGroup = subGroupDisplayName:match("Private")

        if subGroupData.regionType == "dynamicgroup" and not isPrivateAuraGroup then
            for _, auraDisplayName in ipairs(subGroupData.controlledChildren) do
                local auraData = WeakAuras.GetData(auraDisplayName)

                ApplyFontToAura(auraData, font)
            end
        end
    end
end

-- Using an index that doesn't exist just returns the index
local mt = {
    __index = function(tbl, index)
        return rawget(tbl, index) or index
    end
}

for _, t in pairs(LUP.locales) do
    setmetatable(t, mt)
end

-- Select enUS as the default locale
if not LiquidUpdaterSaved.selectedLocale then
    LiquidUpdaterSaved.selectedLocale = "enUS"
end

local function RestorePreviousLocale()
    LUP:SelectLocaleDropdownEntry(previousLocale)
end

function LUP:SelectLocale(locale, isRestore)
    local manuallySelected = locale ~= nil

    if not locale then locale = LiquidUpdaterSaved.selectedLocale end

    if not AuraUpdater then AuraUpdater = {} end

    LUP.L = LUP.locales[locale]

    AuraUpdater.L = {} -- Read-only

    setmetatable(
        AuraUpdater.L,
        {
            __index = function(_, index)
                return LUP.L[index]
            end,
            __newindex = function() end
        }
    )

    if manuallySelected and not isRestore then
        previousLocale = LiquidUpdaterSaved.selectedLocale

        LiquidUpdaterSaved.selectedLocale = locale

        local font = localeToFont[locale]

        if font ~= LiquidUpdaterSaved.lastSelectedLocaleFont then
            fontConfirmWindow:Pop(LUP.settingsWindow)
        else
            reloadConfirmWindow:Pop(LUP.settingsWindow)
        end
    else
        LiquidUpdaterSaved.selectedLocale = locale
    end
end

function LUP:GetLocaleInfoTable()
    local infoTable = {}

    for locale, language in pairs(localeNames) do
        table.insert(
            infoTable,
            {
                text = language,
                value = locale
            }
        )
    end

    table.sort(
        infoTable,
        function(a, b)
            return a.text < b.text
        end
    )

    return infoTable
end

function LUP:InitializeLocales()
    local L = AuraUpdater.L

    -- Reload popup window
    reloadConfirmWindow = LUP:CreateConfirmWindow()

    reloadConfirmWindow:SetHideOnClickOutside(false)
    reloadConfirmWindow:SetText(L["Switching languages requires a reload."])
    reloadConfirmWindow:SetConfirmButtonText(string.format("|cff%s%s|r", LUP.gs.visual.colorStrings.green, L["Reload"]))
    reloadConfirmWindow:SetOnConfirm(
        function()
            local locale = LiquidUpdaterSaved.selectedLocale
            local font = localeToFont[locale]
            
            LiquidUpdaterSaved.lastSelectedLocaleFont = font
            C_UI.Reload()
        end
    )
    reloadConfirmWindow:SetOnCancel(
        function()
            RestorePreviousLocale()
        end
    )

    -- Font confirm window
    fontConfirmWindow = LUP:CreateConfirmWindow()

    fontConfirmWindow:SetWidth(300)
    fontConfirmWindow:SetHideOnClickOutside(false)
    fontConfirmWindow:SetText(
        L["The font used in your Liquid Anchors may not support this language. Would you like to apply a font that does?"] .. "|n|n" ..
        string.format("|cffff0000%s|r: %s", L["Warning"], L["this overrides the font used in all your anchors."]) .. "|n|n|n" ..
        L["Switching languages requires a reload."]
    )
    fontConfirmWindow:SetConfirmButtonText(string.format("|cff%s%s|r", LUP.gs.visual.colorStrings.green, L["Reload"]))
    fontConfirmWindow:AddCheckButton(L["Override font in Liquid Anchors"])
    fontConfirmWindow:SetOnConfirm(
        function(applyFont)
            local locale = LiquidUpdaterSaved.selectedLocale
            local font = localeToFont[locale]

            if applyFont then
                ApplyFontToAnchors(font)
            end

            LiquidUpdaterSaved.lastSelectedLocaleFont = font
            fontConfirmWindow.checkButton:SetChecked(false)
            C_UI.Reload()
        end
    )
    fontConfirmWindow:SetOnCancel(
        function()
            RestorePreviousLocale()
        end
    )

    function AuraUpdater:GetLocaleFont()
        return localeToFont[LiquidUpdaterSaved.selectedLocale]
    end
end

LUP:SelectLocale()