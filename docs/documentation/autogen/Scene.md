# [Extended from BaseObject](BaseObject.md) Scene 
This class is useful to have a workspace and manage your project more easily
	 
# Properties

## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) Gravity
The scene gravity
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) OnlyTrackVisible
This property defines whether physics should be calculated only for visible objects
  
## [Camera](Camera.md) Camera
The scene camera
  
## [LightingEnvironment](LightingEnvironment.md) LightingEnvironment
This is the LightingEnvironment of the scene
  
## [ParticleEnvironment](ParticleEnvironment.md) ParticleEnvironment
This is the ParticleEnvironment of the scene
  
## [SoundEnvironment](SoundEnvironment.md) SoundEnvironment
This is the SoundEnvironment of the scene
  
## [ShaderEnvironment](ShaderEnvironment.md) ShaderEnvironment
This is the ShaderEnvironment of the scene

## [ObjectEnvironment](ObjectEnvironment.md) Objects
This environment stores all the objects in the scene
  
## [Folder](https://create.roblox.com/docs/reference/engine/classes/Folder) Instance
The folder which contains the instances of the scene
  


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/tables#arrays) Enable() 
 Enables the scene, which will make it process physics, lights, sounds and sprites
	
## [void](https://create.roblox.com/docs/scripting/luau/tables#arrays) Disable() 
 Disables the scene
	
## [Array&lt;BaseObject&gt;](https://create.roblox.com/docs/scripting/luau/tables#arrays) GetTaggedObjects(`tag: string`) 
 Gets all the objects with the provided tags in the scene
	
## [Raycast2dResult?](/documentation/datatypes/Raycast2DResult.html) Raycast(`info: Raycast2dParams`) 
 Casts a ray using the Raycast2dParams. If it finds an elegible object a Raycast2dResult is returned containing the results of the operations
	


# Events
There is no events for this class


