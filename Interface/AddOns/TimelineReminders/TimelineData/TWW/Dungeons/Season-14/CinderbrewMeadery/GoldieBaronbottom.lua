local _, LRP = ...

local instanceType = 2
local instance = 1
local encounter = 4

local encounterStart = 60 * 35 + 45.9

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 435560, -- Spread the Love!
        count = 2
    }
}

local events = {
    -- Spread the Love!
    {
        event = "SPELL_CAST_START",
        value = 435560,
        color = {235/255, 235/255, 52/255},
        show = true,
        entries = {
            {60 * 35 + 45.9, 1.5},
        }
    },

    -- Let It Hail
    {
        event = "SPELL_CAST_START",
        value = 435622,
        color = {235/255, 30/255, 116/255},
        show = true,
        entries = {
            {60 * 36 + 30.9, 9.5},
        }
    },

    -- Burning Ricochet
    {
        event = "SPELL_CAST_START",
        value = 436644,
        color = {235/255, 133/255, 30/255},
        show = true,
        entries = {
            {60 * 36 +  3.0, 5.0},
            {60 * 36 +  3.0, 5.0},
            {60 * 36 + 17.5, 5.0},
            {60 * 36 + 17.5, 5.0},
        }
    }, 

    -- Cash Cannon
    {
        event = "SPELL_CAST_START",
        value = 436592,
        color = {235/255, 212/255, 96/255},
        show = true,
        entries = {
            {60 * 35 + 54.4, 3.0},
            {60 * 36 +  9.0, 3.0},
            {60 * 36 + 23.6, 3.0},
        }
    },    
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 60.5, 5, phases)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end