# The month

What the month remembers (receipts, fear, the scar) and the cut-scenes, played in the game's own town.

```gdscript
const Month := preload("res://game/month/month.gd")
var memory := Month.new()
add_child(memory)
memory.start(seed_value)                     # a new game: nothing remembered
memory.opening_death("road")                 # or "wall", "shutter": sets memory.scar to "ear", "limp" or "claw", and writes receipt 1
await memory.play("a_month_back", world)     # returns when it is over, or when pause was held for 1 second
memory.morning(knows)                        # every time a morning begins; counts it
var line: String = memory.died({"by": "dog", "dog": "hound", "place": "", "day": 1, "knows": knows})     # "" is a blank
```

| Call | What it gives |
|---|---|
| `receipts`, `mornings`, `scar` | read them. A blank is `""` |
| `grey(total := 3) -> int` | hearts that are grey this morning |
| `calm()` | clears fear: call it for catnip, and when a day is won |
| `chance(finds := [], tomcat := false) -> String` | the reading. `finds`: the finds Tux holds, as `day.find_taken` gives them. `tomcat`: he fights beside Tux |
| `story(days_left) -> Dictionary` | the story's month. Only `scar` and `days_left` are filled; the nights come in `world.story` |
| signal `receipt(line)` | after `died`, blanks too. No sound: `Sound.play("receipt")` is yours, and a blank one is silent |

`knows` is `{"learned": flow.learned, "seen": [dog.id, ...], "met": [dog.kind, ...]}`. Keep `seen` and `met` through deaths, or the same round is written twice. Start `seen` empty on a new day: the same id is another dog. `flow.learned` keeps one entry for `leader`, and every day's leader is a new one: erase it when a new day starts.

## `world`

| Key | From `main.gd` |
|---|---|
| `town` | `town`, with the day already applied |
| `dressed` | `dressed` |
| `cam` | `cam` |
| `hide` | everything that moves or draws over the town: `[cat, pack, things, flow, labels, street]`, and the day, the cats and the kitten once they exist. They are hidden and stilled, and put back |
| `days_left` | 30 when left out |
| `story` | nights only: `bonds.story()` with `kitten_finished` (`track.kinds`) added. It goes over what `story(days_left)` gives, so a missing key stands as before the first dusk |
| `next` | nights only: `month.stages[index + 1]`. Tomorrow's leader stands at its own post, with its own number |
| `place` | nights only: the row from `day.won`. Only its `tag` is read, and only when the night was nobody's: Tux lies alone there |
| `ways` | the last night: `ways.needs`, the numbers the road, the wall and the shutter wear |

A night is `"first_ten_days"`, `"second_ten_days"` or `"last_ten_days"`. It holds its own dusk frame: do not play `Dusk.frame` before it.

The film brings its own animals, light and tin. It leaves none of them behind. The tree must not be paused, and `cat.look.set_scar(memory.scar)` is yours, after every new `Cat`.

Pause reaches nobody else during a film. After a film the music is the morning's.

Nobody has seen the film in this town, only run it. The road steps up 1 m east of where Tux dies (x 11, z 14 to 17), and the sampler flattens that step because it hides him.

Check: `godot --headless --fixed-fps 60 --path . --script res://game/month/selftest.gd`: about 15 seconds.
