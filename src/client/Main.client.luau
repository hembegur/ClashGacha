--!strict

local RunService = game:GetService("RunService")
local TroopController = require(script.Parent.Controllers.TroopController)

TroopController.Start()

if RunService:IsStudio() then
	local TroopTestController = require(script.Parent.Controllers.TroopTestController)
	TroopTestController.Start()
end
