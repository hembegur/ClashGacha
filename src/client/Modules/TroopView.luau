--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Network = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("TroopNetwork"))
local models = ReplicatedStorage:WaitForChild("Models")
local template = models:WaitForChild("Troops"):WaitForChild("TestDummy") :: Model

local TroopView = {}
TroopView.__index = TroopView

local SCALE = 0.7
local ROOT_OFFSET = Vector3.yAxis * (3 * SCALE)

type State = {
	model: Model,
	humanoid: Humanoid,
	from: CFrame,
	target: CFrame,
	progress: number,
}
export type View = typeof(setmetatable({} :: State, TroopView))

function TroopView.new(snapshot: Network.Snapshot, folder: Folder): View
	local model = template:Clone()
	model:ScaleTo(SCALE)
	model:SetAttribute("TroopId", snapshot.id)
	model:SetAttribute("Side", snapshot.side)
	model:SetAttribute("Lane", snapshot.lane)
	model:SetAttribute("Weight", snapshot.weight)
	local humanoid = assert(model:FindFirstChildOfClass("Humanoid"), "TestDummy is missing its Humanoid")
	humanoid.MaxHealth = snapshot.maxHealth
	humanoid.Health = snapshot.health
	humanoid.DisplayName = snapshot.side
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	humanoid.BreakJointsOnDeath = false
	humanoid.EvaluateStateMachine = false
	local root = assert(model.PrimaryPart, "TestDummy needs a PrimaryPart")
	root.Anchored = true
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
	local colors = assert(model:FindFirstChildOfClass("BodyColors"), "TestDummy is missing its BodyColors")
	colors.HeadColor3 = Color3.fromRGB(221, 224, 231)
	colors.LeftArmColor3 = colors.HeadColor3
	colors.RightArmColor3 = colors.HeadColor3
	colors.LeftLegColor3 = Color3.fromRGB(54, 60, 76)
	colors.RightLegColor3 = colors.LeftLegColor3
	colors.TorsoColor3 = if snapshot.side == "North" then Color3.fromRGB(234, 87, 75) else Color3.fromRGB(58, 140, 238)

	local pose = CFrame.lookAlong(snapshot.position + ROOT_OFFSET, snapshot.facing)
	model:PivotTo(pose)
	model.Parent = folder
	return setmetatable({
		model = model,
		humanoid = humanoid,
		from = pose,
		target = pose,
		progress = 1,
	}, TroopView)
end

function TroopView.SetTarget(self: View, pose: CFrame)
	local target = pose + ROOT_OFFSET
	if target ~= self.target then
		self.from = self.model:GetPivot()
		self.target = target
		self.progress = 0
	end
end

function TroopView.Render(self: View, dt: number)
	if self.progress < 1 then
		self.progress = math.min(1, self.progress + dt / Network.UpdateInterval)
		self.model:PivotTo(self.from:Lerp(self.target, self.progress))
	end
end

function TroopView.Destroy(self: View)
	self.model:Destroy()
end

return TroopView
