local _, LRP = ...

local instanceType = 1
local instance = 1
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
    phases = {
    },

    events = {
        -- Summon Spirit Totem
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116174,
            color = {199/255, 36/255, 52/255},
            show = true,
            entries = {
                {60 * 0 + 15.9, 2},
                {60 * 0 + 36.9, 2},
                {60 * 0 + 57.9, 2},
                {60 * 1 + 20.5, 2},
                {60 * 1 + 41.6, 2},
                {60 * 2 +  2.6, 2},
                {60 * 2 + 25.3, 2},
                {60 * 2 + 46.3, 2},
                {60 * 3 +  7.4, 2},
                {60 * 3 + 30.0, 2},
                {60 * 3 + 51.1, 2},
                {60 * 4 + 13.8, 2},
                {60 * 4 + 34.9, 2},
                {60 * 4 + 55.9, 2},
                {60 * 5 + 18.5, 2},
            }
        },

        -- Banishment
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116272,
            color = {94/255, 61/255, 227/255},
            show = true,
            entries = {
                {60 * 1 +  6.0, 2},
                {60 * 2 + 17.2, 2},
                {60 * 3 + 28.4, 2},
                {60 * 4 + 39.7, 2},
            }
        },

        -- Frenzy
        {
            event = "SPELL_AURA_APPLIED",
            value = 117752,
            color = {240/255, 105/255, 22/255},
            show = true,
            entries = {
                {60 * 5 + 20.1, 2},
            }
        },

        -- Final Destination
        {
            event = "SPELL_CAST_SUCCESS",
            value = 118469,
            color = {200/255, 22/255, 240/255},
            show = true,
            entries = {
                {60 * 6 + 0.0, 2},
            }
        },
	}
}

heroic = CopyTable(mythic)

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic