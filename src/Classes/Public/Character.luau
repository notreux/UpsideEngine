local upsideEngine = script.Parent.Parent.Parent
local sprite = require(upsideEngine.Classes.Public.Sprite)
local character = {}
character.__index = character

function character.new(): Character
	local self = sprite.new()
	self.Anchored = false
	self.Health = 100
	self.MaxHealth = 100
	self.WalkSpeed = 150
	self.JumpPower = 150
	self.IsJumping = false

	self:SetClassName(script.Name)
	return setmetatable(self, character)
end

--[[={
	@desc Updates the amount of health of the character 
	@link void.link
}=]]

function character:UpdateHealth(Health: number)
	assert(typeof(Health) == "number", ("Number expected got %s"):format(typeof(Health)))
	assert(Health <= self.MaxHealth, "The health cannot exceed maximum health")

	local oldHealth = self.Health
	self.Health = Health

	if oldHealth > 0 and Health <= 0 then
		self:Fire("Died")
	else
		self:Fire("HealthChanged")
	end
end

--[[={
	@desc The character jumps with the provided jump power, if none is provided it will use the JumpPower property as value 
	@link void.link
}=]]

-- Tuned together with the gravity scale of the physics step, see GRAVITY_SCALE there
local JUMP_SCALE = 8.4

function character:Jump(jumpPower: number?)
	if not self.IsGrounded then
		return
	end

	jumpPower = jumpPower or self.JumpPower
	self.Velocity -= Vector2.new(0, jumpPower * JUMP_SCALE)
	self.IsGrounded = false
	self.IsJumping = true

	task.defer(function()
		self:On("Collision"):Wait()
		self.IsJumping = false
	end)
end

--[[={
	@desc The character walks to the provided position at its WalkSpeed, until it gets there, something blocks its way or MoveTo is called again. Seen from the side it only walks to the X of the position
	@link void.link
}=]]

function character:MoveTo(target: Vector2)
	assert(typeof(target) == "Vector2", ("Vector2 expected got %s"):format(typeof(target)))

	-- The physics step drives the character towards it, see walkToTarget there
	self.__moveTo = {
		Target = target,
		Elapsed = 0,
	}
end

--[[={
	@desc This class is used for the player character and for npcs
	@about
		@Health The amount of health of the character
		@MaxHealth The maximum amount of health of the character 
		@WalkSpeed The walk speed of the character
		@JumpPower The jump power of the character
		@IsJumping Set to true when the character is jumping
	@events
		@Died {() -> ()} Fired when the health of the character is updated to 0 or less
		@HealthChanged {() -> ()} Fired when the health of the character is updated and the character is still alive
}=]]

return setmetatable(character, sprite)
