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

# Changelog v3.3.1

## Summary

Bugfix release focused on frame-rate independent physics, tiled-floor jump reliability, heartbeat overhead, and lighting resize behavior.

---

### Fixed

- Fixed fixed-timestep scheduling dropping fractional frame time, which made physics run slow at high FPS caps.
- Fixed physics steps discarding the fraction of a pixel of every movement. Slow objects did not move at all, faster ones lost part of every step, and an object could rest a fraction of a pixel above the floor with `IsGrounded` flickering, which caused the intermittent jump failures on tiled/block floors.
- Fixed collision corrections pointing the wrong way depending on how the collision was detected, which pushed objects sideways at tile seams or through the far side of a shape.
- Fixed circle hitboxes missing collisions or getting no correction against other circles and against the corners of other shapes.
- Fixed the default character controller depending on the frame rate, the velocity is now set before every physics step instead of once per frame.
- Fixed jump presses shorter than a frame being lost and the mobile jump button never releasing the jump action.
- Fixed the camera `Limits` mode dropping the fraction of a pixel of every step.
- Fixed proximity prompts repeatedly creating fade tweens while their visible state had not changed.
- Fixed parallax tracker filtering so only tracked `Parallax` objects are processed.
- Fixed lighting chunks keeping the initial Roblox screen resolution after automatic viewport resize.
- Fixed light serialization mutating the original light table and made point/spot lights use the light center consistently.
- Kept actor variable updates direct for lighting/shader data so actor-side serialization always receives raw scene objects.

### Changed

- Every frame now splits its time in equal physics steps of about 1/250 of a second instead of running a variable number of fixed steps, so what is on screen advances evenly from frame to frame.
- Physics always runs before the camera and parallax trackers in a step, and the camera follows the real position of its subject, so the subject does not shake on screen.
- `Camera.Smoothness` no longer depends on the step length and the camera now reaches its target exactly. `Camera:SetPosition` and `Camera:LookTo` accept an optional `deltaTime`.
- Retuned the internal walk, jump and gravity scales so characters keep the speed and the jump they showed on screen before the sub-pixel fix: 150 of `WalkSpeed` is about 500 pixels per second and 150 of `JumpPower` jumps about 235 pixels high in 0.75 seconds. Speeds are now proportional to `WalkSpeed`, before they were rounded down in jumps of 250 pixels per second.
- The default controller stops the character once it is slower than 140 pixels per second with no movement input, instead of letting friction slow it down for another second.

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

