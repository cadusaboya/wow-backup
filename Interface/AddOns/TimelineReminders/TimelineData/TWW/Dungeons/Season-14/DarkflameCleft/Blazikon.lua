local _, LRP = ...

local instanceType = 2
local instance = 2
local encounter = 2

local encounterStart = 60 * 10 + 32.8

local phases = {
    {
        event = "SPELL_CAST_START",
        value = 425394, -- Dousing Breath
        count = 2
    }
}

local rotation = {
    -- Dousing Breath
    {
        event = "SPELL_CAST_START",
        value = 425394,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 11 + 32.2, 3},
        }
    },

    -- Enkindling Inferno
    {
        event = "SPELL_CAST_START",
        value = 423109,
        color = {247/255, 218/255, 111/255},
        show = true,
        entries = {
            {60 * 11 + 54.1, 4},
            {60 * 12 + 24.4, 4},
        }
    },

    -- Wicklighter Barrage
    {
        event = "SPELL_CAST_START",
        value = 421817,
        color = {232/255, 126/255, 65/255},
        show = true,
        entries = {
            {60 * 11 + 40.8, 3},
        }
    },

    -- Extinguishing Gust
    {
        event = "SPELL_CAST_START",
        value = 421910,
        color = {143/255, 145/255, 116/255},
        show = true,
        entries = {
            {60 * 11 + 59.0, 4},
        }
    },

    -- Incite Flames
    {
        event = "SPELL_CAST_START",
        value = 424212,
        color = {217/255, 20/255, 59/255},
        show = true,
        entries = {
            {60 * 12 + 11.1, 2},
        }
    },
}

local events = {
    -- Dousing Breath
    {
        event = "SPELL_CAST_START",
        value = 425394,
        color = {167/255, 219/255, 215/255},
        show = true,
        entries = {
            {60 * 10 + 36.0, 3},
        }
    },

    -- Enkindling Inferno
    {
        event = "SPELL_CAST_START",
        value = 423109,
        color = {247/255, 218/255, 111/255},
        show = true,
        entries = {
            {60 * 10 + 53.4, 4},
            {60 * 11 + 23.7, 4},
        }
    },

    -- Wicklighter Barrage
    {
        event = "SPELL_CAST_START",
        value = 421817,
        color = {232/255, 126/255, 65/255},
        show = true,
        entries = {
            {60 * 10 + 39.6, 3},
        }
    },

    -- Extinguishing Gust
    {
        event = "SPELL_CAST_START",
        value = 421910,
        color = {143/255, 145/255, 116/255},
        show = true,
        entries = {
            {60 * 10 + 58.2, 4},
        }
    },

    -- Incite Flames
    {
        event = "SPELL_CAST_START",
        value = 424212,
        color = {217/255, 20/255, 59/255},
        show = true,
        entries = {
            {60 * 11 + 10.4, 2},
        }
    },
}

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 60.7, 4, phases)
LRP:MergeTimeline(rotation, events)

table.insert(
    phases,
    {
        event = "SPELL_CAST_START",
        value = 425394, -- Dousing Breath
        count = 6,
        name = "Rotation 6",
        shortName = "R6"
    }
)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end