local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local EffectsController = {}
EffectsController.__index = EffectsController

local function effectColor(value, fallback)
    if type(value) == "table" and value.R and value.G and value.B then
        return Color3.fromRGB(value.R, value.G, value.B)
    end
    return fallback
end

local function burst(position, color, radius, lifetime)
    local part = Instance.new("Part")
    part.Name = "NovaEffect"
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.one
    part.CFrame = CFrame.new(position)
    part.Color = color
    part.Material = Enum.Material.Neon
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.Transparency = 0.25
    part.Parent = Workspace
    local emitter = Instance.new("ParticleEmitter")
    emitter.Color = ColorSequence.new(color)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.2),
        NumberSequenceKeypoint.new(0.5, 0.8),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = NumberRange.new(0.4, 1.1)
    emitter.Rate = 100
    emitter.Speed = NumberRange.new(3, 9)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.LightEmission = 1
    emitter.Parent = part
    TweenService:Create(part, TweenInfo.new(lifetime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = Vector3.new(radius * 2, radius * 2, radius * 2),
        Transparency = 1,
    }):Play()
    Debris:AddItem(part, lifetime + 0.2)
    return part
end

local function floatingText(position, text, color)
    local part = Instance.new("Part")
    part.Name = "NovaMessage"
    part.Size = Vector3.one
    part.CFrame = CFrame.new(position)
    part.Transparency = 1
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.Parent = Workspace
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(420, 70)
    gui.StudsOffset = Vector3.new(0, 5, 0)
    gui.AlwaysOnTop = true
    gui.Parent = part
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = color
    label.TextScaled = true
    label.Parent = gui
    TweenService:Create(gui, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        StudsOffset = Vector3.new(0, 12, 0),
    }):Play()
    Debris:AddItem(part, 2)
end

function EffectsController.new()
    local self = setmetatable({ FlashVersion = 0 }, EffectsController)
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    remotes:WaitForChild(Config.RemoteNames.Effect).OnClientEvent:Connect(function(effect)
        if type(effect) ~= "table" or typeof(effect.Position) ~= "Vector3" then
            return
        end
        if effect.Kind == "Place" then
            burst(effect.Position, effectColor(effect.Color, Color3.fromRGB(100, 225, 255)), 5, 0.55)
        elseif effect.Kind == "Remove" then
            burst(effect.Position, Color3.fromRGB(155, 170, 205), 3, 0.4)
        elseif effect.Kind == "Ignite" then
            local color = Color3.fromRGB(255, 215, 110)
            burst(effect.Position, color, 22, 1.4)
            burst(effect.Position, Color3.fromRGB(190, 120, 255), 15, 1.1)
            floatingText(effect.Position, "UNIVERSE IGNITED!", color)
            for index = 1, 4 do
                task.delay(index * 0.12, function()
                    burst(
                        effect.Position + Vector3.new(math.cos(index * 2.1) * 10, index * 2, math.sin(index * 2.1) * 10),
                        Color3.fromRGB(100, 225, 255),
                        8,
                        0.8
                    )
                end)
            end
            self.FlashVersion = self.FlashVersion + 1
            local version = self.FlashVersion
            local original = Lighting.Brightness
            Lighting.Brightness = original + 2.5
            task.delay(0.18, function()
                if self.FlashVersion == version then
                    Lighting.Brightness = original
                end
            end)
        end
    end)
    return self
end

return EffectsController
