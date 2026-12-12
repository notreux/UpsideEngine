# [Extended from Environment](Environment.md) LightingEnvironment 
This class is one of the most important components of a scene, is used to manage everything related with the light 
	 
# Properties

## [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) AmbientColor
This is the color of every pixel of the ambient, we can say is the darkness color
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) AmbientTransparency
This is the transparency of the ambient, we can say is the darkness transparency
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) UpdateFrequency
This is the seconds between every update of the pixels in the screen
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) LightIntensity
This is the intensity for all the lights in the scene
  
## [Enum.ResamplerMode](https://create.roblox.com/docs/reference/engine/enums/ResamplerMode) LightStyle
Determines the light rendering mode, there are two modes Enum.ResamplerMode.Pixelated and Enum.ResamplerMode.Default, the default value is Enum.ResamplerMode.Pixelated
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) ChunkColumns
Determines the number of columns for the chunks, the number of rows is calculated automatically, the default value is 1

## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) ChunkResolution
Determines the resolution for every chunk of the screen
  
## [Frame](https://create.roblox.com/docs/reference/engine/classes/Frame) Instance
The frame where the lights and the darkness of the scene are drawn
  


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) DrawPixels() 
 Draws the pixels for the scene with the specified resolution
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) UpdateScreen() 
 Updates the position, the transparency and the color of the ambient
	


# Events
There is no events for this class


