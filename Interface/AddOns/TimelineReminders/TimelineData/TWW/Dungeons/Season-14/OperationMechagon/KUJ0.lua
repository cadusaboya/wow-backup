local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 2

local encounterStart = 60 * 9 + 33.4

local phases = {
}

local rotation = {
    -- Air Drop
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291930,
        color = {217/255, 166/255, 91/255},
        show = true,
        entries = {
            {60 * 10 +  9.1, 2},
        }
    },

    -- Venting Flames
    {
        event = "SPELL_CAST_START",
        value = 291946,
        color = {235/255, 26/255, 54/255},
        show = true,
        entries = {
            {60 * 10 + 23.0, 9},
        }
    },

    -- Explosive Leap
    {
        event = "SPELL_CAST_START",
        value = 291973,
        color = {232/255, 106/255, 16/255},
        show = true,
        entries = {
            {60 * 10 + 12.0, 3},
        }
    },

    -- Blazing Chomp
    {
        event = "SPELL_CAST_SUCCESS",
        value = 294929,
        color = {61/255, 133/255, 227/255},
        show = true,
        entries = {
            {60 * 10 + 20.5, 2},
            {60 * 10 + 36.3, 2},
        }
    },
}

local events = {
    -- Air Drop
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291930,
        color = {217/255, 166/255, 91/255},
        show = true,
        entries = {
            {60 * 9 + 41.6, 2},
        }
    },

    -- Venting Flames
    {
        event = "SPELL_CAST_START",
        value = 291946,
        color = {235/255, 26/255, 54/255},
        show = true,
        entries = {
            {60 * 9 + 48.9, 9},
        }
    },

    -- Explosive Leap
    {
        event = "SPELL_CAST_START",
        value = 291973,
        color = {232/255, 106/255, 16/255},
        show = true,
        entries = {
        }
    },

    -- Blazing Chomp
    {
        event = "SPELL_CAST_SUCCESS",
        value = 294929,
        color = {61/255, 133/255, 227/255},
        show = true,
        entries = {
            {60 * 9 + 44.1, 2},
            {60 * 9 + 59.9, 2},
        }
    },
}

local repeatCount = 6

LRP:AddTimeToTimeline(rotation, -encounterStart)
LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(rotation, 34, repeatCount)
LRP:MergeTimeline(rotation, events)

for i = 1, repeatCount + 1 do
    table.insert(
        phases,
        {
            event = "SPELL_CAST_SUCCESS",
            value = 291930, -- Air Drop
            count = i + 1,
            name = string.format("Rotation %d", i + 1),
            shortName = string.format("R%d", i + 1)
        }
    )
end

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end