local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 1

local encounterStart = 60 * 4 + 8.6

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414, -- Interrogation
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414, -- Interrogation
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414, -- Interrogation
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414, -- Interrogation
        count = 4,
        name = "Rotation 5",
        shortName = "R5"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414, -- Interrogation
        count = 5,
        name = "Rotation 6",
        shortName = "R6"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414, -- Interrogation
        count = 6,
        name = "Rotation 7",
        shortName = "R7"
    },
}

local rotation = {
    -- Interrogation
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 4 + 50.0, 5},
        }
    },

    -- Charged Slash
    {
        event = "SPELL_CAST_START",
        value = 1236348,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 5 +  9.2, 4},
        }
    },

    -- Impound Contraband
    {
        event = "SPELL_CAST_START",
        value = 346006,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 5 + 16.5, 1},
        }
    },

    -- Armed Security
    {
        event = "SPELL_CAST_START",
        value = 346204,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 5 +  4.3, 1.5},
        }
    },
}

local events = {
    -- Interrogation
    {
        event = "SPELL_AURA_APPLIED",
        value = 353414,
        color = {227/255, 45/255, 73/255},
        show = true,
        entries = {}
    },

    -- Charged Slash
    {
        event = "SPELL_CAST_START",
        value = 1236348,
        color = {62/255, 114/255, 237/255},
        show = true,
        entries = {
            {60 * 4 + 20.6, 4},
            {60 * 4 + 41.3, 4},
        }
    },

    -- Impound Contraband
    {
        event = "SPELL_CAST_START",
        value = 346006,
        color = {204/255, 158/255, 78/255},
        show = true,
        entries = {
            {60 * 4 + 27.9, 1},
        }
    },

    -- Armed Security
    {
        event = "SPELL_CAST_START",
        value = 346204,
        color = {148/255, 242/255, 215/255},
        show = true,
        entries = {
            {60 * 4 + 15.7, 1.5},
        }
    },
}

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 40.4, 5)
LRP:MergeTimeline(rotation, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases

    LRP.timelineData[instanceType][instance].encounters[encounter][2].warning = "The timings on this fight vary greatly based on how long Interrogation lasts.|n|nThe timeline assumes you cancel every single Interrogation instantly. If that's not the case, the timings will be different."
end