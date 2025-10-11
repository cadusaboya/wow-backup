local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 6

-- Enrage is on the 2nd crystalline shockwave of 8th set

local heroic = {
	phases = {},

    repeats = 9,
    interval = 50.9,

    -- Enrage happens 6s after a column reaches 6 walls (2s grace period -> 4s cast)
    enrage_time = 450,
    enrage_duration = 10,

    events = {
        -- Crystalline Shockwave
        {
            event = "SPELL_CAST_START",
            value = 1233416,
            color = {33/255, 255/255, 244/255},
            show = true,
            entries = {
                {60 * 0 + 15.0, 1},
                {60 * 0 + 35.8, 1},
            }
        },

        -- Shattering Backhand
        {
            event = "SPELL_CAST_START",
            value = 1220394,
            color = {242/255, 98/255, 46/255},
            show = true,
            entries = {
                {60 * 0 + 48.5, 4},
            }
        },

        -- Shockwave Slam
        {
            event = "SPELL_CAST_START",
            value = 1231871,
            color = {209/255, 157/255, 98/255},
            show = true,
            entries = {
                {60 * 0 + 18.1, 4},
            }
        },
	}
}

do
    LRP:RepeatTimeline(heroic.events, heroic.interval, heroic.repeats)

    -- Remove all events after enrage start
    for _, event in ipairs(heroic.events) do
        for index, entry in ipairs_reverse(event.entries) do
            if entry[1] > heroic.enrage_time then
                event.entries[index] = nil
            end
        end
    end

    -- Add enrage
    table.insert(
        heroic.events,
        {
            event = "SPELL_AURA_APPLIED",
            value = 1225673,
            color = {245/255, 12/255, 59/255},
            show = true,
            entries = {
                {heroic.enrage_time, heroic.enrage_duration},
            }
        }
    )
end

local mythic = {
	phases = {},

    repeats = 7,
    interval = 40.43,

    -- Enrage happens 6s after a column reaches 6 walls (2s grace period -> 4s cast)
    enrage_time = 348,
    enrage_duration = 10,

    -- Second rotation
    rotation = {
        -- Crystalline Shockwave
        {
            event = "SPELL_CAST_START",
            value = 1233416,
            color = {33/255, 255/255, 244/255},
            show = true,
            entries = {
                {60 * 0 + 52.3, 1},
                {60 * 1 +  7.4, 1},
            }
        },

        -- Shattering Backhand
        {
            event = "SPELL_CAST_START",
            value = 1220394,
            color = {242/255, 98/255, 46/255},
            show = true,
            entries = {
                {60 * 1 + 18.5, 2},
            }
        },

        -- Shockwave Slam
        {
            event = "SPELL_CAST_START",
            value = 1231871,
            color = {209/255, 157/255, 98/255},
            show = true,
            entries = {
                {60 * 0 + 55.3, 4},
            }
        },
    },

    events = {
        -- Crystalline Shockwave
        {
            event = "SPELL_CAST_START",
            value = 1233416,
            color = {33/255, 255/255, 244/255},
            show = true,
            entries = {
                {60 * 0 + 12.4, 1},
                {60 * 0 + 27.0, 1},
                {60 * 0 + 52.6, 1},
                {60 * 1 +  7.1, 1},
                {60 * 1 + 32.8, 1},
                {60 * 1 + 47.3, 1},
                {60 * 2 + 13.7, 1},
                {60 * 2 + 28.3, 1},
                {60 * 2 + 54.3, 1},
                {60 * 3 +  8.9, 1},
                {60 * 3 + 34.1, 1},
                {60 * 3 + 49.1, 1},
                {60 * 4 + 14.7, 1},
                {60 * 4 + 28.9, 1},
                {60 * 4 + 54.4, 1},
                {60 * 5 +  9.1, 1},
            }
        },

        -- Shattering Backhand
        {
            event = "SPELL_CAST_START",
            value = 1220394,
            color = {242/255, 98/255, 46/255},
            show = true,
            entries = {
                {60 * 0 + 38.0, 2},
                {60 * 1 + 18.2, 2},
                {60 * 1 + 59.6, 2},
                {60 * 2 + 39.8, 2},
                {60 * 3 + 20.0, 2},
                {60 * 4 +  0.2, 2},
                {60 * 4 + 40.3, 2},
            }
        },

        -- Shockwave Slam
        {
            event = "SPELL_CAST_START",
            value = 1231871,
            color = {209/255, 157/255, 98/255},
            show = true,
            entries = {
                {60 * 0 + 14.9, 4},
                {60 * 0 + 54.7, 4},
                {60 * 1 + 35.3, 4},
                {60 * 2 + 16.6, 4},
                {60 * 2 + 56.8, 4},
                {60 * 3 + 37.1, 4},
                {60 * 4 + 17.3, 4},
                {60 * 4 + 57.4, 4},
            }
        },

        -- Enraged Shattering
        {
            event = "SPELL_AURA_APPLIED",
            value = 1225673,
            color = {245/255, 12/255, 59/255},
            show = true,
            entries = {
                {60 * 5 + 16.9, 10}
            }
        }
	}
}

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic