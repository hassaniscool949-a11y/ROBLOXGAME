-- DiscoveryUI (LocalScript)
-- Display only: shows what the server says was discovered.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local sharedFolder = ReplicatedStorage:WaitForChild("CreatureWorlds")
local Config = require(sharedFolder:WaitForChild("Config"))
local CreatureData = require(sharedFolder:WaitForChild("CreatureData"))

local remote = ReplicatedStorage:WaitForChild(Config.RemotesFolderName):WaitForChild(Config.DiscoveryRemoteName)

local player = Players.LocalPlayer

local totalCreatures = 0
for _ in CreatureData do
	totalCreatures += 1
end

local gui = Instance.new("ScreenGui")
gui.Name = "DiscoveryUI"
gui.ResetOnSpawn = false

local function makeLabel(name: string, size: UDim2, position: UDim2, maxSize: Vector2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Size = size
	label.Position = position
	label.BackgroundColor3 = Color3.fromRGB(28, 42, 34)
	label.BackgroundTransparency = 0.1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.TextWrapped = true

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = label

	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = maxSize
	limit.Parent = label

	label.Parent = gui
	return label
end

local counter = makeLabel("Counter", UDim2.new(0.5, 0, 0, 36), UDim2.new(0.5, 0, 0, 8), Vector2.new(220, 36))
counter.Text = `Journal: 0/{totalCreatures}`

local popup = makeLabel("Popup", UDim2.new(0.85, 0, 0, 110), UDim2.new(0.5, 0, 0.18, 0), Vector2.new(420, 110))
popup.Visible = false

gui.Parent = player:WaitForChild("PlayerGui")

local popupNumber = 0

remote.OnClientEvent:Connect(function(result)
	local creature = CreatureData[result.CreatureId]
	if not creature then
		return
	end

	counter.Text = `Journal: {result.DiscoveredCount}/{totalCreatures}`

	local headline = if result.IsNew then "New discovery!" else `Seen again (x{result.TimesSeen})`
	popup.Text = `{headline}\n{creature.Name} ({creature.Rarity})\n{creature.Description}`
	popup.TextColor3 = creature.Color
	popup.Visible = true

	-- Only the newest popup is allowed to hide the box
	popupNumber += 1
	local thisPopup = popupNumber
	task.delay(4, function()
		if thisPopup == popupNumber then
			popup.Visible = false
		end
	end)
end)