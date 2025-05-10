local _, LRP = ...

local instanceType = 2
local instance = 7
local encounter = 3

local phases = {}

local events = {
    -- Hidden Flame Cannon
    {
        event = "SPELL_CAST_SUCCESS",
        value = 285440,
        color = {245/255, 81/255, 27/255},
        show = true,
        entries = {
        }
    },

    -- Self-Trimming Hedge
    {
        event = "SPELL_CAST_SUCCESS",
        value = 294954,
        color = {181/255, 161/255, 138/255},
        show = true,
        entries = {
        }
    },

    -- Dicom-BOMB-ulator
    {
        event = "SPELL_CAST_START",
        value = 285454,
        color = {105/255, 184/255, 240/255},
        show = true,
        entries = {
        }
    },
}

local fightTime = 60 * 5

-- Add Hidden Flame Cannon
local startTime = 14
local interval = 47.885
local count = 0

while true do
    local entryTime = startTime + count * interval

    if entryTime > fightTime then break end

    table.insert(
        events[1].entries,
        {entryTime, 10}
    )

    count = count + 1
end

-- Add Self-Trimming Hedge
startTime = 4
interval = 26.33
count = 0

while true do
    local entryTime = startTime + count * interval

    if entryTime > fightTime then break end

    table.insert(
        events[2].entries,
        {entryTime, 2}
    )

    count = count + 1
end

-- Add Dicom-BOMB-ulator
startTime = 8.3
interval = 22.02
count = 0

while true do
    local entryTime = startTime + count * interval

    if entryTime > fightTime then break end

    table.insert(
        events[3].entries,
        {entryTime, 3}
    )

    count = count + 1
end

if LRP.gs.season == 14 then
    LRP.timelineData[instanceType][instance].encounters[encounter][2].events = events
    LRP.timelineData[instanceType][instance].encounters[encounter][2].phases = phases
end