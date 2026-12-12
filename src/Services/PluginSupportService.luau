local ue = script.Parent.Parent
local classes = ue.Classes

local data = require(ue.AppData.Data)
local properties = require(ue.AppData.Properties)
local eventEmitter = require(classes.Internal.EventEmitter)

local encoder = require(ue.Lib.Util).Encoder
local httpService = game:GetService("HttpService")
local runService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")

local isStudio = runService:IsStudio()
local isClient = runService:IsClient()

local sceneManager = require(ue.Services.SceneManager)
local objects = data.objects

local pluginSupportService = {}
pluginSupportService.__index = pluginSupportService

local DATABASE = "UpsideEngineDB"
local MAX_DEPTH = 64

-- Stands for an object that is stored somewhere else in the same scene. Versions of the engine that
-- don't know it take it for an object of a class that does not exist and skip it
local REFERENCE = "@Ref"

-- State of a running game and things that every object builds for itself, neither saved nor loaded
local transient = {
	EventsStorage = true,
	Collisions = true,
	ChromaticAberration = true,
	ChromaticAberrationConnection = true,
	SubjectDestroyConnection = true,
}

-- What an object is, it is decided when the object is built and never taken from the saved data
local identity = {
	Id = true,
	ClassName = true,
	ClassNameHistory = true,
}

-- Properties stored for the instance of an object, besides the ones that are replicated
local guiProperties = { "Visible", "AnchorPoint", "BackgroundTransparency", "BackgroundColor3", "ClipsDescendants" }
local soundProperties = { "SoundId", "Volume", "Looped", "PlaybackSpeed" }

-- Instances that the constructor of a class adds to the instance of the object, stored along with it
local childProperties = {
	Parallax = {
		Content = { "Image", "ImageColor3", "ImageTransparency", "ResampleMode" },
	},
}

-- Scenes of the last load that could not be built, exactly as they were stored. They are written back
-- on every save, a scene that fails to load must not be erased by the next save
local unloaded = {}
local loadedClasses = {}

function pluginSupportService.new()
	local self = eventEmitter.new()
	return setmetatable(self, pluginSupportService)
end

local function read(object, index)
	return object[index]
end

local function write(object, index, value)
	object[index] = value
end

local function isTransient(index)
	return typeof(index) == "string" and (transient[index] or string.sub(index, 1, 2) == "__")
end

local function isObject(value)
	return typeof(value) == "table"
		and typeof(rawget(value, "ClassName")) == "string"
		and typeof(rawget(value, "Id")) == "string"
end

-- A destroyed object is an empty table that still has the metatable of its class
local function isDestroyed(value)
	return next(value) == nil and getmetatable(value) ~= nil
end

local function isEnvironment(object)
	return typeof(rawget(object, "Content")) == "table" and typeof(rawget(object, "Count")) == "number"
end

local function count(list)
	local amount = 0
	for _ in next, list do
		amount += 1
	end

	return amount
end

local function clone(value)
	local result = {}
	for index, child in next, value do
		result[index] = if typeof(child) == "table" then clone(child) else child
	end

	return result
end

local function findClass(className)
	if loadedClasses[className] ~= nil then
		return loadedClasses[className]
	end

	local module = classes.Public:FindFirstChild(className)
	local class = false

	if module and module:IsA("ModuleScript") then
		local sucess, result = pcall(require, module)
		if sucess and typeof(result) == "table" and typeof(result.new) == "function" then
			class = result
		end
	end

	loadedClasses[className] = class
	return class
end

--------------------------------------------------------------------------------------------------------
-- Unloading
--------------------------------------------------------------------------------------------------------

local function destroyObject(object)
	local id = rawget(object, "Id")
	local name = rawget(object, "Name")
	pcall(object.Destroy, object)

	if objects[id] == object then
		objects[id] = nil
	end

	if name ~= nil and data.workSpace[name] == object then
		data.workSpace[name] = nil
	end
end

-- Every object that can be reached from the given one and that is not part of another scene
local function collectObjects(root, sceneId)
	local found = {}
	local seen = { [root] = true }
	local pending = { root }

	while #pending > 0 do
		local value = table.remove(pending)

		if isObject(value) then
			local owner = rawget(value, "Scene")
			local isForeign = if value.ClassName == "Scene"
				then value ~= root
				else value ~= root and owner ~= nil and owner ~= sceneId and owner ~= "SceneId"

			if isForeign then
				continue
			end

			table.insert(found, value)
		end

		for index, child in next, value do
			if typeof(child) ~= "table" or seen[child] or index == "EventsStorage" then
				continue
			end

			seen[child] = true
			table.insert(pending, child)
		end
	end

	return found
end

local function unloadObject(root, sceneId)
	if not isObject(root) then
		return
	end

	local found = collectObjects(root, sceneId)
	for _, object in found do
		if object ~= root then
			destroyObject(object)
		end
	end

	destroyObject(root)
end

--------------------------------------------------------------------------------------------------------
-- Saving
--------------------------------------------------------------------------------------------------------

local function readProperties(instance, list, result)
	for _, property in list do
		local sucess, value = pcall(read, instance, property)
		if sucess then
			result[property] = value
		end
	end
end

local function readInstance(instance, owner, index, state)
	if index == "MirrorSource" then
		-- It is the instance of another object, what is stored is which object
		local source = state.owners[instance]
		return if source then { ClassName = REFERENCE, Id = source.Id } else nil
	end

	local result = {}
	local isGui = instance:IsA("GuiObject")

	if isGui then
		readProperties(instance, properties.Instance, result)
	end

	if index ~= "Instance" or not state.owners[instance] then
		return result
	elseif isGui then
		readProperties(instance, guiProperties, result)
	elseif instance:IsA("Sound") then
		readProperties(instance, soundProperties, result)
	end

	for name, list in childProperties[owner.ClassName] or {} do
		local child = instance:FindFirstChild(name)
		if child then
			result[name] = {}
			readProperties(child, list, result[name])
		end
	end

	return result
end

local function serialize(source, state, depth)
	assert(depth <= MAX_DEPTH, "the data is nested too deep")

	local saved = state.copies[source]
	if saved then
		return clone(saved)
	end

	local result = {}
	local object = isObject(source)
	state.stack[source] = true

	for index, value in next, source do
		local indexType = typeof(index)
		if (indexType ~= "string" and indexType ~= "number") or (object and isTransient(index)) then
			continue
		end

		local valueType = typeof(value)
		if valueType == "table" then
			if isDestroyed(value) or rawget(value, "ClassName") == "Connection" then
				continue
			elseif state.stack[value] then
				-- It is being stored right now and this is a way back to it: two objects that hold each other
				if isObject(value) then
					result[index] = { ClassName = REFERENCE, Id = value.Id }
				end

				continue
			end

			result[index] = serialize(value, state, depth + 1)
		elseif valueType == "Instance" then
			result[index] = readInstance(value, source, index, state)
		elseif valueType ~= "function" and valueType ~= "thread" and valueType ~= "userdata" then
			result[index] = value
		end
	end

	state.stack[source] = nil
	if object then
		state.copies[source] = result
	end

	return result
end

local function serializeScene(scene)
	local state = {
		stack = {},
		copies = {},
		owners = {},
	}

	local content = typeof(scene.Objects) == "table" and scene.Objects.Content
	for _, object in next, content or {} do
		if isObject(object) and typeof(object.Instance) == "Instance" then
			state.owners[object.Instance] = object
		end
	end

	return serialize(scene, state, 0)
end

--------------------------------------------------------------------------------------------------------
-- Loading
--------------------------------------------------------------------------------------------------------

local fill, assign, resolve

local function assignId(object, id)
	local previous = object.Id
	if object.ClassName == "Scene" then
		sceneManager.Scenes[previous] = nil
		sceneManager.ActiveScenes[previous] = nil

		sceneManager.Scenes[id] = object
		sceneManager.ActiveScenes[id] = object
	end

	if objects[previous] == object then
		objects[previous] = nil
	end

	objects[id] = object
	object.Id = id
end

local function rename(object, name)
	if typeof(name) == "string" and object.Name ~= name then
		pcall(object.SetName, object, name)
	end
end

-- The default object that a loaded one took the place of, it is destroyed when the scene is ready
local function replace(current, target, state)
	if current ~= target and isObject(current) and not state.loaded[current] then
		state.orphans[current] = true
	end
end

local function applyProperties(instance, list)
	for property, value in next, list do
		if typeof(value) == "table" then
			local sucess, child = pcall(instance.FindFirstChild, instance, property)
			if sucess and child then
				applyProperties(child, value)
			end

			continue
		end

		pcall(write, instance, property, value)
	end
end

local function link(parent, index, target, current, state)
	if index == "Subject" and typeof(parent.SetSubject) == "function" then
		-- The subject is given through the method of the object, once every object is in the scene
		if target ~= current then
			table.insert(state.subjects, { Owner = parent, Subject = target })
			replace(current, target, state)
		end

		return
	end

	parent[index] = target
	replace(current, target, state)
end

function resolve(value, current, state)
	local id = if typeof(value.Id) == "string" then value.Id else nil
	local known = id and state.byId[id]

	if known then
		-- An object of the scene has one single copy that counts, the one that the scene holds,
		-- every other place where it was stored gets that same object
		local saved = state.canonical[id]
		if saved and not state.filled[id] then
			state.filled[id] = true
			fill(known, saved, state)
		end

		return known
	end

	local object
	if isObject(current) and current.ClassName == value.ClassName and not state.loaded[current] then
		object = current
	else
		local class = findClass(value.ClassName)
		if not class then
			return nil
		end

		object = class.new()
	end

	state.loaded[object] = true
	if id then
		assignId(object, id)
		state.byId[id] = object
	end

	fill(object, value, state)
	return object
end

local function fillContent(environment, content, state)
	local result = {}
	local amount = 0

	for index, value in next, content do
		if typeof(value) == "table" then
			local className = value.ClassName
			local holder = {}

			if className == REFERENCE then
				holder[1] = state.byId[value.Id]
			elseif typeof(className) == "string" then
				holder[1] = if string.sub(className, 1, 1) == "@" then nil else resolve(value, nil, state)
			elseif next(value) ~= nil then
				pcall(assign, holder, 1, value, state)
			end

			-- An empty table is what was left of a destroyed object
			value = holder[1]
		end

		if value ~= nil then
			result[index] = value
			amount += 1
		end
	end

	environment.Content = result
	environment.Count = amount
end

function fill(object, value, state)
	local known = isObject(object)
	local environment = known and isEnvironment(object)

	for index, item in next, value do
		if known and (identity[index] or isTransient(index)) then
			continue
		elseif environment and (index == "Content" or index == "Count") then
			continue
		end

		pcall(assign, object, index, item, state)
	end

	if environment and typeof(value.Content) == "table" then
		fillContent(object, value.Content, state)
	end
end

function assign(parent, index, value, state)
	if typeof(value) ~= "table" then
		parent[index] = value
		return
	end

	local current = parent[index]
	local className = value.ClassName

	if typeof(current) == "Instance" then
		applyProperties(current, value)
		return
	elseif index == "Instance" then
		return
	elseif index == "MirrorSource" then
		local source = className == REFERENCE and state.byId[value.Id]
		if source and typeof(source.Instance) == "Instance" then
			parent[index] = source.Instance
		end

		return
	end

	if className == REFERENCE then
		local target = state.byId[value.Id]
		if target then
			link(parent, index, target, current, state)
		end

		return
	elseif typeof(className) == "string" then
		local target = if string.sub(className, 1, 1) == "@" then nil else resolve(value, current, state)
		if target then
			link(parent, index, target, current, state)
		end

		return
	end

	if isObject(current) then
		-- Data without a class for a property that holds an object, the object stays
		fill(current, value, state)
		return
	end

	if index == "Hitbox" and typeof(value[1]) == "Vector2" then
		for i, v in value do
			value[i] = Vector3.new(v.X, v.Y)
		end
	end

	-- A table is taken as it was saved. Mixing it with the default one would bring back
	-- what was removed from it: points of a hitbox, sprites, tags...
	local result = {}
	fill(result, value, state)

	parent[index] = result
end

local function build(class, saved, key, state)
	local object = class.new()
	local id = if typeof(saved.Id) == "string" then saved.Id else tostring(key)

	state.loaded[object] = true
	state.byId[id] = object

	assignId(object, id)
	rename(object, saved.Name)

	return object, id
end

local function buildScene(key, sceneData, state)
	local sceneClass = findClass("Scene")
	assert(sceneClass, "the Scene class is missing")

	local id = if typeof(sceneData.Id) == "string" then sceneData.Id else tostring(key)
	local previous = sceneManager.Scenes[id]
	if previous then
		unloadObject(previous, id)
	end

	local scene = build(sceneClass, sceneData, key, state)
	state.scene = scene

	-- Before "Objects" was an environment it was the list of objects itself
	local saved = sceneData.Objects
	local content = {}
	if typeof(saved) == "table" then
		content = if typeof(saved.Content) == "table" then saved.Content else saved
	end

	local sceneObjects = {}
	for index, objectData in next, content do
		local className = typeof(objectData) == "table" and objectData.ClassName
		local class = typeof(className) == "string" and findClass(className)
		if not class then
			continue
		end

		local objectId = if typeof(objectData.Id) == "string" then objectData.Id else tostring(index)
		if state.byId[objectId] then
			continue
		end

		local object = build(class, objectData, index, state)
		state.canonical[objectId] = objectData
		table.insert(sceneObjects, object)
	end

	for _, object in sceneObjects do
		if not state.filled[object.Id] then
			state.filled[object.Id] = true
			fill(object, state.canonical[object.Id], state)
		end
	end

	for index, value in next, sceneData do
		if index ~= "Objects" and not identity[index] and not isTransient(index) then
			pcall(assign, scene, index, value, state)
		end
	end

	if typeof(saved) == "table" and typeof(saved.Content) == "table" then
		if typeof(saved.Id) == "string" then
			assignId(scene.Objects, saved.Id)
		end

		fill(scene.Objects, saved, state)
	else
		fillContent(scene.Objects, content, state)
	end

	-- Everything that the engine finds in the objects of a scene is taken for an object
	for index, value in next, scene.Objects.Content do
		if not isObject(value) then
			scene.Objects.Content[index] = nil
		end
	end

	local gameFrame = scene.Instance:FindFirstChild("GameFrame")
	for _, object in sceneObjects do
		if typeof(object.SetScene) ~= "function" then
			continue
		end

		pcall(write, object.Instance, "Parent", gameFrame)
		pcall(object.SetScene, object, scene)
	end

	for _, object in sceneObjects do
		if object.ClassName == "Environment" then
			-- The objects of an environment made by the user belong to the scene too
			for _, member in next, object.Content do
				if isObject(member) and typeof(member.SetScene) == "function" then
					pcall(member.SetScene, member, scene)
				end
			end
		end

		local shader = rawget(object, "Shader")
		if isObject(shader) and state.canonical[shader.Id] and typeof(object.SetShader) == "function" then
			pcall(object.SetShader, object, shader)
		end
	end

	for _, entry in state.subjects do
		local owner, subject = entry.Owner, entry.Subject
		if not pcall(owner.SetSubject, owner, subject) then
			owner.Subject = subject
		end
	end

	for orphan in state.orphans do
		unloadObject(orphan, id)
	end

	for _, name in { "Objects", "LightingEnvironment", "ParticleEnvironment", "SoundEnvironment", "ShaderEnvironment" } do
		local environment = scene[name]
		if typeof(environment) == "table" and typeof(environment.Content) == "table" then
			environment.Count = count(environment.Content)
		end
	end

	scene.Camera.Scene = scene.Id
	return scene
end

local function loadScene(key, sceneData)
	assert(typeof(sceneData) == "table", "the scene is not a table")
	assert(sceneData.ClassName == "Scene", "the data does not belong to a scene")

	local state = {
		byId = {},
		loaded = {},
		canonical = {},
		filled = {},
		subjects = {},
		orphans = {},
	}

	local sucess, result = pcall(buildScene, key, sceneData, state)
	if sucess then
		return result
	end

	-- Nothing of a scene that could not be finished is left around
	for object in state.loaded do
		if object ~= state.scene then
			pcall(destroyObject, object)
		end
	end

	if state.scene then
		pcall(destroyObject, state.scene)
	end

	error(result, 0)
end

--[[={
	@desc Loads the engine data stored in the "UpsideEngineDB" attribute of replicated storage, when it ends sets the attribute as an empty table. It never throws: it returns a report with the scenes that were loaded (`Scenes`), the ones that could not be loaded (`Failed`) and, when the stored data could not be read at all, `Success` as false and the reason in `Error`. The data to load can be given as a string instead of taking it from the attribute
	@link dictionary.link
}=]]

function pluginSupportService:LoadPluginContent(source: string?): PluginContentReport
	local report = {
		Success = true,
		Error = nil,
		Scenes = {},
		Failed = {},
	}

	local fromAttribute = source == nil
	if fromAttribute then
		source = replicatedStorage:GetAttribute(DATABASE)
	end

	table.clear(unloaded)
	if source == nil or source == "" then
		return report
	elseif typeof(source) ~= "string" then
		report.Success = false
		report.Error = "The stored data is not a string"

		return report
	end

	local sucess, db = pcall(encoder.Decode, source)
	if not sucess or typeof(db) ~= "table" then
		report.Success = false
		report.Error = "The stored data cannot be read: " .. tostring(db)

		return report
	end

	for key, sceneData in next, db do
		local loaded, result = pcall(loadScene, key, sceneData)
		if loaded then
			table.insert(report.Scenes, result)
			continue
		end

		table.insert(report.Failed, {
			Id = key,
			Name = typeof(sceneData) == "table" and sceneData.Name or nil,
			Error = tostring(result),
		})
	end

	if #report.Failed > 0 then
		-- Kept as they are stored, the decoded copy has been changed while trying to build them
		local decoded, raw = pcall(httpService.JSONDecode, httpService, source)
		for _, failure in report.Failed do
			unloaded[failure.Id] = if decoded and typeof(raw) == "table" then raw[failure.Id] else nil
		end
	end

	if fromAttribute and isClient and runService:IsRunning() then
		replicatedStorage:SetAttribute(DATABASE, "{}")
	end

	return report
end

--[[={
	@desc Saves the engine data in replicated storage as attribute with the name "UpsideEngineDB" can be useful to create plugins. Returns true when the data is stored, with a message if a part of it had to be kept as it was stored before, and false with the reason when nothing was written
	@tsreturns LuaTuple<[boolean, string | undefined]>
	@link boolean.link
}=]]

function pluginSupportService:SavePluginContent(content: {}): (boolean, string?)
	if not isStudio then
		return false, "The plugin content can only be saved in studio"
	end

	local previous = replicatedStorage:GetAttribute(DATABASE)
	local stored = nil
	local result = {}
	local warnings = {}

	for key, scene in next, content or {} do
		if not isObject(scene) or scene.ClassName ~= "Scene" then
			continue
		end

		local sucess, sceneData = pcall(serializeScene, scene)
		if sucess then
			result[scene.Id] = sceneData
			continue
		end

		-- What was stored for this scene is worth more than nothing
		if stored == nil then
			local decoded, raw = pcall(httpService.JSONDecode, httpService, previous)
			stored = if decoded and typeof(raw) == "table" then raw else {}
		end

		result[scene.Id] = stored[scene.Id] or stored[key]
		table.insert(warnings, ('the scene "%s" could not be saved (%s)'):format(tostring(scene.Name), tostring(sceneData)))
	end

	for key, sceneData in next, unloaded do
		if result[key] == nil then
			result[key] = if typeof(sceneData) == "table" then clone(sceneData) else sceneData
		end
	end

	local encoded, json = pcall(encoder.Encode, result)
	if not encoded or typeof(json) ~= "string" then
		return false, "The data could not be encoded: " .. tostring(json)
	end

	-- What cannot be read back is never stored
	local readable, decoded = pcall(httpService.JSONDecode, httpService, json)
	if not readable or typeof(decoded) ~= "table" then
		return false, "The encoded data cannot be read back: " .. tostring(decoded)
	end

	if previous ~= json then
		local written, message = pcall(replicatedStorage.SetAttribute, replicatedStorage, DATABASE, json)
		if not written or replicatedStorage:GetAttribute(DATABASE) ~= json then
			pcall(replicatedStorage.SetAttribute, replicatedStorage, DATABASE, previous)
			return false, "The data could not be stored: " .. tostring(message or "the attribute did not keep it")
		end
	end

	return true, if #warnings > 0 then table.concat(warnings, ", ") else nil
end

--[[={
	@desc Destroys a scene with everything that is in it: its objects, its environments and its camera. Destroying only the scene leaves all of that behind
	@link void.link
}=]]

function pluginSupportService:UnloadScene(scene: Scene)
	if isObject(scene) and scene.ClassName == "Scene" then
		unloadObject(scene, scene.Id)
	end
end

--[[={
	@desc This class save and build the engine data
}=]]

return setmetatable(pluginSupportService, eventEmitter).new()
