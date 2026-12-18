local MaterialService = game:GetService("MaterialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local MaterialLibrary = {}
local definitions = {
    NebulaRock = { BaseMaterial = Enum.Material.Rock, Assets = Config.MaterialAssets.NebulaRock },
    StarMetal = { BaseMaterial = Enum.Material.Metal, Assets = Config.MaterialAssets.StarMetal },
    PlanetSurface = { BaseMaterial = Enum.Material.Rock, Assets = Config.MaterialAssets.PlanetSurface },
}

local function hasAssets(assets)
    return assets.Color > 0 or assets.Normal > 0 or assets.Roughness > 0 or assets.Metalness > 0
end

local function setMap(variant, property, assetId)
    if assetId > 0 then
        variant[property] = "rbxassetid://" .. tostring(assetId)
    end
end

function MaterialLibrary.init()
    for name, definition in pairs(definitions) do
        if hasAssets(definition.Assets) then
            local variant = MaterialService:FindFirstChild(name)
            if not variant then
                variant = Instance.new("MaterialVariant")
                variant.Name = name
                variant.Parent = MaterialService
            end
            variant.BaseMaterial = definition.BaseMaterial
            variant.StudsPerTile = 8
            setMap(variant, "ColorMap", definition.Assets.Color)
            setMap(variant, "NormalMap", definition.Assets.Normal)
            setMap(variant, "RoughnessMap", definition.Assets.Roughness)
            setMap(variant, "MetalnessMap", definition.Assets.Metalness)
        end
    end
end

function MaterialLibrary.apply(part, variantName, baseMaterial)
    part.Material = baseMaterial or Enum.Material.SmoothPlastic
    if variantName and MaterialService:FindFirstChild(variantName) then
        part.MaterialVariant = variantName
    end
end

return MaterialLibrary
