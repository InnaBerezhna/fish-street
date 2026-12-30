# Solid ground for the town

```gdscript
const Collide := preload("res://levels/collide/collide.gd")
var town := preload("res://levels/town.gd").new()
town.load_places()
var made := Collide.build(town, self)        # adds a node "Collide"; draws nothing
made.sea.body_entered.connect(_on_wet)       # a cat, dog or loose thing is in the water
for g in made.gates: if g.get_meta("weight") <= push: g.queue_free()    # or lift it: g is an AnimatableBody3D
var y := Collide.height_at(town, x, z, from_y + 0.5)   # no physics; NAN over sea, rock or nothing
```

Set `3d/physics_engine="Jolt Physics"` as the jam project does. Cats on layer 2, mask 1.

| Layer | Here |
|---|---|
| 1 town | `Ground`, `Cliff`, `Edge`, each `Gate_x_z` |
| 2 cats, 3 dogs, 4 loose things | yours; the sea senses all three |
| 5 triggers | `Sea` |

Whole town today: 11 bodies, 978 shapes (7 gates, 27 stair flights), built in about 15 ms. The counts follow the maps.

## What the movement code must know

- Stairs are one 45 degree ramp a flight. Set `floor_max_angle` to 50 degrees. A walk up a ramp covers ground at about half speed unless `floor_constant_speed` is on.
- A cat on stairs floats up to 0.4 above the drawn steps. In the middle of a stair tile it rests within 0.05 of the data.
- Kerbs are a 0.3 lip on the sea side: they stop a walk and a jump clears them.
- Wires and rails are 0.5 wide here, though drawn 0.12 wide, so that a cat can walk them.
- Cloth, planks and awnings are solid from below too (nav.gd: nothing drops through a roof). The bounce is yours.
- `Cliff` is solid. "Nobody stands on it" is yours to enforce (refuse it as floor) if a jump ever reaches one.
- `Edge` is four unseen walls round the whole map.
- A shut gate is 4 high, as nav.gd reads it. The grey view draws it 2.2 high.

## Not here

No cat controller, step-up, claw catch, bounce, camera, or navigation mesh. Loose things are not made (use the stack kit). Nothing is solid for a thing that is not a block, a thin top or a kerb (hides, pickups, the tin).

## Check

    godot --headless --path . --script res://levels/collide/selftest.gd

Then read the output: `RESULT: PASS` and no `SCRIPT ERROR` line. The command exits 1 on a failed check, but a parse error in the script exits 0. If the project does not set Jolt, the test starts itself again in a temporary project that does.

## For the jam's builder: a tap jump is lower than metrics.gd says

`metrics.gd` says of `CUT := 0.45` that "a tap keeps this much of the rise", but cutting the rising speed by 0.45 on release (as the earlier grey-box of the fight did and the town walk does) keeps only about 0.2 of the height: a quick tap rises about 0.6 tiles (0.58 let go within the crouch, 0.76 just after it) and a held jump 2.94. To keep 0.45 of the height, multiply the speed by about 0.67 (the square root of 0.45) instead. The movement note rules for the first way, the one the town walk uses, and says what to try if a tap feels too low. For the maps it changes nothing: their jump tables, `nav.gd` and the ledge heights are all measured with full, held jumps and never read `CUT`.
