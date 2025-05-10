local _, LRP = ...

local instanceType = 2
local instance = 4
local encounter = 1

local encounterStart = 60 * 5 + 40.6

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 1214315, -- Lightning Torrent
        count = 2
    }
}

local rotation = {
    -- Lightning Torrent
    {
        event = "SPELL_AURA_APPLIED",
        value = 1214315,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 6 +  3.2, 15}
        }
    },

    -- Crashing Thunder
    {
        event = "SPELL_CAST_START",
        value = 1214325,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 6 + 28.9, 2.5},
            {60 * 6 + 44.7, 2.5},
        }
    },

    -- Wild Lightning
    {
        event = "SPELL_CAST_START",
        value = 474018,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 6 + 32.5, 3},
            {60 * 6 + 48.3, 3},
        }
    },

    -- Lightning Dash
    {
        event = "SPELL_CAST_START",
        value = 419870,
        color = {240/255, 190/255, 81/255},
        show = true,
        entries = {
            {60 * 6 + 20.2, 2},
        }
    },
}

local events = {
    -- Lightning Torrent
    {
        event = "SPELL_AURA_APPLIED",
        value = 1214315,
        color = {252/255, 45/255, 94/255},
        show = true,
        entries = {
        }
    },

    -- Crashing Thunder
    {
        event = "SPELL_CAST_START",
        value = 1214325,
        color = {56/255, 235/255, 255/255},
        show = true,
        entries = {
            {60 * 5 + 46.3, 2.5}
        }
    },

    -- Wild Lightning
    {
        event = "SPELL_CAST_START",
        value = 474018,
        color = {171/255, 44/255, 245/255},
        show = true,
        entries = {
            {60 * 5 + 50.0, 3}
        }
    },

    -- Lightning Dash
    {
        event = "SPELL_CAST_START",
        value = 419870,
        color = {51/255, 80/255, 242/255},
        show = true,
        entries = {
        }
    },
}

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 56.7, 5, phases)
LRP:MergeTimeline(rotation, events)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end