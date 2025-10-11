local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 7

local heroic = {
    phases = {
        {
            event = "SPELL_CAST_START",
            value = 1227734, -- Coalesce Voidwing
            count = 1,
            name = "Phase 2",
            shortName = "P2",
        },
        {
            event = "SPELL_CAST_START",
            value = 1228065, -- Rally the Shadowguard
            count = 1,
            name = "Intermission 1",
            shortName = "I1",
        },
        {
            event = "SPELL_CAST_START",
            value = 1228265, -- King's Hunger
            count = 1,
            name = "Intermission 2",
            shortName = "I2",
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1224822, -- Tyranny
            count = 1,
            name = "Phase 3",
            shortName = "P3",
        },
    },

    -- All events before the first Coalesce Voidwing cast
    -- This is separated because there is a forced push in P1 at 50% boss HP
    phase1 = {
        -- Invoke the Oath
        {
            event = "SPELL_CAST_START",
            value = 1224906,
            show = false,
            entries = {
                {60 * 1 + 55.1, 2}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1224906,
            show = false,
            entries = {
                {60 * 1 + 57.1, 2}
            }
        },

        -- Decree: Oath-Bound
		{
            event = "SPELL_CAST_SUCCESS",
            value = 1224731,
            color = {235/255, 199/255, 226/255},
            show = true,
            entries = {
                {60 * 0 +  3.1, 6}
            }
        },

        -- Subjugation Rule
        -- This spell is not actually cast: it's the "parent" ability of the tank combo in the journal
        -- The timing of these depends on the order that they're executed, so we just make each cast 3s long
        {
            value = 1224776,
            color = {235/255, 80/255, 30/255},
            show = true,
            entries = {
                {60 * 0 + 14.5, 3},
                {60 * 0 + 18.5, 3},
                {60 * 0 + 22.5, 3},
                {60 * 0 + 26.5, 3},

                {60 * 0 + 54.5, 3},
                {60 * 0 + 58.5, 3},
                {60 * 1 +  2.5, 3},
                {60 * 1 +  6.5, 3},

                {60 * 1 + 34.5, 3},
                {60 * 1 + 38.5, 3},
                {60 * 1 + 42.5, 3},
                {60 * 1 + 46.5, 3},
            }
        },

        -- Banishment
        -- Auras are applied some time after cast success, so we don't use the actual event
        {
            value = 1227549,
            color = {108/255, 21/255, 138/255},
            show = true,
            entries = {
                {60 * 0 + 32.0, 8},
                {60 * 0 + 47.9, 8},
                {60 * 1 + 12.0, 8},
                {60 * 1 + 27.9, 8},
            }
        },

        -- Behead
        -- Only show the first instance of the debuff, so there's actually 0.5s between bars
        {
            value = 1224864,
            color = {71/255, 29/255, 209/255},
            show = true,
            entries = {
                {60 * 0 + 34.5, 3},
                {60 * 0 + 38.0, 3},

                {60 * 1 + 14.5, 3},
                {60 * 1 + 18.0, 3},
            }
        },

        -- Besiege
        -- It takes around 23 seconds from the first breath starting, to the last breath finishing
        -- Looks like breaths start ~2 seconds after Command: Besiege cast success
        {
            value = 1227384,
            color = {74/255, 135/255, 232/255},
            show = true,
            entries = {
                {60 * 0 + 52.0, 23},
                {60 * 1 + 32.0, 23},
            }
        },
    },

    -- All events before Rally the Shadowguard
    phase2_1_start = 119.5, -- Coalesce Voidwing cast start
    phase2_1_duration = 38.4, -- Time between Coalesce Voidwing cast start, and Rally the Shadowguard cast start
    phase2_1 = {
        -- Coalesce Voidwing
        {
            event = "SPELL_CAST_START",
            value = 1227734,
            color = {240/255, 225/255, 91/255},
            show = true,
            entries = {
                {60 * 1 + 47.1, 6.2},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1227734,
            show = false,
            entries = {
                {60 * 1 + 53.3},
            }
        },

        -- Behead
        {
            value = 1224864,
            color = {255/255, 255/255, 255/255},
            show = true,
            entries = {
                {60 * 2 +  7.5, 3.5},
            }
        },

        -- Netherbreaker
        {
            event = "SPELL_CAST_START",
            value = 1228115,
            color = {235/255, 30/255, 136/255},
            show = true,
            entries = {
                {60 * 1 + 58.6, 7.8},
            }
        },

        -- Dimension Breath
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228163,
            color = {150/255, 100/255, 232/255},
            show = true,
            entries = {
                {60 * 2 + 19.5, 4},
            }
        },

        -- Cosmic Maw
        {
            event = "SPELL_CAST_START",
            value = 1234529,
            color = {209/255, 170/255, 128/255},
            show = true,
            entries = {
                {60 * 2 +  9.5, 1.25},
            }
        },
    },

    -- All events during Seal the Forge
    -- This assumes the full intermission is played (i.e. you push at the very end)
    intermission1_duration = 59, -- Royal Ward duration (Self-Destruct finishes casting 60s after this). Titans die 1s before this ends.
    intermission1 = {
        -- Rally the Shadowguard
        {
            event = "SPELL_CAST_START",
            value = 1228065,
            show = false,
            entries = {
                {60 * 2 + 56.1},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228065,
            show = false,
            entries = {
                {60 * 3 +  0.1},
            }
        },

        -- Seal the Forge
        {
            event = "SPELL_CAST_START",
            value = 1232327,
            show = false,
            entries = {
                {60 * 3 +  1.1, 1},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1232327,
            show = false,
            entries = {
                {60 * 3 +  2.1},
            }
        },

        -- Royal Ward
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228284,
            show = false,
            entries = {
                {60 * 3 +  0.1},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1228284,
            show = false,
            entries = {} -- Added dynamically
        },

        -- Nexus Beams
        -- Spell cast success
        {
            value = 1228075,
            color = {80/255, 237/255, 242/255},
            show = true,
            entries = {
                {60 * 3 + 28.8, 7},
                {60 * 3 + 49.5, 7},
            }
        },

        -- Netherblast
        -- Spell cast start
        {
            value = 1230263,
            color = {245/255, 122/255, 231/255},
            show = true,
            entries = {
                {60 * 3 +  8.0, 3},
                {60 * 3 + 14.0, 3},
                {60 * 3 + 20.0, 3},
                {60 * 3 + 36.8, 3},
            }
        },

        -- Dread Mortar
        -- Spell cast success
        {
            value = 1232399,
            color = {195/255, 187/255, 237/255},
            show = true,
            entries = {
                {60 * 3 + 14.1, 4.5},
                {60 * 3 + 38.1, 4.5},
            }
        },

        -- Reap
        -- Spell cast start
        {
            value = 1228053,
            color = {227/255, 141/255, 98/255},
            show = true,
            entries = {
                {60 * 3 + 16.1, 1},
                {60 * 3 + 28.3, 1},
                {60 * 3 + 40.4, 1},
                {60 * 3 + 52.5, 1},
            }
        },
    },

    -- All events from (excluding) Royal Ward dropping, to (excluding) King's Hunter cast start
    log_royal_ward_applied = 60 * 2 + 29.5, -- First Royal Ward application in the log
    phase2_2 = {
        -- Behead
        {
            value = 1224864,
            color = {255/255, 255/255, 255/255},
            show = true,
            entries = {
                {60 * 3 + 47.5, 3.5},
            }
        },

        -- Netherbreaker
        {
            event = "SPELL_CAST_START",
            value = 1228115,
            color = {255/255, 255/255, 255/255},
            show = true,
            entries = {
                {60 * 3 + 40.6, 7.8},
            }
        },

        -- Dimension Breath
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228163,
            color = {255/255, 255/255, 255/255},
            show = true,
            entries = {
                {60 * 3 + 59.5, 4},
            }
        },

        -- Cosmic Maw
        {
            event = "SPELL_CAST_START",
            value = 1234529,
            color = {255/255, 255/255, 255/255},
            show = true,
            entries = {
                {60 * 3 + 49.6, 1.25},
            }
        },
    },

    -- All events from (including) King's Hunger cast start, to (excluding) Tyranny cast success
    intermission2_duration = 30, -- King's Hunger buff duration (max 30)
    intermission2_start_relative = 97.6, -- Time between first Royal Ward application, and King's Hunger cast start
    intermission2 = {
        -- King's Hunger
        {
            event = "SPELL_CAST_START",
            value = 1228265,
            show = false,
            entries = {
                {0, 6},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228265,
            show = false,
            entries = {
                {6},
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228265,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {6},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1228265,
            show = false,
            entries = {}
        },

        -- Royal Ward
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228284,
            show = false,
            entries = {
                {0},
            }
        },
    },

    -- All events from (including) Tyranny cast success
    -- Tyranny cast success happens 1 second after King's Hunger buff is removed
    phase3 = {
        -- Tyranny
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1224822,
            show = false,
            entries = {
                {60 * 4 + 32.6},
            }
        },

        -- Galactic Smash
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1226648,
            color = {31/255, 79/255, 237/255},
            show = true,
            entries = {
                {60 * 4 + 36.6, 12},
                {60 * 5 + 31.6, 12},
                {60 * 6 + 26.6, 12},
            }
        },

        -- Starkiller Swing
        {
            event = "SPELL_CAST_START",
            value = 1226024,
            color = {206/255, 225/255, 242/255},
            show = true,
            entries = {
                {60 * 5 +  8.4, 6},
                {60 * 5 + 23.4, 6},

                {60 * 6 +  3.4, 6},
                {60 * 6 + 18.4, 6},

                {60 * 6 + 58.4, 6},
                {60 * 7 + 13.4, 6},
            }
        },

        -- World in Twilight (enrage)
        {
            event = "SPELL_AURA_APPLIED",
            value = 1249234,
            color = {242/255, 15/255, 52/255},
            show = true,
            entries = {
                {60 * 7 + 24.1, 20},
            }
        },
    },

    events = {}
}

do
    -- Phase 1
    LRP:MergeTimeline(heroic.phase1, heroic.events)

    -- Phase 2 (1)
    local phase2_1_log_start

    for _, eventInfo in ipairs(heroic.phase2_1) do
        if eventInfo.event == "SPELL_CAST_START" and eventInfo.value == 1227734 then -- Coalesce Voidwing
            phase2_1_log_start = eventInfo.entries[#eventInfo.entries][1]

            break
        end
    end

    LRP:AddTimeToTimeline(heroic.phase2_1, -phase2_1_log_start)
    LRP:AddTimeToTimeline(heroic.phase2_1, heroic.phase2_1_start)
    LRP:MergeTimeline(heroic.phase2_1, heroic.events)

    -- Intermission 1
    local intermission_start = heroic.phase2_1_start + heroic.phase2_1_duration
    local intermission1_log_start

    for _, eventInfo in ipairs(heroic.intermission1) do
        if eventInfo.event == "SPELL_CAST_START" and eventInfo.value == 1228065 then -- Rally the Shadowguard
            intermission1_log_start = eventInfo.entries[#eventInfo.entries][1]

            break
        end
    end

    LRP:AddTimeToTimeline(heroic.intermission1, -intermission1_log_start)
    LRP:AddTimeToTimeline(heroic.intermission1, intermission_start)

    -- Remove all add cast events after they die
    -- intermission_duration is the time from 4s after intermission_start, until 1s after adds die
    -- i.e. Royal Ward is applied 4s after intermission_start (Rally the Shadowguard cast start)
    -- and Royal Ward is removed 1s after the adds are dead
    local add_kill_time = intermission_start + heroic.intermission1_duration + 4 - 1

    for _, eventInfo in ipairs(heroic.intermission1) do
        for index, entry in ipairs_reverse(eventInfo.entries) do
            if (entry[1] + (entry[2] or 0)) > add_kill_time then
                eventInfo.entries[index] = nil
            end
        end
    end

    -- Add Royal Ward aura removed
    local royal_ward_applied

    for _, eventInfo in ipairs(heroic.intermission1) do
        if eventInfo.event == "SPELL_AURA_APPLIED" and eventInfo.value == 1228284 then
            royal_ward_applied = eventInfo.entries[1][1]

            break
        end
    end

    for _, eventInfo in ipairs(heroic.intermission1) do
        if eventInfo.event == "SPELL_AURA_REMOVED" and eventInfo.value == 1228284 then
            table.insert(
                eventInfo.entries,
                {royal_ward_applied + heroic.intermission1_duration}
            )
        end
    end

    LRP:MergeTimeline(heroic.intermission1, heroic.events)

    -- Phase 2 (2)
    LRP:AddTimeToTimeline(heroic.phase2_2, -heroic.log_royal_ward_applied)
    LRP:AddTimeToTimeline(heroic.phase2_2, royal_ward_applied)
    LRP:MergeTimeline(heroic.phase2_2, heroic.events)

    -- Intermission 2
    LRP:AddTimeToTimeline(heroic.intermission2, royal_ward_applied + heroic.intermission2_start_relative)

    -- Configure King's Hunger end time
    local kings_hunger_applied
    local kings_hunger_removed

    for _, eventInfo in ipairs(heroic.intermission2) do
        if eventInfo.event == "SPELL_AURA_APPLIED" and eventInfo.value == 1228265 then -- King's Hunger
            kings_hunger_applied = eventInfo.entries[1][1]
            kings_hunger_removed = kings_hunger_applied + heroic.intermission2_duration

            eventInfo.entries[1][2] = heroic.intermission2_duration

            break
        end
    end

    for _, eventInfo in ipairs(heroic.intermission2) do
        if eventInfo.event == "SPELL_AURA_REMOVED" and eventInfo.value == 1228265 then -- King's Hunger
            eventInfo.entries[1] = {kings_hunger_removed}

            break
        end
    end

    LRP:MergeTimeline(heroic.intermission2, heroic.events)

    -- Phase 3
    local log_tyranny_cast_success

    for _, eventInfo in ipairs(heroic.phase3) do
        if eventInfo.event == "SPELL_CAST_SUCCESS" and eventInfo.value == 1224822 then -- Tyranny
            log_tyranny_cast_success = eventInfo.entries[1][1]

            break
        end
    end

    LRP:AddTimeToTimeline(heroic.phase3, -log_tyranny_cast_success)
    LRP:AddTimeToTimeline(heroic.phase3, kings_hunger_removed + 1)
    LRP:MergeTimeline(heroic.phase3, heroic.events)
end

local mythic = {
    phases = {
        {
            event = "SPELL_CAST_START",
            value = 1227734, -- Coalesce Voidwing
            count = 1,
            name = "Phase 2",
            shortName = "P2",
        },
        {
            event = "SPELL_CAST_START",
            value = 1228065, -- Rally the Shadowguard
            count = 1,
            name = "Intermission 1",
            shortName = "I1",
        },
        {
            event = "SPELL_CAST_START",
            value = 1228265, -- King's Hunger
            count = 1,
            name = "Intermission 2",
            shortName = "I2",
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1224822, -- Tyranny
            count = 1,
            name = "Phase 3",
            shortName = "P3",
        },
    },

    -- All events before the first Coalesce Voidwing cast
    -- This is separated because there is a forced push in P1 at 50% boss HP
    phase1 = {
        -- Invoke the Oath
        {
            event = "SPELL_CAST_START",
            value = 1224906,
            show = false,
            entries = {
                {60 * 1 + 55.1, 2}
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1224906,
            show = false,
            entries = {
                {60 * 1 + 57.1, 2}
            }
        },

        -- Decree: Oath-Bound
		{
            event = "SPELL_CAST_SUCCESS",
            value = 1224731,
            color = {235/255, 199/255, 226/255},
            show = true,
            entries = {
                {60 * 0 +  3.1, 6}
            }
        },

        -- Subjugation Rule
        -- This spell is not actually cast: it's the "parent" ability of the tank combo in the journal
        -- The timing of these depends on the order that they're executed, so we just make each cast 3s long
        {
            value = 1224776,
            color = {235/255, 80/255, 30/255},
            show = true,
            entries = {
                {60 * 0 + 14.5, 3},
                {60 * 0 + 18.5, 3},
                {60 * 0 + 22.5, 3},
                {60 * 0 + 26.5, 3},

                {60 * 0 + 54.5, 3},
                {60 * 0 + 58.5, 3},
                {60 * 1 +  2.5, 3},
                {60 * 1 +  6.5, 3},

                {60 * 1 + 34.5, 3},
                {60 * 1 + 38.5, 3},
                {60 * 1 + 42.5, 3},
                {60 * 1 + 46.5, 3},
            }
        },

        -- Banishment
        -- Auras are applied some time after cast success, so we don't use the actual event
        {
            value = 1227549,
            color = {108/255, 21/255, 138/255},
            show = true,
            entries = {
                {60 * 0 + 31.5, 8},
                {60 * 0 + 47.9, 8},
                {60 * 1 + 11.4, 8},
                {60 * 1 + 27.8, 8},
            }
        },

        -- Behead
        -- Only show the first instance of the debuff, so there's actually 0.5s between bars
        {
            value = 1224864,
            color = {71/255, 29/255, 209/255},
            show = true,
            entries = {
                {60 * 0 + 34.5, 3},
                {60 * 0 + 38.0, 3},

                {60 * 1 + 14.5, 3},
                {60 * 1 + 18.0, 3},
            }
        },

        -- Besiege
        -- It takes around 23 seconds from the first breath starting, to the last breath finishing
        -- Looks like breaths start ~2 seconds after Command: Besiege cast success
        {
            value = 1227470,
            color = {74/255, 135/255, 232/255},
            show = true,
            entries = {
                {60 * 0 + 13.0, 23},
                {60 * 0 + 52.0, 23},
                {60 * 1 + 32.0, 23},
            }
        },

        -- Vengeful Oath
        {
            value = 1238980,
            color = {230/255, 220/255, 195/255},
            show = true,
            entries = {
                {60 * 0 + 45.5, 3.0},
                {60 * 1 + 25.5, 4.2},
                {60 * 1 + 50.0, 5.4},
            }
        }
    },

    -- All events before Rally the Shadowguard
    phase2_1_start = 119.5, -- Coalesce Voidwing cast start
    phase2_1_duration = 38.4, -- Time between Coalesce Voidwing cast start, and Rally the Shadowguard cast start
    phase2_1 = {
        -- Coalesce Voidwing
        {
            event = "SPELL_CAST_START",
            value = 1227734,
            color = {240/255, 225/255, 91/255},
            show = true,
            entries = {
                {60 * 1 + 59.5, 6.2},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1227734,
            show = false,
            entries = {
                {60 * 2 +  5.7},
            }
        },

        -- Netherbreaker
        {
            event = "SPELL_CAST_START",
            value = 1228115,
            color = {235/255, 30/255, 136/255},
            show = true,
            entries = {
                {60 * 2 +  8.0, 4.5},
            }
        },

        -- Dimension Breath
        -- Beams (channels) happen 2, 8, 14 seconds after 1228163 cast start
        -- They each last 4 seconds
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228163,
            color = {150/255, 100/255, 232/255},
            show = true,
            entries = {
                {60 * 2 + 22.0, 4},
                {60 * 2 + 28.0, 4},
                {60 * 2 + 34.0, 4},
            }
        },

        -- Cosmic Maw
        {
            event = "SPELL_CAST_START",
            value = 1234529,
            color = {209/255, 170/255, 128/255},
            show = true,
            entries = {
                {60 * 2 + 15.0, 1.25},
            }
        },
    },

    -- All events during Seal the Forge
    -- This assumes the full intermission is played (i.e. you push at the very end)
    intermission1_duration = 59, -- Royal Ward duration (Self-Destruct finishes casting 60s after this). Titans die 1s before this ends.
    intermission1 = {
        -- Rally the Shadowguard
        {
            event = "SPELL_CAST_START",
            value = 1228065,
            show = false,
            entries = {
                {60 * 2 + 38.0},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228065,
            show = false,
            entries = {
                {60 * 2 + 42.0},
            }
        },

        -- Seal the Forge
        {
            event = "SPELL_CAST_START",
            value = 1232327,
            show = false,
            entries = {
                {60 * 2 + 43.0, 1},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1232327,
            show = false,
            entries = {
                {60 * 2 + 44.0},
            }
        },

        -- Royal Ward
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228284,
            show = false,
            entries = {
                {60 * 2 + 42.0},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1228284,
            show = false,
            entries = {} -- Added dynamically
        },

        -- Nexus Beams
        -- Spell cast success
        {
            value = 1228075,
            color = {80/255, 237/255, 242/255},
            show = true,
            entries = {
                {60 * 3 + 10.2, 7},
                {60 * 3 + 30.8, 7},
            }
        },

        -- Dread Mortar
        -- Spell cast success
        {
            value = 1232399,
            color = {195/255, 187/255, 237/255},
            show = true,
            entries = {
                {60 * 3 +  5.3, 4.5},
                {60 * 3 + 29.6, 4.5},
            }
        },

        -- Twilight Massacre
        {
            value = 1237108,
            color = {240/255, 29/255, 71/255},
            show = true,
            entries = {
                {60 * 2 + 57.0, 5},
                {60 * 3 + 22.6, 5},
            }
        },

        -- Reap
        -- Spell cast start
        {
            value = 1228053,
            color = {227/255, 141/255, 98/255},
            show = true,
            entries = {
                {60 * 2 + 53.5, 1},
                {60 * 3 + 6.5, 1},
                {60 * 3 + 18.5, 1},
                {60 * 3 + 31.0, 1},
            }
        },
    },

    -- All events from (excluding) Royal Ward dropping, to (excluding) King's Hunter cast start
    log_royal_ward_applied = 60 * 2 + 42.0, -- First Royal Ward application in the log
    phase2_2 = {
        -- Behead
        -- Only the last set is targeted on players
        -- These happen relative to King's Hunger cast success: every 3s, and have a 2.5 duration
        {
            value = 1224864,
            color = {255/255, 255/255, 255/255},
            show = true,
            entries = {
                {60 * 4 + 25.0, 2.5},
                {60 * 4 + 28.0, 2.5},
                {60 * 4 + 31.0, 2.5},
                {60 * 4 + 34.0, 2.5},
                {60 * 4 + 37.0, 2.5},
                {60 * 4 + 40.0, 2.5},
                {60 * 4 + 43.0, 2.5},
                {60 * 4 + 46.0, 2.5},
                {60 * 4 + 49.0, 2.5},
                {60 * 4 + 52.0, 2.5},
            }
        },

        -- Netherbreaker
        {
            event = "SPELL_CAST_START",
            value = 1228115,
            color = {235/255, 30/255, 136/255},
            show = true,
            entries = {
                {60 * 3 + 48.0, 4.5},
            }
        },

        -- Dimension Breath
        -- Beams (channels) happen 2, 8, 14 seconds after 1228163 cast start
        -- They each last 4 seconds
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228163,
            color = {150/255, 100/255, 232/255},
            show = true,
            entries = {
                {60 * 4 +  2.0, 4},
                {60 * 4 +  8.0, 4},
                {60 * 4 + 14.0, 4},
            }
        },

        -- Cosmic Maw
        {
            event = "SPELL_CAST_START",
            value = 1234529,
            color = {209/255, 170/255, 128/255},
            show = true,
            entries = {
                {60 * 3 + 55.0, 1.25},
            }
        },
    },

    -- All events from (including) King's Hunger cast start, to (excluding) Tyranny cast success
    intermission2_duration = 30, -- King's Hunger buff duration (max 30)
    intermission2_start_relative = 97.6, -- Time between first Royal Ward application, and King's Hunger cast start
    intermission2 = {
        -- King's Hunger
        {
            event = "SPELL_CAST_START",
            value = 1228265,
            show = false,
            entries = {
                {0, 6},
            }
        },
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1228265,
            show = false,
            entries = {
                {6},
            }
        },
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228265,
            color = {40/255, 233/255, 81/255},
            show = true,
            entries = {
                {6},
            }
        },
        {
            event = "SPELL_AURA_REMOVED",
            value = 1228265,
            show = false,
            entries = {}
        },

        -- Royal Ward
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228284,
            show = false,
            entries = {
                {0},
            }
        },
    },

    -- All events from (including) Tyranny cast success
    -- Tyranny cast success happens 1 second after King's Hunger buff is removed
    phase3 = {
        -- Tyranny
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1224822,
            show = false,
            entries = {
                {60 * 4 + 32.6},
            }
        },

        -- Galactic Smash
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1226648,
            color = {31/255, 79/255, 237/255},
            show = true,
            entries = {
                {60 * 4 + 36.6, 12},
                {60 * 5 + 31.6, 12},
                {60 * 6 + 26.6, 12},
            }
        },

        -- Starkiller Swing
        {
            event = "SPELL_CAST_START",
            value = 1226024,
            color = {206/255, 225/255, 242/255},
            show = true,
            entries = {
                {60 * 5 +  8.4, 6},
                {60 * 5 + 23.4, 6},

                {60 * 6 +  3.4, 6},
                {60 * 6 + 18.4, 6},

                {60 * 6 + 58.4, 6},
                {60 * 7 + 13.4, 6},
            }
        },

        -- World in Twilight (enrage)
        {
            event = "SPELL_AURA_APPLIED",
            value = 1249234,
            color = {242/255, 15/255, 52/255},
            show = true,
            entries = {
                {60 * 7 + 24.1, 20},
            }
        },
    },

    events = {}
}

do
    -- Phase 1
    LRP:MergeTimeline(mythic.phase1, mythic.events)

    -- Phase 2 (1)
    local phase2_1_log_start

    for _, eventInfo in ipairs(mythic.phase2_1) do
        if eventInfo.event == "SPELL_CAST_START" and eventInfo.value == 1227734 then -- Coalesce Voidwing
            phase2_1_log_start = eventInfo.entries[#eventInfo.entries][1]

            break
        end
    end

    LRP:AddTimeToTimeline(mythic.phase2_1, -phase2_1_log_start)
    LRP:AddTimeToTimeline(mythic.phase2_1, mythic.phase2_1_start)
    LRP:MergeTimeline(mythic.phase2_1, mythic.events)

    -- Intermission 1
    local intermission_start = mythic.phase2_1_start + mythic.phase2_1_duration
    local intermission1_log_start

    for _, eventInfo in ipairs(mythic.intermission1) do
        if eventInfo.event == "SPELL_CAST_START" and eventInfo.value == 1228065 then -- Rally the Shadowguard
            intermission1_log_start = eventInfo.entries[#eventInfo.entries][1]

            break
        end
    end

    LRP:AddTimeToTimeline(mythic.intermission1, -intermission1_log_start)
    LRP:AddTimeToTimeline(mythic.intermission1, intermission_start)

    -- Remove all add cast events after they die
    -- intermission_duration is the time from 4s after intermission_start, until 1s after adds die
    -- i.e. Royal Ward is applied 4s after intermission_start (Rally the Shadowguard cast start)
    -- and Royal Ward is removed 1s after the adds are dead
    local add_kill_time = intermission_start + mythic.intermission1_duration + 4 - 1

    for _, eventInfo in ipairs(mythic.intermission1) do
        for index, entry in ipairs_reverse(eventInfo.entries) do
            if (entry[1] + (entry[2] or 0)) > add_kill_time then
                eventInfo.entries[index] = nil
            end
        end
    end

    -- Add Royal Ward aura removed
    local royal_ward_applied

    for _, eventInfo in ipairs(mythic.intermission1) do
        if eventInfo.event == "SPELL_AURA_APPLIED" and eventInfo.value == 1228284 then
            royal_ward_applied = eventInfo.entries[1][1]

            break
        end
    end

    for _, eventInfo in ipairs(mythic.intermission1) do
        if eventInfo.event == "SPELL_AURA_REMOVED" and eventInfo.value == 1228284 then
            table.insert(
                eventInfo.entries,
                {royal_ward_applied + mythic.intermission1_duration}
            )
        end
    end

    LRP:MergeTimeline(mythic.intermission1, mythic.events)

    -- Phase 2 (2)
    LRP:AddTimeToTimeline(mythic.phase2_2, -mythic.log_royal_ward_applied)
    LRP:AddTimeToTimeline(mythic.phase2_2, royal_ward_applied)
    LRP:MergeTimeline(mythic.phase2_2, mythic.events)

    -- Intermission 2
    LRP:AddTimeToTimeline(mythic.intermission2, royal_ward_applied + mythic.intermission2_start_relative)

    -- Configure King's Hunger end time
    local kings_hunger_applied
    local kings_hunger_removed

    for _, eventInfo in ipairs(mythic.intermission2) do
        if eventInfo.event == "SPELL_AURA_APPLIED" and eventInfo.value == 1228265 then -- King's Hunger
            kings_hunger_applied = eventInfo.entries[1][1]
            kings_hunger_removed = kings_hunger_applied + mythic.intermission2_duration

            eventInfo.entries[1][2] = mythic.intermission2_duration

            break
        end
    end

    for _, eventInfo in ipairs(mythic.intermission2) do
        if eventInfo.event == "SPELL_AURA_REMOVED" and eventInfo.value == 1228265 then -- King's Hunger
            eventInfo.entries[1] = {kings_hunger_removed}

            break
        end
    end

    LRP:MergeTimeline(mythic.intermission2, mythic.events)

    -- Phase 3
    local log_tyranny_cast_success

    for _, eventInfo in ipairs(mythic.phase3) do
        if eventInfo.event == "SPELL_CAST_SUCCESS" and eventInfo.value == 1224822 then -- Tyranny
            log_tyranny_cast_success = eventInfo.entries[1][1]

            break
        end
    end

    LRP:AddTimeToTimeline(mythic.phase3, -log_tyranny_cast_success)
    LRP:AddTimeToTimeline(mythic.phase3, kings_hunger_removed + 1)
    LRP:MergeTimeline(mythic.phase3, mythic.events)
end

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic