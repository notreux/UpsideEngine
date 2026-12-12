--!native
--!optimize 2
local supportFn = require(script.Parent.Support)

local function getEdge(simplex)
	local minDistSq = math.huge
	local edgeNormal = Vector3.zero
	local index = -1
	local n = #simplex
	
	if n == 0 then
		return index, edgeNormal
	end

	local area = 0
	for i = 1, n do
		local j = (i % n) + 1
		local a = simplex[i]
		local b = simplex[j]
		local edge = b - a
		local normal = Vector3.new(-edge.Y, edge.X)
		local magSq = normal.X * normal.X + normal.Y * normal.Y
		area += a.X * b.Y - b.X * a.Y

		if magSq > 1e-12 then
			local dot = normal:Dot(a)
			local distSq = (dot * dot) / magSq
			if distSq < minDistSq then
				minDistSq = distSq
				edgeNormal = normal
				index = j
			end
		end
	end

	if index ~= -1 then
		local magSq = edgeNormal.X * edgeNormal.X + edgeNormal.Y * edgeNormal.Y
		if magSq > 1e-12 then
			local invMag = 1 / math.sqrt(magSq)
			edgeNormal = edgeNormal * invMag
		else
			edgeNormal = Vector3.new(1, 0, 0)
		end

		-- GJK can hand over the simplex wound either way and the normal has to point outwards in
		-- both cases, otherwise the polytope expands towards the inside and returns a wrong vector
		if area > 0 then
			edgeNormal = -edgeNormal
		end
	end

	return index, edgeNormal
end

return function(simplex, objectA, objectB, origin)
	local bestNormal, bestDistance = Vector3.zero, math.huge

	for _ = 1, 64 do
		local index, edgeNormal = getEdge(simplex)
		if index == -1 then
			break
		end

		local supportPoint = supportFn(objectA, edgeNormal, origin) - supportFn(objectB, -edgeNormal, origin)
		local distance = edgeNormal:Dot(supportPoint)
		local edgePointDistance = edgeNormal:Dot(simplex[index])

		-- 32 bit floats cannot tell 1e-4 apart on big numbers, a curved shape would never get there
		local eps = math.max(1e-4, 2e-6 * math.max(math.abs(supportPoint.X), math.abs(supportPoint.Y)))
		if distance - edgePointDistance < eps then
			return edgeNormal, distance
		end

		-- Moving that distance along any tested direction separates the shapes, so the shortest one seen
		-- is a valid answer if the loop runs out of iterations
		if distance < bestDistance then
			bestNormal, bestDistance = edgeNormal, distance
		end

		table.insert(simplex, index, supportPoint)
	end

	if bestDistance == math.huge then
		return Vector3.zero, 0
	end

	return bestNormal, bestDistance
end
