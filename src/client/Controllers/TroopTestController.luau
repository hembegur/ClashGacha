--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Network = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("TroopNetwork"))

local TroopTestController = {}

local function tileUnderCursor(): BasePart?
	local camera = workspace.CurrentCamera
	local arena = workspace:FindFirstChild("GrayTestArena")
	if not camera or not arena then
		return nil
	end

	local mouse = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	local params = RaycastParams.new()
	params.IncludeInstances = { arena }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	if hit and hit.Normal.Y > 0.99 then
		return hit.Instance
	end
	return nil
end

function TroopTestController.Start()
	local context = Instance.new("InputContext")
	context.Name = "TroopTest"

	local function bind(key: Enum.KeyCode, side: string)
		local action = Instance.new("InputAction")
		action.Name = side .. "Cursor"
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
		action.Pressed:Connect(function()
			if UserInputService:GetFocusedTextBox() then
				return
			end
			local tile = tileUnderCursor()
			if tile then
				local heavy = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
				Network.State:FireServer("Spawn", side, tile, heavy)
			end
		end)
		action.Parent = context
	end

	bind(Enum.KeyCode.F, "North")
	bind(Enum.KeyCode.G, "South")
	context.Enabled = true
	context.Parent = ReplicatedStorage
end

return TroopTestController
