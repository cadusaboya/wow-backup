local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 3

local heroic = {
    phases = {},

    rotation_count = 3,
    rotation_start = 8.0, -- First ability of the rotation cast time
    rotation_duration = 150,
    rotation = {
        -- Soul Calling
        {
            event = "SPELL_CAST_START",
            value = 1225582,
            color = {160/255, 76/255, 245/255},
            show = true,
            entries = {
                {60 * 0 + 14.0, 3},
            }
        },

        -- Soulfray Annihilation
        -- Debuff application times
        {
            value = 1227276,
            color = {237/255, 100/255, 230/255},
            show = true,
            entries = {
                {60 * 0 + 20.1, 6},
                {60 * 1 +  1.0, 6},
                {60 * 1 + 41.1, 6},
            }
        },

        -- Soulfire Convergence
        -- Initial debuff application times
        {
            value = 1225616,
            color = {122/255, 216/255, 235/255},
            show = true,
            entries = {
                {60 * 0 + 33.5, 8},
                {60 * 0 + 57.6, 8},
                {60 * 1 + 13.5, 8},
                {60 * 1 + 37.5, 8},
                {60 * 2 + 18.9, 8},
            }
        },

        -- Arcane Expulsion
        {
            event = "SPELL_CAST_START",
            value = 1223859,
            color = {227/255, 39/255, 111/255},
            show = true,
            entries = {
                {60 * 0 + 42.0, 4},
                {60 * 1 + 22.0, 4},
                {60 * 2 + 26.0, 4},
            }
        },

        -- Mystic Lash
        {
            event = "SPELL_AURA_APPLIED",
            value = 1241100,
            color = {201/255, 162/255, 113/255},
            show = true,
            entries = {
                {60 * 0 +  8.0, 5},
                {60 * 0 + 48.1, 5},
                {60 * 1 + 28.1, 5},
                {60 * 2 +  6.0, 5},
            }
        },
    },

    events = {}
}

do
    LRP:AddTimeToTimeline(heroic.rotation, -heroic.rotation_start)

    -- Add events
    for rotationNumber = 1, heroic.rotation_count do
        local events = CopyTable(heroic.rotation)
        local startTime = heroic.rotation_start + (rotationNumber - 1) * heroic.rotation_duration

        LRP:AddTimeToTimeline(events, startTime)
        LRP:MergeTimeline(events, heroic.events)
    end
end

local mythic = {
    phases = {},

    rotation_count = 4,
    rotation_start = 5.0, -- First ability of the rotation cast time
    rotation_duration = 150,
    rotation = {
        -- Soul Calling
        {
            event = "SPELL_CAST_START",
            value = 1225582,
            color = {160/255, 76/255, 245/255},
            show = true,
            entries = {
                {60 * 0 + 13.0, 3},
            }
        },

        -- Soulfray Annihilation
        -- Debuff application times
        {
            value = 1227276,
            color = {237/255, 100/255, 230/255},
            show = true,
            entries = {
                {60 * 0 + 26.0, 6},
                {60 * 1 +  3.0, 6},
                {60 * 1 + 40.0, 6},
            }
        },

        -- Soulfire Convergence
        -- Initial debuff application times
        {
            value = 1225616,
            color = {122/255, 216/255, 235/255},
            show = true,
            entries = {
                {60 * 0 + 19.6, 8},
                {60 * 0 + 56.6, 8},
                {60 * 1 + 34.6, 8},
            }
        },

        -- Arcane Expulsion
        {
            event = "SPELL_CAST_START",
            value = 1223859,
            color = {227/255, 39/255, 111/255},
            show = true,
            entries = {
                {60 * 0 + 41.0, 4},
                {60 * 1 + 19.0, 4},
                {60 * 2 + 26.1, 4},
            }
        },

        -- Mystic Lash
        {
            event = "SPELL_AURA_APPLIED",
            value = 1241100,
            color = {201/255, 162/255, 113/255},
            show = true,
            entries = {
                {60 * 0 +  7.0, 5},
                {60 * 0 + 48.0, 5},
                {60 * 1 + 26.1, 5},
                {60 * 2 +  6.0, 5},
            }
        },
    },

    events = {}
}

do
    LRP:AddTimeToTimeline(mythic.rotation, -mythic.rotation_start)

    -- Add events
    for rotationNumber = 1, mythic.rotation_count do
        local events = CopyTable(mythic.rotation)
        local startTime = mythic.rotation_start + (rotationNumber - 1) * mythic.rotation_duration

        LRP:AddTimeToTimeline(events, startTime)
        LRP:MergeTimeline(events, mythic.events)
    end
end

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic