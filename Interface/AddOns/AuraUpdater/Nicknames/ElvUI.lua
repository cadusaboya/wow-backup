local _, LUP = ...

local nicknameMethods = {}

local function Update()
    if not ElvUF then return end

    for tagName in pairs(nicknameMethods) do
        ElvUF.Tags:RefreshMethods(tagName)
    end

    -- Refresh legacy methods
    ElvUF.Tags:RefreshMethods("nickname")

    for i = 1, 12 do
        ElvUF.Tags:RefreshMethods("nickname-len" .. i)
    end
end

local function Enable()
    LiquidUpdaterSaved.settings.nicknames.ElvUI = true

    Update()
end

local function Disable()
    LiquidUpdaterSaved.settings.nicknames.ElvUI = false

    Update()
end

local function Init()
    if not ElvUI then return end
    if not ElvUF then return end

    local E, L = unpack(ElvUI)
    local _TAGS = ElvUF.Tags.Methods
    local NameHealthColor = ElvUF.Tags.Env.NameHealthColor
    local Translit = E.Libs.Translit
    local translitMark = '!'

    nicknameMethods = {
        ["name"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
        ["name:health"] = function(unit, _, args)
            local name = AuraUpdater:GetNickname(unit)
    
            local min, max, bco, fco = UnitHealth(unit), UnitHealthMax(unit), strsplit(':', args or '')
            local to = math.ceil(string.utf8len(name) * (min / max))
    
            local fill = NameHealthColor(_TAGS, fco, unit, '|cFFff3333')
            local base = NameHealthColor(_TAGS, bco, unit, '|cFFffffff')
    
            return to > 0 and (base .. string.utf8sub(name, 0, to) .. fill .. string.utf8sub(name, to + 1, -1)) or fill .. name
        end,
        ["name:first"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
        ["name:last"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
        ["name:veryshort"] = function(unit)
            local name = AuraUpdater:GetNickname(unit)
    
            return E:ShortenString(name, 5)
        end,
        ["name:veryshort:status"] = function(unit)
            local status = UnitIsDead(unit) and L["Dead"] or UnitIsGhost(unit) and L["Ghost"] or not UnitIsConnected(unit) and L["Offline"]
            local name = AuraUpdater:GetNickname(unit)

            if status then
                return status
            end

            return E:ShortenString(name, 5)
        end,
        ["name:veryshort:translit"] = function(unit)
            local nickname = AuraUpdater:GetNickname(unit)
            local name = Translit:Transliterate(nickname, translitMark)

            if name then
                return E:ShortenString(name, 5)
            end
        end,
        ["name:short"] = function(unit)
            local name = AuraUpdater:GetNickname(unit)
    
            return E:ShortenString(name, 10)
        end,
        ["name:short:status"] = function(unit)
            local status = UnitIsDead(unit) and L["Dead"] or UnitIsGhost(unit) and L["Ghost"] or not UnitIsConnected(unit) and L["Offline"]
            local name = AuraUpdater:GetNickname(unit)

            if status then
                return status
            end

            return E:ShortenString(name, 10)
        end,
        ["name:short:translit"] = function(unit)
            local nickname = AuraUpdater:GetNickname(unit)
            local name = Translit:Transliterate(nickname, translitMark)

            if name then
                return E:ShortenString(name, 10)
            end
        end,
        ["name:medium"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
        ["name:medium:status"] = function(unit)
            local status = UnitIsDead(unit) and L["Dead"] or UnitIsGhost(unit) and L["Ghost"] or not UnitIsConnected(unit) and L["Offline"]
            local name = AuraUpdater:GetNickname(unit)

            if status then
                return status
            end

            return name
        end,
        ["name:medium:translit"] = function(unit)
            local nickname = AuraUpdater:GetNickname(unit)
            local name = Translit:Transliterate(nickname, translitMark)

            if name then
                return E:ShortenString(name, 15)
            end
        end,
        ["name:long"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
        ["name:long:status"] = function(unit)
            local status = UnitIsDead(unit) and L["Dead"] or UnitIsGhost(unit) and L["Ghost"] or not UnitIsConnected(unit) and L["Offline"]
            local name = AuraUpdater:GetNickname(unit)

            if status then
                return status
            end

            return name
        end,
        ["name:long:translit"] = function(unit)
            local nickname = AuraUpdater:GetNickname(unit)
            local name = Translit:Transliterate(nickname, translitMark)

            if name then
                return E:ShortenString(name, 20)
            end
        end,
        ["name:abbrev"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
        ["name:abbrev:veryshort"] = function(unit)
            local name = AuraUpdater:GetNickname(unit)
    
            return E:ShortenString(name, 5)
        end,
        ["name:abbrev:short"] = function(unit)
            local name = AuraUpdater:GetNickname(unit)
    
            return E:ShortenString(name, 10)
        end,
        ["name:abbrev:medium"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
        ["name:abbrev:long"] = function(unit)
            return AuraUpdater:GetNickname(unit)
        end,
    }

    -- Save a reference to the original method, in case we want to restore them
    for tagName, NicknameMethod in pairs(nicknameMethods) do
        local OriginalMethod = _TAGS[tagName]

        if OriginalMethod then
            _TAGS[tagName] = function(unit, _, args)
                local useNicknameMethod = LiquidUpdaterSaved.settings.nicknames.ElvUI and AuraUpdater:HasNickname(unit)
    
                if useNicknameMethod then
                    return NicknameMethod(unit, _, args)
                else
                    return OriginalMethod(unit, _, args)
                end
            end
        end
    end

    -- Add nickname tags (legacy)
    E:AddTag(
        "nickname",
        "UNIT_NAME_UPDATE",
        function(unit)
            return AuraUpdater:GetNickname(unit) or ""
        end
    )

    for i = 1, 12 do
        E:AddTag(
            "nickname-len" .. i,
            "UNIT_NAME_UPDATE",
            function(unit)
                local nickname = AuraUpdater:GetNickname(unit)

                return nickname and nickname:sub(1, i) or ""
            end
        )
    end

    Update()
end

LUP.nicknameFunctions["ElvUI"] = {
    Enable = Enable,
    Disable = Disable,
    Update = Update,
    Init = Init
}