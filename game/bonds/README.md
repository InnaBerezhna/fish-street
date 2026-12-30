# Whose nights the three dusks were, and what they give. Rules only, no scene.

```gdscript
const Bonds := preload("res://game/bonds/bonds.gd")
var bonds := Bonds.new()                       # one for each month
var night: Dictionary = bonds.dusk(1, place.tag, emptied)   # once Tux lies down on day 1, 2 or 3
```

Cats go by kit names everywhere, "old", "kitten", "tom", "grey"; only `story()` uses the story's names. `dusk` takes the day's "tomcat" as it is.

| Call | What it gives |
|---|---|
| `dusk(day, tag, emptied := false)` | `{"cat", "nights", "gives"}`. `cat` is "" when the night was nobody's, and it fits `Dusk.frame` |
| `nights` | cat -> 0, 1 or 2 (2 means two or more) |
| `walks(day)` | which of "tom" and "grey" are beside Tux from that morning, with no act needed. 4 is the last day |
| `hearts()` | 3, or 4 |
| `gone()` | the cats that have left town |
| `kept()` | the grown cat with two nights, or "": it walks behind the kitten after "stay" |
| `follows_out(way)`, `stays_behind(way)` | "road", "wall" or "shutter"; "" is no way, and nobody goes. The second is everyone still in town, a cat with no night too, without `gone()` |
| `story(way := "")` | `lay_against`, `nights`, `left`, `way_out`, `walks_out` for the cut-scenes. After "stay", `walks_out` is yours |

| Word in `gives` | What it asks for | Rule in the dusk note |
|---|---|---|
| `marks` | the tap: a thing tapped twice shows what it is, for the month | 8, the old cat |
| `walks` | this cat is beside Tux every day from now on | 7 and 8, tom and grey |
| `heart` | a fourth heart | 8, tom twice |
| `stays` | she does not leave at the third dusk | 8 and 10, grey twice |
| `cap` | one more cap in the kitten's hole | 8, the kitten |
| `first` | a dog left for the kitten is finished at once and never gets up | 8, the kitten twice |
| `left` | a cat leaves town at this dusk: look at `gone()` | 9 (always on day 1) and 10 |

## What the lead does

- Pass `emptied` when a fight got loud at the place, and when the grey cat had been scared off that day.
- `memory.story(days_left)` knows no nights: add `bonds.story()` with `merge(bonds.story(), true)`.
- `game/cats/` makes no grey cat, and the tomcat joins only through `fed_tom()`. `walks(day)` needs both to start the day beside Tux.

Check, a second: `godot --headless --fixed-fps 60 --path . --script res://game/bonds/selftest.gd`
