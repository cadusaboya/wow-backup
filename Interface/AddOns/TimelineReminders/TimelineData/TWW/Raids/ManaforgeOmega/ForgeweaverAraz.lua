local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 4

local heroic = {
    -- Intermission -> phase 1 changes are added dynamically
    phases = {
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233076, -- Dark Singularity
            count = 1,
            name = "Phase 2",
            shortName = "P2",
        },
        {
            event = "SPELL_CAST_START",
            value = 1230529, -- Mana Sacrifice
            count = 1,
            name = "Phase 1 (2)",
            shortName = "P1 (2)"
        },
        {
            event = "SPELL_CAST_START",
            value = 1230529, -- Mana Sacrifice
            count = 2,
            name = "Phase 1 (3)",
            shortName = "P1 (3)"
        },
    },

    events = {
        -- Mana Splinter
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233415,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 3 + 39.1, 12},
                {60 * 6 + 20.9, 12},
            }
        },

        -- Invoke Collector
        -- Cast success starts the 5s channel
        -- P2 cast has a different spell ID, include it anyway
        {
            value = 1231720,
            color = {237/255, 221/255, 116/255},
            show = true,
            entries = {
                {60 * 0 + 11.0, 5},
                {60 * 0 + 55.0, 5},
                {60 * 1 + 39.0, 5},
                {60 * 3 + 57.0, 5},
            }
        },

        -- Astral Harvest
        -- Spell cast success
        {
            event = "SPELL_CAST_START",
            value = 1228213,
            color = {102/255, 242/255, 242/255},
            show = true,
            entries = {
                {60 * 0 + 20.0, 7},

                {60 * 1 +  6.1, 7},
                {60 * 1 + 14.1, 7},

                {60 * 1 + 50.0, 7},
                {60 * 1 + 58.0, 7},
                {60 * 2 +  6.0, 7},

                {60 * 4 + 8.0, 7},
                {60 * 4 + 16.0, 7},
                {60 * 4 + 24.0, 7},
            }
        },

        -- Arcane Obliteration
        {
            event = "SPELL_CAST_START",
            value = 1228216,
            color = {235/255, 75/255, 235/255},
            show = true,
            entries = {
                {60 * 0 + 31.0, 5.5},
                {60 * 1 + 16.0, 5.5},
                {60 * 4 + 19.0, 5.5},
            }
        },

        -- Silencing Tempest
        -- Debuff lasts for 3s after cast end
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228161,
            color = {114/255, 108/255, 240/255},
            show = true,
            entries = {
                {60 * 1 +  6.0, 3},
                {60 * 1 + 50.0, 3},
                {60 * 2 + 13.0, 3},

                {60 * 4 + 44.0, 3},

                {60 * 6 + 54.0, 3},
                {60 * 7 + 15.0, 3},

                {60 * 7 + 38.0, 3},
                {60 * 7 + 59.0, 3},

                {60 * 8 + 22.0, 3},
                {60 * 8 + 41.0, 3},

                {60 * 9 +  4.0, 3},
                {60 * 9 + 25.0, 3},
            }
        },

        -- Overwhelming Power
        {
            event = "SPELL_CAST_START",
            value = 1228502,
            color = {199/255, 163/255, 115/255},
            show = true,
            entries = {
                {60 * 0 +  4.0, 1.2},
                {60 * 0 + 26.0, 1.2},
                {60 * 0 + 48.0, 1.2},
                {60 * 1 + 10.0, 1.2},
                {60 * 1 + 32.0, 1.2},
                {60 * 1 + 54.0, 1.2},

                {60 * 3 + 52.0, 1.2},
                {60 * 4 + 14.0, 1.2},
                {60 * 4 + 36.0, 1.2},

                {60 * 6 + 42.8, 1.2},
                {60 * 7 +  4.8, 1.2},

                {60 * 7 + 26.8, 1.2},
                {60 * 7 + 48.8, 1.2},

                {60 * 8 + 10.8, 1.2},
                {60 * 8 + 32.8, 1.2},

                {60 * 8 + 54.8, 1.2},
                {60 * 9 + 16.8, 1.2},
            }
        },

        -- Arcane Expulsion
        {
            event = "SPELL_CAST_START",
            value = 1227631,
            color = {232/255, 28/255, 62/255},
            show = true,
            entries = {
                {60 * 2 + 25.0, 5},
                {60 * 4 + 52.9, 5},
            }
        },

        -- Mana Sacrifice
        {
            event = "SPELL_CAST_START",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 33.0, 1},
                {60 * 6 + 14.8, 1},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 34.0},
                {60 * 6 + 15.8},
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 34.1, 5},
                {60 * 6 + 15.8, 5},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 39.1},
                {60 * 6 + 20.8},
            }
        },

        -- Void Harvest
        {
            value = 1243887,
            color = {102/255, 242/255, 242/255},
            show = true,
            entries = {
                {60 * 6 + 46.8, 7},
                {60 * 6 + 54.8, 7},

                {60 * 7 + 30.8, 7},
                {60 * 7 + 38.8, 7},

                {60 * 8 + 14.8, 7},
                {60 * 8 + 22.8, 7},

                {60 * 8 + 58.8, 7},
                {60 * 9 +  6.8, 7},
            }
        },

        -- Dark Singularity (debuff applied to players)
        -- Dark Terminus is not cast if the boss is pushed during the damage amp
        -- So we use this as the phase change instead
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233076,
            show = false,
            entries = {
                {60 * 6 + 33.2},
            }
        }
    },
}

local mythic = {
    -- Intermission -> phase 1 changes are added dynamically
    phases = {
        {
            event = "SPELL_CAST_START",
            value = 1230529, -- Mana Sacrifice
            count = 1,
            name = "Phase 1 (2)",
            shortName = "P1 (2)",
        },
        {
            event = "SPELL_CAST_START",
            value = 1230529, -- Mana Sacrifice
            count = 2,
            name = "Phase 1 (3)",
            shortName = "P1 (3)",
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233076, -- Dark Singularity
            count = 1,
            name = "Phase 2",
            shortName = "P2",
        }
    },

    -- First P1 rotation
    -- Everything before Mana Splinter cast start
    phase1_1 = {
        -- Mana Splinter
        -- This is just here to make sure it shows at the top, event after merging subsequent phase 1s
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233415,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {}
        },

        -- Invoke Collector
        -- SPELL_CAST_SUCCESS
        -- Event is omitted because the second P1 has a different spell ID
        {
            value = 1231720,
            color = {237/255, 221/255, 116/255},
            show = true,
            entries = {
                {60 * 0 + 11.0, 5},
                {60 * 0 + 55.0, 5},
                {60 * 1 + 39.0, 5},
            }
        },

        -- Astral Harvest
        {
            event = "SPELL_CAST_START",
            value = 1228213,
            color = {102/255, 242/255, 242/255},
            show = true,
            entries = {
                {60 * 0 + 23.5, 7},

                {60 * 1 + 10.1, 7},
                {60 * 1 + 24.6, 7},

                {60 * 1 + 54.1, 7},
                {60 * 2 +  8.5, 7},
                {60 * 2 + 24.1, 7},
            }
        },

        -- Arcane Obliteration
        {
            event = "SPELL_CAST_START",
            value = 1228216,
            color = {235/255, 75/255, 235/255},
            show = true,
            entries = {
                {60 * 0 + 31.0, 5.5},
                {60 * 1 + 16.0, 5.5},
            }
        },

        -- Silencing Tempest
        -- Debuff lasts for 3s after cast end
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228161,
            color = {114/255, 108/255, 240/255},
            show = true,
            entries = {
                {60 * 1 +  6.0, 6},
                {60 * 1 + 50.0, 6},
                {60 * 2 + 13.0, 6},
            }
        },

        -- Overwhelming Power
        {
            event = "SPELL_CAST_START",
            value = 1228502,
            color = {199/255, 163/255, 115/255},
            show = true,
            entries = {
                {60 * 0 +  4.0, 1.2},
                {60 * 0 + 26.0, 1.2},
                {60 * 0 + 48.0, 1.2},
                {60 * 1 + 10.0, 1.2},
                {60 * 1 + 32.0, 1.2},
                {60 * 1 + 54.0, 1.2},
            }
        },

        -- Arcane Expulsion
        {
            event = "SPELL_CAST_START",
            value = 1227631,
            color = {232/255, 28/255, 62/255},
            show = true,
            entries = {
                {60 * 2 + 35.0, 5},
            }
        },

        -- Arcane Convergence
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1232590,
            color = {245/255, 168/255, 34/255},
            show = true,
            entries = {
                {60 * 3 +  3.0, 6},
                {60 * 3 + 12.0, 6},
                {60 * 3 + 21.0, 6},

                {60 * 3 + 34.0, 6},
                {60 * 3 + 43.0, 6},
                {60 * 3 + 52.0, 6},
            }
        },
    },

    -- Mana Splinter cast start onwards
    phase1_2_start = 245,
    phase1_2 = {
        -- Mana Sacrifice
        {
            event = "SPELL_CAST_START",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 38.7}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 39.7}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 39.7}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1230529,
            show = false,
            entries = {
                {60 * 3 + 44.7}
            }
        },

        -- Mana Splinter
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233415,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 3 + 44.7, 12}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1233415,
            show = false,
            entries = {
                {60 * 3 + 56.7}
            }
        },

        -- Invoke Collector
        -- Cast success starts the 5s channel
        {
            value = 1231720,
            color = {237/255, 221/255, 116/255},
            show = true,
            entries = {
                {60 * 4 +  4.3, 5},
            }
        },

        -- Astral Harvest
        {
            event = "SPELL_CAST_START",
            value = 1228213,
            color = {102/255, 242/255, 242/255},
            show = true,
            entries = {
                {60 * 4 + 17.3, 7},
                {60 * 4 + 32.4, 7},
                {60 * 4 + 46.8, 7},
            }
        },

        -- Arcane Obliteration
        {
            event = "SPELL_CAST_START",
            value = 1228216,
            color = {235/255, 75/255, 235/255},
            show = true,
            entries = {
                {60 * 4 + 24.3, 5.5},
            }
        },

        -- Silencing Tempest
        -- Debuff lasts for 3s after cast end
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228161,
            color = {114/255, 108/255, 240/255},
            show = true,
            entries = {
                {60 * 4 + 49.3, 6},
            }
        },

        -- Overwhelming Power
        {
            event = "SPELL_CAST_START",
            value = 1228502,
            color = {199/255, 163/255, 115/255},
            show = true,
            entries = {
                {60 * 3 + 58.5, 1.2},
                {60 * 4 + 19.3, 1.2},
                {60 * 4 + 41.3, 1.2},
            }
        },

        -- Arcane Expulsion
        {
            event = "SPELL_CAST_START",
            value = 1227631,
            color = {232/255, 28/255, 62/255},
            show = true,
            entries = {
                {60 * 4 + 58.3, 5},
            }
        },

        -- Arcane Convergence
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1232590,
            color = {245/255, 168/255, 34/255},
            show = true,
            entries = {
                {60 * 5 + 26.3, 6},
                {60 * 5 + 35.4, 6},
                {60 * 5 + 44.4, 6},

                {60 * 5 + 56.4, 6},
                {60 * 6 +  5.4, 6},
                {60 * 6 + 14.4, 6},
            }
        },
    },

    -- Phase 2
    -- Mana Sacrifice cast start onwards
    phase2_start = 415,
    phase2 = {
        -- Mana Sacrifice
        {
            event = "SPELL_CAST_START",
            value = 1230529,
            show = false,
            entries = {
                {60 * 6 + 10.3}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1230529,
            show = false,
            entries = {
                {60 * 6 + 11.3}
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1230529,
            show = false,
            entries = {
                {60 * 6 + 11.3}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1230529,
            show = false,
            entries = {
                {60 * 6 + 16.3}
            }
        },

        -- Mana Splinter
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233415,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 6 + 16.3, 12}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1233415,
            show = false,
            entries = {
                {60 * 6 + 28.3}
            }
        },

        -- Dark Singularity (debuff applied to players)
        -- Dark Terminus is not cast if the boss is pushed during the damage amp
        -- So we use this as the phase change instead
        {
            event = "SPELL_AURA_APPLIED",
            value = 1233076,
            show = false,
            entries = {
                {60 * 6 + 28.1},
            }
        }
    },

    -- Single rotation (from any log) of P2 abilities
    phase2_start_relative = 9.5, -- Time between Dark Singularity debuff application, and first P2 Overwhelming Power cast start
    phase2_interval = 44, -- Interval between rotations
    phase2_rotation = {
        -- Silencing Tempest
        -- Debuff lasts for 3s after cast end
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228161,
            color = {114/255, 108/255, 240/255},
            show = true,
            entries = {
                {60 * 7 +  3.3, 6},
            }
        },

        -- Overwhelming Power
        {
            event = "SPELL_CAST_START",
            value = 1228502,
            color = {199/255, 163/255, 115/255},
            show = true,
            entries = {
                {60 * 6 + 28.3, 1.2},
                {60 * 6 + 50.3, 1.2},
            }
        },

        -- Void Harvest
        {
            value = 1243887,
            color = {102/255, 242/255, 242/255},
            show = true,
            entries = {
                {60 * 6 + 32.3, 7},
                {60 * 6 + 40.3, 7},
                {60 * 6 + 48.3, 7},
            }
        },

        -- Death Throes
        {
            event = "SPELL_CAST_START",
            value = 1232221,
            color = {154/255, 66/255, 255/255},
            show = true,
            entries = {
                {60 * 6 + 36.3, 3.5},
            }
        },
    },

    events = {}
}

do
    LRP:MergeTimeline(mythic.phase1_1, mythic.events)

    -- Find phase1_2 start (Mana Sacrifice cast start)
    local phase1_2_log_start

    for _, eventInfo in ipairs(mythic.phase1_2) do
        if eventInfo.event == "SPELL_CAST_START" and eventInfo.value == 1230529 then -- Mana Sacrifice
            phase1_2_log_start = eventInfo.entries[1][1]
        end
    end

    LRP:AddTimeToTimeline(mythic.phase1_2, -phase1_2_log_start)
    LRP:AddTimeToTimeline(mythic.phase1_2, mythic.phase1_2_start)
    LRP:MergeTimeline(mythic.phase1_2, mythic.events)

    -- Find phase2 start (second Mana Sacrifice cast start)
    local phase2_log_start

    for _, eventInfo in ipairs(mythic.phase2) do
        if eventInfo.event == "SPELL_CAST_START" and eventInfo.value == 1230529 then -- Mana Sacrifice
            phase2_log_start = eventInfo.entries[1][1]
        end
    end

    LRP:AddTimeToTimeline(mythic.phase2, -phase2_log_start)
    LRP:AddTimeToTimeline(mythic.phase2, mythic.phase2_start)
    LRP:MergeTimeline(mythic.phase2, mythic.events)

    -- Subtract the time of the first ability (Overwhelming Power cast start)
    local phase2_rotation_log_start = math.huge

    for _, eventInfo in ipairs(mythic.phase2_rotation) do
        for _, entry in ipairs(eventInfo.entries) do
            local entryStart = entry[1]

            phase2_rotation_log_start = math.min(phase2_rotation_log_start, entryStart)
        end
    end

    LRP:AddTimeToTimeline(mythic.phase2_rotation, -phase2_rotation_log_start)

    -- Find Dark Singularity application time
    local darkSingularityTime

    for _, eventInfo in ipairs(mythic.events) do
        if eventInfo.event == "SPELL_AURA_APPLIED" and eventInfo.value == 1233076 then -- Dark Singularity
            darkSingularityTime = eventInfo.entries[1][1]
        end
    end

    LRP:AddTimeToTimeline(mythic.phase2_rotation, darkSingularityTime + mythic.phase2_start_relative)

    -- Repeat phase 2 rotation
    LRP:RepeatTimeline(mythic.phase2_rotation, mythic.phase2_interval, 4)

    LRP:MergeTimeline(mythic.phase2_rotation, mythic.events)
end

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic