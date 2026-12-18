local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local UniverseMath = require(ReplicatedStorage:WaitForChild("UniverseMath"))
local WorldFactory = require(ReplicatedStorage:WaitForChild("WorldFactory"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local UniverseService = {}
local plots = {}
local assignments = {}
local histories = {}
local placeCooldowns = {}
local igniteCooldowns = {}
local travelCooldowns = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local plotAssignedRemote = remotes:WaitForChild(Config.RemoteNames.PlotAssigned)
local statsRemote = remotes:WaitForChild(Config.RemoteNames.StatsUpdated)
local effectRemote = remotes:WaitForChild(Config.RemoteNames.Effect)
local notifyRemote = remotes:WaitForChild(Config.RemoteNames.Notify)

local function vectorTable(vector)
    return { X = vector.X, Y = vector.Y, Z = vector.Z }
end

local function plotSizeTable()
    return { X = Config.PlotSize.X, Y = Config.PlotSize.Y, Z = Config.PlotSize.Z }
end

local function getPlot(player)
    return assignments[player.UserId]
end

local function updateSign(plot, text)
    local sign = plot.Model:FindFirstChild("Sign")
    local gui = sign and sign:FindFirstChild("SurfaceGui")
    local label = gui and gui:FindFirstChild("Label")
    if label then
        label.Text = text
    end
end

local function findBlockIndex(profile, blockId)
    for index, block in ipairs(profile.Blocks) do
        if block.Id == blockId then
            return index
        end
    end
    return nil
end

local function destroyBlock(plot, blockId)
    for _, model in ipairs(plot.Builds:GetChildren()) do
        if model:GetAttribute("BlockId") == blockId then
            model:Destroy()
        end
    end
end

local function pushHistory(player, entry)
    local history = histories[player.UserId] or {}
    table.insert(history, entry)
    if #history > 30 then
        table.remove(history, 1)
    end
    histories[player.UserId] = history
end

local function computeStats(profile)
    local stats = UniverseMath.getStats(profile.Blocks, Catalog)
    for _, synergy in ipairs(stats.Synergies) do
        profile.Discoveries[synergy.Id] = true
    end
    return stats
end

local function evaluateQuests(player, profile)
    computeStats(profile)
    for _, quest in ipairs(Progression.Quests) do
        if profile.Quests[quest.Id] ~= true and Progression.getProgress(profile, quest) >= quest.Goal then
            profile.Quests[quest.Id] = true
            profile.Stardust = profile.Stardust + quest.Reward
            notifyRemote:FireClient(player, "Quest complete: " .. quest.Name .. "! +" .. quest.Reward .. " Stardust")
        end
    end
end

local function sendStats(player)
    local profile = PlayerData.getProfile(player)
    local plot = getPlot(player)
    if not profile or not plot then
        return
    end

    local stats = computeStats(profile)
    local quests = {}
    for _, quest in ipairs(Progression.Quests) do
        table.insert(quests, {
            Id = quest.Id,
            Name = quest.Name,
            Description = quest.Description,
            Goal = quest.Goal,
            Reward = quest.Reward,
            Progress = Progression.getProgress(profile, quest),
            Claimed = profile.Quests[quest.Id] == true,
        })
    end

    local lastIgnite = igniteCooldowns[player.UserId] or 0
    statsRemote:FireClient(player, {
        Stardust = profile.Stardust,
        TotalWonder = profile.TotalWonder,
        Energy = stats.Energy,
        Wonder = stats.Wonder,
        Score = stats.Score,
        Count = stats.Count,
        MaxBlocks = Config.MaxBlocksPerUniverse,
        Synergies = stats.Synergies,
        Quests = quests,
        UniverseName = profile.UniverseName,
        PlotId = plot.Id,
        IgniteRemaining = math.max(0, Config.IgniteCooldown - (os.clock() - lastIgnite)),
    })
end

local function createBlockModel(plot, block)
    local item = Catalog.getItem(block.Item)
    if not item then
        return false
    end

    local position = plot.Center + Vector3.new(block.Position.X, block.Position.Y, block.Position.Z)
    local valid = UniverseMath.isPositionValid(
        vectorTable(plot.Center),
        plot.TopY,
        plotSizeTable(),
        vectorTable(position),
        item.Size,
        Config.BuildHeight
    )
    if not valid then
        return false
    end

    local model = WorldFactory.createBlock(block.Item, item, block.Id, position, block.Rotation)
    model.Parent = plot.Builds
    return true
end

local function teleportToPlot(player, plot)
    task.spawn(function()
        local character = player.Character or player.CharacterAdded:Wait()
        if getPlot(player) ~= plot or not character.Parent then
            return
        end
        local spawn = plot.Model:FindFirstChild("UniverseSpawn")
        local destination = spawn and spawn.CFrame or CFrame.new(plot.Center + Vector3.new(0, 4, 0))
        character:PivotTo(destination * CFrame.new(0, 3, 0))
    end)
end

function UniverseService.sendAssignment(player)
    local plot = getPlot(player)
    if plot then
        plotAssignedRemote:FireClient(player, plot.Id, plot.Center, plot.TopY)
        sendStats(player)
    end
end

function UniverseService.assignPlot(player, profile)
    if getPlot(player) then
        UniverseService.sendAssignment(player)
        return
    end

    local plot = profile.PlotId and plots[profile.PlotId] or nil
    if not plot or plot.OwnerUserId then
        plot = nil
        for _, candidate in ipairs(plots) do
            if not candidate.OwnerUserId then
                plot = candidate
                break
            end
        end
    end
    if not plot then
        notifyRemote:FireClient(player, "Every universe is claimed right now. Visit the Nexus and try again soon.")
        return
    end

    plot.OwnerUserId = player.UserId
    assignments[player.UserId] = plot
    profile.PlotId = plot.Id
    plot.Model:SetAttribute("OwnerUserId", player.UserId)
    plot.Model:SetAttribute("OwnerName", player.Name)
    updateSign(plot, "UNIVERSE " .. plot.Id .. " - " .. string.upper(profile.UniverseName))

    for _, model in ipairs(plot.Builds:GetChildren()) do
        model:Destroy()
    end
    local restored = {}
    for _, block in ipairs(profile.Blocks) do
        if createBlockModel(plot, block) then
            table.insert(restored, block)
        end
    end
    profile.Blocks = restored

    evaluateQuests(player, profile)
    UniverseService.sendAssignment(player)
    teleportToPlot(player, plot)
end

local function placeBlock(player, itemId, position, rotation)
    local profile = PlayerData.getProfile(player)
    local plot = getPlot(player)
    local item = type(itemId) == "string" and Catalog.getItem(itemId) or nil
    if not profile or not plot or not item or typeof(position) ~= "Vector3" then
        return
    end
    if #profile.Blocks >= Config.MaxBlocksPerUniverse then
        notifyRemote:FireClient(player, "This universe has reached its piece limit.")
        return
    end

    local now = os.clock()
    if now - (placeCooldowns[player.UserId] or 0) < Config.PlaceCooldown then
        return
    end
    placeCooldowns[player.UserId] = now

    local snapped = UniverseMath.snapPosition(vectorTable(plot.Center), vectorTable(position), Config.GridSize)
    local worldPosition = Vector3.new(snapped.X, snapped.Y, snapped.Z)
    local valid = UniverseMath.isPositionValid(
        vectorTable(plot.Center),
        plot.TopY,
        plotSizeTable(),
        snapped,
        item.Size,
        Config.BuildHeight
    )
    if not valid then
        notifyRemote:FireClient(player, "That piece does not fit inside your universe.")
        return
    end

    local block = {
        Id = HttpService:GenerateGUID(false),
        Item = itemId,
        Position = {
            X = snapped.X - plot.Center.X,
            Y = snapped.Y - plot.Center.Y,
            Z = snapped.Z - plot.Center.Z,
        },
        Rotation = UniverseMath.normalizeRotation(rotation),
    }
    local model = WorldFactory.createBlock(itemId, item, block.Id, worldPosition, block.Rotation)
    model.Parent = plot.Builds
    table.insert(profile.Blocks, block)
    profile.TotalBlocksPlaced = profile.TotalBlocksPlaced + 1
    pushHistory(player, { Type = "Place", Id = block.Id })

    effectRemote:FireAllClients({ Kind = "Place", Position = worldPosition, Color = item.Color })
    evaluateQuests(player, profile)
    sendStats(player)
end

local function removeBlock(player, blockId)
    local profile = PlayerData.getProfile(player)
    local plot = getPlot(player)
    if not profile or not plot or type(blockId) ~= "string" then
        return
    end
    local index = findBlockIndex(profile, blockId)
    if not index then
        return
    end

    local block = table.remove(profile.Blocks, index)
    destroyBlock(plot, blockId)
    pushHistory(player, { Type = "Remove", Block = block })
    effectRemote:FireAllClients({
        Kind = "Remove",
        Position = plot.Center + Vector3.new(block.Position.X, block.Position.Y, block.Position.Z),
    })
    sendStats(player)
end

local function undoLast(player)
    local profile = PlayerData.getProfile(player)
    local plot = getPlot(player)
    local history = histories[player.UserId]
    if not profile or not plot or not history or #history == 0 then
        return
    end

    local entry = table.remove(history)
    if entry.Type == "Place" then
        local index = findBlockIndex(profile, entry.Id)
        if index then
            table.remove(profile.Blocks, index)
            destroyBlock(plot, entry.Id)
        end
    elseif entry.Type == "Remove" and not findBlockIndex(profile, entry.Block.Id) then
        if createBlockModel(plot, entry.Block) then
            table.insert(profile.Blocks, entry.Block)
        end
    end
    sendStats(player)
end

local function renameUniverse(player, rawName)
    local profile = PlayerData.getProfile(player)
    local plot = getPlot(player)
    if not profile or not plot or type(rawName) ~= "string" then
        return
    end

    local cleanName = rawName:gsub("[%c]", ""):match("^%s*(.-)%s*$")
    if not cleanName or #cleanName == 0 or #cleanName > Config.MaxUniverseNameLength then
        notifyRemote:FireClient(player, "Universe names must be 1-24 characters.")
        return
    end

    local success, filterResult = pcall(function()
        return TextService:FilterStringAsync(cleanName, player.UserId)
    end)
    if success then
        local filteredSuccess, filtered = pcall(function()
            return filterResult:GetNonChatStringForBroadcastAsync()
        end)
        if filteredSuccess and filtered and #filtered > 0 then
            cleanName = filtered:sub(1, Config.MaxUniverseNameLength)
        end
    end

    profile.UniverseName = cleanName
    updateSign(plot, "UNIVERSE " .. plot.Id .. " - " .. string.upper(cleanName))
    notifyRemote:FireClient(player, "Universe renamed to " .. cleanName)
    sendStats(player)
end

local function igniteUniverse(player)
    local profile = PlayerData.getProfile(player)
    local plot = getPlot(player)
    if not profile or not plot then
        return
    end

    local now = os.clock()
    if now - (igniteCooldowns[player.UserId] or 0) < Config.IgniteCooldown then
        notifyRemote:FireClient(player, "Your universe is still recharging.")
        return
    end
    igniteCooldowns[player.UserId] = now

    local stats = computeStats(profile)
    local reward = math.max(5, math.floor(stats.Score / 4))
    profile.Stardust = profile.Stardust + reward
    profile.TotalWonder = profile.TotalWonder + stats.Wonder
    profile.Ignitions = profile.Ignitions + 1
    evaluateQuests(player, profile)

    effectRemote:FireAllClients({
        Kind = "Ignite",
        Position = plot.Center + Vector3.new(0, 8, 0),
        Score = stats.Score,
        Player = player.Name,
    })
    notifyRemote:FireClient(player, "Universe ignited! +" .. reward .. " Stardust")
    sendStats(player)
end

local function travel(player, destination)
    local plot = getPlot(player)
    if destination ~= "Nexus" and destination ~= "Universe" then
        return
    end
    if destination == "Universe" and not plot then
        return
    end

    local now = os.clock()
    if now - (travelCooldowns[player.UserId] or 0) < Config.TravelCooldown then
        return
    end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    travelCooldowns[player.UserId] = now

    if destination == "Nexus" then
        character:PivotTo(CFrame.new(0, 3, 16))
    else
        local spawn = plot.Model:FindFirstChild("UniverseSpawn")
        character:PivotTo(
            (spawn and spawn.CFrame or CFrame.new(plot.Center + Vector3.new(0, 4, 0))) * CFrame.new(0, 3, 0)
        )
    end
end

UniverseService.evaluateQuests = evaluateQuests
UniverseService.sendStats = sendStats

function UniverseService.init()
    local existing = Workspace:FindFirstChild("Universes")
    if existing then
        existing:Destroy()
    end
    local folder = Instance.new("Folder")
    folder.Name = "Universes"
    folder.Parent = Workspace

    for plotId = 1, Config.UniverseCount do
        local angle = ((plotId - 1) / Config.UniverseCount) * math.pi * 2
        local center = Vector3.new(
            math.cos(angle) * Config.UniverseRadius,
            20 + (plotId % 2) * 12,
            math.sin(angle) * Config.UniverseRadius
        )
        local model = WorldFactory.createPlot(plotId, center, Config.PlotSize)
        model.Parent = folder
        plots[plotId] = {
            Id = plotId,
            Model = model,
            Center = center,
            TopY = model:GetAttribute("TopY"),
            Size = Config.PlotSize,
            Builds = model:WaitForChild("Builds"),
            OwnerUserId = nil,
        }
    end

    remotes:WaitForChild(Config.RemoteNames.PlaceBlock).OnServerEvent:Connect(placeBlock)
    remotes:WaitForChild(Config.RemoteNames.RemoveBlock).OnServerEvent:Connect(removeBlock)
    remotes:WaitForChild(Config.RemoteNames.UndoLast).OnServerEvent:Connect(undoLast)
    remotes:WaitForChild(Config.RemoteNames.RenameUniverse).OnServerEvent:Connect(renameUniverse)
    remotes:WaitForChild(Config.RemoteNames.IgniteUniverse).OnServerEvent:Connect(igniteUniverse)
    remotes:WaitForChild(Config.RemoteNames.TravelRequest).OnServerEvent:Connect(travel)
    remotes:WaitForChild(Config.RemoteNames.ClientReady).OnServerEvent:Connect(UniverseService.sendAssignment)

    Players.PlayerRemoving:Connect(function(player)
        local plot = getPlot(player)
        if plot then
            for _, model in ipairs(plot.Builds:GetChildren()) do
                model:Destroy()
            end
            plot.OwnerUserId = nil
            plot.Model:SetAttribute("OwnerUserId", nil)
            plot.Model:SetAttribute("OwnerName", nil)
            updateSign(plot, "UNIVERSE " .. plot.Id .. " - UNCLAIMED")
        end
        assignments[player.UserId] = nil
        histories[player.UserId] = nil
        placeCooldowns[player.UserId] = nil
        igniteCooldowns[player.UserId] = nil
        travelCooldowns[player.UserId] = nil
    end)
end

return UniverseService
