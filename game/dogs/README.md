# The dogs in the street

What the dogs see, smell and hear, and their rounds. The fight is not here.

```gdscript
const Pack := preload("res://game/dogs/pack.gd")
var pack := Pack.new()
add_child(pack)                        # leave it at the origin
pack.start(town, month.stages[1])      # after Deal.apply and Collide.build; about 50 ms. Again for a new morning.
pack.watch(cat_body, func() -> bool: return sneaking_or_still)
pack.noticed.connect(_on_noticed)      # (dog): the "!"
pack.bit.connect(_on_bit)              # (dog): the bite landed; that dog is already frozen
```

| Call | What it does |
|---|---|
| `pack.noise(where, radius)` | calm dogs within `radius` run there, look round for 7 s and go back; sleepers wake. A shut gate stops them, and they wait at it. A crash is `M.HEAR_CRASH`, a Yowl `M.HEAR_YOWL` |
| `pack.carried = true` | the watched cat has the big fish. The dogs that `fish_taken()` brought out smell it from 14 tiles at any height while he runs, come under him at their run and wait there (`mind` is `follow`); 7 s after he sneaks, stands or is out of reach they go back. They notice and bite by the usual rules |
| `pack.fish_taken()` | adds the stage's pack to `pack.dogs`, on its rounds. Safe to call twice |
| `pack.bait(where)` | a small fish lies here; `bait_eaten(where)` says when to remove yours. To take it back: `pack.baits.erase(where)` |
| `pack.calm = func() -> bool` | true while Tux walks beside the old cat at his pace: no dog notices, bites, or goes on with a chase |
| `pack.hides` | the tiles where a low cat is only smelled, not seen |
| `pack.wake()` | the leader was hit: the hound that sleeps beside a leader that is `never alone` wakes |
| `pack.dogs` | every dog: the stage's dogs, the leader (it sits at its post) and, on the last day, those before the ways out |

| On a dog | |
|---|---|
| `kind`, `n`, `id` | what the deal gave it; `id` is the deal's `row` |
| `home_y` | the height of the ground it stands on now |
| `mind` | `round`, `sleep`, `sit`, `alert`, `chase`, `crouch`, `eat`, `noise`, `return` |
| `has_noticed` | true from the "!" until it gives up, or until a small fish draws it off |
| `frozen = true` | the fight has it: no mind, no fan. `false`: it goes on where it was, so a dog that bit chases again |
| `set_down("back")`, `set_down("")` | on its back, and up again. You count the 3 seconds |
| `set_down("flat")` | for good. Its body stays solid: change `collision_layer` if cats should pass |
| `go_home()` | forget the cat and walk back, for example after a fight |
| `look`, `fan` | the kit's animal and its sight fan |

A dog is on layer 3 (`collision_layer = 4`) and collides with the town only.

A dog that notices barks: the waking calm dogs within 8 tiles run to it. The opening's hunting pack does not.

A chase aims a little ahead of a running cat, runs on the way it went when it is lost, and looks round there until the 7 seconds are over.

## Not here

The leader's fish, its traits `collared` and `old` (`game/rules/`), the kitten, and the bulldog's 2 tiles round its post: it chases like the others. The fan is not cut at walls, so it can show past a corner where the dog does not see. Lines marked `[ASSUMPTION]` in the code are guesses to play.

## Check

    godot --headless --fixed-fps 60 --path . --script res://game/dogs/selftest.gd

About 30 seconds. It ends with `RESULT failed=0`; scan the output for `SCRIPT ERROR` too.
