local _, LRP = ...

local instanceType = 1
local instance = 2
local encounter = 8

local heroic = {
    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 1,
            name = "Platform 2",
            shortName = "P1 (2)"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 2,
            name = "Platform 3",
            shortName = "P1 (3)"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 3,
            name = "Platform 4",
            shortName = "P1 (4)"
        },

        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 4,
            name = "Phase 2",
            shortName = "P2"
        },
    },

    events = {
        -- Agonizing Pain
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548,
            show = false,
            entries = {
                {60 *  2 + 27.8},
                {60 *  5 + 17.5},
                {60 *  8 + 14.0},
                {60 * 11 + 25.1},
            }
        },

        -- Assault Aspects
        {
            event = "SPELL_CAST_START",
            value = 107018,
            color = {245/255, 61/255, 245/255},
            show = true,
            entries = {
                {60 * 0 +  5.1, 10},
                {60 * 2 + 34.3, 10},
                {60 * 5 + 24.0, 10},
                {60 * 8 + 20.5, 10},
            }
        },

        -- Elementium Bolt
        {
            event = "SPELL_CAST_SUCCESS",
            value = 105651,
            color = {237/255, 201/255, 40/255},
            show = true,
            entries = {
                {60 * 0 + 45.7, 2},
                {60 * 3 + 32.5, 2},
                {60 * 6 + 21.0, 2},
                {60 * 9 + 17.5, 2},
            }
        },

        -- Mutated Corruption: Impale
        {
            event = "SPELL_CAST_SUCCESS",
            value = 106400,
            color = {209/255, 166/255, 105/255},
            show = true,
            entries = {
                {60 * 0 + 27.9, 2},
                {60 * 1 +  3.5, 2},

                {60 * 3 +  3.4, 2},
                {60 * 3 + 40.6, 2},

                {60 * 5 + 53.5, 2},
                {60 * 6 + 29.1, 2},

                {60 * 8 + 48.8, 2},
                {60 * 9 + 24.0, 2},
            }
        },

        -- Elementium Terror (spawn)
        {
            value = 106766,
            color = {237/255, 90/255, 45/255},
            show = true,
            entries = {
                {60 * 12 +  0.0, 2},
                {60 * 13 + 30.0, 2},
            }
        },

        -- Berserk
        {
            event = "SPELL_AURA_APPLIED",
            value = 64238,
            color = {242/255, 19/255, 42/255},
            show = true,
            entries = {
                {60 * 15 + 1.0, 10},
            }
        },
	}
}

local mythic = {
    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 1,
            name = "Platform 2",
            shortName = "P1 (2)"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 2,
            name = "Platform 3",
            shortName = "P1 (3)"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 3,
            name = "Platform 4",
            shortName = "P1 (4)"
        },

        {
            event = "SPELL_AURA_APPLIED",
            value = 106548, -- Agonizing Pain
            count = 4,
            name = "Phase 2",
            shortName = "P2"
        },
    },

    events = {
        -- Agonizing Pain
        {
            event = "SPELL_AURA_APPLIED",
            value = 106548,
            show = false,
            entries = {
                {60 *  2 + 27.8},
                {60 *  5 + 17.5},
                {60 *  8 + 14.0},
                {60 * 11 + 25.1},
            }
        },

        -- Assault Aspects
        {
            event = "SPELL_CAST_START",
            value = 107018,
            color = {245/255, 61/255, 245/255},
            show = true,
            entries = {
                {60 * 0 +  5.1, 10},
                {60 * 2 + 34.3, 10},
                {60 * 5 + 24.0, 10},
                {60 * 8 + 20.5, 10},
            }
        },

        -- Elementium Bolt
        {
            event = "SPELL_CAST_SUCCESS",
            value = 105651,
            color = {237/255, 201/255, 40/255},
            show = true,
            entries = {
                {60 * 0 + 45.7, 2},
                {60 * 3 + 32.5, 2},
                {60 * 6 + 21.0, 2},
                {60 * 9 + 17.5, 2},
            }
        },

        -- Corrupting Parasite
        {
            event = "SPELL_AURA_APPLIED",
            value = 108649,
            color = {111/255, 91/255, 240/255},
            show = true,
            entries = {
                {60 * 0 + 16.5, 10},
                {60 * 1 + 18.1, 10},

                {60 * 2 + 58.5, 10},
                {60 * 4 +  0.1, 10},

                {60 * 5 + 47.0, 10},
                {60 * 6 + 48.6, 10},

                {60 * 8 + 43.6, 10},
                {60 * 9 + 45.1, 10},
            }
        },

        -- Mutated Corruption: Impale
        {
            event = "SPELL_CAST_SUCCESS",
            value = 106400,
            color = {209/255, 166/255, 105/255},
            show = true,
            entries = {
                {60 * 0 + 27.9, 2},
                {60 * 1 +  3.5, 2},

                {60 * 3 +  3.4, 2},
                {60 * 3 + 40.6, 2},

                {60 * 5 + 53.5, 2},
                {60 * 6 + 29.1, 2},

                {60 * 8 + 48.8, 2},
                {60 * 9 + 24.0, 2},
            }
        },

        -- Elementium Terror (spawn)
        {
            value = 106766,
            color = {237/255, 90/255, 45/255},
            show = true,
            entries = {
                {60 * 12 +  0.0, 2},
                {60 * 13 + 30.0, 2},
            }
        },

        -- Berserk
        {
            event = "SPELL_AURA_APPLIED",
            value = 64238,
            color = {242/255, 19/255, 42/255},
            show = true,
            entries = {
                {60 * 15 + 1.0, 10},
            }
        },
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic