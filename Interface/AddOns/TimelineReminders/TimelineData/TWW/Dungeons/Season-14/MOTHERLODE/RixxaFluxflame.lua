local _, LRP = ...

local instanceType = 2
local instance = 8
local encounter = 3

local encounterStart = 60 * 17 + 38.2

local phases = {}

local events = {
    -- Gushing Catalyst
    {
        event = "SPELL_CAST_SUCCESS",
        value = 275992,
        color = {240/255, 177/255, 41/255},
        show = true,
        entries = {
            {60 * 17 + 41.2, 3}
        }
    },

    -- Azerite Catalyst
    {
        event = "SPELL_CAST_SUCCESS",
        value = 270042,
        color = {227/255, 120/255, 43/255},
        show = true,
        entries = {
            {60 * 17 + 50.8, 4}
        }
    },

    -- Propellant Blast
    {
        event = "SPELL_CAST_START",
        value = 259940,
        color = {83/255, 195/255, 230/255},
        show = true,
        entries = {
            {60 * 18 +  0.2, 3.5},
            {60 * 18 + 11.3, 3.5},
            {60 * 18 + 22.2, 3.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 53, 5)

for i = 1, 5 do
    table.insert(
        phases,
        {
            event = "SPELL_CAST_SUCCESS",
            value = 275992, -- Gushing Catalyst
            count = i + 1,
            name = string.format("Rotation %d", i + 1),
            shortName = string.format("R%d", i + 1),
        }
    )
end

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end