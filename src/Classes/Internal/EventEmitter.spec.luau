local EventEmitter = require(script.Parent.EventEmitter)

return function()
	describe(":Fire()", function()
		it("call an event", function()
			local MyEventEmitter = EventEmitter.new()
			expect(function()
				MyEventEmitter:Fire("EventName", 1)
			end).never.to.throw()
		end)

		it("keeps for the next time a listener that is added while the event is fired", function()
			local MyEventEmitter = EventEmitter.new()
			local calls, added = 0, 0

			-- Each listener adds another one. Up to twenty, so the test ends when they are called
			-- in the same fire
			local function listen()
				added += 1
				if added > 20 then
					return
				end

				MyEventEmitter:On("EventName", function()
					calls += 1
					listen()
				end)
			end

			listen()

			MyEventEmitter:Fire("EventName")
			expect(calls).to.equal(1)

			MyEventEmitter:Fire("EventName")
			expect(calls).to.equal(3)
		end)

		it("keeps for the next time a listener of one time that listens again", function()
			local MyEventEmitter = EventEmitter.new()
			local calls = 0

			MyEventEmitter:Once("EventName", function()
				calls += 1
				MyEventEmitter:Once("EventName", function()
					calls += 1
				end)
			end)

			MyEventEmitter:Fire("EventName")
			expect(calls).to.equal(1)

			MyEventEmitter:Fire("EventName")
			expect(calls).to.equal(2)

			MyEventEmitter:Fire("EventName")
			expect(calls).to.equal(2)
		end)

		it("does not call a listener that another one disconnected in the same fire", function()
			local MyEventEmitter = EventEmitter.new()
			local called = {}
			local second

			MyEventEmitter:On("EventName", function()
				table.insert(called, "first")
				second:Disconnect()
			end)

			second = MyEventEmitter:On("EventName", function()
				table.insert(called, "second")
			end)

			MyEventEmitter:On("EventName", function()
				table.insert(called, "third")
			end)

			MyEventEmitter:Fire("EventName")
			expect(table.concat(called, ",")).to.equal("first,third")
		end)

		it("gives the next event to a script that waits from a listener of the event", function()
			local MyEventEmitter = EventEmitter.new()
			local received = {}

			MyEventEmitter:Once("EventName", function(value)
				table.insert(received, "listener:" .. value)
				table.insert(received, "wait:" .. MyEventEmitter:On("EventName"):Wait())
			end)

			MyEventEmitter:Fire("EventName", "first")
			expect(table.concat(received, ",")).to.equal("listener:first")

			MyEventEmitter:Fire("EventName", "second")
			expect(table.concat(received, ",")).to.equal("listener:first,wait:second")
		end)

		it("calls a listener of one time only once, also when it takes its time", function()
			local MyEventEmitter = EventEmitter.new()
			local calls = 0

			MyEventEmitter:Once("EventName", function()
				calls += 1
				task.wait(0.1)
			end)

			MyEventEmitter:Fire("EventName")
			MyEventEmitter:Fire("EventName")
			expect(calls).to.equal(1)
		end)

		it("keeps the other listeners when a connection that is over is disconnected", function()
			local MyEventEmitter = EventEmitter.new()
			local called = false

			local over = MyEventEmitter:Once("EventName", function() end)
			MyEventEmitter:Fire("EventName")

			MyEventEmitter:On("EventName", function()
				called = true
			end)
			over:Disconnect()

			MyEventEmitter:Fire("EventName")
			expect(called).to.equal(true)
		end)

		it("can disconnect a connection more than once", function()
			local MyEventEmitter = EventEmitter.new()
			local connection = MyEventEmitter:On("EventName", function() end)

			connection:Disconnect()
			expect(function()
				connection:Disconnect()
			end).never.to.throw()
		end)

		it("says what a listener failed with and goes on with the other listeners", function()
			local warnings = {}
			local output = game:GetService("LogService").MessageOut:Connect(function(text, kind)
				if kind == Enum.MessageType.MessageWarning then
					table.insert(warnings, text)
				end
			end)

			local MyEventEmitter = EventEmitter.new()
			local called = false

			-- A message with a colon and without the place it comes from, and an error that is
			-- not a message
			MyEventEmitter:On("EventName", function()
				error("this error is expected: EventEmitter.spec checks that it is shown whole", 0)
			end)
			MyEventEmitter:On("EventName", function()
				error({ expected = true })
			end)
			MyEventEmitter:On("EventName", function()
				called = true
			end)

			MyEventEmitter:Fire("EventName")

			task.wait(0.3)
			output:Disconnect()

			local shown = table.concat(warnings, "\n")
			expect(called).to.equal(true)
			expect(shown:find("this error is expected: EventEmitter.spec checks that it is shown whole", 1, true) ~= nil).to.equal(
				true
			)
			expect(shown:find("error in error handling", 1, true)).to.equal(nil)
		end)

		it("forgets a script that was waiting when something else resumed it", function()
			local MyEventEmitter = EventEmitter.new()
			local waited

			local thread = task.spawn(function()
				MyEventEmitter:On("EventName"):Wait()
				waited = task.wait(0.2)
			end)

			-- It goes on to wait for something else. The event must not end that wait: task.wait
			-- gives the time it waited, and what the script was resumed with when it was cut short
			task.spawn(thread)
			MyEventEmitter:Fire("EventName", "event")

			task.wait(0.4)
			expect(typeof(waited)).to.equal("number")
		end)
	end)

	describe(":On()", function()
		it("is executed when an event is called", function()
			local MyEventEmitter = EventEmitter.new()
			expect(function()
				MyEventEmitter:On("EventName", function(param)
					if param ~= true then
						error("receiving parameters incorrectly")
					end
				end)

				MyEventEmitter:Fire("EventName", true)
			end).never.to.throw()
		end)

		it("yield the script until the event is called", function()
			local MyEventEmitter = EventEmitter.new()
			task.delay(0.1, function()
				MyEventEmitter:Fire("EventName", true)
			end)

			expect(MyEventEmitter:On("EventName"):Wait(1)).to.equal(true)
		end)

		it("yield the script until the wait time has passed", function()
			local MyEventEmitter = EventEmitter.new()
			local elapsed

			task.spawn(function()
				local t1 = os.clock()
				MyEventEmitter:On("EventName"):Wait(0.2)
				elapsed = os.clock() - t1
			end)

			-- It is waiting, and it goes on by itself once the time has passed. That time is measured
			-- with another clock, so it is checked with room to spare
			expect(elapsed).to.equal(nil)
			task.wait(0.4)
			expect(elapsed ~= nil and elapsed > 0.1).to.equal(true)
		end)

		it("leaves the script alone later when the event came before the wait time", function()
			local MyEventEmitter = EventEmitter.new()
			task.delay(0.05, function()
				MyEventEmitter:Fire("EventName", true)
			end)

			expect(MyEventEmitter:On("EventName"):Wait(0.25)).to.equal(true)

			-- The time of that wait runs out while the script waits for something else. task.wait
			-- gives the time it waited, and nothing when somebody else resumed the script
			expect(typeof(task.wait(0.5))).to.equal("number")
		end)

		it("gives each event once to a script that waits again for it", function()
			local MyEventEmitter = EventEmitter.new()
			local connection = MyEventEmitter:On("EventName")
			local received = {}

			task.spawn(function()
				table.insert(received, (connection:Wait()))
				table.insert(received, (connection:Wait()))
			end)

			MyEventEmitter:Fire("EventName", "first")
			expect(table.concat(received, ",")).to.equal("first")

			MyEventEmitter:Fire("EventName", "second")
			expect(table.concat(received, ",")).to.equal("first,second")
		end)

		it("keeps calling a listener when the ones around it are disconnected", function()
			local missed = {}

			for total = 2, 6 do
				for kept = 1, total do
					local MyEventEmitter = EventEmitter.new()
					local connections = {}
					local called = false

					for index = 1, total do
						connections[index] = MyEventEmitter:On("EventName", function()
							called = called or index == kept
						end)
					end

					for index = 1, total do
						if index ~= kept then
							connections[index]:Disconnect()
						end
					end

					MyEventEmitter:Fire("EventName")
					if not called then
						table.insert(missed, ("%d of %d"):format(kept, total))
					end
				end
			end

			expect(table.concat(missed, ", ")).to.equal("")
		end)

		it("reports the errors of a script that was waiting for an event", function()
			local message = "this error is expected: EventEmitter.spec checks that it is reported"
			local reported = false
			local output = game:GetService("LogService").MessageOut:Connect(function(text, kind)
				if kind == Enum.MessageType.MessageError and text:find(message, 1, true) then
					reported = true
				end
			end)

			local MyEventEmitter = EventEmitter.new()
			task.spawn(function()
				MyEventEmitter:On("EventName"):Wait()
				error(message)
			end)
			MyEventEmitter:Fire("EventName")

			task.wait(0.3)
			output:Disconnect()
			expect(reported).to.equal(true)
		end)
	end)
end
