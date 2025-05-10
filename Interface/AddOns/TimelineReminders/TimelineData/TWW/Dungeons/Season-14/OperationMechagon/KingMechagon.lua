local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 4

local encounterStart = 60 * 27 + 32.1

local phases = {
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291974, -- Obnoxious Monologue
        count = 1,
        name = "Phase 2",
        shortName = "P2"
    }
}

local phase1rotation = {
    -- Take Off!
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291613,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
            {60 * 28 +  9.5, 8}
        }
    },
    
    -- Cutting Beam
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291626,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
            {60 * 28 + 11.7, 6}
        }
    },

    -- Mega-Zap
    {
        event = "SPELL_AURA_APPLIED",
        value = 291928,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
            {60 * 27 + 41.5, 3},
            {60 * 27 + 58.5, 3},
        }
    },

    -- Recalibrate
    {
        value = 291856,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
            {60 * 27 + 53.2, 2},
            {60 * 28 +  6.4, 2},
        }
    },
}

local phase2 = {
    -- Take Off!
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291613,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
        }
    },
    
    -- Cutting Beam
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291626,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
        }
    },

    -- Mega-Zap
    {
        event = "SPELL_AURA_APPLIED",
        value = 291928,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
        }
    },

    -- Obnoxious Monologue
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291974,
        show = false,
        entries = {
            {60 * 29 + 39.4}
        }
    },

    -- Recalibrate
    {
        value = 291856,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
            {60 * 29 + 57.6, 2},
            {60 * 30 +  5.8, 2},
            {60 * 30 + 13.8, 2},
            {60 * 30 + 21.9, 2},

            {60 * 30 + 46.0, 2},
            {60 * 30 + 54.0, 2},
            {60 * 31 +  2.0, 2},
            {60 * 31 + 10.0, 2},
            {60 * 31 + 18.0, 2},

            {60 * 31 + 42.0, 2},
            {60 * 31 + 50.0, 2},
            {60 * 31 + 58.0, 2},
            {60 * 32 +  6.0, 2},
            {60 * 32 + 14.0, 2},
            {60 * 32 + 22.0, 2},
        }
    },

    -- Magneto-Arm
    {
        event = "SPELL_AURA_APPLIED",
        value = 283551,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
            {60 * 30 + 25.0, 10},
            {60 * 31 + 26.9, 10},
            {60 * 32 + 28.9, 10}
        }
    },

    -- Mega-Zap
    {
        event = "SPELL_CAST_START",
        value = 292264,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
            {60 * 30 +  4.7, 3},
            {60 * 30 +  8.2, 3},
            {60 * 30 + 11.7, 3},

            {60 * 30 + 38.3, 3},
            {60 * 30 + 41.8, 3},
            {60 * 30 + 45.3, 3},

            {60 * 31 +  8.6, 3},
            {60 * 31 + 12.1, 3},
            {60 * 31 + 15.6, 3},

            {60 * 31 + 40.2, 3},
            {60 * 31 + 43.7, 3},
            {60 * 31 + 47.2, 3},

            {60 * 32 + 10.6, 3},
            {60 * 32 + 14.1, 3},
            {60 * 32 + 17.6, 3},
        }
    },
}

local events = {
    -- Take Off!
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291613,
        color = {245/255, 149/255, 66/255},
        show = true,
        entries = {
        }
    },
    
    -- Cutting Beam
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291626,
        color = {156/255, 255/255, 253/255},
        show = true,
        entries = {
        }
    },

    -- Mega-Zap
    {
        event = "SPELL_AURA_APPLIED",
        value = 291928,
        color = {54/255, 120/255, 214/255},
        show = true,
        entries = {
        }
    },

    -- Obnoxious Monologue
    {
        event = "SPELL_CAST_SUCCESS",
        value = 291974,
        show = false,
        entries = {
        }
    },

    -- Recalibrate
    {
        value = 291856,
        color = {235/255, 218/255, 73/255},
        show = true,
        entries = {
            {60 * 27 + 41.5, 2},
        }
    },

    -- Magneto-Arm
    {
        event = "SPELL_AURA_APPLIED",
        value = 283551,
        color = {89/255, 227/255, 116/255},
        show = true,
        entries = {
        }
    },

    -- Mega-Zap
    {
        event = "SPELL_CAST_START",
        value = 292264,
        color = {54/255, 120/255, 214/255},
        show = true,
        entries = {
        }
    },
}

local obnoxiousMonologueTime = 60 * 2 + 44
LRP:AddTimeToTimeline(phase2, -encounterStart)
LRP:AddTimeToTimeline(phase2, -phase2[4].entries[1][1])
LRP:AddTimeToTimeline(phase2, obnoxiousMonologueTime)

LRP:AddTimeToTimeline(events, -encounterStart)
LRP:AddTimeToTimeline(phase1rotation, -encounterStart)
LRP:RepeatTimeline(phase1rotation, 36.5, 3)
LRP:MergeTimeline(phase1rotation, events)

LRP:MergeTimeline(phase2, events)

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end