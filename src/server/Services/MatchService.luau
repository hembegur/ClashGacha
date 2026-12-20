--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local ConnectionGroup = require(ReplicatedStorage.Shared.Modules.ConnectionGroup)
local TroopService = require(script.Parent.TroopService)

local MatchService = {}
MatchService.__index = MatchService

function MatchService.new()
	local models = ReplicatedStorage.Models
	local arena = models.Maps.GrayTestArena:Clone()
	return setmetatable({
		arena = arena,
		troops = TroopService.new(arena, models.Troops.TestDummy),
		connections = ConnectionGroup.new(),
		spawnRequest = nil :: RemoteEvent?,
	}, MatchService)
end

type Match = typeof(MatchService.new())

local function enableTestSpawns(match: Match)
	local lastRequest: { [Player]: { [string]: number } } = {}
	local remote = Instance.new("RemoteEvent")
	remote.Name = "SpawnTestDummy"
	match.connections:Add(remote.OnServerEvent:Connect(function(player, side, lane)
		if (side ~= "North" and side ~= "South") or (lane ~= "Left" and lane ~= "Right") then
			return
		end

		local now = os.clock()
		local key = side .. lane
		local times = lastRequest[player] or {}
		if times[key] and now - times[key] < 0.15 then
			return
		end
		times[key] = now
		lastRequest[player] = times
		match.troops:Spawn(side, lane)
	end))
	match.connections:Add(Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end))
	match.spawnRequest = remote
	remote.Parent = ReplicatedStorage
end

function MatchService.Start(self: Match)
	self.arena.Parent = workspace
	self.troops:Start()
	if RunService:IsStudio() then
		enableTestSpawns(self)
	end
end

function MatchService.Destroy(self: Match)
	self.connections:Destroy()
	if self.spawnRequest then
		self.spawnRequest:Destroy()
	end
	self.troops:Destroy()
	self.arena:Destroy()
end

return MatchService
