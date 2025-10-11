local _, LRP = ...

local instanceType = 2
local instance = 5
local encounter = 2

local encounterStart = 60 * 13 + 11.6

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 1219700, -- Arcane Overload
        count = 1,
        name = "Rotation 1",
        shortName = "R1"
    },
    {
        event = "SPELL_CAST_START",
        value = 1219700, -- Arcane Overload
        count = 2,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_CAST_START",
        value = 1219700, -- Arcane Overload
        count = 3,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_CAST_START",
        value = 1219700, -- Arcane Overload
        count = 4,
        name = "Rotation 4",
        shortName = "R4"
    },
}

local rotation = {
    -- Arcane Blitz
    {
        event = "SPELL_CAST_START",
        value = 1219700,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 13 + 45.7, 4},
        }
    },

    -- Arcane Overload
    {
        event = "SPELL_CAST_START",
        value = 1220511,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 13 + 50.6, 3},
        }
    },

    -- Binding Javelin
    {
        event = "SPELL_CAST_START",
        value = 1236130,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 14 + 36.8, 3},
            {60 * 14 +  3.5, 3},
        }
    },

    -- Warp Strike
    {
        value = 1227900,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 13 + 54.7, 1},
            {60 * 13 + 56.2, 1},
            {60 * 13 + 57.7, 1},

            {60 * 14 +  2.7, 1},
            {60 * 14 +  4.2, 1},
            {60 * 14 +  5.7, 1},
        }
    },

    -- Rift Claws
    {
        event = "SPELL_CAST_START",
        value = 1219482,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 14 + 30.7, 2},
            {60 * 14 + 55.0, 2},
            {60 * 14 + 21.7, 2},
        }
    },
}

local events = {
    -- Arcane Blitz
    {
        event = "SPELL_CAST_START",
        value = 1219700,
        color = {255/255, 219/255, 251/255},
        show = true,
        entries = {}
    },

    -- Arcane Overload
    {
        event = "SPELL_CAST_START",
        value = 1220511,
        color = {225/255, 82/255, 250/255},
        show = true,
        entries = {} 
    },

    -- Binding Javelin
    {
        event = "SPELL_CAST_START",
        value = 1236130,
        color = {190/255, 219/255, 136/255},
        show = true,
        entries = {
            {60 * 13 + 23.8, 3},
        }
    },

    -- Warp Strike
    {
        value = 1227900,
        color = {162/255, 145/255, 255/255},
        show = true,
        entries = {
        }
    },

    -- Rift Claws
    {
        event = "SPELL_CAST_START",
        value = 1219482,
        color = {242/255, 99/255, 70/255},
        show = true,
        entries = {
            {60 * 13 + 17.7, 2},
            {60 * 13 + 42.0, 2},
        }
    },
}

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 90, 3)
LRP:MergeTimeline(rotation, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end