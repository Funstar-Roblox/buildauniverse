local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Vehicles = require(ReplicatedStorage:WaitForChild("Vehicles"))
local UI = require(script.Parent:WaitForChild("UIHelpers"))

local VehicleController = {}
VehicleController.__index = VehicleController

local player = Players.LocalPlayer

local function clamp(value)
    if value ~= value or value == math.huge or value == -math.huge then
        return 0
    end
    return math.max(-1, math.min(1, value))
end

local function focusedTextBox()
    return UserInputService:GetFocusedTextBox() ~= nil
end

function VehicleController.new(hud)
    local self = setmetatable({
        Hud = hud,
        State = { Morphed = false, VehicleId = "UFO", Unlocked = { UFO = true }, Upgrades = {} },
        Stardust = 0,
        Keys = {},
        Mobile = {},
        Cards = {},
        LastSend = 0,
    }, VehicleController)
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    self.Remotes = remotes
    self.ActionRemote = remotes:WaitForChild(Config.RemoteNames.VehicleAction)
    self.FlightRemote = remotes:WaitForChild(Config.RemoteNames.FlightInput)
    self.Gui = UI.createGui("NovaGarage")
    self.Panel = UI.panel(self.Gui, "GaragePanel", UDim2.new(0.5, -390, 0.5, -270), UDim2.new(0, 780, 0, 540))
    self.Panel.AnchorPoint = Vector2.new(0.5, 0.5)
    self.Panel.Visible = false
    UI.label(
        self.Panel,
        "Title",
        "NOVA GARAGE // CHOOSE YOUR RIDE",
        UDim2.new(0, 18, 0, 12),
        UDim2.new(1, -160, 0, 30),
        21,
        UI.Purple,
        Enum.Font.GothamBold
    )
    self.StardustLabel = UI.label(
        self.Panel,
        "Stardust",
        "STARDUST  0",
        UDim2.new(1, -170, 0, 14),
        UDim2.new(0, 150, 0, 26),
        15,
        UI.Gold,
        Enum.Font.GothamBold
    )
    self.StardustLabel.TextXAlignment = Enum.TextXAlignment.Right
    UI.button(self.Panel, "Close", "X", UDim2.new(1, -46, 0, 12), UDim2.new(0, 30, 0, 30), function()
        self:toggleMenu()
    end, UI.Muted)
    UI.label(
        self.Panel,
        "Subtitle",
        "Earn Stardust by building and igniting. Vehicles are never sold for Robux.",
        UDim2.new(0, 18, 0, 42),
        UDim2.new(1, -36, 0, 22),
        13,
        UI.Muted
    )

    for index, vehicleId in ipairs(Vehicles.Order) do
        local item = Vehicles.getItem(vehicleId)
        local column = (index - 1) % 2
        local row = math.floor((index - 1) / 2)
        local card = UI.panel(
            self.Panel,
            vehicleId,
            UDim2.new(0, 16 + column * 378, 0, 76 + row * 204),
            UDim2.new(0, 362, 0, 188),
            Color3.fromRGB(15, 20, 45)
        )
        UI.label(
            card,
            "Name",
            item.Name,
            UDim2.new(0, 14, 0, 8),
            UDim2.new(1, -28, 0, 28),
            20,
            UI.Cyan,
            Enum.Font.GothamBold
        )
        UI.label(card, "Description", item.Description, UDim2.new(0, 14, 0, 38), UDim2.new(1, -28, 0, 34), 13, UI.Muted)
        local status = UI.label(
            card,
            "Status",
            "",
            UDim2.new(0, 14, 0, 76),
            UDim2.new(1, -28, 0, 28),
            13,
            UI.Gold,
            Enum.Font.GothamBold
        )
        local primary = UI.button(
            card,
            "Primary",
            "SELECT",
            UDim2.new(0, 14, 1, -48),
            UDim2.new(0, 164, 0, 34),
            function()
                self:primaryAction(vehicleId)
            end,
            UI.Cyan
        )
        local upgrade = UI.button(
            card,
            "Upgrade",
            "UPGRADE",
            UDim2.new(0, 188, 1, -48),
            UDim2.new(0, 160, 0, 34),
            function()
                self.ActionRemote:FireServer("Upgrade", vehicleId)
            end,
            UI.Purple
        )
        self.Cards[vehicleId] = { Status = status, Primary = primary, Upgrade = upgrade }
    end

    self.FlightFrame = UI.panel(
        self.Gui,
        "TouchFlight",
        UDim2.new(1, -202, 1, -334),
        UDim2.new(0, 186, 0, 320),
        Color3.fromRGB(35, 25, 65)
    )
    self.FlightFrame.Visible = false
    UI.label(
        self.FlightFrame,
        "Title",
        "FLIGHT",
        UDim2.new(0, 12, 0, 8),
        UDim2.new(1, -24, 0, 24),
        16,
        UI.Gold,
        Enum.Font.GothamBold
    )
    self:makeHoldButton("Forward", "THRUST", UDim2.new(0, 12, 0, 42), UDim2.new(0.5, -16, 0, 42), "Forward")
    self:makeHoldButton("Back", "BRAKE", UDim2.new(0.5, 4, 0, 42), UDim2.new(0.5, -16, 0, 42), "Back")
    self:makeHoldButton("Left", "LEFT", UDim2.new(0, 12, 0, 94), UDim2.new(0.5, -16, 0, 42), "Left")
    self:makeHoldButton("Right", "RIGHT", UDim2.new(0.5, 4, 0, 94), UDim2.new(0.5, -16, 0, 42), "Right")
    self:makeHoldButton("Up", "UP", UDim2.new(0, 12, 0, 146), UDim2.new(0.5, -16, 0, 42), "Up")
    self:makeHoldButton("Down", "DOWN", UDim2.new(0.5, 4, 0, 146), UDim2.new(0.5, -16, 0, 42), "Down")
    self:makeHoldButton("Boost", "BOOST", UDim2.new(0, 12, 0, 198), UDim2.new(1, -24, 0, 38), "Boost")
    UI.button(self.FlightFrame, "Exit", "EXIT FLIGHT", UDim2.new(0, 12, 1, -52), UDim2.new(1, -24, 0, 36), function()
        self.ActionRemote:FireServer("Toggle")
    end, UI.Gold)

    remotes:WaitForChild(Config.RemoteNames.VehicleState).OnClientEvent:Connect(function(state)
        self:setState(state)
    end)
    remotes:WaitForChild(Config.RemoteNames.StatsUpdated).OnClientEvent:Connect(function(stats)
        if type(stats) == "table" then
            self.Stardust = stats.Stardust or 0
            self:refresh()
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and not focusedTextBox() then
            if input.KeyCode == Enum.KeyCode.M then
                self:toggleMenu()
                return
            elseif input.KeyCode == Enum.KeyCode.V then
                self.ActionRemote:FireServer("Toggle")
                return
            end
        end
        if not gameProcessed and not focusedTextBox() then
            self.Keys[input.KeyCode] = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        self.Keys[input.KeyCode] = nil
    end)
    RunService.Heartbeat:Connect(function()
        if not self.State.Morphed then
            return
        end
        local now = os.clock()
        if now - self.LastSend >= 0.08 then
            self.LastSend = now
            self:sendFlightInput()
        end
    end)
    self:refresh()
    self.ActionRemote:FireServer("Sync")
    return self
end

function VehicleController:makeHoldButton(name, text, position, size, action)
    local button = UI.button(self.FlightFrame, name, text, position, size, nil, UI.Purple)
    button.InputBegan:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1
        then
            self.Mobile[action] = true
        end
    end)
    button.InputEnded:Connect(function()
        self.Mobile[action] = nil
    end)
    return button
end

function VehicleController:toggleMenu()
    self.Panel.Visible = not self.Panel.Visible
    if self.Panel.Visible then
        self:refresh()
    end
end

function VehicleController:primaryAction(vehicleId)
    local unlocked = self.State.Unlocked and self.State.Unlocked[vehicleId] == true
    if not unlocked then
        self.ActionRemote:FireServer("Unlock", vehicleId)
    elseif self.State.Morphed and self.State.VehicleId == vehicleId then
        self.ActionRemote:FireServer("Toggle")
    else
        self.ActionRemote:FireServer("Select", vehicleId)
    end
end

function VehicleController:setState(state)
    if type(state) ~= "table" then
        return
    end
    local wasMorphed = self.State.Morphed
    self.State = state
    self.Hud:setFlightState(state)
    self.FlightFrame.Visible = state.Morphed == true and UserInputService.TouchEnabled
    if state.Morphed == false and wasMorphed then
        self.Keys = {}
        self.Mobile = {}
    end
    local character = player.Character
    local camera = Workspace.CurrentCamera
    if camera and character then
        if state.Morphed then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                camera.CameraSubject = root
            end
        else
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                camera.CameraSubject = humanoid
            end
        end
    end
    self:refresh()
end

function VehicleController:refresh()
    self.StardustLabel.Text = "STARDUST  " .. tostring(self.Stardust)
    for vehicleId, card in pairs(self.Cards) do
        local item = Vehicles.getItem(vehicleId)
        local unlocked = self.State.Unlocked and self.State.Unlocked[vehicleId] == true
        local level = self.State.Upgrades and self.State.Upgrades[vehicleId] or 0
        local selected = self.State.VehicleId == vehicleId
        local stats = Vehicles.getStats(vehicleId, level)
        if unlocked then
            card.Status.Text = "MK."
                .. tostring(level + 1)
                .. "  ·  SPEED "
                .. tostring(math.floor(stats.Speed))
                .. "  ·  BOOST "
                .. tostring(math.floor(stats.Boost))
            card.Primary.Text = selected and (self.State.Morphed and "FLYING · V TO EXIT" or "SELECTED") or "SELECT"
            card.Primary.BackgroundColor3 = selected and UI.Gold or UI.Cyan
            card.Upgrade.Visible = true
            local cost = Vehicles.getUpgradeCost(vehicleId, level)
            card.Upgrade.Text = cost and ("UPGRADE · " .. tostring(cost)) or "MAX LEVEL"
            card.Upgrade.BackgroundColor3 = cost and UI.Purple or UI.Muted
        else
            card.Status.Text = "LOCKED  ·  " .. tostring(item.UnlockCost) .. " STARDUST"
            card.Primary.Text = "UNLOCK · " .. tostring(item.UnlockCost)
            card.Primary.BackgroundColor3 = UI.Gold
            card.Upgrade.Visible = false
        end
    end
end

function VehicleController:sendFlightInput()
    local keys = self.Keys
    local mobile = self.Mobile
    local forward = (keys[Enum.KeyCode.W] and 1 or 0) - (keys[Enum.KeyCode.S] and 1 or 0)
    local turn = (keys[Enum.KeyCode.A] and 1 or 0) - (keys[Enum.KeyCode.D] and 1 or 0)
    local rise = (keys[Enum.KeyCode.Space] and 1 or 0)
        - ((keys[Enum.KeyCode.LeftControl] or keys[Enum.KeyCode.RightControl]) and 1 or 0)
    if mobile.Forward then
        forward = forward + 1
    end
    if mobile.Back then
        forward = forward - 1
    end
    if mobile.Left then
        turn = turn + 1
    end
    if mobile.Right then
        turn = turn - 1
    end
    if mobile.Up then
        rise = rise + 1
    end
    if mobile.Down then
        rise = rise - 1
    end
    local boost = keys[Enum.KeyCode.LeftShift] or keys[Enum.KeyCode.RightShift] or mobile.Boost == true
    self.FlightRemote:FireServer({
        Forward = clamp(forward),
        Turn = clamp(turn),
        Rise = clamp(rise),
        Boost = boost == true,
    })
end

return VehicleController
