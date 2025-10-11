local _, LRP = ...

local instanceType = 2
local instance = 5
local encounter = 3

local encounterStart = 60 * 25 + 54.8

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 1224793, -- Whispers of Fate
        count = 4
    }
}

local events = {
    -- Eternal Weave
    {
        event = "SPELL_CAST_SUCCESS",
        value = 1236703,
        color = {235/255, 52/255, 155/255},
        show = true,
        entries = {
            {60 * 26 + 55.5, 5},
            {60 * 27 +  1.5, 5},
            {60 * 27 +  7.5, 5},
            {60 * 27 + 13.5, 5},
        }
    },

    -- Ceremonial Dagger
    {
        event = "SPELL_CAST_START",
        value = 1225174,
        color = {244/255, 179/255, 245/255},
        show = true,
        entries = {
            {60 * 26 +  2.0, 5},
            {60 * 26 + 38.4, 5},
        }
    },

    -- Dread of the Unknown
    {
        value = 1225221,
        color = {140/255, 84/255, 232/255},
        show = true,
        entries = {
            {60 * 26 + 20.2, 4},
        }
    },

    -- Whispers of Fate
    {
        event = "SPELL_CAST_START",
        value = 1224793,
        color = {78/255, 81/255, 245/255},
        show = true,
        entries = {
            {60 * 25 + 58.4, 3},
            {60 * 26 + 16.6, 3},
            {60 * 26 + 34.9, 3},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 88, 4, phases)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end