--!native
local upsideEngine = script.Parent.Parent
local stepFolder = script:FindFirstAncestorOfClass("Folder").EveryStep

local runService = game:GetService("RunService")
local sceneManager = require(upsideEngine.Services.SceneManager)
local crossPlatformTracker = require(script.Parent.CrossPlatformTracker)

local childs = stepFolder:GetChildren()
local trackers = {}

for _, tracker in childs do
	if not tracker.Name:match(".spec") then
		trackers[tracker.Name] = require(tracker)
	end
end

local t1 = os.clock()
local STEP_DELTA_TIME = 1 / 250
local MAX_STEPS = 10
local accumulator = 0

if runService:IsRunning() then
	-- In this order: the camera and the parallax have to follow the position the physics step just set,
	-- following the previous one leaves the subject a step ahead of the camera and it shakes on screen
	local fixedNames = { "Physics", "CameraTracker", "ParallaxTracker" }
	local fixedTarget = {}
	local frameTarget = {}
	local isClient = runService:IsClient()

	if runService:IsServer() then
		table.insert(fixedTarget, trackers.Physics)
	else
		for _, name in fixedNames do
			table.insert(fixedTarget, trackers[name])
		end

		for name, tracker in trackers do
			if not table.find(fixedNames, name) then
				table.insert(frameTarget, tracker)
			end
		end
	end

	runService.Heartbeat:Connect(function()
		local now = os.clock()
		local deltaTime = now - t1
		t1 = now

		accumulator = math.min(accumulator + deltaTime, STEP_DELTA_TIME * MAX_STEPS)

		-- The pending time is split in equal steps of about STEP_DELTA_TIME, so every frame simulates
		-- exactly the time it lasted. Consuming steps of a fixed size left a remainder that made a 60 FPS
		-- frame run 4 or 5 steps, and what is on screen moved unevenly from one frame to the next.
		local steps = math.round(accumulator / STEP_DELTA_TIME)
		local stepDeltaTime = if steps > 0 then accumulator / steps else 0

		for _ = 1, steps do
			if isClient then
				crossPlatformTracker.Step()
			end

			for _, scene in sceneManager.ActiveScenes do
				for _, tracker in fixedTarget do
					tracker(scene, stepDeltaTime)
				end
			end
		end

		if steps > 0 then
			accumulator = 0
		end

		for _, scene in sceneManager.ActiveScenes do
			for _, tracker in frameTarget do
				tracker(scene, deltaTime)
			end
		end
	end)
end

return {}
