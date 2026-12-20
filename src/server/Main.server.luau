--!strict

local MatchService = require(script.Parent.Services.MatchService)

local match = MatchService.new()
match:Start()

game:BindToClose(function()
	match:Destroy()
end)
