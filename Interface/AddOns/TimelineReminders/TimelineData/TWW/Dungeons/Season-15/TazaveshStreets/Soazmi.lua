local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 5

local encounterStart = 60 * 35 + 44.5

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 1248209, -- Phase Slash
        count = 4
    }
}

local events = {
    -- Double Technique
    {
        event = "SPELL_CAST_SUCCESS",
        value = 1245669,
        color = {250/255, 35/255, 78/255},
        show = true,
        entries = {
            {60 * 36 + 33.8, 8}
        }
    },

    -- Shuri
    {
        event = "SPELL_CAST_SUCCESS",
        value = 1245579,
        color = {242/255, 227/255, 143/255},
        show = true,
        entries = {
            {60 * 35 + 56.2, 12},
            {60 * 36 + 16.0, 12},
        }
    },

    -- Phase Slash
    {
        event = "SPELL_CAST_START",
        value = 1248209,
        color = {180/255, 96/255, 219/255},
        show = true,
        entries = {
            {60 * 35 + 52.5, 1},
            {60 * 36 +  9.5, 1},
            {60 * 36 + 29.0, 1},
        }
    },

    -- Divide
    {
        event = "SPELL_CAST_START",
        value = 1245634,
        color = {235/255, 210/255, 52/255},
        show = true,
        entries = {
            {60 * 36 + 21.6, 2},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 64, 4, phases)

-- Remove Divides past the second one
events[4].entries[3] = nil
events[4].entries[4] = nil
events[4].entries[5] = nil

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end