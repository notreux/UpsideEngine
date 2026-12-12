# [Extended from BaseObject](BaseObject.md) Sound 
This class is used to play sounds
	 
# Properties

## [number](https://create.roblox.com/docs/scripting/luau/numbers) Range
The distance in pixels from which the sound cannot be heard
  
## [number](https://create.roblox.com/docs/scripting/luau/numbers) MaxVolume
The volume of the sound when it is heard from its subject
  
## [boolean](https://create.roblox.com/docs/scripting/luau/booleans) DistanceFading
The volume will depend on the player distance

## [Character](Character.md) Subject
The object which emits the sound, the volume depends on how far it is from the subject of the camera
  
## [Connection?](Connection.md) SubjectDestroyConnection
The connection which detects when the subject is destroyed
  
## [RobloxSound](https://create.roblox.com/docs/reference/engine/classes/Sound) Instance
The roblox sound which is played
  


# Methods
## [void](https://create.roblox.com/docs/scripting/luau/nil) SetSubject(`subject: Character, useSceneSoundGroup: boolean?`) 
 Sets the provided character as subject, if is provided a sound group, this will be the new sound group of the sound
	


# Events
There is no events for this class


