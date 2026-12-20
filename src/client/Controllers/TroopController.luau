--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Network = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("TroopNetwork"))
local TroopView = require(script.Parent.Parent.Modules.TroopView)

local TroopController = {}

function TroopController.Start()
	local folder = Instance.new("Folder")
	folder.Name = "Troops"
	folder.Parent = workspace
	local views: { [number]: TroopView.View } = {}

	local function spawnView(snapshot: Network.Snapshot)
		views[snapshot.id] = TroopView.new(snapshot, folder)
	end

	Network.State.OnClientEvent:Connect(function(event, data, health)
		if event == "Sync" then
			for _, view in views do
				view:Destroy()
			end
			table.clear(views)
			for _, snapshot in data do
				spawnView(snapshot)
			end
		elseif event == "Spawn" then
			spawnView(data)
		elseif event == "Health" and views[data] then
			views[data].humanoid.Health = health
		elseif event == "Remove" and views[data] then
			views[data]:Destroy()
			views[data] = nil
		end
	end)

	local function applyPose(id: number, pose: CFrame)
		-- Motion can arrive before Spawn or after Remove.
		local view = views[id]
		if view then
			view:SetTarget(pose)
		end
	end

	local lastSequence = 0
	local frames, bytes, elapsed = 0, 0, 0
	local studio = RunService:IsStudio()
	Network.Motion.OnClientEvent:Connect(function(sequence: number, frame: buffer)
		if sequence <= lastSequence then
			return
		end
		lastSequence = sequence
		Network.ReadPositions(frame, applyPose)
		if studio then
			frames += 1
			bytes += buffer.len(frame)
		end
	end)

	RunService.PreRender:Connect(function(dt)
		for _, view in views do
			view:Render(dt)
		end
		if studio then
			elapsed += dt
			if elapsed >= 1 then
				folder:SetAttribute("MotionUpdatesPerSecond", math.round(frames / elapsed))
				folder:SetAttribute("MotionBufferBytesPerSecond", math.round(bytes / elapsed))
				frames, bytes, elapsed = 0, 0, 0
			end
		end
	end)

	Network.State:FireServer("Ready")
end

return TroopController
