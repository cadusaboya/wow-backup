local _, LUP = ...

local TAB_NAME = "WeakAuras"
local tab = CreateFrame("Frame")

function tab:Initialize()
    tab:SetSize(64, 64)
end

LUP:AddSettingsTab(TAB_NAME, tab)