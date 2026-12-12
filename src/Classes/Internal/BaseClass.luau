local upsideEngine = script.Parent.Parent.Parent
local appData = upsideEngine.AppData

local copyTable = require(upsideEngine.Lib.Util.Internal.CopyTable)
local properties = require(appData.Properties)
local data = require(appData.Data)

local environments = {
	"SoundEnvironment",
	"LightingEnvironment",
	"ParticleEnvironment",
	"ShaderEnvironment",
	"Objects",
}

local baseClass = {}
baseClass.__index = baseClass

local function set(self, clon, index)
	clon[index] = self[index]
end

function baseClass.new(): BaseClass
	local id = tostring(math.random()):split(".")[2]
	local self = {
		Id = id,
		ClassName = script.Name,
		ClassNameHistory = "",
		Name = "unamed-" .. id,
	}

	data.workSpace[self.Name] = self
	data.objects[id] = self

	return setmetatable(self, baseClass) :: any
end

function baseClass:Clone()
	local clon = self.new()
	local id = clon.Id
	local instance = clon.Instance

	copyTable(self, clon)
	clon.Instance = instance
	clon.Id = id

	for _, index in properties.Instance do
		pcall(set, self.Instance, clon.Instance, index)
	end

	return clon
end

function baseClass:SetName(name: string)
	local instance = self.Instance
	if instance then
		instance.Name = name
	end

	data.workSpace[name] = self
	data.workSpace[self.Name] = nil
	self.Name = name
end

function baseClass:Destroy()
	local scene = data.objects[self.Scene]
	local id = self.Id
	local name = self.Name

	if self.ClassNameHistory and self:IsA("EventEmitter") then
		self:Fire("Destroy")
	end

	if self.Instance then
		self.Instance:Destroy()
		data.workSpace[self.Name or ""] = nil
	end

	table.clear(self)

	-- A destroyed object that stays registered is never freed
	if id ~= nil and data.objects[id] == self then
		data.objects[id] = nil
	end

	if name ~= nil and data.workSpace[name] == self then
		data.workSpace[name] = nil
	end

	if not scene then
		return
	end

	for _, environment in environments do
		local env = scene[environment]
		if not (env and env:HasOne(id)) then
			continue
		end

		env:RemoveOne(id)
	end
end

function baseClass:IsA(className: string)
	return self.ClassNameHistory:match(className) or self.ClassName == className
end

function baseClass:SetClassName(className)
	self.ClassName = className
	self.ClassNameHistory ..= className
end

return baseClass
