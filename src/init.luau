local types = require(script["init.d"])
local upsideEngine = require(script.UpsideEngine)

local runService = game:GetService("RunService")
local isServer = runService:IsServer()

local function destroy()
	if isServer or not script.Lib:FindFirstChild("Data") then
		return
	end
	script.AppData.Data:Destroy()
	script.Lib.Class:Destroy()
end

for _, scr in script.Runtime:GetChildren() do
	if scr.Name:match(".spec") or not scr:IsA("ModuleScript") then
		continue
	end

	coroutine.wrap(require)(scr)
end

task.delay(0.1, destroy)

-- The types of the engine, to write them as UpsideEngine.Scene. UpsideTyper writes the lines between
-- these two comments
-- <exported types>
export type Dictionary<k, v> = types.Dictionary<k, v>
export type Array<v> = types.Array<v>
export type AuthorityType = types.AuthorityType
export type RobloxSound = types.RobloxSound
export type Event = types.Event
export type ShadingParams = types.ShadingParams
export type RequestContent = types.RequestContent
export type Raycast2dResult = types.Raycast2dResult
export type Raycast2dParams = types.Raycast2dParams
export type UpsideEngineInput = types.UpsideEngineInput
export type SpriteAnimation = types.SpriteAnimation
export type PluginContentReport = types.PluginContentReport
export type BaseClass = types.BaseClass
export type BaseObject = types.BaseObject
export type Camera = types.Camera
export type Connection = types.Connection
export type EventEmitter = types.EventEmitter
export type LightingEnvironment = types.LightingEnvironment
export type ObjectEnvironment = types.ObjectEnvironment
export type ParticleEnvironment = types.ParticleEnvironment
export type Request = types.Request
export type ShaderEnvironment = types.ShaderEnvironment
export type SoundEnvironment = types.SoundEnvironment
export type Character = types.Character
export type Environment = types.Environment
export type Fluid = types.Fluid
export type Light = types.Light
export type Parallax = types.Parallax
export type Particle = types.Particle
export type PhysicalObject = types.PhysicalObject
export type ProximityPrompt2D = types.ProximityPrompt2D
export type ReactiveLabel = types.ReactiveLabel
export type Scene = types.Scene
export type Shader = types.Shader
export type Sound = types.Sound
export type Sprite = types.Sprite
export type StaticObject = types.StaticObject
export type TextTag = types.TextTag
export type AuthorityService = types.AuthorityService
export type CrossPlatformService = types.CrossPlatformService
export type NetworkingService = types.NetworkingService
export type PluginSupportService = types.PluginSupportService
export type SceneManager = types.SceneManager
export type TextTagService = types.TextTagService
-- </exported types>

return (upsideEngine :: any) :: types.upsideEngine
