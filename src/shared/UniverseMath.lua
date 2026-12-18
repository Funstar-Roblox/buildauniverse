local UniverseMath = {}

local function isFinite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function addSynergy(stats, id, name, bonus)
    table.insert(stats.Synergies, { Id = id, Name = name, Bonus = bonus })
    stats.Score = stats.Score + bonus
end

function UniverseMath.normalizeRotation(rotation)
    local numeric = tonumber(rotation) or 0
    if not isFinite(numeric) then
        return 0
    end
    return (math.floor(numeric / 90 + 0.5) % 4) * 90
end

function UniverseMath.snapPosition(center, position, gridSize)
    return {
        X = center.X + math.floor((position.X - center.X) / gridSize + 0.5) * gridSize,
        Y = position.Y,
        Z = center.Z + math.floor((position.Z - center.Z) / gridSize + 0.5) * gridSize,
    }
end

function UniverseMath.isPositionValid(center, topY, plotSize, position, itemSize, maxHeight)
    if not isFinite(position.X) or not isFinite(position.Y) or not isFinite(position.Z) then
        return false
    end

    local halfX = math.max(0, plotSize.X / 2 - itemSize.X / 2)
    local halfZ = math.max(0, plotSize.Z / 2 - itemSize.Z / 2)
    local relativeX = math.abs(position.X - center.X)
    local relativeZ = math.abs(position.Z - center.Z)
    local bottom = position.Y - itemSize.Y / 2
    local top = position.Y + itemSize.Y / 2

    return relativeX <= halfX and relativeZ <= halfZ and bottom >= topY - 0.25 and top <= topY + maxHeight
end

function UniverseMath.getStats(blocks, catalog)
    local stats = { Energy = 0, Wonder = 0, Score = 0, Count = 0, Synergies = {} }
    local counts = {}

    for _, block in ipairs(blocks) do
        local item = catalog.getItem(block.Item)
        if item then
            counts[block.Item] = (counts[block.Item] or 0) + 1
            stats.Count = stats.Count + 1
            stats.Energy = stats.Energy + item.Energy
            stats.Wonder = stats.Wonder + item.Wonder
        end
    end

    stats.Score = stats.Wonder + math.floor(stats.Energy / 10)

    if counts.StarCore and counts.Planet then
        addSynergy(stats, "StarSystem", "Star System", 25)
    end
    if counts.Planet and counts.Moon then
        addSynergy(stats, "Moonlight", "Moonlight", 15)
    end
    if (counts.Nebula or 0) >= 3 then
        addSynergy(stats, "NebulaBloom", "Nebula Bloom", 40)
    end
    if (counts.Crystal or 0) >= 4 then
        addSynergy(stats, "CrystalChorus", "Crystal Chorus", 30)
    end
    if counts.Planet and counts.OrbitRing then
        addSynergy(stats, "OrbitalDance", "Orbital Dance", 20)
    end
    if counts.Portal and counts.BlackHole then
        addSynergy(stats, "RiftGate", "Rift Gate", 50)
    end

    return stats
end

return UniverseMath
