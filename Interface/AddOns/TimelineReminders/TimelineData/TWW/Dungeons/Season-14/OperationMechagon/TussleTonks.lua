local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 1

local encounterStart = 60 * 1 + 35.8

local phases = {}

local events = {
    -- Maximum Thrust
    {
        event = "SPELL_CAST_START",
        value = 283422,
        color = {250/255, 225/255, 60/255},
        show = true,
        entries = {
            {60 * 2 + 10.6, 3},
            {60 * 2 + 45.8, 3},
            {60 * 3 + 21.0, 3},
            {60 * 3 + 56.3, 3},
            {60 * 4 + 31.5, 3},
        }
    },

    -- Foe Flipper
    {
        event = "SPELL_CAST_START",
        value = 285152,
        color = {166/255, 156/255, 146/255},
        show = true,
        entries = {
            {60 * 1 + 41.4, 2.5},
            {60 * 1 + 57.2, 2.5},
            {60 * 2 + 25.2, 2.5},
            {60 * 2 + 41.0, 2.5},
            {60 * 3 +  0.4, 2.5},
            {60 * 3 + 16.2, 2.5},
            {60 * 3 + 35.6, 2.5},
            {60 * 3 + 51.4, 2.5},
            {60 * 4 + 10.8, 2.5},
            {60 * 4 + 26.6, 2.5},
            {60 * 4 + 46.0, 2.5},
        }
    },

    -- Ground Pound
    {
        event = "SPELL_CAST_START",
        value = 1215102,
        color = {204/255, 130/255, 78/255},
        show = true,
        entries = {
            {60 * 1 + 48.7, 3},
            {60 * 2 +  6.9, 3},
            {60 * 2 + 25.2, 3},
            {60 * 2 + 43.4, 3},
            {60 * 3 +  5.2, 3},
            {60 * 3 + 23.4, 3},
            {60 * 3 + 51.4, 3},
            {60 * 4 +  9.6, 3},
            {60 * 4 + 35.1, 3},
            {60 * 4 + 53.3, 3},
        }
    },

    -- Platinum Pummel
    {
        event = "SPELL_CAST_START",
        value = 1215065,
        color = {110/255, 180/255, 245/255},
        show = true,
        entries = {
            {60 * 1 + 42.6, 3},
            {60 * 1 + 58.4, 3},
            {60 * 2 + 15.5, 3},
            {60 * 2 + 32.5, 3},
            {60 * 2 + 50.7, 3},
            {60 * 3 + 12.5, 3},
            {60 * 3 + 30.7, 3},
            {60 * 3 + 48.0, 3},
            {60 * 4 +  3.5, 3},
            {60 * 4 + 20.5, 3},
            {60 * 4 + 42.4, 3},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
    LRP.timelineData[instanceType][instance].encounters[encounter][2].warning = "The Platinum Pummeler abilities may desync depending on when you break its Platinum Plating.|n|nThe Gnomercy 4.U. abilities are not affected by this."
end