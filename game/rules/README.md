# The fight's rules

`rules.gd` holds the rules of [the fight](../../features/fight/design.md) as plain code: no nodes, no physics. Dogs' numbers come from `levels/metrics.gd`. Check: `godot --headless --path . --script res://game/rules/selftest.gd`.

Dogs and cats are Dictionaries, and `==`, `has()` and `find()` compare what they hold, so two fresh terriers are equal. Use `is_same(a, b)`. Positions are in tiles, `y` is height. You move the animals: write `pos` before you call. The rules write `pos` on the dogs' side.

## Before a fight

```gdscript
const Rules := preload("res://game/rules/rules.gd")
var dog := Rules.new_dog("hound", {"pos": p})        # a leader also gets n, weak and shrug from the deal
var tux := Rules.new_cat("tux", {"hit": 1})          # or "tom", "grey"
var n := Rules.move_amount(tux, "pounce", {"top": top_y, "ground": dog_ground_y})
# a jump that began in the street: facts {"street": true}, and opts {"street": true} below
# "bat" off a ledge: facts {"fall": height}. "claw" and "yowl" need no facts
var start := Rules.start_of(dog, dogs_within_7, "pounce", bitten)   # "ambush", "faceoff" or "caught"
var opts := {"ambush": start == "ambush", "timed": pressed}
Rules.preview(dog, "pounce", n, opts)   # {dealt, left, result, weak, shrugged, again, words}
```

If the preview is `flat`, `apply()` it and do not freeze. Otherwise make the fight and `strike()` the opening hit inside it: it is that cat's first go. For Caught, take the heart yourself.

`preview` knows weak points the player has not found. For a chip whose mark is still "?", preview `dog.merged({"weak": "", "shrug": ""}, true)`.

## One whole round

```gdscript
var fight := Rules.Fight.new([tux, tom], dogs, start)
for m in fight.begin_cats_side():       # {dog, word, shape "patch"|"line"|"none", cat, from, to, dir, wide}
	draw(m)                             # a patch lies round `to`, a line runs `dir` from the dog, also when it was pushed
if fight.spend(tux, "jump"):            # the opening Pounce, and every move: spend first, then strike
	fight.strike(tux, dog, "pounce", n, opts)      # the same Dictionary as preview; the Tag bonus is added
fight.tag(tux, tom)                     # only straight after an Again
if fight.can(tom, "paw") and fight.spend(tom, "paw"):
	fight.strike(tom, dog, "claw", Rules.move_amount(tom, "claw"))
	fight.knock(tom, dog)               # it slid into a wall. knock(cat, dog, true): into the sea. Stop a leader at the edge
fight.end_turn(tux)                     # RB; each move not spent takes one bite (`cat.kept`)
if fight.pile_offered(): fight.pile_on()           # ends the side
else: fight.end_cats_side()             # [{dog, word "kitten"}]
for e in fight.dogs_side(geo): show(e)
fight.over()                            # "" | "won" | "lost" | "left"
```

- A Yowl: `spend(cat, "paw")`, then `fight.yowl(cat)`. It strikes every dog in reach, and those further off join later.
- The grey cat's Yowl is a bell: `fight.bell_dog(cat)` is the dog it would take, or `{}`. That dog's plan becomes word `follows`, shape `none` (draw nothing), for two moves. Without `geo.way` it follows on the spot.
- `Rules.claw_reaches(cat, dog)`: the eight tiles round a cat (1.5), and the grey cat claws a dog up to 2 under her. `Rules.YOWL_FAR[kind]` is the Yowl's reach, `Rules.SPRING` how near a perch must be for her spring after a Pounce, which the caller does.
- Bait: `fight.bait(cat, pos, geo)` returns the dog that will come, or `{}`. Its plan becomes word `eats`, shape `none`. `fight.bait_dog(cat, pos, geo)` only asks.
- An event is `{dog, word, from, to, bit, dodged, blocked, missed, shaken, knocked, got_up, gave_up, joined}`. `bit`, `dodged` and `shaken` are arrays of cats, `knocked` and `joined` of dogs; an empty array is false in an `if`.
- Words: `snap`, `charge`, `dash`, `guard`, `lunge`, `ram`, `leap`, `howl`, `comes`, `gets up`, `stays down`, `backs off`, `eats`, `follows`, `falls in the sea`, `joins`.
- One dog at a time, for the timed dodge: `next_dog(geo)` returns the next event or `{}`. Where it holds `chances` (`[{cat, to}]`), call `settle(event, in_time)` before the next one. After the last dog, `callers(geo)`. `dogs_side(geo)` does all three and asks `geo.dodges(dog, cat)`.
- `geo.danger(dog, cat) -> bool`: with it the drawn tiles decide who is bitten, and the shapes in `covers()` do not.
- A dog's `open` makes any hit floor it until its next move. A leader's `angry` turns true once, at half of `full`: it stands with a whole guard and does `angry_moves` from then on. It never comes back to life.
- A dog picks its move once, in `begin_cats_side()`, at the place where the cat stands then. `round_of(dog)` is how wide its bite lies there, and `beside()` whether an angry leader snaps at a cat next to it.
- `dog.face` is the way its shown move goes, all through the cats' side, and `fight.from_behind(cat, dog, move)` whether a blow comes from its back.
- A leader's `guard` is the pieces left of `guard_full`. `preview().pieces` is what a hit breaks. `moves` is its row of moves (`ram`, `lunge`, `leap`, `howl`). `geo.howl(dog) -> Array` gives the dogs a howl brings, and an event with `leap` is a leap: show it there and back.
- `fight.pile_dogs()` and `fight.pile_sum(dog)` say on whom a pile-on would land and for how much.
- `budget.gd` works out the leader that is a match for a party: `Budget.leader(day, cats, n)` returns `{n, guard, side, dogs}`. The sums and the table are in `features/fight/design.md` under "Budget".
- `fight.over()` is `"won"` as soon as every leader in it is flat: the dogs still standing run off.
- Every bite gives a chance: `chances` holds `{cat, to}`. `settle(event, in_time)` says what came of it: `dodged` when he pressed in time, then `blocked` by a move he kept, then `bit`. An event with `missed` bit nobody: a line-runner is `open`, and a leader has lost a piece.
- `players.gd` plays a fight on paper as a careless, a new and a practised player: `Players.fights(who, foes, tux)`.
- When `fight.loud` turns true, spend the step of light. A fight that was left and begun again: set `round` to the old one before the first `begin_cats_side()`.
- The hounds with a cat on their line act first, then leaders, then the rest. A dog that can reach nobody only comes nearer.
- `geo` holds Callables, all optional (a flat open street without them): `ground(pos) -> float`, `line(from, to) -> {"at": tiles, "what": "wall" or "sea"}`, `reach(dog, cat) -> bool`, `others(pos, radius) -> Array` (dogs not in the fight, nearest first), `way(from, to, far, near) -> Vector3` for the run nearer (in the town: `game.pack.ground.along`; with `ground` and no `way` the dog stays where it is), `sees(dog, pos) -> bool` for bait, `kitten(dog) -> bool` for `end_cats_side(geo)`.
