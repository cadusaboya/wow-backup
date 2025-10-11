local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 2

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
    staticSpan = 600,

    phases = {
    },

    events = {
        -- Shadow Breath
        {
            event = "SPELL_CAST_SUCCESS",
            value = 122752,
            color = {237/255, 90/255, 205/255},
            show = true,
            entries = {
                {60 * 0 + 11.3, 2},
                {60 * 0 + 37.6, 2},
                {60 * 1 +  3.5, 2},
                {60 * 1 + 29.4, 2},
                {60 * 1 + 55.0, 2},

                {60 * 4 + 12.6, 2},
                {60 * 4 + 38.9, 2},
                {60 * 5 +  4.8, 2},
                {60 * 5 + 30.2, 2},
                {60 * 5 + 56.5, 2},
            }
        },

        -- Sun Breath
        {
            event = "SPELL_CAST_START",
            value = 122855,
            color = {232/255, 202/255, 70/255},
            show = true,
            entries = {
                {60 * 2 + 30.2, 2},
                {60 * 2 + 59.2, 2},
                {60 * 3 + 28.2, 2},
                {60 * 3 + 57.2, 2},

                {60 * 6 + 32.6, 2},
                {60 * 7 +  1.6, 2},
                {60 * 7 + 30.6, 2},
                {60 * 7 + 59.6, 2},
            }
        },
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic