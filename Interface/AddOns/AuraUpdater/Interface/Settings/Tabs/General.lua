local _, LUP = ...

local L = AuraUpdater.L

local initialized = false
local localeDropdown
local localeInfoTable
local isRestore = false

local TAB_NAME = "General"
local tab = CreateFrame("Frame")

local function GetLocaleIndex(locale)
    for index, entry in ipairs(localeInfoTable) do
        if entry.value == locale then
            return index
        end
    end
end

function LUP:SelectLocaleDropdownEntry(locale)
    if not locale then return end
    
    local localeIndex = GetLocaleIndex(locale)

    isRestore = true

    localeDropdown:SetValue({localeIndex})

    isRestore = false
end

function tab:Initialize()
    tab:SetHeight(100)

    -- Locale dropdown
    localeInfoTable = LUP:GetLocaleInfoTable()

    local currentLocaleIndex = GetLocaleIndex(LiquidUpdaterSaved.selectedLocale)

    localeDropdown = LUP:CreateDropdown(
        tab,
        L["Language"],
        localeInfoTable,
        function(locale)
            if not initialized then return end
            if locale == LiquidUpdaterSaved.selectedLocale then return end

            LUP:SelectLocale(locale, isRestore)
        end,
        {currentLocaleIndex}
    )

    localeDropdown:SetWidth(120)
    localeDropdown:SetPoint("TOPLEFT", tab, "TOPLEFT", 4, -20)

    LUP.LiquidUI:AddTooltip(localeDropdown, L["Applies to both AuraUpdater and the Manaforge Omega weakaura pack"])

    -- Minimap button
    local minimapCheckButton = LUP:CreateCheckButton(
        tab,
        L["Hide minimap icon when up to date"],
        function(hideMinimapIcon)
            LiquidUpdaterSaved.settings.hideMinimapIcon = hideMinimapIcon
            
            LUP:UpdateMinimapIcon()
        end
    )

    minimapCheckButton:SetChecked(LiquidUpdaterSaved.settings.hideMinimapIcon)

    minimapCheckButton:SetPoint("TOPLEFT", localeDropdown, "BOTTOMLEFT", 0, -4)

    LUP.LiquidUI:AddTooltip(minimapCheckButton, L["Hides the minimap icon when all your auras (and the addon itself) are up to date."])
    LUP.LiquidUI:AddTooltip(minimapCheckButton.title, L["Hides the minimap icon when all your auras (and the addon itself) are up to date."])

    initialized = true
end

LUP:AddSettingsTab(TAB_NAME, tab)