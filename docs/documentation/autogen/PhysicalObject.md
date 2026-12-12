# [Extended from StaticObject](StaticObject.md) PhysicalObject 
This class is used to create objects with physics
	 
# Properties

## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) Force
Is the force which is applied in the moment to the object
  
## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) Velocity
Is the velocity applied to the object
  
## [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) Acceleration
Defines the rate of change of velocity for the physical object, initially set to zero.
  
## [Dictionary&lt;string, boolean&gt;](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) Collisions
This table stores all the active collisions
  
## [Dictionary&lt;string, boolean&gt;](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) CollisionBlacklist
This dictionary stores all the blacklisted objects, to blacklist an object do it like this:
  ```lua
  CollisionBlacklist[object.Id] = true
  ```
  
## [table](https://create.roblox.com/docs/scripting/luau/tables#arrays) Hitbox 
This the CollisionMask of the object
   
```lua
{ Vector3 }
```
## [string](https://create.roblox.com/docs/reference/engine/libraries/string) Shape
Specifies the geometric shape of the physical object, which can be "circle" and "custom" for polygons, custom is has box hitbox by default, also is the default shape.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Mass
The object mass, also affects collision response distribution between objects
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) GravityScale
Multiplier for gravity. Defaults to 1. Set to 0 to disable gravity for this object
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) HitboxScale
Change this property to change the hitbox size, the default value is 1
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) CollisionGroup
A number which indicates the collision group of the object, the object only can collide with other objects with the same CollisionGroup
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Friction
Determines the resistance to sliding motion between this object and another surface, influencing how quickly it slows down.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) AngularVelocity
The rotational speed of the object in degrees per second.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) AngularFriction
Determines how quickly the angular velocity decays over time.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) AngularScale
Multiplier for collision-generated spin. Defaults to 0 (disabled). Set to 1 or higher to enable angular physics.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) AngularStiffness
How strongly the object snaps to stable angles when grounded. Higher = faster settling, lower = more wobbly. Set to 0 to disable auto-stabilization.
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) Torque
The rotational force applied to the object this frame.
	
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) Anchored
This property defines if the object should have physics or not
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) CanCollide
This property defines if the object can collide with other objects
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) IsGrounded
This property indicates if the object is touching the ground
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) TrackCollisions
This property defines if the object is going to have physics and collisions or not
  


# Methods
## [void](PhysicalObject.md) ApplyForce(`force: Vector2`) 
 Applies force to the object
	
## [void](PhysicalObject.md) ApplyTorque(`torque: number`) 
 Applies torque to the object (rotational force in degrees/s²)
	


# Events
|<div style="width:100%; max-size: 100%">Name</div>|<div style="width:100%; max-size: 100%">Description</div>|
|---|---|
|Collision|Params -> [PhysicalObject](PhysicalObject.md)<br>  This event is fired when the object collides with other object<br>  |
|CollisionEnd|Params -> [PhysicalObject](PhysicalObject.md)<br>  This event is fired when the object finish the collision with other object<br>|



