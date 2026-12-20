--!strict

local Pathfinding = {}
Pathfinding.__index = Pathfinding

type Graph = { [Vector3]: { Vector3 } }
export type Pathfinder = typeof(setmetatable({ neighbors = {} :: Graph }, Pathfinding))

function Pathfinding.new(tileCenters: { [Instance]: Vector3 }, pitch: number): Pathfinder
	local neighbors: Graph = {}
	for _, center in tileCenters do
		neighbors[center] = {}
	end

	-- Both flanking tiles must be walkable to cross a diagonal at a bridge edge.
	for center, adjacent in neighbors do
		for x = -1, 1 do
			for z = -1, 1 do
				local dx = Vector3.xAxis * (x * pitch)
				local dz = Vector3.zAxis * (z * pitch)
				local nextCenter = center + dx + dz
				if nextCenter ~= center and neighbors[nextCenter] and neighbors[center + dx] and neighbors[center + dz] then
					table.insert(adjacent, nextCenter)
				end
			end
		end
	end
	return setmetatable({ neighbors = neighbors }, Pathfinding)
end

-- A* in studs. Diagonal edges cost their actual length, just as in movement.
function Pathfinding.Path(self: Pathfinder, start: Vector3, goal: Vector3): { Vector3 }
	local frontier = { [start] = 0 }
	local costs = { [start] = 0 }
	local previous: { [Vector3]: Vector3 } = {}

	while next(frontier) do
		local current = start
		local best = math.huge
		for node, estimate in frontier do
			if estimate < best then
				current, best = node, estimate
			end
		end
		if current == goal then
			-- The troop consumes waypoints from the end of the array.
			local path = {}
			while current ~= start do
				table.insert(path, current)
				current = previous[current]
			end
			return path
		end

		frontier[current] = nil
		for _, neighbor in self.neighbors[current] do
			local cost = costs[current] + (neighbor - current).Magnitude
			if cost < (costs[neighbor] or math.huge) then
				previous[neighbor] = current
				costs[neighbor] = cost
				frontier[neighbor] = cost + (goal - neighbor).Magnitude
			end
		end
	end
	return {}
end

return Pathfinding
