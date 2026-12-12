# [Extended from BaseClass](BaseClass.md) Connection 
This class is used in the event emitter class, its used to manage a listener
	 
# Properties

## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) Active
Defines if the connection is active or not
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) EventId
The id of the linked event

## [Event](https://github.com/notreux/UpsideEngine/blob/main/Types/luau/header.luau) Event
The event which the connection listens to
  


# Methods
## [thread?](https://create.roblox.com/docs/reference/engine/libraries/coroutine) Wait(`seconds: number?`) 
 Wait until the event gets fired, if seconds were specified, once the specified seconds have elapsed, it will stop waiting
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) Disconnect() 
 Deletes the connection and the listener
	


# Events
There is no events for this class


