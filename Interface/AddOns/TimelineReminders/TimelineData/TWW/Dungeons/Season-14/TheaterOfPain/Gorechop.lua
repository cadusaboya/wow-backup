local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 2

local encounterStart = 60 * 25 + 14.1

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322795, -- Meat Hooks
        count = 4
    }
}

local events = {
    -- Meat Hooks
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322795,
        color = {207/255, 47/255, 23/255},
        show = true,
        entries = {
            {60 * 25 + 19.8, 10},
            {60 * 25 + 42.9, 10},
            {60 * 26 +  3.5, 10},
        }
    },

    -- Tenderizing Smash
    {
        event = "SPELL_CAST_START",
        value = 318406,
        color = {201/255, 161/255, 105/255},
        show = true,
        entries = {
            {60 * 25 + 28.3, 3},
            {60 * 25 + 47.8, 3},
            {60 * 26 +  7.2, 3},
        }
    },

    -- Hateful Strike
    {
        event = "SPELL_CAST_START",
        value = 323515,
        color = {150/255, 145/255, 138/255},
        show = true,
        entries = {
            {60 * 25 + 23.5, 1.5},
            {60 * 25 + 38.0, 1.5},
            {60 * 25 + 53.8, 1.5},
            {60 * 26 + 13.3, 1.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 60 * 1 + 4.3, 3, phases)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end