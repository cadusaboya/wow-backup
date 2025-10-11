local _, LRP = ...

local instanceType = 2
local instance = 5
local encounter = 1

local encounterStart = 60 * 3 + 21.1

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 1217327, -- Invading Shriek
        count = 3
    }
}

local events = {
    -- Devour
    {
        event = "SPELL_CAST_START",
        value = 1217232,
        color = {232/255, 42/255, 194/255},
        show = true,
        entries = {
            {60 * 4 + 21.2, 5},
        }
    },

    -- Invading Shriek
    {
        event = "SPELL_CAST_START",
        value = 1217327,
        color = {237/255, 211/255, 95/255},
        show = true,
        entries = {
            {60 * 3 + 26.5, 2},
            {60 * 4 +  4.2, 2},
        }
    },

    -- Toxic Regurgitation
    {
        event = "SPELL_CAST_START",
        value = 1227745,
        color = {81/255, 169/255, 237/255},
        show = true,
        entries = {
            {60 * 3 + 36.5, 5},
            {60 * 3 + 54.5, 5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 60 * 1 + 26.3, 3, phases)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end