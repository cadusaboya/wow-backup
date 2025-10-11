local _, LRP = ...

local instanceType = 1
local instance = 1
local encounter = 2

local heroic = {
    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244533, -- Spirit of the Fist
            count = 1,
            name = "Spirit of the Fist",
            shortName = "Fist"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244535, -- Spirit of the Spear
            count = 1,
            name = "Spirit of the Spear",
            shortName = "Spear"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244534, -- Spirit of the Staff
            count = 1,
            name = "Spirit of the Staff",
            shortName = "Staff"
        },
    },

    events = {-- Spirit of the Fist
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244533,
            show = false,
            entries = {
                {60 * 0 + 16.6, 1}
            }
        },

        -- Spirit of the Spear
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244535,
            show = false,
            entries = {
                {60 * 1 + 58.5, 1}
            }
        },

        -- Spirit of the Staff
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244534,
            show = false,
            entries = {
                {60 * 3 + 46.6, 1}
            }
        },

        -- Epicenter
        {
            event = "SPELL_AURA_APPLIED",
            value = 116018,
            color = {214/255, 149/255, 103/255},
            show = true,
            entries = {
                {60 * 0 + 42.9, 8},
                {60 * 1 + 14.8, 8},
                {60 * 1 + 47.2, 8},
            }
        },

        -- Lightning Fists
        {
            event = "SPELL_CAST_START",
            value = 116295,
            color = {83/255, 171/255, 230/255},
            show = true,
            entries = {
                {60 * 0 + 27.9, 2},
                {60 * 0 + 53.8, 2},
                {60 * 1 +  8.3, 2},
                {60 * 1 + 22.5, 2},
                {60 * 1 + 35.4, 2},
            }
        },

        -- Lightning Lash
        {
            event = "SPELL_CAST_SUCCESS",
            value = 131788,
            color = {115/255, 230/255, 193/255},
            show = true,
            entries = {
                {60 * 0 + 24.6, 2},
                {60 * 0 + 31.4, 2},
                {60 * 0 + 39.5, 2},
                {60 * 0 + 57.3, 2},
                {60 * 1 +  5.3, 2},
                {60 * 1 + 19.7, 2},
                {60 * 1 + 28.0, 2},
                {60 * 1 + 38.9, 2},
            }
        },

        -- Wildfire Spark
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116784,
            color = {245/255, 171/255, 44/255},
            show = true,
            entries = {
                {60 * 2 +  9.9, 5},
                {60 * 2 + 20.8, 5},
                {60 * 2 + 32.1, 5},
                {60 * 2 + 43.4, 5},
                {60 * 2 + 54.8, 5},
                {60 * 3 +  7.7, 5},
                {60 * 3 + 22.3, 5},
                {60 * 3 + 33.7, 5},
            }
        },

        -- Flaming Spear
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116942,
            color = {245/255, 124/255, 49/255},
            show = true,
            entries = {
                {60 * 2 +  8.6, 2},
                {60 * 2 + 16.6, 2},
                {60 * 2 + 26.6, 2},
                {60 * 2 + 42.1, 2},
                {60 * 2 + 50.1, 2},
                {60 * 2 + 58.2, 2},
                {60 * 3 + 12.2, 2},
                {60 * 3 + 21.1, 2},
                {60 * 3 + 29.1, 2},
                {60 * 3 + 37.1, 2},
            }
        },

        -- Arcane Velocity
        {
            event = "SPELL_AURA_APPLIED",
            value = 116364,
            color = {245/255, 88/255, 232/255},
            show = true,
            entries = {
                {60 * 4 +  1.2, 8},
                {60 * 4 + 32.0, 8},
                {60 * 5 +  4.4, 8},
            }
        },

        -- Arcane Resonance
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116417,
            color = {117/255, 86/255, 209/255},
            show = true,
            entries = {
                {60 * 4 + 10.9, 14},
                {60 * 4 + 27.1, 14},
                {60 * 4 + 43.3, 14},
                {60 * 5 +  2.8, 14},
                {60 * 5 + 18.9, 14},
            }
        },

        -- Arcane Shock
        {
            event = "SPELL_CAST_SUCCESS",
            value = 131790,
            color = {233/255, 174/255, 235/255},
            show = true,
            entries = {
                {60 * 3 + 56.6, 2},
                {60 * 4 + 13.2, 2},
                {60 * 4 + 23.3, 2},
                {60 * 4 + 29.3, 2},
                {60 * 4 + 42.1, 2},
                {60 * 4 + 52.1, 2},
                {60 * 5 +  0.1, 2},
                {60 * 5 + 14.5, 2},
            }
        },
	}
}

local mythic = {
    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244534, -- Spirit of the Staff
            count = 1,
            name = "Spirit of the Staff",
            shortName = "Staff"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244535, -- Spirit of the Spear
            count = 1,
            name = "Spirit of the Spear",
            shortName = "Spear"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244528, -- Spirit of the Shield
            count = 1,
            name = "Spirit of the Shield",
            shortName = "Shield"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244533, -- Spirit of the Fist
            count = 1,
            name = "Spirit of the Fist",
            shortName = "Fist"
        },
    },

    events = {
        -- Spirit of the Staff
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244534,
            show = false,
            entries = {
                {60 * 0 + 11.4, 1}
            }
        },

        -- Spirit of the Spear
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244535,
            show = false,
            entries = {
                {60 * 1 + 57.1, 1}
            }
        },

        -- Spirit of the Shield
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244528,
            show = false,
            entries = {
                {60 * 3 + 42.0, 1}
            }
        },

        -- Spirit of the Fist
        {
            event = "SPELL_AURA_APPLIED",
            value = 1244533,
            show = false,
            entries = {
                {60 * 5 + 53.2, 1}
            }
        },

        -- Arcane Velocity
        {
            event = "SPELL_AURA_APPLIED",
            value = 116364,
            color = {245/255, 88/255, 232/255},
            show = true,
            entries = {
                {60 * 0 + 22.7, 8},
                {60 * 0 + 57.1, 8},
                {60 * 1 + 27.9, 8},
            }
        },

        -- Arcane Resonance
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116417,
            color = {117/255, 86/255, 209/255},
            show = true,
            entries = {
                {60 * 0 + 31.2, 14},
                {60 * 0 + 47.3, 14},
                {60 * 1 +  5.4, 14},
                {60 * 1 + 20.8, 14},
                {60 * 1 + 36.0, 14},
                {60 * 1 + 51.6, 14},
            }
        },

        -- Arcane Shock
        {
            event = "SPELL_CAST_SUCCESS",
            value = 131790,
            color = {233/255, 174/255, 235/255},
            show = true,
            entries = {
                {60 * 0 + 33.0, 2},
                {60 * 0 + 41.0, 2},
                {60 * 0 + 51.0, 2},
                {60 * 1 +  9.5, 2},
                {60 * 1 + 17.5, 2},
                {60 * 1 + 27.5, 2},
                {60 * 1 + 42.1, 2},
                {60 * 1 + 50.1, 2},
            }
        },

        -- Wildfire Spark
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116784,
            color = {245/255, 171/255, 44/255},
            show = true,
            entries = {
                {60 * 2 +  9.7, 5},
                {60 * 2 + 21.0, 5},
                {60 * 2 + 38.9, 5},
                {60 * 2 + 51.8, 5},
                {60 * 3 +  8.0, 5},
                {60 * 3 + 19.3, 5},
                {60 * 3 + 35.5, 5},
            }
        },

        -- Flaming Spear
        {
            event = "SPELL_CAST_SUCCESS",
            value = 116942,
            color = {245/255, 124/255, 49/255},
            show = true,
            entries = {
                {60 * 2 +  5.6, 2},
                {60 * 2 + 15.7, 2},
                {60 * 2 + 23.7, 2},
                {60 * 2 + 31.7, 2},
                {60 * 2 + 42.5, 2},
                {60 * 2 + 50.6, 2},
                {60 * 2 + 58.6, 2},
                {60 * 3 +  6.6, 2},
                {60 * 3 + 21.2, 2},
                {60 * 3 + 32.6, 2},
            }
        },

        -- Siphoning Shield
        {
            event = "SPELL_CAST_SUCCESS",
            value = 117203,
            color = {219/255, 72/255, 136/255},
            show = true,
            entries = {
                {60 * 3 + 46.8, 5},
                {60 * 4 + 27.3, 5},
                {60 * 5 +  4.5, 5},
            }
        },

        -- Shadowburn
        {
            event = "SPELL_CAST_SUCCESS",
            value = 131792,
            color = {146/255, 30/255, 230/255},
            show = true,
            entries = {
                {60 * 3 + 55.1, 2},
                {60 * 4 +  4.6, 2},
                {60 * 4 + 20.3, 2},
                {60 * 4 + 34.2, 2},
                {60 * 4 + 41.4, 2},
                {60 * 4 + 56.8, 2},
                {60 * 5 +  4.1, 2},
                {60 * 5 + 13.8, 2},
                {60 * 5 + 24.0, 2},
                {60 * 5 + 35.7, 2},
            }
        },

        -- Epicenter
        {
            event = "SPELL_AURA_APPLIED",
            value = 116018,
            color = {214/255, 149/255, 103/255},
            show = true,
            entries = {
                {60 * 6 + 16.2, 8},
                {60 * 6 + 48.6, 8},
                {60 * 7 + 20.2, 8},
            }
        },

        -- Lightning Fists
        {
            event = "SPELL_CAST_START",
            value = 116295,
            color = {83/255, 171/255, 230/255},
            show = true,
            entries = {
                {60 * 6 +  4.5, 2},
                {60 * 6 + 27.2, 2},
                {60 * 6 + 40.2, 2},
                {60 * 6 + 59.6, 2},
                {60 * 7 + 14.2, 2},
                {60 * 7 + 28.7, 2},
            }
        },

        -- Lightning Lash
        {
            event = "SPELL_CAST_SUCCESS",
            value = 131788,
            color = {115/255, 230/255, 193/255},
            show = true,
            entries = {
                {60 * 6 +  9.8, 2},
                {60 * 6 + 32.4, 2},
                {60 * 6 + 45.4, 2},
                {60 * 7 +  4.9, 2},
                {60 * 7 + 24.3, 2},
            }
        },
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic