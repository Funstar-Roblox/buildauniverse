local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WorldFactory = require(ReplicatedStorage:WaitForChild("WorldFactory"))

local WorldService = {}

local function replaceEffect(name, className, properties)
    local existing = Lighting:FindFirstChild(name)
    if existing then
        existing:Destroy()
    end
    local effect = Instance.new(className)
    effect.Name = name
    for property, value in pairs(properties) do
        effect[property] = value
    end
    effect.Parent = Lighting
end

function WorldService.init()
    local existing = Workspace:FindFirstChild("GeneratedCosmos")
    if existing then
        existing:Destroy()
    end

    local world = Instance.new("Folder")
    world.Name = "GeneratedCosmos"
    world.Parent = Workspace
    WorldFactory.createNexus().Parent = world
    WorldFactory.createStarfield().Parent = world

    Workspace.FallenPartsDestroyHeight = -180
    Lighting.Technology = Enum.Technology.Future
    Lighting.GlobalShadows = true
    Lighting.Brightness = 2.2
    Lighting.ClockTime = 0
    Lighting.Ambient = Color3.fromRGB(70, 55, 110)
    Lighting.OutdoorAmbient = Color3.fromRGB(90, 70, 130)
    Lighting.EnvironmentDiffuseScale = 0.35
    Lighting.EnvironmentSpecularScale = 1.4

    replaceEffect("UniverseAtmosphere", "Atmosphere", {
        Density = 0.28,
        Offset = 0,
        Color = Color3.fromRGB(105, 75, 150),
        Decay = Color3.fromRGB(30, 40, 80),
        Glare = 0.25,
        Haze = 0.08,
    })
    replaceEffect("UniverseBloom", "BloomEffect", {
        Intensity = 0.65,
        Size = 32,
        Threshold = 0.85,
    })
    replaceEffect("UniverseColor", "ColorCorrectionEffect", {
        Saturation = 0.25,
        Contrast = 0.08,
        Brightness = 0.03,
        TintColor = Color3.fromRGB(225, 220, 255),
    })
    replaceEffect("UniverseSunRays", "SunRaysEffect", {
        Intensity = 0.22,
        Spread = 0.6,
    })
end

return WorldService
