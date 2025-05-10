local _, LRP = ...

local instanceType = 2
local instance = 4
local encounter = 2

local encounterStart = 60 * 14 + 19.8

local phases = {
}

local rotation = {
    -- Dark Gravity
    {
        event = "SPELL_AURA_APPLIED",
        value = 425048,
        color = {252/255, 45/255, 94/255},
        show = true,
        entries = {
            {60 * 14 + 52.1, 6},
            {60 * 15 + 24.9, 6},
        }
    },

    -- Chaotic Corruption
    {
        event = "SPELL_CAST_START",
        value = 424737,
        color = {252/255, 45/255, 94/255},
        show = true,
        entries = {
            {60 * 15 +  2.2, 2},
            {60 * 15 + 35.1, 2},
        }
    },

    -- Crush Reality
    {
        event = "SPELL_CAST_START",
        value = 424958,
        color = {252/255, 45/255, 94/255},
        show = true,
        entries = {
            {60 * 14 + 58.6, 2},
            {60 * 15 + 19.2, 2},
            {60 * 15 + 39.9, 2},
        }
    },
}

local events = {
    -- Dark Gravity
    {
        event = "SPELL_AURA_APPLIED",
        value = 425048,
        color = {71/255, 29/255, 240/255},
        show = true,
        entries = {
        }
    },

    -- Chaotic Corruption
    {
        event = "SPELL_CAST_START",
        value = 424737,
        color = {143/255, 28/255, 327/255},
        show = true,
        entries = {
            {60 * 14 + 25.8, 2},
        }
    },

    -- Crush Reality
    {
        event = "SPELL_CAST_START",
        value = 424958,
        color = {228/255, 45/255, 235/255},
        show = true,
        entries = {
            {60 * 14 + 29.5, 2},
        }
    },
}

local repeatCount = 4

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 65.5, repeatCount)
LRP:MergeTimeline(rotation, events)

for i = 1, 2 * (repeatCount + 1) do
    table.insert(
        phases,
        {
            event = "SPELL_AURA_APPLIED",
            value = 425048, -- Dark Gravity
            count = i,
            name = string.format("Rotation %d", i),
            shortName = string.format("R%d", i)
        }
    )
end

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end