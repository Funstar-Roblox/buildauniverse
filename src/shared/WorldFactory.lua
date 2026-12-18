local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local MaterialLibrary = require(ReplicatedStorage:WaitForChild("MaterialLibrary"))

local WorldFactory = {}

local function rgb(color)
    return Color3.fromRGB(color.R, color.G, color.B)
end

local function vector(size)
    return Vector3.new(size.X, size.Y, size.Z)
end

local function createPart(parent, name, size, cframe, color, material, shape, variant)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Shape = shape or Enum.PartType.Block
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    MaterialLibrary.apply(part, variant, material or Enum.Material.SmoothPlastic)
    part.Parent = parent
    return part
end

local function createLabel(parent, text, color, textSize)
    local gui = Instance.new("SurfaceGui")
    gui.Name = "SurfaceGui"
    gui.Face = Enum.NormalId.Front
    gui.Parent = parent

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = color
    label.TextScaled = true
    label.TextSize = textSize or 24
    label.Parent = gui
    return label
end

local function createSparkles(parent, color, rate)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "Sparkles"
    emitter.Color = ColorSequence.new(color)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(0.65, 0.42),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = NumberRange.new(0.7, 1.5)
    emitter.Rate = rate
    emitter.Speed = NumberRange.new(0.8, 2.4)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.EmissionDirection = Enum.NormalId.Top
    emitter.Parent = parent
    return emitter
end

local function createLight(parent, color, brightness, range)
    local light = Instance.new("PointLight")
    light.Name = "Glow"
    light.Color = color
    light.Brightness = brightness
    light.Range = range
    light.Parent = parent
    return light
end

local function createRing(model, center, radius, count, color, alternating)
    local first
    for index = 0, count - 1 do
        local angle = (index / count) * math.pi * 2
        local segmentColor = alternating and (index % 2 == 0 and color or alternating) or color
        local segment = createPart(
            model,
            "OrbitSegment",
            Vector3.new(0.65, 0.65, (math.pi * 2 * radius) / count * 1.15),
            CFrame.new(center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius))
                * CFrame.Angles(0, -angle, 0),
            segmentColor,
            Enum.Material.Neon
        )
        segment.CanCollide = false
        first = first or segment
    end
    return first
end

local function createMatter(model, position, item)
    local main = createPart(
        model,
        "Matter",
        vector(item.Size),
        CFrame.new(position),
        rgb(item.Color),
        Enum.Material.SmoothPlastic
    )
    local box = Instance.new("SelectionBox")
    box.Name = "EnergyFrame"
    box.Adornee = main
    box.LineThickness = 0.035
    box.Color3 = Color3.fromRGB(130, 230, 255)
    box.SurfaceTransparency = 0.65
    box.Parent = main
    return main
end

local function createStar(model, position, item)
    local main = createPart(
        model,
        "StarCore",
        vector(item.Size),
        CFrame.new(position),
        rgb(item.Color),
        Enum.Material.Neon,
        Enum.PartType.Ball,
        item.Variant
    )
    createLight(main, rgb(item.Color), 3, 34)
    createSparkles(main, rgb(item.Color), 14)
    createRing(model, position, 5.5, 18, Color3.fromRGB(255, 230, 140))
    return main
end

local function createPlanet(model, position, item)
    local main = createPart(
        model,
        "Planet",
        vector(item.Size),
        CFrame.new(position),
        rgb(item.Color),
        Enum.Material.Rock,
        Enum.PartType.Ball,
        item.Variant
    )
    createRing(model, position, 7, 24, Color3.fromRGB(100, 225, 255), Color3.fromRGB(190, 130, 255))
    local moon = createPart(
        model,
        "Moonlet",
        Vector3.new(2, 2, 2),
        CFrame.new(position + Vector3.new(8, 2, 0)),
        Color3.fromRGB(210, 215, 225),
        Enum.Material.Rock,
        Enum.PartType.Ball
    )
    moon.CanCollide = false
    return main
end

local function createMoon(model, position, item)
    local main = createPart(
        model,
        "Moon",
        vector(item.Size),
        CFrame.new(position),
        rgb(item.Color),
        Enum.Material.Rock,
        Enum.PartType.Ball
    )
    for index, offset in ipairs({
        Vector3.new(-0.8, 0.8, -1.8),
        Vector3.new(0.9, 0.4, -1.8),
        Vector3.new(0.2, 1.8, -0.8),
    }) do
        local crater = createPart(
            model,
            "Crater" .. index,
            Vector3.new(0.65, 0.65, 0.25),
            CFrame.new(position + offset),
            Color3.fromRGB(110, 120, 140),
            Enum.Material.Rock,
            Enum.PartType.Ball
        )
        crater.CanCollide = false
    end
    return main
end

local function createNebula(model, position, item)
    local main = createPart(
        model,
        "NebulaCore",
        vector(item.Size),
        CFrame.new(position),
        rgb(item.Color),
        Enum.Material.Neon,
        Enum.PartType.Ball,
        item.Variant
    )
    main.Transparency = 0.55
    createLight(main, rgb(item.Color), 2.5, 38)
    createSparkles(main, rgb(item.Color), 24)
    for index, data in ipairs({
        { Vector3.new(-5, 1, 1), Color3.fromRGB(80, 210, 255), 7 },
        { Vector3.new(5, -1, -1), Color3.fromRGB(255, 90, 190), 6 },
        { Vector3.new(0, 4, 2), Color3.fromRGB(170, 100, 255), 5 },
    }) do
        local cloud = createPart(
            model,
            "GasCloud" .. index,
            Vector3.new(data[3], data[3], data[3]),
            CFrame.new(position + data[1]),
            data[2],
            Enum.Material.Neon,
            Enum.PartType.Ball
        )
        cloud.Transparency = 0.72
        cloud.CanCollide = false
    end
    return main
end

local function createCrystal(model, position, item)
    local main = createPart(
        model,
        "CrystalMain",
        Vector3.new(2.8, 8, 2.8),
        CFrame.new(position) * CFrame.Angles(0, math.rad(45), math.rad(12)),
        rgb(item.Color),
        Enum.Material.Neon
    )
    createSparkles(main, rgb(item.Color), 10)
    createLight(main, rgb(item.Color), 1.8, 24)
    for _, xOffset in ipairs({ -2.4, 2.4 }) do
        local shard = createPart(
            model,
            "CrystalShard",
            Vector3.new(1.6, 4.5, 1.6),
            CFrame.new(position + Vector3.new(xOffset, -1.5, 0)) * CFrame.Angles(0, 0, math.rad(-xOffset * 8)),
            Color3.fromRGB(140, 130, 255),
            Enum.Material.Neon
        )
        shard.CanCollide = false
    end
    return main
end

local function createOrbit(model, position, item)
    local main = createRing(model, position, 6, 24, rgb(item.Color), Color3.fromRGB(255, 215, 90))
    local center = createPart(
        model,
        "SatelliteCore",
        Vector3.new(2, 2, 2),
        CFrame.new(position),
        Color3.fromRGB(255, 215, 90),
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    center.CanCollide = false
    createSparkles(center, Color3.fromRGB(255, 215, 90), 6)
    return center
end

local function createPortal(model, position, item)
    local main = createPart(
        model,
        "PortalSurface",
        Vector3.new(5, 8, 0.5),
        CFrame.new(position),
        rgb(item.Color),
        Enum.Material.ForceField
    )
    main.Transparency = 0.35
    main.CanCollide = false
    createSparkles(main, rgb(item.Color), 18)
    createLight(main, rgb(item.Color), 2.5, 28)
    for _, xOffset in ipairs({ -3.5, 3.5 }) do
        createPart(
            model,
            "PortalPost",
            Vector3.new(1, 10, 1),
            CFrame.new(position + Vector3.new(xOffset, 0, 0)),
            Color3.fromRGB(70, 65, 110),
            Enum.Material.Metal
        )
    end
    createPart(
        model,
        "PortalCrown",
        Vector3.new(8, 1, 1),
        CFrame.new(position + Vector3.new(0, 5, 0)),
        Color3.fromRGB(130, 90, 255),
        Enum.Material.Neon
    )
    return main
end

local function createBlackHole(model, position, item)
    local main = createPart(
        model,
        "Singularity",
        Vector3.new(6, 6, 6),
        CFrame.new(position),
        rgb(item.Color),
        Enum.Material.SmoothPlastic,
        Enum.PartType.Ball
    )
    createRing(model, position, 7, 28, Color3.fromRGB(170, 70, 255), Color3.fromRGB(255, 120, 80))
    createLight(main, Color3.fromRGB(150, 60, 255), 2.5, 32)
    createSparkles(main, Color3.fromRGB(180, 90, 255), 16)
    return main
end

local effectFactories = {
    Star = createStar,
    Planet = createPlanet,
    Moon = createMoon,
    Nebula = createNebula,
    Crystal = createCrystal,
    Orbit = createOrbit,
    Portal = createPortal,
    BlackHole = createBlackHole,
}

function WorldFactory.createBlock(itemId, item, blockId, position, rotation)
    local model = Instance.new("Model")
    model.Name = item.Name
    model:SetAttribute("BlockId", blockId)
    model:SetAttribute("ItemId", itemId)
    model:SetAttribute("Effect", item.Effect or "Matter")

    local main
    if effectFactories[item.Effect] then
        main = effectFactories[item.Effect](model, position, item)
    else
        main = createMatter(model, position, item)
    end
    model.PrimaryPart = main

    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant:SetAttribute("BlockId", blockId)
        end
    end
    if rotation and rotation ~= 0 then
        model:PivotTo(CFrame.new(position) * CFrame.Angles(0, math.rad(rotation), 0) * CFrame.new(-position))
    end
    return model
end

function WorldFactory.makeGhost(model)
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.Transparency = 0.5
            descendant.CanCollide = false
            descendant.CanQuery = false
            descendant.CanTouch = false
        elseif descendant:IsA("PointLight") or descendant:IsA("ParticleEmitter") or descendant:IsA("SelectionBox") then
            descendant:Destroy()
        end
    end
end

function WorldFactory.createPlot(plotId, center, size)
    local model = Instance.new("Model")
    model.Name = "Universe_" .. plotId
    model:SetAttribute("PlotId", plotId)
    model:SetAttribute("PlotCenter", center)
    model:SetAttribute("TopY", center.Y + 1.5)

    local base = createPart(
        model,
        "FloatingIsland",
        Vector3.new(size.X, 4, size.Z),
        CFrame.new(center - Vector3.new(0, 1, 0)),
        Color3.fromRGB(75, 65, 115),
        Enum.Material.Rock,
        Enum.PartType.Cylinder,
        "NebulaRock"
    )
    model.PrimaryPart = base

    local top = createPart(
        model,
        "UniverseSurface",
        Vector3.new(size.X - 2, 0.5, size.Z - 2),
        CFrame.new(center + Vector3.new(0, 1.25, 0)),
        Color3.fromRGB(45, 55, 95),
        Enum.Material.SmoothPlastic,
        Enum.PartType.Cylinder
    )
    top.CanCollide = true

    createRing(
        model,
        center + Vector3.new(0, 1.8, 0),
        size.X / 2 + 1,
        32,
        Color3.fromRGB(80, 210, 255),
        Color3.fromRGB(180, 100, 255)
    )

    local sign = createPart(
        model,
        "Sign",
        Vector3.new(16, 4, 1),
        CFrame.new(center + Vector3.new(0, 5, -size.Z / 2 - 1)),
        Color3.fromRGB(20, 25, 50),
        Enum.Material.SmoothPlastic
    )
    sign.CanCollide = false
    createLabel(sign, "UNIVERSE " .. plotId .. " - UNCLAIMED", Color3.fromRGB(120, 225, 255))

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "UniverseSpawn"
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.CFrame = CFrame.new(center + Vector3.new(0, 2.5, size.Z / 2 - 6))
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Transparency = 0.65
    spawn.Color = Color3.fromRGB(80, 210, 255)
    spawn.Material = Enum.Material.Neon
    spawn.Parent = model

    local builds = Instance.new("Folder")
    builds.Name = "Builds"
    builds.Parent = model
    return model
end

function WorldFactory.createNexus()
    local model = Instance.new("Model")
    model.Name = "TheNexus"

    local platform = createPart(
        model,
        "NexusPlatform",
        Vector3.new(52, 4, 52),
        CFrame.new(0, -2, 0),
        Color3.fromRGB(55, 50, 90),
        Enum.Material.Metal,
        Enum.PartType.Cylinder
    )
    model.PrimaryPart = platform
    createRing(model, Vector3.new(0, 0.4, 0), 25, 40, Color3.fromRGB(80, 210, 255), Color3.fromRGB(180, 100, 255))

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "NexusSpawn"
    spawn.Size = Vector3.new(10, 1, 10)
    spawn.CFrame = CFrame.new(0, 1, 16)
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Transparency = 0.5
    spawn.Color = Color3.fromRGB(80, 210, 255)
    spawn.Material = Enum.Material.Neon
    spawn.Parent = model

    local hologram = createPart(
        model,
        "NovaHologram",
        Vector3.new(10, 10, 10),
        CFrame.new(0, 13, 0),
        Color3.fromRGB(100, 210, 255),
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    hologram.Transparency = 0.25
    hologram.CanCollide = false
    hologram:SetAttribute("Effect", "Planet")
    createLight(hologram, Color3.fromRGB(100, 210, 255), 3, 45)
    createSparkles(hologram, Color3.fromRGB(180, 130, 255), 20)
    createRing(model, Vector3.new(0, 13, 0), 9, 28, Color3.fromRGB(255, 215, 90), Color3.fromRGB(255, 110, 210))

    local sign = createPart(
        model,
        "NexusSign",
        Vector3.new(30, 8, 1),
        CFrame.new(0, 9, 24),
        Color3.fromRGB(18, 22, 45),
        Enum.Material.SmoothPlastic
    )
    sign.CanCollide = false
    local label = createLabel(sign, string.upper(Config.GameName), Color3.fromRGB(120, 225, 255))
    label.Size = UDim2.new(1, 0, 0.65, 0)
    local tagline = Instance.new("TextLabel")
    tagline.Name = "Tagline"
    tagline.BackgroundTransparency = 1
    tagline.Position = UDim2.new(0, 0, 0.65, 0)
    tagline.Size = UDim2.new(1, 0, 0.35, 0)
    tagline.Font = Enum.Font.GothamBold
    tagline.Text = string.upper(Config.Tagline)
    tagline.TextColor3 = Color3.fromRGB(255, 215, 100)
    tagline.TextScaled = true
    tagline.Parent = label.Parent

    for _, xOffset in ipairs({ -20, 20 }) do
        for _, zOffset in ipairs({ -20, 20 }) do
            local beam = createPart(
                model,
                "SkyBeam",
                Vector3.new(1, 70, 1),
                CFrame.new(xOffset, 35, zOffset),
                Color3.fromRGB(100, 90, 255),
                Enum.Material.Neon
            )
            beam.Transparency = 0.75
            beam.CanCollide = false
            createSparkles(beam, Color3.fromRGB(100, 210, 255), 5)
        end
    end
    return model
end

function WorldFactory.createStarfield()
    local folder = Instance.new("Folder")
    folder.Name = "Starfield"
    local palette = {
        Color3.fromRGB(150, 220, 255),
        Color3.fromRGB(255, 225, 160),
        Color3.fromRGB(210, 160, 255),
    }
    for index = 1, 180 do
        local angle = index * 2.39996
        local radius = 250 + (index % 7) * 35
        local star = createPart(
            folder,
            "Star",
            Vector3.new(1 + (index % 3) * 0.5, 1 + (index % 3) * 0.5, 1 + (index % 3) * 0.5),
            CFrame.new(math.cos(angle) * radius, (index % 23) * 18 - 40, math.sin(angle) * radius),
            palette[(index % #palette) + 1],
            Enum.Material.Neon,
            Enum.PartType.Ball
        )
        star.CanCollide = false
        star.CanQuery = false
    end
    return folder
end

return WorldFactory
