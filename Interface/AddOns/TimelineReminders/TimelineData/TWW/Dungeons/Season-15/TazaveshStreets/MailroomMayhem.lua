local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 3

local encounterStart = 60 * 22 + 1.4

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346947, -- Unstable Goods
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346947, -- Unstable Goods
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346947, -- Unstable Goods
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346947, -- Unstable Goods
        count = 4,
        name = "Rotation 5",
        shortName = "R5"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346947, -- Unstable Goods
        count = 5,
        name = "Rotation 6",
        shortName = "R6"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346947, -- Unstable Goods
        count = 6,
        name = "Rotation 7",
        shortName = "R7"
    },
}

local events = {
    -- Unstable Goods
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346947,
        color = {240/255, 107/255, 41/255},
        show = true,
        entries = {
            {60 * 22 + 38.9, 30}
        }
    },

    -- Money Order
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346962,
        color = {237/255, 198/255, 71/255},
        show = true,
        entries = {
            {60 * 22 + 24.4, 7}
        }
    },

    -- Hazardous Liquids
    {
        event = "SPELL_CAST_SUCCESS",
        value = 346286,
        color = {50/255, 150/255, 255/255},
        show = true,
        entries = {
            {60 * 22 +  8.6, 5}
        }
    },

    -- Fan Mail
    {
        event = "SPELL_AURA_APPLIED",
        value = 346742,
        color = {209/255, 196/255, 151/255},
        show = true,
        entries = {
            {60 * 22 + 19.1, 5}
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 50, 6)

-- Remove last Unstable Goods
events[1].entries[7] = nil

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end