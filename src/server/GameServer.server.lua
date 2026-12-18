local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local MaterialLibrary = require(ReplicatedStorage:WaitForChild("MaterialLibrary"))

local remoteFolder = Instance.new("Folder")
remoteFolder.Name = "Remotes"
remoteFolder.Parent = ReplicatedStorage
for _, remoteName in pairs(Config.RemoteNames) do
    local remote = Instance.new("RemoteEvent")
    remote.Name = remoteName
    remote.Parent = remoteFolder
end

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local UniverseService = require(script.Parent:WaitForChild("UniverseService"))
local VehicleService = require(script.Parent:WaitForChild("VehicleService"))
local WorldService = require(script.Parent:WaitForChild("WorldService"))

MaterialLibrary.init()
WorldService.init()
UniverseService.init()
VehicleService.init()

PlayerData.ProfileLoaded:Connect(function(player, profile)
    if player.Parent then
        UniverseService.assignPlot(player, profile)
        VehicleService.sendState(player)
    end
end)

PlayerData.init()
