extends RefCounted
## The fight's rules, from features/fight/design.md. No nodes. README.md here shows how to call them.
## Dogs and cats are Dictionaries. `==` on them compares what they hold, so two fresh terriers are
## equal: always compare with is_same().

const M := preload("res://levels/metrics.gd")

# the cats, from the move table in the cats note
const HEARTS := {"tux": 3, "tom": 2, "grey": 1}
const CLAW := {"tux": 2, "tom": 3, "grey": 2}
const YOWL := {"tux": 1, "tom": 0, "grey": 0}         # the growl and the bell deal nothing
const YOWL_FAR := {"tux": M.YOWL_R, "tom": M.YOWL_R, "grey": 6.0}
const BAT_ALONG := {"tux": 2, "tom": 4, "grey": 2}    # [ASSUMPTION] the note gives the grey cat no number along the ground: Tux's
const CLAW_DOWN := {"tux": 1.0, "tom": 1.0, "grey": 2.0}   # how far under its paws a cat claws a dog
const BELL := 2                            # moves a dog follows the grey cat's bell for
const SPRING := 3.0                        # after her Pounce she springs to a perch this near
const BAT_FALL_MIN := 2
const SLAM := 2                            # the big tomcat's Pounce: the height he stands at plus this
const GROWL_MAX := 4                       # dogs of this number or less back off from the growl
const GUARD := 3.0                         # he takes the first bite aimed at a cat this near

# the rest of the fight note's table that levels/metrics.gd does not hold
const PILE := 3
const TAG_FIRST := 2
const TIMED := 1
const PAW := 1.5                          # a Claw reaches the eight tiles round a cat, corner to corner
const GIVE_UP := 2
const KITTEN_LEFT := 2
const LOUD_ROUND := 3
const RAM_UP := 4.0                        # hole 12: the leader's ram reaches 4
const RAM_WIDE := 1.6                      # [ASSUMPTION] half as wide as it runs: three tiles. Any other line is two
const LINES := {"hound": "charge", "whippet": "dash"}      # the kinds that run a line, and the word for it. The others jump at a place
const PILE_MIN_DOGS := 2                   # hole 8
# the deeper fight (fight note, rules 16a to 16f). [ASSUMPTION] all of it, until it is played
const LOUD_BOSS := 6                       # a fight with a leader is meant to last: it gets loud later
const GUARD_PIECES := 4                    # a leader's guard when nobody says how many
const WEAK_BREAKS := 3                     # what its weak point takes of the guard, and a wall it is thrown at
const BIG := 4                             # a hit of this much takes one piece more: height pays
const HOWL_BREAK := 3                      # so many pieces broken before its move stop a howl
const HOWL_MENDS := 2
const SOFT := -0.35                        # cos of the angle from its nose: past it a cat stands behind the dog
const LEAP_FAR := 14.0
const LEAP_R := 1.5                        # half of the three tiles by three that a leap or a snap bites

# [ASSUMPTION] The leader of each day (0 is the opening's). n: its number, which the deal gives as well. calls: the dogs at its side. moves: what it does, one
# after the other, and angry: what it does from half its number on. budget.gd works out its guard, and what the cats and the finds add.
const LEADER := [
	{"n": 20, "calls": 0, "moves": ["lunge", "ram"], "angry": ["leap", "lunge"]},
	{"n": 12, "calls": 0, "moves": ["lunge", "ram"], "angry": ["leap", "lunge"]},
	{"n": 15, "calls": 1, "moves": ["lunge", "leap", "ram"], "angry": ["howl", "leap", "lunge"]},
	{"n": 18, "calls": 2, "moves": ["leap", "howl", "lunge", "ram"], "angry": ["howl", "leap", "lunge", "leap"]},
	{"n": 20, "calls": 1, "moves": ["leap", "howl", "lunge", "ram"], "angry": ["leap", "lunge", "howl", "leap"]},
]


static func new_dog(kind: String, opts := {}) -> Dictionary:
	var data: Dictionary = M.DOG[kind]
	var dog := {
		"kind": kind, "n": data.n, "full": 0, "weak": data.weak, "shrug": data.shrug,
		"state": "up", "pos": Vector3.ZERO, "noticed": false, "wary": false, "ate": false, "plan": {},
		"eating": false, "bait": null, "skip": false, "follow": 0, "after": {}, "down": 0, "misses": 0, "yapped": false, "gone": false,
		"trait": "", "struck": false, "lay": false, "open": false,
		"guard": GUARD_PIECES if kind == "leader" else 0, "guard_full": 0, "broke": 0,      # the pieces left, the whole guard, and what the cats broke of it on this side
		"face": Vector3.ZERO,                                  # where its teeth are: the way of its shown move
		"moves": ["lunge", "ram"], "beat": -1,                 # a leader's moves, one after the other
		"angry": false, "angry_moves": [],                     # [ASSUMPTION] at half its number a leader gets angry, and these are its moves from then on. Its number is all it has: it never stands up again with a new one
	}
	dog.merge(opts, true)
	if not opts.has("full"):
		dog.full = dog.n
	if not opts.has("guard_full"):
		dog.guard_full = dog.guard
	return dog


static func new_cat(kind: String, opts := {}) -> Dictionary:
	var cat := {
		"kind": kind, "hearts": HEARTS[kind], "max_hearts": 0, "hit": 0, "leap": 0, "push": 0, "pos": Vector3.ZERO, "start": Vector3.ZERO,
		"jump": true, "paw": true, "out": false,
		"kept": 0,                                             # the moves it did not use: each takes one bite for it on the dogs' side
		"done": false, "tag": 0, "tag_used": false, "saved": {}, "baited": false, "bitten": false, "guarded": false,
	}
	cat.merge(opts, true)
	if not opts.has("max_hearts"):
		cat.max_hearts = cat.hearts
	return cat


## Movement rule 13. The small slack is for Vector3, which holds 32-bit numbers.
static func fall_hit(top_y: float, dog_ground_y: float) -> int:
	var fall := top_y - dog_ground_y
	return 0 if fall < M.STOMP_MIN - 0.001 else roundi(fall)


## What a move is worth before the bonuses of the moment (timed press, Tag). Tux's Hit is in it.
## facts: "ground" the height of the ground under the dog. Pounce: "top" of the fall, or "street" true
## for a jump that began in the street. Bat: "fall", the height a thing falls off a ledge, or nothing.
static func move_amount(cat: Dictionary, move: String, facts := {}) -> int:
	var ground: float = facts.get("ground", 0.0)
	match move:
		"pounce":
			if cat.kind == "tom":
				return maxi(0, roundi(cat.pos.y - ground)) + SLAM
			if facts.get("street", false):
				return 1 + int(cat.hit) + int(cat.leap)
			var fall := fall_hit(facts.get("top", ground), ground)
			return fall + int(cat.hit) + int(cat.leap) if fall > 0 else 0      # [ASSUMPTION] Leap counts in a fight too: whoever jumps higher falls harder
		"claw":
			return CLAW[cat.kind] + int(cat.hit)
		"bat":
			return (maxi(BAT_FALL_MIN, roundi(facts.fall)) if facts.has("fall") else BAT_ALONG[cat.kind]) + int(cat.push)      # [ASSUMPTION] and so does Push
		"yowl":
			return YOWL[cat.kind]
	return 0


## Is this dog near enough, and at the right height, for the cat's Claw? The grey cat claws down from her perch.
static func claw_reaches(cat: Dictionary, dog: Dictionary) -> bool:
	var down: float = cat.pos.y - dog.pos.y
	return flat_dist(cat.pos, dog.pos) <= PAW and down > -1.0 \
		and (down <= CLAW_DOWN.grey + 0.1 if cat.kind == "grey" else down < CLAW_DOWN[cat.kind])     # paws stand a hair over a perch


## Does this cat stand at the dog's back, where it has no teeth? A dog that nobody has turned yet has no back.
static func behind(dog: Dictionary, at: Vector3) -> bool:
	return dog.face != Vector3.ZERO and flat_dist(dog.pos, at) > 0.05 and _flat_dir(dog.pos, at).dot(dog.face) < SOFT


## How a fight that starts now is named (rule 3).
static func start_of(dog: Dictionary, dogs: Array, move: String, bitten := false) -> String:
	if bitten:
		return "caught"
	if move != "pounce" or dog.wary or dogs.any(func(d: Dictionary) -> bool: return d.noticed):
		return "faceoff"
	return "ambush"


## opts: ambush, timed, eating, street, behind (all bool), tag (the bonus, a number).
static func preview(dog: Dictionary, move: String, amount: int, opts := {}) -> Dictionary:
	var out := {"dealt": 0, "left": dog.n, "result": "none", "weak": false, "shrugged": false, "guarded": false, "pieces": 0, "again": false, "words": ""}
	if dog.state == "flat":
		return out
	var ambush: bool = opts.get("ambush", false) and move == "pounce" and not dog.wary
	# [ASSUMPTION] An ambush sets a shrug aside altogether: the hit is not halved either.
	var shrugged: bool = dog.shrug == move and not ambush
	var hit := amount
	if amount > 0:                          # a growl or a missed fall is no hit, so no bonus makes it one
		hit += int(opts.get("tag", 0)) + (TIMED if opts.get("timed", false) and move != "yowl" else 0) + int(opts.get("behind", false))
	if shrugged:
		hit >>= 1
	var was_back: bool = dog.state == "back"
	var boss: bool = dog.kind == "leader"
	var eats: bool = (opts.get("eating", false) or dog.eating) and (not boss or dog["trait"] == "hungry")      # [ASSUMPTION] a leader watches him over its fish: only a hungry one forgets him
	var soft: bool = dog.open or eats or opts.get("behind", false)
	# [ASSUMPTION] A leader on its feet stands guarded: a hit counts half unless it is open, hit from behind or on its weak point. The guard is
	# in pieces, every hit takes some of it, and with the last one it goes on its back.
	out.guarded = boss and not was_back and not ambush and not soft and dog.weak != move
	if boss and not was_back and dog.guard > 0 and amount > 0 and not shrugged:
		out.pieces = mini(dog.guard, (WEAK_BREAKS if dog.weak == move else 1) + int(soft) + int(amount >= BIG))
	if boss and move == "yowl" and not was_back:            # [ASSUMPTION] every leader starts at a voice, also at one it shrugs off (the owner: "not all bosses react to voice?")
		out.pieces = maxi(out.pieces, mini(dog.guard, 1))
	var breaks: bool = out.pieces > 0 and out.pieces >= dog.guard
	if out.guarded or (dog["trait"] == "collared" and not dog.struck):      # the first hit on it each turn, halved after a shrug (hole 4's order)
		hit = maxi(mini(hit, 1), hit >> 1)                                 # a guard never takes the whole of a hit
	if was_back and not boss:                                              # [ASSUMPTION] and it is too heavy to be hit double on its back
		hit *= 2
	out.dealt = hit
	out.left = maxi(0, int(dog.n) - hit)
	out.weak = dog.weak == move
	out.shrugged = shrugged
	if hit <= 0 and out.pieces == 0:
		out.words = "0 on %d: %s" % [dog.n, "guarded" if out.guarded and amount > 0 else "nothing"]
		return out
	var as_weak: bool = ambush or (not boss and (out.weak or eats or dog.open))
	# [ASSUMPTION] "never knocks a dog over" holds for a street jump on a weak point and in an ambush too.
	var knocks: bool = not was_back and not shrugged and not opts.get("street", false)
	if out.left == 0:
		out.result = "flat"
		out.words = "%d on %d: flat" % [hit, dog.n]
	elif breaks:
		out.result = "back"
		out.words = "%d on %d: breaks it" % [hit, dog.n]
	elif knocks and not boss and hit * 2 > int(dog.n):                 # more than half: at half, a Claw floored every terrier before it had bitten once (the owner: "the dog with 4 can never win")
		out.result = "back"
		out.words = "%d on %d: on its back" % [hit, dog.n]
	elif knocks and as_weak:
		out.result = "back"
		out.words = "weak point"
	else:
		out.result = "hit"
		out.words = "%d on %d%s" % [hit, dog.n, ": still down" if was_back else (", breaks %d" % out.pieces if out.pieces > 0 else (": guarded" if out.guarded else ""))]
	out.again = out.result != "hit"
	return out


static func apply(dog: Dictionary, move: String, amount: int, opts := {}) -> Dictionary:
	var out := preview(dog, move, amount, opts)
	dog.n = out.left
	dog.struck = dog.struck or amount > 0                  # a growl is no hit
	dog.guard -= out.pieces
	dog.broke += out.pieces
	if out.result == "flat" or out.result == "back":
		if dog.kind == "leader" and out.result == "back" and dog.state == "up":
			dog.merge({"guard": 0, "down": 1, "open": false}, true)      # broken: it lies through the dogs' side, and through the cats' next one
		dog.state = out.result
	out.angry = _anger(dog)
	return out


## A leader at half its number gets angry, once: it is on its feet with a whole guard, and has other moves. True when it does now.
static func _anger(dog: Dictionary) -> bool:
	if dog.angry or dog.angry_moves.is_empty() or dog.state == "flat" or int(dog.n) * 2 > int(dog.full):
		return false
	dog.merge({"angry": true, "moves": dog.angry_moves, "beat": -1, "state": "up", "open": false, "down": 0, "guard": dog.guard_full}, true)
	return true


static func flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _flat_dir(from: Vector3, to: Vector3) -> Vector3:
	var d := Vector3(to.x - from.x, 0.0, to.z - from.z)
	return d.normalized() if d.length() > 0.001 else Vector3.RIGHT


static func _has(list: Array, one: Dictionary) -> bool:
	return list.any(func(x: Dictionary) -> bool: return is_same(x, one))


static func _ask(geo: Dictionary, what: String, args: Array, otherwise: Variant) -> Variant:
	return geo[what].callv(args) if geo.has(what) else otherwise


class Fight:
	const R := preload("res://game/rules/rules.gd")   # an inner class cannot see the outer functions by name

	var cats: Array
	var dogs: Array
	var start: String
	var round := 0                 # a fight left and begun again: set this to the old fight's round
	var side := ""
	var loud := false
	var loud_round := LOUD_ROUND
	var tag_bonus := TAG_FIRST

	var _handed: Array = []        # cats handed to in this chain
	var _again: Dictionary = {}    # the cat that has just earned Again
	var _before: Dictionary = {}   # what that cat had left before it
	var _earned := false           # the last action earned Again, so the chain lives
	var _heard: Array = []         # where a Yowl was given this round
	var _loud_called := false
	var _queue: Array = []         # the dogs that have still to move on this side
	var _begun := false            # the dogs' side has its order

	func _init(p_cats: Array, p_dogs: Array, p_start: String) -> void:
		cats = p_cats
		start = p_start
		for dog: Dictionary in p_dogs:
			_join(dog)

	func active() -> Array:
		return dogs.filter(func(d: Dictionary) -> bool: return d.state != "flat" and not d.gone)

	func standing_cats() -> Array:
		return cats.filter(func(c: Dictionary) -> bool: return not c.out)

	# ------------------------------------------------------------ the cats' side

	func begin_cats_side(geo := {}) -> Array:
		round += 1
		side = "cats"
		loud = loud or round >= loud_round
		_end_chain()
		_again = {}
		for cat: Dictionary in standing_cats():
			cat.merge({"jump": true, "paw": true, "kept": 0, "start": cat.pos, "done": false,
				"tag": 0, "tag_used": false, "saved": {}, "baited": false, "bitten": false}, true)
		var shown: Array = []
		for dog: Dictionary in active():
			dog.plan = {}
			dog.broke = 0
			if dog.state == "up" or (dog.kind == "leader" and not stays_down(dog)):      # a leader gets up and still acts, so it shows its move
				dog.beat += 1
				dog.plan = _plan(dog, geo)
				dog.face = dog.plan.dir
				var row: Dictionary = dog.plan.duplicate()
				row.dog = dog                                  # not in the plan itself: that would be a ring of references
				shown.append(row)
		return shown

	## Does a dog on its back lie through the next dogs' side? An old leader gets up only on every second one.
	func stays_down(dog: Dictionary) -> bool:
		return dog.state == "back" and (dog.down > 0 or (dog["trait"] == "old" and not dog.lay))

	## A dog that follows the bell. When she is out of the fight it is itself again.
	func _follows(dog: Dictionary) -> bool:
		return dog.follow > 0 and not dog.after.out

	## What a dog will do on its side. It goes for the place where a cat stands now, as the round begins, and does not change its mind: whoever is gone
	## by then is not bitten. [ASSUMPTION] Before, a dog ran to a cat wherever it went inside a ring, and 46 of Tux's 50 hits on days 2 and 3 left him on
	## ground that a dog would bite (the owner: "all lives hearts disappear in a fight because Tux barely moves, no protection").
	func _plan(dog: Dictionary, geo := {}) -> Dictionary:
		if _follows(dog):                                      # it bites nobody, so there is no shape to draw
			return _shown("follows", "none", dog, dog.after)
		var boss: bool = dog.kind == "leader"
		var move: String = dog.moves[dog.beat % dog.moves.size()] if boss else String(LINES.get(dog.kind, "snap"))
		var on := {}
		var taken: Array = active().filter(func(d: Dictionary) -> bool: return not is_same(d, dog) and d.plan.get("word", "") == "snap").map(func(d: Dictionary) -> Dictionary: return d.plan.cat)
		match move:
			"leap": on = _leap_pick(dog)
			"howl": on = _wanted(dog)
			"snap":
				on = _nearest(dog, geo, taken)                 # each its own cat, as long as there are cats
				if on.is_empty():
					on = _nearest(dog, geo)
			_: on = _line_pick(dog, RAM_UP if move == "ram" else float(M.DOG[dog.kind].bite_up), geo)
		if on.is_empty():                                      # nobody it can get at from here
			return _shown("guards" if dog.kind == "bulldog" else "comes", "none", dog, _wanted(dog))
		if move in ["leap", "snap"]:
			var jump := _shown(move, "patch", dog, on)
			var side := taken.filter(func(c: Dictionary) -> bool: return is_same(c, on)).size()
			if move == "snap" and side > 0:                    # [ASSUMPTION] two that go for one cat spread out: the second lands beside the first, the third on its other side
				var to: Vector3 = on.pos + jump.dir.cross(Vector3.UP) * (3.0 if side % 2 == 1 else -3.0)
				to.y = R._ask(geo, "ground", [to], on.pos.y)
				jump.to = to
			return jump
		var plan := _shown(move, "none" if move == "howl" else "line", dog, on)
		if move != "howl":
			plan.wide = RAM_WIDE if move == "ram" or dog.angry else float(M.DOG.hound.bite)
			plan.to = dog.pos + plan.dir * M.CHARGE_LEN
		return plan

	func _shown(word: String, shape: String, dog: Dictionary, cat: Dictionary) -> Dictionary:
		var at: Vector3 = cat.get("pos", dog.pos)
		return {"word": word, "shape": shape, "cat": cat, "dir": R._flat_dir(dog.pos, at), "from": dog.pos, "to": at}

	## A dog that jumps at a place and has been pushed too far from it since: it bites nobody.
	func falls_short(dog: Dictionary) -> bool:
		return dog.kind != "leader" and dog.plan.get("shape", "") == "patch" \
			and R.flat_dist(dog.pos, dog.plan.to) > float(M.DOG[dog.kind].move) + float(M.DOG[dog.kind].bite) + 0.5

	## How far round the place it jumps at a dog bites: one tile, and an angry leader two.
	func round_of(dog: Dictionary) -> float:
		return LEAP_R + float(dog.angry)

	## [ASSUMPTION] An angry leader also snaps at everyone who ends beside it, whatever its move: hit it, and be gone.
	func beside(dog: Dictionary, cat: Dictionary) -> bool:
		return dog.angry and dog.plan.get("shape", "none") != "none" and maxf(absf(cat.pos.x - dog.pos.x), absf(cat.pos.z - dog.pos.z)) <= LEAP_R \
			and cat.pos.y - dog.pos.y <= float(M.DOG.leader.bite_up) + 0.001

	## Does this cat stand where that dog bites on its side? The tiles the player was shown (geo.danger), or the same shapes on a flat street.
	func covers(dog: Dictionary, cat: Dictionary, geo := {}) -> bool:
		if geo.has("danger"):
			return geo.danger.call(dog, cat)
		if beside(dog, cat):
			return true
		var up: float = cat.pos.y - dog.pos.y
		match String(dog.plan.get("shape", "none")):
			"patch":
				var to: Vector3 = dog.plan.to
				return not falls_short(dog) and maxf(absf(cat.pos.x - to.x), absf(cat.pos.z - to.z)) <= round_of(dog) and absf(cat.pos.y - to.y) <= LEAP_R
			"line":
				var at := _along(dog.pos, dog.plan.dir, cat.pos, dog.plan.wide)
				return at >= 0.0 and at <= M.CHARGE_LEN and up <= (RAM_UP if dog.plan.word == "ram" else float(M.DOG[dog.kind].bite_up)) + 0.001
		return false

	## The pieces that have to break in the round of a howl to stop it: more for every cat that can break them.
	func howl_needs() -> int:
		return HOWL_BREAK + 2 * (standing_cats().size() - 1)

	## The cat a leader leaps at: the one highest up, where nothing else of it can reach, then the nearest.
	func _leap_pick(dog: Dictionary) -> Dictionary:
		var best := {}
		for cat: Dictionary in standing_cats():
			if R.flat_dist(dog.pos, cat.pos) <= LEAP_FAR and (best.is_empty() or cat.pos.y > best.pos.y + 0.5
					or (cat.pos.y > best.pos.y - 0.5 and R.flat_dist(dog.pos, cat.pos) < R.flat_dist(dog.pos, best.pos))):
				best = cat
		return best

	## Is this blow one from behind? Only a paw on the ground is: a fall comes from above. The big tomcat's Pounce is a blow with the shoulder.
	## A dog keeps looking the way its shown move goes, so the player can always walk round to its back.
	func from_behind(cat: Dictionary, dog: Dictionary, move: String) -> bool:
		return dog.state == "up" and (move == "claw" or (move == "pounce" and cat.kind == "tom")) and R.behind(dog, cat.pos)

	## A leader loses pieces of its guard by something that is no hit: a bite that met air, a wall. True when that was the last one.
	func _crack(dog: Dictionary, pieces: int) -> bool:
		if dog.kind != "leader" or dog.state != "up" or dog.guard <= 0:
			return false
		dog.broke += mini(dog.guard, pieces)
		dog.guard = maxi(0, dog.guard - pieces)
		if dog.guard > 0:
			return false
		dog.merge({"state": "back", "open": false, "down": int(side == "cats")}, true)
		return true

	## The cat it goes for when none is in reach: the nearest one low enough, else the nearest.
	func _wanted(dog: Dictionary) -> Dictionary:
		var best := {}
		for cat: Dictionary in standing_cats():
			var off := R.flat_dist(dog.pos, cat.pos) + (0.0 if cat.pos.y - dog.pos.y <= float(M.DOG[dog.kind].bite_up) + 0.001 else 1000.0)
			if best.is_empty() or off < R.flat_dist(dog.pos, best.pos) + (0.0 if best.pos.y - dog.pos.y <= float(M.DOG[dog.kind].bite_up) + 0.001 else 1000.0):
				best = cat
		return best

	## The cat a dog runs a line through: one it sees, with no other dog in the way, then the most cats on the line, then the nearest.
	## A whippet takes the cat that is furthest from its friends.
	func _line_pick(dog: Dictionary, up: float, geo: Dictionary) -> Dictionary:
		var best := {}
		var most := -INF
		var wide: float = M.DOG.hound.bite
		for cat: Dictionary in standing_cats():
			var far := R.flat_dist(dog.pos, cat.pos)
			if far > M.CHARGE_LEN or cat.pos.y - dog.pos.y > up + 0.001 or not R._ask(geo, "reach", [dog, cat], true):
				continue
			var dir := R._flat_dir(dog.pos, cat.pos)
			var on := func(a: Dictionary) -> bool:
				var at := _along(dog.pos, dir, a.pos, wide)
				return not is_same(a, dog) and at >= 0.0 and at <= M.CHARGE_LEN
			var good: float = standing_cats().filter(on).size()
			if dog.kind == "whippet":
				good = standing_cats().reduce(func(gap: float, c: Dictionary) -> float: return gap if is_same(c, cat) else minf(gap, R.flat_dist(c.pos, cat.pos)), 9.0)
			var score := good - 10.0 * int(active().any(on)) - far / 100.0
			if score > most:
				most = score
				best = cat
		return best

	## what: "jump" (Pounce) or "paw" (Claw, Bat, Yowl). A cat whose handed go is used up moves on to its own turn here.
	func can(cat: Dictionary, what: String) -> bool:
		if side != "cats" or cat.out:
			return false
		if not cat.jump and not cat.paw:
			_own_turn(cat)
		return cat[what] and not cat.done

	## Call it when the move starts, before strike(). False, and nothing spent, when the cat has not got it.
	func spend(cat: Dictionary, what: String) -> bool:
		if not can(cat, what):
			return false
		if not _earned:
			_end_chain()
		_earned = false
		_again = {}
		if cat.tag_used:
			cat.tag = 0
			cat.tag_used = false
		cat[what] = false
		return true

	## Several strikes after one spend are one action: a Yowl, or a barrel along a line.
	func strike(cat: Dictionary, dog: Dictionary, move: String, amount: int, opts := {}) -> Dictionary:
		_join(dog)                                             # a dog that stood outside the fight, or had walked off, is in it once it is hit: else nobody ever lets it up again
		var o: Dictionary = opts.merged({"tag": cat.tag, "behind": from_behind(cat, dog, move)})
		var out := R.preview(dog, move, amount, o)
		out.angry = R.apply(dog, move, amount, o).angry
		if out.dealt > 0 or out.pieces > 0:
			cat.tag_used = true
			dog.misses = -1                                    # a dog that is being hit does not walk off: two whole rounds without a hit first
		if out.result == "back" and cat.kind == "tom" and move == "pounce":
			dog.down = 1                                       # it stays down one turn longer
		if out.again:
			_give_again(cat)
		return out

	## For the street's own knocks: the big tomcat's Claw into a wall or a dog, a fall of 2 tiles.
	## sea: the dog fell in and is flat. Earns Again like a hit. False if it changed nothing.
	func knock(cat: Dictionary, dog: Dictionary, sea := false) -> bool:
		if dog.state == "flat" or (dog.state == "back" and not sea):
			return false
		if dog.kind == "leader" and not sea and dog.guard > WEAK_BREAKS:
			_crack(dog, WEAK_BREAKS)
			return true
		dog.state = "flat" if sea else "back"
		if sea:
			dog.n = 0
		elif dog.kind == "leader":
			dog.merge({"guard": 0, "down": 1, "open": false}, true)
		_give_again(cat)
		return true

	## The dog the grey cat's bell would draw: the nearest standing one in reach that does not follow her yet, or {}.
	func bell_dog(cat: Dictionary) -> Dictionary:
		var best := {}
		for dog: Dictionary in active():
			var d := R.flat_dist(cat.pos, dog.pos)
			if dog.state == "up" and not _follows(dog) and d <= YOWL_FAR.grey \
					and (best.is_empty() or d < R.flat_dist(cat.pos, best.pos)):
				best = dog
		return best

	## Spend "paw" first. The grey cat's bell takes one dog. Else it hits every dog within 4 tiles and calls the ones further off (geo.others) at the end of the dogs' side.
	func yowl(cat: Dictionary) -> Array:
		var out: Array = []
		_heard.append(cat.pos)
		if cat.kind == "grey":
			var one := bell_dog(cat)
			if not one.is_empty():
				one.merge({"follow": BELL, "after": cat}, true)
				one.plan = _plan(one)
				var rung := strike(cat, one, "yowl", R.move_amount(cat, "yowl"))      # 0, as the growl: it knocks no dog down
				rung.dog = one
				out.append(rung)
			return out
		for dog: Dictionary in active():
			if R.flat_dist(cat.pos, dog.pos) > YOWL_FAR[cat.kind]:         # [ASSUMPTION] measured flat, as the range is
				continue
			# [ASSUMPTION] The growl deals nothing, so by "a hit of 0 never" it knocks no dog down, weak point or not.
			if cat.kind == "tom" and dog.n <= GROWL_MAX:
				dog.skip = true
			var hit := strike(cat, dog, "yowl", R.move_amount(cat, "yowl"))
			hit.dog = dog
			out.append(hit)
		return out

	func tag(from_cat: Dictionary, to_cat: Dictionary) -> bool:
		if side != "cats" or _again.is_empty() or not is_same(_again, from_cat) or is_same(from_cat, to_cat) \
				or to_cat.out or R._has(_handed, to_cat):
			return false
		from_cat.merge(_before, true)                          # the go is given away; what it had before stays
		if to_cat.saved.is_empty():                            # its own turn waits until this go is used
			to_cat.saved = {"jump": to_cat.jump, "paw": to_cat.paw, "done": to_cat.done}
		to_cat.merge({"jump": true, "paw": true, "done": false, "start": to_cat.pos, "tag": tag_bonus, "tag_used": false}, true)
		tag_bonus += 1
		_handed.append(to_cat)
		_again = {}
		return true

	## The dog a small fish at `pos` would draw now: the nearest standing one that sees it and has had none in this fight, or {}.
	func bait_dog(cat: Dictionary, pos: Vector3, geo := {}) -> Dictionary:
		if side != "cats" or cat.out or cat.done or cat.baited:
			return {}
		var best := {}
		for dog: Dictionary in active():
			if dog.state == "up" and not dog.ate and (best.is_empty() or R.flat_dist(dog.pos, pos) < R.flat_dist(best.pos, pos)) \
					and R._ask(geo, "sees", [dog, pos], true):
				best = dog
		return best

	## Once on a cat's turn. The fish itself is the caller's to take away. Returns the dog that will come, or {}.
	func bait(cat: Dictionary, pos: Vector3, geo := {}) -> Dictionary:
		var best := bait_dog(cat, pos, geo)
		if not best.is_empty():
			cat.baited = true
			best.ate = true
			best.bait = pos
			best.plan.merge({"word": "eats", "shape": "none"}, true)      # it bites nobody, so there is no shape to draw
		return best

	## One cat is finished. What it did not use stays with it: each move kept takes one bite for it.
	func end_turn(cat: Dictionary) -> void:
		if cat.saved.is_empty():
			cat.done = true
		else:
			_own_turn(cat)

	func pile_offered() -> bool:
		return side == "cats" and not pile_dogs().is_empty()

	## The dogs a pile-on lands on: all of them when every one is down, or a leader whose guard is broken, whatever stands beside it.
	func pile_dogs() -> Array:
		var left := active()
		if left.size() >= PILE_MIN_DOGS and left.all(func(d: Dictionary) -> bool: return d.state == "back"):
			return left
		return left.filter(func(d: Dictionary) -> bool: return d.kind == "leader" and d.state == "back" and pile_sum(d) > 0)

	## What it takes from this dog: each cat's height over it and 3 more. On a leader only the cats that kept their Pounce leap.
	func pile_sum(dog: Dictionary) -> int:
		var sum := 0
		for cat: Dictionary in standing_cats():                # Hit is not in it: movement rule 12, the number is the height
			if dog.kind != "leader" or cat.jump:
				sum += maxi(0, roundi(cat.pos.y - dog.pos.y)) + PILE
		return sum

	## Ends the cats' side too: do not call end_cats_side() after it.
	func pile_on() -> Array:
		if not pile_offered():
			return []
		var out: Array = []
		var under := pile_dogs()
		var sums := under.map(pile_sum)
		for dog: Dictionary in under:
			var sum: int = sums[out.size()]
			dog.n = maxi(0, int(dog.n) - sum)
			if dog.kind == "leader":
				for cat: Dictionary in standing_cats():
					cat.jump = false                           # they leapt: that move takes no bite on the side that follows
			if dog.n == 0:
				dog.state = "flat"
			out.append({"dog": dog, "word": "pile-on", "dealt": sum, "left": dog.n, "result": "flat" if dog.n == 0 else "hit", "angry": R._anger(dog)})
		return out + end_cats_side()

	## geo.kitten(dog) -> bool: can the kitten get to it.
	func end_cats_side(geo := {}) -> Array:
		if side != "cats":
			return []
		side = "dogs"
		_begun = false
		for cat: Dictionary in cats:
			cat.jump = cat.jump or cat.saved.get("jump", false)
			cat.paw = cat.paw or cat.saved.get("paw", false)
			cat.kept = int(cat.jump) + int(cat.paw)
			cat.saved = {}
		var out: Array = []
		for dog: Dictionary in active():
			dog.struck = false                                 # a collar halves the first hit of the next turn again
			if dog.state == "back" and dog.n <= KITTEN_LEFT and R._ask(geo, "kitten", [dog], true):
				dog.state = "flat"
				dog.n = 0
				out.append({"dog": dog, "word": "kitten"})
		return out

	func _give_again(cat: Dictionary) -> void:
		if not is_same(_again, cat):
			_before = {"jump": cat.jump, "paw": cat.paw}
		_again = cat
		_earned = true
		cat.jump = true
		cat.paw = true
		cat.start = cat.pos

	func _own_turn(cat: Dictionary) -> void:
		if not cat.saved.is_empty():
			cat.merge(cat.saved, true)
			cat.saved = {}
			cat.start = cat.pos

	func _end_chain() -> void:
		_handed = []
		tag_bonus = TAG_FIRST

	# ------------------------------------------------------------ the dogs' side

	## geo, all optional, each a Callable:
	##   ground(pos) -> float            the street's height there; without it, the height the dog stands at
	##   line(from, to) -> Dictionary    {"at": tiles, "what": "wall" | "sea"} for what ends a charge, or {}
	##   reach(dog, cat) -> bool         no wall keeps them apart
	##   others(pos, radius) -> Array    dogs not in the fight, nearest first
	##   way(from, to, far, near) -> Vector3    where a dog stands after `far` tiles of its way, or once it is `near`
	##   step(from, to) -> Vector3       the last floor on the straight line, before a wall or the water: a charge or a dodge ends there
	##   danger(dog, cat) -> bool        the cat stands on a tile that dog was shown to bite on. With it the drawn tiles decide, and not the rings
	##   dodges(dog, cat) -> bool        for dogs_side() only: does the player's jump come in time
	func dogs_side(geo := {}) -> Array:
		var events: Array = []
		while true:
			var e := next_dog(geo)
			if e.is_empty():
				break
			settle(e, e.chances.is_empty() or R._ask(geo, "dodges", [e.dog, e.chances[0].cat], true))
			events.append(e)
		return events + callers(geo)

	## The next dog does its move, or {} when all have. Where a cat that kept its jump is about to be bitten the event holds
	## `chances`: call settle() with what the player did before the next dog moves.
	func next_dog(geo := {}) -> Dictionary:
		if side != "dogs" or over() == "lost":
			return {}
		if not _begun:
			_begun = true
			_queue = _order()
			for cat: Dictionary in cats:
				cat.bitten = false
				cat.guarded = false
		if _queue.is_empty():
			return {}
		var dog: Dictionary = _queue.pop_front()
		var e := _event(dog, dog.plan.get("word", ""))
		_act(dog, e, geo)
		e.to = dog.pos
		return e

	## A cat in the dog's jaws and what the player pressed. In time it springs clear, and the dog has bitten air and stands open. Not in time, a move it
	## kept takes the bite for it. With nothing kept it is a heart, and one on a side at the most.
	func settle(e: Dictionary, in_time: bool) -> void:
		for one: Dictionary in e.chances:
			var cat: Dictionary = one.cat
			if in_time:
				if cat.kind == "tom":                          # [ASSUMPTION] he does not jump: he stands, and throws it off
					e.blocked.append(cat)
				else:
					cat.pos = one.to
					e.dodged.append(cat)
				if e.dog.state == "up":
					e.dog.open = true
					e.broke = _crack(e.dog, 1)
			elif cat.kept > 0:
				cat.kept -= 1
				e.blocked.append(cat)
			else:
				_hurt(cat, e)

	## After the last dog: those that heard the fight come in.
	func callers(geo := {}) -> Array:
		var events: Array = []
		if side != "dogs" or over() == "lost" or active().is_empty():
			return events
		# [ASSUMPTION] Dogs that join do so after the others have moved: they had no move to show.
		for pos: Vector3 in _heard:
			_call(pos, M.HEAR_YOWL, events, geo)
		_heard = []
		if loud and not _loud_called:
			_loud_called = true
			_call(standing_cats()[0].pos, M.HEAR_YOWL, events, geo)
		return events

	## Who goes first. [ASSUMPTION] A line cannot turn, so a dog with a cat on it runs before a dodge moves that cat off it, and one with nobody there
	## waits until last, in case a cat springs onto it. Between them a leader shakes a cat down for the rest, then the shortest reach to the longest.
	func _order() -> Array:
		var turn := func(d: Dictionary) -> float:
			if d.kind in LINES and d.plan.get("shape", "") == "line":
				return 0.0 if standing_cats().any(func(c: Dictionary) -> bool: return covers(d, c)) else INF
			return (1.0 if d.kind == "leader" else 1.0 + M.DOG[d.kind].move)
		var out: Array = []
		for dog: Dictionary in active():                       # dogs of one kind keep the order they joined in
			var k := out.size()
			while k > 0 and turn.call(out[k - 1]) > turn.call(dog):
				k -= 1
			out.insert(k, dog)
		return out

	func over() -> String:
		if cats.any(func(c: Dictionary) -> bool: return c.kind == "tux" and c.hearts <= 0):
			return "lost"
		# [ASSUMPTION] The pack is its leader's: with it flat the others run. The owner beat a leader and never touched the dog beside it, and that dog was simply gone.
		var bosses := dogs.filter(func(d: Dictionary) -> bool: return d.kind == "leader")
		if not bosses.is_empty() and bosses.all(func(d: Dictionary) -> bool: return d.state == "flat"):
			return "won"
		if not active().is_empty():
			return ""
		# [ASSUMPTION] One dog that gave up makes it "left", even when others were flattened.
		return "left" if dogs.any(func(d: Dictionary) -> bool: return d.gone) else "won"

	func _event(dog: Dictionary, word: String) -> Dictionary:
		return {"dog": dog, "word": word, "from": dog.pos, "to": dog.pos, "bit": [], "dodged": [], "blocked": [], "shaken": [],
			"knocked": [], "missed": false, "got_up": false, "gave_up": false, "joined": [], "chances": []}

	func _act(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		dog.open = false
		if dog.state == "back":
			dog.eating = false
			dog.bait = null
			if stays_down(dog):
				if dog.down > 0:
					dog.down -= 1
				else:
					dog.lay = true
				e.word = "stays down"
				return
			dog.lay = false
			dog.state = "up"
			dog.guard = dog.guard_full
			e.got_up = true
			if dog.kind != "leader":
				dog.skip = false
				e.word = "gets up"
				return
		if dog.skip:
			dog.skip = false
			e.word = "backs off"
			return
		dog.eating = false
		if dog.bait != null:
			dog.pos = geo.way.call(dog.pos, dog.bait, INF, 0.0) if geo.has("way") else Vector3(dog.bait.x, dog.pos.y, dog.bait.z)
			dog.bait = null
			dog.eating = true                                  # through the cats' next side
			e.word = "eats"
			return
		if _follows(dog):                                      # [ASSUMPTION] getting up, backing off and eating are not one of its two moves
			dog.follow -= 1
			e.word = "follows"
			_come(dog, dog.after, geo)
			return
		if dog.plan.get("word", "") == "howl":
			dog.misses = 0
			if dog.broke >= howl_needs():
				e.word = "chokes"
				dog.open = true
				return
			dog.guard = mini(dog.guard_full, dog.guard + HOWL_MENDS)
			for other: Dictionary in R._ask(geo, "howl", [dog], []):
				if _join(other):
					e.joined.append(other)
			return
		var shape: String = dog.plan.get("shape", "none")
		if shape == "line":
			_charge(dog, e, geo)
		elif shape == "patch" and dog.kind == "leader":
			_leap(dog, e, geo)
		elif shape == "patch":
			_snap(dog, e, geo)
		else:
			_draw_near(dog, e, geo)
		if shape != "none":
			dog.misses = 0
			e.missed = dog.state == "up" and e.chances.is_empty() and e.shaken.is_empty()
			if e.missed and dog.kind == "leader":              # [ASSUMPTION] air costs a leader one shield, a wall three: where the player stands decides what it runs into
				e.broke = _crack(dog, 1)
			elif e.missed and shape == "line":
				dog.open = true                                # [ASSUMPTION] it ran itself out and caught nobody: any hit floors it on the cats' next turn
			return
		dog.misses += 1                                        # it had nobody to go for on this side
		if dog.misses >= GIVE_UP and dog.state == "up":
			dog.merge({"gone": true, "wary": true}, true)      # it keeps what it lost, as Tux does (owner's play: "it has all of its lives again, not fair")
			e.gave_up = true

	## Down on the three tiles by three it was shown to land on, at any height, and back to where it stood.
	func _leap(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var to: Vector3 = dog.plan.to
		e.leap = to
		for cat: Dictionary in standing_cats():
			if covers(dog, cat, geo):
				_bite(dog, cat, e, geo, R._flat_dir(to, cat.pos) if R.flat_dist(to, cat.pos) > 0.1 else R._flat_dir(dog.pos, to), to)

	## At the place where a cat stood, and at whoever is still on the three tiles by three round it.
	func _snap(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var under := standing_cats().filter(func(c: Dictionary) -> bool: return covers(dog, c, geo))
		var to: Vector3 = dog.plan.to if under.is_empty() else under[0].pos
		_walk(dog, to, float(M.DOG[dog.kind].move) + 1.5, 0.0 if under.is_empty() else float(M.DOG[dog.kind].bite), geo)
		for cat: Dictionary in under:
			_bite(dog, cat, e, geo, R._flat_dir(dog.pos, cat.pos), dog.pos)

	## Nobody it can get at: it comes nearer, and a terrier yaps one more dog in, once. A bulldog stays where it is.
	func _draw_near(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		if dog.kind == "terrier" and not dog.yapped:
			dog.yapped = true
			for other: Dictionary in R._ask(geo, "others", [dog.pos, M.HEAR_YOWL], []):   # [ASSUMPTION] a yap carries as far as a Yowl
				if _join(other):
					e.word = "yap"
					e.joined.append(other)
					return
		var cat := _wanted(dog)
		if dog.kind != "bulldog" and not cat.is_empty():
			_come(dog, cat, geo)

	func _come(dog: Dictionary, cat: Dictionary, geo: Dictionary) -> void:
		_walk(dog, cat.pos, M.DOG[dog.kind].move, M.DOG[dog.kind].bite, geo)

	## Up to `run` tiles of its way, or until it is `near`.
	func _walk(dog: Dictionary, to: Vector3, run: float, near: float, geo: Dictionary) -> void:
		if geo.has("way"):
			dog.pos = geo.way.call(dog.pos, to, run, near)
		elif not geo.has("ground"):                            # a real town that gives no way: stay, the straight line may end in the sea
			dog.pos += R._flat_dir(dog.pos, to) * clampf(R.flat_dist(dog.pos, to) - near, 0.0, run)

	## [ASSUMPTION] A ram bites on the ground, up to the terrier's reach of 1.3. A cat higher up is shaken down and loses its perch, not a heart.
	func _shake(dog: Dictionary, cat: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		cat.pos.y = R._ask(geo, "ground", [cat.pos], dog.pos.y)
		if cat.pos.y - dog.pos.y > M.STEP:                     # it stands on a box and there is no ground under it: it lands beside the dog
			var out := R._flat_dir(cat.pos, dog.pos)
			for way: Vector3 in [out.cross(Vector3.UP), Vector3.UP.cross(out), out]:
				var spot: Vector3 = dog.pos + way * float(M.DOG[dog.kind].bite)
				var y: float = R._ask(geo, "ground", [spot], dog.pos.y)
				if absf(y - dog.pos.y) <= M.STEP and R._ask(geo, "line", [dog.pos, spot], {}).is_empty():
					cat.pos = Vector3(spot.x, y, spot.z)
					break
		e.shaken.append(cat)

	## Runs the shown direction from where the dog stands now, so a push moves the line with it.
	func _charge(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var from: Vector3 = dog.pos
		var dir: Vector3 = dog.plan.dir
		var wide: float = dog.plan.wide
		var ram: bool = dog.plan.word == "ram"
		var stop: Dictionary = R._ask(geo, "line", [from, from + dir * M.CHARGE_LEN], {})
		var far: float = minf(M.CHARGE_LEN, stop.get("at", INF))
		var ends: String = stop.get("what", "") if stop.get("at", INF) <= M.CHARGE_LEN else ""
		if ends == "sea" and dog.kind == "leader":             # a leader stops at the edge, as it does when it is pushed
			ends = ""
		var hit := {}
		for other: Dictionary in active():
			var at := _along(from, dir, other.pos, wide)
			if not is_same(other, dog) and at > 0.0 and at <= far:
				far = at
				hit = other
		var on_line := standing_cats().filter(func(c: Dictionary) -> bool:
			if geo.has("danger"):
				return geo.danger.call(dog, c)
			if beside(dog, c):
				return true
			var at := _along(from, dir, c.pos, wide)
			var up: float = c.pos.y - from.y
			# a cat on the low box that ends the line is still at its mouth: it bites up to 2.5
			return at >= 0.0 and at <= far + (wide if ends == "wall" and up > M.STEP else 0.01) and up <= (RAM_UP if ram else float(M.DOG[dog.kind].bite_up)))
		on_line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _along(from, dir, a.pos, wide) < _along(from, dir, b.pos, wide))
		for cat: Dictionary in on_line:
			if ram and cat.pos.y - from.y > float(M.DOG.terrier.bite_up):
				_shake(dog, cat, e, geo)
				continue
			var side_way := dir.cross(Vector3.UP)
			if side_way.dot(cat.pos - from) < 0.0:
				side_way = -side_way
			_bite(dog, cat, e, geo, side_way, from + dir * clampf((cat.pos - from).dot(dir), 0.0, far))
		dog.pos = from + dir * far if ends == "sea" else R._ask(geo, "step", [from, from + dir * far], from + dir * far)
		if not hit.is_empty() or ends == "wall":
			for one: Dictionary in [dog] + ([hit] if not hit.is_empty() else []):
				if one.kind == "leader":
					_crack(one, WEAK_BREAKS)                   # what a wall takes of its guard, however it came to it
				else:
					one.state = "back"
				e.knocked.append(one)
		elif ends == "sea":
			dog.state = "flat"
			dog.n = 0
			e.word = "falls in the sea"
		else:
			dog.pos.y = R._ask(geo, "ground", [dog.pos], from.y)

	## A bite aimed at a cat. A dodge lands 3 tiles from `mouth`, the way `away` points.
	func _bite(dog: Dictionary, cat: Dictionary, e: Dictionary, geo: Dictionary, away: Vector3, mouth: Vector3) -> void:
		for tom: Dictionary in standing_cats():
			if tom.kind == "tom" and not tom.guarded and R.flat_dist(tom.pos, cat.pos) <= GUARD:
				tom.guarded = true                             # [ASSUMPTION] a bite aimed at him is his first bite too
				cat = tom
				break
		if cat.bitten or cat.out:
			return
		var to: Vector3 = mouth + away * M.DODGE
		to.y = R._ask(geo, "ground", [to], dog.pos.y)
		e.chances.append({"cat": cat, "to": R._ask(geo, "step", [cat.pos, to], to)})

	func _hurt(cat: Dictionary, e: Dictionary) -> void:
		if cat.bitten:
			return
		cat.bitten = true
		cat.hearts -= 1
		cat.out = cat.hearts <= 0
		e.bit.append(cat)

	## The nearest cat it can jump at from where it stands, apart from those in `but`.
	func _nearest(dog: Dictionary, geo: Dictionary, but := []) -> Dictionary:
		var best := {}
		var kind: Dictionary = M.DOG[dog.kind]
		for cat: Dictionary in standing_cats():
			var d := R.flat_dist(dog.pos, cat.pos)
			if d <= float(kind.move) + float(kind.bite) and cat.pos.y - dog.pos.y <= float(kind.bite_up) + 0.001 and not R._has(but, cat) \
					and R._ask(geo, "reach", [dog, cat], true) and (best.is_empty() or d < R.flat_dist(dog.pos, best.pos)):
				best = cat
		return best

	## How far along the line a thing on it stands, or -1 when it is off the line or behind.
	func _along(from: Vector3, dir: Vector3, pos: Vector3, wide: float) -> float:
		var d := Vector3(pos.x - from.x, 0.0, pos.z - from.z)
		var at := d.dot(dir)
		return at if at >= 0.0 and (d - dir * at).length() <= wide else -1.0

	func _join(dog: Dictionary) -> bool:
		if dog.state == "flat" or (R._has(dogs, dog) and not dog.gone):
			return false
		dog.merge({"gone": false, "misses": 0, "yapped": false, "ate": false, "bait": null, "skip": false, "follow": 0, "after": {}, "lay": false}, true)
		if not R._has(dogs, dog):
			dogs.append(dog)
		if dog.kind == "leader":
			loud_round = LOUD_BOSS
		return true

	func _call(pos: Vector3, radius: float, events: Array, geo: Dictionary) -> void:
		for other: Dictionary in R._ask(geo, "others", [pos, radius], []):
			if _join(other):
				var e := _event(other, "joins")
				e.joined = [other]
				events.append(e)
