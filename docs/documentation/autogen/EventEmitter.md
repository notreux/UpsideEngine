# [Extended from BaseClass](BaseClass.md) EventEmitter 
The event emitter is used to manage the events of a class
	 
# Properties

## [Dictionary&lt;string, Event&gt;](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) EventsStorage
This table store all the events of the class
	


# Methods
## [Connection](Connection.md) On(`name: string, callback: (...any) -> ...any`) 
 Executes the provided function when the specified event gets fired
	
## [Connection](Connection.md) Once(`name: string, callback: (...any) -> ...any`) 
 Executes the provided function when the specified event gets fired, but only once
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) Fire(`name: string, ...`) 
 Triggers an event with the specified arguments
	


# Events
|<div style="width:100%; max-size: 100%">Name</div>|<div style="width:100%; max-size: 100%">Description</div>|
|---|---|
|Destroy|Fired when the object is being destroyed, before its content is cleared<br>|



