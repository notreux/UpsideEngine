local REFERENCE_RATE = 250
local HYSTERESIS = 0.9

-- Distance every object keeps to its target, in fractions of a pixel: the instance only holds whole pixels
local states = setmetatable({}, { __mode = "k" })

local function follow(lag: number, shown: number, movement: number, remaining: number, carried: number)
	lag = lag * remaining + movement * carried

	-- The distance is shown as a whole number that only changes when the real one moves away from it.
	-- A target advancing 2, 2, 3 pixels would otherwise make it flicker by a pixel, which on a camera
	-- is seen as its subject shaking on screen.
	if math.abs(lag - shown) > HYSTERESIS then
		shown = math.round(lag)
	end

	return lag, shown
end

-- fraction is the part of the target that does not fit in the whole pixels of a UDim2, such as the
-- fraction of a pixel a physical object is ahead of its instance
return function(object: PhysicalObject, smoothness: number, target: UDim2, deltaTime: number?, fraction: Vector2?)
	local remaining = math.clamp(smoothness, 0, 0.95)
	if deltaTime then
		-- The smoothness is the share of the distance left after one call at 250 calls per second,
		-- with the time since the last call the movement takes the same time at any call rate
		remaining ^= deltaTime * REFERENCE_RATE
	end

	-- Share of what the target moved since the last call that is still to be covered. It makes the
	-- distance kept to a target at constant speed the same for any time between calls.
	local carried = 1
	if remaining <= 0 then
		carried = 0
	elseif remaining < 1 then
		carried = (1 - remaining) / -math.log(remaining)
	end

	local instance = object.Instance :: ImageLabel
	local current = instance.Position
	local offsetX, offsetY = target.X.Offset, target.Y.Offset
	local targetX = if fraction then offsetX + fraction.X else offsetX
	local targetY = if fraction then offsetY + fraction.Y else offsetY
	local state = states[object]

	-- Starts from where the instance is on the first call or when something else has moved it
	if not state or state.offsetX ~= current.X.Offset or state.offsetY ~= current.Y.Offset then
		local lagX, lagY = offsetX - current.X.Offset, offsetY - current.Y.Offset
		state = { lagX = lagX, lagY = lagY, shownX = lagX, shownY = lagY, targetX = targetX, targetY = targetY }
		states[object] = state
	end

	state.lagX, state.shownX = follow(state.lagX, state.shownX, targetX - state.targetX, remaining, carried)
	state.lagY, state.shownY = follow(state.lagY, state.shownY, targetY - state.targetY, remaining, carried)
	state.targetX, state.targetY = targetX, targetY
	state.offsetX, state.offsetY = offsetX - state.shownX, offsetY - state.shownY

	local alpha = 1 - remaining
	instance.Position = UDim2.new(
		current.X.Scale + (target.X.Scale - current.X.Scale) * alpha,
		state.offsetX,
		current.Y.Scale + (target.Y.Scale - current.Y.Scale) * alpha,
		state.offsetY
	)
end
