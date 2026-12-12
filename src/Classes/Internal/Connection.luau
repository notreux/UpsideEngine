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

local function resumeThread(event, running, ...)
	if coroutine.status(running) ~= "suspended" then
		return
	end

	removeThread(event, running)
	coroutine.resume(running, ...)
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
	@desc Wait until the event gets fired, if seconds were specified, once the specified seconds have elapsed, it will stop waiting
	@link thread.link
}=]]

function connection:Wait(seconds: number?): thread?
	local running = coroutine.running()
	if not self.Active then
		return
	end

	if seconds then
		task.delay(seconds, resumeThread, self.Event, running)
	end

	table.insert(self.Event.Threads, running)
	return coroutine.yield()
end

--[[={
	@desc Deletes the connection and the listener
	@link void.link
}=]]

function connection:Disconnect()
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
