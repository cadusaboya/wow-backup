local _, LRP = ...

local instanceType = 2
local instance = 8
local encounter = 2

local encounterStart = 60 * 9 + 27.8

local phases = {}

local events = {
    -- Azerite Infusion
    {
        event = "SPELL_AURA_APPLIED",
        value = 271698,
        color = {247/255, 193/255, 42/255},
        show = true,
        entries = {
            {60 * 9 + 33.9, 2}
        }
    },

    -- Call Earthrager
    {
        event = "SPELL_CAST_START",
        value = 257593,
        color = {227/255, 32/255, 81/255},
        show = true,
        entries = {
            {60 * 10 +  9.3, 3}
        }
    },

    -- Tectonic Smash
    {
        event = "SPELL_CAST_START",
        value = 275907,
        color = {189/255, 145/255, 98/255},
        show = true,
        entries = {
            {60 *  9 + 40.1, 3.5},
            {60 *  9 + 55.9, 3.5},
        }
    },

    -- Resonant Quake
    {
        event = "SPELL_CAST_START",
        value = 258622,
        color = {222/255, 151/255, 71/255},
        show = true,
        entries = {
            {60 * 10 +  0.3, 5},
        }
    },
}

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:RepeatTimeline(events, 42.4, 6)

for i = 1, 6 do
    table.insert(
        phases,
        {
            event = "SPELL_AURA_APPLIED",
            value = 271698, -- Azerite Infusion
            count = i + 1,
            name = string.format("Rotation %d", i + 1),
            shortName = string.format("R%d", i + 1),
        }
    )
end

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end