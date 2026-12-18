local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Signal = require(ReplicatedStorage:WaitForChild("Signal"))
local UniverseMath = require(ReplicatedStorage:WaitForChild("UniverseMath"))
local Vehicles = require(ReplicatedStorage:WaitForChild("Vehicles"))

local PlayerData = {}
local store = DataStoreService:GetDataStore(Config.SaveName)
local profiles = {}
local loading = {}
local loadAttempts = {}

PlayerData.ProfileLoaded = Signal.new()

local function createDefaultProfile()
    return {
        Stardust = 0,
        TotalWonder = 0,
        TotalBlocksPlaced = 0,
        Ignitions = 0,
        UniverseName = "Untitled Universe",
        PlotId = nil,
        Blocks = {},
        Quests = {},
        Discoveries = {},
        Vehicle = "UFO",
        VehicleUnlocks = { UFO = true },
        VehicleUpgrades = {},
        Flights = 0,
        UpgradesPerformed = 0,
    }
end

local function sanitizeNumber(value, fallback)
    local numeric = tonumber(value) or fallback
    if numeric ~= numeric or math.abs(numeric) > 1000000000 then
        return fallback
    end
    return math.max(0, numeric)
end

local function sanitizeFlags(value)
    local result = {}
    if type(value) == "table" then
        for key, enabled in pairs(value) do
            if type(key) == "string" and enabled == true then
                result[key] = true
            end
        end
    end
    return result
end

local function sanitizeBlocks(value)
    local blocks = {}
    if type(value) ~= "table" then
        return blocks
    end

    for _, block in ipairs(value) do
        if #blocks >= Config.MaxBlocksPerUniverse then
            break
        end
        if type(block) == "table" and Catalog.getItem(block.Item) and type(block.Position) == "table" then
            local x = tonumber(block.Position.X)
            local y = tonumber(block.Position.Y)
            local z = tonumber(block.Position.Z)
            if x and y and z and x == x and y == y and z == z then
                table.insert(blocks, {
                    Id = tostring(block.Id or "restored-block"):sub(1, 64),
                    Item = block.Item,
                    Position = { X = x, Y = y, Z = z },
                    Rotation = UniverseMath.normalizeRotation(block.Rotation),
                })
            end
        end
    end
    return blocks
end

local function sanitizeProfile(data)
    local profile = createDefaultProfile()
    if type(data) ~= "table" then
        return profile
    end

    profile.Stardust = sanitizeNumber(data.Stardust, 0)
    profile.TotalWonder = sanitizeNumber(data.TotalWonder, 0)
    profile.TotalBlocksPlaced = math.floor(sanitizeNumber(data.TotalBlocksPlaced, 0))
    profile.Ignitions = math.floor(sanitizeNumber(data.Ignitions, 0))
    profile.UniverseName = type(data.UniverseName) == "string"
            and data.UniverseName:sub(1, Config.MaxUniverseNameLength)
        or profile.UniverseName
    profile.PlotId = tonumber(data.PlotId)
    if profile.PlotId and (profile.PlotId < 1 or profile.PlotId > Config.UniverseCount or profile.PlotId % 1 ~= 0) then
        profile.PlotId = nil
    end
    profile.Blocks = sanitizeBlocks(data.Blocks)
    profile.Quests = sanitizeFlags(data.Quests)
    profile.Discoveries = sanitizeFlags(data.Discoveries)
    profile.Vehicle = Vehicles.getItem(data.Vehicle) and data.Vehicle or "UFO"
    profile.VehicleUnlocks = sanitizeFlags(data.VehicleUnlocks)
    profile.VehicleUnlocks.UFO = true
    profile.VehicleUpgrades = {}
    if type(data.VehicleUpgrades) == "table" then
        for vehicleId, level in pairs(data.VehicleUpgrades) do
            if Vehicles.getItem(vehicleId) then
                profile.VehicleUpgrades[vehicleId] =
                    math.floor(math.max(0, math.min(Vehicles.MaxUpgradeLevel, sanitizeNumber(level, 0))))
            end
        end
    end
    if not profile.VehicleUnlocks[profile.Vehicle] then
        profile.Vehicle = "UFO"
    end
    profile.Flights = math.floor(sanitizeNumber(data.Flights, 0))
    profile.UpgradesPerformed = math.floor(sanitizeNumber(data.UpgradesPerformed, 0))
    return profile
end

local function getKey(player)
    return "Universe_" .. player.UserId
end

function PlayerData.getProfile(player)
    return profiles[player]
end

function PlayerData.loadPlayer(player)
    if profiles[player] or loading[player] then
        return
    end

    loading[player] = true
    local attempt = (loadAttempts[player] or 0) + 1
    loadAttempts[player] = attempt
    local success, data = pcall(function()
        return store:GetAsync(getKey(player))
    end)
    loading[player] = nil

    if not success then
        warn("Could not load universe for " .. player.Name .. ": " .. tostring(data))
        if player.Parent and attempt < 3 then
            task.delay(attempt * 2, function()
                if player.Parent and not profiles[player] then
                    PlayerData.loadPlayer(player)
                end
            end)
        end
        return
    end

    loadAttempts[player] = nil
    if not player.Parent then
        return
    end
    profiles[player] = sanitizeProfile(data)
    PlayerData.ProfileLoaded:Fire(player, profiles[player])
end

function PlayerData.savePlayer(player)
    local profile = profiles[player]
    if not profile then
        return
    end
    local success, err = pcall(function()
        store:UpdateAsync(getKey(player), function()
            return profile
        end)
    end)
    if not success then
        warn("Could not save universe for " .. player.Name .. ": " .. tostring(err))
    end
end

function PlayerData.init()
    Players.PlayerAdded:Connect(function(player)
        task.spawn(PlayerData.loadPlayer, player)
    end)
    Players.PlayerRemoving:Connect(function(player)
        PlayerData.savePlayer(player)
        profiles[player] = nil
        loading[player] = nil
        loadAttempts[player] = nil
    end)
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            PlayerData.savePlayer(player)
        end
    end)
    task.spawn(function()
        while true do
            task.wait(Config.AutosaveInterval)
            for _, player in ipairs(Players:GetPlayers()) do
                PlayerData.savePlayer(player)
            end
        end
    end)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(PlayerData.loadPlayer, player)
    end
end

return PlayerData
