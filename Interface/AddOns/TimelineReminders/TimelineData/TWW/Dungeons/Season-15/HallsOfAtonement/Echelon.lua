local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 2

local encounterStart = 60 * 16 + 1.7

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941, -- Stone Shattering Leap
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941, -- Stone Shattering Leap
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941, -- Stone Shattering Leap
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941, -- Stone Shattering Leap
        count = 4,
        name = "Rotation 5",
        shortName = "R5"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941, -- Stone Shattering Leap
        count = 5,
        name = "Rotation 6",
        shortName = "R6"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941, -- Stone Shattering Leap
        count = 6,
        name = "Rotation 7",
        shortName = "R7"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941, -- Stone Shattering Leap
        count = 7,
        name = "Rotation 8",
        shortName = "R8"
    },
}

local events = {
    -- Flesh to Stone
    {
        event = "SPELL_CAST_SUCCESS",
        value = 328206,
        color = {151/255, 176/255, 158/255},
        show = true,
        entries = {
            {60 * 16 + 23.6, 5},
            {60 * 16 + 55.6, 5},
            {60 * 17 + 24.3, 5},
            {60 * 17 + 53.4, 5},
            {60 * 18 + 25.0, 5},
            {60 * 18 + 53.3, 5},
            {60 * 19 + 26.1, 5},
            {60 * 19 + 55.3, 5},
        }
    },

    -- Stone Shattering Leap
    {
        event = "SPELL_CAST_START",
        value = 319941,
        color = {166/255, 124/255, 83/255},
        show = true,
        entries = {
            {60 * 16 + 25.1, 5},
            {60 * 16 + 57.1, 5},
            {60 * 17 + 25.8, 5},
            {60 * 17 + 54.9, 5},
            {60 * 18 + 26.5, 5},
            {60 * 18 + 54.8, 5},
            {60 * 19 + 27.6, 5},
        }
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 319941,
        show = false,
        entries = {
            {60 * 16 + 30.1, 5},
            {60 * 17 +  2.1, 5},
            {60 * 17 + 30.8, 5},
            {60 * 17 + 59.9, 5},
            {60 * 18 + 31.5, 5},
            {60 * 18 + 59.8, 5},
            {60 * 19 + 32.6, 5},
        }
    },

    -- Blood Torrent
    {
        event = "SPELL_CAST_START",
        value = 326389,
        color = {201/255, 32/255, 58/255},
        show = true,
        entries = {
            {60 * 16 +  6.7, 1.5},
            {60 * 16 + 31.8, 1.5},
            {60 * 16 + 49.2, 1.5},
            {60 * 17 +  9.5, 1.5},
            {60 * 17 + 32.5, 1.5},
            {60 * 18 +  1.6, 1.5},
            {60 * 18 + 18.7, 1.5},
            {60 * 18 + 38.1, 1.5},
            {60 * 19 +  1.5, 1.5},
            {60 * 19 + 19.7, 1.5},
            {60 * 19 + 36.7, 1.5},
        }
    },

    -- Stone Call
    {
        event = "SPELL_CAST_START",
        value = 319733,
        color = {190/255, 196/255, 196/255},
        show = true,
        entries = {
            {60 * 16 + 11.5, 1.5},
            {60 * 17 +  3.8, 1.5},
            {60 * 17 + 46.3, 1.5},
            {60 * 18 + 33.2, 1.5},
            {60 * 19 + 14.9, 1.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end