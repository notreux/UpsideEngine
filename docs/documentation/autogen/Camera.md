# [Extended from EventEmitter](EventEmitter.md) Camera 
This class is included on every scene, it's used to move you around the scene
	 
# Properties

## [UDim2](https://create.roblox.com/docs/reference/engine/datatypes/UDim2) OffsetPosition
This property serves to move as many pixels as you want the camera to adjust it to a desired position
  
## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) LocalPosition
This property is used to move the camera internally
  
## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) Limits
This property marks the limits to move the camera, for example, if you set `Vector2.new(0.5, 0.5)` the camera will move only when it reaches the limit
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) FollowSubject
This property defines if the camera is going to follow the defined subject
  
## [string](https://create.roblox.com/docs/reference/engine/libraries/string) Scene
This is the Scene Id of the camera
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Smoothness
This property defines the smoothness with which the camera will move, it only works in a range between 0 and 1

## [Frame](https://create.roblox.com/docs/reference/engine/classes/Frame) Instance
The frame which contains the objects of the scene, the camera moves it to show another part of the scene
  
## [Character](Character.md) Subject
This property defines the object which is going to follow the camera
  
## [Connection?](Connection.md) SubjectDestroyConnection
The connection which detects when the subject is destroyed
  


# Methods
## [UDim2](https://create.roblox.com/docs/reference/engine/datatypes/UDim2) GetPosition() 
 Gets the camera position
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) SetPosition(`udim2: UDim2, deltaTime: number?`) 
 Sets the camera position, if it is called repeatedly pass the time since the last call so Smoothness does not depend on how often it is called
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) SetSubject(`subject: Character`) 
 Sets the camera subject
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) LookTo(`object: StaticObject, deltaTime: number?`) 
 Position the camera in a centered location relative to the provided object, deltaTime works as in SetPosition
	


# Events
There is no events for this class


