--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local ConnectionGroup = require(ReplicatedStorage.Shared.Modules.ConnectionGroup)
local Network = require(ReplicatedStorage.Shared.Modules.TroopNetwork)
local TroopService = require(script.Parent.TroopService)

local MatchService = {}
MatchService.__index = MatchService

function MatchService.new()
	local models = ReplicatedStorage.Models
	local arena = models.Maps.GrayTestArena:Clone()
	return setmetatable({
		arena = arena,
		troops = TroopService.new(arena),
		connections = ConnectionGroup.new(),
	}, MatchService)
end

type Match = typeof(MatchService.new())

function MatchService.Start(self: Match)
	self.arena.Parent = workspace
	self.troops:Start()

	local lastRequest: { [Player]: { [string]: number } } = {}
	self.connections:Add(Network.State.OnServerEvent:Connect(function(player, request, side, tile, heavy)
		local times: { [string]: number } = lastRequest[player] or {}
		local now = os.clock()
		if request == "Ready" then
			if not times.Ready or now - times.Ready >= 1 then
				times.Ready = now
				lastRequest[player] = times
				self.troops:Sync(player)
			end
			return
		end
		if not RunService:IsStudio() or request ~= "Spawn" or typeof(tile) ~= "Instance" then
			return
		end
		if side ~= "North" and side ~= "South" then
			return
		end
		if times[side] and now - times[side] < 0.15 then
			return
		end
		times[side] = now
		lastRequest[player] = times
		self.troops:Spawn(side, tile, if heavy == true then 3 else nil)
	end))
	self.connections:Add(Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end))
end

function MatchService.Destroy(self: Match)
	self.connections:Destroy()
	self.troops:Destroy()
	self.arena:Destroy()
end

return MatchService
