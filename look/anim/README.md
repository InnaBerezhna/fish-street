# Procedural character animation

Both techniques you asked for are in the kit: sprite stacking is in `look/stack/` (see [its page](../stack/README.md)) and is used for things, not for the animals, and procedural animation is here, with the weak spots listed below.

| Asked for | Where it is in the code | How to see it | What is missing or weak |
|---|---|---|---|
| Sprite stacking | `stack/stack.gd`: `Stack.make`, `Stack.body` | `godot --path . res://look/gallery.tscn -- --only stack` | Ten loose things. The cats and dogs are not stacks; `Stack.make("tux")` is one piece with no walking legs. |
| Damped springs stepped at 240 Hz | `anim/spring.gd`: `advance` | Every moving animal | It takes steps of 1/240 s or smaller. A frame longer than 0.1 s counts as 0.1 s. |
| Kick helper | `anim/spring.gd`: `kick(peak)` | Land, get hurt | A damping of 1 or more is treated as just under 1 when kicked. |
| Soft body, 7 by 5 grid, keeps its volume | `anim/soft_body.gd`: `move`, `update`, `volume` | `tux-living` gallery page | Only the torso bends; head, legs and tail are stiff parts carried on the grid. The grid is flat (side view) plus a width, and volume is kept to within about 2 percent, not exactly. No page compares it with plain squash, though `set_soft(false)` on an animal does that. |
| Look-ahead: sees the ground coming and braces | `anim/probe.gd`: `Probe.landing`; `anim/feel.gd`: `_physics_process`, signal `braced` | `tux-living` gallery page, the frame called `brace` | **Does nothing until the game sets `animal.feel.ray`.** `Animal.make` does not set it. It reacts 0.14 s before touchdown (`brace_time`). |
| Look-ahead: sees a wall coming and squints | same, signal `squinted` | Only in your own game: run at a tall wall | Needs the ray, and a speed over 3 m/s. On the ground the wall must be taller than a hop. No gallery page shows it. |
| Panic on a long fall | same, signal `panicked` | Drop an animal from high up | Needs the fall to be longer than the animal's `hop`. |

The gallery pages need `godot --path . res://look/gallery.tscn -- --only animals`, then Left and Right.

## Give a new thing this layer

For a new animal that looks like a cat or a dog, add its name to `KINDS` and to `CATS` or `DOGS`, and its numbers to `spec_of`, all in `animals/animal.gd`; `Animal.make` then does everything below. For any other shape, the node that moves does this (its mesh points along +x, feet at height 0):

```gdscript
const Look := preload("res://look/look.gd")
var feel := preload("res://look/anim/feel.gd").new()
var soft := preload("res://look/anim/soft_body.gd").new()
var mat: ShaderMaterial = Look.flat(Look.TEAL, {"soft": true})   # use it on your mesh

func _ready() -> void:
	soft.setup(-0.4, 0.0, 0.8, 0.6, 0.6)       # left, bottom, length, height, whole height
	for m: ShaderMaterial in [mat, mat.next_pass]:
		m.set_shader_parameter("lat_rest", Vector4(soft.x0, soft.y0, soft.length, soft.height))
	feel.body = self
	feel.ray = preload("res://look/anim/probe.gd").flat(0.0)   # or .physics(self), or .boxes(list)
	add_child(feel)

func _process(_delta: float) -> void:
	soft.squash = feel.squash
	soft.bend = feel.lean
	var lat := soft.update()
	for m: ShaderMaterial in [mat, mat.next_pass]:
		m.set_shader_parameter("lat", lat)
	rotation.y = feel.heading
```

The layer only reads the body; it never moves it. If your game moves plain nodes, you can call `feel.feed(velocity, on_floor)` after each step. Its `gravity` is 48, the falling gravity of the movement code; change both together.

## Numbers to tune

Each spring is `Spring.new(frequency in Hz, damping)`. Higher frequency is quicker; lower damping wobbles longer.

| Part (in `anim/feel.gd`) | Frequency | Damping |
|---|---|---|
| Squash and stretch `_stretch` | 3.5 | 0.4 |
| Lean `_lean`, roll `_roll` | 2.5 | 0.6 |
| Nose up and down `_pitch` | 3.0 | 0.7 |
| Turning `_yaw` | 4.5 | 0.85 |
| Back arch `_arch` | 3.0 | 0.5 |
| Head lag `_head_x`, `_head_y` | 4.0 | 0.45 |
| Ears `_ear` | 7.0 and 6.2 | 0.3 |
| Tail, five pieces, set in `_ready` | 5.0 at the root to 2.5 at the tip | 0.35 |

`set_weight(w)` divides these frequencies (not the ears or the turning) by the square root of `w`. Each animal's `weight` is in `spec_of` in `animals/animal.gd`. The size of each push is a `kick` call in `_physics_process` and `act` in `feel.gd`.

Elsewhere: cloth is `Spring.new(2.4, 0.22)` in `anim/cloth.gd`; call `bounce()` on the sheet when a cat lands (nothing in the kit calls it for you). Each stacked thing has its own `"feel": [frequency, damping]` in `KINDS` in `stack/stack.gd`.
