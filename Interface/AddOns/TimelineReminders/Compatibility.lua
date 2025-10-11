---@diagnostic disable: undefined-global
local addOnName, LRP = ...

local flavorToNumber = {
    Cata = 4,
	Mists = 5,
    Mainline = 10
}

local flavor = C_AddOns.GetAddOnMetadata(addOnName, "X-Flavor")
local flavorNumber = flavorToNumber[flavor]

LRP.isCata = flavorNumber == 4
LRP.isMists = flavorNumber == 5
LRP.isRetail = flavorNumber == 10
LRP.flavorNumber = flavorNumber

function LRP.GetSpellInfo(spell)
	if C_Spell and C_Spell.GetSpellInfo then
		return C_Spell.GetSpellInfo(spell)
	else
		local name, rank, iconID, castTime, minRange, maxRange, spellID, originalIconID = GetSpellInfo(spell)

		if name then
			return {
				name = name,
				iconID = iconID,
				originalIconID = originalIconID,
				castTime = castTime,
				minRange = minRange,
				maxRange = maxRange,
				spellID = spellID,
				rank = rank
			}
		end
	end
end

-- GetSpecializationInfoForClassID is bugged in MoP
-- GetSpecializationInfoByID seems to work fine, so use this workaround (provided by Buds at https://github.com/Stanzilla/WoWUIBugs/issues/730#issuecomment-2849214123)
local specsByClassID = {
	[0] = { 74, 81, 79 },
	[1] = { 71, 72, 73, 1446 },
	[2] = { 65, 66, 70, 1451 },
	[3] = { 253, 254, 255, 1448 },
	[4] = { 259, 260, 261, 1453 },
	[5] = { 256, 257, 258, 1452 },
	[6] = { 250, 251, 252, 1455 },
	[7] = { 262, 263, 264, 1444 },
	[8] = { 62, 63, 64, 1449 },
	[9] = { 265, 266, 267, 1454 },
	[10] = { 268, 270, 269, 1450 },
	[11] = { 102, 103, 104, 105, 1447 },
}

local GetSpecializationInfoForClassID = function (classID, specIndex)
	-- Regular approach (cata and retail)
	local id, name, description, icon, role = GetSpecializationInfoForClassID(classID, specIndex)

	if id then
		return id, name, description, icon, role
	end

	-- Workaround
	local specID = specsByClassID[classID][specIndex]

	if not specID then
		return nil
	end

	return GetSpecializationInfoByID(specID)
end

-- Sometimes the addon seems to load before info from GetSpecializationInfoForClassID is available
-- Cache the info, so that we can reuse it when this is the case
function LRP.GetSpecializationInfoForClassID(classID, specIndex)
	if not LiquidRemindersSaved.specializationInfoCache[classID] then
		LiquidRemindersSaved.specializationInfoCache[classID] = {}
	end

	local id, name, description, icon, role = GetSpecializationInfoForClassID(classID, specIndex)
	
	if name then
		LiquidRemindersSaved.specializationInfoCache[classID][specIndex] = { -- Update cached info
			id = id,
			name = name,
			description = description,
			icon = icon,
			role = role
		}

		return id, name, description, icon, role
	else
		local cachedInfo = LiquidRemindersSaved.specializationInfoCache[classID][specIndex]

		if not cachedInfo then return end

		return cachedInfo.id, cachedInfo.name, cachedInfo.description, cachedInfo.icon, cachedInfo.role
	end
end