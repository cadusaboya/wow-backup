local _, LRP = ...

local instanceType = 1
local instance = 2
local encounter = 5

local heroic = {
    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 122540,
            count = 1,
            name = "Phase 2",
            shortName = "P2"
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 122540,
            count = 1,
            name = "Phase 3",
            shortName = "P3"
        },
    },

    events = {
        -- Amber Carapace
        {
            event = "SPELL_AURA_APPLIED",
            value = 122540,
            color = {165/255, 224/255, 242/255},
            show = true,
            entries = {
                {60 * 1 + 16.0, 103.7}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 122540,
            show = false,
            entries = {
                {60 * 2 + 59.7}
            }
        },

        -- Amber Scalpel
        {
            event = "SPELL_CAST_SUCCESS",
            value = 121994,
            color = {245/255, 135/255, 24/255},
            show = true,
            entries = {
                {60 * 0 +  8.5, 10},
                {60 * 0 + 59.8, 10},
                {60 * 1 + 50.1, 10},
                {60 * 2 + 40.3, 10},
            }
        },

        -- Parasitic Growth
        {
            event = "SPELL_CAST_SUCCESS",
            value = 121949,
            color = {235/255, 94/255, 242/255},
            show = true,
            entries = {
                {60 * 0 + 19.4, 20},
                {60 * 0 + 55.0, 20},
                {60 * 1 + 30.6, 20},
                {60 * 2 +  6.2, 20},
                {60 * 3 + 19.1, 20},
                {60 * 3 + 54.8, 20},
                {60 * 4 + 30.4, 11},
            }
        },

        -- Reshape Life
        {
            event = "SPELL_CAST_SUCCESS",
            value = 122784,
            color = {245/255, 196/255, 64/255},
            show = true,
            entries = {
                {60 * 0 + 21.0, 2},
                {60 * 1 + 11.2, 2},
                {60 * 2 +  1.4, 2},

                {60 * 3 + 15.9, 2},
                {60 * 3 + 32.1, 2},
                {60 * 3 + 48.3, 2},
                {60 * 4 +  4.5, 2},
                {60 * 4 + 20.7, 2},
                {60 * 4 + 36.9, 2},
            }
        },

        -- Amber Explosion
        {
            event = "SPELL_CAST_START",
            value = 122402,
            color = {247/255, 17/255, 56/255},
            show = true,
            entries = {
                {60 * 2 + 11.1, 2.5},
            }
        },

        -- Massive Stomp
        {
            event = "SPELL_CAST_START",
            value = 122408,
            color = {204/255, 198/255, 192/255},
            show = true,
            entries = {
                {60 * 1 + 37.1, 1.5},
                {60 * 1 + 56.5, 1.5},
                {60 * 2 + 20.1, 1.5},
                {60 * 2 + 45.1, 1.5},
            }
        },

        -- Fling
        {
            event = "SPELL_CAST_START",
            value = 122413,
            color = {214/255, 170/255, 111/255},
            show = true,
            entries = {
                {60 * 1 + 50.0, 2},
                {60 * 2 + 17.6, 2},
            }
        },

        -- Concentrated Mutation
        {
            event = "SPELL_AURA_APPLIED",
            value = 122556,
            color = {191/255, 62/255, 42/255},
            show = true,
            entries = {
                {60 * 2 + 59.7, 101.5},
            }
        },
	}
}

local mythic = {
    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 122540,
            count = 1,
            name = "Phase 2",
            shortName = "P2"
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 122540,
            count = 1,
            name = "Phase 3",
            shortName = "P3"
        },
    },

    events = {
        -- Amber Carapace
        {
            event = "SPELL_AURA_APPLIED",
            value = 122540,
            color = {165/255, 224/255, 242/255},
            show = true,
            entries = {
                {60 * 4 + 5.7, 132.6}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 122540,
            show = false,
            entries = {
                {60 * 6 + 18.3}
            }
        },

        -- Amber Scalpel
        {
            event = "SPELL_CAST_SUCCESS",
            value = 121994,
            color = {245/255, 135/255, 24/255},
            show = true,
            entries = {
                {60 * 0 +  9.3, 10},
                {60 * 0 + 59.6, 10},
                {60 * 1 + 49.7, 10},
                {60 * 2 + 39.9, 10},
                {60 * 3 + 30.1, 10},
                {60 * 4 + 20.3, 10},
                {60 * 5 + 10.4, 10},
                {60 * 6 +  0.5, 10},
            }
        },

        -- Parasitic Growth
        {
            event = "SPELL_CAST_SUCCESS",
            value = 121949,
            color = {235/255, 94/255, 242/255},
            show = true,
            entries = {
                {60 * 0 + 23.9, 20},
                {60 * 0 + 59.6, 20},
                {60 * 1 + 35.1, 20},
                {60 * 2 + 10.8, 20},
                {60 * 2 + 54.5, 20},
                {60 * 3 + 43.9, 20},
                {60 * 4 + 34.8, 20},
                {60 * 5 + 25.0, 20},
                {60 * 6 + 34.5, 20},
                {60 * 7 + 10.1, 20},
                {60 * 7 + 45.7,  4},
            }
        },

        -- Reshape Life
        {
            event = "SPELL_CAST_SUCCESS",
            value = 122784,
            color = {245/255, 196/255, 64/255},
            show = true,
            entries = {
                {60 * 0 + 20.7, 2},
                {60 * 1 + 10.9, 2},
                {60 * 2 +  1.1, 2},
                {60 * 2 + 51.2, 2},
                {60 * 3 + 41.4, 2},
                {60 * 4 + 31.6, 2},
                {60 * 5 + 21.8, 2},
                {60 * 6 + 11.9, 2},
                {60 * 7 +  2.0, 2},
                {60 * 7 + 18.2, 2},
                {60 * 7 + 34.3, 2},
            }
        },

        -- Amber Explosion
        {
            event = "SPELL_CAST_START",
            value = 122402,
            color = {247/255, 17/255, 56/255},
            show = true,
            entries = {
                {60 * 5 +  1.1, 2.5},
                {60 * 5 + 48.0, 2.5},
            }
        },

        -- Massive Stomp
        {
            event = "SPELL_CAST_START",
            value = 122408,
            color = {204/255, 198/255, 192/255},
            show = true,
            entries = {
                {60 * 4 + 27.1, 1.5},
                {60 * 4 + 48.2, 1.5},
                {60 * 5 + 18.2, 1.5},
                {60 * 5 + 43.2, 1.5},
                {60 * 6 +  4.2, 1.5},
            }
        },

        -- Fling
        {
            event = "SPELL_CAST_START",
            value = 122413,
            color = {214/255, 170/255, 111/255},
            show = true,
            entries = {
                {60 * 4 + 40.0, 2},
                {60 * 5 + 15.7, 2},
                {60 * 5 + 52.9, 2},
            }
        },

        -- Concentrated Mutation
        {
            event = "SPELL_AURA_APPLIED",
            value = 122556,
            color = {191/255, 62/255, 42/255},
            show = true,
            entries = {
                {60 * 6 + 18.3, 91},
            }
        },
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic