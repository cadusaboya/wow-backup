local _, LRP = ...

local instanceType = 2
local instance = 2
local encounter = 4

local encounterStart = 60 * 32 + 57.2

local phases = {
    {
        event = "SPELL_AURA_REMOVED",
        value = 428266, -- Eternal Darkness
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 428266, -- Eternal Darkness
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 428266, -- Eternal Darkness
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 428266, -- Eternal Darkness
        count = 4,
        name = "Rotation 5",
        shortName = "R5"
    }
}

local events = {
    -- Eternal Darkness
    {
        event = "SPELL_AURA_APPLIED",
        value = 428266,
        color = {237/255, 26/255, 68/255},
        show = true,
        entries = {
            {60 * 33 + 31.4, 4},
            {60 * 34 + 34.6, 4},
            {60 * 35 + 37.8, 4},
            {60 * 36 + 44.7, 4},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 428266,
        show = false,
        entries = {
            {60 * 33 + 35.4},
            {60 * 34 + 38.6},
            {60 * 35 + 41.8},
            {60 * 36 + 48.7},
        }
    },

    -- Call Darkspawn
    {
        event = "SPELL_CAST_SUCCESS",
        value = 427157,
        color = {59/255, 130/255, 217/255},
        show = true,
        entries = {
            {60 * 33 + 23.6, 2},
            {60 * 34 + 14.6, 2},
            {60 * 35 +  2.0, 2},
            {60 * 35 + 49.4, 2},
            {60 * 36 + 36.8, 2},
        }
    },

    -- Umbral Slash
    {
        event = "SPELL_CAST_SUCCESS",
        value = 427025,
        color = {203/255, 66/255, 245/255},
        show = true,
        entries = {
            {60 * 33 + 17.5, 5},
            {60 * 33 + 47.9, 5},
            {60 * 34 + 18.3, 5},
            {60 * 34 + 48.7, 5},
            {60 * 35 + 19.0, 5},
            {60 * 35 + 53.0, 5},
            {60 * 36 + 23.4, 5},
            {60 * 36 + 56.2, 5},
        }
    },

    -- Shadowblast
    {
        event = "SPELL_CAST_SUCCESS",
        value = 427011,
        color = {133/255, 69/255, 245/255},
        show = true,
        entries = {
            {60 * 33 +  7.8, 6},
            {60 * 33 + 38.1, 6},
            {60 * 34 +  8.5, 6},
            {60 * 34 + 40.2, 6},
            {60 * 35 + 10.5, 6},
            {60 * 35 + 43.3, 6},
            {60 * 36 + 13.7, 6},
            {60 * 36 + 50.2, 6},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end