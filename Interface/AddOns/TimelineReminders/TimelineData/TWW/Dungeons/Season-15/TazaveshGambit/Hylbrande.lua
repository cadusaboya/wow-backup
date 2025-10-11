local _, LRP = ...

local instanceType = 2
local instance = 8
local encounter = 1

local encounterStart = 60 * 7 + 53.5

local phases = {
    {
        event = "SPELL_AURA_REMOVED",
        value = 346766, -- Sanitizing Cycle
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 346766, -- Sanitizing Cycle
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 346766, -- Sanitizing Cycle
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
}

local rotation = {
    -- Sanitizing Cycle
    {
        event = "SPELL_AURA_APPLIED",
        value = 346766,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 8 + 34.6, 25},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 346766,
        show = false,
        entries = {
            {60 * 8 + 59.6},
        }
    },

    -- Purged by Fire
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346959,
        color = {124/255, 214/255, 222/255},
        show = true,
        entries = {
            {60 *  9 + 24.0, 6},
            {60 *  9 + 41.0, 6},
            {60 * 10 +  1.7, 6},
        }
    },

    -- Titanic Crash
    {
        event = "SPELL_CAST_START",
        value = 347094,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 9 + 23.4, 2},
            {60 * 9 + 46.5, 2},
        }
    },

    -- Purifying Burst
    {
        event = "SPELL_CAST_START",
        value = 353312,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 *  9 + 13.7, 3},
            {60 *  9 + 34.4, 3},
            {60 *  9 + 55.0, 3},
        }
    },

    -- Shearing Swings
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346116,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 *  9 + 17.4, 2.6},
            {60 *  9 + 18.3, 2.6},
            {60 *  9 + 39.2, 2.6},
            {60 *  9 + 50.2, 2.6},
            {60 * 10 +  1.1, 2.6},
        }
    },
}

local events = {
    -- Sanitizing Cycle
    {
        event = "SPELL_AURA_APPLIED",
        value = 346766,
        color = {242/255, 211/255, 194/255},
        show = true,
        entries = {
        }
    },

    -- Purged by Fire
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346959,
        color = {252/255, 186/255, 3/255},
        show = true,
        entries = {
            {60 * 8 +  7.4, 6},
            {60 * 8 + 26.9, 6},
        }
    },

    -- Titanic Crash
    {
        event = "SPELL_CAST_START",
        value = 347094,
        color = {124/255, 214/255, 222/255},
        show = true,
        entries = {
            {60 * 8 +  9.3, 2},
        }
    },

    -- Purifying Burst
    {
        event = "SPELL_CAST_START",
        value = 353312,
        color = {240/255, 205/255, 110/255},
        show = true,
        entries = {
            {60 * 7 + 59.6, 3},
            {60 * 8 + 20.2, 3},
        }
    },

    -- Shearing Swings
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346116,
        color = {245/255, 90/255, 59/255},
        show = true,
        entries = {
            {60 * 8 +  3.3, 2.6},
            {60 * 8 + 14.1, 2.6},
            {60 * 8 + 25.1, 2.6},
        }
    },
}

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 97, 2)
LRP:MergeTimeline(rotation, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end