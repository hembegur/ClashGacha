--!strict

local RunService = game:GetService("RunService")

if RunService:IsStudio() then
	local TroopTestController = require(script.Parent.Controllers.TroopTestController)
	TroopTestController.Start()
end
