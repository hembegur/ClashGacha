--!strict

local RunService = game:GetService("RunService")
local ArenaGrid = require(script.Parent.Parent.Modules.ArenaGrid)
local TroopClass = require(script.Parent.Parent.Modules.TroopClass)

local TroopService = {}
TroopService.__index = TroopService

type State = {
	grid: ArenaGrid.ArenaGrid,
	template: Model,
	folder: Folder,
	troops: { TroopClass.Troop },
	heartbeat: RBXScriptConnection?,
}
type Service = typeof(setmetatable({} :: State, TroopService))

function TroopService.new(arena: Model, template: Model): Service
	local folder = Instance.new("Folder")
	folder.Name = "Troops"
	folder.Parent = arena
	return setmetatable({
		grid = ArenaGrid.new(arena),
		template = template,
		folder = folder,
		troops = {},
		heartbeat = nil,
	}, TroopService)
end

function TroopService.Spawn(self: Service, side: string, lane: string)
	if #self.troops >= 32 then
		return
	end
	local troop = TroopClass.new(self.template, self.grid, side, lane)
	troop.model.Parent = self.folder
	table.insert(self.troops, troop)
end

function TroopService.Start(self: Service)
	self.heartbeat = RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		for _, troop in self.troops do
			if troop:IsAlive() then
				troop:Step(self.troops, now, dt)
			end
		end
		for index = #self.troops, 1, -1 do
			local troop = self.troops[index]
			if not troop:IsAlive() or troop:HasArrived() then
				troop:Destroy()
				table.remove(self.troops, index)
			end
		end
	end)
end

function TroopService.Destroy(self: Service)
	if self.heartbeat then
		self.heartbeat:Disconnect()
	end
	self.folder:Destroy()
	table.clear(self.troops)
end

return TroopService
