# The other cats in the street

The kitten, the big tomcat and the old cat on day 1. No words, fight turns or grey cat.

```gdscript
const Cats := preload("res://game/cats/cats.gd")
var cats := Cats.new()
add_child(cats)                        # leave it at the origin; after Tux and Collide.build
cats.start(town, stage, tux)           # after tux.put(home). Again after a death: everyone is back, as new bodies
```

| Call | What it does |
|---|---|
| `cats.kitten`, `cats.tom`, `cats.old` | the bodies (`game/cat/cat.gd`). `start` makes new ones: do not keep the old |
| `cats.with_tux` | `[cats.tom]` once he has eaten, else empty |
| `cats.frozen = true` | nobody moves by this node's hand. You may fill `cats.tom.drive`. A hop of the kitten's that began is finished |
| `cats.frozen = false` | they go on; the kitten makes its own way to Tux and does not repeat what he did meanwhile |
| `cats.fed_tom()` | he eats for 3 seconds, then `act_done("tom")`, and he walks 4 to 8 tiles behind Tux |
| `cats.light_spent(n)` | `n` is the steps spent today, in all: 1, 2, 3. The old cat walks that many stops, in order |

| Signal | When |
|---|---|
| `act_done("tom")` | he has eaten: spend a step |
| `stop_walked(i)` | Tux was beside the old cat from the start of stop `i` to its end |
| `stop_lost(i)` | he was, and then ran or fell more than 3 tiles behind. It comes at once; the old cat goes on |
| `kitten_cries` | once, when it first cannot follow. It is quiet until it has been back with Tux |

## Good to know
- The old cat's stops are the last points of the three `old` rows, `stop-1` to `stop-3`. He walks 17 seconds to the first.
- The kitten is moved along Tux's trail, not driven: its own physics is off, and its `velocity` is 0.
- `start` builds two walking graphs in a thread, 1.5 seconds, once for each town. A call that needs them sooner waits.
- `Ground.way` is not used: on dog ground alone, home and the tomcat's wall are cut off. The graphs hold the kit's own edges (`levels/nav.gd`).

## What the lead has to do

- Check that the fish lies within 2 tiles in front of the tomcat before `fed_tom()`.
- Before `frozen = false`, give the tomcat back `leash = Vector3.INF` and `can_jump = true` if the fight changed them.
- Decide what spends the first step: he sets off only after `light_spent(1)`, and Tux must be within 3 tiles at that moment.

## Check

    godot --headless --fixed-fps 60 --path . --script res://game/cats/selftest.gd

About 15 seconds. It ends with `RESULT failed=0`; scan the output for `SCRIPT ERROR` too.
