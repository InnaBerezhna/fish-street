# The troubles of the roofs

Pigeons, the crow, cracked strips, wet tin, wires and the live one. Every number is from "Roof hazards" in `features/the-day/design.md`; what the notes leave open is marked `[ASSUMPTION]` at the top of `hazards.gd`. Nobody has played or seen it: the test runs with no window.

## The calls

```gdscript
const Hazards := preload("res://game/hazards/hazards.gd")
hazards = Hazards.new()
add_child(hazards)                                    # in day(), after Collide.build and the cat
hazards.noise.connect(pack.noise)                     # (where, radius): pigeons, or a strip that crashed. where is on the ground below
hazards.hurt.connect(_on_hurt)                        # (by): "wire". Take a heart, never the last one
hazards.thrown.connect(_on_thrown)                    # (by): "pigeons", "crow", "wire", "rail", after the throw
hazards.start(town, stage, cat, dressed)              # in morning(), after cat.put: all of it as dealt
hazards.frozen = true                                 # a fight or a cut-scene; false afterwards. start() also ends it
```

It needs the cat's parent to hold the `Collide` node, as `game/main.gd` does, and `dressed` as `Dress.dress` returned it. It sets `cat.grip`, and holds the cat's `_run` during a throw, because `throw()` only goes up.

## What the player sees

| Trouble | Before it bites | What it does |
|---|---|---|
| Pigeons | four birds on the roof | a run within 2 tiles throws him 2.5 tiles back; they are gone until morning |
| Crow | a ring shadow circles; at the caw a coral ring marks the spot | strikes the mark 0.8 s later and throws him 3 tiles |
| Cracked strip | coral edges and cracks; it trembles | opens after 0.35 s: a steep chute into the lane beside it, or a pit 2 deep where there is no lane |
| Wet tin, puddle | pale water on it | `cat.grip` is 0.2 |
| Wire, rail | marigold posts on a wire | a run of 0.2 s shakes him off to the side |
| Live wire | a coral bolt over each post grows for 1.8 s, then 1.2 s of sparks | one `hurt` for each burst |

A chimney within one tile is cover. A broken strip really is open: the solid boxes under it are swapped for what is left, and `start` puts them back. `Collide.height_at` still gives the old roof there, and the house is still drawn whole, with a dark patch for the hole.

## The test

    godot --headless --fixed-fps 60 --path . --script res://game/hazards/selftest.gd

It names no seed: it searches the first 100 for a day that deals each kind of trouble, and fails with `FINDING FOR THE LEAD` if none does.
