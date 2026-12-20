--!strict

local RunService = game:GetService("RunService")

if RunService:IsServer() then
	local state = Instance.new("RemoteEvent")
	state.Name = "State"
	state.Parent = script
	local motion = Instance.new("UnreliableRemoteEvent")
	motion.Name = "Motion"
	motion.Parent = script
end

local TroopNetwork = {
	State = script:WaitForChild("State") :: RemoteEvent,
	Motion = script:WaitForChild("Motion") :: UnreliableRemoteEvent,
	UpdateInterval = 1 / 15,
	MaxTroops = 32,
}

export type Snapshot = {
	id: number,
	side: string,
	lane: string,
	health: number,
	weight: number,
	maxHealth: number,
	position: Vector3,
	facing: Vector3,
}

-- One full frame fits in a single unreliable message (32 x 20 = 640 bytes).
-- Each record is a u32 ID, three f32 coordinates, and a f32 yaw in radians.
local RECORD_SIZE = 20
local sequence = 0

type Pose = { read id: number, read position: Vector3, read facing: Vector3 }

function TroopNetwork.SendPositions(troops: { read [number]: Pose })
	local frame = buffer.create(#troops * RECORD_SIZE)
	for index, troop in troops do
		local offset = (index - 1) * RECORD_SIZE
		local position = troop.position
		buffer.writeu32(frame, offset, troop.id)
		buffer.writef32(frame, offset + 4, position.X)
		buffer.writef32(frame, offset + 8, position.Y)
		buffer.writef32(frame, offset + 12, position.Z)
		buffer.writef32(frame, offset + 16, math.atan2(-troop.facing.X, -troop.facing.Z))
	end
	sequence += 1
	TroopNetwork.Motion:FireAllClients(sequence, frame)
end

function TroopNetwork.ReadPositions(frame: buffer, apply: (number, CFrame) -> ())
	for offset = 0, buffer.len(frame) - RECORD_SIZE, RECORD_SIZE do
		local id = buffer.readu32(frame, offset)
		local position = Vector3.new(
			buffer.readf32(frame, offset + 4),
			buffer.readf32(frame, offset + 8),
			buffer.readf32(frame, offset + 12)
		)
		local yaw = buffer.readf32(frame, offset + 16)
		apply(id, CFrame.new(position) * CFrame.Angles(0, yaw, 0))
	end
end

return TroopNetwork
