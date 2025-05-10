local _, LRP = ...

local instanceType = 2
local instance = 1
local encounter = 3

local encounterStart = 60 * 29 + 11.6

local phases = {

}

local events = {
    -- Fluttering Wing
    {
        event = "SPELL_AURA_APPLIED",
        value = 439524,
        color = {113/255, 201/255, 191/255},
        show = true,
        entries = {
            {60 * 29 + 35.1, 2},
            {60 * 30 +  0.1, 2},
            {60 * 30 + 25.1, 2},
            {60 * 30 + 50.1, 2},
            {60 * 31 + 17.1, 2},
            {60 * 31 + 40.1, 2},
            {60 * 32 +  5.1, 2},
            {60 * 32 + 30.1, 2},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 439524,
        show = false,
        entries = {
            {60 * 29 + 37.1, 2},
            {60 * 30 +  2.1, 2},
            {60 * 30 + 27.1, 2},
            {60 * 30 + 52.1, 2},
            {60 * 31 + 19.1, 2},
            {60 * 31 + 42.1, 2},
            {60 * 32 +  7.1, 2},
            {60 * 32 + 32.1, 2},
        }
    },

    -- Snack Time
    {
        event = "SPELL_CAST_START",
        value = 438025,
        color = {143/255, 110/255, 87/255},
        show = true,
        entries = {
            {60 * 29 + 14.6, 2},
            {60 * 29 + 47.6, 2},
            {60 * 30 + 20.6, 2},
            {60 * 30 + 53.6, 2},
            {60 * 31 + 26.6, 2},
            {60 * 31 + 59.6, 2},
            {60 * 32 + 32.7, 2},
        }
    },

    {
        event = "SPELL_CAST_START",
        value = 440134,
        color = {230/255, 102/255, 23/255},
        show = true,
        entries = {
            {60 * 29 + 21.6, 2},
            {60 * 29 + 37.6, 2},
            {60 * 29 + 53.6, 2},
            {60 * 30 +  9.6, 2},
            {60 * 30 + 27.6, 2},
            {60 * 30 + 41.6, 2},
            {60 * 30 + 57.6, 2},
            {60 * 31 + 13.6, 2},
            {60 * 31 + 29.6, 2},
            {60 * 31 + 45.6, 2},
            {60 * 32 +  1.6, 2},
            {60 * 32 + 17.6, 2},
            {60 * 32 + 34.7, 2},
        }
    },
}

for i = 1, 8 do
    table.insert(
        phases,
        {
            event = "SPELL_AURA_REMOVED",
            value = 439524, -- Fluttering Wing
            count = i,
            name = string.format("Rotation %d", i),
            shortName = string.format("R%d", i),
        }
    )
end

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end