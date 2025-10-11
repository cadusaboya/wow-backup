local _, LRP = ...

local instanceType = 1
local instance = 1
local encounter = 1

local heroic = {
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
    staticSpan = 168,
    warning = "This timeline assumes you stack all four bosses for the full duration of the encounter.",

    phases = {
    },

    events = {
        -- Amethyst Overload
        {
            event = "SPELL_CAST_SUCCESS",
            value = 115844,
            color = {130/255, 73/255, 171/255},
            show = true,
            entries = {
                {60 * 1 +  5.0, 2},
                {60 * 2 +  8.2, 2},
            }
        },

        -- Cobalt Overload
        {
            event = "SPELL_CAST_SUCCESS",
            value = 115840,
            color = {86/255, 62/255, 201/255},
            show = true,
            entries = {
                {60 * 1 +  5.0, 2},
                {60 * 2 +  8.2, 2},
            }
        },

        -- Jade Overload
        {
            event = "SPELL_CAST_SUCCESS",
            value = 115842,
            color = {61/255, 186/255, 76/255},
            show = true,
            entries = {
                {60 * 1 +  5.0, 2},
                {60 * 2 +  8.2, 2},
            }
        },

        -- Jasper Overload
        {
            event = "SPELL_CAST_SUCCESS",
            value = 115843,
            color = {214/255, 51/255, 81/255},
            show = true,
            entries = {
                {60 * 1 +  5.0, 2},
                {60 * 2 +  8.2, 2},
            }
        },

        -- Cobalt Mine
        {
            event = "SPELL_CAST_SUCCESS",
            value = 129424,
            color = {141/255, 130/255, 224/255},
            show = true,
            entries = {
                {60 * 0 + 13.2, 2},
                {60 * 0 + 26.1, 2},
                {60 * 0 + 39.1, 2},
                {60 * 0 + 52.0, 2},
                {60 * 1 +  6.6, 2},
                {60 * 1 + 19.1, 2},
                {60 * 1 + 32.5, 2},
                {60 * 1 + 45.5, 2},
                {60 * 1 + 58.4, 2},
                {60 * 2 + 11.4, 2},
                {60 * 2 + 24.4, 2},
                {60 * 2 + 37.3, 2},
            }
        },

        -- Jade Shards
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116223,
            color = {17/255, 217/255, 127/255},
            show = true,
            entries = {
                {60 * 0 + 11.6, 2},
                {60 * 0 + 22.9, 2},
                {60 * 0 + 34.2, 2},
                {60 * 0 + 45.5, 2},
                {60 * 0 + 56.5, 2},

                {60 * 1 +  6.6, 2},
                {60 * 1 + 17.5, 2},
                {60 * 1 + 27.7, 2},
                {60 * 1 + 39.0, 2},
                {60 * 1 + 50.3, 2},
                {60 * 2 +  1.7, 2},

                {60 * 2 + 13.0, 2},
                {60 * 2 + 24.4, 2},
                {60 * 2 + 35.7, 2},
                {60 * 2 + 47.0, 2},
            }
        },

        -- Jasper Chains
        {
            event = "SPELL_CAST_SUCCESS",
            value = 130395,
            color = {184/255, 127/255, 66/255},
            show = true,
            entries = {
                {60 * 0 + 16.2, 1},
                {60 * 0 + 35.8, 1},
                {60 * 0 + 55.2, 1},
                {60 * 1 + 14.3, 1},
                {60 * 1 + 34.2, 1},
                {60 * 1 + 53.6, 1},
                {60 * 2 + 13.0, 1},
                {60 * 2 + 32.5, 1},
            }
        },
	}
}

heroic = CopyTable(mythic)

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic