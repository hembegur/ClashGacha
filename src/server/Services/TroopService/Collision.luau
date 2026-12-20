--!strict

local TroopClass = require(script.Parent.TroopClass)
type Troop = TroopClass.Troop

local Collision = {}
local TOLERANCE = 0.001
local GOLDEN_ANGLE = math.pi * (3 - math.sqrt(5))

local function contactNormal(a: Troop, b: Troop, delta: Vector3, distance: number): Vector3
	if distance > 0.0001 then
		return delta / distance
	end
	-- Same-tile deployments have no separation vector. Put opponents on
	-- their own sides and fan allies out in a repeatable direction.
	if a.side ~= b.side then
		return if a.side == "North" then Vector3.zAxis else -Vector3.zAxis
	end
	local angle = (a.id + b.id) * GOLDEN_ANGLE
	return Vector3.new(math.cos(angle), 0, math.sin(angle))
end

local function separate(a: Troop, b: Troop): boolean
	local delta = b.position - a.position
	local distance = delta.Magnitude
	local overlap = a.radius + b.radius - distance
	if overlap <= TOLERANCE then
		return false
	end

	local normal = contactNormal(a, b, delta, distance)
	-- Share the displacement inversely by weight. If a wall absorbs part
	-- of one body's share, let the other body take up the remaining space.
	local aShare = overlap * b.weight / (a.weight + b.weight)
	local before = a.position
	a:Move(-normal * aShare)
	local moved = (before - a.position):Dot(normal)
	local bShare = overlap - moved
	before = b.position
	b:Move(normal * bShare)
	local remaining = bShare - (b.position - before):Dot(normal)
	if remaining > TOLERANCE then
		a:Move(-normal * remaining)
	end
	return true
end

function Collision.Resolve(troops: { Troop }, maxPasses: number?)
	-- Revisit contacts to propagate pushes through a crowd.
	for _ = 1, maxPasses or 6 do
		local changed = false
		for index, a in troops do
			for other = index + 1, #troops do
				if separate(a, troops[other]) then
					changed = true
				end
			end
		end
		if not changed then
			break
		end
	end
end

return Collision
