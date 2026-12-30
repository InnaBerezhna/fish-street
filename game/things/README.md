# The loose things and Bat

Puts a dealt day's loose things in the town and carries out the move Bat. No physics: every answer is read from the town's heights before the thing moves.

```gdscript
const Things := preload("res://game/things/things.gd")
var things := Things.new()
add_child(things)                      # leave it at the origin
things.start(town, month.stages[1])    # after Deal.apply. Again for a new morning.
things.struck.connect(_on_struck)      # (thing, dog, amount, fell): the moment it hits; read the timed press here
things.crashed.connect(_on_crashed)    # (where): it hit no dog; make the noise
```

**The dresser draws the same things.** Take its own away: `for p in dressed.loose: p.queue_free()`, where `dressed` is what `Dress.dress()` returns. Its `skip` option leaves floats, tiles, jars and boxes standing.

| Call | What it gives |
|---|---|
| `things.near(pos, push := 2, reach := 1.2)` | the nearest thing at rest that this Push can bat, or null. Height counts in the distance |
| `things.preview(thing, dir, dogs, heavy := false)` | `{dog, amount, fell, lands, all}` and changes nothing. `dog` is null and `amount` 0 when nobody is hit |
| `things.bat(thing, dir, dogs, heavy := false)` | the same answer, and sends it flying |
| `things.list` | every thing, each with `weight`, `row` (its id in the town) and `flying` |

- `dogs` holds every dog that may be hit: leave out the flat ones. Each needs `position` and `home_y`.
- `amount` is the bare hit. Add the bonuses, the shrug and the double yourself.
- Off a ledge: a sudden drop of 1 or more within 1.5 tiles. Stairs are not a ledge: it rolls down them.
- `heavy` is the big tomcat's roll: `all` holds each dog in the line, and `struck` comes once for each.
- A thing that falls into the sea is freed after its signal. Do not keep it.
- Lines marked `[ASSUMPTION]` in the code are guesses to play.

## Check

    godot --headless --fixed-fps 60 --path . --script res://game/things/selftest.gd

It ends with `RESULT failed=0`; scan the output for `SCRIPT ERROR` too.
