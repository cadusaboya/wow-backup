local _, LRP = ...

local instanceType = 2
local instance = 8
local encounter = 1

local encounterStart = 60 * 1 + 18.2

local phases = {  
}

local events = {
    -- Coin Magnet
    {
        event = "SPELL_AURA_APPLIED",
        value = 271903,
        color = {252/255, 186/255, 3/255},
        show = true,
        entries = {
            {60 * 2 +  0.7, 4}
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 271903,
        show = false,
        entries = {
            {60 * 2 +  4.7}
        }
    },


    -- Footbomb Launcher
    {
        event = "SPELL_AURA_APPLIED",
        value = 269493,
        color = {209/255, 157/255, 105/255},
        show = true,
        entries = {
            {60 * 1 + 37.5, 2}
        }
    },

    -- Static Pulse
    {
        event = "SPELL_CAST_SUCCESS",
        value = 262347,
        color = {96/255, 235/255, 228/255},
        show = true,
        entries = {
            {60 * 1 + 26.7, 8}
        }
    },

    -- Shocking Claw
    {
        event = "SPELL_CAST_START",
        value = 1217294,
        color = {50/255, 94/255, 227/255},
        show = true,
        entries = {
            {60 * 1 + 48.5, 4}
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 45, 4)

for i = 1, 4 do
    table.insert(
        phases,
        {
            event = "SPELL_AURA_REMOVED",
            value = 271903, -- Coin Magnet
            count = i,
            name = string.format("Rotation %d", i + 1),
            shortName = string.format("R%d", i + 1),
        }
    )
end

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end