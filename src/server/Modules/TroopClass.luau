--!strict

local ArenaGrid = require(script.Parent.ArenaGrid)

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
	model: Model,
	humanoid: Humanoid,
	side: string,
	grid: ArenaGrid.ArenaGrid,
	position: Vector3,
	cell: Vector3,
	destination: Vector3,
	path: { Vector3 },
	goal: Vector3?,
	readyAt: number,
	nextHitAt: number,
	attacking: Humanoid?,
}
export type Troop = typeof(setmetatable({} :: State, TroopClass))

local function face(self: Troop, direction: Vector3)
	local root = self.position + Vector3.yAxis * (3 * self.model:GetScale())
	self.model:PivotTo(CFrame.lookAlong(root, direction))
end

function TroopClass.new(template: Model, grid: ArenaGrid.ArenaGrid, side: string, lane: string): Troop
	local start, destination = grid:Endpoints(side, lane)
	local model = template:Clone()
	model:ScaleTo(0.7)
	model:SetAttribute("Side", side)
	model:SetAttribute("Lane", lane)
	local humanoid = assert(model:FindFirstChildOfClass("Humanoid"))
	humanoid.MaxHealth = stats.Hitpoints
	humanoid.Health = stats.Hitpoints
	humanoid.DisplayName = side
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	humanoid.BreakJointsOnDeath = false
	humanoid.EvaluateStateMachine = false
	local root = assert(model.PrimaryPart)
	root.Anchored = true
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end
	local colors = assert(model:FindFirstChildOfClass("BodyColors"))
	colors.HeadColor3 = Color3.fromRGB(221, 224, 231)
	colors.LeftArmColor3 = colors.HeadColor3
	colors.RightArmColor3 = colors.HeadColor3
	colors.LeftLegColor3 = Color3.fromRGB(54, 60, 76)
	colors.RightLegColor3 = colors.LeftLegColor3
	colors.TorsoColor3 = if side == "North" then Color3.fromRGB(234, 87, 75) else Color3.fromRGB(58, 140, 238)

	local self: Troop = setmetatable({
		model = model,
		humanoid = humanoid,
		side = side,
		grid = grid,
		position = start,
		cell = start,
		destination = destination,
		path = {},
		goal = nil,
		readyAt = os.clock() + stats.DeployTime,
		nextHitAt = 0,
		attacking = nil,
	}, TroopClass)
	face(self, destination - start)
	return self
end

function TroopClass.IsAlive(self: Troop): boolean
	return self.model.Parent ~= nil and self.humanoid.Health > 0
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
			self.path = self.grid:Path(self.cell, goal)
			self.goal = goal
		end
		local waypoint = self.path[#self.path]
		if not waypoint then
			return
		end
		local delta = waypoint - self.position
		if delta.Magnitude - remaining > 0.00001 then
			self.position += delta.Unit * remaining
			face(self, delta)
			return
		end
		remaining -= delta.Magnitude
		self.position = waypoint
		self.cell = waypoint
		table.remove(self.path)
		face(self, delta)
	end
end

function TroopClass.Step(self: Troop, troops: { Troop }, now: number, dt: number)
	if now < self.readyAt then
		return
	end

	local target, distance = nearestEnemy(self, troops)
	if target and distance <= stats.AttackRange then
		if self.attacking ~= target.humanoid then
			self.attacking = target.humanoid
			self.nextHitAt = math.max(self.nextHitAt, now + stats.FirstHitDelay)
			if distance > 0 then
				face(self, target.position - self.position)
			end
		end
		if now >= self.nextHitAt then
			target.humanoid:TakeDamage(stats.Damage)
			self.nextHitAt = now + stats.HitInterval
		end
		return
	end

	self.attacking = nil
	advance(self, if target then target.cell else self.destination, dt)
end

function TroopClass.Destroy(self: Troop)
	self.model:Destroy()
end

return TroopClass
