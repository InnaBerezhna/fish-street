# The nights between the days

Three cut-scenes as data. Each one plays after a dusk and ends on the next morning's first frame.

| After dusk | Scene | The facts it reads |
|---|---|---|
| 1 | `first_ten_days` | `lay_against`, `nights`, `scar` |
| 2 | `second_ten_days` | the same, and `kitten_finished` |
| 3 | `last_ten_days` | the same, and `left` |

`first_ten_days.gd` holds the spots, the cast and the beats the later nights play again. The other two take them from it. `DATA.marks` are a scene's own spots, and the director asks them before the town.

## How the game plays one

`memory.play(name, world)` in `game/month/`: its README has the keys of `world`. It works on a copy and writes the month's own into it: tomorrow's leader (`next_leader`, `next_leader_look`, `next_dog_a`, `next_dog_b`, and the number in `tomorrows-leader`), the place of a night that was nobody's (`alone_tux`, `alone_bare`, `alone_kitten`), and the three numbers in `the-last-leader`.

Each film holds its own dusk frame, so `Dusk.frame` is not played before one.

## What the director cannot do yet, and what plays instead

| The script | Here |
|---|---|
| The gate swings and shuts in the hound's face | Both cats push, the 6 shows, the hinges sound, the beat ends |
| A dog on its back, then flat | `give_up`, then `still` |
| A cap in the mouth, a row that grows | A tap and a tin click |
| Small fish on the stones | None are drawn |

Check, 3 seconds: `godot --headless --fixed-fps 60 --path . --script res://cutscene/scenes/selftest.gd`
