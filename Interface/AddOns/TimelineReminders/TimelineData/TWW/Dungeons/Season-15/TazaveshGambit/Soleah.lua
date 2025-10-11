local _, LRP = ...

local instanceType = 2
local instance = 8
local encounter = 3

local phases = {}

local phase1Start = 60 * 23 + 53.7
local phase1 = {
    -- Summon Assassins
    {
        event = "SPELL_CAST_START",
        value = 351124,
        color = {191/255, 185/255, 145/255},
        show = true,
        entries = {
            {60 * 23 + 59.4, 2},
            {60 * 24 + 41.9, 2},
            {60 * 25 + 23.2, 2},
        }
    },

    -- Hyperlight Spark
    {
        event = "SPELL_CAST_START",
        value = 350796,
        color = {237/255, 114/255, 134/255},
        show = true,
        entries = {
            {60 * 24 +  5.5, 1.5},
            {60 * 24 + 21.3, 1.5},
            {60 * 24 + 37.1, 1.5},
            {60 * 24 + 52.8, 1.5},
            {60 * 25 +  8.6, 1.5},
            {60 * 25 + 29.2, 1.5},
            {60 * 25 + 45.0, 1.5},
            {60 * 26 +  0.8, 1.5},
        }
    },

    -- Collapsing Star
    {
        event = "SPELL_CAST_SUCCESS",
        value = 353635,
        color = {213/255, 219/255, 219/255},
        show = true,
        entries = {
            {60 * 24 + 16.5, 30},
            {60 * 25 + 17.2, 30},
        }
    },

    -- Power Overwhelming
    {
        event = "SPELL_AURA_APPLIED",
        value = 351086,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 26 + 11.7, 11},
        }
    },
}


local phase2RotationStartLog = 60 * 26 + 39.0 -- Initial Power Overwhelming AURA_REMOVED
local phase2RotationInterval = 143.2
local phase2Rotation = {
    -- Power Overwhelming
    {
        event = "SPELL_AURA_APPLIED",
        value = 351086,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 27 + 44.5, 6.3},
            {60 * 28 + 56.2, 6.3},
        }
    },

    -- Collapsing Star
    {
        event = "SPELL_CAST_SUCCESS",
        value = 353635,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 27 +  6.9, 30},
            {60 * 28 + 18.6, 30},
        }
    },

    -- Energy Fragmentation
    {
        event = "SPELL_CAST_SUCCESS",
        value = 351096,
        color = {245/255, 212/255, 120/255},
        show = true,
        entries = {
            {60 * 26 + 50.4, 1},
            {60 * 26 + 51.9, 1},
            {60 * 26 + 53.4, 1},
            {60 * 26 + 54.9, 1},
            {60 * 26 + 56.4, 1},

            {60 * 27 + 29.3, 1},
            {60 * 27 + 30.8, 1},
            {60 * 27 + 32.3, 1},
            {60 * 27 + 33.8, 1},
            {60 * 27 + 35.3, 1},

            {60 * 28 + 22.7, 1},
            {60 * 28 + 24.2, 1},
            {60 * 28 + 25.7, 1},
            {60 * 28 + 27.2, 1},
            {60 * 28 + 28.7, 1},
        }
    },

    -- Hyperlight Nova
    {
        event = "SPELL_CAST_START",
        value = 351646,
        color = {247/255, 160/255, 67/255},
        show = true,
        entries = {
            {60 * 27 +  8.0, 3.5},
            {60 * 27 + 59.1, 3.5},
            {60 * 28 + 37.9, 3.5},
        }
    },
}

local events = {
    -- Power Overwhelming
    {
        event = "SPELL_AURA_APPLIED",
        value = 351086,
        color = {171/255, 63/255, 242/255},
        show = true,
        entries = {
        }
    },
}

local phase2Start = phase1[4].entries[1][1] + phase1[4].entries[1][2] - phase1Start

LRP:AddTimeToTimeline(phase1, -phase1Start)
LRP:MergeTimeline(phase1, events)

LRP:AddTimeToTimeline(phase2Rotation, phase2Start - phase2RotationStartLog)
LRP:RepeatTimeline(phase2Rotation, phase2RotationInterval, 1)
LRP:MergeTimeline(phase2Rotation, events)

-- Remove last shield
events[1].entries[#events[1].entries] = nil

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end