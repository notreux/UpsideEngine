# [Extended from BaseObject](BaseObject.md) ReactiveLabel 
UI element that renders text with a typewriter effect, text animations and supports roblox rich text. 
	 
# Properties

## [Enum.Font](https://create.roblox.com/docs/reference/engine/enums/Font) Font
The font used for displaying text.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) FontSize
The font size of the text.
  
## [string](https://create.roblox.com/docs/reference/engine/libraries/string) Text
The text content to be rendered.
  
## [Enum.HorizontalAlignment](https://create.roblox.com/docs/reference/engine/enums/HorizontalAlignment) HorizontalAlignment
Controls how child elements are laid out horizontally within the label. Enum type: Enum.HorizontalAlignment
        
## [Enum.VerticalAlignment](https://create.roblox.com/docs/reference/engine/enums/VerticalAlignment) VerticalAlignment
Controls how child elements are laid out vertically within the label. Enum type: Enum.VerticalAlignment
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) TextTransparency

## [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) TextColor3
The color of the text.
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) TextScaled
Determines if the text scales automatically.
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) Animated
If true, renders text progressively like a typewriter.
  
## [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) TextStrokeColor3
The stroke (outline) color for the text.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) TextStrokeTransparency
Transparency of the text stroke.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) TextStrokeThickness
Thickness of the text stroke.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) CharactersPerSecond
 The number of characters rendered per second.
  
## [string](https://create.roblox.com/docs/reference/engine/libraries/string) TypingSoundId
The sound asset ID played during typing.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) TypingSoundVolume
The volume of the typing sound.
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) StopSoundOnFinish
If true, stops the typing sound once rendering is complete.
  
## [table](https://create.roblox.com/docs/luau/tables) PauseDelays 
A table defining additional pause durations after certain characters (e.g., comma, period).
  Example of PauseDelays usage:
  ```
  {
  	[","] = 0.25, -- pause 0.25 seconds after a comma
  	["."] = 0.5,  -- pause 0.5 seconds after a period
  	["?"] = 0.5,  -- pause 0.5 seconds after a question mark
  }
  ```
 
```lua
{
	[","]: number,
	["."]: number,
	["?"]: number,
}
```
## [Frame](https://create.roblox.com/docs/reference/engine/classes/Frame) Instance
The frame which contains the rendered text.
  


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) Render() 
 Renders the label text with a typewriter effect, yielding during animations.
	


# Events
There is no events for this class


