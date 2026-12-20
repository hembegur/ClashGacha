--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local TroopTestController = {}

function TroopTestController.Start()
	local spawnRequest = ReplicatedStorage:WaitForChild("SpawnTestDummy") :: RemoteEvent
	local context = Instance.new("InputContext")
	context.Name = "TroopTest"

	local function bind(key: Enum.KeyCode, side: string, lane: string)
		local action = Instance.new("InputAction")
		action.Name = side .. lane
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
		action.Pressed:Connect(function()
			if not UserInputService:GetFocusedTextBox() then
				spawnRequest:FireServer(side, lane)
			end
		end)
		action.Parent = context
	end

	bind(Enum.KeyCode.Q, "North", "Left")
	bind(Enum.KeyCode.E, "North", "Right")
	bind(Enum.KeyCode.Z, "South", "Left")
	bind(Enum.KeyCode.C, "South", "Right")
	context.Enabled = true
	context.Parent = ReplicatedStorage
end

return TroopTestController
