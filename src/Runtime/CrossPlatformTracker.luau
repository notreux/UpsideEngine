local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local uis = game:GetService("UserInputService")

local runService = game:GetService("RunService")
local upsideEngine = script.Parent.Parent

local crossPlatformService = require(upsideEngine.Services).CrossPlatformService
local getWalkSpeed = require(upsideEngine.Lib.Util.Math.GetWalkSpeed)
local util = require(upsideEngine.Lib.Util)

local configs = crossPlatformService.Configs
local wrap = util.Wrap

local actions = {
	up = false,
	left = false,
	right = false,
	down = false,
}

local lastAction = ""

-- A press shorter than a frame is released before the next physics step reads the actions,
-- it is kept here until that step so the jump is not lost
local jumpRequested = false

local function resetActions()
	for action in actions do
		actions[action] = false
	end

	lastAction = ""
	jumpRequested = false
end

local directions = {
	up = Vector2.new(0, -1),
	left = Vector2.new(-1, 0),
	right = Vector2.new(1, 0),
	down = Vector2.new(0, 1),
}

-- What is held is always tracked, even without a character or with the default controllers disabled:
-- a key released meanwhile would otherwise stay held. Whether it is used is decided where it is read.
local function onUserInput(state, input)
	local action = input.Action:lower()
	if not directions[action] then
		return
	end

	local begin = state == "Begin"
	actions[action] = begin

	if begin and action == "up" then
		jumpRequested = true
	end
end

-- Same dead zone as the Roblox controls: a stick at rest never reports exactly zero
local STICK_DEADZONE = 0.2

-- A stick holds a direction while at least half of its tilt goes that way, so a diagonal holds two of
-- them as two keys do
local STICK_TILT = 0.5

-- Stick positions have the up direction as positive, the opposite of the screen
local stickDirections = {
	Up = Vector2.new(0, 1),
	Left = Vector2.new(-1, 0),
	Down = Vector2.new(0, -1),
	Right = Vector2.new(1, 0),
}

-- Actions every stick is holding, to end them when the stick leaves their direction or is released
local stickActions = {}

-- The config maps every direction to its action, or just lists the directions in use
local function getDirectionAction(config, direction)
	local action = config[direction]
	if action then
		return action
	end

	for _, value in config do
		if value:lower() == direction:lower() then
			return value
		end
	end

	return nil
end

local function getStickActions(position, config)
	local held = {}
	local magnitude = position.Magnitude

	if magnitude <= STICK_DEADZONE then
		return held
	end

	for direction, vector in stickDirections do
		local action = position:Dot(vector) >= magnitude * STICK_TILT and getDirectionAction(config, direction)
		if action then
			held[action] = true
		end
	end

	return held
end

local function stickInput(id, input, position, config)
	local state = input.UserInputState.Name
	local released = state == "End" or state == "Cancel"

	local previous = stickActions[id] or {}
	local held = if released then {} else getStickActions(position * crossPlatformService.StickSensibility, config)

	stickActions[id] = held

	for action in previous do
		if not held[action] then
			crossPlatformService:Fire("InputEnd", {
				Action = action,
				Position = position,
				KeyCode = input.KeyCode,
			})
		end
	end

	for action in held do
		crossPlatformService:Fire(if previous[action] then "InputChange" else "InputBegin", {
			Action = action,
			Position = position,
			KeyCode = input.KeyCode,
		})
	end
end

local function inputDetector(input, gpe)
	local inputType = input.UserInputType.Name
	local keyName = input.KeyCode.Name

	local device = inputType:match("Gamepad") and "Gamepad" or inputType:match("InputMethod") and "Mobile" or "Keyboard"
	local config = configs[device][keyName]

	if not config or inputType == "Keyboard" and gpe then
		return
	end

	local position = Vector2.new(input.Position.X, input.Position.Y)
	if typeof(config) == "table" then
		return stickInput(device .. keyName, input, position, config)
	end

	crossPlatformService:Fire("Input" .. input.UserInputState.Name, {
		Action = config,
		Position = position,
		KeyCode = input.KeyCode,
	})
end

local function inputSetup(obj, func)
	for _, event in { "Began", "Changed", "Ended" } do
		obj["Input" .. event]:Connect(func)
	end
end

local function mobileSetup()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local touchControlFrame = playerGui:WaitForChild("TouchGui"):WaitForChild("TouchControlFrame")
	local thumbstick = touchControlFrame:WaitForChild("ThumbstickFrame")

	local stick = thumbstick:WaitForChild("StickImage")
	local jumpButton = touchControlFrame:WaitForChild("JumpButton")

	local jumpKeyCode = {
		Name = "JumpButton",
		EnumType = "KeyCode",
		Value = 5,
	}

	-- Every event reports its own state, releasing the button has to end the action as a key does
	local jumpStates = {
		Began = Enum.UserInputState.Begin,
		Changed = Enum.UserInputState.Change,
		Ended = Enum.UserInputState.End,
	}

	for event, state in jumpStates do
		jumpButton["Input" .. event]:Connect(function()
			inputDetector({
				Position = Vector2.zero,
				UserInputState = state,
				UserInputType = Enum.UserInputType.InputMethod,
				KeyCode = jumpKeyCode,
			})
		end)
	end

	-- The stick image rests half its own size away from the corner of its frame, how much that is
	-- depends on the screen. Its offsets are whole pixels, so at rest it can read half a pixel off.
	local REST_DISTANCE = 2
	local lastPosition = Vector2.zero

	runService.Heartbeat:Connect(function()
		local base = Vector2.new(stick.Size.X.Offset, stick.Size.Y.Offset) / 2
		local position = Vector2.new(stick.Position.X.Offset, stick.Position.Y.Offset) - base
		position = Vector2.new(position.X, -position.Y)

		if position.Magnitude <= REST_DISTANCE then
			position = Vector2.zero
		end

		if position == lastPosition then
			return
		end

		lastPosition = position
		inputDetector({
			Position = position,
			UserInputState = if position == Vector2.zero then Enum.UserInputState.End else Enum.UserInputState.Change,
			UserInputType = Enum.UserInputType.InputMethod,
			KeyCode = Enum.KeyCode.Thumbstick1,
		})
	end)
end

if uis.TouchEnabled then
	coroutine.wrap(pcall)(mobileSetup)
end

game.StarterPlayer.DevTouchMovementMode = Enum.DevTouchMovementMode.Thumbstick
inputSetup(uis, inputDetector)

crossPlatformService:On("InputBegin", wrap(onUserInput, "Begin"))
crossPlatformService:On("InputChange", wrap(onUserInput, "Begin"))
crossPlatformService:On("InputEnd", wrap(onUserInput, "Ended"))
crossPlatformService:On("CharacterDestroy", resetActions)

local function animationPlayer(character, sideView)
	local defaultIdle = if sideView then "idle_right" else "idle_down"
	local action = "none"
	local animation = "idle"

	for control, enabled in actions do
		if not enabled then
			continue
		end

		action = control
		animation = control
	end

	if action == lastAction then --or sideView and character.IsJumping and lastAction == "up" then
		return
	elseif action == "none" and not lastAction:match("idle") then
		animation = ("idle_%s"):format(lastAction)
	end

	animation = if animation == "idle" then defaultIdle else animation
	if lastAction == "left" or lastAction == "right" then
		animation = `idle_{lastAction}`
	end
	lastAction = action

	character:Play(animation)
end

-- Tuned so the default character keeps the feel it had while a step could only move whole pixels: once
-- the keys are released it stops within some 90 pixels instead of creeping for a second until friction
-- ends its speed
local STOP_SPEED = 140

local function stopCharacter(character, sideView)
	local velocity = character.Velocity
	if sideView then
		if velocity.X ~= 0 and math.abs(velocity.X) < STOP_SPEED then
			character.Velocity = Vector2.new(0, velocity.Y)
		end
	elseif velocity ~= Vector2.zero and velocity.Magnitude < STOP_SPEED then
		character.Velocity = Vector2.zero
	end
end

local function characterController(character, sideView)
	local velocity = Vector2.zero
	local jump = actions.up or jumpRequested
	jumpRequested = false

	if jump and sideView and character.IsGrounded then
		character:Jump()
	end

	for key, direction in directions do
		local active = actions[key]
		if not active or key == "up" and sideView then
			continue
		end

		velocity += direction
	end

	velocity = if velocity ~= Vector2.zero then velocity.Unit else velocity
	velocity *= getWalkSpeed(character)

	if velocity == Vector2.zero then
		stopCharacter(character, sideView)
		return
	end

	character.Velocity = if not character.IsGrounded and sideView
		then Vector2.new(velocity.X, character.Velocity.Y)
		else velocity
end

RunService.Heartbeat:Connect(function()
	local character = crossPlatformService.Character
	local sideView = crossPlatformService.SideView

	if not character or not character.Instance or not crossPlatformService.DefaultControllersEnabled then
		return
	end

	animationPlayer(character, sideView)
end)

-- The runner calls this before every physics step: friction is applied per step, so setting the
-- velocity once per frame made the walk speed depend on how many steps fit in a frame
local function step()
	local character = crossPlatformService.Character
	if not character or not character.Instance or not crossPlatformService.DefaultControllersEnabled then
		jumpRequested = false
		return
	end

	characterController(character, crossPlatformService.SideView)
end

return {
	Step = step,
}
