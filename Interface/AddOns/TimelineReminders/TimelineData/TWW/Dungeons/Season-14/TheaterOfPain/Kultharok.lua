local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 4

local encounterStart = 60 * 18 + 7.9

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 474298, -- Draw Soul
        count = 2
    }
}

local rotation = {
    -- Draw Soul
    {
        event = "SPELL_CAST_SUCCESS",
        value = 474298,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 18 + 37.0, 8},
        }
    },

    -- Death Spiral
    {
        event = "SPELL_CAST_START",
        value = 1215787,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 18 + 43.9, 2},
        }
    },

    -- Well of Darkness
    {
        event = "SPELL_CAST_START",
        value = 1223803,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 18 + 47.6, 3},
            {60 * 19 + 10.6, 3},
        }
    },

    -- Necrotic Eruption
    {
        event = "SPELL_CAST_START",
        value = 474087,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 18 + 53.6, 3},
            {60 * 19 + 14.4, 3},
        }
    },
}

local events = {
    -- Draw Soul
    {
        event = "SPELL_CAST_SUCCESS",
        value = 474298,
        color = {235/255, 30/255, 68/255},
        show = true,
        entries = {
        }
    },

    -- Death Spiral
    {
        event = "SPELL_CAST_START",
        value = 1215787,
        color = {77/255, 209/255, 143/255},
        show = true,
        entries = {
            {60 * 18 + 17.2, 2},
        }
    },

    -- Well of Darkness
    {
        event = "SPELL_CAST_START",
        value = 1223803,
        color = {185/255, 70/255, 235/255},
        show = true,
        entries = {
            {60 * 18 + 19.6, 3},
        }
    },

    -- Necrotic Eruption
    {
        event = "SPELL_CAST_START",
        value = 474087,
        color = {214/255, 185/255, 118/255},
        show = true,
        entries = {
            {60 * 18 + 24.5, 3},
        }
    },
}

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 53.5, 5, phases)
LRP:MergeTimeline(rotation, events)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end