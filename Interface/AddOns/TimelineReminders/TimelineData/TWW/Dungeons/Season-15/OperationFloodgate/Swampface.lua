local _, LRP = ...

local instanceType = 2
local instance = 4
local encounter = 3

local encounterStart = 60 * 19 + 52.5

local phases = {
}

local events = {
    -- Razorchoke Vines
    {
        event = "SPELL_AURA_APPLIED",
        value = 472819,
        color = {219/255, 76/255, 33/255},
        show = true,
        entries = {
            {60 * 19 + 58.6, 24}
        }
    },

    -- Awaken the Swamp
    {
        event = "SPELL_AURA_APPLIED",
        value = 473070,
        color = {108/255, 181/255, 60/255},
        show = true,
        entries = {
            {60 * 20 + 15.5, 4}
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 473070,
        show = false,
        entries = {
            {60 * 20 + 19.5}
        }
    },

    -- Mudslide
    {
        event = "SPELL_CAST_START",
        value = 473114,
        color = {68/255, 179/255, 199/255},
        show = true,
        entries = {
            {60 * 20 +  1.5, 3.5}
        }
    },

    -- Sludge Claws
    {
        event = "SPELL_CAST_START",
        value = 469478,
        color = {158/255, 133/255, 89/255},
        show = true,
        entries = {
            {60 * 19 + 54.5, 2.5}
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 30, 8)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end