# The shut gates

A paw on a shut gate opens it or says why not. The deal's gates only: the shutter is a way out and stays with `game/end/`.

```gdscript
const Gates := preload("res://game/gates/gates.gd")
solid_gates = Collide.build(town, self).gates         # in day(): keep what it returns
gates = Gates.new()
add_child(gates)

gates.start(town, stage, dressed, solid_gates)        # in morning(), BEFORE pack.start and cats.start

# the Bat button outside a fight, after ways.at_shutter:
var push: int = 2 + flow.push_more
for c: Node3D in beside:
	push = maxi(push, {"tom": 6, "grey": 1}.get(c.kind, 0))     # features/cats/design.md rule 7
gates.try(cat.position, push)
```

| Call | What it gives |
|---|---|
| `start(...)` | every gate as dealt: what was opened is shut again |
| `near(at)` | the stage's own entry for the shut gate a paw reaches (1.2 tiles, as at the shutter), or `{}` |
| `try(at, push)` | `{gate, opened, needed}`, or `{}` with no gate in reach. A tie passes |
| `opened(gate)` | sent once, as the leaf starts to swing |

- **Opened:** the leaf turns on its post, away from the paw, with `gate_hinges`. Its body leaves the solid ground at once, and its tiles in `town` become lane or stairs, as `Deal.apply` leaves an open gate, so a batted thing rolls through.
- **Refused:** `dull_knock`, and the fight's own chip shakes over the gate for about two seconds: "2 on 6 NOT ENOUGH".
- **Why `start` comes first:** the dogs' and the cats' graphs read `town`. Called after them, a gate opened before the death would still be a way for the dogs.

**The dogs.** A dog never goes through a gate that was opened that day: its graph was made in the morning with the gate shut (the notes: "a dog never passes"). It does see through it, and waits at the doorway. The gates the deal leaves open are ways for dogs, as before. [ASSUMPTION] If play says a dog should follow through, build `pack.ground` again on `opened`.

## Not here

Walking into a gate for half a second (the build note's other way, which also works with the big fish), and the "?" a gate wears until Tux knows its number.

Check:

    godot --headless --fixed-fps 60 --path . --script res://game/gates/selftest.gd
