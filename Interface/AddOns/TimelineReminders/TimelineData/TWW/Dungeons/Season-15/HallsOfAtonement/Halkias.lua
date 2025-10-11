local _, LRP = ...

local instanceType = 2
local instance = 6
local encounter = 1

local encounterStart = 60 * 9 + 48.6

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322711, -- Refracted Sinlight
        count = 1,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322711, -- Refracted Sinlight
        count = 2,
        name = "Rotation 3",
        shortName = "R3"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322711, -- Refracted Sinlight
        count = 3,
        name = "Rotation 4",
        shortName = "R4"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322711, -- Refracted Sinlight
        count = 4,
        name = "Rotation 5",
        shortName = "R5"
    },
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322711, -- Refracted Sinlight
        count = 5,
        name = "Rotation 6",
        shortName = "R6"
    },
}

local rotation = {
    -- Refracted Sinlight
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322711,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 11 + 13.2, 13}
        }
    },

    -- Crumbling Slam
    {
        event = "SPELL_CAST_START",
        value = 322936,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 10 + 43.2, 2.5},
            {60 * 10 + 56.5, 2.5},
        }
    },

    -- Heavy Debris
    {
        event = "SPELL_CAST_START",
        value = 322943,
        color = {255/255, 255/255, 255/255},
        show = true,
        entries = {
            {60 * 10 + 36.4, 3},
            {60 * 10 + 50.5, 3},
            {60 * 11 +  3.8, 3},
        }
    }
}

local events = {
    -- Refracted Sinlight
    {
        event = "SPELL_CAST_SUCCESS",
        value = 322711,
        color = {250/255, 201/255, 65/255},
        show = true,
        entries = {
            {60 * 10 + 23.4, 13}
        }
    },

    -- Crumbling Slam
    {
        event = "SPELL_CAST_START",
        value = 322936,
        color = {247/255, 114/255, 69/255},
        show = true,
        entries = {
            {60 *  9 + 53.4, 2.5},
            {60 * 10 +  6.8, 2.5},
        }
    },

    -- Heavy Debris
    {
        event = "SPELL_CAST_START",
        value = 322943,
        color = {224/255, 220/255, 193/255},
        show = true,
        entries = {
            {60 * 10 +  0.7, 3},
            {60 * 10 + 14.1, 3},
        }
    }
}

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 50, 4)
LRP:MergeTimeline(rotation, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end