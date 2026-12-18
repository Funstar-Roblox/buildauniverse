local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local UniverseMath = require(ReplicatedStorage:WaitForChild("UniverseMath"))
local WorldFactory = require(ReplicatedStorage:WaitForChild("WorldFactory"))
local UI = require(script.Parent:WaitForChild("UIHelpers"))

local BuildController = {}
BuildController.__index = BuildController

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local function vectorTable(vector)
    return { X = vector.X, Y = vector.Y, Z = vector.Z }
end

local function focusedTextBox()
    return UserInputService:GetFocusedTextBox() ~= nil
end

function BuildController.new(hud)
    local self = setmetatable({
        Hud = hud,
        Selected = nil,
        Rotation = 0,
        Enabled = false,
        Ghost = nil,
        GhostPosition = nil,
        LastPlace = 0,
        PlotCenter = nil,
        PlotTopY = nil,
    }, BuildController)
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    self.Remotes = remotes
    self.Gui = UI.createGui("BuildMenu")
    self.Panel = UI.panel(self.Gui, "BuildPanel", UDim2.new(0.5, -340, 0.5, -260), UDim2.new(0, 680, 0, 520))
    self.Panel.AnchorPoint = Vector2.new(0.5, 0.5)
    self.Panel.Visible = false
    UI.label(
        self.Panel,
        "Title",
        "CELESTIAL FABRICATOR",
        UDim2.new(0, 18, 0, 12),
        UDim2.new(1, -100, 0, 30),
        22,
        UI.Cyan,
        Enum.Font.GothamBold
    )
    UI.label(
        self.Panel,
        "Subtitle",
        "Every piece is free. Combine effects to discover synergies.",
        UDim2.new(0, 18, 0, 40),
        UDim2.new(1, -36, 0, 22),
        13,
        UI.Muted
    )
    UI.button(self.Panel, "Close", "X", UDim2.new(1, -48, 0, 12), UDim2.new(0, 32, 0, 30), function()
        self:toggle()
    end, UI.Muted)

    local catalog =
        UI.panel(self.Panel, "Catalog", UDim2.new(0, 16, 0, 74), UDim2.new(0, 414, 1, -92), Color3.fromRGB(15, 20, 45))
    for index, itemId in ipairs(Catalog.Order) do
        local item = Catalog.getItem(itemId)
        local column = (index - 1) % 3
        local row = math.floor((index - 1) / 3)
        UI.button(
            catalog,
            itemId,
            item.Name .. "\n" .. tostring(item.Energy) .. " EN  ·  " .. tostring(item.Wonder) .. " W",
            UDim2.new(0, 10 + column * 132, 0, 10 + row * 82),
            UDim2.new(0, 122, 0, 70),
            function()
                self:select(itemId)
            end,
            index % 2 == 0 and UI.Purple or UI.Cyan
        )
    end

    local side =
        UI.panel(self.Panel, "Details", UDim2.new(0, 446, 0, 74), UDim2.new(0, 218, 1, -92), Color3.fromRGB(15, 20, 45))
    self.SelectedLabel = UI.label(
        side,
        "Selected",
        "Choose a piece",
        UDim2.new(0, 12, 0, 10),
        UDim2.new(1, -24, 0, 42),
        17,
        UI.Gold,
        Enum.Font.GothamBold
    )
    self.RotationLabel = UI.label(
        side,
        "Rotation",
        "Rotation: 0°  [R]",
        UDim2.new(0, 12, 0, 54),
        UDim2.new(1, -24, 0, 24),
        13,
        UI.Muted
    )
    UI.button(side, "Undo", "UNDO LAST", UDim2.new(0, 12, 0, 88), UDim2.new(1, -24, 0, 34), function()
        remotes:WaitForChild(Config.RemoteNames.UndoLast):FireServer()
    end, UI.Muted)
    UI.button(side, "Ignite", "IGNITE UNIVERSE", UDim2.new(0, 12, 0, 132), UDim2.new(1, -24, 0, 40), function()
        remotes:WaitForChild(Config.RemoteNames.IgniteUniverse):FireServer()
    end, UI.Gold)
    UI.button(side, "Nexus", "TRAVEL: NEXUS", UDim2.new(0, 12, 0, 182), UDim2.new(1, -24, 0, 34), function()
        remotes:WaitForChild(Config.RemoteNames.TravelRequest):FireServer("Nexus")
    end, UI.Purple)
    UI.button(side, "Universe", "TRAVEL: MY POD", UDim2.new(0, 12, 0, 226), UDim2.new(1, -24, 0, 34), function()
        remotes:WaitForChild(Config.RemoteNames.TravelRequest):FireServer("Universe")
    end, UI.Purple)

    self.NameBox = Instance.new("TextBox")
    self.NameBox.Name = "UniverseName"
    self.NameBox.BackgroundColor3 = UI.Background
    self.NameBox.BackgroundTransparency = 0.1
    self.NameBox.BorderSizePixel = 0
    self.NameBox.Position = UDim2.new(0, 12, 1, -76)
    self.NameBox.Size = UDim2.new(1, -24, 0, 28)
    self.NameBox.Font = Enum.Font.Gotham
    self.NameBox.PlaceholderText = "Name your universe"
    self.NameBox.Text = ""
    self.NameBox.TextColor3 = UI.Text
    self.NameBox.TextSize = 13
    self.NameBox.ClearTextOnFocus = false
    self.NameBox.Parent = side
    local nameCorner = Instance.new("UICorner")
    nameCorner.CornerRadius = UDim.new(0, 6)
    nameCorner.Parent = self.NameBox
    UI.button(side, "Rename", "RENAME", UDim2.new(0, 12, 1, -40), UDim2.new(1, -24, 0, 28), function()
        remotes:WaitForChild(Config.RemoteNames.RenameUniverse):FireServer(self.NameBox.Text)
    end, UI.Cyan)

    self.Status = UI.label(
        self.Gui,
        "BuildStatus",
        "",
        UDim2.new(0.5, -300, 1, -52),
        UDim2.new(0, 600, 0, 30),
        15,
        UI.Cyan,
        Enum.Font.GothamBold
    )
    self.Status.AnchorPoint = Vector2.new(0.5, 1)
    self.Status.TextXAlignment = Enum.TextXAlignment.Center
    self.Status.Visible = false

    remotes:WaitForChild(Config.RemoteNames.PlotAssigned).OnClientEvent:Connect(function(_, center, topY)
        self.PlotCenter = center
        self.PlotTopY = topY
    end)
    remotes:WaitForChild(Config.RemoteNames.StatsUpdated).OnClientEvent:Connect(function(stats)
        if type(stats) == "table" and stats.UniverseName then
            self.NameBox.Text = stats.UniverseName
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and not focusedTextBox() then
            if input.KeyCode == Enum.KeyCode.B then
                self:toggle()
                return
            elseif input.KeyCode == Enum.KeyCode.R and self.Selected then
                self.Rotation = (self.Rotation + 90) % 360
                self.RotationLabel.Text = "Rotation: " .. tostring(self.Rotation) .. "°  [R]"
                return
            elseif input.KeyCode == Enum.KeyCode.Escape then
                self:setEnabled(false)
                self.Panel.Visible = false
                return
            elseif input.KeyCode == Enum.KeyCode.Delete then
                self:remove()
                return
            end
        end
        if gameProcessed or focusedTextBox() then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 and self.Enabled then
            self:place()
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            self:remove()
        elseif input.UserInputType == Enum.UserInputType.Touch and self.Enabled then
            self:place()
        end
    end)
    RunService.Heartbeat:Connect(function()
        self:updateGhost()
    end)
    return self
end

function BuildController:toggle()
    self.Panel.Visible = not self.Panel.Visible
    if self.Panel.Visible then
        self:setEnabled(false)
    elseif self.Selected then
        self:setEnabled(true)
    end
end

function BuildController:setEnabled(enabled)
    self.Enabled = enabled and self.Selected ~= nil
    self.Status.Visible = self.Enabled
    if not self.Enabled then
        if self.Ghost then
            self.Ghost:Destroy()
            self.Ghost = nil
        end
        self.GhostPosition = nil
        self.Status.Text = ""
    elseif not self.Ghost then
        self:createGhost()
    end
end

function BuildController:select(itemId)
    if not Catalog.getItem(itemId) then
        return
    end
    self.Selected = itemId
    self.Rotation = 0
    self.SelectedLabel.Text = Catalog.getItem(itemId).Name
    self.RotationLabel.Text = "Rotation: 0°  [R]"
    self.Panel.Visible = false
    self:setEnabled(true)
    self.Hud:notify("Placing " .. Catalog.getItem(itemId).Name .. ". Click a surface; R rotates; right-click removes.")
end

function BuildController:createGhost()
    if self.Ghost then
        self.Ghost:Destroy()
    end
    local item = self.Selected and Catalog.getItem(self.Selected) or nil
    if not item then
        return
    end
    local ghost = WorldFactory.createBlock(self.Selected, item, "ghost", Vector3.zero)
    WorldFactory.makeGhost(ghost)
    ghost.Parent = Workspace
    self.Ghost = ghost
    self:updateGhost()
end

function BuildController:updateGhost()
    if not self.Enabled or not self.Ghost or not self.Selected then
        return
    end
    local item = Catalog.getItem(self.Selected)
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end
    local position
    local hit = mouse.Hit
    if hit then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local filter = { self.Ghost }
        if player.Character then
            table.insert(filter, 1, player.Character)
        end
        params.FilterDescendantsInstances = filter
        local direction = hit.Position - camera.CFrame.Position
        if direction.Magnitude > 0.01 then
            local result = Workspace:Raycast(camera.CFrame.Position, direction.Unit * 1000, params)
            if result then
                position = result.Position + result.Normal * 0.35 + Vector3.new(0, item.Size.Y / 2, 0)
            end
        end
    end
    if not position then
        position = camera.CFrame.Position + camera.CFrame.LookVector * 24
    end
    local center = self.PlotCenter or position
    local snapped = UniverseMath.snapPosition(vectorTable(center), vectorTable(position), Config.GridSize)
    self.GhostPosition = Vector3.new(snapped.X, snapped.Y, snapped.Z)
    self.Ghost:PivotTo(CFrame.new(self.GhostPosition) * CFrame.Angles(0, math.rad(self.Rotation), 0))
    self.Status.Text = "PLACING "
        .. string.upper(item.Name)
        .. "  ·  "
        .. tostring(self.Rotation)
        .. "°  ·  CLICK TO BUILD"
end

function BuildController:place()
    if not self.Enabled or not self.Selected or not self.GhostPosition then
        return
    end
    local now = os.clock()
    if now - self.LastPlace < Config.PlaceCooldown then
        return
    end
    self.LastPlace = now
    self.Remotes
        :WaitForChild(Config.RemoteNames.PlaceBlock)
        :FireServer(self.Selected, self.GhostPosition, self.Rotation)
end

function BuildController:remove()
    local target = mouse.Target
    while target and not target:GetAttribute("BlockId") do
        target = target.Parent
    end
    local blockId = target and target:GetAttribute("BlockId") or nil
    if blockId and blockId ~= "ghost" then
        self.Remotes:WaitForChild(Config.RemoteNames.RemoveBlock):FireServer(blockId)
    end
end

return BuildController
