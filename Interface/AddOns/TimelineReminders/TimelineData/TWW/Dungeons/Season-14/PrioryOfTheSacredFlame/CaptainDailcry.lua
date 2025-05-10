local _, LRP = ...

local instanceType = 2
local instance = 3
local encounter = 1

local encounterStart = 60 * 8 + 2.0

local phases = {}

local elaena = {
    -- Holy Radiance
    {
        event = "SPELL_AURA_APPLIED",
        value = 424431,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 424431,
        show = false,
        entries = {
        }
    },

    -- Divine Judgment
    {
        event = "SPELL_CAST_START",
        value = 448515,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 8 + 10.4, 2.5},
            {60 * 8 + 25.0, 2.5},
        }
    },
}

local elaenaRotation = {
    -- Holy Radiance
    {
        event = "SPELL_AURA_APPLIED",
        value = 424431,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 8 + 30.7, 8},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 424431,
        show = false,
        entries = {
            {60 * 8 + 38.7},
        }
    },

    -- Divine Judgment
    {
        event = "SPELL_CAST_START",
        value = 448515,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 8 + 40.8, 2.5},
            {60 * 8 + 55.3, 2.5},
        }
    },
}

local rotation = {
    -- Hurl Spear
    {
        event = "SPELL_CAST_START",
        value = 447270,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 8 + 44.3, 2.5},
        }
    },

    -- Savage Mauling
    {
        event = "SPELL_CAST_SUCCESS",
        value = 447439,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 8 + 42.0, 3},
        }
    },

    -- Battle Cry
    {
        event = "SPELL_CAST_START",
        value = 424419,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 8 + 48.0, 2.5},
        }
    },

    -- Pierce Armor
    {
        event = "SPELL_CAST_START",
        value = 424414,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 8 + 21.4, 2.5},
            {60 * 8 + 34.7, 2.5},
        }
    },
}

local events = {
    -- Hurl Spear
    {
        event = "SPELL_CAST_START",
        value = 447270,
        color = {230/255, 25/255, 70/255},
        show = true,
        entries = {
            {60 * 8 + 11.6, 2.5},
        }
    },

    -- Savage Mauling
    {
        event = "SPELL_CAST_SUCCESS",
        value = 447439,
        color = {120/255, 61/255, 54/255},
        show = true,
        entries = {
            {60 * 8 + 15.3, 3},
        }
    },

    -- Battle Cry
    {
        event = "SPELL_CAST_START",
        value = 424419,
        color = {97/255, 153/255, 237/255},
        show = true,
        entries = {
            {60 * 8 + 16.4, 2.5},
        }
    },

    -- Pierce Armor
    {
        event = "SPELL_CAST_START",
        value = 424414,
        color = {210/255, 61/255, 227/255},
        show = true,
        entries = {
            {60 * 8 +  8.0, 2.5},
        }
    },

    -- Holy Radiance
    {
        event = "SPELL_AURA_APPLIED",
        value = 424431,
        color = {247/255, 223/255, 114/255},
        show = true,
        entries = {
            {60 * 8 + 30.7, 8},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 424431,
        show = false,
        entries = {
            {60 * 8 + 38.7},
        }
    },

    -- Divine Judgment
    {
        event = "SPELL_CAST_START",
        value = 448515,
        color = {242/255, 175/255, 80/255},
        show = true,
        entries = {
        }
    },
}

LRP:AddTimeToTimeline(elaena, -encounterStart)
LRP:AddTimeToTimeline(elaenaRotation, -encounterStart)
LRP:RepeatTimeline(elaenaRotation, 37.5, 8)
LRP:MergeTimeline(elaenaRotation, elaena)

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:RepeatTimeline(rotation, 30.3, 10)
LRP:MergeTimeline(rotation, events)

LRP:MergeTimeline(elaena, events)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end