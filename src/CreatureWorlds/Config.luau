-- Config (ModuleScript)
-- Project-wide settings. Clients can read this, so never put secrets here.

local Config = {}

Config.GameName = "Creature Worlds"
Config.WorldName = "Verdant Valley"
Config.RemotesFolderName = "CreatureWorldsRemotes"
Config.DiscoveryRemoteName = "DiscoveryResult"

Config.Encounter = {
	LifetimeSeconds = 30, -- how long a wild creature stays
	RespawnDelaySeconds = 4, -- empty time before the next one appears
	HoldSeconds = 0.5, -- how long to hold the prompt
	PromptDistance = 10, -- studs
	ServerDistanceAllowance = 6, -- extra studs to forgive lag
}

-- Placeholder habitats, built by the server on a default Baseplate.
-- Weight = relative chance. Higher numbers appear more often.
Config.Habitats = {
	{
		Name = "Sunpetal Meadow",
		Position = Vector3.new(-60, 0, -40),
		Size = Vector3.new(36, 0.4, 36),
		Color = Color3.fromRGB(196, 214, 92),
		Spawns = {
			{ CreatureId = "Petalpip", Weight = 70 },
			{ CreatureId = "Mosslet", Weight = 30 },
		},
	},
	{
		Name = "Mosswood Grove",
		Position = Vector3.new(60, 0, -40),
		Size = Vector3.new(36, 0.4, 36),
		Color = Color3.fromRGB(62, 112, 62),
		Spawns = {
			{ CreatureId = "Mosslet", Weight = 65 },
			{ CreatureId = "Glowcap", Weight = 35 },
		},
	},
	{
		Name = "Crystal Brook",
		Position = Vector3.new(0, 0, -90),
		Size = Vector3.new(36, 0.4, 36),
		Color = Color3.fromRGB(96, 170, 214),
		Spawns = {
			{ CreatureId = "Brookfin", Weight = 80 },
			{ CreatureId = "Lumastag", Weight = 20 },
		},
	},
}

return Config