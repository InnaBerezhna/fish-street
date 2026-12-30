# Sprite stacks: the ten loose things

A stack is one thing drawn as flat slices: one mesh, one draw call. Animals stay the soft-body animals in `res://look/animals`; stacks are for things.

## Put one in a street

The game must run Jolt. Add the node, then set its position.

```gdscript
extends Node3D
const Stack := preload("res://look/stack/stack.gd")

func _ready() -> void:
	Stack.ground_mask = 1            # once: shades lie on the town's ground (layer 1), also under a falling thing

	var tin := Stack.body("tin")     # RigidBody3D on layer 4 "loose things", hits layers 1 to 4
	tin.position = Vector3(0, 2, 0)  # its foot
	add_child(tin)
	tin.struck.connect(func(speed: float) -> void: print("tin struck at ", speed))   # over 1 m/s: noise, dust, hurt
	tin.get_node("look").nudge(1.0, Vector3(-1, 0, 0))   # rock the look alone, as if hit from there
```

| Call | Body mass | Signal when struck | What the player does with it |
|---|---|---|---|
| `Stack.body("crate")` | 8 kg | `struck(speed)` | a step one tile high; batted, it rolls into dogs |
| `Stack.body("pot")` | 4 kg | `struck(speed)` | batted off a ledge onto a dog; the noise calls dogs |
| `Stack.body("barrel")` | 8 kg | `struck(speed)` | rolls down a line of dogs |
| `Stack.body("washer")` | 12 kg | `struck(speed)` | pawed on, it rattles and pulls dogs to it |
| `Stack.body("lamp")` | fixed | none | a dog under its hood cannot be pounced from above |
| `Stack.body("boat")` | 16 kg | `struck(speed)` | a hull to lie low in; a step on the quay |
| `Stack.body("bell")` | fixed (hangs) | none; ring it with `nudge` | the grey cat's ring draws one dog; the tower's marks the day |
| `Stack.body("tin")` | 2 kg | `struck(speed)` | batted off a ledge; the clatter turns heads |
| `Stack.body("fish")` | 2 kg | `struck(speed)` | carried and dropped as bait |
| `Stack.body("big_fish")` | 2 kg | `struck(speed)` | the day's goal, carried home |

**Strap means fixed.** `Stack.make("crate", {"strapped": true})`, the same for `"barrel"`, draws two dark ink bands round it: same size, top and cream rim. A crate or barrel with no strap (`Stack.body`) can be pushed.

- A fixed thing never moves, so it sends no signal. The game decides when it is rung or hit.
- The washer's and boat's masses are this kit's choice, not the design's. Change `"weight"` in `KINDS` (body mass is twice it).
- For a look with no physics (a carried fish, a far-off or frozen cat): `var s := Stack.make("fish")`, hung under your own visual node. `Stack.make("tux")` is the stack cat: one piece, no walking legs.
- `s.heading = angle` turns it (0 faces +Z). `s.squash(0.3)` is a landing.

## Sorting and light

Nothing to set. Stacks write depth, so walls, animals and each other hide them correctly, and ground marks lie under them. With `res://look/look.gd` present they take its dusk tint and fight freeze. Keep the camera outside a thing's box.

## Add a thing

One entry in `KINDS` in `res://look/stack/stack.gd` (metres, foot at y = 0, faces +Z). Then `Stack.body("stool")`.

```gdscript
"stool": {
	"use": "What the player does with it.",
	"pal": [WOOD, INK], "feel": [5.0, 0.4], "weight": 2.0,
	"solids": [
		slab(0, 0.35, 0.45, 0.3, 0.3),
		pill(0, Vector3(0, 0, 0), Vector3(0, 0.4, 0), 0.08, 0.08),
	],
},
```

## Cost (on the machine that built the kit, 1920 by 1080, MSAA 8x; not timed on a weak GPU)

| View | GPU a frame | Draw calls |
|---|---|---|
| empty | 0.40 ms | |
| 60 things and their shades | 1.02 ms | 58 |
| the same at three-times zoom | 1.46 ms | |

A later run, with other work on the machine, read 1.37, 1.79 and 1.89 ms. Springs: 3.5 microseconds a pile. Slice memory is shared by every copy of a kind: crate 2.8 MB, pot 1.7, barrel 2.0, washer 2.3, lamp 3.2, boat 3.0, bell 2.6, tin 1.2, fish 0.6, big fish 0.8. A kind is built the first time it is made, so make each kind once while loading.

## Check and look

```
godot --headless --path . --script res://look/stack/selftest.gd
godot --path . res://look/gallery.tscn -- --only stack
```
