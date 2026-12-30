# The Godot technology list

**Main rule: gameplay goes first.** Each tool below is here because of something the player feels, sees or hears.

Which parts of Godot 4.8 to use, which addons to consider, and what to stay away from.

Checked on 30 December 2026. Facts come from the official release pages, the 4.8 manual, the 4.8 class reference and the addons' own repositories. One thing was run: a script in the installed Godot 4.8 stable confirmed that every class, method, property and project setting named below exists. No addon was installed or run.

How to read the claims:

- A linked claim was read at that link, or in the source file that the linked page is built from.
- **(advice)** is our own judgement for this game.
- **(unconfirmed)** could not be checked against a primary source.

Three research notes in [tech/](tech/) cover their own subjects and are not repeated here: [godot-looks.md](tech/godot-looks.md) (shaders, outlines, halftone), [procedural-animation.md](tech/procedural-animation.md) (springs, squash, soft body) and [sprite-stacking.md](tech/sprite-stacking.md). The code that came out of them is in `res://look`.

## 1. Use these

| Area | Tool | What the player gets | Kind |
|---|---|---|---|
| Movement | `CharacterBody3D` with `move_and_slide()` | Tight, predictable running and jumping | Built-in |
| Physics engine | Jolt Physics | Stable contacts, crates that tumble properly | Built-in |
| Landing on dogs | `ShapeCast3D` pointing down | A stomp that counts when it looks like it should | Built-in |
| Level collision | One `StaticBody3D` per area with many box shapes | No tripping on seams between grid blocks | Built-in |
| Camera | `Camera3D` and a short follow script | Smooth view, look-ahead, shake on hits | Built-in and own code |
| Hit-stop | `Engine.time_scale` with a real-time timer | Hits that feel heavy | Built-in |
| Animal motion | The spring kit in `res://look` | Living, squashy animals | Own code |
| Menu and number motion | `Tween` | Snappy pops and slides | Built-in |
| Trails | `Trail3D` (new in 4.8) | Claw swipes and dash ribbons | Built-in |
| Dust and stars | `GPUParticles3D`, one-shot | Readable landings and hits | Built-in |
| Look | `spatial` shaders, one sun, Linear tonemap | Exact flat colours, dots and ink | Built-in |
| Screen effects | `CanvasLayer` with a `ColorRect` shader | Flashes, wipes, dot corners | Built-in |
| Interface | `Control` nodes, one `Theme`, offset transforms | A fast slanted comic menu that works on a pad | Built-in |
| Interface sound | Theme sound items (new in 4.8) | Every button answers with a sound | Built-in |
| Fight music | `AudioStreamSynchronized` | Layers that join in as the fight heats up | Built-in |
| Repeated sounds | `AudioStreamRandomizer` | Footsteps that do not sound like a machine | Built-in |
| Made-in-code sound | `AudioStreamWAV` filled once at start | A full sound set with no sound files | Built-in |
| Input | Input actions and `start_joy_vibration()` | Same controls on keys and pad, with rumble | Built-in |
| Seeded runs | One `RandomNumberGenerator` per system | The same seed gives the same town | Built-in |
| Tests | `godot --headless --script` | Fewer broken builds late at night | Built-in |
| Addons | None required | Less to learn, less to break | See section 14 |

## 2. What changed in 4.6, 4.7 and 4.8

Only changes that matter to this game are listed.

**Godot 4.6**

- Jolt became the default 3D physics engine for new projects. [Release page](https://godotengine.org/releases/4.6/)
- A new inverse kinematics family arrived, including `TwoBoneIK3D`. [Release page](https://godotengine.org/releases/4.6/) It needs a skeleton, so the code-built animals do not use it (advice).
- Glow is now blended before tonemapping, with Screen as the default mode. Screen is clearly brighter than the old mode. [Migration guide](https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.6.html)
- `Control.pivot_offset_ratio` sets a pivot as a fraction of the size, so `Vector2(0.5, 0.5)` is always the centre. [Release page](https://godotengine.org/releases/4.6/)
- Mouse focus and keyboard or pad focus are now separate, so a clicked button no longer shows the pad outline. [Release page](https://godotengine.org/releases/4.6/)
- Script profiling works with outside tracing tools such as Tracy and Instruments. [Release page](https://godotengine.org/releases/4.6/)
- New Windows projects use Direct3D 12 by default. [Release page](https://godotengine.org/releases/4.6/)

**Godot 4.7**

- Offset transforms let a `Control` move, turn or scale without disturbing its container. [Release page](https://godotengine.org/releases/4.7/)
- `Tween.tween_await()` pauses a tween until a signal arrives. [Release page](https://godotengine.org/releases/4.7/)
- 3D rendering can be scaled with nearest-neighbour filtering, for crisp pixels. [Release page](https://godotengine.org/releases/4.7/)
- Particles gained separate scale and rotation on each 3D axis. [Release page](https://godotengine.org/releases/4.7/)
- You can download export templates for one platform only. [Release page](https://godotengine.org/releases/4.7/)
- New projects use the `canvas_items` stretch mode and the `expand` aspect. [Migration guide](https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.7.html)
- Keyboard and mouse events no longer use device number 0, because a pad can have that number. [Migration guide](https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.7.html)
- If a parent method declares a return type, the child method now inherits it and must return something. [Migration guide](https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.7.html)

**Godot 4.8, released 10 December 2026**

- `Trail3D` draws ribbons behind moving things. [Release page](https://godotengine.org/releases/4.8/)
- Themes can hold sounds for common interface events. [Release page](https://godotengine.org/releases/4.8/)
- `Label` and `RichTextLabel` can shrink or grow their text to fit. [Release page](https://godotengine.org/releases/4.8/) See the warning in section 15.
- A new focus rule called Balloon chooses the next button for pad users in new projects. [Migration guide](https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.8.html)
- New projects ignore the pad when the game window is not in front. [Migration guide](https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.8.html)
- Alt+Enter, or Ctrl+Cmd+F on a Mac, switches full screen without any code. [Migration guide](https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.8.html)
- Directional lights gained screen-space contact shadows. [Changelog](https://github.com/godotengine/godot/blob/4.8-stable/CHANGELOG.md)
- Exporting without a window used to give wrong per-object shader values. That was fixed. [GH-120794](https://github.com/godotengine/godot/pull/120794)
- `AnimationTree` nodes can send signals when they finish. [Release page](https://godotengine.org/releases/4.8/)

## 3. Camera

- **Follow.** Move a pivot toward the cat with exponential smoothing, `1.0 - exp(-rate * delta)`, so it feels the same at any frame rate. Start near rate 8 (advice).
- **Look-ahead.** Aim about 1 to 2 metres ahead of the cat's horizontal speed, and ease the aim separately from the follow. Follow height slowly, so small hops do not shake the view (advice).
- **Shake.** Keep one "trauma" number from 0 to 1. Hits add to it, real time drains it, and its square drives smooth noise. Write the result to the camera's `h_offset` and `v_offset`, which shift the view without moving the camera node. [Camera3D](https://docs.godotengine.org/en/4.8/classes/class_camera3d.html)
- **Smooth motion.** Physics interpolation is off by default. [ProjectSettings](https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html) If you turn it on, move the camera by hand in `_process()`, because eyes notice camera steps most. [Manual](https://docs.godotengine.org/en/4.8/tutorials/physics/interpolation/advanced_physics_interpolation.html)
- After any teleport with interpolation on, call `reset_physics_interpolation()`. [Manual](https://docs.godotengine.org/en/4.8/tutorials/physics/interpolation/using_physics_interpolation.html)
- Give players a shake slider that goes down to zero (advice).

## 4. Physics and movement

- **Body.** `CharacterBody3D` is made for bodies moved by script and detects walls and slopes. Call `move_and_slide()` inside `_physics_process()`. [CharacterBody3D](https://docs.godotengine.org/en/4.8/classes/class_characterbody3d.html)
- **Floor snap.** `floor_snap_length` starts at 0.1 metres and keeps the cat on slopes. [CharacterBody3D](https://docs.godotengine.org/en/4.8/classes/class_characterbody3d.html)
- **Jump feel.** Write coyote time, jump buffering, variable jump height and faster falling yourself. Start with about 0.1 seconds for the first two (advice).
- **Stomp.** `ShapeCast3D` sweeps a whole shape and can report several hits. [ShapeCast3D](https://docs.godotengine.org/en/4.8/classes/class_shapecast3d.html) Sweep a shape slightly wider than the cat's feet while it falls, and count a dog hit only when the cat is above the dog (advice).
- **Seams in a grid level.** Jolt smooths over inner edges between shapes of the same body. It does not do this between two separate bodies. [Manual](https://docs.godotengine.org/en/4.8/tutorials/physics/using_jolt_physics.html) For `move_and_slide()` this help is already on. [ProjectSettings](https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html)
- So put many `CollisionShape3D` boxes under one `StaticBody3D`, and merge neighbouring boxes into longer ones when the level is built from data (advice).
- **Check the engine.** A project file without the physics line uses the older Godot Physics. This project's `project.godot` sets `physics/3d/physics_engine` to `Jolt Physics`. Keep that line. [ProjectSettings](https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html)
- **Loose things, two kinds.** Anything a rule or a jump depends on (a crate a cat stands on, a crate that rolls 5 tiles when batted) is an `AnimatableBody3D` moved by code, so it ends on the same tile every time. Clutter that only scatters (cans, pots, fish heads) is a `RigidBody3D`, and it may never block a route (advice). On both, the wobble belongs to the look layer. Checked on Jolt in 4.8: a dropped `RigidBody3D` crate comes to rest on a floor and moves when shoved.
- **Layers.** `project.godot` names five: 1 town, 2 cats, 3 dogs, 4 loose things, 5 triggers. A layer is what a body is, and a mask is what it looks for. A starting set: a cat's body looks for the town and loose things; the stomp cast looks for dogs only; the look-ahead ray looks for the town and loose things and leaves out the cat's own body; a dog's sight ray looks for the town and cats (advice).
- **Soft bodies.** `SoftBody3D` works best with Jolt. [SoftBody3D](https://docs.godotengine.org/en/4.8/classes/class_softbody3d.html) Use it only for something like a flag. The animals should keep the project's shader-based soft body, which never touches gameplay (advice).

## 5. Animation

- **Animals.** Use the spring kit in `res://look`, explained in [procedural-animation.md](tech/procedural-animation.md). The animation watches the body and never moves it.
- **Tween.** Use it for things with a start and an end: menus, numbers, fight lunges. `set_ignore_time_scale(true)` keeps interface motion going during hit-stop. [Tween](https://docs.godotengine.org/en/4.8/classes/class_tween.html)
- **Fight timing.** A tween chain with `tween_await()` can wait for "hit landed" and then continue. That suits an attack sequence. [Release page](https://godotengine.org/releases/4.7/)
- **AnimationTree.** Skip it. It blends recorded clips, and this game has none (advice).
- **SpringBoneSimulator3D.** It wiggles tails and hair on a skeleton, but does not behave well when the skeleton or bones are scaled. [Class page](https://docs.godotengine.org/en/4.8/classes/class_springbonesimulator3d.html) Squash and stretch scales things, so skip it (advice).
- **TwoBoneIK3D.** It needs a skeleton and a pole target. [Class page](https://docs.godotengine.org/en/4.8/classes/class_twoboneik3d.html) Skip it for the jam (advice).

## 6. Hits, particles and trails

One function, `feedback(size, position)`, should fire everything for a hit, so small and big hits stay in proportion (advice).

| Size | Shake added | Freeze | Particles | Example |
|---|---|---|---|---|
| Small | 0.1 to 0.2 | None | 0 to 4 | Footstep, menu move |
| Medium | 0.3 to 0.5 | 0.04 to 0.06 s | 6 to 12 | Landing on a dog |
| Large | 0.7 to 1.0 | 0.10 to 0.15 s | 20 to 40 | Finishing blow |

These are starting numbers from the project's `game-feel` skill. Tune them by eye.

- **Hit-stop.** Lower `Engine.time_scale` to about 0.05, because the class page advises keeping it above zero. It does not slow sound. [Engine](https://docs.godotengine.org/en/4.8/classes/class_engine.html)
- Restore it with `create_timer(0.06, true, false, true)`. The last value makes the timer ignore the slowdown. [SceneTree](https://docs.godotengine.org/en/4.8/classes/class_scenetree.html)
- Let one script own the freeze. If two hits overlap, the later end time wins (advice).
- **Trail3D.** Use it for claw swipes, dashes and thrown fish. Its default lifetime is 0.2 seconds, and by default it faces the camera. [Trail3D](https://docs.godotengine.org/en/4.8/classes/class_trail3d.html)
- Only one trail per node is active. Turning `emitting` back on clears the old ribbon. Colours cannot go brighter than 1. [Trail3D](https://docs.godotengine.org/en/4.8/classes/class_trail3d.html)
- Call `clear()` when you teleport the node, so it does not draw a line across town (advice).
- **Particles.** Use one-shot `GPUParticles3D` with small flat meshes, such as stars and puffs. Set the number once and reuse the nodes (advice).
- Show each effect once during loading. The engine prepares most shaders early, but 2D elements and late changes can still cause a hitch. [Manual](https://docs.godotengine.org/en/4.8/tutorials/performance/pipeline_compilations.html)

## 7. Shaders, light and screen effects

[godot-looks.md](tech/godot-looks.md) holds the proven recipe. This section adds only what helps choose tools.

- **Per-object values.** Use `instance uniform` for flash, squash and tint, so many animals share one material. The setter is `set_instance_shader_parameter()`. [GeometryInstance3D](https://docs.godotengine.org/en/4.8/classes/class_geometryinstance3d.html)
- **Screen effects.** A `CanvasLayer` with a full-size `ColorRect` is the simplest route the manual gives. [Manual](https://docs.godotengine.org/en/4.8/tutorials/shaders/custom_postprocessing.html)
- **Compositor.** Skip it. It is marked experimental and may change. [CompositorEffect](https://docs.godotengine.org/en/4.8/classes/class_compositoreffect.html)
- **Light.** One `DirectionalLight3D`, hard shadow, Linear tonemap, no ambient light in the shader. Add small lights only for a gameplay reason, such as a lamp that exposes a sneaking cat (advice).
- **Glow.** Leave it off. The flat look does not need it, and its defaults changed in 4.6 (advice).
- **Many copies.** `MultiMesh` draws many instances cheaply, but cannot hide single instances that are off screen. [Manual](https://docs.godotengine.org/en/4.8/tutorials/performance/using_multimesh.html) Use one per prop or street section, not one for the whole town (advice).
- **Drawing on textures.** `DrawableTexture2D` arrived in 4.7, but its drawing method is marked experimental. [Class page](https://docs.godotengine.org/en/4.8/classes/class_drawabletexture2d.html) Paw prints can be flat meshes instead (advice).

## 8. Interface

- **One Theme.** Put fonts, colours, box styles and sounds in one `Theme` resource. Changing it changes every menu (advice).
- **Slant and block shadow.** `StyleBoxFlat` has a `skew` property, and the look code uses it. [StyleBoxFlat](https://docs.godotengine.org/en/4.8/classes/class_styleboxflat.html)
- **Moving buttons inside containers.** Set `offset_transform_enabled` to true, then tween the offset values. By default the offset is only visual, so clicks still land at the old place. [Control](https://docs.godotengine.org/en/4.8/classes/class_control.html)
- **First focus.** A pad cannot do anything in a menu until code focuses one button. Call `grab_focus.call_deferred()` when each menu opens. [Manual](https://docs.godotengine.org/en/4.8/tutorials/ui/gui_navigation.html)
- **Focus path.** The engine guesses the next button. In a slanted or circular fight menu, set the focus neighbours yourself. [Manual](https://docs.godotengine.org/en/4.8/tutorials/ui/gui_navigation.html)
- **Do not use `ui_up`, `ui_accept` and the others for gameplay.** The manual warns against it, because they drive menu focus. [Manual](https://docs.godotengine.org/en/4.8/tutorials/ui/gui_navigation.html)
- **Lively text.** `RichTextLabel` has built-in wave, shake, pulse and rainbow tags. [Manual](https://docs.godotengine.org/en/4.8/tutorials/ui/bbcode_in_richtextlabel.html) Use shake for one shouted word, not whole lines (advice).
- **Interface sounds.** `Button` has theme sounds for focus, hover, press and pressing while disabled. [Button](https://docs.godotengine.org/en/4.8/classes/class_button.html) Set `audio/buses/gui_theme_bus` to an interface bus, because it starts on Master. [ProjectSettings](https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html)

## 9. Sound and music

**Buses.** Make Master, Music, Effects and Interface (advice). A misspelled bus name falls back to Master without an error, so test the names at start. This comes from the project's `godot-audio` skill.

**Music that follows the fight**

| Node type | What it does | Use here |
|---|---|---|
| `AudioStreamSynchronized` | Starts several streams at exactly the same time, each with its own volume. [Class page](https://docs.godotengine.org/en/4.8/classes/class_audiostreamsynchronized.html) | First choice. Fade in drums when the fight starts and a lead when the party is winning. |
| `AudioStreamInteractive` | Moves between clips by a transition table, for example on the next beat or bar. [Class page](https://docs.godotengine.org/en/4.8/classes/class_audiostreaminteractive.html) | Second choice, for a real change from town music to fight music. |
| `AudioStreamPlaylist` | Plays streams in order or shuffled, with a fade. [Class page](https://docs.godotengine.org/en/4.8/classes/class_audiostreamplaylist.html) | Town music only, if there are several tunes. |

- Make all layers the same length and tempo. Set them before playing, then change only the volumes with `set_sync_stream_volume()`. An open bug report from 4.3 says that swapping a layer during playback stops the sound. [Issue 101400](https://github.com/godotengine/godot/issues/101400)
- The volume call changes at once, so ease it over about half a second (advice).
- `AudioStreamWAV` has no tempo setting in its [class page](https://docs.godotengine.org/en/4.8/classes/class_audiostreamwav.html). "Next beat" changes therefore probably will not work with music built in code (unconfirmed). This is another reason to choose layers.

**Sound effects**

- `AudioStreamRandomizer` picks from a pool and varies pitch and volume. [Class page](https://docs.godotengine.org/en/4.8/classes/class_audiostreamrandomizer.html) Use it for steps, meows and hits.
- Set `max_polyphony` above 1 on players for quick sounds, or each new sound cuts off the last. This comes from the `godot-audio` skill.
- **Sound made in code.** Compute the samples once at start, put them in `AudioStreamWAV.data`, and play them like normal sounds (advice).
- Avoid `AudioStreamGenerator` for this. Its own page says it suits compiled languages better than GDScript, because the script must keep feeding it. [Class page](https://docs.godotengine.org/en/4.8/classes/class_audiostreamgenerator.html)
- **Beat timing.** Playback position moves in small jumps, so add the time since the last mix and subtract the output latency. [Manual](https://docs.godotengine.org/en/4.8/tutorials/audio/sync_with_audio.html) Read the latency once, not each frame, because the call can be slow. [AudioServer](https://docs.godotengine.org/en/4.8/classes/class_audioserver.html)

## 10. Input

- **Actions.** Name what the player does: `move_left`, `jump`, `sneak`, `confirm`. Bind both keys and pad to each (advice).
- **Stick.** `Input.get_vector()` gives a round dead zone and limits the length to 1. [Input](https://docs.godotengine.org/en/4.8/classes/class_input.html)
- **Rumble.** `start_joy_vibration(device, weak, strong, seconds)` drives the two motors. [Input](https://docs.godotengine.org/en/4.8/classes/class_input.html) The manual asks for a slider to reduce it or turn it off. [Manual](https://docs.godotengine.org/en/4.8/tutorials/inputs/controllers_gamepads_joysticks.html)
- **Mac warning.** Xbox One and Xbox Series pads do not rumble over a USB cable on macOS. [Input](https://docs.godotengine.org/en/4.8/classes/class_input.html) Test early with the pad you will show the game on, and try Bluetooth (advice).
- **Keys or pad?** Remember the type of the last real input event. Ignore tiny stick movement, or the prompts will flicker. Send one signal when it changes (advice).
- **Button pictures.** Draw them in code: a circle with a letter for pads, a rounded box for keys. `get_joy_name()` gives the pad's name, which helps choose between A/B/X/Y and PlayStation shapes. [Input](https://docs.godotengine.org/en/4.8/classes/class_input.html)
- **Unplugged pad.** Pause when `joy_connection_changed` says the active pad has gone. [Input](https://docs.godotengine.org/en/4.8/classes/class_input.html)

## 11. Seeds, data and saving

- **Seeds.** Similar seeds can give similar results, so pass them through `hash()` first. [RandomNumberGenerator](https://docs.godotengine.org/en/4.8/classes/class_randomnumbergenerator.html)
- **One generator per system.** Make separate ones for the level, loot, fights and decoration, such as `hash("%d:loot" % run_seed)`. An extra flowerpot will then not change the loot (advice).
- **Pure visuals.** Shake and particles may use ordinary random calls. They must never use a run generator (advice).
- **Saving mid-run.** Save each generator's `state` as well as its `seed`. [RandomNumberGenerator](https://docs.godotengine.org/en/4.8/classes/class_randomnumbergenerator.html) Store these big numbers as text in JSON, because JSON numbers can lose digits (advice).
- **Between engine versions.** The random method is not promised to stay the same. [RandomNumberGenerator](https://docs.godotengine.org/en/4.8/classes/class_randomnumbergenerator.html) Do not change the engine version during the jam (advice).
- **Resources.** Use custom `Resource` types for cats, dogs and moves, with typed `@export` values. Loaded resources are shared, so copy one before changing it in a fight. [Manual](https://docs.godotengine.org/en/4.8/tutorials/scripting/resources.html)
- **Save file.** Write JSON with a version number to `user://`. Write a temporary file first and then rename it, so a crash cannot ruin the old save. The `save-systems` skill has the code.

## 12. Tests

- Run a script with `godot --headless --path . --script res://tests/test_runner.gd`. [Command line manual](https://docs.godotengine.org/en/4.8/tutorials/editor/command_line_tutorial.html)
- The exit code does not reveal script errors by itself. The runner must count failures and pass the result to `quit()`, and the log must also be searched for errors. This comes from the `godot-gdscript-headless-testing` skill.
- Test these first: the same seed gives the same level, every level can be finished, fight arithmetic is right, and time returns to normal after hit-stop (advice).
- Record a fixed-speed video with `--write-movie`. Find slow drawing with `--gpu-profile`. [Command line manual](https://docs.godotengine.org/en/4.8/tutorials/editor/command_line_tutorial.html)

## 13. Export

- **Desktop first.** Templates must match the editor version exactly. Download and test them before the jam starts (advice, from the `godot-export` skill).
- **Mac.** Apps that are not signed and notarized are blocked after download, and notarizing needs an Apple developer certificate. [Manual](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_macos.html) Without one, show the game on your own computer or include the manual's opening steps (advice).
- **Web uses another renderer.** It can use only Compatibility, not Forward+. [Manual](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html) Effects that need Forward+ will be missing, so the look needs its own check (advice).
- **Web sound is limited.** The default mode has no bus effects and no procedural audio. Stream mode restores them with more delay. [Manual](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html)
- Leave web thread support off, which works better with sites such as itch.io. [Manual](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html)
- Decide on day one whether web matters. If it does, make a test export in the first few hours (advice).

## 14. Addons

**Recommendation: start with none.** Everything on this list can be done with built-in nodes or a small script. An addon also costs learning time, and an AI coding agent may remember an older version of it (advice).

Dates are from each repository on 30 December 2026. "Confirmed" means the project itself names 4.8. "Assumed" means it does not, or we found no statement.

| Addon and licence | What it would do here | Latest release | Godot 4.8 | Risk | Jam choice |
|---|---|---|---|---|---|
| [Phantom Camera](https://github.com/ramokz/phantom-camera), MIT | Follow, look-ahead and camera blends | 0.12.1.1, 2 Dec 2026 | Assumed. A [4.8 beta loading bug](https://github.com/ramokz/phantom-camera/issues/694) was closed | Medium. Recent breaking changes | Plain code. The view direction is fixed |
| [GUT](https://github.com/bitwes/Gut), MIT | Unit tests | 9.7.1, 10 Jul 2026 | Assumed. Its table stops at 4.7 | Medium | Plain test script |
| [gdUnit4](https://github.com/godot-gdunit-labs/gdUnit4), MIT | Unit and scene tests | 6.2.3, 1 Nov 2026 | Confirmed only for unreleased 7.0. The 6.2 list stops at 4.7.1 | Medium | Plain test script |
| [LimboAI](https://github.com/limbonaut/limboai), MIT | Behaviour trees and state machines for dogs | 1.9.0, 12 Dec 2026 | Confirmed. Needs 4.8 or later | Low to medium. Compiled code for each platform | Plain code. Best pick if dog behaviour grows |
| [Beehave](https://github.com/bitbrain/beehave), MIT | Behaviour trees in GDScript | 2.9.3, 18 Aug 2026 | Assumed. Lists 4.5 and later | Medium | Plain code |
| [Godot State Charts](https://github.com/derkork/godot-statecharts), MIT | State machines built from nodes | 0.22.5, 26 Jun 2026 | Assumed | Medium. Older than 4.8 | Plain `enum` and `match` |
| [gdfxr](https://github.com/timothyqiu/gdfxr), MIT | Makes retro sound effects in the editor | Version 2.1 commit, 21 Aug 2024 | Assumed | High. No commit for over two years | Plain code |
| [Input Helper](https://github.com/nathanhoad/godot_input_helper), MIT | Detects the active device and helps with rebinding | 4.8.0, 28 Dec 2026 | Confirmed. The project file names 4.8 | Low to medium. Two days old | Plain code. Consider it if you add rebinding |
| [Controller Icons](https://github.com/rsubtil/controller_icons), MIT, icons CC0 | Button pictures that match the pad | 3.1.8, 28 Jul 2026 | Assumed. Has a fix for 4.7 | Medium. Uses picture files | Draw them in code |
| [Limbo Console](https://github.com/limbonaut/limbo_console), MIT | Typed cheats such as "give fish" | 0.9.0, 12 Dec 2026 | Assumed | Low. Can be removed before release | Optional. A few debug keys are enough |
| [Debug Draw 3D](https://github.com/DmitriySalnikov/godot_debug_draw_3d), MIT | Draws jump arcs and sight cones | 1.7.3, 4 Apr 2026 | Assumed. A [4.7 editor text bug](https://github.com/DmitriySalnikov/godot_debug_draw_3d/issues/112) is open | Medium. Compiled code | Turn on Visible Collision Shapes instead |
| [Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager), MIT | Branching talk between cats | 4.3.0, 19 Dec 2026 | Confirmed. The project file names 4.8 | Low | Plain data for short lines. Best pick for real branching |

**Juice kits.** The screen shake and hit-stop addons we found are tiny and new, such as [saltmire-juice](https://github.com/saltmire/saltmire-juice) with 5 stars. Use built-in `Tween` and the hit function from section 6 (advice).

**If you adopt just one,** choose LimboAI for complex dogs or Dialogue Manager for long talks. Test it in a copy of the project first (advice).

## 15. Avoid or be careful

**Experimental or unsuitable**

- `Compositor` and `CompositorEffect` are experimental. [Class page](https://docs.godotengine.org/en/4.8/classes/class_compositor.html)
- Pad gyroscope and touchpad functions are experimental. [Input](https://docs.godotengine.org/en/4.8/classes/class_input.html)
- The separate render thread model has known crash bugs, especially with particles. Leave it at its default. [ProjectSettings](https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html)
- Leave `physics/3d/run_on_separate_thread` off. There is an [open deadlock report](https://github.com/godotengine/godot/issues/125450).

**Open bug reports that could affect this game.** These are user reports. We did not reproduce them.

| Report | What could happen | What to do |
|---|---|---|
| [126403](https://github.com/godotengine/godot/issues/126403), confirmed | Hold a disabled button until it becomes enabled, and it fires on release. New in 4.8 | In fights, check that it is the player's turn inside the button code |
| [126709](https://github.com/godotengine/godot/issues/126709) | Fit-to-size text in a `RichTextLabel` inside a scrolling box can freeze the game | Use fixed font sizes |
| [126714](https://github.com/godotengine/godot/issues/126714) | A container with a wrapping label may ignore a new position. New in 4.8 | Set speech bubbles to the top-left anchor |
| [126151](https://github.com/godotengine/godot/issues/126151), confirmed | With Jolt, a character with negative X scale misses walls and jitters | Never flip the body. Turn or flip only the visual child |
| [112315](https://github.com/godotengine/godot/issues/112315) | With Jolt, `apply_floor_snap()` on a moving platform can throw the character | Set vertical speed to zero on the floor |
| [116068](https://github.com/godotengine/godot/issues/116068) | In Forward+, per-object values can mix up on a mesh with two surfaces and different shaders | Declare the same `instance uniform` lines, in the same order, in both shaders (advice, untested) |
| [117855](https://github.com/godotengine/godot/issues/117855) | In interactive music, the old looping clip keeps playing if fade is disabled | Use automatic fade |
| [110216](https://github.com/godotengine/godot/issues/110216), confirmed | An interactive music clip cannot advance to itself | Loop the clip itself |
| [126568](https://github.com/godotengine/godot/issues/126568) | Tests may hang on exit after using `AudioStreamGenerator` | Use ready-made samples and give tests a time limit |
| [126382](https://github.com/godotengine/godot/issues/126382) and [126383](https://github.com/godotengine/godot/issues/126383) | Forward+ on a Mac may lose roughly 1 ms per frame each, compared with 4.7.2 | Use few lamps and decals. Measure on the real Mac |
| [126488](https://github.com/godotengine/godot/issues/126488) | Soft sun shadows are slower with Vulkan | Use hard shadows, which also suit the look |

**Other traps**

- Online examples for older versions may set the wrong defaults. Check glow, stretch mode and Jolt (advice).
- Stay on 4.8 stable. It was the newest stable release on the [releases list](https://github.com/godotengine/godot/releases) when checked. Do not move to a 4.9 development build (advice).

## 16. What could not be confirmed

- No addon was installed or run. "Confirmed" support is the project's own statement.
- We found no clear 4.8 statement from Phantom Camera, GUT, Beehave, Godot State Charts, gdfxr, Controller Icons, Limbo Console or Debug Draw 3D.
- We do not know whether sounds built in code as `AudioStreamWAV` play correctly in the default web sound mode. The manual only says that procedural audio is not supported there.
- We do not know whether layered or interactive music works in the default web sound mode.
- We do not know whether the halftone and ink look survives in the Compatibility renderer.
- "Next beat" music changes with `AudioStreamWAV` were judged from the class page and not tested.
- Most bug reports lack a fix date. Some may be fixed in a later 4.8 update.
- The frame rate with a whole town on screen was not measured.
- All numbers marked as advice are starting points, not tested values.
