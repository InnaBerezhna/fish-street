# Procedural character animation in Godot 4.8 (GDScript)

**Main rule, set by the owner: gameplay goes first.** The animation layer watches the body that plays the game and never moves it.

**Start with the working code in `res://look`.** Its README explains the spring, the look layer and the skins. It grew out of a small animation kit that ran before this repository existed: a damped spring with 240 steps a second and a kick helper, a landing look-ahead, a look layer with the reactions (plop, take-off, brace, land, panic, squint, fidget, blink and double blink), and three skins on that one layer: pose pictures on a soft 7 by 5 sheet, a puppet of painted parts, and the same puppet built from stacked voxel layers. Its self-check passed on 29 December 2026. A picture of the solid skin is in [look-two/first-engine-tests](../look-two/first-engine-tests/). The rest of this note is the research behind it, and where the note and the code differ the code is right, because it was run.

Researched 2026-12-29. Class facts come from the Godot 4.8 class reference unless another version is named. "[inference]" marks my own derivation or judgement. "Checked numerically" means a small Python simulation, not a run in Godot.

## 0. The reference video

Confirmed from the video page [source: https://www.youtube.com/watch?v=lW182iq5lNQ]:

- The title is "Procedural Animation in Godot: No Keyframes, Just Code", by RookieDev, published 2026-12-09, made in Godot 4.7.
- Chapters: 0:00 Cold open, 0:40 Letting code do the animating, 0:45 The one rule, 1:35 The spring, 2:33 Warm-up: the slime, 5:04 The skeleton learns to walk, 7:17 A body that moves, and a floppy layer, 9:03 Disney's principles, as code, 9:58 Juice and gags, 11:50 Animation with unit tests, 12:40 Recap.
- The description names the rule "animation never moves the gameplay body", damped springs, "soft-body jelly on a 7×5 mesh", the reactions "brace, panic, squint, plop, fidget", a step planner, and two-bone IK.

Not confirmed: the captions came back empty, so the 240 Hz figure, the kick helper, the anchored base, the distance-driven crawl, the double blink and the eye treatment rest on the owner's summary. The description links no code repository. So the formulas below are not copied from the video.

## 1. The damped spring

Let `x` be the offset from the target, `f` the frequency in Hz, `z` the damping ratio, and `w = 2*PI*f`.

- Motion: `acceleration = -w*w*x - 2*z*w*velocity`. Stiffness is `(2*PI*f)^2` and damping is `2*z*sqrt(stiffness)` [source: https://theorangeduck.com/page/spring-roll-call].
- A ratio below 1 overshoots, 1 is critical, and above 1 is slow without overshoot [source: https://www.ryanjuckett.com/damped-springs/].

**Exact step, underdamped.** With `a = w*sqrt(1-z*z)`, `E = exp(-z*w*dt)`, `C = cos(a*dt)`, `S = sin(a*dt)` [source: https://www.ryanjuckett.com/damped-springs/]:

```
x_new = x*E*(C + z*w*S/a) + v*E*S/a
v_new = -x*E*S*(a + z*z*w*w/a) + v*E*(C - z*w*S/a)
```

This is stable for any `dt`. The same article gives the critical and overdamped cases.

**Stepped versions.** The common semi-implicit step is `v += h*accel; x += h*v`. It becomes unstable when `dt` is large for the chosen stiffness and damping [source: https://theorangeduck.com/page/spring-roll-call].

- Its limit is `w*h < 2*(sqrt(1+z*z) - z)`. At `z = 0.5` that is about 11.8 Hz with 60 Hz steps and 47 Hz with 240 Hz steps [inference, checked numerically].
- Substeps cap `h`, so a slow frame cannot push a spring past its limit.
- Stable is not the same as accurate. At 240 Hz, a kick through the plain semi-implicit step reaches only 93% of its target at 3 Hz and `z = 0.5`, and 61% at 8 Hz and `z = 1` [inference, checked numerically].
- **Recommendation:** use the centred step in snippet A. It has the same cost and is stable while `w*h < 2` (about 76 Hz with 240 Hz steps). For the springs tested (2 to 10 Hz, ratio 0.35 to 1) it landed within about 1% of the kick target at 30, 60 and 144 fps [inference, checked numerically].

**The kick.** For a spring at rest on its target, solve the underdamped motion for its first peak, which occurs at `t = acos(z)/(w*sqrt(1-z*z))` [inference, derived from Juckett's equation, checked numerically]:

```
v0 = w * X * exp( z * acos(z) / sqrt(1 - z*z) )     general case, 0 <= z < 1
v0 = w * X                                          no damping
v0 = e * w * X                                      critical, z = 1
```

The multiplier on `w * X` is 1.32 at `z = 0.2`, 1.57 at 0.35, 1.83 at 0.5 and 2.18 at 0.7. If the spring is already moving, an added kick does not land exactly on `X`, so clamp the displayed value.

## 2. Channels for a cat

All numbers are starting guesses [inference]. Tune them by eye.

| Channel | Hz | Ratio | Driven by |
|---|---|---|---|
| Body squash and stretch | 3.5 | 0.40 | Vertical speed as target, kicks for events |
| Landing impact | same spring | same | Kick to -0.10 to -0.35, scaled by impact speed |
| Lean, pitch and roll | 2.5 | 0.60 | Horizontal acceleration, clamped near 0.25 rad |
| Head lag | 4.0 | 0.55 | Body lean and turn, opposite sign |
| Ears, one spring each | 7.0 | 0.30 | Head angular change and vertical speed |
| Tail root | 2.5 | 0.35 | Body turn and lean |
| Tail tip | 1.5 | 0.25 | Angle of the previous segment |

- For the tail, use 4 to 6 segments. Each segment's target is the previous segment's current angle, and frequency falls from root to tip.
- Give the left and right ears slightly different frequencies so they never move in lockstep.

## 3. Soft-body deformation

**The rule.** Let `s` be the height scale and `h` the height from 0 at the feet to 1 at the top [inference]:

```
spread = 1/sqrt(s) in 3D, or 1/s in 2D
p(h)   = 0.4 + 3.6*h*(1-h)          0.4 at base and top, 1.3 in the middle
width  = 1 + (spread - 1)*p(h)
y      = y*s
x, z   = x*width + bend*h*h
```

The average of `p` is 1. That keeps 2D area exact and keeps the volume of a column within about 0.6% for `s` from 0.5 to 1.4 [inference, checked numerically]. If you change 0.4 to `a`, change 3.6 to `6*(1-a)`. The `h*h` bend leaves the feet planted and curves the top.

**Low-poly or blob mesh in 3D: use a vertex shader (snippet D).**

- `instance uniform` lets many characters share one material. Set values with `set_instance_shader_parameter()` [source: https://docs.godotengine.org/en/4.8/classes/class_geometryinstance3d.html].
- The mesh needs several rings of vertices up its height, or there is nothing to bulge [inference].
- Set `extra_cull_margin` so a stretched cat is not culled early. [source: https://docs.godotengine.org/en/4.8/classes/class_geometryinstance3d.html].

**Flat 7x5 grid (a sprite on a jelly sheet).**

- In 3D, use a `PlaneMesh` with `orientation = FACE_Z`, `subdivide_width = 5` and `subdivide_depth = 3` [properties: https://docs.godotengine.org/en/4.8/classes/class_planemesh.html]. That should give 7 by 5 vertices, since N subdivisions add N inner lines [inference]. Whether the video's 7×5 counts vertices or cells is unknown.
- In 2D, put a grid mesh in a `MeshInstance2D` and run the same rule in a `canvas_item` shader. Y points down there, so flip `h`.
- `Polygon2D` also works through `polygon`, `polygons`, `uv` and `internal_vertex_count`. The getter returns a copy, so assign the whole array back each frame [source: https://docs.godotengine.org/en/4.8/classes/class_polygon2d.html].
- For CPU updates, `ArrayMesh` has `surface_update_vertex_region()` [source: https://docs.godotengine.org/en/4.8/classes/class_arraymesh.html]. `ImmediateMesh` is meant for simple geometry that changes often [source: https://docs.godotengine.org/en/4.8/classes/class_immediatemesh.html].

**Sprite stack** [inference]. For slice `i` of `n`, set `h = i/(n-1)`, then:

- Position is `(bend.x*h*h, h*height*s, bend.y*h*h)`.
- Scale on X and Z is `width(h)`. Slices stay horizontal, so express lean as bend rather than rotation.
- Stretch opens gaps between slices. Cap `s` near 1.15, or add duplicate slices.
- Slices can be child nodes, or one `MultiMesh` updated with `set_instance_transform()` [method: https://docs.godotengine.org/en/4.8/classes/class_multimesh.html].

**Eyes and features.** Keep them out of the deformed mesh. Move their anchor with the same formula, but scale them with `lerp(1.0, s, 0.35)` so the face stays readable [inference; the principle is from the owner's summary].

## 4. Look-ahead reactions

- `RayCast3D` updates every physics frame and holds the result. `force_raycast_update()` refreshes it at once [source: https://docs.godotengine.org/en/4.8/classes/class_raycast3d.html].
- `ShapeCast3D` sweeps a shape, at a higher cost [source: https://docs.godotengine.org/en/4.8/classes/class_shapecast3d.html]. Use it if a ray misses ledge edges.
- Direct space queries are only safe inside `_physics_process()` [source: https://docs.godotengine.org/en/4.8/tutorials/physics/ray-casting.html].

Over flat ground with gap `d`, upward speed `vy` and gravity `g`, landing time is `(vy + sqrt(vy*vy + 2*g*d))/g` [inference, standard ballistics]. Snippet C steps along the arc instead, so it also handles ledges and slopes.

All triggers and timings below are starting guesses [inference].

| State | Trigger | Response |
|---|---|---|
| Brace | Falling, landing predicted within 0.18 s | Stretch target +0.10, legs reach down, ears back |
| Land | First floor contact after air | Kick squash by impact speed, ears and tail follow |
| Panic | Fallen more than 1.3 times the normal hop height, no landing within 0.35 s | Wide eyes, fast paddling legs, tail up. Ends at brace |
| Squint | Forward ray predicts a wall within 0.15 s at current speed | Eyes to 30% open, head pulls back |
| Plop | Spawn or respawn | Start the spring at -0.45, target 0, eyes open after 0.2 s |
| Fidget | Idle for 3 to 7 s, random | One small kick: ear flick, tail swish, weight shift |
| Blink | Every 2 to 6 s, random | Close 0.06 s, hold 0.04 s, open 0.10 s |
| Double blink | 15% of blinks | Second blink 0.12 s after the first |

Priority when several apply: land, brace, panic, squint, fidget. Blink runs separately and is suppressed during panic and squint. States only set spring targets or call `kick()`.

## 5. Walk cycles and feet

**Phase from distance** [inference]: `phase = fposmod(phase + horizontal_distance / stride_length, 1.0)`. Measure distance from the body's real position change, so a cat pushing against a wall does not walk in place. Fade leg swing out as speed reaches zero.

**Foot placement** [source: https://bigai-ai.github.io/tongsim/guides/procedural_animation, an Unreal guide whose method is engine-neutral]:

- Each leg has a swing part, where the foot travels, and a stance part, where it stays fixed in world space.
- Aim the landing point ahead of the body: `velocity * (remaining swing time + half of stance time)`.
- Ray cast down at that point for ground height, and raise the foot most at mid-swing.
- Swing usually takes 0.4 to 0.7 of the cycle.

For four legs, start with phase offsets of 0, 0.25, 0.5 and 0.75 (back left, front left, back right, front right) for a walk, and diagonal pairs at 0 and 0.5 for a trot [inference].

**Built-in tools, checked per version.** The 3D nodes need a `Skeleton3D`.

| Class | 4.4 | 4.5 | 4.6 | 4.7 | 4.8 |
|---|---|---|---|---|---|
| `SpringBoneSimulator3D`, `LookAtModifier3D` | yes | yes | yes | yes | yes |
| `BoneConstraint3D`, `ModifierBoneTarget3D` | no | yes | yes | yes | yes |
| `IKModifier3D` family | no | no | yes | yes | yes |

[sources: the `class_skeletonmodifier3d.html` page under https://docs.godotengine.org/en/ for 4.4, 4.5, 4.6, 4.7 and 4.8]

- In 4.8 the IK family is `TwoBoneIK3D`, `SplineIK3D`, `CCDIK3D`, `FABRIK3D` and `JacobianIK3D` [sources: https://docs.godotengine.org/en/4.8/classes/class_ikmodifier3d.html, https://docs.godotengine.org/en/4.8/classes/class_chainik3d.html, https://docs.godotengine.org/en/4.8/classes/class_iterateik3d.html]. `TwoBoneIK3D` requires a pole target [source: https://docs.godotengine.org/en/4.8/classes/class_twoboneik3d.html].
- `SkeletonIK3D` still exists but is deprecated [source: https://docs.godotengine.org/en/4.8/classes/class_skeletonik3d.html].
- `SpringBoneSimulator3D` is made for hair, cloth and tails, but misbehaves if it, the skeleton or its bones are scaled [source: https://docs.godotengine.org/en/4.8/classes/class_springbonesimulator3d.html]. That conflicts with squashing a parent node.
- The 2D `SkeletonModification2D` classes (two-bone IK, FABRIK, CCDIK, jiggle, look-at) exist in 4.8 but are marked experimental [source: https://docs.godotengine.org/en/4.8/classes/class_skeletonmodification2d.html].

**Recommendation:** for sprite stacks or blobs without a skeleton, none of these help, so use the `Spring` class. Choose `TwoBoneIK3D` only if the cat gets a real skeleton with visible knees [inference].

## 6. Animation never moves the gameplay body

```
Cat (CharacterBody3D)        movement script, the only one that calls move_and_slide()
  CollisionShape3D           never scaled, never animated
  Visual (Node3D)            yaw towards facing, origin at the feet
    Deform (Node3D)          snippet B: springs, squash, lean
      Body, Head, EarL, EarR, Tail, Eyes
```

- The animation layer reads `velocity`, `is_on_floor()` and position. It writes only below `Visual`.
- Keep the collider outside `Visual`. A non-uniformly scaled `CollisionShape3D` will likely misbehave [source: https://docs.godotengine.org/en/4.8/classes/class_collisionshape3d.html].
- Observe in `_physics_process()` and draw in `_process()`.
- If physics interpolation is on, set `physics_interpolation_mode` to Off on `Deform`. It still inherits the parent's smoothed motion, a behaviour fixed in 4.5 [source: https://docs.godotengine.org/en/4.8/tutorials/physics/interpolation/advanced_physics_interpolation.html].
- Useful test: run the same input with `Visual` present and removed. The body's path must be identical [inference].

## 7. Snippets

### A. Spring (not compile-checked)

```gdscript
class_name Spring
extends RefCounted

const MAX_STEP := 1.0 / 240.0

var value := 0.0
var velocity := 0.0
var target := 0.0
var frequency: float
var damping: float

func _init(hz: float, ratio: float, start := 0.0) -> void:
	frequency = hz
	damping = ratio
	value = start

func advance(delta: float) -> float:
	var dt := minf(delta, 0.1)
	if dt <= 0.0:
		return value
	var steps := ceili(dt / MAX_STEP)
	var h := dt / steps
	var w := TAU * frequency
	var a := damping * w * h
	for i in steps:
		value += velocity * h * 0.5
		velocity = (velocity * (1.0 - a) - h * w * w * (value - target)) / (1.0 + a)
		value += velocity * h * 0.5
	return value

## From rest, the first peak lands `peak` away from the target.
func kick(peak: float) -> void:
	# shortcut: ratios above 1 are treated as 1, add the acosh form if one is needed
	var z := minf(damping, 0.999)
	velocity += TAU * frequency * peak * exp(z * acos(z) / sqrt(1.0 - z * z))
```

### B. Squash and lean on the Deform node (not compile-checked)

Forward is -Z. With snippet D, send `s` and the lean to the shader instead of writing `basis`, or the squash is applied twice.

```gdscript
extends Node3D

@export var body: CharacterBody3D
@export var hard_landing_speed := 8.0

var stretch := Spring.new(3.5, 0.4, -0.45)  # starts flat: the spawn plop
var pitch := Spring.new(2.5, 0.6)
var roll := Spring.new(2.5, 0.6)
var _last_velocity := Vector3.ZERO
var _was_on_floor := true

func _physics_process(delta: float) -> void:
	var on_floor := body.is_on_floor()
	if on_floor and not _was_on_floor:
		var hit := clampf(-_last_velocity.y / hard_landing_speed, 0.0, 1.0)
		stretch.kick(-lerpf(0.10, 0.35, hit))
	stretch.target = 0.0 if on_floor else clampf(absf(body.velocity.y) * 0.02, 0.0, 0.15)

	var accel := (body.velocity - _last_velocity) / delta
	var local := get_parent_node_3d().global_basis.inverse() * accel
	pitch.target = clampf(-local.z * 0.01, -0.25, 0.25)
	roll.target = clampf(local.x * 0.01, -0.25, 0.25)

	_last_velocity = body.velocity
	_was_on_floor = on_floor

func _process(delta: float) -> void:
	var s := clampf(1.0 + stretch.advance(delta), 0.55, 1.4)
	var side := 1.0 / sqrt(s)
	var lean := Basis.from_euler(Vector3(pitch.advance(delta), 0.0, roll.advance(delta)))
	basis = lean * Basis.from_scale(Vector3(side, s, side))
```

### C. Landing predictor (not compile-checked)

Call it from `_physics_process()` while airborne. It assumes the body's origin is at the feet. Pass the same gravity the movement script uses, as a positive number.

```gdscript
class_name LandingPredictor
extends RefCounted

const STEP := 1.0 / 30.0

## Returns { time, speed, point }, or an empty Dictionary if no floor is found.
static func predict(body: CharacterBody3D, gravity: float, horizon := 0.8) -> Dictionary:
	var space := body.get_world_3d().direct_space_state
	var from := body.global_position + Vector3.UP * 0.05
	var vel := body.velocity
	var query := PhysicsRayQueryParameters3D.create(
		from, from, body.collision_mask, [body.get_rid()])
	var t := 0.0
	while t < horizon:
		var to := from + vel * STEP + Vector3.DOWN * (0.5 * gravity * STEP * STEP)
		query.from = from
		query.to = to
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			var normal: Vector3 = hit.normal
			if normal.angle_to(Vector3.UP) > body.floor_max_angle:
				return {}  # a wall comes first
			var point: Vector3 = hit.position
			var part := STEP * from.distance_to(point) / from.distance_to(to)
			return { "time": t + part, "speed": gravity * part - vel.y, "point": point }
		from = to
		vel.y -= gravity * STEP
		t += STEP
	return {}
```

### D. Soft-body vertex shader (not compile-checked)

It expects the mesh origin at the feet. The normal is approximate and ignores the bend.

```glsl
shader_type spatial;

uniform float body_height = 1.0;
instance uniform float squash = 1.0;
instance uniform vec2 bend = vec2(0.0);

void vertex() {
	float h = clamp(VERTEX.y / body_height, 0.0, 1.0);
	float spread = 1.0 / sqrt(squash);
	float width = 1.0 + (spread - 1.0) * (0.4 + 3.6 * h * (1.0 - h));
	VERTEX.xz = VERTEX.xz * width + bend * h * h;
	VERTEX.y *= squash;
	NORMAL = normalize(vec3(NORMAL.x / width, NORMAL.y / squash, NORMAL.z / width));
}
```
