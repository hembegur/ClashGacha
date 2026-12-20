--!strict

local Pathfinding = require(script.Parent.Pathfinding)

local TroopClass = {}
TroopClass.__index = TroopClass

-- Distances are in studs, times in seconds. This prototype uses ground melee only.
local stats = table.freeze({
	Hitpoints = 100,
	Damage = 25,
	HitInterval = 1,
	FirstHitDelay = 0.35,
	DeployTime = 0.5,
	MoveSpeed = 5,
	SightRange = 12,
	AttackRange = 3,
})

type State = {
	id: number,
	health: number,
	lane: string,
	facing: Vector3,
	side: string,
	pathfinder: Pathfinding.Pathfinder,
	position: Vector3,
	cell: Vector3,
	destination: Vector3,
	path: { Vector3 },
	goal: Vector3?,
	readyAt: number,
	nextHitAt: number,
	attacking: number?,
}
export type Troop = typeof(setmetatable({} :: State, TroopClass))

function TroopClass.new(
	id: number,
	pathfinder: Pathfinding.Pathfinder,
	side: string,
	lane: string,
	start: Vector3,
	destination: Vector3
): Troop
	return setmetatable({
		id = id,
		health = stats.Hitpoints,
		side = side,
		lane = lane,
		facing = if side == "North" then Vector3.zAxis else -Vector3.zAxis,
		pathfinder = pathfinder,
		position = start,
		cell = start,
		destination = destination,
		path = {},
		goal = nil,
		readyAt = os.clock() + stats.DeployTime,
		nextHitAt = 0,
		attacking = nil,
	}, TroopClass)
end

function TroopClass.Snapshot(self: Troop)
	return {
		id = self.id,
		side = self.side,
		lane = self.lane,
		health = self.health,
		maxHealth = stats.Hitpoints,
		position = self.position,
		facing = self.facing,
	}
end

function TroopClass.IsAlive(self: Troop): boolean
	return self.health > 0
end

function TroopClass.HasArrived(self: Troop): boolean
	return self.position == self.destination and self.goal == self.destination
end

local function nearestEnemy(self: Troop, troops: { Troop }): (Troop?, number)
	local closest: Troop? = nil
	local distance = stats.SightRange
	for _, other in troops do
		if other.side ~= self.side and other:IsAlive() then
			local gap = (self.position - other.position).Magnitude
			if gap <= distance then
				closest, distance = other, gap
			end
		end
	end
	return closest, distance
end

local function advance(self: Troop, goal: Vector3, dt: number)
	local remaining = stats.MoveSpeed * dt
	while remaining > 0 do
		-- Finish the current edge before rerouting, so turns stay on the grid.
		if self.goal ~= goal and self.position == self.cell then
			self.path = self.pathfinder:Path(self.cell, goal)
			self.goal = goal
		end
		local waypoint = self.path[#self.path]
		if not waypoint then
			return
		end
		local delta = waypoint - self.position
		if delta.Magnitude - remaining > 0.00001 then
			self.facing = delta.Unit
			self.position += self.facing * remaining
			return
		end
		remaining -= delta.Magnitude
		self.position = waypoint
		self.cell = waypoint
		table.remove(self.path)
		self.facing = delta.Unit
	end
end

function TroopClass.Step(self: Troop, troops: { Troop }, now: number, dt: number)
	if now < self.readyAt then
		return
	end

	local target, distance = nearestEnemy(self, troops)
	if target and distance <= stats.AttackRange then
		if self.attacking ~= target.id then
			self.attacking = target.id
			self.nextHitAt = math.max(self.nextHitAt, now + stats.FirstHitDelay)
			if distance > 0 then
				self.facing = (target.position - self.position).Unit
			end
		end
		if now >= self.nextHitAt then
			target.health = math.max(0, target.health - stats.Damage)
			self.nextHitAt = now + stats.HitInterval
		end
		return
	end

	self.attacking = nil
	advance(self, if target then target.cell else self.destination, dt)
end

return TroopClass
