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
- **Refused:** `dull_knock`, and a line over the gate says what it needs, for example "GATE NEEDS 12, YOU PUSH 2", and on a day without a ham that it is not for today.
- **Why `start` comes first:** the dogs' and the cats' graphs read `town`. Called after them, a gate opened before the death would still be a way for the dogs.

**The dogs.** [ASSUMPTION] The game builds `pack.ground` again on `opened`, so a dog follows through a gate that Tux opened. Before, the way home with the fish would have been safe from the gate on.

**Walking into it.** `game/main.gd` calls `try` when he has walked into a gate for half a second (build rule 2), also with the big fish.

## Not here

The "?" a gate wears until Tux knows its number.

Check:

    godot --headless --fixed-fps 60 --path . --script res://game/gates/selftest.gd
