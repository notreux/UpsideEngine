local upsideEngine = script.Parent.Parent.Parent

local setSmoothPosition = require(script.Parent.Parent.Parent.Lib.Util.Math.SetSmoothPosition)
local character = require(script.Parent.Parent.Public.Character)
local eventEmitter = require(upsideEngine.Classes.Internal.EventEmitter)
local camera = {}
camera.__index = camera

local function disconnectSubject(self)
	if self.SubjectDestroyConnection then
		self.SubjectDestroyConnection:Disconnect()
		self.SubjectDestroyConnection = nil
	end
end

local function bindSubject(self, subject)
	disconnectSubject(self)
	self.Subject = subject

	if not subject then
		return
	end

	self.SubjectDestroyConnection = subject:On("Destroy", function()
		if self.Subject ~= subject then
			return
		end

		disconnectSubject(self)
		self.Subject = nil
	end)
end

local function setPosition(self, udim2: UDim2, deltaTime: number?, fraction: Vector2?)
	local position = udim2 + self.OffsetPosition
	self.LocalPosition = Vector2.new(udim2.X.Offset, udim2.Y.Offset)
	setSmoothPosition(self, self.Smoothness, position, deltaTime, fraction)
end

--[[={
	@link Camera.md
}=]]

function camera.new(scene: Scene): Camera
	local self = eventEmitter.new()
	self:SetClassName(script.Name)
	self.OffsetPosition = UDim2.fromOffset(0, 0)
	self.LocalPosition = Vector2.zero
	self.Limits = Vector2.zero
	self.FollowSubject = true
	self.Scene = scene.Id
	self.Smoothness = 0.7
	self.Instance = scene.Instance:WaitForChild("GameFrame")
	local defaultSubject = character.new()
	self.Subject = defaultSubject
	self.SubjectDestroyConnection = nil
	bindSubject(self, defaultSubject)

	return setmetatable(self, camera)
end

--[[={
	@desc Gets the camera position
	@link udim2.link
}=]]

function camera:GetPosition(): UDim2
	return self.Instance.Position
end

--[[={
	@desc Sets the camera position, if it is called repeatedly pass the time since the last call so Smoothness does not depend on how often it is called
	@link void.link
}=]]

function camera:SetPosition(udim2: UDim2, deltaTime: number?)
	setPosition(self, udim2, deltaTime)
end

--[[={
	@desc Sets the camera subject
	@link void.link
}=]]

function camera:SetSubject(subject: Character)
	bindSubject(self, subject)
end

--[[={
	@desc Position the camera in a centered location relative to the provided object, deltaTime works as in SetPosition
	@link void.link
}=]]

function camera:LookTo(object: StaticObject, deltaTime: number?)
	assert(object:IsA("StaticObject"), ("StaticObject expected, got %s"):format(typeof(object)))
	local resolution = workspace.CurrentCamera.ViewportSize
	local center = resolution / 2

	local target = (object.Instance :: ImageLabel).Position
	target = Vector2.new(target.X.Offset, target.Y.Offset)

	local result = center + (center - target)

	-- A physical object is a fraction of a pixel ahead of its instance, following where it really is
	-- keeps the distance to it steady while it moves
	local subpixel = (object :: any).__subpixel
	setPosition(self, UDim2.fromOffset(result.X, result.Y), deltaTime, if subpixel then -subpixel else nil)
end

--[[={
	@desc This class is included on every scene, it's used to move you around the scene
	@about
		@Instance {Frame} The frame which contains the objects of the scene, the camera moves it to show another part of the scene
		@SubjectDestroyConnection {Connection?} The connection which detects when the subject is destroyed
		@Subject This property defines the object which is going to follow the camera
		@OffsetPosition This property serves to move as many pixels as you want the camera to adjust it to a desired position
		@LocalPosition This property is used to move the camera internally
		@Scene This is the Scene Id of the camera
		@Limits This property marks the limits to move the camera, for example, if you set `Vector2.new(0.5, 0.5)` the camera will move only when it reaches the limit
		@FollowSubject This property defines if the camera is going to follow the defined subject
		@Smoothness This property defines the smoothness with which the camera will move, it only works in a range between 0 and 1
}=]]

return setmetatable(camera, eventEmitter)
