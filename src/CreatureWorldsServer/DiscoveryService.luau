-- DiscoveryService (ModuleScript)
-- Server-only record of what each player has discovered.
-- NOTE: stored in memory only. Saving will be added in a later step.

local Players = game:GetService("Players")

local DiscoveryService = {}

local records = {} -- [Player] = { [creatureId] = timesSeen }

Players.PlayerRemoving:Connect(function(player)
	records[player] = nil
end)

-- Returns isNew, timesSeen, discoveredCount
function DiscoveryService.Record(player: Player, creatureId: string): (boolean, number, number)
	local journal = records[player]
	if not journal then
		journal = {}
		records[player] = journal
	end

	local isNew = journal[creatureId] == nil
	journal[creatureId] = (journal[creatureId] or 0) + 1

	local discoveredCount = 0
	for _ in journal do
		discoveredCount += 1
	end

	return isNew, journal[creatureId], discoveredCount
end

return DiscoveryService