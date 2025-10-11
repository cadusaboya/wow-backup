local _, LRP = ...

local instanceType = 1
local instance = 3
local encounter = 2

local heroic = {
    phases = {},

    phase1_rotation_start = 0.5, -- Time of the first event in the phase1_rotation table
    phase1_rotation_duration = 85,
    phase1_rotation = {
        -- Overinfusion Burst
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1226395,
            show = true,
            color = {247/255, 40/255, 78/255},
            entries = {
                {60 * 1 + 16.0, 8},
            }
        },
        
        -- Lair Weaving
        -- Only the first cast per pair
        -- Time between first wall showing up, and first wall hitting boss
        {
            event = "SPELL_CAST_START",
            value = 1237272,
            show = true,
            color = {200/255, 230/255, 226/255},
            entries = {
                {60 * 0 +  5.5, 30},
                {60 * 0 + 49.0, 30},
            }
        },

        -- Infusion Tether
        {
            value = 1226311,
            show = true,
            color = {240/255, 159/255, 72/255},
            entries = {
                {60 * 0 + 22.0, 5},
                {60 * 1 +  6.0, 5},
            }
        },

        -- Piercing Strand
        {
            event = "SPELL_CAST_START",
            value = 1227263,
            show = true,
            color = {95/255, 103/255, 245/255},
            entries = {
                {60 * 0 +  9.5, 3},
                {60 * 0 + 16.5, 3},
                
                {60 * 0 + 56.0, 3},
                {60 * 1 +  1.0, 3},
            }
        },
    },

    -- Time at which Unbound Rage is applied
    -- Looks like phase 1 actually ends 6 seconds prior to this
    phase2_start = 250,
    phase2_rotation_count = 10, -- Number of rotations
    phase2_rotation_duration = 20, -- Time between Writhing Waves
    phase2_rotation = {
        -- Writhing Wave
        {
            event = "SPELL_CAST_START",
            value = 1227226,
            show = true,
            color = {100/255, 237/255, 182/255},
            entries = {
                {60 * 0 +  0.0, 4},
            }
        },

        -- Arcane Outrage
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1227782,
            show = true,
            color = {169/255, 64/255, 230/255},
            entries = {
                {60 * 0 +  9.0, 4},
            }
        },
    },

    events = {}
}

do
    LRP:AddTimeToTimeline(heroic.phase1_rotation, -heroic.phase1_rotation_start)

    local phase1_end = heroic.phase2_start - 6
    local phase1_rotationCount = math.ceil((phase1_end - heroic.phase1_rotation_start) / heroic.phase1_rotation_duration)

    -- Add phase 1 abilities
    for rotationNumber = 1, phase1_rotationCount do
        local events = CopyTable(heroic.phase1_rotation)
        local startTime = heroic.phase1_rotation_start + (rotationNumber - 1) * heroic.phase1_rotation_duration
        
        LRP:AddTimeToTimeline(events, startTime)
        LRP:MergeTimeline(events, heroic.events)
    end

    -- Remove phase 1 abilities that happen after the cutoff
    for _, eventInfo in ipairs(heroic.events) do
        for index, entry in ipairs_reverse(eventInfo.entries) do
            local startTime = entry[1]
            local endTime = startTime + (entry[2] or 0)

            if startTime > phase1_end then
                eventInfo.entries[index] = nil
            elseif endTime > phase1_end then
                entry[2] = phase1_end - startTime
            end
        end
    end

    -- Add phase change
    table.insert(
        heroic.events,
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228070,
            show = false,
            entries = {
                {heroic.phase2_start},
            }
        }
    )

    table.insert(
        heroic.phases,
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228070, -- Unbound Rage
            count = 1,
            name = "Phase 2",
            shortName = "P2",
        }
    )

    -- Add phase 2 events
    for rotationNumber = 1, heroic.phase2_rotation_count do
        local events = CopyTable(heroic.phase2_rotation)

        -- 10.2 is the time between Unbound Rage applying and the first Writhing Wave cast start
        local startTime = heroic.phase2_start + (rotationNumber - 1) * heroic.phase2_rotation_duration + 10.2

        LRP:AddTimeToTimeline(events, startTime)
        LRP:MergeTimeline(events, heroic.events)
    end
end

local mythic = {
    phases = {},

    phase1_rotation_start = 0.5, -- Time of the first event in the phase1_rotation table
    phase1_rotation_duration = 85,
    phase1_rotation = {
        -- Overinfusion Burst
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1226395,
            show = true,
            color = {247/255, 40/255, 78/255},
            entries = {
                {60 * 1 + 16.0, 8},
            }
        },

        -- Infusion Pylons
        -- Time from first Hyper Infusion application to the last
        {
            value = 1250103,
            show = true,
            color = {240/255, 62/255, 186/255},
            entries = {
                {60 * 0 + 13.0, 16},
                {60 * 0 + 48.0, 16},
            }
        },
        
        -- Lair Weaving
        -- Only the first cast per pair
        -- Time between first wall showing up, and first wall hitting boss
        {
            event = "SPELL_CAST_SUCCESS",
            value = 1237272,
            show = true,
            color = {200/255, 230/255, 226/255},
            entries = {
                {60 * 0 +  5.5, 30},
                {60 * 0 + 49.0, 30},
            }
        },

        -- Infusion Tether
        {
            value = 1226311,
            show = true,
            color = {240/255, 159/255, 72/255},
            entries = {
                {60 * 0 + 22.0, 10},
                {60 * 1 +  6.0, 10},
            }
        },

        -- Piercing Strand
        {
            event = "SPELL_CAST_START",
            value = 1227263,
            show = true,
            color = {95/255, 103/255, 245/255},
            entries = {
                {60 * 0 + 12.5, 3},
                {60 * 0 + 16.5, 3},
                {60 * 0 + 56.0, 3},
                {60 * 1 +  1.0, 3},
            }
        },
    },

    -- Time at which Unbound Rage is applied
    -- Looks like phase 1 actually ends 6 seconds prior to this
    phase2_start = 335,
    phase2_rotation_count = 10, -- Number of rotations
    phase2_rotation_duration = 20, -- Time between Writhing Waves
    phase2_rotation = {
        -- Writhing Wave
        {
            event = "SPELL_CAST_START",
            value = 1227226,
            show = true,
            color = {100/255, 237/255, 182/255},
            entries = {
                {60 * 0 +  0.0, 4},
            }
        },

        -- Arcane Outrage
        {
            event = "SPELL_CAST_START",
            value = 1227782,
            show = true,
            color = {169/255, 64/255, 230/255},
            entries = {
                {60 * 0 +  9.0, 4},
            }
        },
    },

    events = {}
}

do
    LRP:AddTimeToTimeline(mythic.phase1_rotation, -mythic.phase1_rotation_start)

    local phase1_end = mythic.phase2_start - 6
    local phase1_rotationCount = math.ceil((phase1_end - mythic.phase1_rotation_start) / mythic.phase1_rotation_duration)

    -- Add phase 1 abilities
    for rotationNumber = 1, phase1_rotationCount do
        local events = CopyTable(mythic.phase1_rotation)
        local startTime = mythic.phase1_rotation_start + (rotationNumber - 1) * mythic.phase1_rotation_duration
        
        LRP:AddTimeToTimeline(events, startTime)
        LRP:MergeTimeline(events, mythic.events)
    end

    -- Remove phase 1 abilities that happen after the cutoff
    for _, eventInfo in ipairs(mythic.events) do
        for index, entry in ipairs_reverse(eventInfo.entries) do
            local startTime = entry[1]
            local endTime = startTime + (entry[2] or 0)

            if startTime > phase1_end then
                eventInfo.entries[index] = nil
            elseif endTime > phase1_end then
                entry[2] = phase1_end - startTime
            end
        end
    end

    -- Add phase change
    table.insert(
        mythic.events,
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228070,
            show = false,
            entries = {
                {mythic.phase2_start},
            }
        }
    )

    table.insert(
        mythic.phases,
        {
            event = "SPELL_AURA_APPLIED",
            value = 1228070, -- Unbound Rage
            count = 1,
            name = "Phase 2",
            shortName = "P2",
        }
    )

    -- Add phase 2 events
    for rotationNumber = 1, mythic.phase2_rotation_count do
        local events = CopyTable(mythic.phase2_rotation)

        -- 10.2 is the time between Unbound Rage applying and the first Writhing Wave cast start
        local startTime = mythic.phase2_start + (rotationNumber - 1) * mythic.phase2_rotation_duration + 10.2

        LRP:AddTimeToTimeline(events, startTime)
        LRP:MergeTimeline(events, mythic.events)
    end
end

LRP.timelineData[instanceType][instance].encounters[encounter][1] = heroic
LRP.timelineData[instanceType][instance].encounters[encounter][2] = mythic