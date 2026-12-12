--!native
--!optimize 2
local upsideEngine = script.Parent.Parent.Parent
local getCollidingObjects = require(script.Parent.Parent.Parent.Lib.Util.Geometry.GetCollidingObjects)
local getWalkSpeed = require(script.Parent.Parent.Parent.Lib.Util.Math.GetWalkSpeed)
local SpatialGrid = require(script.Parent.Parent.Parent.Lib.Util.Geometry.SpatialGrid)
local crossPlatformService = require(script.Parent.Parent.Parent.Services.CrossPlatformService)
local util = require(upsideEngine.Lib.Util)

local MAX_ITERATIONS = 4
local grid = SpatialGrid.new(256)
local nearbyBuffer = {}
local seenBuffer = {}

local function emit(self, meta, active)
	local oldState = self.Collisions[meta.Id]
	if oldState == active then
		return
	end

	local eventName = if active then "Collision" else "CollisionEnd"
	self.Collisions[meta.Id] = active or nil
	self:Fire(eventName, meta)
end

-- While a step could only move whole pixels every object lost about half a pixel per step, so jumps
-- and falls were shorter than these numbers said. Gravity and the jump impulse are tuned to what was
-- really on screen: with 150 of JumpPower a jump is still about 235 pixels high and lasts 0.75 seconds.
local GRAVITY_SCALE = 85
local FORCE_SCALE = 10

-- Buoyancy was balanced against a gravity scale of 100, it follows the scale so objects float the same
local BUOYANCY_SCALE = GRAVITY_SCALE / 100

function applyBuoyancy(scene, object, fluid)
	local height = object.Instance.AbsoluteSize.Y
	local bottom = object.Instance.AbsolutePosition.Y + height
	local top = fluid.Instance.AbsolutePosition.Y

	local submergedVolume = math.min(bottom - top, height)
	local submergedRatio = submergedVolume / height

	if object:IsA("Fluid") or object.Anchored then
		return
	end

	local tideEffect = fluid.WavesAmplitude * (math.sin(fluid.WavesSpeed * os.clock()))
	local buoyancyForce = fluid.Density * submergedRatio * height * scene.Gravity.Y * BUOYANCY_SCALE + tideEffect
	local dragForce = -fluid.Viscosity * object.Velocity

	object:ApplyForce(Vector2.new(0, -buoyancyForce))
	object:ApplyForce(dragForce)
end

local ARRIVAL_DISTANCE = 0.5
local STALL_TIME = 1
local STALL_PROGRESS = 0.05

-- Character:MoveTo leaves its target in __moveTo. The velocity is set here, before every step, so the
-- walk does not depend on the frame rate, and it is never faster than what is left so the character does
-- not pass the target. Seen from the side a character walks: only its X is driven.
local function walkToTarget(object, sideView, deltaTime)
	local move = object.__moveTo
	local target = move.Target

	local instance = object.Instance
	local position = instance.Position
	local subpixel = object.__subpixel or Vector2.zero
	local offset = Vector2.new(
		target.X - position.X.Offset - subpixel.X,
		if sideView then 0 else target.Y - position.Y.Offset - subpixel.Y
	)

	local distance = offset.Magnitude
	local arrived = distance < ARRIVAL_DISTANCE
	local speed = getWalkSpeed(object)

	-- Something is in the way when a whole second brings the character almost no closer, it gives up
	-- instead of pushing against it forever
	local blocked = false
	move.Distance = move.Distance or distance
	move.Elapsed += deltaTime

	if move.Elapsed >= STALL_TIME then
		blocked = move.Distance - distance <= speed * move.Elapsed * STALL_PROGRESS
		move.Elapsed = 0
		move.Distance = distance
	end

	if arrived or blocked then
		object.__moveTo = nil
		object.Velocity = if sideView then Vector2.new(0, object.Velocity.Y) else Vector2.zero

		if arrived then
			-- The last fraction of a pixel, so the character ends exactly on the target
			local x = math.round(target.X)
			local y = if sideView then position.Y.Offset else math.round(target.Y)

			instance.Position = UDim2.new(position.X.Scale, x, position.Y.Scale, y)
			object.__subpixel = Vector2.new(target.X - x, if sideView then subpixel.Y else target.Y - y)
		end

		return
	end

	local velocity = offset / distance * math.min(speed, distance / deltaTime)
	object.Velocity = if sideView then Vector2.new(velocity.X, object.Velocity.Y) else velocity
end

local function update(scene, object, deltaTime)
	if object.Anchored then
		return
	end

	local sideView = crossPlatformService.SideView
	local mass = math.max(object.Mass, 1)

	if object.__moveTo then
		walkToTarget(object, sideView, deltaTime)
	end

	object.Acceleration = scene.Gravity * GRAVITY_SCALE * object.GravityScale + (object.Force * FORCE_SCALE) / mass
	object.Velocity += object.Acceleration * deltaTime

	local friction = math.max(1 - object.Friction * deltaTime, 0)
	local vx = object.Velocity.X * friction
	local vy = if sideView then object.Velocity.Y else object.Velocity.Y * friction
	object.Velocity = Vector2.new(vx, vy)

	object.Force = Vector2.zero

	return object.Velocity * deltaTime
end

local GRID_THRESHOLD = 30
local objects = {}
local freefall = {}
local collisionsBuffer = {}

return function(scene, deltaTime)
	table.clear(objects)
	table.clear(freefall)
	local objectCount = 0
	local useGrid = false

	for index, object in scene.Objects do
		if
			not object:IsA("PhysicalObject")
			or not object.TrackCollisions
			or not object.Instance.Visible
			or scene.OnlyTrackVisible
				and util.IsOutScreen(object.Instance.AbsolutePosition, object.Instance.AbsoluteSize)
		then
			continue
		elseif object.Anchored then
			objects[index] = object
			continue
		end

		objects[index] = object
		freefall[index] = object
		objectCount += 1
	end

	useGrid = objectCount >= GRID_THRESHOLD
	if useGrid then
		grid:clear()
		for _, object in objects do
			grid:insert(object)
		end
	end

	for _, object in freefall do
		local posX, negX, posY, negY = 0, 0, 0, 0
		local grounded = false
		local instance = object.Instance
		local velocity = update(scene, object, deltaTime)
		local absSize = instance.AbsoluteSize
		local sizeMax = math.max(absSize.X, absSize.Y, 1)
		local iterations = math.min(math.ceil(velocity.Magnitude / sizeMax), MAX_ITERATIONS)
		iterations = math.max(iterations, 1)

		table.clear(collisionsBuffer)
		local collisions = collisionsBuffer
		local colliding = {}
		local nearby = if useGrid then grid:query(object, nearbyBuffer, seenBuffer) else objects

		for i = 1, iterations do
			local vel = velocity * (i / iterations)
			colliding = getCollidingObjects(nearby, object, vel)

			if #colliding > 0 then
				velocity = vel
				break
			end
		end

		for _, collision in colliding do
			local other = collision.object
			local mv = collision.moveVector
			local isFluid = other:IsA("Fluid")

			collisions[collision.object.Id] = true
			emit(other, object, true)
			emit(object, other, true)

			if isFluid then
				applyBuoyancy(scene, object, other)
				continue
			elseif not object.CanCollide or not other.CanCollide then
				continue
			end

			if mv.X > 0 then posX = math.max(posX, mv.X) else negX = math.min(negX, mv.X) end
			if mv.Y > 0 then
				posY = math.max(posY, mv.Y)
				grounded = true
			else
				negY = math.min(negY, mv.Y)
			end

			if object.AngularScale ~= 0 and math.abs(mv.X) > math.abs(mv.Y) * 0.25 then
				local vel = object.Velocity
				local size = math.max(absSize.X, absSize.Y, 1)
				local spin = (vel.X * mv.Y - vel.Y * mv.X) / size
				object.AngularVelocity += spin * object.AngularScale * deltaTime * 12
			end
		end

		for id in object.Collisions do
			local meta = scene.Objects:Get(id)
			if not meta then
				continue
			end

			emit(object, meta, collisions[id])
			emit(meta, object, collisions[id])
		end

		if object.Anchored then
			continue
		end

		local moveVector = Vector2.new(posX + negX, posY + negY)
		object.IsGrounded = grounded

		-- UDim offsets are whole pixels and a step moves less than one pixel most of the time, so the
		-- fraction is carried to the next step instead of being lost. Truncating (not rounding) keeps
		-- an object resting on a half pixel from flickering between two positions.
		local pending = velocity - moveVector + (object.__subpixel or Vector2.zero)
		local stepX, restX = math.modf(pending.X)
		local stepY, restY = math.modf(pending.Y)
		object.__subpixel = Vector2.new(restX, restY)

		if stepX ~= 0 or stepY ~= 0 then
			instance.Position += UDim2.fromOffset(stepX, stepY)
		end

		local vx, vy = object.Velocity.X, object.Velocity.Y
		if moveVector.X * vx > 0 then vx = 0 end
		if moveVector.Y * vy > 0 then vy = 0 end
		object.Velocity = Vector2.new(vx, vy)

		local speed = object.Velocity.Magnitude
		if speed > 5000 then
			object.Velocity *= 5000 / speed
		end

		if object.AngularScale ~= 0 or object.Torque ~= 0 then
			local mass = math.max(object.Mass, 1)
			object.AngularVelocity += (object.Torque * FORCE_SCALE / mass) * deltaTime

			if object.IsGrounded then
				local target = math.round(instance.Rotation / 90) * 90
				local offset = instance.Rotation - target
				object.AngularVelocity -= offset * object.AngularStiffness * deltaTime
			end

			object.AngularVelocity *= math.max(1 - object.AngularFriction * deltaTime, 0)
			instance.Rotation += object.AngularVelocity * deltaTime
			object.Torque = 0
		end
	end
end
