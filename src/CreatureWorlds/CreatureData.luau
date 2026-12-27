-- CreatureData (ModuleScript)
-- The five creatures of Verdant Valley. Keys are permanent IDs: once player
-- data is saved, do not rename them (changing Name is fine).

local CreatureData = {
	Petalpip = {
		Name = "Petalpip",
		Rarity = "Common",
		Color = Color3.fromRGB(255, 150, 190),
		Description = "A tiny hopper that wears a fresh blossom as a hat.",
	},
	Mosslet = {
		Name = "Mosslet",
		Rarity = "Common",
		Color = Color3.fromRGB(110, 170, 70),
		Description = "A sleepy round creature often mistaken for a mossy stone.",
	},
	Brookfin = {
		Name = "Brookfin",
		Rarity = "Uncommon",
		Color = Color3.fromRGB(60, 200, 220),
		Description = "It skims over streams, leaving a trail of bubbles.",
	},
	Glowcap = {
		Name = "Glowcap",
		Rarity = "Uncommon",
		Color = Color3.fromRGB(255, 190, 70),
		Description = "Its mushroom crown lights up the darkest roots.",
	},
	Lumastag = {
		Name = "Lumastag",
		Rarity = "Rare",
		Color = Color3.fromRGB(200, 160, 255),
		Description = "A shy young stag with antlers that catch the moonlight.",
	},
}

return CreatureData