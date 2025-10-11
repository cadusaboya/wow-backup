local _, LUP = ...

-- Structured as:
-- addOnName = {
--     Enable = <function>,
--     Disable = <function>,
--     Update = <function>,
--     Init = <function>
-- }
LUP.nicknameFunctions = {}

local initializedNicknames = {} -- AddOns whose nicknames were initialized
local nicknameToCharacterCache = {} -- For use in GetCharacterInGroup()

-- Returns Name-Realm for a unit
-- Nicknames are always stored using Name-Realm as indices
local function RealmIncludedName(unit)
    local name, realm = UnitNameUnmodified(unit)

    if not realm then
        realm = GetNormalizedRealmName()
    end

    if not realm then return end -- Called before PLAYER_LOGIN

    return string.format("%s-%s", name, realm)
end

function LUP:UpdateNicknameForUnit(unit, nickname)
    -- Nicknames are always stored using Name-Realm as indices (even for your own characters)
    local realmIncludedName = RealmIncludedName(unit)

    if not realmIncludedName then return end

    -- Nicknames should not have leading or trailing spaces (this shouldn't be possible if set through AuraUpdater, but still)
    -- If a nickname is an empty string, set it to nil so we remove the entry from the database entirely
    nickname = nickname and strtrim(nickname)

    if nickname == "" then nickname = nil end

    -- Update nicknameToCharacterCache for use in GetCharacterInGroup()
    -- This has the potential to nil others' nicknames if two players share the same nickname, but take care of that inside GetCharacterInGroup()
    local oldNickname = LiquidUpdaterSaved.nicknames[realmIncludedName]

    if oldNickname then
        nicknameToCharacterCache[oldNickname] = nil
    end

    if nickname then
        nicknameToCharacterCache[nickname] = unit
    end

    LiquidUpdaterSaved.nicknames[realmIncludedName] = nickname

	-- Update nicknames for installed addons
	for _, functions in pairs(LUP.nicknameFunctions) do
        functions.Update(unit, realmIncludedName, oldNickname, nickname)
	end
end

function AuraUpdater:HasNickname(unit)
    if not unit then return end
    if not UnitExists(unit) then return end
    if not UnitIsPlayer(unit) then return end

    local realmIncludedName = RealmIncludedName(unit)

    if not realmIncludedName then return end
    
    return LiquidUpdaterSaved.nicknames[realmIncludedName] ~= nil
end

function AuraUpdater:GetNickname(unit)
    if not unit then return end
    if not UnitExists(unit) then return end

    if not UnitIsPlayer(unit) then
        return GetUnitName(unit)
    end

    local realmIncludedName = RealmIncludedName(unit)
    local nickname = LiquidUpdaterSaved.nicknames[realmIncludedName or ""]

    if not nickname then
        nickname = UnitNameUnmodified(unit)
    end

    local formatString = "%s"
    local classFileName = UnitClassBase(unit)

    if classFileName then
        formatString = string.format("|c%s%%s|r", RAID_CLASS_COLORS[classFileName].colorStr)
    end

    return nickname, formatString
end

-- For a given nickname, returns the character in the group that is associated with it
-- This could either be a name or an actual unit id (no guarantees)
function AuraUpdater:GetCharacterInGroup(nickname)
    local character = nicknameToCharacterCache[nickname]

    if not character then
        for unit in LUP:IterateGroupMembers() do
            local _nickname = AuraUpdater:GetNickname(unit)

            if _nickname == nickname then
                return unit
            end
        end
    end

    return character
end

-- Initialization
function LUP:InitializeNicknames()
	for addOnName, functions in pairs(LUP.nicknameFunctions) do
		if C_AddOns.IsAddOnLoaded(addOnName) and not initializedNicknames[addOnName] then
			functions.Init()

            initializedNicknames[addOnName] = true
		end
	end
end

local nicknameInitFrame = CreateFrame("Frame")

nicknameInitFrame:RegisterEvent("ADDON_LOADED")
nicknameInitFrame:SetScript(
	"OnEvent",
	function(_, _, addOnName)
		local InitFunction = LUP.nicknameFunctions[addOnName] and LUP.nicknameFunctions[addOnName].Init

		if InitFunction and not initializedNicknames[addOnName]  then
            InitFunction()

            initializedNicknames[addOnName] = true
        end

        LUP:UpdateNicknameCheckButtons()
	end
)