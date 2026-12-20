--!strict

-- Nodes are tile centers at walking height. The recessed channel has no nodes.
local ArenaGrid = {}
ArenaGrid.__index = ArenaGrid

type State = {
	pitch: number,
	tileCenters: { [Instance]: Vector3 },
	lanes: { [string]: number },
	northZ: number,
	southZ: number,
	height: number,
}
export type ArenaGrid = typeof(setmetatable({} :: State, ArenaGrid))

function ArenaGrid.new(arena: Model): ArenaGrid
	local pitch = arena:GetAttribute("TileSizeStuds")
	assert(type(pitch) == "number" and pitch > 0, "Invalid tile size")
	local tileCenters: { [Instance]: Vector3 } = {}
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
				tileCenters[tile] = center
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

	return setmetatable({
		pitch = pitch,
		tileCenters = tileCenters,
		lanes = lanes,
		northZ = northZ + 3 * pitch,
		southZ = southZ - 3 * pitch,
		height = height,
	}, ArenaGrid)
end

function ArenaGrid.NearestLane(self: ArenaGrid, position: Vector3): string
	local left = math.abs(position.X - self.lanes.LeftBridge)
	local right = math.abs(position.X - self.lanes.RightBridge)
	return if left <= right then "Left" else "Right"
end

function ArenaGrid.Endpoints(self: ArenaGrid, side: string, lane: string): (Vector3, Vector3)
	local x = self.lanes[lane .. "Bridge"]
	local north = Vector3.new(x, self.height, self.northZ)
	local south = Vector3.new(x, self.height, self.southZ)
	if side == "North" then
		return north, south
	end
	return south, north
end

return ArenaGrid
