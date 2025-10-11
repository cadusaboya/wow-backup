local _, LRP = ...

local instanceType = 1
local instance = 2
local encounter = 2

local heroic = {
    staticSpan = 339,

    phases = {
        {
            event = "UNIT_SPELLCAST_SUCCEEDED",
            value = 123814, -- Storm Unleashed
            count = 1,
            name = "Phase 2",
            shortName = "P2"
        },
    },

    events = {
        -- Storm Unleashed
        {
            event = "UNIT_SPELLCAST_SUCCEEDED",
            value = 123814,
            show = false,
            entries = {
                {60 * 4 + 10},
            }
        },

        -- Unseen Strike
        {
            value = 122994,
            color = {245/255, 235/255, 54/255},
            show = true,
            entries = {
                {60 * 0 + 30.6, 5},
                {60 * 1 + 32.2, 5},
                {60 * 2 + 33.7, 5},
                {60 * 3 + 35.3, 5},
            }
        },

        -- Wind Step
        {
            event = "SPELL_CAST_SUCCESS",
            value = 123175,
            color = {209/255, 231/255, 237/255},
            show = true,
            entries = {
                {60 * 0 + 20.9, 2},
                {60 * 0 + 51.7, 2},
                {60 * 1 + 22.5, 2},
                {60 * 1 + 53.3, 2},
                {60 * 2 + 24.0, 2},
                {60 * 2 + 54.8, 2},
                {60 * 3 + 25.5, 2},
            }
        },

        -- Overwhelming Assault
        {
            event = "SPELL_CAST_SUCCESS",
            value = 123474,
            color = {232/255, 138/255, 60/255},
            show = true,
            entries = {
                {60 * 0 + 16.4, 2},
                {60 * 0 + 42.0, 2},
                {60 * 1 + 19.2, 2},
                {60 * 1 + 50.0, 2},
                {60 * 2 + 17.5, 2},
                {60 * 2 + 48.3, 2},
                {60 * 3 + 19.0, 2},
                {60 * 3 + 46.6, 2},
            }
        },
	}
}

local mythic = {
    staticSpan = 349,

    phases = {
        {
            event = "UNIT_SPELLCAST_SUCCEEDED",
            value = 123814, -- Storm Unleashed
            count = 1,
            name = "Phase 2",
            shortName = "P2"
        },
    },

    events = {
        -- Storm Unleashed
        {
            event = "UNIT_SPELLCAST_SUCCEEDED",
            value = 123814,
            show = false,
            entries = {
                {60 * 4 + 20},
            }
        },

        -- Unseen Strike
        {
            value = 122994,
            color = {245/255, 235/255, 54/255},
            show = true,
            entries = {
                {60 * 0 + 30.6, 5},
                {60 * 1 + 32.2, 5},
                {60 * 2 + 33.7, 5},
                {60 * 3 + 35.3, 5},
            }
        },

        -- Blade Tempest
        {
            event = "SPELL_AURA_APPLIED",
            value = 125310,
            color = {107/255, 213/255, 242/255},
            show = true,
            entries = {
                {60 * 1 +  5.9, 6},
                {60 * 2 +  7.3, 6},
                {60 * 3 +  8.7, 6},
                {60 * 4 + 10.1, 6},
            }
        },

        -- Wind Step
        {
            event = "SPELL_CAST_SUCCESS",
            value = 123175,
            color = {209/255, 231/255, 237/255},
            show = true,
            entries = {
                {60 * 0 + 20.9, 2},
                {60 * 0 + 51.7, 2},
                {60 * 1 + 22.5, 2},
                {60 * 1 + 53.3, 2},
                {60 * 2 + 24.0, 2},
                {60 * 2 + 54.8, 2},
                {60 * 3 + 25.5, 2},
            }
        },

        -- Overwhelming Assault
        {
            event = "SPELL_CAST_SUCCESS",
            value = 123474,
            color = {232/255, 138/255, 60/255},
            show = true,
            entries = {
                {60 * 0 + 16.4, 2},
                {60 * 0 + 42.0, 2},
                {60 * 1 + 19.2, 2},
                {60 * 1 + 50.0, 2},
                {60 * 2 + 17.5, 2},
                {60 * 2 + 48.3, 2},
                {60 * 3 + 19.0, 2},
                {60 * 3 + 46.6, 2},
            }
        },
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic