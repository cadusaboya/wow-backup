local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 3

local encounterStart = 60 * 19 + 29.6

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 4,
        name = "Rotation 5",
        shortName = "R5"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 5,
        name = "Rotation 6",
        shortName = "R6"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 6,
        name = "Rotation 7",
        shortName = "R7"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 7,
        name = "Rotation 8",
        shortName = "R8"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 8,
        name = "Rotation 9",
        shortName = "R9"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340, -- Anima Fountain
        count = 9,
        name = "Rotation 10",
        shortName = "R10"
    },
}

local events = {
    -- Anima Fountain
    {
        event = "SPELL_CAST_START",
        value = 329340,
        color = {209/255, 31/255, 58/255},
        show = true,
        entries = {
            {60 * 19 + 50.3, 2},
            {60 * 20 + 13.0, 2},
            {60 * 20 + 36.1, 2},
            {60 * 20 + 59.1, 2},
            {60 * 21 + 22.6, 2},
            {60 * 21 + 45.7, 2},
            {60 * 22 + 11.3, 2},
            {60 * 22 + 34.3, 2},
            {60 * 22 + 57.4, 2},
            {60 * 23 + 20.4, 2},
        }
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329340,
        show = false,
        entries = {
            {60 * 19 + 52.3, 2},
            {60 * 20 + 15.0, 2},
            {60 * 20 + 38.1, 2},
            {60 * 21 +  1.1, 2},
            {60 * 21 + 24.6, 2},
            {60 * 21 + 47.7, 2},
            {60 * 22 + 13.3, 2},
            {60 * 22 + 36.3, 2},
            {60 * 22 + 59.4, 2},
            {60 * 23 + 22.4, 2},
        }
    },

    -- Unstable Anima
    {
        event = "SPELL_CAST_START",
        value = 1236512,
        color = {50/255, 150/255, 255/255},
        show = true,
        entries = {
            {60 * 19 + 40.6, 14},
            {60 * 19 + 56.0, 14},
            {60 * 20 + 15.4, 14},
            {60 * 20 + 31.2, 14},
            {60 * 20 + 47.4, 14},
            {60 * 21 +  3.2, 14},
            {60 * 21 + 19.0, 14},
            {60 * 21 + 34.8, 14},
            {60 * 21 + 50.6, 14},
            {60 * 22 +  6.4, 14},
            {60 * 22 + 22.2, 14},
            {60 * 22 + 38.0, 14},
            {60 * 22 + 55.0, 14},
            {60 * 23 + 10.7, 14},
        }
    },

    -- Spectral Procession
    {
        value = 323597,
        color = {212/255, 215/255, 217/255},
        show = true,
        entries = {
            {60 * 19 + 47.9, 2},
            {60 * 20 +  8.2, 2},
            {60 * 20 + 29.2, 2},
            {60 * 20 + 51.1, 2},
            {60 * 21 + 11.7, 2},
            {60 * 21 + 32.3, 2},
            {60 * 21 + 55.5, 2},
            {60 * 22 + 16.1, 2},
            {60 * 22 + 36.8, 2},
            {60 * 22 + 59.8, 2},
        }
    },

    -- Anima Bolt
    {
        event = "SPELL_CAST_START",
        value = 323538,
        color = {250/255, 105/255, 243/255},
        show = true,
        entries = {
            {60 * 19 + 35.8, 3},
            {60 * 19 + 44.3, 3},
            {60 * 19 + 52.8, 3},

            {60 * 20 +  0.9, 3},
            {60 * 20 +  9.4, 3},
            {60 * 20 + 17.9, 3},
            {60 * 20 + 23.9, 3},
            {60 * 20 + 32.5, 3},
            {60 * 20 + 40.2, 3},
            {60 * 20 + 48.6, 3},
            {60 * 20 + 55.5, 3},

            {60 * 21 +  4.4, 3},
            {60 * 21 + 12.5, 3},
            {60 * 21 + 20.2, 3},
            {60 * 21 + 27.5, 3},
            {60 * 21 + 36.0, 3},
            {60 * 21 + 42.9, 3},
            {60 * 21 + 51.8, 3},

            {60 * 22 +  0.3, 3},
            {60 * 22 +  7.6, 3},
            {60 * 22 + 17.3, 3},
            {60 * 22 + 23.4, 3},
            {60 * 22 + 30.7, 3},
            {60 * 22 + 39.2, 3},
            {60 * 22 + 45.2, 3},
            {60 * 22 + 52.5, 3},

            {60 * 23 +  1.0, 3},
            {60 * 23 +  9.5, 3},
            {60 * 23 + 16.8, 3},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
    LRP.timelineData[instanceType][instance].encounters[encounter][2].warning = "The timings on this fight are fairly inconsistent.|n|nDon't rely on the timeline being exact."
end