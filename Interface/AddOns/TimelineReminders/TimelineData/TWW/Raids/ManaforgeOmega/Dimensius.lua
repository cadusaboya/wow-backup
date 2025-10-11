local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 8

local heroic = {
    phases = {
        {
            event = "SPELL_CAST_START",
            value = 1234898, -- Event Horizon
            count = 1,
            name = "Intermission 1",
            shortName = "Intermission",
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1246143, -- Touch of Oblivion
            count = 1,
            name = "Artoshion",
            shortName = "Artoshion",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1246143, -- Touch of Oblivion
            count = 1,
            name = "Intermission 2",
            shortName = "Intermission",
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1246143, -- Touch of Oblivion
            count = 2,
            name = "Pargoth",
            shortName = "Pargoth",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1246143, -- Touch of Oblivion
            count = 2,
            name = "Roleplay",
            shortName = "Roleplay",
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1231716, -- Extinguish the Stars
            count = 1,
            name = "Phase 3",
            shortName = "Phase 3",
        },
    },

    phase1_interval = 94, -- Time between Devours
	phase1_rotation = {
        -- Devour
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1229038,
            color = {237/255, 26/255, 65/255},
            show = true,
            entries = {
                {60 * 0 + 11.8, 5}
            }
        },

        -- Dark Matter
        {
            event = "SPELL_CAST_START",
            value = 1230979,
            color = {229/255, 114/255, 237/255},
            show = true,
            entries = {
                {60 * 0 + 35.3, 4},
                {60 * 1 + 18.8, 4},
            }
        },

        -- Shattered Space
        {
            value = 1243690,
            color = {66/255, 64/255, 227/255},
            show = true,
            entries = {
                {60 * 0 + 44.0, 10},
                {60 * 1 + 31.0, 10},
            }
        },

        -- Reverse Gravity
        {
            value = 1243577,
            color = {169/255, 232/255, 198/255},
            show = true,
            entries = {
                {60 * 0 + 52.9, 6},
                {60 * 1 + 35.3, 6},
            }
        },

        -- Massive Smash
        {
            event = "SPELL_CAST_START",
            value = 1230087,
            color = {184/255, 140/255, 99/255},
            show = true,
            entries = {
                {60 * 0 + 23.5, 4},
                {60 * 1 + 10.6, 4},
            }
        },
    },

    -- phase1_end timers are all set dynamically
    event_horizon_cast_start = 180,
    phase1_end = {
        -- Cosmic Radiation
        {
            event = "SPELL_AURA_REMOVED",
            value = 1228367,
            show = false,
            entries = {}
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1237776,
            show = false,
            entries = {}
        },

        -- Event Horizon
        {
            event = "SPELL_CAST_START",
            value = 1234898,
            show = false,
            entries = {}
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1234898,
            show = false,
            entries = {}
        },

        -- Phenomenal Cosmic Power
        {
            event = "SPELL_AURA_APPLIED",
            value = 1232888,
            show = false,
            entries = {}
        },
    },

    intermission1_duration = 40, -- Time between Event Horizon cast start, and Artoshion's Touch of Oblivion aura applied

    artoshion_duration = 70, -- Touch of Oblivion buff duration
    artoshion_log_start = 60 * 3 + 16.7, -- Touch of Oblivion application in log
    artoshion_interval = 35.3, -- Time between Conqueror's Cross casts
    artoshion_rotation = { -- Includes Dimensius' casts
        -- Extinction
        {
            event = "SPELL_CAST_START",
            value = 1238765,
            color = {178/255, 159/255, 181/255},
            show = true,
            entries = {
                {60 * 3 + 40.4, 8.5},
            }
        },

        -- Gamma Burst
        -- Debuff aura applied
        {
            value = 1237325,
            color = {207/255, 209/255, 92/255},
            show = true,
            entries = {
                {60 * 3 + 58.5, 4},
            }
        },

        -- Conqueror's Cross
        {
            event = "SPELL_CAST_START",
            value = 1239262,
            color = {104/255, 26/255, 163/255},
            show = true,
            entries = {
                {60 * 3 + 28.6, 2.5},
            }
        },

        -- Mass Ejection
        {
            event = "SPELL_CAST_START",
            value = 1237694,
            color = {29/255, 209/255, 209/255},
            show = true,
            entries = {
                {60 * 3 + 35.7, 4},
                {60 * 3 + 53.3, 4},
            }
        },
    },

    intermission2_duration = 40, -- Time between first Touch of Oblivion remove, and second Touch of Oblivion apply

    pargoth_duration = 75, -- Touch of Oblivion buff duration
    pargoth_log_start = 60 * 4 + 56.6, -- Touch of Oblivion application in log
    pargoth_interval = 35.3, -- Time between Conqueror's Cross casts
    pargoth_rotation = { -- Includes Dimensius' casts
        -- Extinction
        {
            event = "SPELL_CAST_START",
            value = 1238765,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 5 + 28.0, 8.5},
            }
        },

        -- Gamma Burst
        {
            value = 1237325,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 5 + 46.2, 4},
            }
        },

        -- Conqueror's Cross
        {
            event = "SPELL_CAST_START",
            value = 1239262,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 5 + 16.2, 2.5},
            }
        },

        -- Stardust Nova
        {
            event = "SPELL_CAST_START",
            value = 1237695,
            color = {58/255, 224/255, 242/255},
            show = true,
            entries = {
                {60 * 5 + 23.3, 3},
            }
        },
    },

    roleplay_duration = 31.5, -- Time between 2nd Touch of Oblivion aura removed, and Extinguish the Stars aura applied

    phase3_log_start = 60 * 6 + 48.6, -- Extinguish the Stars aura applied
    phase3_events = {
        -- Extinguish The Stars
        {
            event = "SPELL_AURA_APPLIED",
            value = 1231716,
            color = {26/255, 42/255, 150/255},
            show = true,
            entries = {
                {60 * 6 + 48.6, 10}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1231716,
            show = false,
            entries = {
                {60 * 6 + 58.7}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1231716,
            show = false,
            entries = {
                {60 * 6 + 48.6}
            }
        },

        -- Devour
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1233539,
            color = {237/255, 26/255, 65/255},
            show = true,
            entries = {
                {60 * 7 + 19.8, 5},
                {60 * 8 + 59.8, 5}
            }
        },

        -- Darkened Sky
        -- Waves go out 4, 6, 8 seconds after cast success
        -- The timestamps here are the cast starts
        -- These are transformed later
        {
            value = 1234044,
            color = {222/255, 168/255, 75/255},
            show = true,
            entries = {
                {60 * 7 + 53.2},
                {60 * 8 + 26.5},
            }
        },

        -- Supernova
        -- Damage event happens 5s after cast success
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1232973,
            color = {100/255, 103/255, 115/255},
            show = true,
            entries = {
                {60 * 7 + 30.2, 5},
                {60 * 7 + 44.7, 5},
                {60 * 8 + 18.0, 5},
                {60 * 8 + 51.3, 5},
                {60 * 9 + 10.2, 5},
                {60 * 9 + 24.7, 5},
            }
        },

        -- Voidgrasp
        {
            value = 1250055,
            color = {78/255, 44/255, 201/255},
            show = true,
            entries = {
                {60 * 7 + 33.2, 8},
                {60 * 8 +  6.5, 8},
                {60 * 8 + 39.8, 8},
                {60 * 9 + 13.2, 8},
            }
        },

        -- Cosmic Collapse
        {
            event = "SPELL_CAST_START",
            value = 1234263,
            color = {184/255, 140/255, 99/255},
            show = true,
            entries = {
                {60 * 7 + 37.6, 4},
                {60 * 8 + 10.9, 4},
                {60 * 8 + 44.3, 4},
                {60 * 9 + 17.6, 4},
            }
        },
    },

    events = {
	}
}

do
    -- Phase 1
    LRP:RepeatTimeline(heroic.phase1_rotation, heroic.phase1_interval, 4)

    heroic.phase1_end[1].entries[1] = {heroic.event_horizon_cast_start} -- Cosmic Radiation (P1)
    heroic.phase1_end[2].entries[1] = {heroic.event_horizon_cast_start + 5.7} -- Cosmic Radiation (intermission onwards)
    heroic.phase1_end[3].entries[1] = {heroic.event_horizon_cast_start, 4} -- Event Horizon (cast start)
    heroic.phase1_end[4].entries[1] = {heroic.event_horizon_cast_start + 4} -- Event Horizon (cast success)
    heroic.phase1_end[5].entries[1] = {heroic.event_horizon_cast_start + 5.7} -- Phenomenal Cosmic Power

    -- Remove all entries after Event Horizon cast start
    for _, event in ipairs(heroic.phase1_rotation) do
        for index, entry in ipairs_reverse(event.entries) do
            if (entry[1] + (entry[2] or 0)) > heroic.event_horizon_cast_start then
                event.entries[index] = nil
            end
        end
    end

    LRP:MergeTimeline(heroic.phase1_end, heroic.events)
    LRP:MergeTimeline(heroic.phase1_rotation, heroic.events)

    -- Artoshion
    local artoshionStart = heroic.event_horizon_cast_start + heroic.intermission1_duration
    local artoshionEnd = artoshionStart + heroic.artoshion_duration

    LRP:AddTimeToTimeline(heroic.artoshion_rotation, -heroic.artoshion_log_start)
    LRP:RepeatTimeline(heroic.artoshion_rotation, heroic.artoshion_interval, 4)
    LRP:AddTimeToTimeline(heroic.artoshion_rotation, artoshionStart)

    -- Remove all entries after artoshion dies
    for _, event in ipairs(heroic.artoshion_rotation) do
        for index, entry in ipairs_reverse(event.entries) do
            if (entry[1] + (entry[2] or 0)) > artoshionEnd then
                event.entries[index] = nil
            end
        end
    end

    -- Add Touch of Oblivion
    tAppendAll(
        heroic.artoshion_rotation,
        {
            {
                event = "SPELL_AURA_APPLIED",
                value = 1246143,
                show = false,
                entries = {
                    {artoshionStart},
                }
            },
            {
                event = "SPELL_AURA_REMOVED",
                value = 1246143,
                show = false,
                entries = {
                    {artoshionEnd},
                }
            },
        }
    )

    LRP:MergeTimeline(heroic.artoshion_rotation, heroic.events)

    -- Pargoth
    local pargothStart = artoshionEnd + heroic.intermission2_duration
    local pargothEnd = pargothStart + heroic.pargoth_duration

    LRP:AddTimeToTimeline(heroic.pargoth_rotation, -heroic.pargoth_log_start)
    LRP:RepeatTimeline(heroic.pargoth_rotation, heroic.pargoth_interval, 4)
    LRP:AddTimeToTimeline(heroic.pargoth_rotation, pargothStart)

    -- Remove all entries after pargoth dies
    for _, event in ipairs(heroic.pargoth_rotation) do
        for index, entry in ipairs_reverse(event.entries) do
            if (entry[1] + (entry[2] or 0)) > pargothEnd then
                event.entries[index] = nil
            end
        end
    end

    -- Add Touch of Oblivion
    tAppendAll(
        heroic.pargoth_rotation,
        {
            {
                event = "SPELL_AURA_APPLIED",
                value = 1246143,
                show = false,
                entries = {
                    {pargothStart},
                }
            },
            {
                event = "SPELL_AURA_REMOVED",
                value = 1246143,
                show = false,
                entries = {
                    {pargothEnd},
                }
            },
        }
    )

    LRP:MergeTimeline(heroic.pargoth_rotation, heroic.events)

    -- Add phase 3 start triggers
    tAppendAll(
        heroic.events,
        {
            {
                event = "SPELL_CAST_START",
                value = 1240310,
                show = false,
                entries = {
                    {pargothEnd + 2},
                }
            },
        }
    )

    -- Phase 3
    local phase3_start = pargothEnd + heroic.roleplay_duration

    -- Transform Darkened Sky events
    for _, eventInfo in ipairs(heroic.phase3_events) do
        if eventInfo.value == 1234044 then -- Darkened Sky
            local transformed = {}

            for _, entry in ipairs(eventInfo.entries) do
                tAppendAll(
                    transformed,
                    {
                        {entry[1] + 2.5, 1.5},
                        {entry[1] + 4.5, 1.5},
                        {entry[1] + 6.5, 1.5}
                    }
                )
            end

            eventInfo.entries = transformed
        end
    end

    LRP:AddTimeToTimeline(heroic.phase3_events, -heroic.phase3_log_start)
    LRP:AddTimeToTimeline(heroic.phase3_events, phase3_start)
    LRP:MergeTimeline(heroic.phase3_events, heroic.events)
end

local mythic = {
    phases = {
        {
            event = "SPELL_CAST_START",
            value = 1234898, -- Event Horizon
            count = 1,
            name = "Intermission 1",
            shortName = "Intermission",
        },
        {
            event = "SPELL_CAST_START",
            value = 1239262, -- Conqueror's Cross
            count = 1,
            name = "Artoshion",
            shortName = "Artoshion",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1246143, -- Touch of Oblivion
            count = 1,
            name = "Intermission 2",
            shortName = "Intermission",
        },
        {
            event = "SPELL_CAST_START",
            value = 1239262, -- Conqueror's Cross
            count = 3,
            name = "Pargoth",
            shortName = "Pargoth",
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1246143, -- Touch of Oblivion
            count = 2,
            name = "Roleplay",
            shortName = "Roleplay",
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1245292, -- Destabilized
            count = 1,
            name = "Phase 3",
            shortName = "Phase 3",
        },
    },

    phase1_interval = 60 * 1 + 24.2, -- Time between Devours
	phase1_rotation = {
        -- Devour
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1229038,
            color = {237/255, 26/255, 65/255},
            show = true,
            entries = {
                {60 * 0 + 12.6, 5}
            }
        },

        -- Dark Matter
        {
            event = "SPELL_CAST_START",
            value = 1230979,
            color = {229/255, 114/255, 237/255},
            show = true,
            entries = {
                {60 * 0 + 31.6, 4},
                {60 * 1 + 10.6, 4},
            }
        },

        -- Shattered Space
        {
            value = 1243690,
            color = {66/255, 64/255, 227/255},
            show = true,
            entries = {
                {60 * 0 + 40.0, 10},
                {60 * 1 + 22.0, 10},
            }
        },

        -- Reverse Gravity
        {
            value = 1243577,
            color = {169/255, 232/255, 198/255},
            show = true,
            entries = {
                {60 * 0 + 43.2, 6},
                {60 * 1 + 25.3, 6},
            }
        },

        -- Massive Smash
        {
            event = "SPELL_CAST_START",
            value = 1230087,
            color = {184/255, 140/255, 99/255},
            show = true,
            entries = {
                {60 * 0 + 21.1, 4},
                {60 * 1 +  3.2, 4},
            }
        },
    },

    -- phase1_end timers are all set dynamically
    event_horizon_cast_start = 180,
    phase1_end = {
        -- Cosmic Radiation
        {
            event = "SPELL_AURA_REMOVED",
            value = 1228367,
            show = false,
            entries = {}
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1237776,
            show = false,
            entries = {}
        },

        -- Event Horizon
        {
            event = "SPELL_CAST_START",
            value = 1234898,
            show = false,
            entries = {}
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1234898,
            show = false,
            entries = {}
        },

        -- Phenomenal Cosmic Power
        {
            event = "SPELL_AURA_APPLIED",
            value = 1232888,
            show = false,
            entries = {}
        },
    },

    intermission1_duration = 40, -- Time between Event Horizon cast start, and Artoshion's Touch of Oblivion aura applied

    artoshion_duration = 55, -- Touch of Oblivion buff duration
    artoshion_log_start = 60 * 3 + 42.0, -- Touch of Oblivion application in log
    artoshion_interval = 31.5, -- Time between Conqueror's Cross casts
    artoshion_rotation = { -- Includes Dimensius' casts
        -- Extinction
        {
            event = "SPELL_CAST_START",
            value = 1238765,
            color = {178/255, 159/255, 181/255},
            show = true,
            entries = {
                {60 * 3 + 56.4, 8.5},
            }
        },

        -- Gamma Burst
        -- Debuff aura applied
        {
            value = 1237325,
            color = {207/255, 209/255, 92/255},
            show = true,
            entries = {
                {60 * 4 + 11.0, 4},
            }
        },

        -- Conqueror's Cross
        {
            event = "SPELL_CAST_START",
            value = 1239262,
            color = {104/255, 26/255, 163/255},
            show = true,
            entries = {
                {60 * 3 + 45.8, 2.5},
            }
        },

        -- Mass Destruction
        {
            event = "SPELL_CAST_START",
            value = 1249423,
            color = {149/255, 240/255, 171/255},
            show = true,
            entries = {
                {60 * 3 + 49.0, 5},
                {60 * 4 +  4.8, 5},
            }
        },

        -- Inverse Gravity
        {
            value = 1234244,
            color = {219/255, 50/255, 138/255},
            show = true,
            entries = {
                {60 * 3 + 58.5, 5},
            }
        },
    },

    intermission2_duration = 30, -- Time between first Touch of Oblivion remove, and second Touch of Oblivion apply

    pargoth_duration = 75, -- Touch of Oblivion buff duration
    pargoth_log_start = 60 * 4 + 56.5, -- Touch of Oblivion application in log
    pargoth_interval = 31.5, -- Time between Conqueror's Cross casts
    pargoth_rotation = { -- Includes Dimensius' casts
        -- Extinction
        {
            event = "SPELL_CAST_START",
            value = 1238765,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 5 + 20.5, 8.5},
            }
        },

        -- Gamma Burst
        {
            value = 1237325,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 5 + 35.1, 4},
            }
        },

        -- Conqueror's Cross
        {
            event = "SPELL_CAST_START",
            value = 1239262,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {60 * 5 + 10.0, 2.5},
            }
        },

        -- Starshard Nova
        {
            event = "SPELL_CAST_START",
            value = 1251619,
            color = {58/255, 224/255, 242/255},
            show = true,
            entries = {
                {60 * 5 + 13.1, 3},
            }
        },

        -- Inverse Gravity
        {
            value = 1234244,
            color = {219/255, 50/255, 138/255},
            show = true,
            entries = {
                {60 * 5 + 22.6, 5},
            }
        },
    },

    roleplay_duration = 32, -- Time between 2nd Touch of Oblivion aura removed, and Extinguish the Stars aura applied

    phase3_log_start = 60 * 6 + 45.9, -- Extinguish the Stars aura applied
    phase3_interval = 80,
    phase3_start = {
        -- Extinguish The Stars
        {
            event = "SPELL_AURA_APPLIED",
            value = 1231716,
            color = {26/255, 42/255, 150/255},
            show = true,
            entries = {
                {60 * 6 + 45.9, 10}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1231716,
            show = false,
            entries = {
                {60 * 6 + 55.9}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1231716,
            show = false,
            entries = {
                {60 * 6 + 45.9}
            }
        },

        -- Destabilized
        {
            event = "SPELL_AURA_APPLIED",
            value = 1245292,
            color = {31/255, 240/255, 101/255},
            show = true,
            entries = {
                {60 * 6 + 29.4, 15}
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1245292,
            show = false,
            entries = {
                {60 * 6 + 44.4}
            }
        },

        -- Darkened Sky
        -- This one does not have a combat log event
        -- Should be 12s after the Extinguish the Stars cast success
        {
            value = 1234044,
            color = {222/255, 168/255, 75/255},
            show = true,
            entries = {
                {60 * 6 + 57.9},
            }
        },
    },

    -- Everything after Exitinguish the Stars, before 2nd Devour
    phase3_rotation1 = {
        -- Devour
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1233539,
            color = {237/255, 26/255, 65/255},
            show = true,
            entries = {
                {60 * 7 + 18.9, 5},
            }
        },

        -- Supernova
        -- Start 5s before damage event
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1232973,
            color = {95/255, 51/255, 255/255},
            show = true,
            entries = {
                {60 * 7 + 25.9, 5},
            }
        },

        -- Darkened Sky
        -- Waves go out 4, 6, 8 seconds after cast success
        -- The timestamps here are the cast starts
        -- These are transformed later
        {
            value = 1234044,
            color = {222/255, 168/255, 75/255},
            show = true,
            entries = {
                {60 * 7 + 43.9},
                {60 * 8 + 13.9},
            }
        },

        -- Cosmic Collapse
        {
            event = "SPELL_CAST_START",
            value = 1234263,
            color = {184/255, 140/255, 99/255},
            show = true,
            entries = {
                {60 * 7 + 26.8, 4},
                {60 * 7 + 56.9, 4},
                {60 * 8 + 26.9, 4},
            }
        },

        -- Inverse Gravity
        {
            value = 1234244,
            color = {219/255, 50/255, 138/255},
            show = true,
            entries = {
                {60 * 7 + 28.8, 5},
                {60 * 7 + 54.9, 5},
                {60 * 8 + 26.9, 5},
            }
        },
    },
    
    -- Everything after 2nd Devour
    phase3_rotation2 = {
        -- Devour
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1233539,
            color = {237/255, 26/255, 65/255},
            show = true,
            entries = {
                {60 * 8 + 36.7, 5},
                {60 * 9 + 56.7, 5},
            }
        },

        -- Supernova
        -- Start 5s before damage event
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1232973,
            color = {95/255, 51/255, 255/255},
            show = true,
            entries = {
                {60 * 8 + 43.7, 5},
            }
        },

        -- Darkened Sky
        -- Waves go out 4, 6, 8 seconds after cast success
        -- The timestamps here are the cast starts
        -- These are transformed later
        {
            value = 1234044,
            color = {222/255, 168/255, 75/255},
            show = true,
            entries = {
                {60 * 9 +  1.6},
                {60 * 9 + 31.7},
            }
        },

        -- Cosmic Collapse
        {
            event = "SPELL_CAST_START",
            value = 1234263,
            color = {184/255, 140/255, 99/255},
            show = true,
            entries = {
                {60 * 8 + 54.7, 4},
                {60 * 9 + 24.7, 4},
            }
        },

        -- Inverse Gravity
        {
            value = 1234244,
            color = {219/255, 50/255, 138/255},
            show = true,
            entries = {
                {60 * 8 + 50.6, 5},
                {60 * 9 + 22.6, 5},
            }
        },
    },


    events = {
	}
}

do
    -- Phase 1
    LRP:RepeatTimeline(mythic.phase1_rotation, mythic.phase1_interval, 4)

    mythic.phase1_end[1].entries[1] = {mythic.event_horizon_cast_start} -- Cosmic Radiation (P1)
    mythic.phase1_end[2].entries[1] = {mythic.event_horizon_cast_start + 5.7} -- Cosmic Radiation (intermission onwards)
    mythic.phase1_end[3].entries[1] = {mythic.event_horizon_cast_start, 4} -- Event Horizon (cast start)
    mythic.phase1_end[4].entries[1] = {mythic.event_horizon_cast_start + 4} -- Event Horizon (cast success)
    mythic.phase1_end[5].entries[1] = {mythic.event_horizon_cast_start + 5.7} -- Phenomenal Cosmic Power

    -- Remove all entries after Event Horizon cast start
    for _, event in ipairs(mythic.phase1_rotation) do
        for index, entry in ipairs_reverse(event.entries) do
            if (entry[1] + (entry[2] or 0)) > mythic.event_horizon_cast_start then
                event.entries[index] = nil
            end
        end
    end

    LRP:MergeTimeline(mythic.phase1_end, mythic.events)
    LRP:MergeTimeline(mythic.phase1_rotation, mythic.events)

    -- Artoshion
    local artoshionStart = mythic.event_horizon_cast_start + mythic.intermission1_duration
    local artoshionEnd = artoshionStart + mythic.artoshion_duration

    LRP:AddTimeToTimeline(mythic.artoshion_rotation, -mythic.artoshion_log_start)
    LRP:RepeatTimeline(mythic.artoshion_rotation, mythic.artoshion_interval, 4)
    LRP:AddTimeToTimeline(mythic.artoshion_rotation, artoshionStart)

    -- Remove all entries after artoshion dies
    for _, event in ipairs(mythic.artoshion_rotation) do
        for index, entry in ipairs_reverse(event.entries) do
            if (entry[1] + (entry[2] or 0)) > artoshionEnd then
                event.entries[index] = nil
            end
        end
    end

    -- Add Touch of Oblivion
    tAppendAll(
        mythic.artoshion_rotation,
        {
            {
                event = "SPELL_AURA_APPLIED",
                value = 1246143,
                show = false,
                entries = {
                    {artoshionStart},
                }
            },
            {
                event = "SPELL_AURA_REMOVED",
                value = 1246143,
                show = false,
                entries = {
                    {artoshionEnd},
                }
            },
        }
    )

    LRP:MergeTimeline(mythic.artoshion_rotation, mythic.events)

    -- Pargoth
    local pargothStart = artoshionEnd + mythic.intermission2_duration
    local pargothEnd = pargothStart + mythic.pargoth_duration

    LRP:AddTimeToTimeline(mythic.pargoth_rotation, -mythic.pargoth_log_start)
    LRP:RepeatTimeline(mythic.pargoth_rotation, mythic.pargoth_interval, 4)
    LRP:AddTimeToTimeline(mythic.pargoth_rotation, pargothStart)

    -- Remove all entries after pargoth dies
    for _, event in ipairs(mythic.pargoth_rotation) do
        for index, entry in ipairs_reverse(event.entries) do
            if (entry[1] + (entry[2] or 0)) > pargothEnd then
                event.entries[index] = nil
            end
        end
    end

    -- Add Touch of Oblivion
    tAppendAll(
        mythic.pargoth_rotation,
        {
            {
                event = "SPELL_AURA_APPLIED",
                value = 1246143,
                show = false,
                entries = {
                    {pargothStart},
                }
            },
            {
                event = "SPELL_AURA_REMOVED",
                value = 1246143,
                show = false,
                entries = {
                    {pargothEnd},
                }
            },
        }
    )

    LRP:MergeTimeline(mythic.pargoth_rotation, mythic.events)

    -- Add phase 3 start triggers
    tAppendAll(
        mythic.events,
        {
            {
                event = "SPELL_CAST_START",
                value = 1240310,
                show = false,
                entries = {
                    {pargothEnd + 2},
                }
            },
        }
    )

    -- Phase 3
    local phase3_start = pargothEnd + mythic.roleplay_duration

    LRP:AddTimeToTimeline(mythic.phase3_start, -mythic.phase3_log_start)
    LRP:AddTimeToTimeline(mythic.phase3_start, phase3_start)

    LRP:AddTimeToTimeline(mythic.phase3_rotation1, -mythic.phase3_log_start)
    LRP:AddTimeToTimeline(mythic.phase3_rotation1, phase3_start)

    LRP:MergeTimeline(mythic.phase3_rotation1, mythic.events)
    LRP:MergeTimeline(mythic.phase3_start, mythic.events)

    -- Find first P3 Devour cast success
    local first_devour

    for _, eventInfo in ipairs(mythic.phase3_rotation1) do
        if eventInfo.event == "SPELL_CAST_SUCCESS" and eventInfo.value == 1233539 then -- Devour
            first_devour = eventInfo.entries[1][1]
        end
    end

    local second_devour_log

    for _, eventInfo in ipairs(mythic.phase3_rotation2) do
        if eventInfo.event == "SPELL_CAST_SUCCESS" and eventInfo.value == 1233539 then -- Devour
            second_devour_log = eventInfo.entries[1][1]
        end
    end

    LRP:AddTimeToTimeline(mythic.phase3_rotation2, -second_devour_log)
    LRP:AddTimeToTimeline(mythic.phase3_rotation2, first_devour + mythic.phase3_interval)
    LRP:MergeTimeline(mythic.phase3_rotation2, mythic.events)

    -- Transform Darkened Sky events
    for _, eventInfo in ipairs(mythic.events) do
        if eventInfo.value == 1234044 then -- Darkened Sky
            local transformed = {}

            for _, entry in ipairs(eventInfo.entries) do
                tAppendAll(
                    transformed,
                    {
                        {entry[1] + 2.5, 1.5},
                        {entry[1] + 4.5, 1.5},
                        {entry[1] + 6.5, 1.5}
                    }
                )
            end

            eventInfo.entries = transformed
        end
    end
end

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic