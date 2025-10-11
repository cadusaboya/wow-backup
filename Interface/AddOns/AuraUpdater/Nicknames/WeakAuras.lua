local _, LUP = ...

local function Update() end

local function Enable()
	LiquidUpdaterSaved.settings.nicknames.WeakAuras = true
end

local function Disable()
	LiquidUpdaterSaved.settings.nicknames.WeakAuras = false
end

local function Init()
	if not WeakAuras then return end

	local WA_GetName = WeakAuras.GetName
	local WA_UnitName = WeakAuras.UnitName
	local WA_GetUnitName = WeakAuras.GetUnitName
	local WA_UnitFullName = WeakAuras.UnitFullName

	if WA_GetName then
		WeakAuras.GetName = function(name)
			if not name then return end

			local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.WeakAuras and AuraUpdater:HasNickname(name)

			if useNicknameFunction then
				return AuraUpdater:GetNickname(name)
			else
				return WA_GetName(name)
			end
		end
	end

	if WA_UnitName then
		WeakAuras.UnitName = function(unit)
			if not unit then return end

			local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.WeakAuras and AuraUpdater:HasNickname(unit)

			if useNicknameFunction then
				local name, realm = UnitName(unit)

				if not name then return end

				return AuraUpdater:GetNickname(unit), realm
			else
				return WA_UnitName(unit)
			end
		end
	end

	if WA_GetUnitName then
		WeakAuras.GetUnitName = function(unit, showServerName)
			if not unit then return end

			local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.WeakAuras and AuraUpdater:HasNickname(unit)

			if useNicknameFunction then
				if not UnitIsPlayer(unit) then
					return GetUnitName(unit, showServerName)
				end
	
				local name = UnitNameUnmodified(unit)
				local nameRealm = GetUnitName(unit, showServerName)
				local suffix = nameRealm:match(".+(%s%(%*%))") or nameRealm:match(".+(%-.+)") or ""
	
				return string.format("%s%s", AuraUpdater:GetNickname(unit) or name, suffix)
			else
				return WA_GetUnitName(unit, showServerName)
			end
		end
	end

	if WA_UnitFullName then
		WeakAuras.UnitFullName = function(unit)
			if not unit then return end

			local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.WeakAuras and AuraUpdater:HasNickname(unit)

			if useNicknameFunction then
				local name, realm = UnitFullName(unit)

				if not name then return end

				return AuraUpdater:GetNickname(unit) or name, realm
			else
				return WA_UnitFullName(unit)
			end
		end
	end
end

LUP.nicknameFunctions["WeakAuras"] = {
    Enable = Enable,
    Disable = Disable,
    Update = Update,
    Init = Init
}
