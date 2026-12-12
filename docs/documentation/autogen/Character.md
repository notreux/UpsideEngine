# [Extended from Sprite](Sprite.md) Character 
This class is used for the player character and for npcs
	 
# Properties

## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) Anchored

## [number](https://create.roblox.com/docs/scripting/luau/numbers) Health
The amount of health of the character
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) MaxHealth
The maximum amount of health of the character 
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) WalkSpeed
The walk speed of the character
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) JumpPower
The jump power of the character
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) IsJumping
Set to true when the character is jumping
	


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) UpdateHealth(`Health: number`) 
 Updates the amount of health of the character 
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) Jump(`jumpPower: number?`) 
 The character jumps with the provided jump power, if none is provided it will use the JumpPower property as value 
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) MoveTo(`target: Vector2`) 
 The character walks to the provided position at its WalkSpeed, until it gets there, something blocks its way or MoveTo is called again. Seen from the side it only walks to the X of the position
	


# Events
|<div style="width:100%; max-size: 100%">Name</div>|<div style="width:100%; max-size: 100%">Description</div>|
|---|---|
|Died|Fired when the health of the character is updated to 0 or less<br>  |
|HealthChanged|Fired when the health of the character is updated and the character is still alive<br>|



