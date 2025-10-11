local _, LUP = ...

local AceEvent = LibStub("AceEvent-3.0")
local initialized = false

local Grid2NicknameStatus -- Legacy
local Grid2NameStatus

local function Update(unit)
    if not Grid2 then return end
    if not initialized then return end

    if Grid2NameStatus then
        for groupUnit in LUP:IterateGroupMembers() do
            if UnitIsUnit(unit, groupUnit) then
                Grid2NameStatus:UpdateIndicators(groupUnit)

                break
            end
        end
    end

    if Grid2NicknameStatus then
        for groupUnit in LUP:IterateGroupMembers() do
            if UnitIsUnit(unit, groupUnit) then
                Grid2NicknameStatus:UpdateIndicators(groupUnit)

                break
            end
        end
    end
end

local function UpdateAll()
    if not Grid2 then return end
    if not initialized then return end

    if Grid2NameStatus then
        for groupUnit in LUP:IterateGroupMembers() do
            Grid2NameStatus:UpdateIndicators(groupUnit)
        end
    end

    if Grid2NicknameStatus then
        for groupUnit in LUP:IterateGroupMembers() do
            Grid2NicknameStatus:UpdateIndicators(groupUnit)
        end
    end
end

local function Enable()
    LiquidUpdaterSaved.settings.nicknames.Grid2 = true

    UpdateAll()
end

local function Disable()
    LiquidUpdaterSaved.settings.nicknames.Grid2 = false

    UpdateAll()
end

local function CreateNicknameStatus()
    if not Grid2 then return end

    local statusName = "AuraUpdater Nickname"

    Grid2NicknameStatus = Grid2.statusPrototype:new(statusName)
    Grid2NicknameStatus.IsActive = Grid2.statusLibrary.IsActive

    function Grid2NicknameStatus:UNIT_NAME_UPDATE(_, unit)
        self:UpdateIndicators(unit)
    end

    function Grid2NicknameStatus:OnEnable()
        self:RegisterEvent("UNIT_NAME_UPDATE")
    end

    function Grid2NicknameStatus:OnDisable()
        self:UnregisterEvent("UNIT_NAME_UPDATE")
    end

    function Grid2NicknameStatus:GetText(unit)
        if LiquidUpdaterSaved.settings.nicknames.Grid2 then
            return AuraUpdater:GetNickname(unit) or ""
        else
            return GetUnitName(unit)
        end
    end

    local function Create(baseKey, dbx)
        Grid2:RegisterStatus(Grid2NicknameStatus, {"text"}, baseKey, dbx)

        return Grid2NicknameStatus
    end

    Grid2.setupFunc[statusName] = Create

    Grid2:DbSetStatusDefaultValue(statusName, {type = statusName})
end

local function OverrideNameFunction()
    if initialized then return end

    Grid2NameStatus = Grid2.statuses.name

    local strCyr2Lat = Grid2.strCyr2Lat
    local owner_of_unit = Grid2.owner_of_unit

    local function GetText1(self, unit)
        local defaultName = self.dbx.defaultName

        return AuraUpdater:GetNickname(unit) or (defaultName==1 and unit) or defaultName
    end

    local function GetText2(self, unit)
        local defaultName = self.dbx.defaultName
        local name = AuraUpdater:GetNickname(unit)

	    return (name and strCyr2Lat(name)) or (defaultName==1 and unit) or defaultName
    end

    local function GetText3(self, unit)
        local GetTextNoPet = self.dbx.enableTransliterate and GetText2 or GetText1
        local displayPetOwner = self.dbx.displayPetOwner
	    local displayVehicleOwner = self.dbx.displayVehicleOwner
        local owner = owner_of_unit[unit]

        if owner and (displayPetOwner or (displayVehicleOwner and UnitHasVehicleUI(owner))) then
            unit = owner
        end

        return GetTextNoPet(self,unit)
    end

    local function NicknameFunction(self, unit)
        local dbx = self.dbx
        GetTextNoPet = dbx.enableTransliterate and GetText2 or GetText1

        local displayPetOwner = dbx.displayPetOwner
        local displayVehicleOwner = dbx.displayVehicleOwner

        return (displayPetOwner or displayVehicleOwner) and GetText3(self, unit) or GetTextNoPet(self, unit)
    end

    local OriginalFunction = Grid2NameStatus.GetText

    Grid2NameStatus.GetText = function(self, unit)
        local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.Grid2 and AuraUpdater:HasNickname(unit)

        if useNicknameFunction then
            return NicknameFunction(self, unit)
        else
            return OriginalFunction(self, unit)
        end
    end

    initialized = true
end

local function Init()
    if not Grid2 then return end

    CreateNicknameStatus()

    if Grid2.statuses.name then
        OverrideNameFunction()
        UpdateAll()
    else
        AceEvent:RegisterMessage(
            "Grid_Enabled",
            function()
                OverrideNameFunction()
                UpdateAll()
            end
        )
    end
end

local function AddGrid2Options()
    if Grid2NicknameStatus then
        Grid2Options:RegisterStatusOptions("AuraUpdater Nickname", "misc", function() end)
    end
end

-- When Grid2Options loads, add an empty set of options for AuraUpdater Nicknames
-- If this is not done, viewing the status throws a Lua error
local f = CreateFrame("Frame")

f:RegisterEvent("ADDON_LOADED")

f:SetScript(
    "OnEvent",
    function(_, _, addOnName)
        if addOnName == "Grid2Options" then
            AddGrid2Options()
        end
    end
)

LUP.nicknameFunctions["Grid2"] = {
    Enable = Enable,
    Disable = Disable,
    Update = Update,
    Init = Init
}