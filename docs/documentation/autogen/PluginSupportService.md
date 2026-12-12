# [Extended from EventEmitter](EventEmitter.md) PluginSupportService 
This class save and build the engine data
 
# Properties



# Methods
## [PluginContentReport](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) LoadPluginContent(`source: string?`) 
 Loads the engine data stored in the "UpsideEngineDB" attribute of replicated storage, when it ends sets the attribute as an empty table. It never throws: it returns a report with the scenes that were loaded (`Scenes`), the ones that could not be loaded (`Failed`) and, when the stored data could not be read at all, `Success` as false and the reason in `Error`. The data to load can be given as a string instead of taking it from the attribute
	
## [(boolean, string?)](https://create.roblox.com/docs/scripting/luau/booleans) SavePluginContent(`content: {}`) 
 Saves the engine data in replicated storage as attribute with the name "UpsideEngineDB" can be useful to create plugins. Returns true when the data is stored, with a message if a part of it had to be kept as it was stored before, and false with the reason when nothing was written
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) UnloadScene(`scene: Scene`) 
 Destroys a scene with everything that is in it: its objects, its environments and its camera. Destroying only the scene leaves all of that behind
	


# Events
There is no events for this class


