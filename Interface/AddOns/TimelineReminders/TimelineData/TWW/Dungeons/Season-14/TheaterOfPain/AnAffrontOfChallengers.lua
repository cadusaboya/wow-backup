local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 1

local encounterStart = 60 * 0 + 18.1

local phases = {}

local events = {
    -- Mighty Smash
    {
        event = "SPELL_CAST_START",
        value = 1215741,
        color = {189/255, 145/255, 89/255},
        show = true,
        entries = {
            {60 * 0 + 29.0, 4},
            {60 * 1 + 12.7, 4},
            {60 * 1 + 56.4, 4},
            {60 * 2 + 41.3, 4},
        }
    },

    -- Mortal Strike
    {
        event = "SPELL_CAST_START",
        value = 320069,
        color = {81/255, 118/255, 219/255},
        show = true,
        entries = {
            {60 * 0 + 21.7, 1},
            {60 * 0 + 38.6, 1},
            {60 * 0 + 55.6, 1},
            {60 * 1 + 17.5, 1},
            {60 * 1 + 34.5, 1},
            {60 * 1 + 51.6, 1},
            {60 * 2 +  8.6, 1},
            {60 * 2 + 25.6, 1},
            {60 * 2 + 46.2, 1},
        }
    },

    -- Noxious Spores
    {
        event = "SPELL_CAST_SUCCESS",
        value = 320182,
        color = {160/255, 66/255, 219/255},
        show = true,
        entries = {
            {60 * 0 + 41.7, 6},
            {60 * 1 + 24.2, 6},
            {60 * 2 +  7.9, 6},
            {60 * 2 + 37.1, 6},
        }
    },

    -- Decaying Breath
    {
        event = "SPELL_CAST_START",
        value = 1215738,
        color = {119/255, 219/255, 79/255},
        show = true,
        entries = {
            {60 * 0 + 24.1, 4},
            {60 * 0 + 53.2, 4},
            {60 * 1 +  7.8, 4},
            {60 * 1 + 35.8, 4},
            {60 * 1 + 50.3, 4},
            {60 * 2 + 19.5, 4},
            {60 * 2 + 48.6, 4},
        }
    },

    -- Searing Death
    {
        event = "SPELL_CAST_SUCCESS",
        value = 333231,
        color = {16/255, 163/255, 92/255},
        show = true,
        entries = {
            {60 * 0 + 48.4, 9},
            {60 * 1 + 33.4, 9},
            {60 * 2 + 18.4, 9},
        }
    },

    -- Withering Touch
    {
        event = "SPELL_CAST_START",
        value = 1215600,
        color = {212/255, 74/255, 200/255},
        show = true,
        entries = {
            {60 * 0 + 27.7, 2},
            {60 * 0 + 45.9, 2},
            {60 * 1 +  4.2, 2},
            {60 * 1 + 22.4, 2},
            {60 * 1 + 39.4, 2},
            {60 * 1 + 56.4, 2},
            {60 * 2 + 13.4, 2},
            {60 * 2 + 30.4, 2},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end