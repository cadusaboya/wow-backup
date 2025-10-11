local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 4

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329113, -- Telekinetic Onslaught
        count = 1,
        name = "70% health",
        shortName = "70%"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329113, -- Telekinetic Onslaught
        count = 2,
        name = "40% health",
        shortName = "40%"
    },
}

local rotation1 = {
    -- Telekinetic Onslaught
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329113,
        color = {252/255, 165/255, 58/255},
        show = true,
        entries = {
            {60 * 1 +  9.0, 6},
        }
    },

    -- Ritual of Woe
    {
        event = "SPELL_CAST_SUCCESS",
        value = 328791,
        color = {219/255, 50/255, 110/255},
        show = true,
        entries = {
            {60 * 1 + 19.4, 10},
        }
    },

    -- Telekinetic Toss
    {
        event = "SPELL_CAST_SUCCESS",
        value = 323142,
        color = {176/255, 184/255, 183/255},
        show = true,
        entries = {
            {60 * 0 +  0.0, 1},
            {60 * 0 + 11.7, 1},
            {60 * 0 + 23.3, 1},
            {60 * 0 + 35.0, 1},
            {60 * 0 + 46.6, 1},
            {60 * 0 + 58.3, 1},
        }
    },

    -- Unleashed Suffering
    {
        event = "SPELL_CAST_START",
        value = 323236,
        color = {186/255, 47/255, 65/255},
        show = true,
        entries = {
            {60 * 0 +  6.0, 3.5},
            {60 * 0 + 29.3, 3.5},
            {60 * 0 + 52.6, 3.5},
        }
    },

    -- Erupting Torment
    {
        event = "SPELL_CAST_START",
        value = 1236973,
        color = {242/255, 59/255, 27/255},
        show = true,
        entries = {
            {60 * 0 + 17.7, 3.5},
            {60 * 0 + 41.0, 3.5},
            {60 * 1 +  4.3, 3.5},
        }
    },
}

local rotation2 = {
    -- Telekinetic Onslaught
    {
        event = "SPELL_CAST_SUCCESS",
        value = 329113,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 1 +  9.0, 6},
        }
    },

    -- Ritual of Woe
    {
        event = "SPELL_CAST_SUCCESS",
        value = 328791,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 1 + 19.4, 10},
        }
    },

    -- Telekinetic Toss
    {
        event = "SPELL_CAST_SUCCESS",
        value = 323142,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 0 +  0.0, 1},
            {60 * 0 + 11.7, 1},
            {60 * 0 + 23.3, 1},
            {60 * 0 + 35.0, 1},
            {60 * 0 + 46.6, 1},
            {60 * 0 + 58.3, 1},
        }
    },

    -- Unleashed Suffering
    {
        event = "SPELL_CAST_START",
        value = 323236,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 0 +  6.0, 3.5},
            {60 * 0 + 29.3, 3.5},
            {60 * 0 + 52.6, 3.5},
        }
    },

    -- Erupting Torment
    {
        event = "SPELL_CAST_START",
        value = 1236973,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 0 -  6.0, 3.5},
            {60 * 0 + 17.7, 3.5},
            {60 * 0 + 41.0, 3.5},
            {60 * 1 +  4.3, 3.5},
        }
    },
}

local rotation3 = {
    -- Telekinetic Toss
    {
        event = "SPELL_CAST_SUCCESS",
        value = 323142,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 0 +  0.0, 1},
            {60 * 0 + 11.7, 1},
            {60 * 0 + 23.3, 1},
            {60 * 0 + 35.0, 1},
            {60 * 0 + 46.6, 1},
            {60 * 0 + 58.3, 1},
            {60 * 1 + 10.0, 1},
            {60 * 1 + 21.6, 1},
            {60 * 1 + 33.3, 1},
        }
    },

    -- Unleashed Suffering
    {
        event = "SPELL_CAST_START",
        value = 323236,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 0 +  6.0, 3.5},
            {60 * 0 + 29.3, 3.5},
            {60 * 0 + 52.6, 3.5},
            {60 * 1 + 16.0, 3.5},
            {60 * 1 + 39.3, 3.5},
        }
    },

    -- Erupting Torment
    {
        event = "SPELL_CAST_START",
        value = 1236973,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 0 -  6.0, 3.5},
            {60 * 0 + 17.7, 3.5},
            {60 * 0 + 41.0, 3.5},
            {60 * 1 +  4.3, 3.5},
            {60 * 1 + 27.6, 3.5},
        }
    },
}

local events = {}

LRP:AddTimeToTimeline(rotation1, 8.6)
LRP:AddTimeToTimeline(rotation2, 60 * 1 + 44.4)
LRP:AddTimeToTimeline(rotation3, 200.3)

LRP:MergeTimeline(rotation1, events)
LRP:MergeTimeline(rotation2, events)
LRP:MergeTimeline(rotation3, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end