local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MaterialLibrary = require(ReplicatedStorage:WaitForChild("MaterialLibrary"))
local Vehicles = require(ReplicatedStorage:WaitForChild("Vehicles"))

local VehicleFactory = {}

local function rgb(color)
    return Color3.fromRGB(color.R, color.G, color.B)
end

local function createPart(parent, name, size, cframe, color, material, shape, variant)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Shape = shape or Enum.PartType.Block
    part.Anchored = false
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.Massless = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    MaterialLibrary.apply(part, variant, material or Enum.Material.SmoothPlastic)
    part.Parent = parent
    return part
end

local function createGlow(parent, color, brightness, range)
    local light = Instance.new("PointLight")
    light.Name = "EngineGlow"
    light.Color = color
    light.Brightness = brightness
    light.Range = range
    light.Parent = parent
    return light
end

local function createTrail(parent, color, rate, direction)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "StarTrail"
    emitter.Color = ColorSequence.new(color)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(0.35, 0.8),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = NumberRange.new(0.35, 0.9)
    emitter.Rate = rate
    emitter.Speed = NumberRange.new(2, 5)
    emitter.SpreadAngle = Vector2.new(12, 12)
    emitter.EmissionDirection = direction or Enum.NormalId.Back
    emitter.Acceleration = Vector3.new(0, 1, 3)
    emitter.LightEmission = 0.8
    emitter.LightInfluence = 0.25
    emitter.Parent = parent
    return emitter
end

local function createRing(model, origin, radius, count, color, accent)
    for index = 0, count - 1 do
        local angle = (index / count) * math.pi * 2
        local segment = createPart(
            model,
            "HaloSegment",
            Vector3.new(0.35, 0.35, (math.pi * 2 * radius) / count * 1.2),
            origin * CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius) * CFrame.Angles(0, -angle, 0),
            index % 2 == 0 and color or accent,
            Enum.Material.Neon
        )
        segment.CanQuery = false
    end
end

local function createUFO(model, origin, item, level)
    local color = rgb(item.Color)
    local accent = Color3.fromRGB(190, 110, 255)
    local primary = createPart(
        model,
        "SaucerCore",
        Vector3.new(11, 1.4, 11),
        origin,
        Color3.fromRGB(75, 85, 125),
        Enum.Material.Metal,
        Enum.PartType.Cylinder,
        "StarMetal"
    )
    createRing(model, origin + Vector3.new(0, 0.25, 0), 5.7, 20, color, accent)
    local dome = createPart(
        model,
        "GlassDome",
        Vector3.new(5.5, 3.8, 5.5),
        origin + Vector3.new(0, 1.8, 0),
        color,
        Enum.Material.Glass,
        Enum.PartType.Ball
    )
    dome.Transparency = 0.3
    local core = createPart(
        model,
        "StarshipCore",
        Vector3.new(2.4, 2.4, 2.4),
        origin + Vector3.new(0, 1.2, 0),
        color,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    createGlow(core, color, 2.5 + level * 0.5, 22)
    createTrail(core, color, 8 + level * 4, Enum.NormalId.Bottom)
    for _, xOffset in ipairs({ -3.8, 3.8 }) do
        local light = createPart(
            model,
            "LandingLight",
            Vector3.new(1, 0.35, 1),
            origin + Vector3.new(xOffset, -0.9, 0),
            accent,
            Enum.Material.Neon,
            Enum.PartType.Ball
        )
        createGlow(light, accent, 1.5, 10)
    end
    return primary
end

local function createSpaceship(model, origin, item, level)
    local color = rgb(item.Color)
    local accent = Color3.fromRGB(100, 220, 255)
    local primary = createPart(
        model,
        "CruiserBody",
        Vector3.new(4, 2.2, 10),
        origin,
        Color3.fromRGB(120, 135, 165),
        Enum.Material.Metal,
        Enum.PartType.Block,
        "StarMetal"
    )
    local nose = createPart(
        model,
        "Nose",
        Vector3.new(3.2, 1.7, 4),
        origin + Vector3.new(0, 0, -5.5),
        color,
        Enum.Material.Neon,
        Enum.PartType.Wedge
    )
    nose.Transparency = 0.15
    local cockpit = createPart(
        model,
        "Cockpit",
        Vector3.new(2.8, 2.2, 3.8),
        origin + Vector3.new(0, 1.5, -1.8),
        accent,
        Enum.Material.Glass,
        Enum.PartType.Ball
    )
    cockpit.Transparency = 0.25
    for _, side in ipairs({ -1, 1 }) do
        local wing = createPart(
            model,
            "Wing",
            Vector3.new(6, 0.45, 4.5),
            origin * CFrame.new(side * 4.2, -0.2, 1.2) * CFrame.Angles(0, side * 0.18, side * 0.12),
            Color3.fromRGB(75, 85, 125),
            Enum.Material.Metal
        )
        wing.CanQuery = false
        local strip = createPart(
            model,
            "WingLight",
            Vector3.new(5.5, 0.18, 0.35),
            origin + Vector3.new(side * 4.2, 0.15, -0.7),
            color,
            Enum.Material.Neon
        )
        strip.CanQuery = false
        local engine = createPart(
            model,
            "Engine",
            Vector3.new(1.5, 1.5, 3),
            origin * CFrame.new(side * 2.2, -0.3, 5.2) * CFrame.Angles(math.rad(90), 0, 0),
            accent,
            Enum.Material.Neon,
            Enum.PartType.Cylinder
        )
        createGlow(engine, accent, 2 + level * 0.6, 18)
        createTrail(engine, color, 18 + level * 8)
    end
    createGlow(primary, color, 1.2 + level * 0.3, 16)
    return primary
end

local function createComet(model, origin, item, level)
    local color = rgb(item.Color)
    local accent = Color3.fromRGB(255, 100, 180)
    local primary = createPart(
        model,
        "CometDeck",
        Vector3.new(3.8, 0.55, 8),
        origin + Vector3.new(0, -1.4, 0),
        Color3.fromRGB(65, 55, 100),
        Enum.Material.Metal,
        Enum.PartType.Block,
        "StarMetal"
    )
    for _, side in ipairs({ -1, 1 }) do
        local rail = createPart(
            model,
            "CometRail",
            Vector3.new(0.25, 0.25, 7),
            origin + Vector3.new(side * 2, -1.05, 0),
            color,
            Enum.Material.Neon
        )
        rail.CanQuery = false
        local crystal = createPart(
            model,
            "CometCrystal",
            Vector3.new(1.2, 2.8, 1.2),
            origin * CFrame.new(side * 2.8, 0.2, 2.5) * CFrame.Angles(0, 0, side * 0.35),
            accent,
            Enum.Material.Neon,
            Enum.PartType.Block
        )
        createGlow(crystal, accent, 1.8 + level * 0.4, 14)
        createTrail(crystal, color, 10 + level * 5)
    end
    local core = createPart(
        model,
        "CometHeart",
        Vector3.new(2.2, 2.2, 2.2),
        origin + Vector3.new(0, 0.3, -2.8),
        color,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    createGlow(core, color, 2.5 + level * 0.5, 20)
    createTrail(primary, color, 24 + level * 10)
    return primary
end

local function createManta(model, origin, item, level)
    local color = rgb(item.Color)
    local accent = Color3.fromRGB(90, 225, 255)
    local primary = createPart(
        model,
        "MantaBody",
        Vector3.new(5, 2.2, 9),
        origin,
        Color3.fromRGB(75, 50, 125),
        Enum.Material.SmoothPlastic,
        Enum.PartType.Ball,
        "NebulaRock"
    )
    for _, side in ipairs({ -1, 1 }) do
        local wing = createPart(
            model,
            "MantaWing",
            Vector3.new(9, 0.5, 5),
            origin * CFrame.new(side * 5.5, 0, 1) * CFrame.Angles(0, side * 0.25, side * 0.2),
            color,
            Enum.Material.Neon,
            Enum.PartType.Wedge
        )
        wing.Transparency = 0.2
        wing.CanQuery = false
        local edge = createPart(
            model,
            "MantaEdge",
            Vector3.new(8, 0.18, 0.3),
            origin + Vector3.new(side * 5.5, 0.35, -1.2),
            accent,
            Enum.Material.Neon
        )
        edge.CanQuery = false
        createTrail(wing, color, 8 + level * 4)
    end
    local core = createPart(
        model,
        "MantaCore",
        Vector3.new(2.8, 2.8, 2.8),
        origin + Vector3.new(0, 1.1, -1),
        accent,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    createGlow(core, accent, 2.5 + level * 0.5, 24)
    createRing(model, origin + Vector3.new(0, 0.2, 1), 6.5, 18, color, accent)
    return primary
end

local builders = {
    UFO = createUFO,
    Spaceship = createSpaceship,
    Comet = createComet,
    Manta = createManta,
}

function VehicleFactory.create(vehicleId, root, upgradeLevel)
    local item = Vehicles.getItem(vehicleId)
    local builder = item and builders[vehicleId]
    if not builder or not root or not root.Parent then
        return nil
    end

    local level = math.max(0, math.min(Vehicles.MaxUpgradeLevel, tonumber(upgradeLevel) or 0))
    local model = Instance.new("Model")
    model.Name = "NovaVehicle"
    model:SetAttribute("VehicleId", vehicleId)
    model:SetAttribute("UpgradeLevel", level)
    local origin = root.CFrame * CFrame.new(0, 2, 0)
    local primary = builder(model, origin, item, level)
    model.PrimaryPart = primary
    model.Parent = root.Parent

    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant ~= primary then
            local weld = Instance.new("WeldConstraint")
            weld.Name = "VehicleWeld"
            weld.Part0 = primary
            weld.Part1 = descendant
            weld.Parent = descendant
        end
    end

    local rootWeld = Instance.new("WeldConstraint")
    rootWeld.Name = "VehicleRootWeld"
    rootWeld.Part0 = root
    rootWeld.Part1 = primary
    rootWeld.Parent = primary
    return model
end

return VehicleFactory
