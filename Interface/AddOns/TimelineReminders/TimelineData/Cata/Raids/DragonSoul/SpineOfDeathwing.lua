local _, LRP = ...

local instanceType = 1
local instance = 2
local encounter = 7

local heroic = {
    warning = "Timers for practically all events on this fight are variable, and as such cannot be displayed accurately on a timeline.",

    phases = {
    },

    events = {
        -- Seal Armor Breach
        {
            event = "SPELL_CAST_START",
            value = 105847,
            color = {242/255, 19/255, 42/255},
            show = true,
            entries = {
                {60 * 2 + 21.3, 23},
                {60 * 3 + 52.0, 23},
                {60 * 5 + 19.8, 23},
            }
        },
	}
}

for i = 1, 2 do
    table.insert(
        heroic.phases,
        {
            event = "SPELL_CAST_START",
            value = 105847, -- Seal Armor Breach
            count = i,
            name = string.format("Rotation %d", i),
            shortName = string.format("R%d", i)
        }
    )
end

local mythic = {
    warning = "Timers for practically all events on this fight are variable, and as such cannot be displayed accurately on a timeline.",

    phases = {
    },

    events = {
        -- Seal Armor Breach
        {
            event = "SPELL_CAST_START",
            value = 105847,
            color = {242/255, 19/255, 42/255},
            show = true,
            entries = {
                {60 * 2 +  4.5, 23},
                {60 * 3 + 33.6, 23},

                {60 * 5 + 24.9, 23},
                {60 * 6 + 41.1, 23},

                {60 * 8 + 36.3, 23},
                {60 * 9 + 57.2, 23},
            }
        },
	}
}

for i = 1, 5 do
    table.insert(
        mythic.phases,
        {
            event = "SPELL_CAST_START",
            value = 105847, -- Seal Armor Breach
            count = i,
            name = string.format("Rotation %d", i),
            shortName = string.format("R%d", i)
        }
    )
end

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic