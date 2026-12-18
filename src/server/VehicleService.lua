local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Vehicles = require(ReplicatedStorage:WaitForChild("Vehicles"))
local VehicleFactory = require(ReplicatedStorage:WaitForChild("VehicleFactory"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local UniverseService = require(script.Parent:WaitForChild("UniverseService"))

local VehicleService = {}
local states = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local actionRemote = remotes:WaitForChild(Config.RemoteNames.VehicleAction)
local stateRemote = remotes:WaitForChild(Config.RemoteNames.VehicleState)
local flightRemote = remotes:WaitForChild(Config.RemoteNames.FlightInput)
local notifyRemote = remotes:WaitForChild(Config.RemoteNames.Notify)

local function clamp(value)
    local numeric = tonumber(value)
    if not numeric or numeric ~= numeric or numeric == math.huge or numeric == -math.huge then
        return 0
    end
    return math.max(-1, math.min(1, numeric))
end

local function getLevel(profile, vehicleId)
    return profile.VehicleUpgrades and profile.VehicleUpgrades[vehicleId] or 0
end

local function getState(player)
    local userId = player.UserId
    local state = states[userId]
    if not state then
        state = {
            Morphed = false,
            Input = { Forward = 0, Turn = 0, Rise = 0, Boost = false },
            LastInputAt = 0,
            LastToggleAt = 0,
            FlightToken = 0,
        }
        states[userId] = state
    end
    return state
end

local function notify(player, message)
    notifyRemote:FireClient(player, message)
end

local function sendState(player)
    local profile = PlayerData.getProfile(player)
    if not profile then
        return
    end
    local state = getState(player)
    local unlocked = {}
    local upgrades = {}
    for vehicleId in pairs(Vehicles.Items) do
        unlocked[vehicleId] = profile.VehicleUnlocks[vehicleId] == true
        upgrades[vehicleId] = getLevel(profile, vehicleId)
    end
    stateRemote:FireClient(player, {
        Morphed = state.Morphed,
        VehicleId = profile.Vehicle,
        Unlocked = unlocked,
        Upgrades = upgrades,
        Stats = Vehicles.getStats(profile.Vehicle, getLevel(profile, profile.Vehicle)),
    })
end

local function restoreCharacter(state)
    if state.HiddenParts then
        for _, entry in ipairs(state.HiddenParts) do
            if entry.Part and entry.Part.Parent then
                entry.Part.Transparency = entry.Transparency
                if entry.Part:IsA("BasePart") then
                    entry.Part.CanCollide = entry.CanCollide
                end
            end
        end
        state.HiddenParts = nil
    end

    local humanoid = state.Humanoid
    if humanoid and humanoid.Parent then
        humanoid.PlatformStand = false
        pcall(function()
            humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
        end)
    end
    if state.Root and state.Root.Parent then
        state.Root.Transparency = state.RootTransparency
        state.Root.Anchored = state.RootAnchored
    end
    state.Humanoid = nil
    state.Character = nil
    state.Root = nil
    state.RootTransparency = nil
    state.RootAnchored = nil
end

local function stopFlight(state)
    state.FlightToken = state.FlightToken + 1
    if state.Linear then
        state.Linear:Destroy()
        state.Linear = nil
    end
    if state.Angular then
        state.Angular:Destroy()
        state.Angular = nil
    end
    state.Input = { Forward = 0, Turn = 0, Rise = 0, Boost = false }
end

local function unmorph(player, silent)
    local state = getState(player)
    if not state.Morphed then
        return
    end
    state.Morphed = false
    stopFlight(state)
    if state.Model then
        state.Model:Destroy()
        state.Model = nil
    end
    restoreCharacter(state)
    if not silent then
        sendState(player)
        notify(player, "Back in human form. Your universe is waiting.")
    end
end

local function hideCharacter(character)
    local hidden = {}
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
            table.insert(hidden, {
                Part = descendant,
                Transparency = descendant.Transparency,
                CanCollide = descendant.CanCollide,
            })
            descendant.Transparency = 1
            descendant.CanCollide = false
        elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
            table.insert(hidden, {
                Part = descendant,
                Transparency = descendant.Transparency,
                CanCollide = true,
            })
            descendant.Transparency = 1
        end
    end
    return hidden
end

local function flightLoop(player, state, token)
    while state.Morphed and state.FlightToken == token do
        local root = state.Root
        local profile = PlayerData.getProfile(player)
        if not root or not root.Parent or not profile then
            break
        end

        local stats = Vehicles.getStats(profile.Vehicle, getLevel(profile, profile.Vehicle))
        local input = state.Input
        local look = root.CFrame.LookVector
        local forward = Vector3.new(look.X, 0, look.Z)
        if forward.Magnitude > 0.001 then
            forward = forward.Unit
        else
            forward = Vector3.new(0, 0, -1)
        end
        local speed = input.Boost and stats.Boost or stats.Speed
        local velocity = forward * (input.Forward * speed) + Vector3.new(0, input.Rise * speed * 0.7, 0)
        if state.Linear then
            state.Linear.VectorVelocity = velocity
        end
        if state.Angular then
            state.Angular.AngularVelocity = Vector3.new(0, input.Turn * stats.Agility * 2.4, 0)
        end

        if root.Position.Y < -100 then
            root.CFrame = CFrame.new(0, 25, 16)
        elseif root.Position.Magnitude > 1200 then
            root.CFrame = CFrame.new(0, 25, 16)
        end
        task.wait(1 / 30)
    end
end

local function morph(player)
    local profile = PlayerData.getProfile(player)
    local state = getState(player)
    if not profile or state.Morphed then
        return
    end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not root or not humanoid or humanoid.Health <= 0 then
        notify(player, "Your vehicle needs a living pilot. Try again after respawning.")
        return
    end
    if not profile.VehicleUnlocks[profile.Vehicle] then
        notify(player, "Unlock this vehicle before taking flight.")
        return
    end

    stopFlight(state)
    local existing = character:FindFirstChild("NovaVehicle")
    if existing then
        existing:Destroy()
    end
    state.HiddenParts = hideCharacter(character)
    local success, model = pcall(VehicleFactory.create, profile.Vehicle, root, getLevel(profile, profile.Vehicle))
    if not success or not model then
        local partial = character:FindFirstChild("NovaVehicle")
        if partial then
            partial:Destroy()
        end
        restoreCharacter(state)
        notify(player, "The vehicle could not materialize. Please try again.")
        return
    end

    state.Morphed = true
    state.Model = model
    state.Character = character
    state.Root = root
    state.Humanoid = humanoid
    state.RootTransparency = root.Transparency
    state.RootAnchored = root.Anchored
    state.Input = { Forward = 0, Turn = 0, Rise = 0, Boost = false }
    root.Anchored = false
    root.Transparency = 1
    humanoid.PlatformStand = true
    pcall(function()
        humanoid:ChangeState(Enum.HumanoidStateType.Physics)
    end)
    pcall(function()
        root:SetNetworkOwner(player)
    end)
    if model.PrimaryPart then
        pcall(function()
            model.PrimaryPart:SetNetworkOwner(player)
        end)
    end

    local linear = Instance.new("BodyLinearVelocity")
    linear.Name = "NovaFlightLinear"
    linear.MaxForce = Vector3.new(1000000, 1000000, 1000000)
    linear.VectorVelocity = Vector3.zero
    linear.Parent = root
    local angular = Instance.new("BodyAngularVelocity")
    angular.Name = "NovaFlightAngular"
    angular.MaxTorque = Vector3.new(1000000, 1000000, 1000000)
    angular.AngularVelocity = Vector3.zero
    angular.P = 1200
    angular.Parent = root
    state.Linear = linear
    state.Angular = angular

    profile.Flights = (profile.Flights or 0) + 1
    UniverseService.evaluateQuests(player, profile)
    UniverseService.sendStats(player)
    sendState(player)
    notify(player, "Flight engaged! W/S thrust · A/D steer · Space/Ctrl altitude · Shift boost · V exit")
    state.FlightToken = state.FlightToken + 1
    task.spawn(flightLoop, player, state, state.FlightToken)
end

local function toggle(player)
    local state = getState(player)
    local now = os.clock()
    if now - state.LastToggleAt < 0.35 then
        return
    end
    state.LastToggleAt = now
    if state.Morphed then
        unmorph(player, false)
    else
        morph(player)
    end
end

local function selectVehicle(player, vehicleId)
    local profile = PlayerData.getProfile(player)
    if not profile or type(vehicleId) ~= "string" or not Vehicles.getItem(vehicleId) then
        return
    end
    if not profile.VehicleUnlocks[vehicleId] then
        notify(player, "Unlock " .. Vehicles.Items[vehicleId].Name .. " with Stardust first.")
        return
    end
    local state = getState(player)
    if state.Morphed then
        unmorph(player, true)
    end
    profile.Vehicle = vehicleId
    sendState(player)
    UniverseService.sendStats(player)
    notify(player, Vehicles.Items[vehicleId].Name .. " selected. Press V to morph and fly.")
end

local function unlockVehicle(player, vehicleId)
    local profile = PlayerData.getProfile(player)
    local item = type(vehicleId) == "string" and Vehicles.getItem(vehicleId) or nil
    if not profile or not item then
        return
    end
    if profile.VehicleUnlocks[vehicleId] then
        selectVehicle(player, vehicleId)
        return
    end
    if profile.Stardust < item.UnlockCost then
        notify(player, "You need " .. item.UnlockCost .. " Stardust to unlock " .. item.Name .. ".")
        return
    end
    profile.Stardust = profile.Stardust - item.UnlockCost
    profile.VehicleUnlocks[vehicleId] = true
    local state = getState(player)
    if state.Morphed then
        unmorph(player, true)
    end
    profile.Vehicle = vehicleId
    UniverseService.evaluateQuests(player, profile)
    UniverseService.sendStats(player)
    sendState(player)
    notify(player, item.Name .. " unlocked! Press V to take flight.")
end

local function upgradeVehicle(player, vehicleId)
    local profile = PlayerData.getProfile(player)
    local item = type(vehicleId) == "string" and Vehicles.getItem(vehicleId) or nil
    if not profile or not item then
        return
    end
    if not profile.VehicleUnlocks[vehicleId] then
        notify(player, "Unlock this vehicle before upgrading it.")
        return
    end
    local currentLevel = getLevel(profile, vehicleId)
    local cost = Vehicles.getUpgradeCost(vehicleId, currentLevel)
    if not cost then
        notify(player, item.Name .. " is already at maximum upgrade level.")
        return
    end
    if profile.Stardust < cost then
        notify(player, "You need " .. cost .. " Stardust for that upgrade.")
        return
    end
    profile.Stardust = profile.Stardust - cost
    profile.VehicleUpgrades[vehicleId] = currentLevel + 1
    profile.UpgradesPerformed = (profile.UpgradesPerformed or 0) + 1
    local state = getState(player)
    if state.Morphed and state.Model and profile.Vehicle == vehicleId then
        state.Model:SetAttribute("UpgradeLevel", currentLevel + 1)
    end
    UniverseService.evaluateQuests(player, profile)
    UniverseService.sendStats(player)
    sendState(player)
    notify(player, item.Name .. " upgraded to Mk." .. tostring(currentLevel + 2) .. "!")
end

local function handleAction(player, action, vehicleId)
    if type(action) ~= "string" then
        return
    end
    if action == "Sync" then
        sendState(player)
    elseif action == "Toggle" then
        toggle(player)
    elseif action == "Select" then
        selectVehicle(player, vehicleId)
    elseif action == "Unlock" then
        unlockVehicle(player, vehicleId)
    elseif action == "Upgrade" then
        upgradeVehicle(player, vehicleId)
    end
end

local function handleFlightInput(player, input)
    local state = states[player.UserId]
    if not state or not state.Morphed or type(input) ~= "table" then
        return
    end
    local now = os.clock()
    if now - state.LastInputAt < 0.02 then
        return
    end
    state.LastInputAt = now
    state.Input = {
        Forward = clamp(input.Forward),
        Turn = clamp(input.Turn),
        Rise = clamp(input.Rise),
        Boost = input.Boost == true,
    }
end

local function watchCharacter(player)
    player.CharacterAdded:Connect(function()
        local state = states[player.UserId]
        if state and state.Morphed then
            unmorph(player, true)
        end
        task.defer(function()
            sendState(player)
        end)
    end)
end

function VehicleService.init()
    actionRemote.OnServerEvent:Connect(handleAction)
    flightRemote.OnServerEvent:Connect(handleFlightInput)
    Players.PlayerAdded:Connect(watchCharacter)
    Players.PlayerRemoving:Connect(function(player)
        local state = states[player.UserId]
        if state and state.Morphed then
            unmorph(player, true)
        end
        states[player.UserId] = nil
    end)
    for _, player in ipairs(Players:GetPlayers()) do
        watchCharacter(player)
    end
end

VehicleService.sendState = sendState

return VehicleService
