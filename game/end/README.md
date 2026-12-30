# The edge of the day

The three ways out of town, the dusk frame, and the month's last frame.

```gdscript
const Ways := preload("res://game/end/ways.gd")
var ways := Ways.new()
add_child(ways)                        # leave it at the origin
ways.start(town, cat, pack)            # after Deal.apply and Collide.build. Again each morning.
```

| Call | What it does |
|---|---|
| `ways.where`, `ways.needs` | "road", "wall", "shutter" -> its place, and the number it wears (20, 9, 7) |
| `ways.nearest(at) -> String` | the way within 20 tiles, or "". `ways.nearest(at, INF)` always names one: use it for the opening's scar (the end, rule 17) |
| `ways.at_shutter(at)`, `ways.try_shutter(push)` | close enough to bat it; true when `push` is 7 or more |
| `ways.leader_flat()` | the last leader went flat: the road is open |
| signal `tried(way, passed, reached, needed)` | the wall comes by itself, at the top of a bounce off the last awning |
| signal `out(way)` | once for each `start`, right after `tried`. A cat that gets onto the wall's top any other way is out too |

```gdscript
const Dusk := preload("res://game/end/dusk.gd")
await Dusk.frame(self, place, "tom")   # place: the row from day.won. Kit names: day's "tomcat" is "tom" here. "" is nobody
```

Five seconds. Tux and the body in `cats` of that name lie down with open eyes, dogs go back to their rounds, the HUD hides, the cat purrs. `cats` may be a Dictionary or the node of `game/cats/`.

```gdscript
await Dusk.last(self, ["tux", "kitten", "grey"], ["tom"], way)      # the month's last frame: who is out, who stays, in kit names
```

Six seconds, no label. The cats that are out walk away past the way, the first name in front; `way` "wall", "shutter", or anything else for the road. The big tomcat sits on the quay near the way, the grey cat's bell stands before the shutter, Tux is on his roof, the kitten sits at the corner, the old cat's hollow is empty. Anyone you name in neither list is not shown.

## What the lead does

- Before `Dusk.last`: end any fight, and do not pause the tree until it returns. It gives nothing back (HUD, light, `_process`, the bodies): show the end card, then load the scene again.
- After `Stay.play`, the kitten has already had a last frame of its own (6 s). Call `Dusk.last` after it only if you want the cats that stayed to be seen too.
- `ways` works on every day. Until the last day, do not end the month on `out`.
- `try_shutter` does not move the shutter: free or lift the gate from `Collide.build(...).gates`.
- Before `Dusk.frame`: end any fight, and set `cats.frozen = true` if `cats` is the node.
- After it, the light is still dusk, the music is `dusk_frame`, and the view is wide (`eye` and `zoom` are set to it, and `_process` runs again and eases them back). Set the light and the camera yourself.
- After it Tux still lies there, with his physics off and `look.feel.face_override` set. A new `Cat` for the new day clears both; the body of another cat that you keep needs `set_physics_process(true)`, `look.feel.state = ""` and `look.feel.face_override = ""`.

Check, half a minute: `godot --headless --fixed-fps 60 --path . --script res://game/end/selftest.gd`
