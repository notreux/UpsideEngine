# Upside Engine
Upside Engine It's a 2d framework that lets you create amazing games with ease. You can use it to make platformers, puzzles, shooters, and more. Upside Engine has many features to help you design your game, such as physics, animations, sounds and more. Upside Engine is the ultimate tool for 2d game development in roblox.

[Get Started](https://notreux.github.io/UpsideEngine/tutorials/get-started/Installation.html) [Documentation](https://notreux.github.io/UpsideEngine/documentation/Welcome.html)

# Roadmap
✅ Collision Masks
✅ Parallel lighting system
✅ Angular Velocity
✅ Parallax Objects
⬜ Beams
✅ Spotlights
✅ Update outdated tests

### WARNING
Some Upside Engine features may not work if you don't have [EditableImages](https://create.roblox.com/docs/es-es/reference/engine/classes/EditableImage) enabled in your game

# Changelog v3.5.0

## Summary

Release about the size of the data of the scenes. `PluginSupportService` no longer stores the values that a new object has anyway, so the stored data takes less than a quarter of what it took and is saved in a third of the time: a scene with 4000 tiles went from 17 MB to 3.8 MB.

---

### Changed

- `PluginSupportService:SavePluginContent` leaves out the values that a new object of the same class has, which is nearly every property of a tile and of most objects. Loading builds the object first and then gives it what is stored, so those values are there without being stored.
- Data saved by older versions loads as before, and is stored without those values the next time it is saved.
- Data saved by this version still loads in older versions of the engine, from 3.3.2 on, which get the same from it as from the data with every value.
- Every stored scene carries the number of its format in `__Format`, which the loading skips.

---

# Changelog v3.4.2

## Summary

Bugfix release about what happens while an event is being fired. A listener or a wait that is added from a listener of the same event gets the next event, instead of the one that is being fired.

---

### Fixed

- Fixed a listener that is added from another listener of the same event being called in the same fire. A listener that always added another one never ended.
- Fixed `Connection:Wait` returning at once, with the event that was being fired, when it was called from a listener of that event.
- Fixed `Once` listeners that take their time being called again by the events fired meanwhile.
- Fixed `Connection:Disconnect` removing the listener of another connection when its own was already gone, as with the connection of a `Once` that was already called.
- Fixed `Fire` raising an error when a script that was waiting for the event had been resumed by something else.
- Fixed `Connection:Disconnect` raising an error when it was called a second time.
- Fixed the warning for a listener that fails losing or cutting its message. It shows the whole error.

### Changed

- An event does not use the id of a listener again. `Event` has `LastId`, the id of the last listener that was added.

---

# Changelog v3.4.1

## Summary

Release about the types and the events. The Luau and TypeScript declarations say what every property, method and event really holds, so a strict script or a roblox-ts project that uses the engine is checked against the engine as it is. Waiting for an event no longer disturbs the script afterwards.

---

### Fixed

- Fixed `Connection:Wait` with a time resuming the script later when the event came first: a `task.wait` or a wait for another event that was running by then ended early, with nothing.
- Fixed listeners not being called after the listeners around them were disconnected.
- Fixed a script that waits again for the same event getting the same event twice.
- Fixed errors raised by a script after `Connection:Wait` being lost. They are reported in the output like any other.
- Fixed `TextTag.DisplayMode` doing nothing when it was set: only `SetDisplayMode` had an effect, and the property always said `"letter"`.
- Fixed the properties that the declarations gave as an empty table, as `Instance` or as a type that did not exist. They have the type of what they hold.
- Fixed `On` and `Once` only accepting listeners without parameters.
- Fixed the declarations of `Scene:GetTaggedObjects`, which returns the objects, of `Scene:Raycast`, which returns nothing when the ray hits no object, and of `Connection:Wait`, which returns what the event was fired with.
- Fixed the methods of `TextTag` and `TextTagService` having no types.
- Fixed the errors that the TypeScript declarations had of their own.

### Changed

- The declarations and the pages of the documentation are written from the source of each class, so they say the same.
- In TypeScript the engine is declared with `export =`, as the module returns it, and `On` and `Once` know what each documented event gives to its listener.
- A class in Luau only declares what it adds to its ancestor, which the new type solver needs to tell the methods apart.

---

# Changelog v3.4.0

## Summary

Release about the data of the scenes: what `PluginSupportService` saves is now what it loads. Scenes made with the plugin no longer come back with duplicated instances, lost colors or default values mixed in, a scene that cannot be read no longer takes the others with it, and games that still run an older version of the engine keep loading what this one saves.

---

### Added

- Added `PluginSupportService:UnloadScene`, which destroys a scene together with its objects, its environments and its camera.
- `PluginSupportService:LoadPluginContent` accepts the data to load as a string and returns a report: `Success`, `Error`, the scenes it loaded in `Scenes` and the ones it could not load in `Failed`.
- `PluginSupportService:SavePluginContent` returns whether the data was stored, with a message when a part of it had to be kept as it was stored before.
- Saved scenes now keep `Color3`, `UDim`, `Rect`, `NumberRange` and `TweenInfo` values and infinite numbers, the `Visible`, `AnchorPoint`, `BackgroundTransparency`, `BackgroundColor3` and `ClipsDescendants` properties of the instances, the properties of sounds, the texture of parallax objects and the mirror source of shaders.

### Fixed

- Fixed loaded scenes having duplicated instances that no object owned.
- Fixed colors being lost when a scene was loaded: `ImageColor3`, the color of lights, `AmbientColor` and the colors of particles came back with their defaults.
- Fixed saved tables being mixed with the defaults when loaded: a hitbox saved with three points came back with four, and sprites that had been removed came back.
- Fixed the subject of particles, sounds and the camera, and the shader of an object, being loaded as separate copies instead of the object of the scene.
- Fixed `LoadPluginContent` loading nothing when a single scene or a single value could not be read. What cannot be loaded is skipped, reported and left stored as it is, so the next save does not erase it.
- Fixed `SavePluginContent` being able to replace good data with data that cannot be read back: what is written is checked first, a scene that cannot be saved keeps what was stored for it, and `NaN` values are left out.
- Fixed destroyed objects staying registered in the engine forever.

### Changed

- `LoadPluginContent` never throws, and unloads the scenes it loaded before, so it can be called again in the same session.
- Data saved by this version still loads in older versions of the engine, where the values of the new datatypes keep their defaults.

---

# Changelog v3.3.2

## Summary

Bugfix release that completes the physics fixes of 3.3.1: movement of less than a pixel per step, collision corrections, the camera, the default controller, `Character:MoveTo` and the gamepad and mobile sticks. Characters keep the speed and the jump they showed on screen.

---

### Fixed

- Fixed physics steps discarding the fraction of a pixel of every movement. Slow objects did not move at all, faster ones lost part of every step, and an object could rest a fraction of a pixel above the floor with `IsGrounded` flickering, which caused the intermittent jump failures on tiled/block floors.
- Fixed collision corrections pointing the wrong way depending on how the collision was detected, which pushed objects sideways at tile seams or through the far side of a shape.
- Fixed circle hitboxes missing collisions or getting no correction against other circles and against the corners of other shapes.
- Fixed the default character controller depending on the frame rate, the velocity is now set before every physics step instead of once per frame.
- Fixed jump presses shorter than a frame being lost and the mobile jump button never releasing the jump action.
- Fixed `Character:MoveTo`, which gave the character a single push that friction ended long before the target. It now walks at its `WalkSpeed`, at any frame rate, until it is exactly on the target, and gives up when something blocks its way.
- Fixed gamepad and mobile sticks never releasing a direction: the character kept walking after the stick was released or moved to another direction. Their vertical axis was also inverted.
- Fixed the mobile thumbstick being read as always pushed on large screens, and being ignored when moved straight up or down.
- Fixed keys staying held when they were released while `DefaultControllersEnabled` was false or there was no character, which left the character walking on its own.
- Fixed the camera `Limits` mode dropping the fraction of a pixel of every step.

### Changed

- Every frame now splits its time in equal physics steps of about 1/250 of a second instead of running a variable number of fixed steps, so what is on screen advances evenly from frame to frame.
- Physics always runs before the camera and parallax trackers in a step, and the camera follows the real position of its subject, so the subject does not shake on screen.
- `Camera.Smoothness` no longer depends on the step length and the camera now reaches its target exactly. `Camera:SetPosition` and `Camera:LookTo` accept an optional `deltaTime`.
- Retuned the internal walk, jump and gravity scales so characters keep the speed and the jump they showed on screen before the sub-pixel fix: 150 of `WalkSpeed` is about 500 pixels per second and 150 of `JumpPower` jumps about 235 pixels high in 0.75 seconds. Speeds are now proportional to `WalkSpeed`, before they were rounded down in jumps of 250 pixels per second.
- The default controller stops the character once it is slower than 140 pixels per second with no movement input, instead of letting friction slow it down for another second.
- Sticks hold up to two directions at once, so diagonals work as they do with two keys, and nothing while they are inside their dead zone. They fire `InputBegin` and `InputEnd` for every direction they enter or leave, with the action as it is written in the config (`"Up"`, before it was `"up"`).
- Seen from the side `Character:MoveTo` only walks to the X of the target.

---

# Changelog v3.2.0

## Summary

Major physics overhaul focused on performance and reliability. Introduces angular velocity, optimizes the collision pipeline, and fixes several physics behavioral issues.

**Key Features:**
- Angular velocity system with collision-generated spin and configurable properties
- Adaptive spatial hash grid for broad-phase collision optimization
- Fixed-timestep physics loop with accumulator pattern
- Improved collision response and jump reliability

---

### Added

- Angular physics properties: `AngularVelocity`, `AngularFriction`, `AngularScale`, `AngularStiffness`, `Torque`.
- `ApplyTorque()` method on `PhysicalObject`.
- Spatial hash grid for O(n) broad-phase collision detection (activates at 30+ objects).
- Continuous collision detection via velocity subdivision.
- Spring-damper stabilization system that snaps objects to stable angles when grounded.

### Changed

- Physics loop now runs at a fixed 250Hz timestep with accumulator cap to prevent death spiral on lag spikes.
- Camera and parallax trackers moved to fixed-rate loop for smoother visuals.
- Collision corrections use min/max per direction to prevent wall-squeeze flying.
- Velocity corrections clamped to never reverse direction.
- Jump uses direct velocity impulse instead of `ApplyForce` for reliability.
- GJK/EPA collision modules now use `--!native` and `--!optimize 2` for native compilation.
- Pre-allocated table buffers to reduce GC pressure.

### Fixed

- Objects flying when squeezed between walls or jumping against walls.
- Jump pausing at apex due to incorrect `IsGrounded` persistence.
- Performance regression from spatial grid table allocation (resolved with table reuse).
- Character visual judder caused by camera tracking at different rate than physics.

