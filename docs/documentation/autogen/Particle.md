# [Extended from BaseObject](BaseObject.md) Particle 
!!! warning 
  	Currently it's recommended to use sprites to make particles/vfx, this class is in experimental state and can change a lot

  _____
  This class is used for vfx

	 
# Properties

## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) Angle
Depending on the value the particles will be more dispersed
  
## [TweenInfo](https://create.roblox.com/docs/reference/engine/datatypes/TweenInfo) Info
Is the tween info of the tween which is going to be used to move the particles
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) Enabled
When its enabled new particles can be emitted
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Rotation
Rotation in degrees applied to the emission direction (offset for theta)

## [number](https://create.roblox.com/docs/scripting/luau/numbers) MaxRate
Is the maximum amount of particles that can exist at the same time
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Units
Is the amount of particles that are existing at this moment
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Range
Is the distance that can be traveled by each particle 
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) LifeTime
The number of seconds the particle will be active before being destroyed
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Clock
Used for internal purposes
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Rate
Is the amount of particles which is going to be generated
  
## [Character](Character.md) Subject
The subject which is going to be the center of emission of the particle, a character, sprite, etc...
  
## [table](https://create.roblox.com/docs/luau/tables) Properties 
Is a table with the initial properties of the particle which is going to be generated
   
```lua
{
	Image: string,
}
```
## [table](https://create.roblox.com/docs/luau/tables) Goals 
Is a table with the goals of the particles
   
```lua
{
	Size: UDim2,
	ImageTransparency: number,
}
```


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) SetSubject(`subject: Character`) 
 Sets the subject property

## [void](https://create.roblox.com/docs/scripting/luau/nil) SetAngle(`Angle: Vector2`) 
 Sets the angle property of the particle

## [void](https://create.roblox.com/docs/scripting/luau/nil) SetMaxRate(`maxRate: number`) 
 Sets the maximum amount of particles that can exist at the same time

## [void](https://create.roblox.com/docs/scripting/luau/nil) SetRotation(`rotation: number`) 
 Sets the rotation in degrees which is applied to the direction of the emission
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) Emit(`rate: number?`) 
 Emits the specified amount of particles, if none is provided then will use as amount the Rate property
    


# Events
There is no events for this class


