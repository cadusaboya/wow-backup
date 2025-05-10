local _, LRP = ...

local instanceType = 2
local instance = 4
local encounter = 3

local phases = {
    {
        event = "SPELL_AURA_REMOVED",
        value = 445262, -- Void Shell
        count = 1,
        name = "Burn 1",
        shortName = "Burn 1"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 423839, -- Storm's Vengeance
        count = 1,
        name = "Shield 2",
        shortName = "Shield 2"
    },

    {
        event = "SPELL_AURA_REMOVED",
        value = 445262, -- Void Shell
        count = 2,
        name = "Burn 2",
        shortName = "Burn 2"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 423839, -- Storm's Vengeance
        count = 2,
        name = "Shield 3",
        shortName = "Shield 3"
    },

    {
        event = "SPELL_AURA_REMOVED",
        value = 445262, -- Void Shell
        count = 3,
        name = "Burn 3",
        shortName = "Burn 3"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 423839, -- Storm's Vengeance
        count = 3,
        name = "Shield 4",
        shortName = "Shield 4"
    },

    {
        event = "SPELL_AURA_REMOVED",
        value = 445262, -- Void Shell
        count = 4,
        name = "Burn 4",
        shortName = "Burn 4"
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 423839, -- Storm's Vengeance
        count = 4,
        name = "Shield 5",
        shortName = "Shield 5"
    },

    {
        event = "SPELL_AURA_REMOVED",
        value = 445262, -- Void Shell
        count = 5,
        name = "Burn 5",
        shortName = "Burn 5"
    },
}

local events = {
    -- Void Shell
    {
        event = "SPELL_AURA_APPLIED",
        value = 445262,
        color = {155/255, 32/255, 227/255},
        show = true,
        entries = {
            {60 * 0 + 0.0, 45},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 445262,
        show = false,
        entries = {
            {60 * 0 + 45.0},
        }
    },

    -- Storm's Vengeance
    {
        event = "SPELL_AURA_APPLIED",
        value = 423839,
        color = {149/255, 242/255, 245/255},
        show = true,
        entries = {
            {60 * 0 + 50.0, 20},
        }
    },
    {
        event = "SPELL_AURA_REMOVED",
        value = 423839,
        show = false,
        entries = {
            {60 * 1 + 10.0},
        }
    },
}

LRP:RepeatTimeline(
    events,
    70,
    4
)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
    LRP.timelineData[instanceType][instance].encounters[encounter][2].warning = "Timings for this boss entirely depend on when you phase it. As such the ability sequence can't be accurately displayed on a timeline." ..
    "|n|nReminders will show up correctly relative to phase start times. For example, a reminder set 10 seconds into burn 3 will always show up 10 seconds into burn 3, regardless of when that is."
end