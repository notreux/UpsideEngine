local EventEmitter = require(script.Parent.EventEmitter)

return function()
	describe(":Fire()", function()
		it("call an event", function()
			local MyEventEmitter = EventEmitter.new()
			expect(function()
				MyEventEmitter:Fire("EventName", 1)
			end).never.to.throw()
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
