local _, LUP = ...

local tagFuncs = {
    ["name"] = [[function(_, unitOwner)
        local useNickname = LiquidUpdaterSaved.settings.nicknames.ShadowedUnitFrames and AuraUpdater:HasNickname(unitOwner)

        if useNickname then
            return AuraUpdater:GetNickname(unitOwner)
        else
            return UnitName(unitOwner) or UNKNOWN
        end
    end]],
    ["abbrev:name"] = [[function(_, unitOwner)
        local useNickname = LiquidUpdaterSaved.settings.nicknames.ShadowedUnitFrames and AuraUpdater:HasNickname(unitOwner)

        if useNickname then
            return AuraUpdater:GetNickname(unitOwner)
        else
            local name = UnitName(unitOwner) or UNKNOWN

            return string.len(name) > 10 and ShadowUF.Tags.abbrevCache[name] or name
        end
	end]],
    ["colorname"] = [[function(_, unitOwner)
		local color = ShadowUF:GetClassColor(unitOwner)
        local useNickname = LiquidUpdaterSaved.settings.nicknames.ShadowedUnitFrames and AuraUpdater:HasNickname(unitOwner)

        if useNickname then
            local nickname = AuraUpdater:GetNickname(unitOwner)

            if( not color ) then
                return nickname
            end

            return string.format("%s%s|r", color, nickname)
        else
            local name = UnitName(unitOwner) or UNKNOWN

            if( not color ) then
                return name
            end

            return string.format("%s%s|r", color, name)
        end
	end]],
}

local function Update()
    if not ShadowUF then return end
    
    ShadowUF.Tags:Reload()
end

local function Enable()
    LiquidUpdaterSaved.settings.nicknames.ShadowedUnitFrames = true

    Update()
end

local function Disable()
    LiquidUpdaterSaved.settings.nicknames.ShadowedUnitFrames = false

    Update()
end

local function Init()
    if not ShadowUF then return end

    hooksecurefunc(
        ShadowUF,
        "OnInitialize",
        function()
            for tagName, tagFunc in pairs(tagFuncs) do
                ShadowUF.Tags.defaultTags[tagName] = tagFunc
            end
        
            Update()
        end
    )
end

LUP.nicknameFunctions["ShadowedUnitFrames"] = {
    Enable = Enable,
    Disable = Disable,
    Update = Update,
    Init = Init
}