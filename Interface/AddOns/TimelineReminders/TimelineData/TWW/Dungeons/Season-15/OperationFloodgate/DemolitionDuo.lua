local _, LRP = ...

local instanceType = 2
local instance = 4
local encounter = 2

local encounterStart = 60 * 16 + 44.2

local phases = {}

local keezaRotation = {
    -- Big Bada BOOM!
    {
        event = "SPELL_CAST_START",
        value = 460867,
        color = {123/255, 107/255, 194/255},
        show = true,
        entries = {
            {60 * 16 + 59.3, 2},
        }
    },

    -- B.B.B.F.G.
    {
        event = "SPELL_CAST_START",
        value = 1217653,
        color = {123/255, 107/255, 194/255},
        show = true,
        entries = {
            {60 * 16 + 51.9, 3.5},
            {60 * 17 + 11.4, 3.5},
        }
    },

    -- Kinetic Explosive Shot
    {
        event = "SPELL_CAST_START",
        value = 473690,
        color = {123/255, 107/255, 194/255},
        show = true,
        entries = {
            {60 * 17 +  3.1, 2},
            {60 * 17 + 23.8, 2},
        }
    },
}

local brontRotation = {
    -- Barreling Charge
    {
        event = "SPELL_CAST_START",
        value = 459779,
        color = {123/255, 107/255, 194/255},
        show = true,
        entries = {
            {60 * 17 +  8.9, 3.5},
            {60 * 17 + 14.4, 3.5},
            {60 * 17 + 20.3, 3.5},
        }
    },

    -- Wallop
    {
        event = "SPELL_CAST_START",
        value = 459799,
        color = {123/255, 107/255, 194/255},
        show = true,
        entries = {
            {60 * 16 + 49.9, 1.5},
            {60 * 17 +  6.9, 1.5},
        }
    },
}

local events = {
    -- Big Bada BOOM!
    {
        event = "SPELL_CAST_START",
        value = 460867,
        color = {115/255, 114/255, 106/255},
        show = true,
        entries = {
        }
    },

    -- B.B.B.F.G.
    {
        event = "SPELL_CAST_START",
        value = 1217653,
        color = {240/255, 187/255, 74/255},
        show = true,
        entries = {
        }
    },

    -- Kinetic Explosive Shot
    {
        event = "SPELL_CAST_START",
        value = 473690,
        color = {109/255, 235/255, 237/255},
        show = true,
        entries = {
        }
    },

    -- Barreling Charge
    {
        event = "SPELL_CAST_START",
        value = 459779,
        color = {219/255, 76/255, 33/255},
        show = true,
        entries = {
        }
    },

    -- Wallop
    {
        event = "SPELL_CAST_START",
        value = 459799,
        color = {156/255, 119/255, 87/255},
        show = true,
        entries = {
        }
    },
}

LRP:AddTimeToTimeline(keezaRotation, -encounterStart)
LRP:RepeatTimeline(keezaRotation, 41, 6)
LRP:MergeTimeline(keezaRotation, events)

LRP:AddTimeToTimeline(brontRotation, -encounterStart)
LRP:RepeatTimeline(brontRotation, 41, 6)
LRP:MergeTimeline(brontRotation, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end