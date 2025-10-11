local _, LRP = ...

local instanceType = 1
local instance = 1
local encounter = 4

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
    staticSpan = 600,

    phases = {
        {
            event = "SPELL_CAST_SUCCESS",
            value = 124967, -- Draw Power
            count = 1,
            name = "Phase 2 (1)",
            shortName = "P2"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 116994, -- Unstable Energy
            count = 1,
            name = "Phase 3 (1)",
            shortName = "P3"
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 116994, -- Unstable Energy
            count = 1,
            name = "Phase 1 (2)",
            shortName = "P1"
        },

        {
            event = "SPELL_CAST_SUCCESS",
            value = 124967, -- Draw Power
            count = 2,
            name = "Phase 2 (2)",
            shortName = "P2"
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 116994, -- Unstable Energy
            count = 2,
            name = "Phase 3 (1)",
            shortName = "P3"
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 116994, -- Unstable Energy
            count = 2,
            name = "Phase 1 (2)",
            shortName = "P1"
        },
    },

    events = {
        -- Unstable Energy
        {
            event = "SPELL_AURA_APPLIED",
            value = 116994,
            color = {35/255, 45/255, 235/255},
            show = true,
            entries = {
                {60 * 2 + 23.9, 32.4},
                {60 * 5 + 34.6, 32.8},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 116994,
            entries = {
                {60 * 2 + 56.3},
                {60 * 6 +  7.4},
            }
        },

        -- Draw Power
        {
            event = "SPELL_CAST_SUCCESS",
            value = 124967,
            show = false,
            entries = {
                {60 * 0 + 32.1},
                {60 * 3 + 49.6},
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 124967,
            show = false,
            entries = {
                {60 * 0 + 32.1, 15},
                {60 * 3 + 49.6, 15},
            }
        },
        { -- Both the initial 15s channel, as well as the subsequent 3s channels
            event = "SPELL_AURA_APPLIED",
            value = 124967,
            color = {245/255, 191/255, 208/255},
            show = true,
            entries = {
                {60 * 0 + 32.1, 15},

                {60 * 1 +  3.1,  3},
                {60 * 1 + 19.4,  3},
                {60 * 1 + 33.9,  3},
                {60 * 1 + 46.9,  3},
                {60 * 1 + 58.8,  3},
                {60 * 2 +  9.8,  3},

                {60 * 3 + 49.6, 15},

                {60 * 4 + 20.7,  3},
                {60 * 4 + 37.0,  3},
                {60 * 4 + 51.5,  3},
                {60 * 5 +  4.5,  3},
                {60 * 5 + 16.4,  3},
            }
        },

        -- Celestial Breath
        {
            event = "SPELL_CAST_START",
            value = 117960,
            color = {60/255, 221/255, 250/255},
            show = true,
            entries = {
                {60 * 0 +  6.1, 2.5},
                {60 * 0 + 23.6, 2.5},

                {60 * 3 +  5.6, 2.5},
                {60 * 3 + 23.4, 2.5},
                {60 * 3 + 41.2, 2.5},

                {60 * 6 + 25.2, 2.5},
                {60 * 6 + 36.5, 2.5},
            }
        },

        -- Materialize Protector
        {
            event = "SPELL_CAST_START",
            value = 117954,
            color = {149/255, 71/255, 237/255},
            show = true,
            entries = {
                {60 * 0 + 10.6, 2},

                {60 * 3 + 10.8, 2},
                {60 * 3 + 36.7, 2},
            }
        },

        -- Radiating Energies
        {
            event = "SPELL_AURA_APPLIED",
            value = 118310,
            color = {89/255, 212/255, 169/255},
            show = true,
            entries = {
                {60 * 6 + 17.1, 82},
            }
        },
	}
}

heroic = CopyTable(mythic)

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic