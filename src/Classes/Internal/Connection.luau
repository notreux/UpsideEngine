local baseClass = require(script.Parent.BaseClass)
local connection = {}
connection.__index = connection

local function removeThread(event, running)
	for index, thread in event.Threads do
		if thread == running then
			table.remove(event.Threads, index)
			break
		end
	end

	return running
end

--[[={
	@link Connection.md
}=]]

function connection.new(eventId: number, event: Event)
	local self = baseClass.new()
	self:SetClassName(script.Name)
	self.Active = true
	self.EventId = eventId or 0
	self.Event = event or {}

	return setmetatable(self, connection)
end

--[[={
	@desc Wait until the event gets fired and returns what it was fired with, if seconds were specified, once the specified seconds have elapsed, it will stop waiting and return nothing
}=]]

function connection:Wait(seconds: number?): ...any
	local running = coroutine.running()
	if not self.Active then
		return
	end

	local event = self.Event
	local waiting = true

	if seconds then
		-- The event can come before the time is over. By then the script is somewhere else, maybe
		-- waiting for something that is not this event, and resuming it would end that wait
		task.delay(seconds, function()
			if waiting and coroutine.status(running) == "suspended" then
				removeThread(event, running)
				task.spawn(running)
			end
		end)
	end

	table.insert(event.Threads, running)

	local results = table.pack(coroutine.yield())
	waiting = false

	-- Still listed when it was not the event nor the time what resumed the script. The event would
	-- resume it later, wherever it is
	removeThread(event, running)

	return table.unpack(results, 1, results.n)
end

--[[={
	@desc Deletes the connection and the listener
	@link void.link
}=]]

function connection:Disconnect()
	-- Disconnected before: nothing is left in it
	if not self.Event then
		return
	end

	self.Active = false
	self.Event.Functions[self.EventId] = nil
	self:Destroy()
end

--[[={
	@desc This class is used in the event emitter class, its used to manage a listener
	@about
		@Event {Event} The event which the connection listens to
		@Active Defines if the connection is active or not
		@EventId The id of the linked event
}=]]

return setmetatable(connection, baseClass)
