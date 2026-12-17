--!strict
-- Maid: collects connections / instances / functions and cleans them all at once.

local Maid = {}
Maid.__index = Maid

export type Maid = {
	Give: (self: Maid, task: any) -> any,
	Clean: (self: Maid) -> (),
	Destroy: (self: Maid) -> (),
}

function Maid.new(): Maid
	return (setmetatable({ _tasks = {} :: { any } }, Maid) :: any) :: Maid
end

local function cleanTask(item: any)
	local itemType = typeof(item)
	if itemType == "RBXScriptConnection" then
		item:Disconnect()
	elseif itemType == "Instance" then
		item:Destroy()
	elseif itemType == "function" then
		item()
	elseif itemType == "table" then
		if type(item.Disconnect) == "function" then
			item:Disconnect()
		elseif type(item.Destroy) == "function" then
			item:Destroy()
		end
	end
end

function Maid.Give(self: any, item: any): any
	table.insert(self._tasks, item)
	return item
end

function Maid.Clean(self: any)
	local tasks: { any } = self._tasks
	self._tasks = {}
	for _, item in tasks do
		cleanTask(item)
	end
end

function Maid.Destroy(self: any)
	Maid.Clean(self)
end

return Maid
