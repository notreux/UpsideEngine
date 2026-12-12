--!native
--!optimize 2
local checkCollision = require(script.Parent.CheckCollision)

local function isFar(objectA, objectB)
	local a = objectA.Instance
	local b = objectB.Instance
	local scaleA = objectA.HitboxScale
	local scaleB = objectB.HitboxScale

	local aw, ah = a.AbsoluteSize.X * scaleA, a.AbsoluteSize.Y * scaleA
	local bw, bh = b.AbsoluteSize.X * scaleB, b.AbsoluteSize.Y * scaleB

	local rA = math.sqrt(aw * aw + ah * ah) * 0.5
	local rB = math.sqrt(bw * bw + bh * bh) * 0.5

	local dx = (a.AbsolutePosition.X + a.AbsoluteSize.X * 0.5) - (b.AbsolutePosition.X + b.AbsoluteSize.X * 0.5)
	local dy = (a.AbsolutePosition.Y + a.AbsoluteSize.Y * 0.5) - (b.AbsolutePosition.Y + b.AbsoluteSize.Y * 0.5)
	local sumR = rA + rB

	return dx * dx + dy * dy > sumR * sumR
end

local function shouldSkip(object, other)
	return object.Id == other.Id
		or other.CollisionGroup ~= object.CollisionGroup
		or other.CollisionBlacklist[object.Id]
		or object.CollisionBlacklist[other.Id]
end

local function toVector3(v2)
	return Vector3.new(v2.X, v2.Y, 0)
end

local function getRotatedArea(instance, area, centre)
	if instance.Rotation == 0 then
		return area
	end

	local rotation = math.rad(instance.Rotation)
	local sin, cos = math.sin(rotation), math.cos(rotation)

	for i, vertex in area do
		local XDistance = vertex.X - centre.X
		local YDistance = vertex.Y - centre.Y

		-- stylua: ignore start
		vertex = Vector3.new(
			centre.X + XDistance * cos - YDistance * sin,
			centre.Y + XDistance * sin + YDistance * cos,
			0
		)
		-- stylua: ignore end
		area[i] = vertex
	end

	return area
end

local function getObjectData(object, velocity)
	local area = {}
	local instance = object.Instance

	-- __subpixel is the fraction of a pixel the physics step could not write to the instance yet
	local subpixel = object.__subpixel
	if subpixel then
		velocity += subpixel
	end

	local position = toVector3(instance.AbsolutePosition + velocity)
	local size = toVector3(instance.AbsoluteSize)

	local centre = position + size * 0.5
	local radius = if object.Shape == "circle" then (size.X / 2) * object.HitboxScale else nil

	local hitboxSize = size * object.HitboxScale
	local alignment = size * (1 - math.clamp(object.HitboxScale, 0, 1)) * 0.5
	local offset = position + alignment

	for i, vertex in object.Hitbox do
		area[i] = offset + hitboxSize * vertex
	end

	return {
		radius = radius,
		shape = object.Shape,
		centre = centre,
		area = getRotatedArea(instance, area, centre),
	}
end

return function(objects, object, velocity)
	local collisions = {}
	local objectData = getObjectData(object, velocity)

	for _, other in objects do
		if shouldSkip(object, other) or isFar(object, other) then
			continue
		end

		local otherData = getObjectData(other, Vector2.zero)
		local collision, moveVector = checkCollision(objectData, otherData)

		if not collision then
			continue
		end

		local totalMass = object.Mass + other.Mass
		local ratio = if other.Anchored then 1 elseif totalMass == 0 then 0.5 else other.Mass / totalMass
		moveVector *= ratio
		velocity -= moveVector
		objectData = getObjectData(object, velocity)

		table.insert(collisions, {
			object = other,
			moveVector = moveVector,
		})
	end

	return collisions
end
