local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Vehicles = require(ReplicatedStorage:WaitForChild("Vehicles"))
local UI = require(script.Parent:WaitForChild("UIHelpers"))

local HUDController = {}
HUDController.__index = HUDController

local function callback(callbacks, name)
    return function()
        if callbacks[name] then
            callbacks[name]()
        end
    end
end

function HUDController.new(callbacks)
    local self = setmetatable({
        Callbacks = callbacks or {},
        NoticeVersion = 0,
        Stats = {},
    }, HUDController)
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    self.Gui = UI.createGui("UniverseHUD")

    local identity = UI.panel(self.Gui, "Identity", UDim2.new(0, 16, 0, 16), UDim2.new(0, 360, 0, 142))
    UI.label(
        identity,
        "Title",
        string.upper(Config.GameName),
        UDim2.new(0, 16, 0, 10),
        UDim2.new(1, -32, 0, 28),
        22,
        UI.Cyan,
        Enum.Font.GothamBold
    )
    self.UniverseName = UI.label(
        identity,
        "UniverseName",
        "UNTITLED UNIVERSE",
        UDim2.new(0, 16, 0, 40),
        UDim2.new(1, -32, 0, 24),
        15,
        UI.Gold,
        Enum.Font.GothamBold
    )
    self.Stardust = UI.label(
        identity,
        "Stardust",
        "STARDUST  0",
        UDim2.new(0, 16, 0, 70),
        UDim2.new(0.5, -20, 0, 24),
        16,
        UI.Text,
        Enum.Font.GothamBold
    )
    self.Wonder = UI.label(
        identity,
        "Wonder",
        "WONDER  0",
        UDim2.new(0.5, 4, 0, 70),
        UDim2.new(0.5, -20, 0, 24),
        16,
        UI.Text,
        Enum.Font.GothamBold
    )
    self.Pieces =
        UI.label(identity, "Pieces", "PIECES  0 / 80", UDim2.new(0, 16, 0, 100), UDim2.new(1, -32, 0, 24), 14, UI.Muted)

    local actions = UI.panel(self.Gui, "Actions", UDim2.new(1, -370, 0, 16), UDim2.new(0, 354, 0, 70))
    UI.button(
        actions,
        "Build",
        "BUILD  [B]",
        UDim2.new(0, 10, 0, 12),
        UDim2.new(0, 102, 0, 42),
        callback(self.Callbacks, "Build")
    )
    UI.button(
        actions,
        "Garage",
        "GARAGE  [M]",
        UDim2.new(0, 122, 0, 12),
        UDim2.new(0, 112, 0, 42),
        callback(self.Callbacks, "Garage"),
        UI.Purple
    )
    UI.button(
        actions,
        "Fly",
        "FLY  [V]",
        UDim2.new(0, 244, 0, 12),
        UDim2.new(0, 100, 0, 42),
        callback(self.Callbacks, "Fly"),
        UI.Gold
    )

    self.QuestPanel = UI.panel(self.Gui, "Quests", UDim2.new(0, 16, 1, -196), UDim2.new(0, 360, 0, 180))
    UI.label(
        self.QuestPanel,
        "QuestTitle",
        "NOVA // FIELD QUESTS",
        UDim2.new(0, 14, 0, 8),
        UDim2.new(1, -28, 0, 24),
        15,
        UI.Purple,
        Enum.Font.GothamBold
    )
    self.QuestList = UI.label(
        self.QuestPanel,
        "QuestList",
        "Loading your universe...",
        UDim2.new(0, 14, 0, 36),
        UDim2.new(1, -28, 1, -44),
        13,
        UI.Text
    )

    self.FlightPanel = UI.panel(
        self.Gui,
        "FlightStatus",
        UDim2.new(1, -370, 1, -154),
        UDim2.new(0, 354, 0, 138),
        Color3.fromRGB(35, 25, 65)
    )
    self.FlightPanel.Visible = false
    self.FlightTitle = UI.label(
        self.FlightPanel,
        "FlightTitle",
        "FLIGHT ENGAGED",
        UDim2.new(0, 14, 0, 8),
        UDim2.new(1, -28, 0, 26),
        18,
        UI.Gold,
        Enum.Font.GothamBold
    )
    self.FlightStats =
        UI.label(self.FlightPanel, "FlightStats", "", UDim2.new(0, 14, 0, 38), UDim2.new(1, -28, 0, 42), 14, UI.Text)
    UI.label(
        self.FlightPanel,
        "FlightHelp",
        "W/S thrust  ·  A/D steer\nSpace/Ctrl altitude  ·  Shift boost\nV return to human form",
        UDim2.new(0, 14, 0, 82),
        UDim2.new(1, -28, 0, 48),
        12,
        UI.Muted
    )

    self.Notice = UI.label(
        self.Gui,
        "Notice",
        "",
        UDim2.new(0.5, -330, 1, -92),
        UDim2.new(0, 660, 0, 48),
        17,
        UI.Gold,
        Enum.Font.GothamBold
    )
    self.Notice.AnchorPoint = Vector2.new(0.5, 1)
    self.Notice.TextXAlignment = Enum.TextXAlignment.Center
    self.Notice.Visible = false

    remotes:WaitForChild(Config.RemoteNames.StatsUpdated).OnClientEvent:Connect(function(stats)
        self:setStats(stats)
    end)
    remotes:WaitForChild(Config.RemoteNames.PlotAssigned).OnClientEvent:Connect(function(plotId)
        self.PlotId = plotId
        self.UniverseName.Text = "UNIVERSE "
            .. tostring(plotId)
            .. " // "
            .. string.upper(tostring(self.Stats.UniverseName or "Untitled Universe"))
    end)
    remotes:WaitForChild(Config.RemoteNames.Notify).OnClientEvent:Connect(function(message)
        self:notify(message)
    end)
    return self
end

function HUDController:setStats(stats)
    if type(stats) ~= "table" then
        return
    end
    self.Stats = stats
    self.Stardust.Text = "STARDUST  " .. tostring(stats.Stardust or 0)
    self.Wonder.Text = "WONDER  " .. tostring(stats.TotalWonder or 0)
    self.Pieces.Text = "PIECES  "
        .. tostring(stats.Count or 0)
        .. " / "
        .. tostring(stats.MaxBlocks or Config.MaxBlocksPerUniverse)
    self.UniverseName.Text = "UNIVERSE "
        .. tostring(stats.PlotId or self.PlotId or "?")
        .. " // "
        .. string.upper(tostring(stats.UniverseName or "Untitled Universe"))
    local lines = {}
    for _, quest in ipairs(stats.Quests or {}) do
        if not quest.Claimed then
            table.insert(
                lines,
                "• "
                    .. quest.Name
                    .. "  "
                    .. tostring(quest.Progress)
                    .. "/"
                    .. tostring(quest.Goal)
                    .. "  +"
                    .. tostring(quest.Reward)
            )
        end
    end
    if #lines == 0 then
        table.insert(lines, "All field quests complete. Keep creating!")
    end
    self.QuestList.Text = table.concat(lines, "\n")
end

function HUDController:notify(message)
    if type(message) ~= "string" then
        return
    end
    self.NoticeVersion = self.NoticeVersion + 1
    local version = self.NoticeVersion
    self.Notice.Text = message
    self.Notice.Visible = true
    task.delay(4.5, function()
        if self.NoticeVersion == version then
            self.Notice.Visible = false
        end
    end)
end

function HUDController:setFlightState(state)
    local morphed = type(state) == "table" and state.Morphed == true
    self.FlightPanel.Visible = morphed
    if morphed then
        local item = Vehicles.getItem(state.VehicleId)
        local stats = state.Stats or {}
        self.FlightTitle.Text = string.upper(tostring(item and item.Name or state.VehicleId or "Vehicle"))
            .. " // FLIGHT ENGAGED"
        self.FlightStats.Text = "SPEED "
            .. tostring(math.floor(stats.Speed or 0))
            .. "   BOOST "
            .. tostring(math.floor(stats.Boost or 0))
            .. "   MK."
            .. tostring((stats.Level or 0) + 1)
    end
end

return HUDController
