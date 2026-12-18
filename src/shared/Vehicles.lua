local Vehicles = {}

Vehicles.Items = {
    UFO = {
        Name = "UFO",
        Description = "A balanced saucer with a glass dome",
        UnlockCost = 0,
        UpgradeCost = 60,
        Speed = 42,
        Boost = 62,
        Agility = 1.1,
        Color = { R = 90, G = 220, B = 255 },
    },
    Spaceship = {
        Name = "Spaceship",
        Description = "A fast attack-style cruiser",
        UnlockCost = 150,
        UpgradeCost = 100,
        Speed = 58,
        Boost = 82,
        Agility = 0.9,
        Color = { R = 255, G = 120, B = 90 },
    },
    Comet = {
        Name = "Comet Board",
        Description = "An agile board with a blazing trail",
        UnlockCost = 300,
        UpgradeCost = 140,
        Speed = 68,
        Boost = 96,
        Agility = 1.35,
        Color = { R = 255, G = 190, B = 70 },
    },
    Manta = {
        Name = "Nebula Manta",
        Description = "A graceful long-range star glider",
        UnlockCost = 500,
        UpgradeCost = 180,
        Speed = 76,
        Boost = 110,
        Agility = 1.2,
        Color = { R = 190, G = 100, B = 255 },
    },
}

Vehicles.Order = { "UFO", "Spaceship", "Comet", "Manta" }
Vehicles.MaxUpgradeLevel = 3

function Vehicles.getItem(vehicleId)
    return Vehicles.Items[vehicleId]
end

function Vehicles.getStats(vehicleId, upgradeLevel)
    local item = Vehicles.getItem(vehicleId)
    if not item then
        return nil
    end
    local numericLevel = tonumber(upgradeLevel) or 0
    if numericLevel ~= numericLevel or numericLevel == math.huge or numericLevel == -math.huge then
        numericLevel = 0
    end
    local level = math.floor(math.max(0, math.min(Vehicles.MaxUpgradeLevel, numericLevel)))
    local multiplier = 1 + level * 0.15
    return {
        Speed = item.Speed * multiplier,
        Boost = item.Boost * multiplier,
        Agility = item.Agility * (1 + level * 0.08),
        Level = level,
    }
end

function Vehicles.getUpgradeCost(vehicleId, currentLevel)
    local item = Vehicles.getItem(vehicleId)
    if not item or currentLevel >= Vehicles.MaxUpgradeLevel then
        return nil
    end
    return item.UpgradeCost * (currentLevel + 1)
end

return Vehicles
