local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 2

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 349954, -- Purification Protocol
        count = 1,
        name = "Achillite",
        shortName = "Achillite"
    },
    {
        event = "SPELL_CAST_START",
        value = 350101, -- Chains of Damnation
        count = 1,
        name = "Venza",
        shortName = "Venza"
    },
}

local alcruuxStart = 60 * 10 + 50.8 -- Encounter start
local alcruux = {
    -- Grip of Hunger
    {
        event = "SPELL_CAST_START",
        value = 349663,
        color = {237/255, 24/255, 134/255},
        show = true,
        entries = {
            {60 * 11 +  1.8, 4},
            {60 * 11 + 24.5, 4},
            {60 * 11 + 53.7, 4},
            {60 * 12 + 24.0, 4},
        }
    },

    -- Grand Consumption
    {
        event = "SPELL_CAST_START",
        value = 349797,
        color = {182/255, 85/255, 242/255},
        show = true,
        entries = {
            {60 * 11 + 14.9, 6},
            {60 * 11 + 44.5, 6},
            {60 * 12 + 14.5, 6},
        }
    },
}

local achilliteStart = 60 * 12 + 9.6 -- First Purification Protocol
local achillite = {
    -- Venting Protocol
    {
        event = "SPELL_CAST_SUCCESS",
        value = 349987,
        color = {159/255, 237/255, 219/255},
        show = true,
        entries = {
            {60 * 12 + 28.1, 4},
            {60 * 12 + 54.9, 4},
            {60 * 13 + 21.6, 4},
        }
    },

    -- Purification Protocol
    {
        event = "SPELL_CAST_SUCCESS",
        value = 349954,
        color = {50/255, 150/255, 255/255},
        show = true,
        entries = {
            {60 * 12 +  9.6, 6},
            {60 * 12 + 33.9, 6},
            {60 * 13 +  0.6, 6},
            {60 * 13 + 27.4, 6},
        }
    },

    -- Flagellation Protocol
    {
        event = "SPELL_CAST_SUCCESS",
        value = 349934,
        color = {191/255, 145/255, 88/255},
        show = true,
        entries = {
            {60 * 12 + 18.8, 5},
            {60 * 12 + 41.9, 5},
            {60 * 13 +  5.0, 5},
            {60 * 13 + 30.5, 5},
        }
    },
}

local venzaStart = 60 * 12 + 48.1 -- First Chains of Damnation
local venza = {
    -- Whirling Annihilation
    {
        event = "SPELL_CAST_START",
        value = 350086,
        color = {115/255, 110/255, 96/255},
        show = true,
        entries = {
            {60 * 13 +  0.2, 3},
            {60 * 13 + 30.7, 3},
            {60 * 14 +  0.7, 3},
            {60 * 14 + 31.1, 3},
            {60 * 15 +  1.4, 3},
        }
    },

    -- Chains of Damnation
    {
        event = "SPELL_CAST_START",
        value = 350101,
        color = {80/255, 135/255, 94/255},
        show = true,
        entries = {
            {60 * 12 + 48.1, 2},
            {60 * 13 + 10.0, 2},
            {60 * 13 + 40.4, 2},
            {60 * 14 + 10.4, 2},
            {60 * 14 + 40.8, 2},
            {60 * 15 + 11.1, 2},
        }
    },
}

local events = {}

LRP:AddTimeToTimeline(alcruux, -alcruuxStart)
LRP:MergeTimeline(alcruux, events)

LRP:AddTimeToTimeline(achillite, -achilliteStart)
LRP:AddTimeToTimeline(achillite, 100)
LRP:MergeTimeline(achillite, events)

LRP:AddTimeToTimeline(venza, -venzaStart)
LRP:AddTimeToTimeline(venza, 190)
LRP:MergeTimeline(venza, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end