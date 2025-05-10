local _, LRP = ...

local instanceType = 2
local instance = 2
local encounter = 1

local encounterStart = 60 * 3 + 36.6

local phases = {}

local events = {
    -- Underhanded Track-tics
    {
        event = "SPELL_CAST_START",
        value = 429093,
        color = {212/255, 107/255, 66/255},
        show = true,
        entries = {
            {60 * 3 + 51.4, 15},
            {60 * 4 + 24.6, 15},
            {60 * 5 + 11.6, 15},
            {60 * 5 + 43.9, 15},
            {60 * 6 + 30.9, 15},
        }
    },

    -- Reckless Charge
    {
        event = "SPELL_CAST_START",
        value = 422122,
        color = {232/255, 188/255, 235/255},
        show = true,
        entries = {
            {60 * 4 +  4.8, 5},
            {60 * 4 + 41.0, 5},
            {60 * 5 + 16.2, 5},
            {60 * 5 + 52.7, 5},
            {60 * 6 + 32.7, 5},
        }
    },

    -- Luring Candleflame
    {
        event = "SPELL_CAST_START",
        value = 423693,
        color = {240/255, 34/255, 54/255},
        show = true,
        entries = {
            {60 * 3 + 47.9, 10},
            {60 * 4 + 26.8, 10},
            {60 * 5 +  5.7, 10},
            {60 * 5 + 45.7, 10},
            {60 * 6 + 24.6, 10},
        }
    },

    -- Rock Buster
    {
        event = "SPELL_CAST_SUCCESS",
        value = 422246,
        color = {181/255, 140/255, 100/255},
        show = true,
        entries = {
            {60 * 3 + 40.5, 1.5},
            {60 * 3 + 53.9, 1.5},
            {60 * 4 + 13.3, 1.5},
            {60 * 4 + 26.6, 1.5},
            {60 * 4 + 48.5, 1.5},
            {60 * 5 +  5.5, 1.5},
            {60 * 5 + 24.9, 1.5},
            {60 * 5 + 38.3, 1.5},
            {60 * 6 +  2.6, 1.5},
            {60 * 6 + 15.9, 1.5},
            {60 * 6 + 29.3, 1.5},
            {60 * 6 + 42.7, 1.5},
            {60 * 6 + 56.0, 1.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
    LRP.timelineData[instanceType][instance].encounters[encounter][2].warning = "The timings on this boss have some variance to them. Don't count on the timeline being accurate every time."
end