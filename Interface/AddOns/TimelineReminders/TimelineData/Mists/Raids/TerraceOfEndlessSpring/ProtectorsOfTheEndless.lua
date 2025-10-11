local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 1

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
        {
            event = "SPELL_CAST_SUCCESS",
            value = 117052, -- Sha Corruption
            count = 1,
            name = "Regail death",
            shortName = "Regail",
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 117052, -- Sha Corruption
            count = 2,
            name = "Asani death",
            shortName = "Asani",
        },
    },

    events = {
        -- Sha Corruption
        {
            event = "SPELL_CAST_SUCCESS",
            value = 117052,
            show = false,
            entries = {
                {60 * 2 +  6.1},
                {60 * 4 + 33.4},
            }
        },

        -- Lightning Field
        {
            event = "SPELL_CAST_START",
            value = 122874,
            color = {75/255, 112/255, 222/255},
            show = true,
            entries = {
                {60 * 0 + 16.0, 2.5},
                {60 * 0 + 43.5, 2.5},
                {60 * 1 + 11.0, 2.5},
                {60 * 1 + 37.4, 2.5},
                {60 * 2 +  2.8, 2.5},
            }
        },

        -- Cleansing Waters
        {
            event = "SPELL_CAST_START",
            value = 117309,
            color = {161/255, 135/255, 212/255},
            show = true,
            entries = {
                {60 * 0 + 11.6, 1.5},
                {60 * 0 + 43.5, 1.5},
                {60 * 1 + 15.9, 1.5},
                {60 * 1 + 49.9, 1.5},
                {60 * 2 + 22.3, 1.5},
                {60 * 3 +  4.3, 1.5},
                {60 * 3 + 46.4, 1.5},
                {60 * 4 + 28.5, 1.5},
            }
        },

        -- Corrupted Waters
        {
            event = "SPELL_CAST_START",
            value = 117227,
            color = {180/255, 174/255, 191/255},
            show = true,
            entries = {
                {60 * 2 +  9.3, 1.5},
                {60 * 2 + 51.4, 1.5},
                {60 * 3 + 33.4, 1.5},
                {60 * 4 + 15.5, 1.5},
            }
        },

        -- Touch of Sha
        {
            event = "SPELL_CAST_START",
            value = 117519,
            color = {237/255, 96/255, 45/255},
            show = true,
            entries = {
                {60 * 0 + 16.0, 1.5},
                {60 * 0 + 28.9, 1.5},
                {60 * 0 + 41.9, 1.5},
                {60 * 0 + 54.8, 1.5},
                {60 * 1 +  7.8, 1.5},
                {60 * 1 + 20.7, 1.5},
                {60 * 1 + 33.7, 1.5},
                {60 * 1 + 47.1, 1.5},
                {60 * 1 + 59.6, 1.5},
                {60 * 2 + 12.6, 1.5},
                {60 * 2 + 24.3, 1.5},
                {60 * 2 + 36.9, 1.5},
                {60 * 2 + 49.8, 1.5},
                {60 * 3 +  2.7, 1.5},

                {60 * 3 + 15.7, 1.5},
                {60 * 3 + 28.6, 1.5},
                {60 * 3 + 41.6, 1.5},
                {60 * 3 + 54.5, 1.5},
                {60 * 4 +  7.5, 1.5},
                {60 * 4 + 20.4, 1.5},
                {60 * 4 + 33.4, 1.5},
                {60 * 4 + 46.3, 1.5},
                {60 * 4 + 59.3, 1.5},
                {60 * 5 + 12.3, 1.5},
                {60 * 5 + 25.2, 1.5},
            }
        },

        -- Defiled Ground
        {
            event = "SPELL_CAST_SUCCESS",
            value = 117986,
            color = {96/255, 216/255, 235/255},
            show = true,
            entries = {
                {60 * 2 + 12.6, 2},
                {60 * 2 + 28.8, 2},
                {60 * 2 + 45.0, 2},
                {60 * 3 +  1.1, 2},
                {60 * 3 + 17.3, 2},
                {60 * 3 + 33.5, 2},
                {60 * 3 + 49.7, 2},
                {60 * 4 +  5.8, 2},
                {60 * 4 + 22.0, 2},

                {60 * 4 + 52.8, 2},
                {60 * 5 +  9.0, 2},
                {60 * 5 + 32.4, 2},
                {60 * 5 + 48.1, 2},
                {60 * 6 + 12.4, 2},
                {60 * 6 + 28.6, 2},
                {60 * 6 + 51.3, 2},
                {60 * 7 +  7.4, 2},
                {60 * 7 + 31.7, 2},
                {60 * 7 + 47.9, 2},
            }
        },

        -- Expel Corruption
        {
            event = "SPELL_CAST_START",
            value = 117975,
            color = {242/255, 48/255, 116/255},
            show = true,
            entries = {
                {60 * 4 + 39.9, 1.5},
                {60 * 5 + 20.3, 1.5},
                {60 * 5 + 59.5, 1.5},
                {60 * 6 + 38.7, 1.5},
                {60 * 7 + 18.8, 1.5},
            }
        },
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic