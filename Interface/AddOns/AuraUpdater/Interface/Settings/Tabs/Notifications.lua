local _, LUP = ...

local L = AuraUpdater.L

local TAB_NAME = "Notifications"
local tab = CreateFrame("Frame")

local readyCheckButton

-- This can be set from the popup window, so needs a generic function that can be used in both places
function LUP:SetNotifyOnReadyCheck(checked)
    readyCheckButton:SetChecked(checked)
end

function tab:Initialize()
    tab:SetHeight(100)
    
    readyCheckButton = LUP:CreateCheckButton(
        tab,
        L["Notify on ready check"],
        function(checked)
            LiquidUpdaterSaved.settings.readyCheckPopup = checked
        end
    )

    readyCheckButton:SetPoint("TOPLEFT", tab, "TOPLEFT", 4, -4)
    readyCheckButton:SetChecked(LiquidUpdaterSaved.settings.readyCheckPopup)

    LUP.LiquidUI:AddTooltip(readyCheckButton, L["If your addon or any of your auras are out of date, show a popup window on ready check."])
    LUP.LiquidUI:AddTooltip(readyCheckButton.title, L["If your addon or any of your auras are out of date, show a popup window on ready check."])
end

LUP:AddSettingsTab(TAB_NAME, tab)