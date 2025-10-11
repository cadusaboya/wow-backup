local _, LRP = ...

local instanceType = 2
local instance = 4
local encounter = 4

local encounterStart = 60 * 28 + 27.3

local phases = {}

local events = {
    -- Turbo Charge
    {
        event = "SPELL_AURA_APPLIED",
        value = 465463,
        color = {232/255, 14/255, 50/255},
        show = true,
        entries = {
            {60 * 28 + 28.9, 10}
        }
    },

    -- Gigazap
    {
        event = "SPELL_AURA_APPLIED",
        value = 468811,
        color = {41/255, 85/255, 217/255},
        show = true,
        entries = {
            {60 * 28 + 58.3, 6},
            {60 * 29 + 23.3, 6},
        }
    },

    -- Leaping Sparks
    {
        event = "SPELL_CAST_START",
        value = 468841,
        color = {127/255, 222/255, 227/255},
        show = true,
        entries = {
            {60 * 29 + 5.3, 4},
        }
    },

    -- Thunder Punch
    {
        event = "SPELL_CAST_START",
        value = 466190,
        color = {186/255, 141/255, 93/255},
        show = true,
        entries = {
            {60 * 28 + 51.3, 2.5},
            {60 * 29 + 19.3, 2.5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 64, 4)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end