local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 4

local encounterStart = 60 * 21 + 33.8

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 181089, -- Encounter Event
        count = 1,
        name = "Boss",
        shortName = "Boss"
    },

    -- Shield 1
    {
        event = "SPELL_CAST_SUCCESS",
        value = 1241023, -- Final Warning
        count = 1,
        name = "Shield 1",
        shortName = "Shield 1"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 1241023, -- Final Warning
        count = 1,
        name = "Shield 1 end",
        shortName = "End"
    },

    -- Shield 2
    {
        event = "SPELL_CAST_SUCCESS",
        value = 1241023, -- Final Warning
        count = 2,
        name = "Shield 2",
        shortName = "Shield 2"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 1241023, -- Final Warning
        count = 2,
        name = "Shield 2 end",
        shortName = "End"
    },
}

local events = {
    -- Encounter Event
    {
        event = "SPELL_CAST_SUCCESS",
        value = 181089,
        show = false,
        entries = {
            {60 * 21 + 48.8}
        }
    },

    -- Final Warning
    {
        event = "SPELL_CAST_SUCCESS",
        value = 1241023,
        color = {237/255, 228/255, 175/255},
        show = true,
        entries = {
            {60 * 22 + 23.3, 12},
            {60 * 23 +  5.3, 17.5},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 1241023,
        show = false,
        entries = {
            {60 * 22 + 35.2},
            {60 * 23 + 22.7},
        }
    },

    -- Crowd Control
    {
        event = "SPELL_CAST_SUCCESS",
        value = 350919,
        color = {141/255, 220/255, 227/255},
        show = true,
        entries = {
            {60 * 22 + 18.2, 5},
            {60 * 23 +  0.2, 5},
            {60 * 23 + 48.8, 5},
        }
    },

    -- Suppression Spark
    {
        event = "SPELL_CAST_SUCCESS",
        value = 355439,
        color = {228/255, 180/255, 237/255},
        show = true,
        entries = {
            {60 * 22 +  8.7, 6},
            {60 * 22 + 51.1, 6},
            {60 * 23 + 39.7, 6},
        }
    },

    -- Security Slam
    {
        event = "SPELL_CAST_START",
        value = 359028,
        color = {150/255, 128/255, 96/255},
        show = true,
        entries = {
            {60 * 21 + 55.3, 1.5},
            {60 * 22 + 35.4, 1.5},
            {60 * 23 + 28.3, 1.5},
            {60 * 24 +  1.1, 1.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases

    LRP.timelineData[instanceType][instance].encounters[encounter][2].warning = "The timings on this boss completely depend on when Final Warning starts and ends.|n|nDon't expect the timeline to be accurate past the first shield."
end