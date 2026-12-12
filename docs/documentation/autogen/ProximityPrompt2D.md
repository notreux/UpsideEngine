# [Extended from Sprite](Sprite.md) ProximityPrompt2D 
The proximity prompt is a UI element that will show a prompt when the player is close to it, this is used to interact with objects in the game, it will show a label and a hitbox that will be used to detect when the player is close to it
	 
# Properties

## [number](https://create.roblox.com/docs/scripting/luau/numbers) Range
The range of the prompt, this will be used to detect when the prompt should be shown
        
## [string](https://create.roblox.com/docs/reference/engine/libraries/string) ActionName
The action name of the prompt, this will be used to detect when the 
        prompt is triggered, if you change the default action name you should change or 
        add a new action in the CrossPlatformService, 'Interact' by default
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) Enabled
If the prompt is enabled or not, if it is not enabled the prompt will not be shown
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) IsClosest
True if the proximity prompt is the closest one to the player
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) InRange
True if the proximity prompt is visible on the player's screen. Useful for detecting when the prompt is within interaction range
        
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) ShowIfClosest
Determines whether this proximity prompt should only be shown when it is the closest one to the player.
  If set to true, the prompt will only appear if it is the nearest among all prompts within interaction range.
  If set to false, the prompt will be shown as long as it is within range, regardless of other nearby prompts.
  The property is enabled by default
	
## [number](https://create.roblox.com/docs/scripting/luau/numbers) FadeDuration
The duration of the fade in and out of the prompt, this will be used to make the prompt appear and disappear smoothly
  
## [TextLabel](https://create.roblox.com/docs/reference/engine/classes/TextLabel) Label
The text label of the prompt, this will be shown when the prompt is active
        
## [TextButton](https://create.roblox.com/docs/reference/engine/classes/TextButton) HitboxButton
The button that will be used to trigger the proximity prompt on mobile devices
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) SecondsPerFrame

## [table](https://create.roblox.com/docs/scripting/luau/tables#arrays) LabelPositions 
A table containing the positions(as UDim2) of the label, this will be used to adjust the text to the proximity prompt sprites, position 0 will be the position on the first frame, position 1 will be the position on the second frame, etc.
   
```lua
{ UDim2 }
```


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) Attach(`object: StaticObject`) 
 Places the prompt inside the provided object, so it follows the object
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) Detach() 
 Takes the prompt out of the object it was attached to and places it back in its scene
	


# Events
|<div style="width:100%; max-size: 100%">Name</div>|<div style="width:100%; max-size: 100%">Description</div>|
|---|---|
|Triggered|Fired when the proximity prompt is triggered. This occurs when the player begins interacting with the prompt.<br>  |
|TriggerEnded|Fired when the proximity prompt interaction ends. This occurs when the player releases the interaction.<br>|



