local _, LUP = ...

local function UpdateFrame(frame, force)
	if not force and not LiquidUpdaterSaved.settings.nicknames.Blizzard then return end

	if not frame then return end
	if frame:IsForbidden() then return end
	if frame == PlayerFrame then return end

	local unit = frame.displayedUnit or frame.unit

	if unit:match("nameplate") then return end

	local nameFrame = frame.name

	if not unit then return end
	if not nameFrame then return end
	if not UnitIsPlayer(unit) then return end

	local useNicknameFunction = LiquidUpdaterSaved.settings.nicknames.Blizzard and AuraUpdater:HasNickname(unit)

	if useNicknameFunction then
		local nickname = AuraUpdater:GetNickname(unit)

		nameFrame:SetFormattedText(nickname)
	else
		local name = GetUnitName(frame.unit, true)

		nameFrame:SetFormattedText(name)
	end
end

local function UpdatePartyFrames(force)
	if not PartyFrame then return end

	for i = 1, 4 do
		local frame = PartyFrame["MemberFrame" .. i]

		UpdateFrame(frame, force)
	end
end

local function UpdateRaidFrames(force)
	if not CompactRaidFrameContainer then return end
	if not CompactRaidFrameContainer.frameUpdateList then return end
	if not CompactRaidFrameContainer.frameUpdateList.normal then return end

	for _, frameGroup in pairs(CompactRaidFrameContainer.frameUpdateList.normal) do
		if frameGroup.memberUnitFrames then
			for _, frame in pairs(frameGroup.memberUnitFrames) do
				if frame.unitExists then
					UpdateFrame(frame, force)
				end
			end
		end
	end
end

local function UpdateTargetFrame(force)
	UpdateFrame(TargetFrame, force)
end

-- Only called when enabling/disabling Blizzard nicknames
local function ForceUpdate()
	UpdatePartyFrames(true)
	UpdateRaidFrames(true)
	UpdateTargetFrame(true)
end

local function Update()
	if not LiquidUpdaterSaved.settings.nicknames.Blizzard then return end
	
	UpdatePartyFrames()
	UpdateRaidFrames()
	UpdateTargetFrame()
end

local function Enable()
	LiquidUpdaterSaved.settings.nicknames.Blizzard = true

	ForceUpdate()
end

local function Disable()
	LiquidUpdaterSaved.settings.nicknames.Blizzard = false

	ForceUpdate()
end

local function Init()
	-- Raid frames (and raid-style party frames)
	hooksecurefunc("CompactUnitFrame_UpdateName", UpdateFrame)

	-- Party frames
	if PartyFrame then
		for i = 1, 4 do
			local memberFrame = PartyFrame["MemberFrame" .. i]
			
			if memberFrame and memberFrame.name then
				hooksecurefunc(memberFrame.name, "SetText", function() UpdateFrame(memberFrame) end)
			end
		end
	end

	-- Target frame
	if TargetFrame then
		hooksecurefunc(TargetFrame.name, "SetText", function() UpdateFrame(TargetFrame) end)
	end
end

LUP.nicknameFunctions["Blizzard"] = {
    Enable = Enable,
    Disable = Disable,
    Update = Update,
    Init = Init
}

Init()