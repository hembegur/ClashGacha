--!strict

-- Nodes are tile centers at walking height. The recessed channel has no nodes.
local ArenaGrid = {}
ArenaGrid.__index = ArenaGrid

type Neighbors = { [Vector3]: { Vector3 } }
type State = {
	neighbors: Neighbors,
	lanes: { [string]: number },
	northZ: number,
	southZ: number,
	height: number,
}
export type ArenaGrid = typeof(setmetatable({} :: State, ArenaGrid))

function ArenaGrid.new(arena: Model): ArenaGrid
	local pitch = arena:GetAttribute("TileSizeStuds")
	local neighbors: Neighbors = {}
	local northZ, southZ = math.huge, -math.huge
	local height = 0
	local lanes: { [string]: number } = {}

	for _, name in { "NorthBank", "SouthBank", "LeftBridge", "RightBridge" } do
		local section = assert(arena:FindFirstChild(name), "Missing arena section " .. name)
		local minX, maxX = math.huge, -math.huge
		for _, tile in section:GetChildren() do
			if tile:IsA("BasePart") then
				local center = tile.Position + Vector3.yAxis * (tile.Size.Y / 2)
				height = center.Y
				neighbors[center] = {}
				northZ = math.min(northZ, center.Z)
				southZ = math.max(southZ, center.Z)
				minX = math.min(minX, center.X)
				maxX = math.max(maxX, center.X)
			end
		end
		if name == "LeftBridge" or name == "RightBridge" then
			lanes[name] = (minX + maxX) / 2
		end
	end

	local directions = { Vector3.zAxis, -Vector3.zAxis, Vector3.xAxis, -Vector3.xAxis }
	for center, adjacent in neighbors do
		for _, direction in directions do
			local nextCenter = center + direction * pitch
			if neighbors[nextCenter] then
				table.insert(adjacent, nextCenter)
			end
		end
	end

	return setmetatable({
		neighbors = neighbors,
		lanes = lanes,
		northZ = northZ + 3 * pitch,
		southZ = southZ - 3 * pitch,
		height = height,
	}, ArenaGrid)
end

function ArenaGrid.Endpoints(self: ArenaGrid, side: string, lane: string): (Vector3, Vector3)
	local x = self.lanes[lane .. "Bridge"]
	local north = Vector3.new(x, self.height, self.northZ)
	local south = Vector3.new(x, self.height, self.southZ)
	assert(self.neighbors[north] and self.neighbors[south], "Missing lane endpoints")
	if side == "North" then
		return north, south
	end
	return south, north
end

-- Equal-length edges allow breadth-first search. Pop waypoints from the end.
function ArenaGrid.Path(self: ArenaGrid, start: Vector3, goal: Vector3): { Vector3 }
	local queue = { start }
	local previous = { [start] = start }
	local head = 1
	while head <= #queue and not previous[goal] do
		local current = queue[head]
		head += 1
		for _, neighbor in self.neighbors[current] do
			if not previous[neighbor] then
				previous[neighbor] = current
				table.insert(queue, neighbor)
			end
		end
	end

	local path = {}
	if previous[goal] then
		local node = goal
		while node ~= start do
			table.insert(path, node)
			node = previous[node]
		end
	end
	return path
end

return ArenaGrid
