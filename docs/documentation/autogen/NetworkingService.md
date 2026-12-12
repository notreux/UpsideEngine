# [Extended from EventEmitter](EventEmitter.md) NetworkingService 
This class is used to replicate objects to other clients, for example the player character
	 
# Properties

## [number](https://create.roblox.com/docs/scripting/luau/numbers) ReplicationPerSecond
Specifies the number of replication requests per second to send when using ReplicateOnChange
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) DestroyObjectsOnLeave
If true, destroys replicated objects from other clients when they leave
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) ServerReplication
Boolean that determines if server-side replication is enabled, true by default
  
## [{ [BaseObject]: Dictionary&lt;string, any&gt; }](https://create.roblox.com/docs/luau/tables) ReplicationTarget
Table of objects from other clients currently targeted for replication
  
## [Dictionary&lt;number, Dictionary&lt;string, RequestContent&gt;&gt;](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) RequestsCache
Cache storing replication requests indexed by client (UserId)
  
## [Dictionary&lt;number, Dictionary&lt;string, BaseObject&gt;&gt;](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) PlayersData
Dictionary containing the replicated objects for each client (keyed by UserId)
  
## [Dictionary&lt;string, { ClientId: number?, Content: RequestContent }&gt;](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) Pending
Table of pending replication requests
  
## [Dictionary&lt;string, RequestContent&gt;](https://create.roblox.com/docs/scripting/luau/tables#dictionaries) Cache
Dictionary storing cached object data to optimize replication by detecting changes
	


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) Replicate(`object: BaseObject`) 
 Replicates an object to other clients

## [RBXScriptConnection](https://create.roblox.com/docs/reference/engine/datatypes/RBXScriptConnection) ReplicateOnChange(`object: BaseObject`) 
 Replicates an object and each change on it, and returns the connection that detects the changes of the object



# Events
|<div style="width:100%; max-size: 100%">Name</div>|<div style="width:100%; max-size: 100%">Description</div>|
|---|---|
|ReplicationRequest|Params -> [Request](Request.md) <br>  Fired when a request is received by the client<br>  |
|Build|Params -> [BaseObject](BaseObject.md) <br>  Fired when a request is accepted and the object to be replicated is being built<br>|



