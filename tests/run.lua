local Catalog = require("../src/shared/Catalog")
local Progression = require("../src/shared/Progression")
local UniverseMath = require("../src/shared/UniverseMath")
local Vehicles = require("../src/shared/Vehicles")

local count = 0

local function equal(actual, expected, label)
    count = count + 1
    if actual ~= expected then
        error(label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
    end
end

local function close(actual, expected, label)
    count = count + 1
    if math.abs(actual - expected) > 0.0001 then
        error(label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
    end
end

local ufo = Vehicles.getItem("UFO")
equal(ufo.UnlockCost, 0, "UFO is free")
equal(Vehicles.getItem("Missing"), nil, "unknown vehicle")
close(Vehicles.getStats("UFO", 0).Speed, ufo.Speed, "base speed")
close(Vehicles.getStats("UFO", 3).Speed, ufo.Speed * 1.45, "max upgrade speed")
close(Vehicles.getStats("UFO", math.huge).Speed, ufo.Speed, "non-finite upgrade level")
equal(Vehicles.getUpgradeCost("UFO", 0), 60, "first upgrade cost")
equal(Vehicles.getUpgradeCost("UFO", 1), 120, "second upgrade cost")
equal(Vehicles.getUpgradeCost("UFO", 3), nil, "max upgrade cost")

equal(UniverseMath.normalizeRotation(450), 90, "rotation normalization")
equal(UniverseMath.normalizeRotation(-90), 270, "negative rotation")
local snapped = UniverseMath.snapPosition({ X = 0, Y = 0, Z = 0 }, { X = 5.2, Y = 8, Z = -5.2 }, 4)
equal(snapped.X, 4, "snap x")
equal(snapped.Y, 8, "snap preserves y")
equal(snapped.Z, -4, "snap z")
local valid = UniverseMath.isPositionValid(
    { X = 0, Y = 0, Z = 0 },
    2,
    { X = 56, Y = 2, Z = 56 },
    { X = 0, Y = 4, Z = 0 },
    { X = 4, Y = 4, Z = 4 },
    48
)
equal(valid, true, "valid build position")
local invalid = UniverseMath.isPositionValid(
    { X = 0, Y = 0, Z = 0 },
    2,
    { X = 56, Y = 2, Z = 56 },
    { X = 100, Y = 4, Z = 0 },
    { X = 4, Y = 4, Z = 4 },
    48
)
equal(invalid, false, "out of bounds build position")

local stats = UniverseMath.getStats({
    { Item = "StarCore" },
    { Item = "Planet" },
    { Item = "Moon" },
    { Item = "Nebula" },
    { Item = "Nebula" },
    { Item = "Nebula" },
}, Catalog)
equal(stats.Count, 6, "stat count")
local synergies = {}
for _, synergy in ipairs(stats.Synergies) do
    synergies[synergy.Id] = true
end
equal(synergies.StarSystem, true, "star system synergy")
equal(synergies.Moonlight, true, "moonlight synergy")
equal(synergies.NebulaBloom, true, "nebula synergy")

local profile =
    { TotalBlocksPlaced = 20, Ignitions = 1, Flights = 1, UpgradesPerformed = 1, Discoveries = { StarSystem = true } }
for _, quest in ipairs(Progression.Quests) do
    if quest.Id == "FirstFlight" then
        equal(Progression.getProgress(profile, quest), 1, "flight quest")
    elseif quest.Id == "AceEngineer" then
        equal(Progression.getProgress(profile, quest), 1, "upgrade quest")
    elseif quest.Id == "WorldShaper" then
        equal(Progression.getProgress(profile, quest), 20, "building quest")
    end
end

print("PASS: " .. tostring(count) .. " progression and universe math checks")
