# [Extended from BaseClass](BaseClass.md) TextTag 
Class representing a text tag for UpsideEngine.
	 
# Properties

## [string](https://create.roblox.com/docs/reference/engine/libraries/string) TagName
The tag name that defines a rendering style.
  
## ["letter" | "word"](https://create.roblox.com/docs/reference/engine/libraries/string) DisplayMode
Display mode, either "letter" (character by character) or "word" (word by word).
  
## [string](https://create.roblox.com/docs/reference/engine/libraries/string) TypingSoundId
The sound asset ID played during typing.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) TypingSoundVolume
Volume of the typing sound.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) WordsPerSecond
Typing speed expressed in words per second.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) IdleTime
Idle time.
  


# Methods
## [void](void.md) SetTagName(`tagName: string`) 
 Sets the tag name and updates its registration in TextTagService.
	
## [void](void.md) SetDisplayMode(`displayMode: "letter" | "word"`) 
 Sets the display mode with validation.
	
## [void](void.md) SetRenderFunction(`renderFunction: (label: TextLabel, index: number, args: Dictionary<string, any>) -> ()`) 
 Assigns a custom render function.
	
## [void](void.md) Destroy() 
 Removes the TextTag instance from the TextTagService.
	


# Events
There is no events for this class


