# The kitten's lessons

What the kitten has learned this month. It learns a kind by finishing **one** dog of it that a grown cat left on its back with 2 or less. Watching teaches nothing. Rules: the fight note 26 and 27, the build note 14.

```gdscript
var lessons := preload("res://game/lessons/lessons.gd").new()
add_child(lessons)                      # once for the month
lessons.start(cats.kitten, cat)         # each morning, and after a death: after cats.start
lessons.saw("flat", dog.kind, dog.position)
lessons.left(dog, dog.kind, facts[dog].n)   # true: it is the kitten's, keep the dog down until `done`
lessons.died()                          # Tux died (start does the same)
lessons.night(dusk.gives if dusk.cat == "kitten" else [])   # EVERY dusk, or the day's kinds are never written
```

| Signal | When | What the lead does |
|---|---|---|
| `went_for(dog)` | the kitten wiggles | bring its body to the dog |
| `done(dog)` | it pounced, 3 seconds later (1 from day 3, 0 after its two nights) | `dog.set_down("flat")`, the rules' dog to "flat" and 0, its tag and its small fish |
| `learned(kind, 1, 1)` | a new kind, today | a mark over the kitten |
| `finished(kind)` | at the dusk of that day | `track.finished(kind)` |

`kinds` (written), `today` (lost by a death), `caps`, `seen`, `first`, and `can(dog, n)`: may the kitten finish it.

## What the lead does

- Pass the number left. `dog.n` is the number it started with; `facts[dog].n` is what is left.
- A dog left when a fight ends: set the rules' dog to "flat" as soon as `left` is true, or the `UP_AGAIN` timer raises it.
- Lessons happen inside a fight: a fight ends only when no dog is left, so `flow.ended` finds none on its back. `flow.gd` answers `geo.kitten` with `lessons.can(d.body, d.n)`, and at the event "kitten" calls `lessons.left(d.body, d.kind)` without a number (the rules have set it to 0) and waits for `done`.
- With `lessons.first`, call `left` right after a hit, not at the end of the side.
- The terrier the old cat leaves: put it on its back, then `lessons.left(dog, "terrier")`.
- `can` measures 7 tiles and 3 up. It knows no gaps or walls.

Check, two seconds: `godot --headless --fixed-fps 60 --path . --script res://game/lessons/selftest.gd`
