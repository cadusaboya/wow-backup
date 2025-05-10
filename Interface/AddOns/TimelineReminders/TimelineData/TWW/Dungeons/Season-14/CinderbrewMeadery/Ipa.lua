local _, LRP = ...

local instanceType = 2
local instance = 1
local encounter = 2

local encounterStart = 60 * 15 + 40.3

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 439365, -- Spouting Stout
        count = 2
    }
}

local events = {
    -- Spouting Stout
    {
        event = "SPELL_AURA_APPLIED",
        value = 439365,
        color = {242/255, 126/255, 36/255},
        show = true,
        entries = {
            {60 * 15 + 52.4, 8}
        }
    },

    -- Frothy
    {
        value = 442122,
        color = {190/255, 194/255, 72/255},
        show = true,
        entries = {
            {60 * 16 + 24.4, 15.4}
        }
    },

    -- Burning Fermentation
    {
        event = "SPELL_CAST_START",
        value = 439202,
        color = {242/255, 178/255, 68/255},
        show = true,
        entries = {
            {60 * 16 + 15.5, 2}
        }
    },

    -- Bottoms Uppercut
    {
        event = "SPELL_CAST_START",
        value = 439031,
        color = {104/255, 151/255, 186/255},
        show = true,
        entries = {
            {60 * 16 +  7.0, 2}
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 47.4, 5, phases)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end