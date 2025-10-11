local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 3

local heroic = {
    staticSpan = 600,

    phases = {
    },

    events = {
        {
            event = "SPELL_CAST_SUCCESS",
            value = 109997,
            color = {255/255, 255/255, 255/255},
            show = true,
            entries = {
            }
        },
	}
}

local mythic = {
    warning = "The timing of the few relevant abilities on this fight heavily depends on when you push.|n|nThe Hide/Get Away! timings on the timeline are not necessarily accurate.",

    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 123250, -- Protect
            count = 1,
            name = "Protect (1)",
            shortName = "Protect",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 123250, -- Protect
            count = 1,
            name = "Regular phase (2)",
            shortName = "P1",
        },

        {
            event = "SPELL_AURA_APPLIED",
            value = 123250, -- Protect
            count = 2,
            name = "Protect (2)",
            shortName = "Protect",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 123250, -- Protect
            count = 2,
            name = "Regular phase (3)",
            shortName = "P1",
        },

        {
            event = "SPELL_AURA_APPLIED",
            value = 123250, -- Protect
            count = 3,
            name = "Protect (3)",
            shortName = "Protect",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 123250, -- Protect
            count = 3,
            name = "Regular phase (4)",
            shortName = "P1",
        },

        {
            event = "SPELL_AURA_APPLIED",
            value = 123250, -- Protect
            count = 4,
            name = "Protect (4)",
            shortName = "Protect",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 123250, -- Protect
            count = 4,
            name = "Regular phase (5)",
            shortName = "P1",
        },
    },

    events = {
        -- Protect
        {
            event = "SPELL_AURA_APPLIED",
            value = 123250,
            color = {92/255, 155/255, 237/255},
            show = true,
            entries = {
                {60 * 0 + 30.8, 17.8},
                {60 * 1 + 58.2, 24.3},
                {60 * 3 + 20.8, 21.0},
                {60 * 4 + 41.7, 21.0},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 123250,
            show = false,
            entries = {
                {60 * 0 + 48.6},
                {60 * 2 + 22.5},
                {60 * 3 + 41.8},
                {60 * 5 +  2.8},
            }
        },

        -- Hide
        {
            event = "SPELL_CAST_SUCCESS",
            value = 123244,
            color = {173/255, 185/255, 201/255},
            show = true,
            entries = {
                {60 * 0 + 53.4, 10},
                {60 * 2 + 38.6, 10},
                {60 * 5 +  7.6, 10},
            }
        },

        -- Get Away!
        {
            event = "SPELL_CAST_SUCCESS",
            value = 123461,
            color = {232/255, 111/255, 142/255},
            show = true,
            entries = {
                {60 * 1 + 45.2, 10},
                {60 * 3 + 46.7, 10},
                {60 * 5 + 59.4, 10},
            }
        },
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic