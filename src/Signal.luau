--!strict
-- Signal: a tiny event class used by every Veyra control (`control.Changed`, etc).

local Signal = {}
Signal.__index = Signal

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

type ConnectionInternal = {
	Connected: boolean,
	Disconnect: (self: ConnectionInternal) -> (),
	_handler: (...any) -> (),
	_signal: any,
}

export type Signal = {
	Connect: (self: Signal, handler: (...any) -> ()) -> Connection,
	Once: (self: Signal, handler: (...any) -> ()) -> Connection,
	Fire: (self: Signal, ...any) -> (),
	Destroy: (self: Signal) -> (),
}

local function disconnect(self: any)
	if not self.Connected then
		return
	end
	self.Connected = false
	local list: { ConnectionInternal } = self._signal._connections
	local index = table.find(list, self)
	if index then
		table.remove(list, index)
	end
end

function Signal.new(): Signal
	local self = setmetatable({
		_connections = {} :: { ConnectionInternal },
	}, Signal)
	return (self :: any) :: Signal
end

function Signal.Connect(self: any, handler: (...any) -> ()): Connection
	local connection: ConnectionInternal = {
		Connected = true,
		Disconnect = disconnect,
		_handler = handler,
		_signal = self,
	}
	table.insert(self._connections, connection)
	return (connection :: any) :: Connection
end

function Signal.Once(self: any, handler: (...any) -> ()): Connection
	local connection: Connection
	connection = Signal.Connect(self, function(...)
		connection:Disconnect()
		handler(...)
	end)
	return connection
end

function Signal.Fire(self: any, ...: any)
	-- Iterate over a snapshot so handlers may disconnect themselves safely.
	local snapshot = table.clone(self._connections)
	for _, connection in snapshot do
		if connection.Connected then
			task.spawn(connection._handler, ...)
		end
	end
end

function Signal.Destroy(self: any)
	for _, connection in table.clone(self._connections) do
		connection.Connected = false
	end
	table.clear(self._connections)
end

return Signal
