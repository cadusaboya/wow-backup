local _, LRP = ...

local instanceType = 1
local instance = 1
local encounter = 5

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

-- The timings in this table are based on logs, which seem to be offset from actual ENCOUNTER_START in-game
-- We later add time to it using AddTimeToTimeline()
local mythic = {
    phases = {
    },

    events = {
        -- Emperor's Rage
        {
            value = 1245126,
            color = {214/255, 75/255, 60/255},
            show = true,
            entries = {
                {60 * 0 +  0.0, 15},
                {60 * 0 + 30.0, 15},
                {60 * 1 +  5.0, 15},

                {60 * 1 + 39.7, 15},
                {60 * 2 +  9.7, 15},
                {60 * 2 + 44.7, 15},

                {60 * 4 + 10.7, 15},
                {60 * 4 + 40.7, 15},
                {60 * 5 + 15.7, 15},

                {60 * 6 + 35.4, 15},
                {60 * 7 +  5.4, 15},
                {60 * 7 + 40.4, 15},
            }
        },

        -- Emperor's Courage
        {
            value = 1245132,
            color = {250/255, 171/255, 52/255},
            show = true,
            entries = {
                {60 * 0 + 49.9, 15},
                {60 * 2 + 29.7, 15},
                {60 * 5 +  0.7, 15},
                {60 * 7 + 25.4, 15},
            }
        },

        -- Emperor's Strength
        {
            value = 1245131,
            color = {166/255, 170/255, 173/255},
            show = true,
            entries = {
                {60 * 0 + 14.2, 15},
                {60 * 1 +  4.7, 15},

                {60 * 2 +  0.1, 15},
                {60 * 2 + 50.9, 15},

                {60 * 4 + 27.0, 15},
                {60 * 5 + 18.1, 15},

                {60 * 6 + 53.8, 15},
                {60 * 7 + 45.6, 15},
            }
        },

        -- Devastating Arc
        {
            value = 116835,
            color = {148/255, 187/255, 235/255},
            show = true,
            entries = {
                {60 * 1 + 43.2, 30},
                {60 * 2 + 33.4, 30},
                {60 * 3 + 26.8, 30},
                {60 * 4 + 21.9, 30},
                {60 * 5 + 14.0, 30},
                {60 * 6 +  6.0, 30},
                {60 * 6 + 59.4, 30},
                {60 * 7 + 52.8, 30},
                {60 * 8 + 46.8, 30},
            }
        },
	}
}

LRP:AddTimeToTimeline(mythic.events, 15)

heroic = CopyTable(mythic)

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic