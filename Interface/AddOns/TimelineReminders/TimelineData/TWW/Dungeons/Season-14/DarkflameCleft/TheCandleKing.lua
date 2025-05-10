local _, LRP = ...

local instanceType = 2
local instance = 2
local encounter = 3

local encounterStart = 60 * 14 + 52.6

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 420659, -- Eerie Molds
        count = 2
    }
}

local events = {
    -- Eerie Molds
    {
        event = "SPELL_CAST_START",
        value = 420659,
        color = {237/255, 177/255, 64/255},
        show = true,
        entries = {
            {60 * 14 + 59.6, 1.5},
        }
    },

    -- Darkflame Pickaxe
    {
        event = "SPELL_CAST_START",
        value = 421277,
        color = {205/255, 49/255, 222/255},
        show = true,
        entries = {
            {60 * 15 +  6.9, 6},
        }
    },

    -- Paranoid Mind
    {
        event = "SPELL_CAST_START",
        value = 426145,
        color = {88/255, 138/255, 224/255},
        show = true,
        entries = {
            {60 * 15 +  3.2, 2.5},
            {60 * 15 + 14.1, 2.5},
        }
    },

    -- Throw Darkflame
    {
        event = "SPELL_AURA_APPLIED",
        value = 420696,
        color = {114/255, 55/255, 158/255},
        show = true,
        entries = {
            {60 * 15 + 16.6, 6},
            {60 * 15 + 16.6, 6},
            {60 * 15 + 16.6, 6},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 24.3, 8, phases)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end