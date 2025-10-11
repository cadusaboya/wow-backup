local _, LRP = ...

local instanceType = 1
local instance = 2
local encounter = 1

local heroic = {
    staticSpan = 600,

    phases = {
    },

    events = {
	}
}

local mythic = {
    staticSpan = 425,

    phases = {
        {
            event = "SPELL_CAST_START",
            value = 123791, -- Song of the Empress
            count = 2,
            name = "Platform 2",
            shortName = "Platform 2"
        },
        {
            event = "SPELL_CAST_START",
            value = 123791, -- Song of the Empress
            count = 3,
            name = "Platform 3",
            shortName = "Platform 3"
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 124018, -- Pheromones of Zeal
            count = 1,
            name = "Phase 2",
            shortName = "P2"
        },
    },

    phase3 = {
        -- Song of the Empress
        {
            event = "SPELL_CAST_START",
            value = 123791,
            show = false,
            entries = {
                {60 * 0 +  6.8},
                {60 * 0 + 53.3},
                {60 * 2 + 20.8},
                {60 * 3 + 58.0},
            }
        },

        -- Pheromones of Zeal
        {
            event = "SPELL_CAST_SUCCESS",
            value = 124018,
            show = false,
            entries = {
                {60 * 3 + 49.9},
            }
        },

        -- Attenuation
        {
            event = "SPELL_CAST_START",
            value = 127834,
            color = {109/255, 27/255, 181/255},
            show = true,
            entries = {
                {60 * 4 + 17.8, 2},
                {60 * 4 + 56.3, 2},
            }
        },

        -- Convert
        {
            event = "SPELL_CAST_START",
            value = 122740,
            color = {224/255, 76/255, 237/255},
            show = true,
            entries = {
                {60 * 4 + 50.3, 1},
            }
        },

        -- Force and Verve
        {
            event = "SPELL_CAST_START",
            value = 122713,
            color = {181/255, 138/255, 100/255},
            show = true,
            entries = {
                {60 * 4 + 38.0, 2},
                {60 * 5 + 28.2, 2},
            }
        },

        -- Inhale
        {
            event = "SPELL_CAST_START",
            value = 122852,
            color = {245/255, 182/255, 66/255},
            show = true,
            entries = {
                {60 * 4 +  9.3, 2},
            }
        },
    },

    events = {
        -- Song of the Empress
        {
            event = "SPELL_CAST_START",
            value = 123791,
            show = false,
            entries = {
                {60 * 0 +  6.4},
                {60 * 0 + 45.3},
                {60 * 2 + 50.0},
                {60 * 5 + 56.1},
            }
        },

        -- Pheromones of Zeal
        {
            event = "SPELL_CAST_SUCCESS",
            value = 124018,
            show = false,
            entries = {
                {60 * 5 + 48.0},
            }
        },

        -- Attenuation
        {
            event = "SPELL_CAST_START",
            value = 127834,
            color = {109/255, 27/255, 181/255},
            show = true,
            entries = {
                {60 * 1 +  6.4, 2},
                {60 * 1 + 38.7, 2},
                {60 * 2 + 19.2, 2},
            }
        },

        -- Convert
        {
            event = "SPELL_CAST_START",
            value = 122740,
            color = {224/255, 76/255, 237/255},
            show = true,
            entries = {
                {60 * 3 + 15.9, 1},
                {60 * 3 + 49.8, 1},
                {60 * 4 + 30.4, 1},
                {60 * 5 + 10.8, 1},
            }
        },

        -- Force and Verve
        {
            event = "SPELL_CAST_START",
            value = 122713,
            color = {181/255, 138/255, 100/255},
            show = true,
            entries = {
                {60 * 0 + 23.8, 2},
            }
        },

        -- Inhale
        {
            event = "SPELL_CAST_START",
            value = 122852,
            color = {245/255, 182/255, 66/255},
            show = true,
            entries = {
                {60 * 1 + 20.6, 2},
                {60 * 1 + 52.9, 2},
                {60 * 2 + 11.1, 2},
                {60 * 3 +  7.8, 2},
                {60 * 3 + 41.7, 2},
                {60 * 4 +  4.4, 2},
                {60 * 4 + 22.2, 2},
                {60 * 4 + 45.0, 2},
                {60 * 5 +  2.8, 2},
                {60 * 5 + 25.4, 2},
            }
        },

        -- Exhale
        {
            event = "SPELL_CAST_START",
            value = 122761,
            color = {145/255, 227/255, 250/255},
            show = true,
            entries = {
                {60 * 1 + 29.0, 2},
                {60 * 2 +  1.4, 2},
                {60 * 2 + 33.4, 2},
                {60 * 3 + 22.4, 2},
                {60 * 3 + 56.3, 2},
                {60 * 4 + 14.2, 2},
                {60 * 4 + 36.8, 2},
                {60 * 4 + 54.7, 2},
                {60 * 5 + 17.3, 2},
                {60 * 5 + 35.2, 2},
            }
        },
	}
}

LRP:AddTimeToTimeline(mythic.phase3, -(60 * 3 + 49.9))
LRP:AddTimeToTimeline(mythic.phase3, 60 * 5 + 48.0)
LRP:MergeTimeline(mythic.phase3, mythic.events)

heroic = CopyTable(mythic)

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic