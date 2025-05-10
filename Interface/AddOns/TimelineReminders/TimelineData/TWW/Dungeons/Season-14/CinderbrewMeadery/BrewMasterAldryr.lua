local _, LRP = ...

local instanceType = 2
local instance = 1
local encounter = 1

local encounterStart = 60 * 4 + 51.4

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 442525, -- Happy Hour
        count = 1,
        name = "Intermission (1)",
        shortName = "Int (1)",
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 442525, -- Happy Hour
        count = 1,
        name = "Phase 1 (2)",
        shortName = "P1 (2)",
    },

    {
        event = "SPELL_AURA_APPLIED",
        value = 442525, -- Happy Hour
        count = 2,
        name = "Intermission (2)",
        shortName = "Int (2)",
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 442525, -- Happy Hour
        count = 2,
        name = "Phase 1 (3)",
        shortName = "P1 (3)",
    }
}

local events = {
    -- Happy Hour
    {
        event = "SPELL_AURA_APPLIED",
        value = 442525,
        color = {84/255, 179/255, 85/255},
        show = true,
        entries = {
            {60 * 5 + 54.9, 18},
            {60 * 7 + 11.5, 14},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 442525,
        show = false,
        entries = {
            {60 * 6 + 12.9},
            {60 * 7 + 25.5},
        }
    },

    -- Blazing Belch
    {
        event = "SPELL_CAST_START",
        value = 432198,
        color = {227/255, 64/255, 39/255},
        show = true,
        entries = {
            {60 * 5 +  5.6, 3},
            {60 * 5 + 28.3, 3},

            {60 * 6 + 30.3, 3},
            {60 * 6 + 53.4, 3},

            {60 * 7 + 43.2, 3},
            {60 * 8 +  6.3, 3},
        }
    },

    -- Throw Cinderbrew
    {
        event = "SPELL_CAST_START",
        value = 432179,
        color = {242/255, 178/255, 68/255},
        show = true,
        entries = {
            {60 * 5 +  1.5, 1.5},
            {60 * 5 + 19.8, 1.5},
            {60 * 5 + 38.0, 1.5},

            {60 * 6 + 26.6, 1.5},
            {60 * 6 + 44.8, 1.5},

            {60 * 7 + 39.6, 1.5},
            {60 * 7 + 57.8, 1.5},
            {60 * 8 + 16.0, 1.5},
        }
    },

    -- Keg Smash
    {
        event = "SPELL_CAST_START",
        value = 432229,
        color = {138/255, 108/255, 78/255},
        show = true,
        entries = {
            {60 * 4 + 56.7, 1.5},
            {60 * 5 + 10.4, 1.5},
            {60 * 5 + 24.6, 1.5},
            {60 * 5 + 40.5, 1.5},

            {60 * 6 + 21.7, 1.5},
            {60 * 6 + 36.3, 1.5},
            {60 * 6 + 50.9, 1.5},

            {60 * 7 + 34.7, 1.5},
            {60 * 7 + 49.3, 1.5},
            {60 * 8 +  3.9, 1.5},
            {60 * 8 + 18.5, 1.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end