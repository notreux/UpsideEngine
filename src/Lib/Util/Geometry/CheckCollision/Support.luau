--!native
--!optimize 2
-- With an origin the point is returned relative to it. A circle adds its radius to its centre, and
-- far from (0, 0) that sum loses the decimals the collision solver needs. Measured from a nearby
-- origin it keeps them.
return function(object, direction, origin)
	if object.shape == "circle" then
		local centre = if origin then object.centre - origin else object.centre
		if direction.X == 0 and direction.Y == 0 then
			return centre
		end

		local unitDirection = direction.Unit
		if unitDirection.X == 0 and unitDirection.Y == 0 then
			return centre
		end

		return centre + object.radius * unitDirection
	end

	if not object.area or #object.area == 0 then
		return if origin then object.centre - origin else object.centre
	end

	local furthestDistance = -math.huge
	local furthestVertex = object.area[1]

	for i = 1, #object.area do
		local vertex = object.area[i]
		local distance = vertex:Dot(direction)
		if distance > furthestDistance then
			furthestDistance = distance
			furthestVertex = vertex
		end
	end

	return if origin then furthestVertex - origin else furthestVertex
end
