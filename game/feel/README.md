# Feel: the small and medium tiers

    const Feel := preload("res://game/feel/feel.gd")
    feel = Feel.new()
    add_child(feel)          # once, in main's _ready

| Call | When | Gives (shake, stop) |
|---|---|---|
| `hit(where, dealt, result, chain)` | `_show`; result "hit", "back", "flat" | 0.3/0.04, 0.4/0.05, 0.5/0.06, and `Fx.hit` |
| `stomp(where, dealt)` | a drop that flattens in the street | as "flat" |
| `land(where, fallen)` | `cat.touched`; nothing at 0.5 or lower | 0.3/0.04, and `Fx.land` |
| `hurt(where)` | `_hurt` | 0.3/0.04, and `Fx.hurt` |
| `again(chain)` | an AGAIN | 0.5/0.06 |
| `small()` | chip chosen, small fish, mark revealed | 0.1, no stop |
| `flash(animal)` | instead of `animal.look.flash()`: pass `dog.look` | nothing when flashing is reduced |
| `pop(label)` | after the `HitNumber` is added and `set_hit` | 0.18 s overshoot |
| `death()`, `calm()` | a death; a new morning, a cut-scene | everything back at once |

What the lead must do:

- Remove `Fx.hit`, `Fx.hurt`, `Fx.land`, `_stop` and `look.flash` where these calls replace them. Sound stays where it is.
- Camera: `Look.aim(cam, eye + feel.offset, zoom + feel.kick)`.
- `screens.feel_changed.connect(feel.set_option)`.
- Call `calm()` in `morning()` and before `memory.play`.
- A test that waits on a stop must wait in real time.

Test: `godot --headless --fixed-fps 60 --path . --script res://game/feel/selftest.gd`
