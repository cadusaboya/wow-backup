local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 5

local heroic = {
    phases = {
    },

    events = {
        -- Soul Engorgement (phase changes)
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1242133,
            show = false,
            entries = {
                {60 * 1 + 56.2},
                {60 * 1 + 56.2},

                {60 * 4 +  7.5},
                {60 * 4 +  7.5},

                {60 * 6 + 18.9},
                {60 * 6 + 18.9},
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1242133,
            show = false,
            entries = {
                {60 * 1 + 56.2, 24},
                {60 * 1 + 56.2, 24},

                {60 * 4 +  7.5, 24},
                {60 * 4 +  7.5, 24},

                {60 * 6 + 18.9, 24},
                {60 * 6 + 18.9, 24},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1242133,
            show = false,
            entries = {
                {60 * 2 + 20.2},
                {60 * 2 + 20.2},

                {60 * 4 +  7.5},
                {60 * 4 +  7.5},

                {60 * 6 + 18.9},
                {60 * 6 + 18.9},
            }
        },

        -- Collapsing Star
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233093,
            color = {41/255, 244/255, 255/255},
            show = true,
            entries = {
                {60 * 1 + 55.0, 25},
                {60 * 7 + 51.4, 44.6},
            }
        },

        -- Fel Devastation
        {
            event = "SPELL_AURA_APPLIED",
            value = 1227117,
            color = {47/255, 150/255, 64/255},
            show = true,
            entries = {
                {60 * 6 + 21.2, 4.5},
                {60 * 6 + 30.2, 4.5},
                {60 * 6 + 39.2, 4.5},

                {60 * 7 + 56.8, 4.5},
                {60 * 8 +  5.9, 4.5},
                {60 * 8 + 14.9, 4.5},
                {60 * 8 + 24.0, 4.5},
                {60 * 8 + 33.0,  3},
            }
        },

        -- Fel Rush
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233863,
            color = {43/255, 217/255, 165/255},
            show = true,
            entries = {
                {60 * 4 +  6.8, 24},
                {60 * 7 + 53.8, 42.2}
            }
        },

        -- The Hunt
        {
            event = "SPELL_CAST_START",
            value = 1227809,
            color = {232/255, 23/255, 72/255},
            show = true,
            entries = {
                {60 * 0 + 42.5, 6},
                {60 * 1 + 17.4, 6},

                {60 * 2 + 51.0, 6},
                {60 * 3 + 26.0, 6},

                {60 * 5 +  2.4, 6},
                {60 * 5 + 37.3, 6},

                {60 * 7 + 13.9, 6},
            }
        },

        -- Voidstep
        {
            event = "SPELL_CAST_START",
            value = 1227355,
            color = {71/255, 53/255, 232/255},
            show = true,
            entries = {
                {60 * 0 + 32.7, 2.5},
                {60 * 1 +  3.7, 2.5},
                {60 * 1 + 31.8, 2.5},

                {60 * 2 + 41.2, 2.5},
                {60 * 3 + 12.1, 2.5},
                {60 * 3 + 40.2, 2.5},

                {60 * 4 + 52.6, 2.5},
                {60 * 5 + 23.6, 2.5},
                {60 * 5 + 51.6, 2.5},

                {60 * 7 +  4.0, 2.5},
                {60 * 7 + 35.0, 2.5},
            }
        },

        -- Eye Beam
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1218103,
            color = {190/255, 70/255, 227/255},
            show = true,
            entries = {
                {60 * 0 + 19.7, 4},
                {60 * 0 + 54.6, 4},
                {60 * 1 + 29.5, 4},

                {60 * 2 + 28.3, 4},
                {60 * 3 +  3.2, 4},
                {60 * 3 + 38.1, 4},

                {60 * 4 + 39.6, 4},
                {60 * 5 + 14.5, 4},
                {60 * 5 + 49.4, 4},

                {60 * 6 + 51.1, 4},
                {60 * 7 + 25.9, 4},
            }
        },

        -- Spirit Bomb
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1242259,
            color = {95/255, 9/255, 153/255},
            show = true,
            entries = {
                {60 * 0 + 35.5, 8},
                {60 * 1 + 10.4, 8},
                {60 * 1 + 45.3, 8},

                {60 * 2 + 44.1, 8},
                {60 * 3 + 19.0, 8},
                {60 * 3 + 53.9, 8},

                {60 * 4 + 55.4, 8},
                {60 * 5 + 30.3, 8},
                {60 * 6 +  5.2, 8},

                {60 * 7 +  6.9, 8},
                {60 * 7 + 41.7, 8},
            }
        },

        -- Fracture
        {
            event = "SPELL_CAST_START",
            value = 1241833,
            color = {181/255, 142/255, 100/255},
            show = true,
            entries = {
                {60 * 0 + 15.1, 2.5},
                {60 * 0 + 50.0, 2.5},
                {60 * 1 + 24.8, 2.5},

                {60 * 2 + 23.7, 2.5},
                {60 * 2 + 58.6, 2.5},
                {60 * 3 + 33.4, 2.5},

                {60 * 4 + 35.0, 2.5},
                {60 * 5 +  9.9, 2.5},
                {60 * 5 + 44.8, 2.5},

                {60 * 6 + 46.5, 2.5},
                {60 * 7 + 21.3, 2.5},
            }
        },

        -- Devourer's Ire
        {
            event = "SPELL_CAST_START",
            value = 1222232,
            color = {240/255, 53/255, 125/255},
            show = true,
            entries = {
                {60 * 0 + 0.0, 13},
            }
        },
	}
}

local mythic = {
    phases = {
    },

    events = {
        -- Soul Tether (phase changes)
        {
            event = "SPELL_AURA_REMOVED",
            value = 1245978,
            show = false,
            entries = {
                {60 * 2 + 20.4},
                {60 * 2 + 20.4},

                {60 * 4 + 29.1},
                {60 * 4 + 29.1},

                {60 * 6 + 37.8},
                {60 * 6 + 37.8},
            }
        },

        -- Collapsing Star
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233093,
            color = {41/255, 244/255, 255/255},
            show = true,
            entries = {
                {60 * 1 + 55.1, 25},
                {60 * 7 +  6.1, 36.9},
            }
        },

        -- Fel Devastation
        {
            event = "SPELL_AURA_APPLIED",
            value = 1227117,
            color = {47/255, 150/255, 64/255},
            show = true,
            entries = {
                {60 * 6 + 16.1, 4.5},
                {60 * 6 + 25.2, 4.5},
                {60 * 6 + 34.1, 4.5},

                {60 * 7 + 11.5, 4.5},
                {60 * 7 + 20.5, 4.5},
                {60 * 7 + 29.5, 4.5},
                {60 * 7 + 38.5, 4.5},
            }
        },

        -- Fel Rush
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233863,
            color = {43/255, 217/255, 165/255},
            show = true,
            entries = {
                {60 * 4 +  4.6, 24},
                {60 * 7 +  8.5, 34.5}
            }
        },

        -- Sigil of Chains
        {
            event = "SPELL_CAST_START",
            value = 1240891,
            color = {245/255, 220/255, 59/255},
            show = true,
            entries = {
                {60 * 0 + 39.5, 2.5},
                {60 * 1 + 13.6, 2.5},

                {60 * 2 + 48.2, 2.5},
                {60 * 3 + 22.3, 2.5},

                {60 * 4 + 56.8, 2.5},
                {60 * 5 + 30.8, 2.5},
            }
        },

        -- The Hunt
        -- Just initial debuff applications (out of the 3)
        {
            value = 1227809,
            color = {232/255, 23/255, 72/255},
            show = true,
            entries = {
                {60 * 0 + 42.0, 6},
                {60 * 1 + 16.0, 6},
                {60 * 2 + 50.7, 6},
                {60 * 3 + 24.8, 6},
                {60 * 4 + 59.6, 6},
                {60 * 5 + 33.6, 6},
                {60 * 6 + 45.5, 6},
            }
        },

        -- Voidstep
        {
            event = "SPELL_CAST_START",
            value = 1227355,
            color = {71/255, 53/255, 232/255},
            show = true,
            entries = {
                {60 * 0 + 26.6, 2.5},
                {60 * 1 +  0.3, 2.5},

                {60 * 2 + 35.4, 2.5},
                {60 * 3 +  9.1, 2.5},

                {60 * 4 + 44.1, 2.5},
                {60 * 5 + 17.9, 2.5},

                {60 * 6 + 47.1, 2.5},
            }
        },

        -- Eye Beam
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1218103,
            color = {190/255, 70/255, 227/255},
            show = true,
            entries = {
                {60 * 0 + 19.7, 4},
                {60 * 0 + 53.7, 4},
                {60 * 1 + 27.8, 4},

                {60 * 2 + 28.5, 4},
                {60 * 3 +  2.5, 4},
                {60 * 3 + 36.6, 4},

                {60 * 4 + 37.2, 4},
                {60 * 5 + 11.3, 4},
                {60 * 5 + 45.4, 4},
            }
        },

        -- Spirit Bomb
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1242259,
            color = {95/255, 9/255, 153/255},
            show = true,
            entries = {
                {60 * 0 + 35.1, 8},
                {60 * 1 +  9.2, 8},
                {60 * 1 + 43.3, 8},

                {60 * 2 + 44.0, 8},
                {60 * 3 + 18.1, 8},
                {60 * 3 + 52.1, 8},

                {60 * 4 + 52.8, 8},
                {60 * 5 + 26.8, 8},
                {60 * 6 +  0.9, 8},

                {60 * 6 + 55.7, 8},
            }
        },

        -- Fracture
        {
            event = "SPELL_CAST_START",
            value = 1241833,
            color = {181/255, 142/255, 100/255},
            show = true,
            entries = {
                {60 * 0 + 15.1, 2.5},
                {60 * 0 + 49.2, 2.5},
                {60 * 1 + 23.3, 2.5},

                {60 * 2 + 23.9, 2.5},
                {60 * 2 + 58.0, 2.5},
                {60 * 3 + 32.1, 2.5},

                {60 * 4 + 32.7, 2.5},
                {60 * 5 +  6.8, 2.5},
                {60 * 5 + 40.9, 2.5},

                {60 * 6 + 42.5, 2.5},
            }
        },

        -- Devourer's Ire
        {
            event = "SPELL_CAST_START",
            value = 1222232,
            color = {240/255, 53/255, 125/255},
            show = true,
            entries = {
                {60 * 0 + 0.0, 13},
            }
        },
	}
}

do
    local newEntries = {}

    for _, eventInfo in ipairs(mythic.events) do
        if eventInfo.value == 1227809 then
            for _, entry in ipairs(eventInfo.entries) do
                tAppendAll(
                    newEntries,
                    {
                        entry,
                        {entry[1] +  6.5, 3.5},
                        {entry[1] + 10.5, 3.5},
                    }
                )
            end

            eventInfo.entries = newEntries
        end
    end
end

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic