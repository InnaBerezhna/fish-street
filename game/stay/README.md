# Stay, and the day without you

How the month was played, and what plays after "stay" is held on the last day. Rules: `features/the-end/design.md`, 9 to 15.

```gdscript
const Track := preload("res://game/stay/track.gd")
var track := Track.new()
add_child(track)                       # once, in _ready, as a child of the main scene. It reads opening, town, cat and flow.fight
track.fight()                          # when a fight opens
track.finished(kind)                   # when the kitten finishes a dog
```

| Call | What it gives |
|---|---|
| `track.most()` | "roofs", "ground", "dogs", or "" when none has more than 40 percent of the time |
| `track.kinds` | the kinds the kitten has finished |
| `track.played()` | the six rows for `screens.end(..., played, ...)` |

```gdscript
const Stay := preload("res://game/stay/stay.gd")
morning()                              # the last day must stand: day(4) was called, and this is its fresh morning
var end: Dictionary = await Stay.play(self, track, bonds.kept())     # the third is "tom", "grey" or "": who walks behind the kitten
```

`end` is `{"out": bool, "way": what most() said, "stopped_by": a kind of dog or ""}`. It comes after 40 to 60 seconds, or once the pause button has been held for a second. `stopped_by` is the lesson the end card should name.

## Good to know

- Roofs are tops 6 or more over their own ground, ledges 2 to 5, as in `levels/nav.gd`. A jump counts for the place it left. A fight counts for "dogs", wherever it is. Ledges are part of the whole and no way of their own.
- The kinds it meets are `month.kitten_ways[way]`. Dogs of those kinds are put across the lane between the corner and the road.
- All three ways lead over the corner and out by the road, as in script 06. They differ in how the kitten gets to the corner and in the dogs it meets. The camera cuts once on the way there.

## What the lead does

- Nothing gives the street back afterwards: Tux, the fight, the display and the main scene's `_process` stay off. Show the end card, then deal a new month by loading the scene again, as `screens.done` does.
- Hide `cats.tom` first when "tom" is behind, or he is there twice. This hides only the old cat and the small kitten.

Check, about a minute: `godot --headless --fixed-fps 60 --path . --script res://game/stay/selftest.gd`
