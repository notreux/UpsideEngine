-- Pixels per second walked for every point of WalkSpeed. Tuned so the default character keeps the speed
-- it had while a step could only move whole pixels: 150 of WalkSpeed is about 500 pixels per second.
local WALK_SCALE = 3.4

return function(character: Character): number
	return character.WalkSpeed * WALK_SCALE
end
