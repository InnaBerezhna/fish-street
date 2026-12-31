# The day

Three steps of light, what lies in the town, the big fish, and winning the day.

```gdscript
const Day := preload("res://game/day/day.gd")
var day := Day.new()
add_child(day)                              # leave it at the origin
pack.start(town, stage)                     # first: it makes new dogs, and the day looks for the leader among them
day.start(town, stage, cat, pack, dressed)  # a new morning, or the same one again after a death
```

| Call | What it does |
|---|---|
| `day.light`, `day.small_fish`, `day.has_big` | read them; change them only through the calls below |
| `day.spend(why) -> bool` | one step for "act", "stop" or "loud". False when none is left. A find spends its own, and a ham costs none |
| `day.offer_milk(hurt)` | whether Tux is missing a heart; milk waits until he is |
| `day.drop_bait() -> bool` | puts a small fish down and tells the pack. False with none, or in the air |
| `day.put_down()` | lays the big fish at his feet; nothing happens in the air |
| `day.dog_flat(dog)` | that dog drops a small fish; the leader drops the big one |

| Signal | When |
|---|---|
| `light_changed(left)`, `fish_changed(small, big)` | also once each from `start()` |
| `dusk` | once a day: the third step, or the big fish. The finds are gone |
| `find_taken(find, where)` | the step is already spent. `find` has `id`, `mark` and `cond`. Make the noise here |
| `milk_drunk` | give one heart back, then call `offer_milk` again |
| `big_fish_taken` | the first time only, before `dusk`: call `pack.fish_taken()` |
| `won(place)` | once. `place.tag` is "old", "kitten", "tomcat" or "grey" |

## What the lead does

- Nothing needs hiding: the dresser draws no fish, milk or finds. The day draws them. Catnip is drawn by nobody, and of the sleeping places only the old cat's hollow is.
- During a fight call `day.set_physics_process(false)`, and `true` after it. Otherwise a cat that crosses a find or a sleeping place in its turn takes it.
- `Sound` plays from here. `Music.light_spent()`, the sun and the HUD do not.
- After `won` the day stands still: `cat.carry` stays true, and lying down is yours to show.

Everything is taken on touch: within 0.6 of its tile's middle, on its level. A cat at its sleeping place has the big fish from 1.5 tiles, and a place whose cat is away takes it on its own tile (`home_yet`). A thing Tux put down is picked up after he has stepped off it, and so is the big fish when the leader drops it. Lines marked `[ASSUMPTION]` are guesses to play.

## Check

    godot --headless --fixed-fps 60 --path . --script res://game/day/selftest.gd

About 10 seconds. It ends with `RESULT failed=0`; scan the output for `SCRIPT ERROR` too.
