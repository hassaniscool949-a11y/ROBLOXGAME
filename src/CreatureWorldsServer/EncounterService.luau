-- EncounterService (ModuleScript)
-- Builds the habitats, spawns wild creatures and validates discoveries.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local sharedFolder = ReplicatedStorage:WaitForChild("CreatureWorlds")
local Config = require(sharedFolder:WaitForChild("Config"))
local CreatureData = require(sharedFolder:WaitForChild("CreatureData"))
local DiscoveryService = require(script.Parent:WaitForChild("DiscoveryService"))

local EncounterService = {}

local random = Random.new()

local function makePart(name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	return part
end

local function addLabel(part: BasePart, text: string, heightAbove: number)
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(180, 40)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, heightAbove, 0)
	billboard.MaxDistance = 150

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = billboard

	billboard.Parent = part
end

local function pickCreature(spawns): string
	local total = 0
	for _, entry in spawns do
		total += entry.Weight
	end

	local roll = random:NextNumber(0, total)
	for _, entry in spawns do
		roll -= entry.Weight
		if roll <= 0 then
			return entry.CreatureId
		end
	end
	return spawns[#spawns].CreatureId
end

local function isCloseEnough(player: Player, part: BasePart): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return false
	end

	local limit = Config.Encounter.PromptDistance + Config.Encounter.ServerDistanceAllowance
	return (root.Position - part.Position).Magnitude <= limit
end

local function spawnEncounter(habitat, folder: Folder, remote: RemoteEvent)
	local creatureId = pickCreature(habitat.Spawns)
	local creature = CreatureData[creatureId]

	-- Random spot inside the habitat, away from the edges
	local offset = Vector3.new(
		random:NextNumber(-habitat.Size.X / 3, habitat.Size.X / 3),
		2,
		random:NextNumber(-habitat.Size.Z / 3, habitat.Size.Z / 3)
	)

	local body = makePart(creatureId, Vector3.new(3, 3, 3), habitat.Position + offset, creature.Color)
	body.Shape = Enum.PartType.Ball
	body.CanCollide = false
	addLabel(body, "Wild " .. creature.Name, 3)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Discover"
	prompt.ObjectText = creature.Name
	prompt.HoldDuration = Config.Encounter.HoldSeconds
	prompt.MaxActivationDistance = Config.Encounter.PromptDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = body

	-- Each player can record this particular creature only once.
	-- It stays put so other players can discover it too.
	local claimed = {}

	-- Triggered runs on the server, so the client never tells us
	-- which creature it found or what it earned.
	prompt.Triggered:Connect(function(player)
		if claimed[player] or not isCloseEnough(player, body) then
			return
		end
		claimed[player] = true

		local isNew, timesSeen, discoveredCount = DiscoveryService.Record(player, creatureId)
		remote:FireClient(player, {
			CreatureId = creatureId,
			IsNew = isNew,
			TimesSeen = timesSeen,
			DiscoveredCount = discoveredCount,
		})
	end)

	body.Parent = folder
	return body
end

function EncounterService.Start(remote: RemoteEvent)
	local world = Instance.new("Folder")
	world.Name = "VerdantValley"
	world.Parent = Workspace

	for _, habitat in Config.Habitats do
		-- Catch typos in Config straight away
		for _, entry in habitat.Spawns do
			assert(CreatureData[entry.CreatureId], "Unknown creature in Config: " .. entry.CreatureId)
		end

		local folder = Instance.new("Folder")
		folder.Name = habitat.Name
		folder.Parent = world

		local ground = makePart("Ground", habitat.Size, habitat.Position + Vector3.new(0, 0.2, 0), habitat.Color)
		ground.Material = Enum.Material.Grass
		addLabel(ground, habitat.Name, 12)
		ground.Parent = folder

		task.spawn(function()
			while true do
				local body = spawnEncounter(habitat, folder, remote)
				task.wait(Config.Encounter.LifetimeSeconds)
				body:Destroy()
				task.wait(Config.Encounter.RespawnDelaySeconds)
			end
		end)
	end
end

return EncounterService