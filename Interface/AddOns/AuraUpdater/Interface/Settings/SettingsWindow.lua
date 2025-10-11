local _, LUP = ...

local L = AuraUpdater.L

local LUI = LUP.LiquidUI
local BORDER_COLOR = LUI.settings.BORDER_COLOR

local SPACING = 4

local WINDOW_MIN_WIDTH = 400
local WINDOW_MIN_HEIGHT = 250
local WINDOW_MAX_WIDTH = 800
local WINDOW_MAX_HEIGHT = 500

local WINDOW_DEFAULT_WIDTH = 450
local WINDOW_DEFAULT_HEIGHT = 292

local TAB_BUTTON_FRAME_WIDTH = 100
local TAB_FRAME_SCROLL_DISTANCE = 24

local tabs = {}
local window, tabButtonFrame, tabFrame

local function SelectTab(name)
    for _, tab in ipairs(tabs) do
        if tab.name == name then
            tab.frame:Show()
            tab.frame:SetParent(tabFrame.contentFrame)
            tab.frame:SetPoint("TOPLEFT", tabFrame.contentFrame, "TOPLEFT")
            tab.frame:SetPoint("TOPRIGHT", tabFrame.contentFrame, "TOPRIGHT")

            tabFrame.contentFrame:SetHeight(tab.frame:GetHeight())
            tabFrame:FullUpdate()
        else
            tab.frame:Hide()
        end
    end
end

function LUP:AddSettingsTab(name, tab)
    tab:SetParent(tabFrame)

    table.insert(
        tabs,
        {
            name = name,
            button = LUP:CreateButton(nil, L[name] or name, function() SelectTab(name) end),
            frame = tab
        }
    )
end

function LUP:InitializeSettingsWindow()
    window = LUP:CreateWindow(nil, true, true, true)

    window:RaiseOnClick()
    window:SetSize(WINDOW_DEFAULT_WIDTH, WINDOW_DEFAULT_HEIGHT)
    window:SetResizeBounds(WINDOW_MIN_WIDTH, WINDOW_MIN_HEIGHT, WINDOW_MAX_WIDTH, WINDOW_MAX_HEIGHT)
    window:SetPoint("CENTER")
    window:SetParent(LUP.window)
    window:SetFrameStrata("DIALOG")
    window:Hide()

    LUP.settingsWindow = window

    -- Tab button frame
    tabButtonFrame = CreateFrame("Frame", nil, window)

    tabButtonFrame:SetPoint("TOPLEFT", window.moverFrame, "BOTTOMLEFT", SPACING, -SPACING)
    tabButtonFrame:SetPoint("BOTTOMRIGHT", window, "BOTTOMLEFT", SPACING + TAB_BUTTON_FRAME_WIDTH, SPACING)

    LUI:AddBorder(tabButtonFrame)
    tabButtonFrame:SetBorderColor(BORDER_COLOR.r, BORDER_COLOR.g, BORDER_COLOR.b)

    -- Initialize/position tab buttons
    local offset = SPACING

    for _, tab in ipairs(tabs) do
        tab.frame:Initialize()

        tab.button:SetParent(tabButtonFrame)
        tab.button:SetPoint("TOPLEFT", tabButtonFrame, "TOPLEFT", SPACING, -offset)
        tab.button:SetPoint("TOPRIGHT", tabButtonFrame, "TOPRIGHT", -SPACING, -offset)

        offset = offset + SPACING + tab.button:GetHeight()
    end

    -- Tab frame
    tabFrame = LUP:CreateScrollFrame(window)

    tabFrame:SetPoint("TOPLEFT", tabButtonFrame, "TOPRIGHT", SPACING, 0)
    tabFrame:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -1, 4)
    tabFrame:SetScrollDistance(TAB_FRAME_SCROLL_DISTANCE)

    tabFrame.scrollBar:SetPoint("BOTTOMRIGHT", tabFrame, "BOTTOMRIGHT", -8, 16)
    tabFrame.scrollFrame:SetPoint("BOTTOMRIGHT", tabFrame.scrollBar, "BOTTOMLEFT", -10, -15)

    SelectTab(tabs[1].name)
end