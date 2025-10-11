local _, namespace = ...

local L = namespace.L

local BUTTON_MARGIN = 10

-- Creates a popup window with two buttons ("OK" and "Cancel" by default), and optionally a check button
-- The button's OnConfirm function receives the state (boolean) of the check button as its only argument
-- The popup window and frame cover are always hidden after a button is clicked, no need to include it in the OnConfirm function
function namespace:CreateConfirmWindow()
    local popupWindow = namespace:CreatePopupWindow()

    -- Confirm button
    popupWindow.confirmButton = namespace:CreateButton(
        popupWindow,
        string.format("|cff00ff00%s|r", L and L["Confirm"] or "Confirm"),
        function()
            popupWindow.confirmButton.OnClick(popupWindow.checkButton and popupWindow.checkButton:IsChecked())

            popupWindow:Hide()
            popupWindow.frameCover:Hide()
        end
    )

    popupWindow.confirmButton:SetPoint("BOTTOMRIGHT", popupWindow, "BOTTOM", -0.5 * BUTTON_MARGIN, BUTTON_MARGIN)

    function popupWindow:SetOnConfirm(OnConfirm)
        popupWindow.confirmButton.OnClick = OnConfirm
    end

    function popupWindow:SetOnCancel(OnCancel)
        popupWindow.cancelButton.OnClick = OnCancel
    end

    function popupWindow:AddCheckButton(text)
        if popupWindow.checkButton then return end

        popupWindow.checkButton = namespace:CreateCheckButton(popupWindow, text, function() end)

        popupWindow.checkButton:SetPoint(
            "BOTTOMLEFT",
            popupWindow.confirmButton,
            "TOPRIGHT",
            -0.5 * popupWindow.checkButton:GetTotalWidth() + 0.5 * BUTTON_MARGIN,
            BUTTON_MARGIN)

        popupWindow:SetAdditionalHeight(popupWindow.confirmButton:GetHeight() + popupWindow.checkButton:GetHeight() + 2 * BUTTON_MARGIN)
    end

    function popupWindow:SetConfirmButtonText(text)
        popupWindow.confirmButton:SetFormattedText("|cff00ff00%s|r", text)
    end

    function popupWindow:SetCancelButtonText(text)
        popupWindow.cancelButton:SetFormattedText("|cffff0000%s|r", text)
    end

    -- Cancel button
    popupWindow.cancelButton = namespace:CreateButton(
        popupWindow,
        string.format("|cffff0000%s|r", L and L["Cancel"] or "Cancel"),
        function()
            popupWindow.cancelButton.OnClick()

            popupWindow:Hide()
            popupWindow.frameCover:Hide()
        end
    )

    popupWindow.cancelButton:SetPoint("BOTTOMLEFT", popupWindow, "BOTTOM", 0.5 * BUTTON_MARGIN, BUTTON_MARGIN)

    popupWindow:SetAdditionalHeight(popupWindow.confirmButton:GetHeight() + BUTTON_MARGIN)

    popupWindow:SetOnConfirm(function() end)
    popupWindow:SetOnCancel(function() end)

    return popupWindow
end
