local Config = {
    GameName = "Build a Universe",
    Tagline = "Imagine it. Build it. Bring it to life.",
    GuideName = "Nova",
    SaveName = "BuildAUniverse_V1",
    GridSize = 4,
    UniverseCount = 6,
    UniverseRadius = 170,
    PlotSize = Vector3.new(56, 2, 56),
    MaxBlocksPerUniverse = 80,
    BuildHeight = 48,
    PlaceCooldown = 0.12,
    IgniteCooldown = 45,
    TravelCooldown = 3,
    AutosaveInterval = 60,
    MaxUniverseNameLength = 24,
}

Config.RemoteNames = {
    PlaceBlock = "PlaceBlock",
    RemoveBlock = "RemoveBlock",
    UndoLast = "UndoLast",
    IgniteUniverse = "IgniteUniverse",
    RenameUniverse = "RenameUniverse",
    TravelRequest = "TravelRequest",
    PlotAssigned = "PlotAssigned",
    StatsUpdated = "StatsUpdated",
    Effect = "Effect",
    Notify = "Notify",
    ClientReady = "ClientReady",
    VehicleAction = "VehicleAction",
    VehicleState = "VehicleState",
    FlightInput = "FlightInput",
}

Config.MaterialAssets = {
    NebulaRock = { Color = 0, Normal = 0, Roughness = 0, Metalness = 0 },
    StarMetal = { Color = 0, Normal = 0, Roughness = 0, Metalness = 0 },
    PlanetSurface = { Color = 0, Normal = 0, Roughness = 0, Metalness = 0 },
}

return Config
