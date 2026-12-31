# The build

The three finds Tux keeps, what they add to his numbers, and catnip. Plain rules from [the note](../../features/build/design.md): no nodes, no drawing.

```gdscript
const Build := preload("res://game/build/build.gd")
var build := Build.new()                       # one for each month
```

| Call | What it does |
|---|---|
| `build.take(find) -> {kept, dropped}` | keeps it. With three kept, the oldest is dropped. `take(find, slot)` drops slot 0, 1 or 2 instead, for when the player chooses |
| `build.finds` | at most three, the oldest first |
| `build.number(mark, now) -> int` | what the finds add to "hit", "leap" or "push". Catnip is already in "hit" |
| `build.counts(find, now) -> bool` | whether a find's condition holds, to grey its slot |
| `build.catnip(Build.SECONDS)`, `build.catnip(Build.TURNS)` | he eats it in the street, or in a fight. An int is turns and a float is seconds, so use the two constants |
| `build.nip() -> int` | 3 while catnip lasts, or 0: for the display. Do not add it to "hit" again |
| `build.tick(delta)` | every frame in the street, never in a fight |
| `build.turn()` | at the end of each of Tux's turns in a fight, not after an Again. Seconds left over from the street become two turns by themselves |
| `build.died()`, `build.day_won()` | the finds are those of this morning again; the finds are kept for good |
| `build.marked(month.mark) -> bool` | takes "road", "wall" or "shutter". Ask after the last dusk |

`now` has two keys, and a missing one is false:

| Key | True when | Read by |
|---|---|---|
| `beside` | a cat walks or fights beside Tux | "pack" counts when true, "alone" when false |
| `wet` | `stage.wet` | "wet" counts when true, "dry" when false |

## What the lead does

- Ask for the numbers again after a find, a death, a new day, a cat that joins or leaves, and whenever catnip starts or ends: `flow.tux.hit`, `cat.leap` and `flow.push_more` are set to `number(...)`, not added to.
- Add the scar (1) yourself. Push's own 2 is in `flow.gd`.
- `HAM` is what a ham adds to Push: 10 on a gate or a crate. `batted()` is what a thing he bats gets of his Push, and there a ham counts 1.
- Catnip also clears fear: the grey hearts are the month's.
- Call `died()` before the morning is set up, and not for the opening's death: that month has no finds yet.

## Check

    godot --headless --fixed-fps 60 --path . --script res://game/build/selftest.gd
