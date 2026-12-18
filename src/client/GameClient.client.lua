local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local BuildController = require(script.Parent:WaitForChild("BuildController"))
local EffectsController = require(script.Parent:WaitForChild("EffectsController"))
local HUDController = require(script.Parent:WaitForChild("HUDController"))
local VehicleController = require(script.Parent:WaitForChild("VehicleController"))

local callbacks = {}
local hud = HUDController.new(callbacks)
EffectsController.new()
local build = BuildController.new(hud)
local vehicles = VehicleController.new(hud)

callbacks.Build = function()
    build:toggle()
end
callbacks.Garage = function()
    vehicles:toggleMenu()
end
callbacks.Fly = function()
    vehicles.ActionRemote:FireServer("Toggle")
end

ReplicatedStorage:WaitForChild("Remotes"):WaitForChild(Config.RemoteNames.ClientReady):FireServer()
