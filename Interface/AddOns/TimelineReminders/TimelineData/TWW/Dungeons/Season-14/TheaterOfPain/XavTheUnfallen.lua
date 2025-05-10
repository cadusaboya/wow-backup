local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 3

local encounterStart = 60 * 8 + 0.1

local phases = {}

local events = {
    -- Blood and Glory
    {
        event = "SPELL_CAST_START",
        value = 320114,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 *  8 + 31.4, 2.5},
            {60 *  9 + 41.8, 2.5},
            {60 * 10 + 47.4, 2.5},
            {60 * 11 + 53.0, 2.5},
        }
    },

    -- Might of Maldraxxus
    {
        event = "SPELL_CAST_SUCCESS",
        value = 320050,
        color = {150/255, 73/255, 209/255},
        show = true,
        entries = {
            {60 *  8 + 16.8, 12},
            {60 *  8 + 56.8, 12},
            {60 *  9 + 27.2, 12},
            {60 * 10 +  2.4, 12},
            {60 * 10 + 32.8, 12},
            {60 * 11 +  8.0, 12},
            {60 * 11 + 38.3, 12},
        }
    },

    -- Oppressive Banner
    {
        event = "SPELL_CAST_SUCCESS",
        value = 331618,
        color = {65/255, 232/255, 201/255},
        show = true,
        entries = {
            {60 *  8 + 10.7, 2},
            {60 *  8 + 41.1, 2},
            {60 *  9 + 16.3, 2},
            {60 *  9 + 46.6, 2},
            {60 * 10 + 21.8, 2},
            {60 * 10 + 52.2, 2},
            {60 * 11 + 27.5, 2},
            {60 * 11 + 57.8, 2},
        }
    },

    -- Brutal Combo
    {
        event = "SPELL_CAST_SUCCESS",
        value = 320644,
        color = {105/255, 209/255, 125/255},
        show = true,
        entries = {
            {60 *  8 +  6.6, 2.5},
            {60 *  8 + 37.0, 2.5},
            {60 *  8 + 52.7, 2.5},
            {60 *  9 + 19.4, 2.5},
            {60 *  9 + 49.8, 2.5},
            {60 * 10 + 25.0, 2.5},
            {60 * 10 + 55.4, 2.5},
            {60 * 11 + 30.6, 2.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end