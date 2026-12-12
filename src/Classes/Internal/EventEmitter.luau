local baseClass = require(script.Parent.BaseClass)
local connection = require(script.Parent.Connection)

local eventEmitter = {}
eventEmitter.__index = eventEmitter

local function getEvent(events, name)
	if not events[name] then
		events[name] = {
			Functions = {},
			Threads = {},
			LastId = 0,
		}
	end

	return events[name]
end

local function cleanTrace(trace)
	local result = {}
	for line in trace:gmatch("[^\n]+") do
		if not line:find("Internal.EventEmitter") then
			table.insert(result, line)
		end
	end

	return table.concat(result, "\n")
end

local function errorHandler(err)
	-- The whole message. It was cut at its first colon to leave out the place it comes from, and
	-- that lost the messages that have no place and a part of the ones that have a colon. What is
	-- not a message could not be shown at all
	local trace = debug.traceback(tostring(err))
	return cleanTrace(trace)
end

function eventEmitter.new(): EventEmitter
	local self = baseClass.new()
	self:SetClassName(script.Name)
	self.EventsStorage = {}

	return setmetatable(self, eventEmitter)
end

--[[={
	@desc Executes the provided function when the specified event gets fired
	@link Connection.md
}=]]

function eventEmitter:On(name: string, callback: (...any) -> ...any): Connection
	local event = getEvent(self.EventsStorage, name)

	-- Never the id of a listener that is gone. Its connection can still be disconnected, and that
	-- would remove the listener that took its place
	local id = event.LastId + 1
	event.LastId = id

	local function wrapper(...)
		local args = { ... }
		local sucess, err = xpcall(function()
			callback(unpack(args))
		end, errorHandler)

		if not sucess then
			warn(("Error: %s"):format(err))
		end
	end

	local cn = connection.new(id, event)
	event.Functions[id] = callback and wrapper or nil

	return cn
end

--[[={
	@desc Executes the provided function when the specified event gets fired, but only once
	@link Connection.md
}=]]
function eventEmitter:Once(name: string, callback: (...any) -> ...any): Connection
	local event = getEvent(self.EventsStorage, name)
	local id

	local function wrapper(...)
		-- Forgotten before it is called. A listener that takes its time would be called again by
		-- the events that are fired meanwhile
		event.Functions[id] = nil

		if callback then
			callback(...)
		end
	end

	local cn = self:On(name, wrapper)
	id = cn.EventId

	return cn
end

--[[={
	@desc Triggers an event with the specified arguments
	@link void.link
}=]]

function eventEmitter:Fire(name: string, ...)
	local event = getEvent(self.EventsStorage, name)
	local functions = event.Functions
	local threads = event.Threads

	-- What listens and what waits is taken before anything is called. A listener or a wait that
	-- is added meanwhile, from a listener or from a script that goes on, is for the next time the
	-- event is fired and not for this one
	if #threads > 0 then
		event.Threads = {}
	else
		threads = nil
	end

	-- The listeners have gaps where one was disconnected, so their length says nothing
	if next(functions) ~= nil then
		for id, func in table.clone(functions) do
			-- A listener called before this one can have disconnected it
			if functions[id] == func then
				coroutine.wrap(func)(...)
			end
		end
	end

	if not threads then
		return
	end

	for _, thread in threads do
		if coroutine.status(thread) == "suspended" then
			-- Spawned, so an error of the script is reported like any other
			task.spawn(thread, ...)
		end
	end
end

--[[={
	@desc The event emitter is used to manage the events of a class
	@about
		@EventsStorage {Dictionary<string, Event>} This table store all the events of the class
	@events
		@Destroy {() -> ()} Fired when the object is being destroyed, before its content is cleared
}=]]

return setmetatable(eventEmitter, baseClass)
