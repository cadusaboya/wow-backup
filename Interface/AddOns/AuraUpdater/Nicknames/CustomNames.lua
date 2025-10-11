local _, LUP = ...

local CustomNames = LibStub("CustomNames", true)
local bars = {} -- MRT cooldown bars
local elvTags = {
    "CustomNameTarget:short",
    "CustomNameTarget:medium",
    "CustomNameTarget:long",
    "CustomNameTarget:veryshort",
    "CustomNameTarget:short:translit",
    "CustomNameTarget:medium:translit",
    "CustomNameTarget:long:translit",
    "CustomNameTarget:veryshort:translit",
    "health:deficit-percent:CustomName-short",
    "health:deficit-percent:CustomName-medium",
    "health:deficit-percent:CustomName-long",
    "health:deficit-percent:CustomName-veryshort",
    "CustomName:short",
    "CustomName:medium",
    "CustomName:long",
    "CustomName:veryshort",
    "CustomName:abbrev:short",
    "CustomName:abbrev:medium",
    "CustomName:abbrev:long",
    "CustomName:abbrev:veryshort",
    "CustomName:short:translit",
    "CustomName:medium:translit",
    "CustomName:long:translit",
    "CustomName:veryshort:translit",
    "CustomName:short:status",
    "CustomName:medium:status",
    "CustomName:long:status",
    "CustomName:veryshort:status"
}

local function UpdateElvUI()
    if not ElvUF then return end
    if not C_AddOns.IsAddOnLoaded("CustomNames_ElvUI") then return end

    for _, tagName in pairs(elvTags) do
        ElvUF.Tags:RefreshMethods(tagName)
    end
end

local function UpdateMRTNote(windowName)
    if not C_AddOns.IsAddOnLoaded("CustomNames_MRT") then return end
    if InCombatLockdown() then return end -- Don't update during combat, when MRT timers are potentially running

    local noteFrame = _G["MRTNote" .. (windowName or "")]
    local text = noteFrame and noteFrame.preTimerText

	if not text then return end

	local words = {}

	for colorCode, word in text:gmatch("|c(%x%x%x%x%x%x%x%x)(.-)|r") do -- match all color coded phrases
		if not words[word] then
			words[word] = { 
				colorCode = colorCode,
				translatedWord = CustomNames.Get(word)
			}
		end

		if words[word].translatedWord ~= word then
			text = text:gsub("|c%x%x%x%x%x%x%x%x" .. word .. "|r", "|c" .. words[word].colorCode .. words[word].translatedWord .. "|r")
		end
	end

	if text ~= noteFrame.text:GetText() then
   		noteFrame.text:SetText(text)
	end
end

local function UpdateMRTBars(unit)
    if not C_AddOns.IsAddOnLoaded("CustomNames_MRT") then return end

    if unit then
        for bar in pairs(bars) do
            local barUnit = bar.data and bar.data.name
    
            if barUnit and UnitIsUnit(barUnit, unit) then
                bar:UpdateText()
            end
        end
    else -- Update all bars
        for bar in pairs(bars) do
            bar:UpdateText()
        end
    end
end

local function Update(unit)
    if not CustomNames then return end
    
    UpdateElvUI()
    UpdateMRTNote()
    UpdateMRTNote("Personal")
    UpdateMRTBars(unit)
end

local function Enable()
	LiquidUpdaterSaved.settings.nicknames.CustomNames = true

    Update()
end

local function Disable()
	LiquidUpdaterSaved.settings.nicknames.CustomNames = false

    Update()
end

local function Init()
    if not CustomNames then return end

    local CN_Get = CustomNames.Get
    local CN_UnitName = CustomNames.UnitName
    local CN_UnitFullName = CustomNames.UnitFullName
    local CN_UnitNameUnmodified = CustomNames.UnitNameUnmodified
    local CN_GetUnitName = CustomNames.GetUnitName

    if CN_Get then
        CustomNames.Get = function(name)
            local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.CustomNames and AuraUpdater:HasNickname(name)

            if useNicknameFunction then
                return AuraUpdater:GetNickname(name)
            else
                return CN_Get(name)
            end
        end
    end
    
    if CN_UnitName then
        CustomNames.UnitName = function(unit)
            local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.CustomNames and AuraUpdater:HasNickname(unit)

            if useNicknameFunction then
                local name, realm = UnitName(unit)

				if not name then return end

				return AuraUpdater:GetNickname(unit), realm
            else
                return CN_UnitName(unit)
            end
        end
    end

    if CN_UnitFullName then
        CustomNames.UnitFullName = function(unit)
            local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.CustomNames and AuraUpdater:HasNickname(unit)

            if useNicknameFunction then
                local name, realm = UnitFullName(unit)

				if not name then return end

				return AuraUpdater:GetNickname(unit) or name, realm
            else
                return CN_UnitFullName(unit)
            end
        end
    end

    if CN_UnitNameUnmodified then
        CustomNames.UnitNameUnmodified = function(unit)
            local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.CustomNames and AuraUpdater:HasNickname(unit)

            if useNicknameFunction then
                local name, realm = UnitNameUnmodified(unit)

				if not name then return end

				return AuraUpdater:GetNickname(unit), realm
            else
                return CN_UnitNameUnmodified(unit)
            end
        end
    end

    if CN_GetUnitName then
        CustomNames.GetUnitName = function(unit, showServerName)
            local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.CustomNames and AuraUpdater:HasNickname(unit)

            if useNicknameFunction then
                if not UnitIsPlayer(unit) then
					return GetUnitName(unit, showServerName)
				end
	
				local nameRealm = GetUnitName(unit, showServerName)
				local suffix = nameRealm:match(".+(%s%(%*%))") or nameRealm:match(".+(%-.+)") or ""
	
				return string.format("%s%s", AuraUpdater:GetNickname(unit), suffix)
            else
                return CN_GetUnitName(unit, showServerName)
            end
        end
    end

    if GMRT then
        GMRT.F:RegisterCallback(
            "RaidCooldowns_Bar_Created",
            function(_, bar)
                bars[bar] = true
            end
        )
    end
end

LUP.nicknameFunctions["CustomNames"] = {
    Enable = Enable,
    Disable = Disable,
    Update = Update,
    Init = Init
}