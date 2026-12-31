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

If the preview is `flat`, `apply()` it and do not freeze. Otherwise make the fight and `strike()` the opening hit inside it: it is that cat's first go. For Caught, take the heart yourself and set `no_jump` on the bitten cat (else the first cat has none).

`preview` knows weak points the player has not found. For a chip whose mark is still "?", preview `dog.merged({"weak": "", "shrug": ""}, true)`.

## One whole round

```gdscript
var fight := Rules.Fight.new([tux, tom], dogs, start)
for m in fight.begin_cats_side():       # {dog, word, shape "ring"|"line", cat, from, to, dir, reach}
	draw(m)                             # `cat` is {} if none stands. A pushed hound runs `dir` from its new place
if fight.spend(tux, "jump"):            # the opening Pounce, and every move: spend first, then strike
	fight.strike(tux, dog, "pounce", n, opts)      # the same Dictionary as preview; the Tag bonus is added
fight.tag(tux, tom)                     # only straight after an Again
if fight.can(tom, "paw") and fight.spend(tom, "paw"):
	fight.strike(tom, dog, "claw", Rules.move_amount(tom, "claw"))
	fight.knock(tom, dog)               # it slid into a wall. knock(cat, dog, true): into the sea. Stop a leader at the edge
fight.end_turn(tux)                     # RB; an unspent jump stays as the dodge
if fight.pile_offered(): fight.pile_on()           # ends the side
else: fight.end_cats_side()             # [{dog, word "kitten"}]
for e in fight.dogs_side(geo): show(e)
fight.over()                            # "" | "won" | "lost" | "left"
```

- A Yowl: `spend(cat, "paw")`, then `fight.yowl(cat)`. It strikes every dog in reach, and those further off join later.
- The grey cat's Yowl is a bell: `fight.bell_dog(cat)` is the dog it would take, or `{}`. That dog's plan becomes word `follows`, shape `none` (draw nothing), for two moves. Without `geo.way` it follows on the spot.
- `Rules.claw_reaches(cat, dog)`: the eight tiles round a cat (1.5), and the grey cat claws a dog up to 2 under her. `Rules.YOWL_FAR[kind]` is the Yowl's reach, `Rules.SPRING` how near a perch must be for her spring after a Pounce, which the caller does.
- Bait: `fight.bait(cat, pos, geo)` returns the dog that will come, or `{}`. Its plan becomes word `eats`, shape `none`. `fight.bait_dog(cat, pos, geo)` only asks.
- An event is `{dog, word, from, to, bit, dodged, shaken, knocked, got_up, gave_up, joined}`. `bit`, `dodged` and `shaken` are arrays of cats, `knocked` and `joined` of dogs; an empty array is false in an `if`.
- Words: `chase`, `yap`, `charge`, `ram`, `gets up`, `stays down`, `backs off`, `eats`, `follows`, `falls in the sea`, `joins`.
- One dog at a time, for the timed dodge: `next_dog(geo)` returns the next event or `{}`. Where it holds `chances` (`[{cat, to}]`), call `settle(event, in_time)` before the next one. After the last dog, `callers(geo)`. `dogs_side(geo)` does all three and asks `geo.dodges(dog, cat)`.
- `geo.danger(dog, cat) -> bool`: with it the drawn tiles decide who is bitten, and the rings do not.
- A dog's `open` makes any hit floor it until its next move. A leader's `angry` turns true once, at half of `full`: it stands with a whole guard and does `angry_moves` from then on. It never comes back to life.
- `strike()` returns `answer`: the dog bites back at this Claw. Call `fight.answer(cat, dog, out, geo)`, show the event as one of the dogs' side, and `settle()` it. `fight.answers()` says it before the blow, for a chip.
- `dog.face` is where its teeth are and `fight.from_behind(cat, dog, move)` whether a blow comes from its back. Call `fight.watch()` each frame of the cats' side: a leader turns with the cat in `dog.eyes`.
- A leader's `guard` is the pieces left of `guard_full`. `preview().pieces` is what a hit breaks. `moves` is its row of moves (`ram`, `lunge`, `leap`, `howl`). `geo.howl(dog) -> Array` gives the dogs a howl brings, and an event with `leap` is a leap: show it there and back.
- `fight.pile_dogs()` and `fight.pile_sum(dog)` say on whom a pile-on would land and for how much.
- `budget.gd` works out the leader that is a match for a party: `Budget.leader(day, cats, n)` returns `{n, guard, side, dogs}`. The sums and the table are in `features/fight/design.md` under "Budget".
- `fight.over()` is `"won"` as soon as every leader in it is flat: the dogs still standing run off.
- Every bite gives a chance: `chances` holds `{cat, to, clear}`, and `clear` says that the cat kept its Pounce and has longer.
- `players.gd` plays a fight on paper as a careless, a new and a practised player: `Players.fights(who, foes, tux)`.
- When `fight.loud` turns true, spend the step of light. A fight that was left and begun again: set `round` to the old one before the first `begin_cats_side()`.
- The hounds with a cat on their line act first, then leaders, then the rest from the shortest ring to the longest. A dog goes for a cat not yet bitten on this side, and one with no cat in its ring runs nearer.
- `geo` holds Callables, all optional (a flat open street without them): `ground(pos) -> float`, `line(from, to) -> {"at": tiles, "what": "wall" or "sea"}`, `reach(dog, cat) -> bool`, `others(pos, radius) -> Array` (dogs not in the fight, nearest first), `way(from, to, far, near) -> Vector3` for the run nearer (in the town: `game.pack.ground.along`; with `ground` and no `way` the dog stays where it is), `sees(dog, pos) -> bool` for bait, `kitten(dog) -> bool` for `end_cats_side(geo)`.
