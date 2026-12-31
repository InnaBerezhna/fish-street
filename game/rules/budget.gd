extends RefCounted
## What a party can do to a leader in one round at the most, and the leader that is a match for it. Nothing here is guessed: the three sums
## are what the rules allow, and selftest.gd tries every order of moves against them. README.md here has the table.
##     var kits := [Budget.kit(tux), Budget.kit(tom)]
##     Budget.standing(kits)      # 13: the most they deal to a leader on its feet, its guard halving what comes from in front
##     Budget.lying(kits)         # 16: the most they deal to one on its back
##     Budget.pieces(kits)        # 8: the most pieces of its guard they break

const Rules := preload("res://game/rules/rules.gd")
const M := preload("res://levels/metrics.gd")
const PERCH := {"tux": 2.0, "tom": 0.0, "grey": 2.0}      # what each cat jumps off in a fight: a crate stands beside every leader, and a roof seldom does

const HEALTH := [1.0, 0.9, 1.0, 1.0, 1.0]                 # by the day: this much of a round standing and a round lying is the leader's number,
const HEALTH_OF := [1.0, 0.62, 0.48]                      # and by the cats, one, two or three
const GUARD := [1.4, 1.2, 1.3, 1.4, 1.5]                  # so many rounds of breaking are its guard
const GUARD_OF := [1.0, 0.7, 0.65]
const STRONG := 4                                         # two finds of one mark: from here one dog more stands at its side


## What one cat has for a round: its Pounce and its Claw. The sums below press each in time.
static func kit(cat: Dictionary) -> Dictionary:
	var on: float = PERCH[cat.kind]
	var up: Dictionary = cat.merged({"pos": Vector3(0, on, 0)}, true)
	return {"pounce": Rules.move_amount(up, "pounce", {"top": on + M.JUMP_H}), "claw": Rules.move_amount(up, "claw")}


## A Pounce comes from above and counts half. A leader turns to whoever hit it last, so of two cats one is always at its back, and that Claw
## counts whole and 1 more. A cat alone claws its front.
static func standing(kits: Array) -> int:
	return _sum(kits, func(k: Dictionary) -> int: return ((k.pounce + Rules.TIMED) >> 1) + (k.claw + Rules.TIMED + 1 if kits.size() > 1 else (k.claw + Rules.TIMED) >> 1))


static func lying(kits: Array) -> int:
	return _sum(kits, func(k: Dictionary) -> int: return k.pounce + k.claw + 2 * Rules.TIMED)


static func pieces(kits: Array) -> int:
	return _sum(kits, func(k: Dictionary) -> int:
		return 1 + int(k.pounce >= Rules.BIG) + 1 + int(k.claw >= Rules.BIG) + int(kits.size() > 1))


## [ASSUMPTION] The leader of a day that is a match for these cats. Its number is a share of what they can deal, standing and lying together, and its
## guard a share of what they can break, so a fight lasts about as long whoever comes: three to four rounds for a practised player. The shares are
## smaller for more cats, because their rounds take longer to play. players.gd plays every party and every build against it on paper.
## `n`: the number the deal gave it. It is never less, and on the last day it is that and no more: the number at the edge of town is a promise.
static func leader(day: int, cats: Array, n := 0) -> Dictionary:
	var kits := cats.map(kit)
	var few: int = mini(cats.size(), 3) - 1
	var most := standing(kits) + lying(kits)
	return {
		"n": n if day == 4 or day == 0 else maxi(n, roundi(HEALTH[day] * HEALTH_OF[few] * most)),
		"guard": maxi(4, roundi(GUARD[day] * GUARD_OF[few] * pieces(kits))),
		"side": 2 * Rules.move_amount(cats[0], "claw") + 1,       # more than half of a dog's number floors it, and gives Again: a dog it calls does not fall to one Claw
		"dogs": Rules.LEADER[day].calls + cats.size() - 1 + int(day > 1 and maxi(cats[0].hit, maxi(cats[0].leap, cats[0].push)) >= STRONG),
	}


static func _sum(kits: Array, what: Callable) -> int:
	return kits.reduce(func(all: int, k: Dictionary) -> int: return all + what.call(k), 0)
