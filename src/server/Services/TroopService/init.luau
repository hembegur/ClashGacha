--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Network = require(ReplicatedStorage.Shared.Modules.TroopNetwork)
local ArenaGrid = require(script.Parent.Parent.Modules.ArenaGrid)
local Collision = require(script.Collision)
local Pathfinding = require(script.Pathfinding)
local TroopClass = require(script.TroopClass)

local TroopService = {}
TroopService.__index = TroopService

type State = {
	grid: ArenaGrid.ArenaGrid,
	pathfinder: Pathfinding.Pathfinder,
	troops: { TroopClass.Troop },
	lastHealth: { [number]: number },
	heartbeat: RBXScriptConnection?,
}
type Service = typeof(setmetatable({} :: State, TroopService))

-- Never reuse IDs while old motion frames might still be in flight.
local nextId = 0

function TroopService.new(arena: Model): Service
	local grid = ArenaGrid.new(arena)
	return setmetatable({
		grid = grid,
		pathfinder = Pathfinding.new(grid.tileCenters, grid.pitch),
		troops = {},
		lastHealth = {},
		heartbeat = nil,
	}, TroopService)
end

function TroopService.Sync(self: Service, player: Player)
	local snapshots: { Network.Snapshot } = {}
	for _, troop in self.troops do
		table.insert(snapshots, troop:Snapshot())
	end
	Network.State:FireClient(player, "Sync", snapshots)
end

function TroopService.Spawn(self: Service, side: string, tile: Instance, weight: number?)
	local start = self.grid.tileCenters[tile]
	if not start or #self.troops >= Network.MaxTroops then
		return
	end
	local lane = self.grid:NearestLane(start)
	local _, destination = self.grid:Endpoints(side, lane)
	nextId += 1
	local troop = TroopClass.new(nextId, self.pathfinder, side, lane, start, destination, weight)
	table.insert(self.troops, troop)
	-- Deployments can start fully overlapped, unlike a normal movement step.
	Collision.Resolve(self.troops, 24)
	self.lastHealth[troop.id] = troop.health
	Network.State:FireAllClients("Spawn", troop:Snapshot())
end

local function simulate(self: Service, now: number, dt: number)
	for _, troop in self.troops do
		if troop:IsAlive() then
			troop:Step(self.troops, now, dt)
		end
	end
	for index = #self.troops, 1, -1 do
		local troop = self.troops[index]
		if not troop:IsAlive() or troop:HasArrived() then
			table.remove(self.troops, index)
			self.lastHealth[troop.id] = nil
			Network.State:FireAllClients("Remove", troop.id)
		elseif self.lastHealth[troop.id] ~= troop.health then
			self.lastHealth[troop.id] = troop.health
			Network.State:FireAllClients("Health", troop.id, troop.health)
		end
	end
	Collision.Resolve(self.troops)
end

function TroopService.Start(self: Service)
	local elapsed = 0
	self.heartbeat = RunService.Heartbeat:Connect(function(dt)
		-- Bound movement between contact checks even after a slow frame.
		local now = os.clock()
		local duration = math.min(dt, 0.25)
		local steps = math.max(1, math.ceil(duration * 30))
		local step = duration / steps
		for i = 1, steps do
			simulate(self, now - (steps - i) * step, step)
		end

		elapsed += dt
		if elapsed >= Network.UpdateInterval then
			elapsed %= Network.UpdateInterval
			if #self.troops > 0 then
				Network.SendPositions(self.troops)
			end
		end
	end)
end

function TroopService.Destroy(self: Service)
	if self.heartbeat then
		self.heartbeat:Disconnect()
	end
	table.clear(self.troops)
	table.clear(self.lastHealth)
	Network.State:FireAllClients("Sync", {})
end

return TroopService
