# The interface kit and the ground marks

Two rules from the owner: the interface is **"useful and minimal"**, and **"input aware, i.e. controller vs the keyboard"**.

| At rest | Budget on screen |
|---|---|
| Street | hearts 1, steps of light 1, one number for each dog in view |
| Fight | hearts 1, whose turn 1, end the turn 1, moves up to 4 (only the usable ones), result of the move in focus 1, one number for each fighter, one next-move line for each dog, weak point of the lit dog 1, a shield over each cat for every move it has not used |

**Look button: hold the left trigger (LT), or Tab.** Everything else (days, fish, build, receipts) comes up while it is held. `Hud.Town` reads it itself: bind LT and Tab to nothing else.

In the commands, `godot` is Godot 4.8. Run them from the repository root.

    godot --headless --path . --script res://look/ui/selftest.gd

The self-test uses no pointer. It counts what is visible at rest in the street and in a fight and fails above the budget; counts every button badge drawn after a pad button, a stick move and a key, and fails if any is for the other device; and fails when a screen opens with nothing focused. Scan its output for `SCRIPT ERROR` too, since the exit code does not show script errors.

Every screen, paged with Left and Right (Esc closes); add `-- --pad` for the controller's signs:

    godot --path . --resolution 1600x900 res://look/ui/shots.tscn

Everything flat is drawn by code. The design is 1920 by 1080, with the project's "canvas_items" stretch and "expand" aspect.

## Once, at start

    Style.setup(get_viewport())
    add_child(preload("res://look/ui/device.gd").new())     # every prompt follows the device used last

## What is on screen

| When | On screen |
|---|---|
| Street, at rest | hearts, steps of light, the number over each dog in view |
| For 3 seconds after a change | fish (taken), days (the day starts), build (a find or a number), newest receipt |
| Once per action | a hint; never again after it was shown or done |
| Look held (LT, or Tab) | all of the above and the full receipts; the game shows the pack's way (`town.looked`) |
| Tux in the air over a dog | the landing preview and the landing ring |
| Fight, at rest | hearts, whose turn, numbers, each dog's next move, the moves that can be used, end the turn |
| Fight, when it applies | the weak point of the lit dog (and 2 seconds after it is learned), the result of the move in focus, tag, banner, eyes, closing card |

Marks on the ground are yours to show and hide:

| Mark | The player uses it to | Show it |
|---|---|---|
| `sight` (yellow fan) | stay out of it | for a dog near enough to see Tux |
| `round_marks` (cream dots) | time a crossing | while that dog is near, or look is held |
| `round_marks(..., true)` (coral diamonds) | plan the way home past the pack | once the fish is taken, or look is held |
| `death` (coral cross) | not die there again | when Tux is near it, or look is held |
| `landing`, `bite`, `charge`, `stand`, `reach` | aim, and stay safe | only while the thing they describe can happen |

`Style`, `Fight`, `Hud`, `Cards`, `Cutscene` below are `look/ui/*.gd`; `Marks` is `look/marks/marks.gd`.

## Which call draws which piece

| Piece | Call | The player uses it to |
|---|---|---|
| Fight display | `hud := Fight.Hud.new()`; also `town.set_fight(true)`, which leaves only the hearts | see all of a fight |
| The buttons' place | none needed: always the lower right, claw and bat over yowl and pounce, prompts above; `hud.clear_rect()` is what they cover, frame the camera outside it | find a button without looking |
| Move chip | `hud.chips.set_chip(move, result, usable, hot)`: not usable is dim with its reason; `refuse(move)` shows why; signal `pressed(move)` | pick a move |
| Who acts when | `hud.order.set_order(order, loud_step)`, `pop()` as the hand goes on | see when each dog comes |
| A leader's bar | `hud.boss.set_boss(left, whole, shields, shields_full, angry)`; `set_hit(preview)` paints what the best move would take | see what a move is worth, when it gets angry, how many shields are left |
| Moves a cat has kept | `t := Fight.KeptTag.new(); t.set_kept(2); t.pin(cam, body, lift)` | count the bites it can still take |
| The timing ring | `hud.ring.close_on(cam, body, seconds, band, danger)`: `band` is the last part, where a press counts; `danger` for a dog's bite | press as it shuts |
| All of the board | `hud.set_board({...})`: the words of end, back, do it, Tag and the small fish at once | know every button that does something now |
| Banner | `hud.banner.set_banner(words, line, "pile", seconds)`; `clear()`; signal `taken` | learn what just happened |
| Eyes | `hud.cut_in("tux")` at a fight's start, on AGAIN, on the pile-on | see who goes |
| Tie lines | none needed: a dog's tag that is pushed off its dog draws a line to it | know whose number it is |
| Second cat's hearts | `hearts.set_caption(cat_name)` on a `Hud.Hearts` | know whose hearts these are |
| Closing card | `hud.card.set_result(turns, biggest, chain, hearts_lost)` | read the fight; it hides chips and labels |
| The party | `hud.party.set_party([{"name", "hearts", "whole", "jump", "paw", "now"}])`; hidden for one cat | see who can still act, and who is one bite from out |
| Number, next move, weak point | `t := Fight.DogTag.new(); t.set_dog(n, "bite", "weak to ?", strong); t.pin(cam, body, lift)`; `t.set_aimed(true)` on the one target; in the street pass the number only | choose a target |
| Pounce reading | `Fight.PounceChip.new()`, `set_pounce(hit, on, outcome)`, `pin(...)` | decide to climb higher |
| Number from a hit | `h := Fight.HitNumber.new(); add_child(h); h.set_hit(n); h.pin(cam, body, lift)` | see how hard it landed |
| Street display | `town := Hud.Town.new()`; `town.rest()` hides what is timed; `town.set_look(on)` (it reads LT and Tab itself), signal `looked`; save `town.learned` | see what matters now |
| Hearts, light, days, fish | `town.hearts.set_hearts(full, total, fear)`, `light.set_light(left)`, `days.set_days(d)`, `fish.set_fish(small, big)` | plan the day |
| Build | `town.build.set_build(hit, leap, push, finds, mark, scar)`: the game works out the numbers; `mark` and `scar` are "hit", "leap", "push" or "" | choose the next find |
| Receipts | `town.receipts.set_receipts(all_lines)`, "" is a blank | see what a death bought |
| Hint | `town.set_hint(action, words)` when first possible, `town.hint_done(action)` when done; put no button names in the words | learn a button |
| Screens | `screens := Cards.Stack.new()`; `screens.push(card)`, `pop()`, `top()` | |
| Title | `Cards.Title.new()`; signals `play(seed)`, `quit` | start |
| Pause | `p.set_pause(volumes, feel)`, `p.set_receipts(lines)`; signals `resumed`, `quit`, `volume_changed`, `feel_changed` | set, look up |
| Morning again | `m.set_morning(receipt, chance, days, last_day, morning)`, `m.set_receipts(all_lines)`; signals `again`, `stay` (held) | go again or stay |
| End card | `e.set_month(who, receipts, mornings, fish, played, seed, chosen, stayed)`; signal `done` | see the month |
| Cut-scene | `film := Cutscene.Layer.new()`; `film.bars.set_bars(on)`, `film.line.set_line(who, words)`, `film.days.set_days(d)`; signals `skipped`, `tapped` | watch, pause, skip |
| Last frame | `film.hold_last_frame(seconds)`; signal `last_frame_done`. An end card pushed meanwhile waits for it | |
| Marks on the ground | `Marks.sight(parent, Marks.arc(reach, spread))`, `reach`, `stand(parent, safe)`, `landing`, `bite`, `charge`, `round_marks(parent, path, pack)`, `death`, `way_number(parent, value, lit)` | read danger and reach |

`way_number` is a thing in the world: stand one over each of the three ways out. The cats say only "Keep up", "I'll show you once", "Which way?" and "This way".

These names are stable. Anything starting with `_` is not for the game.

## Not finished

- A card for a lost fight.
- A plain plate for a sentence.
- A pinned word over the street.
- The name of the "again" button on a pad.
