# The other cats in the street

The kitten, the big tomcat, the old cat and the grey cat, on every stage of the month. No words, lessons or fight turns.

```gdscript
var cats := preload("res://game/cats/cats.gd").new()
add_child(cats)                        # at the origin; after Tux and Collide.build
cats.gone = ["old"]                    # kit names of cats out of town; before start
cats.start(town, stage, tux, walking)  # after tux.put(home), and again after a death: every body is new
```

| Call | What it does |
|---|---|
| `cats.kitten`, `.tom`, `.old`, `.grey` | the bodies, never null. One that is away is unseen, 100 tiles down |
| `walking` | cats that had a night, such as `["tom", "grey"]`: beside Tux and in `with_tux` at once, no act offered |
| `cats.with_tux` | the bodies of the grown cats that walk with him |
| `cats.frozen` | true: nobody moves by this node's hand, and you may fill `drive` of `tom` and a walking `grey`. A hop that began is finished |
| `cats.fed_tom()` | he eats for half a second and follows 2 to 3 tiles behind |
| `cats.gives_fish` | set it to a call that lays a small fish down and says whether there was one, `day.drop_bait`: it is asked while Tux touches the big tomcat, and yes feeds him |
| `home_lost` | on the old cat's walk home at dusk, Tux ran or fell more than 3 tiles behind. Each time it happens |
| `cats.walking_home()`, `cats.old_home()` | he is on that walk; he is in his hollow or within 3 tiles of it at its end. He sets off by himself when Tux, with `carry` true, comes within 3 tiles of him at his last stop, or touches him at a run |
| `cats.old_leaves()` | a fight got loud on that walk: he is hidden for the rest of the day |
| `cats.beside_old()` | Tux is within 3 tiles of the old cat and not running: for the dogs' calm |
| (no call) | on day 1, while the old cat rests, Tux coming within 1.2 tiles of him sends him off on his next stop, the first two only. The light need not be spent first. A cat that walked there with him has to step away first |
| `cats.light_spent(n)` | steps spent today, in all. The old cat walks that many stops. At 3 the grey cat's act is over |

| Signal | When |
|---|---|
| `act_done(who)` | "tom" has eaten, or Tux reached the grey cat: spend a step. For "grey" there is nothing to call |
| `stop_walked(i)`, `stop_lost(i)` | Tux joined the old cat, anywhere on the way, and stayed to the end, or ran or fell behind after 2 seconds beside him; sooner than that costs nothing. Once for each stop |
| `kitten_cries` | once, when it cannot follow, until it is back with Tux |

The stage's day decides the kitten's age, the grey cat's seat and the old cat's round (day 1 only). The grey cat keeps to roofs, ledges, yards and cloth, but for the few steps of lane through a gate in a wall, and stops on a top 2 or more over its ground. The kitten, and the grey cat unless `frozen`, are moved without physics: their `velocity` is 0.

## What the lead has to do
- Set `gives_fish`. A small fish laid down by hand near the tomcat is yours to notice: call `fed_tom()`.
- Before `frozen = false`, give a cat back `leash = Vector3.INF` and `can_jump = true`.
- `game/fight/flow.gd` knows "tux", "tom" and "grey": each cat in `beside` has a turn.
- `game/cat/cat.gd`, for "grey": `jump_h = 4.0` (set from here now) and 8.2 tiles a second in the air, to carry 8.
- Call `gates_moved()` when a gate opens: a gateway is off in every cat's graph while its gate is shut. The kitten's gate is in no graph.
- On `sets_off(stop)` after the first stop, open the gate he tapped if Tux has not.

Check, half a minute: `godot --headless --fixed-fps 60 --path . --script res://game/cats/selftest.gd`
