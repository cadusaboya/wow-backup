local _, LRP = ...

local instanceType = 2
local instance = 4
local encounter = 1

local encounterStart = 60 * 12 + 26.5

local phases = {
    {
        event = "SPELL_AURA_APPLIED",
        value = 460156, -- Jumpstart
        count = 1,
        name = "Rotation 1",
        shortName = "R1"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 460156, -- Jumpstart
        count = 2,
        name = "Rotation 2",
        shortName = "R2"
    },
    {
        event = "SPELL_AURA_APPLIED",
        value = 460156, -- Jumpstart
        count = 3,
        name = "Rotation 3",
        shortName = "R3"
    },
}

local rotation = {
    -- Jumpstart
    {
        event = "SPELL_AURA_APPLIED",
        value = 460156,
        color = {237/255, 26/255, 68/255},
        show = true,
        entries = {
            {60 * 1 +  6.0, 12}
        }
    },

    -- Kill-o-Block Barrier
    {
        event = "SPELL_AURA_APPLIED",
        value = 469981,
        color = {237/255, 26/255, 68/255},
        show = true,
        entries = {
            {60 * 2 + 14.9, 10.6}
        }
    },

    -- Mobilize Mechadrones
    {
        event = "SPELL_CAST_START",
        value = 471585,
        color = {237/255, 26/255, 68/255},
        show = true,
        entries = {
            {60 * 1 + 19.2, 2.5}
        }
    },

    -- Sonic Boom
    {
        event = "SPELL_CAST_START",
        value = 473220,
        color = {237/255, 26/255, 68/255},
        show = true,
        entries = {
            {60 * 1 + 38.1, 3},
            {60 * 2 +  0.0, 3},
            {60 * 2 + 21.9, 3},
        }
    },

    -- Electrocrush
    {
        event = "SPELL_CAST_START",
        value = 473351,
        color = {237/255, 26/255, 68/255},
        show = true,
        entries = {
            {60 * 1 + 28.4, 1.5},
            {60 * 1 + 49.0, 1.5},
            {60 * 2 +  9.7, 1.5},
        }
    },
}

local events = {
    -- Jumpstart
    {
        event = "SPELL_AURA_APPLIED",
        value = 460156,
        color = {214/255, 167/255, 39/255},
        show = true,
        entries = {

        }
    },

    -- Kill-o-Block Barrier
    {
        event = "SPELL_AURA_APPLIED",
        value = 469981,
        color = {39/255, 65/255, 214/255},
        show = true,
        entries = {

        }
    },

    -- Mobilize Mechadrones
    {
        event = "SPELL_CAST_START",
        value = 471585,
        color = {214/255, 112/255, 39/255},
        show = true,
        entries = {

        }
    },

    -- Sonic Boom
    {
        event = "SPELL_CAST_START",
        value = 473220,
        color = {123/255, 107/255, 194/255},
        show = true,
        entries = {
            {60 * 12 + 44.7, 3},
            {60 * 13 +  7.7, 3},
        }
    },

    -- Electrocrush
    {
        event = "SPELL_CAST_START",
        value = 473351,
        color = {51/255, 235/255, 255/255},
        show = true,
        entries = {
            {60 * 12 + 32.5, 1.5},
            {60 * 12 + 54.4, 1.5},
            {60 * 13 + 15.0, 1.5},
        }
    },
}

local firstJumpStart

for _, eventInfo in ipairs(rotation) do
    if eventInfo.event == "SPELL_AURA_APPLIED" and eventInfo.value == 460156 then
        firstJumpStart = eventInfo.entries[1][1]
    end
end

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:AddTimeToTimeline(rotation, -firstJumpStart)
LRP:AddTimeToTimeline(rotation, 54)
LRP:RepeatTimeline(rotation, 81.5, 2)

LRP:MergeTimeline(rotation, events)

if LRP.gs.season == 15 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end