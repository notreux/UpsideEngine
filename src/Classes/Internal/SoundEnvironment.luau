local upsideEngine = script.Parent.Parent.Parent
local environment = require(upsideEngine.Classes.Public.Environment)
local soundEnvironment = {}
soundEnvironment.__index = soundEnvironment

function soundEnvironment.new(): SoundEnvironment
	local self = environment.new("SoundGroup")
	self.Instance.Parent = game.SoundService
	self:SetClassName(script.Name)

	return setmetatable(self, soundEnvironment)
end

--[[={
	@desc This environment stores the sounds of a scene, all of them are played through its sound group
	@about
		@Instance {SoundGroup} The sound group of the sounds of the scene
}=]]

return setmetatable(soundEnvironment, environment)
