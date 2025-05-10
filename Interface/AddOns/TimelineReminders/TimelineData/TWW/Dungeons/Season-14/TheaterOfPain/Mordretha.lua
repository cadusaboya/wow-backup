local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 5

local encounterStart = 60 * 39 + 10.2

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 339573, -- Echoes of Carnage
        count = 1,
        name = "Phase 2",
        shortName = "P2"
    }
}

local events = {
    -- Echoes of Carnage
    {
        event = "SPELL_CAST_START",
        value = 339573,
        color = {237/255, 28/255, 56/255},
        show = true,
        entries = {
            {60 * 41 +  7.7, 4},
        }
    },

    -- Grasping Rift
    {
        value = 323825,
        color = {57/255, 196/255, 124/255},
        show = true,
        entries = {
            {60 * 39 + 39.6, 6},
            {60 * 40 + 11.2, 6},
            {60 * 40 + 45.3, 6},
            {60 * 41 + 46.0, 6},
            {60 * 42 + 18.8, 6},
        }
    },

    -- Manifest Death
    {
        value = 324449,
        color = {217/255, 69/255, 217/255},
        show = true,
        entries = {
            {60 * 39 + 38.3, 6},
            {60 * 40 + 31.7, 6},
            {60 * 41 + 44.6, 6},
            {60 * 42 + 35.7, 6},
        }
    },

    -- Dark Devastation
    {
        event = "SPELL_CAST_SUCCESS",
        value = 323608,
        color = {138/255, 77/255, 196/255},
        show = true,
        entries = {
            {60 * 39 + 28.2, 4.5},
            {60 * 39 + 54.8, 4.5},
            {60 * 40 + 25.2, 4.5},
            {60 * 40 + 52.0, 4.5},
            {60 * 41 + 30.8, 4.5},
            {60 * 41 + 58.8, 4.5},
            {60 * 42 + 25.5, 4.5},
        }
    },

    -- Reaping Scythe
    {
        event = "SPELL_CAST_START",
        value = 324079,
        color = {184/255, 142/255, 97/255},
        show = true,
        entries = {
            {60 * 39 + 18.4, 2},
            {60 * 39 + 41.4, 2},
            {60 * 40 +  0.8, 2},
            {60 * 40 + 17.8, 2},
            {60 * 40 + 34.9, 2},
            {60 * 40 + 58.0, 2},
            {60 * 41 + 18.6, 2},
            {60 * 41 + 47.8, 2},
            {60 * 42 +  8.4, 2},
            {60 * 42 + 38.8, 2},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end