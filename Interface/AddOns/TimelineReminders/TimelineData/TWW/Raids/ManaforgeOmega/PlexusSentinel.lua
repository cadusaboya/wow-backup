local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 1

local heroic = {
    phases = {
        -- First rotation
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220489, -- Protocol: Purge
            count = 1,
            name = "Phase 2 (1)",
            shortName = "P2 (1)"
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364, -- Powered Automaton
            count = 2,
            name = "Phase 1 (2)",
            shortName = "P1 (2)"
        },

        -- Second rotation
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220553, -- Protocol: Purge
            count = 1,
            name = "Phase 2 (2)",
            shortName = "P2 (2)"
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364, -- Powered Automaton
            count = 3,
            name = "Phase 1 (3)",
            shortName = "P1 (3)"
        },

        -- Third rotation
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220555, -- Protocol: Purge
            count = 1,
            name = "Phase 2 (3)",
            shortName = "P2 (3)"
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364, -- Powered Automaton
            count = 4,
            name = "Phase 1 (4)",
            shortName = "P1 (4)"
        },
    },

    events = {
        -- Powered Automaton
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364,
            show = false,
            entries = {
                {60 * 0 +  0.0},
                {60 * 1 + 40.1},
                {60 * 4 +  5.1},
                {60 * 6 + 39.5},
            }
        },
        -- Not shown, so doesn't require a duration
        {
            event = "SPELL_AURA_APPLIED",
            value = 1223364,
            show = false,
            entries = {
                {60 * 0 +  0.0},
                {60 * 1 + 40.1},
                {60 * 4 +  5.1},
                {60 * 6 + 39.5},
            }
        },
        -- 4th be omitted (end of fight)
        {
            event = "SPELL_AURA_REMOVED",
            value = 1223364,
            show = false,
            entries = {
                {60 * 1 +  5.1},
                {60 * 3 + 20.1},
                {60 * 5 + 41.4},
            }
        },

        -- Protocol Purge (1)
        {
            event = "SPELL_CAST_START",
            value = 1220489,
            show = false,
            entries = {
                {60 * 1 +  0.9, 5}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220489,
            show = false,
            entries = {
                {60 * 1 +  5.9, 5}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1220618,
            show = false,
            entries = {
                {60 * 1 + 5.9, 32.0}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1220618,
            show = false,
            entries = {
                {60 * 1 + 37.9}
            }
        },

        -- Protocol Purge (2)
        {
            event = "SPELL_CAST_START",
            value = 1220553,
            show = false,
            entries = {
                {60 * 3 + 15.1, 5}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220553,
            show = false,
            entries = {
                {60 * 3 + 20.1}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1220981,
            show = false,
            entries = {
                {60 * 3 + 20.1, 43.6}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1220981,
            show = false,
            entries = {
                {60 * 4 +  3.7}
            }
        },

        -- Protocol Purge (3)
        {
            event = "SPELL_CAST_START",
            value = 1220555,
            show = false,
            entries = {
                {60 * 5 + 36.4, 5}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220555,
            show = false,
            entries = {
                {60 * 5 + 41.4}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1220982,
            show = false,
            entries = {
                {60 * 5 + 41.4, 56.4}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1220982,
            show = false,
            entries = {
                {60 * 6 + 37.8}
            }
        },

        -- Protocol Purge (all)
        -- Aura applied
        {
            value = 1220618,
            show = true,
            color = {247/255, 27/255, 108/255},
            entries = {
                {60 * 1 +  5.9, 32.0},
                {60 * 3 + 20.1, 43.6},
                {60 * 5 + 41.4, 56.4}
            }
        },

        -- Eradicating Salvo
        {
            event = "SPELL_CAST_START",
            value = 1219531,
            show = true,
            color = {219/255, 103/255, 245/255},
            entries = {
                {60 * 0 + 30.5, 7.5},

                {60 * 2 +  6.9, 7.5},
                {60 * 2 + 41.0, 7.5},

                {60 * 4 + 31.9, 7.5},
                {60 * 5 +  6.0, 7.5},

                {60 * 7 +  6.2, 7.5},
                {60 * 7 + 43.9, 7.5},
                {60 * 8 + 17.9, 7.5},
                {60 * 8 + 51.9, 7.5},
            }
        },

        -- Manifest Matrices
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1219450,
            show = true,
            color = {107/255, 64/255, 227/255},
            entries = {
                {60 * 0 + 12.9, 6.2},
                {60 * 0 + 47.0, 6.2},

                {60 * 1 + 47.0, 6.2},
                {60 * 2 + 22.3, 6.2},
                {60 * 2 + 57.6, 6.2},

                {60 * 4 + 12.0, 6.2},
                {60 * 4 + 47.3, 6.2},
                {60 * 5 + 22.6, 6.2},

                {60 * 6 + 46.3, 6.2},
                {60 * 7 + 21.5, 6.2},
                {60 * 7 + 56.8, 6.2},
                {60 * 8 + 32.0, 6.2},
            }
        },

        -- Obliteration Arcanocannon
        {
            event = "SPELL_CAST_START",
            value = 1219263,
            show = true,
            color = {156/255, 255/255, 255/255},
            entries = {
                {60 * 0 + 21.9, 6},
                {60 * 0 + 54.8, 6},

                {60 * 1 + 58.4, 6},
                {60 * 2 + 33.7, 6},
                {60 * 3 +  9.0, 6},

                {60 * 4 + 22.1, 6},
                {60 * 4 + 56.2, 6},
                {60 * 5 + 30.3, 6},

                {60 * 6 + 56.5, 6},
                {60 * 7 + 30.4, 6},
                {60 * 8 +  6.9, 6},
                {60 * 8 + 42.2, 6},
            }
        },
    },
}

local mythic = {
    phases = {
        -- First rotation
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220489, -- Protocol: Purge
            count = 1,
            name = "Phase 2 (1)",
            shortName = "P2 (1)"
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364, -- Powered Automaton
            count = 2,
            name = "Phase 1 (2)",
            shortName = "P1 (2)"
        },

        -- Second rotation
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220553, -- Protocol: Purge
            count = 1,
            name = "Phase 2 (2)",
            shortName = "P2 (2)"
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364, -- Powered Automaton
            count = 3,
            name = "Phase 1 (3)",
            shortName = "P1 (3)"
        },

        -- Third rotation
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220555, -- Protocol: Purge
            count = 1,
            name = "Phase 2 (3)",
            shortName = "P2 (3)"
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364, -- Powered Automaton
            count = 4,
            name = "Phase 1 (4)",
            shortName = "P1 (4)"
        },
    },

    events = {
        -- Powered Automaton
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1223364,
            show = false,
            entries = {
                {60 * 0 +  0.0},
                {60 * 1 + 54.5},
                {60 * 4 + 24.6},
                {60 * 7 +  1.8},
            }
        },
        -- Not shown, so doesn't require a duration
        {
            event = "SPELL_AURA_APPLIED",
            value = 1223364,
            show = false,
            entries = {
                {60 * 0 +  0.0},
                {60 * 1 + 54.5},
                {60 * 4 + 24.6},
                {60 * 7 +  1.8},
            }
        },
        -- 4th be omitted (end of fight)
        {
            event = "SPELL_AURA_REMOVED",
            value = 1223364,
            show = false,
            entries = {
                {60 * 1 +  5.7},
                {60 * 3 + 29.9},
                {60 * 6 +  2.3},
            }
        },

        -- Protocol Purge (1)
        {
            event = "SPELL_CAST_START",
            value = 1220489,
            show = false,
            entries = {
                {60 * 1 +  0.7, 5}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220489,
            show = false,
            entries = {
                {60 * 1 +  5.7, 5}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1220618,
            show = false,
            entries = {
                {60 * 1 + 5.7, 46.8}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1220618,
            show = false,
            entries = {
                {60 * 1 + 52.5}
            }
        },

        -- Protocol Purge (2)
        {
            event = "SPELL_CAST_START",
            value = 1220553,
            show = false,
            entries = {
                {60 * 3 + 24.8, 5}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220553,
            show = false,
            entries = {
                {60 * 3 + 29.8}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1220981,
            show = false,
            entries = {
                {60 * 3 + 29.9, 53.7}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1220981,
            show = false,
            entries = {
                {60 * 4 + 23.6}
            }
        },

        -- Protocol Purge (3)
        {
            event = "SPELL_CAST_START",
            value = 1220555,
            show = false,
            entries = {
                {60 * 5 + 57.3, 5}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1220555,
            show = false,
            entries = {
                {60 * 6 +  2.3}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1220982,
            show = false,
            entries = {
                {60 * 6 +  2.3, 58.1}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1220982,
            show = false,
            entries = {
                {60 * 7 +  0.4}
            }
        },

        -- Protocol Purge (all)
        -- Aura applied
        {
            value = 1220618,
            show = true,
            color = {247/255, 27/255, 108/255},
            entries = {
                {60 * 1 +  5.7, 46.8},
                {60 * 3 + 29.9, 53.7},
                {60 * 6 +  2.3, 58.1}
            }
        },

        -- Eradicating Salvo
        {
            event = "SPELL_CAST_START",
            value = 1219531,
            show = true,
            color = {219/255, 103/255, 245/255},
            entries = {
                {60 * 0 + 40.8, 7.5},

                {60 * 2 + 14.1, 7.5},
                {60 * 2 + 45.8, 7.5},
                {60 * 3 + 17.5, 7.5},

                {60 * 4 + 42.9, 7.5},
                {60 * 5 + 14.6, 7.5},
                {60 * 5 + 49.6, 7.5},

                {60 * 7 + 20.1, 7.5},
                {60 * 7 + 55.4, 7.5},
                {60 * 8 + 29.6, 7.5},
            }
        },

        -- Manifest Matrices
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1219450,
            show = true,
            color = {107/255, 64/255, 227/255},
            entries = {
                {60 * 0 + 11.3, 6.2},
                {60 * 0 + 39.5, 6.2},

                {60 * 2 +  0.2, 6.2},
                {60 * 2 + 28.3, 6.2},
                {60 * 2 + 56.4, 6.2},

                {60 * 4 + 30.3, 6.2},
                {60 * 4 + 55.9, 6.2},
                {60 * 5 + 25.2, 6.2},
                {60 * 5 + 48.3, 6.2},

                {60 * 7 +  7.5, 6.2},
                {60 * 7 + 30.7, 6.2},
                {60 * 7 + 53.7, 6.2},
                {60 * 8 + 24.3, 6.2},
            }
        },

        -- Obliteration Arcanocannon
        {
            event = "SPELL_CAST_START",
            value = 1219263,
            show = true,
            color = {156/255, 255/255, 255/255},
            entries = {
                {60 * 0 + 21.6, 6},
                {60 * 0 + 52.5, 6},

                {60 * 2 +  6.7, 6},
                {60 * 2 + 34.8, 6},
                {60 * 3 +  2.9, 6},

                {60 * 4 + 36.9, 6},
                {60 * 5 +  4.9, 6},
                {60 * 5 + 32.9, 6},

                {60 * 7 + 14.0, 6},
                {60 * 7 + 42.0, 6},
                {60 * 8 + 12.5, 6},
            }
        },
    },
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic