local _, LUP = ...

local bars = {}

local function Update(unit)
	if not GMRT then return end
	
	for bar in pairs(bars) do
		local barUnit = bar.data and bar.data.name

		if barUnit and UnitIsUnit(barUnit, unit) then
			bar:UpdateText()
		end
	end
end

local function UpdateAll()
	if not GMRT then return end

	for bar in pairs(bars) do
		bar:UpdateText()
	end
end

local function Enable()
	LiquidUpdaterSaved.settings.nicknames.MRT = true

	UpdateAll()
end

local function Disable()
	LiquidUpdaterSaved.settings.nicknames.MRT = false

	UpdateAll()
end

local function Init()
	if not GMRT then return end

	GMRT.F:RegisterCallback(
		"RaidCooldowns_Bar_Created",
		function(_, bar)
			bars[bar] = true
		end
	)

	-- If this is done in the same frame that MRT loads, it complains in chat
	C_Timer.After(
		0,
		function()
			if GMRT and GMRT.F then
				GMRT.F:RegisterCallback(
					"RaidCooldowns_Bar_TextName",
					function(_, _, gsubData)
						if gsubData and gsubData.name and LiquidUpdaterSaved.settings.nicknames.MRT then
							gsubData.name = AuraUpdater:GetNickname(gsubData.name) or gsubData.name
						end
					end
				)
			end
		end
	)
end

LUP.nicknameFunctions["MRT"] = {
    Enable = Enable,
    Disable = Disable,
    Update = Update,
    Init = Init
}