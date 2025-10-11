local _, LUP = ...

local L = AuraUpdater.L

local updatePopupWindow

local function OnEvent(_, event, ...)
    if event == "READY_CHECK" then
        if not updatePopupWindow then
            updatePopupWindow = LUP:CreatePopupWindowWithButton()

            updatePopupWindow:SetHideOnClickOutside(false)
            updatePopupWindow:SetText(string.format("|cff%s%s|r|n|n%s", LUP.gs.visual.colorStrings.red, L["Warning"], L["Your addon/auras are outdated!"]))
            updatePopupWindow:SetButtonText(string.format("|cff%s%s|r", LUP.gs.visual.colorStrings.green, L["OK"]))
            updatePopupWindow:AddCheckButton(L["Don't show again"])
            updatePopupWindow:SetButtonOnClick(
                function(dontShowAgain)
                    LUP:SetNotifyOnReadyCheck(not dontShowAgain)

                    updatePopupWindow.checkButton:SetChecked(false)
                end
            )
        end

        if LiquidUpdaterSaved.settings.readyCheckPopup and not LUP.upToDate then
            updatePopupWindow:Pop()
            updatePopupWindow:SetPoint("CENTER", UIParent, "CENTER", 0, 150)
        end
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("READY_CHECK")
f:SetScript("OnEvent", OnEvent)