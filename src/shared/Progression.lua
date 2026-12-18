local Progression = {}

Progression.Quests = {
    {
        Id = "FirstLight",
        Name = "First Light",
        Description = "Place 3 pieces in your universe",
        Metric = "Blocks",
        Goal = 3,
        Reward = 20,
    },
    {
        Id = "SystemBuilder",
        Name = "System Builder",
        Description = "Discover the Star System synergy",
        Metric = "Discovery",
        Discovery = "StarSystem",
        Goal = 1,
        Reward = 50,
    },
    {
        Id = "BigBang",
        Name = "Big Bang",
        Description = "Ignite your universe",
        Metric = "Ignitions",
        Goal = 1,
        Reward = 30,
    },
    {
        Id = "WorldShaper",
        Name = "World Shaper",
        Description = "Place 20 pieces in your universe",
        Metric = "Blocks",
        Goal = 20,
        Reward = 100,
    },
    {
        Id = "FirstFlight",
        Name = "First Flight",
        Description = "Morph into a vehicle and take flight",
        Metric = "Flights",
        Goal = 1,
        Reward = 25,
    },
    {
        Id = "AceEngineer",
        Name = "Ace Engineer",
        Description = "Upgrade any vehicle",
        Metric = "Upgrades",
        Goal = 1,
        Reward = 75,
    },
}

function Progression.getProgress(profile, quest)
    local value = 0
    if quest.Metric == "Blocks" then
        value = profile.TotalBlocksPlaced or 0
    elseif quest.Metric == "Ignitions" then
        value = profile.Ignitions or 0
    elseif quest.Metric == "Flights" then
        value = profile.Flights or 0
    elseif quest.Metric == "Upgrades" then
        value = profile.UpgradesPerformed or 0
    elseif quest.Metric == "Discovery" then
        value = profile.Discoveries and profile.Discoveries[quest.Discovery] and 1 or 0
    end
    return math.min(value, quest.Goal)
end

return Progression
