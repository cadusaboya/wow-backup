local _, LRP = ...

local instanceType = 2
local instance = 3
local encounter = 2

local encounterStart = 60 * 17 + 43.3

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 422969, -- Vindictive Wrath
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 422969, -- Vindictive Wrath
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 422969, -- Vindictive Wrath
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
}

local events = {
    -- Vindictive Wrath
    {
        event = "SPELL_AURA_APPLIED",
        value = 422969,
        color = {230/255, 25/255, 70/255},
        show = true,
        entries = {
            {60 * 18 + 21.9, 20},
            {60 * 19 + 31.2, 20},
            {60 * 20 + 40.4, 20},
        }
    },

    -- Hammer of Purity
    {
        event = "SPELL_CAST_START",
        value = 423062,
        color = {240/255, 240/255, 175/255},
        show = true,
        entries = {
            {60 * 17 + 51.5, 2},
            {60 * 18 + 26.7, 2},
            {60 * 19 +  2.0, 2},
            {60 * 19 + 37.2, 2},
            {60 * 20 + 12.4, 2},
            {60 * 20 + 47.6, 2},
            {60 * 21 + 22.9, 2},
        }
    },

    -- Burning Light
    {
        event = "SPELL_CAST_START",
        value = 423051,
        color = {68/255, 137/255, 207/255},
        show = true,
        entries = {
            {60 * 18 + 13.3, 3},
            {60 * 18 + 47.0, 3},
            {60 * 19 + 20.2, 3},
            {60 * 19 + 54.2, 3},
            {60 * 20 + 28.2, 3},
            {60 * 21 +  2.2, 3},
        }
    },

    -- Sacrificial Pyre
    {
        event = "SPELL_CAST_START",
        value = 446368,
        color = {230/255, 201/255, 76/255},
        show = true,
        entries = {
            {60 * 17 + 58.8, 5},
            {60 * 18 + 32.8, 5},
            {60 * 19 +  6.9, 5},
            {60 * 19 + 40.8, 5},
            {60 * 20 + 14.8, 5},
            {60 * 20 + 50.1, 5},
            {60 * 21 + 25.3, 5},
        }
    },

    -- Castigator's Shield
    {
        value = 423015,
        color = {222/255, 115/255, 53/255},
        show = true,
        entries = {
            {60 * 18 +  6.5, 1},
            {60 * 18 + 40.1, 1},
            {60 * 19 + 14.1, 1},
            {60 * 19 + 48.1, 1},
            {60 * 20 + 22.1, 1},
            {60 * 20 + 56.1, 1},
            {60 * 21 + 31.4, 1},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end