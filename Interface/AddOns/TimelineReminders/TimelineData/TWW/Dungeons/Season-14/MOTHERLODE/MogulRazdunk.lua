local _, LRP = ...

local instanceType = 2
local instance = 8
local encounter = 4

local encounterStart = 60 * 25 + 49.9

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 260189, -- Configuration: Drill
        count = 1,
        name = "Intermission",
        shortName = "Int"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 260189, -- Configuration: Drill
        count = 1,
        name = "Phase 2",
        shortName = "P2"
    }
}

local events = {
    -- Configuration: Drill
    {
        event = "SPELL_AURA_APPLIED",
        value = 260189,
        color = {224/255, 66/255, 27/255},
        show = true,
        entries = {
            {60 * 27 + 41.1, 48.1}
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 260189,
        show = false,
        entries = {
            {60 * 28 + 29.2}
        }
    },

    -- Drill Smash
    {
        event = "SPELL_CAST_START",
        value = 271456,
        color = {168/255, 156/255, 148/255},
        show = true,
        entries = {
            {60 * 27 + 58.5, 5},
            {60 * 28 +  9.4, 5},
            {60 * 28 + 20.4, 5},
        }
    },

    -- Gatling Gun
    {
        event = "SPELL_AURA_APPLIED",
        value = 260280,
        color = {160/255, 179/255, 112/255},
        show = true,
        entries = {
            {60 * 26 + 12.9, 3},
            {60 * 26 + 42.9, 3},
            {60 * 27 + 12.9, 3},

            {60 * 28 + 49.3, 3},
            {60 * 29 +  9.3, 3},
            {60 * 29 + 34.3, 3},
            {60 * 29 + 54.4, 3},
            {60 * 30 + 19.4, 3},
            {60 * 30 + 39.4, 3},
            {60 * 31 +  4.4, 3},
            {60 * 31 + 24.4, 3},
            {60 * 31 + 49.4, 3},
            {60 * 32 +  9.4, 3},
            {60 * 32 + 34.4, 3},
            {60 * 32 + 54.4, 3},
            {60 * 33 + 19.5, 3},
            {60 * 33 + 39.5, 3},
        }
    },

    -- Homing Missile
    {
        event = "SPELL_CAST_START",
        value = 260813,
        color = {65/255, 214/255, 217/255},
        show = true,
        entries = {
            {60 * 25 + 54.9, 3},
            {60 * 26 + 24.9, 3},
            {60 * 26 + 54.9, 3},
            {60 * 27 + 24.9, 3},

            {60 * 28 + 36.3, 3},
            {60 * 28 + 57.4, 3},
            {60 * 29 + 21.3, 3},
            {60 * 29 + 42.4, 3},
            {60 * 30 +  6.4, 3},
            {60 * 30 + 27.5, 3},
            {60 * 30 + 51.4, 3},
            {60 * 31 + 12.4, 3},
            {60 * 31 + 36.4, 3},
            {60 * 31 + 57.5, 3},
            {60 * 32 + 21.4, 3},
            {60 * 32 + 42.4, 3},
            {60 * 33 +  6.5, 3},
            {60 * 33 + 27.5, 3},
        }
    },

    -- Micro Missiles
    {
        value = 276229,
        color = {237/255, 195/255, 55/255},
        show = true,
        entries = {
            {60 * 25 + 57.9, 5},
            {60 * 26 + 27.4, 5},
            {60 * 26 + 57.0, 5},
            {60 * 27 + 26.1, 5},

            {60 * 28 + 43.5, 5},
            {60 * 29 + 13.9, 5},
            {60 * 29 + 42.2, 5},
            {60 * 30 + 12.2, 5},
            {60 * 30 + 40.1, 5},
            {60 * 31 +  9.3, 5},
            {60 * 31 + 38.0, 5},
            {60 * 32 +  4.3, 5},
            {60 * 32 + 27.0, 5},
            {60 * 32 + 52.9, 5},
            {60 * 33 + 19.6, 5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end