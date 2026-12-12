# [Extended from EventEmitter](EventEmitter.md) Request 
This class is used for the client replication
	 
# Properties

## [RequestContent](https://github.com/notreux/UpsideEngine/blob/main/Types/luau/header.luau) Content
The content of the request
  
## [number?](https://create.roblox.com/docs/scripting/luau/numbers) ClientId
The UserId of the client which sent the request if exists 



# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) Send(`content: Dictionary<string, any>`) 
 Sends the request to the server
	
## [void](https://create.roblox.com/docs/scripting/luau/nil) Approve() 
 The request is approved and its replicated all the clients
	
## [BaseObject](BaseObject.md) Accept() 
 Accepts the request and builds the object to be replicated
	
## [Player](https://create.roblox.com/docs/reference/engine/classes/Player) GetClient() 
 Returns the player which sent the request
	


# Events
There is no events for this class


