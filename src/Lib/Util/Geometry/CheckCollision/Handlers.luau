--!native
--!optimize 2
local handlers = {}

local function tripleProduct(a, b, c)
	return b * a:Dot(c) - a * b:Dot(c)
end

function handlers.point(direction, simplex)
	return -direction
end

@native
function handlers.line(direction, simplex)
	local b = simplex[2]
	local c = simplex[1]

	local cb = b - c
	local c0 = -c

	local perpendicular = tripleProduct(cb, c0, cb)
	if perpendicular.X == 0 and perpendicular.Y == 0 then
		-- The origin is on the line itself, any of its two normals is a valid search direction
		return Vector3.new(-cb.Y, cb.X, 0)
	end

	return perpendicular
end

@native
function handlers.triangle(direction, simplex)
	local a = simplex[3]
	local b = simplex[2]
	local c = simplex[1]

	local a0 = -a
	local ab = b - a
	local ac = c - a

	local abPerp = tripleProduct(ac, ab, ab)
	local acPerp = tripleProduct(ab, ac, ac)

	if abPerp:Dot(a0) > 0 then
		table.remove(simplex, 1)
		return abPerp
	elseif acPerp:Dot(a0) > 0 then
		table.remove(simplex, 2)
		return acPerp
	end

	return direction, true
end

return handlers
