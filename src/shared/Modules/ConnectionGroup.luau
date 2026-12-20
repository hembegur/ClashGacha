--!strict

local ConnectionGroup = {}
ConnectionGroup.__index = ConnectionGroup

type State = {
	_connections: { RBXScriptConnection },
	_destroyed: boolean,
}

export type ConnectionGroup = typeof(setmetatable({} :: State, ConnectionGroup))

function ConnectionGroup.new(): ConnectionGroup
	return setmetatable({
		_connections = {},
		_destroyed = false,
	}, ConnectionGroup)
end

function ConnectionGroup.Add(self: ConnectionGroup, connection: RBXScriptConnection)
	if self._destroyed then
		connection:Disconnect()
		return
	end

	table.insert(self._connections, connection)
end

function ConnectionGroup.Destroy(self: ConnectionGroup)
	self._destroyed = true

	for _, connection in self._connections do
		connection:Disconnect()
	end

	table.clear(self._connections)
end

return ConnectionGroup
