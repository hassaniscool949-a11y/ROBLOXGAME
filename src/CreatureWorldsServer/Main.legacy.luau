-- Main (Script)
-- The single server entry point. Creates remotes and starts services.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local sharedFolder = ReplicatedStorage:WaitForChild("CreatureWorlds")
local Config = require(sharedFolder:WaitForChild("Config"))
local EncounterService = require(script.Parent:WaitForChild("EncounterService"))

local remotes = Instance.new("Folder")
remotes.Name = Config.RemotesFolderName

-- Server -> client only. The server never listens to this remote.
local discoveryResult = Instance.new("RemoteEvent")
discoveryResult.Name = Config.DiscoveryRemoteName
discoveryResult.Parent = remotes

remotes.Parent = ReplicatedStorage

EncounterService.Start(discoveryResult)

print(`[{Config.GameName}] Server started: {Config.WorldName}`)