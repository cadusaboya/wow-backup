local _, LRP = ...

local instanceType = 1
local instance = 2
local encounter = 4

local heroic = {
    staticSpan = 600,

    phases = {
    },

    events = {
	}
}

local mythic = {
    phases = {
    },

    events = {
        -- Whirling Blade
        {
            event = "SPELL_AURA_APPLIED",
            value = 121896,
            color = {232/255, 182/255, 135/255},
            show = true,
            entries = {
                {60 * 0 + 38.3, 4},
                {60 * 1 + 24.5, 4},
                {60 * 2 + 17.2, 4},
                {60 * 2 + 47.9, 4},
                {60 * 3 + 18.7, 4},
                {60 * 3 + 52.8, 4},
                {60 * 4 + 23.5, 4},
                {60 * 4 + 54.7, 4},
            }
        },

        -- Rain of Blades
        {
            event = "SPELL_CAST_SUCCESS",
            value = 122406,
            color = {245/255, 113/255, 42/255},
            show = true,
            entries = {
                {60 * 1 +  2.7, 6},
                {60 * 2 +  4.2, 6},
                {60 * 2 + 51.2, 6},
                {60 * 3 + 39.8, 6},
                {60 * 4 + 26.8, 6},
                {60 * 5 + 13.7, 6},
            }
        },

        -- Wind Bomb
        {
            event = "SPELL_CAST_SUCCESS",
            value = 131813,
            color = {158/255, 208/255, 219/255},
            show = true,
            entries = {
                {60 * 1 + 33.5, 3},
                {60 * 1 + 49.8, 3},
                {60 * 2 + 17.3, 3},
                {60 * 2 + 33.5, 3},
                {60 * 3 +  1.0, 3},
                {60 * 3 + 18.8, 3},
                {60 * 3 + 35.0, 3},
                {60 * 3 + 52.9, 3},
                {60 * 4 +  9.0, 3},
                {60 * 4 + 36.6, 3},
                {60 * 4 + 56.0, 3},
                {60 * 5 + 23.5, 3},
            }
        },
	}
}

heroic = CopyTable(mythic)

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic