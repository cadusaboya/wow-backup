local _, LRP = ...

local instanceType = 2
local instance = 3
local encounter = 3

local encounterStart = 60 * 29 + 6.3

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 423682, -- Embrace the Light
        count = 1,
        name = "Intermission",
        shortName = "Int"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 423682, -- Embrace the Light
        count = 1,
        name = "Phase 2",
        shortName = "P2"
    },
}

local events = {
    -- Embrace the Light
    {
        event = "SPELL_AURA_APPLIED",
        value = 423682,
        color = {237/255, 202/255, 59/255},
        show = true,
        entries = {
            {60 * 31 + 21.9, 29},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 423682,
        show = false,
        entries = {
            {60 * 31 + 51.0},
        }
    },

    -- Inner Fire
    {
        event = "SPELL_AURA_APPLIED",
        value = 444608,
        color = {196/255, 137/255, 65/255},
        show = true,
        entries = {
            {60 * 29 + 27.4, 12},
            {60 * 29 + 51.6, 12},
            {60 * 30 + 15.9, 12},
            {60 * 30 + 41.4, 12},
            {60 * 31 +  4.4, 12},

            {60 * 32 + 13.7, 12},
            {60 * 32 + 38.0, 12},
            {60 * 33 +  2.3, 12},
            {60 * 33 + 26.6, 12},
        }
    },

    -- Blinding Light
    {
        event = "SPELL_CAST_START",
        value = 428169,
        color = {232/255, 100/255, 232/255},
        show = true,
        entries = {
            {60 * 29 + 20.5, 4},
            {60 * 29 + 44.8, 4},
            {60 * 30 +  9.0, 4},
            {60 * 30 + 34.5, 4},
            {60 * 31 +  4.9, 4},

            {60 * 32 + 14.1, 4},
            {60 * 32 + 42.1, 4},
            {60 * 33 +  6.4, 4},
            {60 * 33 + 30.6, 4},
        }
    },

    -- Purify
    {
        event = "SPELL_CAST_START",
        value = 444546,
        color = {232/255, 80/255, 53/255},
        show = true,
        entries = {
            {60 * 29 + 16.9, 3},
            {60 * 29 + 52.0, 3},
            {60 * 30 + 24.8, 3},
            {60 * 30 + 58.8, 3},

            {60 * 32 +  8.1, 3},
            {60 * 32 + 38.4, 3},
            {60 * 33 + 11.2, 3},
            {60 * 33 + 40.4, 3},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end