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
const LEAP_R := 1.5                        # half of the three tiles it lands on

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
		"face": Vector3.ZERO, "eyes": {}, "answered": false,   # where its teeth are; the cat a leader watches; it has bitten back on this side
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
		"jump": true, "paw": true, "no_jump": false, "out": false,
		"planted": false,                                      # [ASSUMPTION] it has acted: it stands where it is until an Again or the next round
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
		# [ASSUMPTION] The street took the heart already. With no cat marked, the first one was bitten.
		if start == "caught" and not cats.any(func(c: Dictionary) -> bool: return c.no_jump):
			cats[0].no_jump = true

	func active() -> Array:
		return dogs.filter(func(d: Dictionary) -> bool: return d.state != "flat" and not d.gone)

	func standing_cats() -> Array:
		return cats.filter(func(c: Dictionary) -> bool: return not c.out)

	# ------------------------------------------------------------ the cats' side

	func begin_cats_side() -> Array:
		round += 1
		side = "cats"
		loud = loud or round >= loud_round
		_end_chain()
		_again = {}
		for cat: Dictionary in standing_cats():
			cat.merge({"jump": not cat.no_jump, "paw": true, "no_jump": false, "start": cat.pos, "done": false, "planted": false,
				"tag": 0, "tag_used": false, "saved": {}, "baited": false, "bitten": false}, true)
		var shown: Array = []
		for dog: Dictionary in active():
			dog.plan = {}
			dog.merge({"answered": false, "broke": 0, "eyes": {}}, true)
			if dog.state == "up" or (dog.kind == "leader" and not stays_down(dog)):      # a leader gets up and still acts, so it shows its move
				dog.beat += 1
				dog.plan = _plan(dog)
				dog.eyes = dog.plan.cat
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

	func _plan(dog: Dictionary) -> Dictionary:
		if _follows(dog):                                      # it bites nobody, so there is no shape to draw
			return {"word": "follows", "shape": "none", "cat": dog.after, "dir": R._flat_dir(dog.pos, dog.after.pos),
				"reach": float(M.DOG[dog.kind].move), "from": dog.pos, "to": dog.after.pos}
		var move: String = dog.moves[dog.beat % dog.moves.size()] if dog.kind == "leader" else ""
		if move == "leap" or move == "howl":
			var on := _leap_pick(dog) if move == "leap" else _wanted(dog)
			if not on.is_empty():
				return {"word": move, "shape": "patch" if move == "leap" else "none", "cat": on, "dir": R._flat_dir(dog.pos, on.pos), "reach": LEAP_R, "from": dog.pos, "to": on.pos}
		var cat := _line_pick(dog) if dog.kind == "hound" or move == "lunge" else {}
		var line: bool = dog.kind == "hound" or not cat.is_empty()
		if cat.is_empty():
			cat = _wanted(dog)
		var dir := R._flat_dir(dog.pos, cat.pos) if not cat.is_empty() else Vector3.RIGHT
		var far: float = M.DOG[dog.kind].move
		return {
			"word": "charge" if dog.kind == "hound" else ("lunge" if line else ("ram" if dog.kind == "leader" else "chase")),
			"shape": "line" if line else "ring", "cat": cat, "dir": dir, "reach": far,
			"from": dog.pos, "to": dog.pos + dir * M.CHARGE_LEN if line else cat.get("pos", dog.pos),
		}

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

	## A leader never lets the cat it watches out of its eyes: walking round it does not help, another cat does.
	func watch() -> void:
		for dog: Dictionary in active():
			if dog.kind == "leader" and dog.state == "up" and not dog.open and not dog.eyes.is_empty() and not dog.eyes.out:
				dog.face = R._flat_dir(dog.pos, dog.eyes.pos)

	## Is this blow one from behind? Only a paw on the ground is: a fall comes from above. The big tomcat's Pounce is a blow with the shoulder.
	func from_behind(cat: Dictionary, dog: Dictionary, move: String) -> bool:
		return dog.state == "up" and (move == "claw" or (move == "pounce" and cat.kind == "tom")) and R.behind(dog, cat.pos)

	## Will the dog bite back at once? A Claw to its teeth, when it still stands after it and the blow took less than half of what it had.
	## The big tomcat's weight throws a dog too far for that, and a cat above its bite is safe.
	func answers(cat: Dictionary, dog: Dictionary, move: String, out: Dictionary) -> bool:
		return move == "claw" and cat.kind != "tom" and out.result == "hit" and dog.state == "up" and not dog.answered and int(out.dealt) * 2 < int(out.left) + int(out.dealt) \
			and not dog.open and not dog.eating and dog.bait == null and not dog.skip and not _follows(dog) and not R.behind(dog, cat.pos) \
			and cat.pos.y - dog.pos.y <= float(M.DOG["terrier" if dog.kind == "leader" else dog.kind].bite_up)

	## The bite back itself, as an event of the dogs' side: settle() it with what the player did. {} when there is none.
	func answer(cat: Dictionary, dog: Dictionary, out: Dictionary, geo := {}) -> Dictionary:
		if not out.get("answer", false) or dog.state != "up" or cat.out:
			return {}
		dog.answered = true
		var e := _event(dog, "bites back")
		var way := R._flat_dir(dog.pos, cat.pos)
		var near: Vector3 = dog.pos + way * maxf(0.0, R.flat_dist(dog.pos, cat.pos) - float(M.DOG[dog.kind].bite))
		dog.pos = R._ask(geo, "step", [dog.pos, near], near)      # his Claw pushed it off: it comes back at him
		e.to = dog.pos
		_snap(cat, e, geo, way, dog.pos)
		return e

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
		var cat := _nearest(dog, _reach_up(dog), INF, {})
		return cat if not cat.is_empty() else _nearest(dog, INF, INF, {})

	## The cat a hound charges through: a line clear of other dogs first, then the most cats on it, then the nearest.
	func _line_pick(dog: Dictionary) -> Dictionary:
		var best := {}
		var most := -INF
		var wide: float = M.DOG.hound.bite
		for cat: Dictionary in standing_cats():
			var far := R.flat_dist(dog.pos, cat.pos)
			if far > M.CHARGE_LEN or cat.pos.y - dog.pos.y > float(M.DOG[dog.kind].bite_up):
				continue
			var dir := R._flat_dir(dog.pos, cat.pos)
			var on := func(a: Dictionary) -> bool:
				var at := _along(dog.pos, dir, a.pos, wide)
				return not is_same(a, dog) and at >= 0.0 and at <= M.CHARGE_LEN
			var score: float = standing_cats().filter(on).size() - 10.0 * int(active().any(on)) - far / 100.0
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
		cat.planted = true
		return true

	## Several strikes after one spend are one action: a Yowl, or a barrel along a line.
	func strike(cat: Dictionary, dog: Dictionary, move: String, amount: int, opts := {}) -> Dictionary:
		watch()
		_join(dog)                                             # a dog that stood outside the fight, or had walked off, is in it once it is hit: else nobody ever lets it up again
		var o: Dictionary = opts.merged({"tag": cat.tag, "behind": from_behind(cat, dog, move)})
		var out := R.preview(dog, move, amount, o)
		out.answer = answers(cat, dog, move, out)
		out.angry = R.apply(dog, move, amount, o).angry
		if dog.state == "up" and (out.dealt > 0 or out.pieces > 0 or move == "yowl"):      # it turns to whoever hit it: that is how one cat opens its back to another
			dog.eyes = cat
			dog.face = R._flat_dir(dog.pos, cat.pos)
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
			to_cat.saved = {"jump": to_cat.jump, "paw": to_cat.paw, "done": to_cat.done, "planted": to_cat.planted}
		to_cat.merge({"planted": false, "jump": true, "paw": true, "done": false, "start": to_cat.pos, "tag": tag_bonus, "tag_used": false}, true)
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

	## One cat is finished. A jump it did not use stays with it as its dodge.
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
					cat.jump = false                           # they leapt: nobody has a dodge left on the side that follows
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
		cat.planted = false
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

	## A cat in the dog's jaws and what the player pressed. In time it blocks and loses nothing. With its Pounce kept it springs clear as well,
	## and the dog has bitten air and stands open. Too early or too late it is bitten.
	func settle(e: Dictionary, in_time: bool) -> void:
		for one: Dictionary in e.chances:
			var cat: Dictionary = one.cat
			if not in_time:
				_hurt(cat, e)
				continue
			if not one.clear:
				e.blocked.append(cat)
				continue
			cat.pos = one.to                                   # [ASSUMPTION] the jump stays his: whoever keeps the timing is clear of every dog in a row
			e.dodged.append(cat)
			if e.dog.state == "up":
				e.dog.open = side == "dogs"                    # a bite back that meets air costs a leader a piece and opens nobody: on paper it ended every fight in one turn
				e.broke = _crack(e.dog, 1)
				if e.broke and side == "cats":
					_give_again(cat)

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

	## Who goes first. [ASSUMPTION] A charge cannot turn, so a hound with a cat on its line runs before a dodge moves
	## that cat off it, and one with no cat there waits until last, in case a cat springs onto it. Between them a leader shakes a cat down for the rest; then the shortest reach to the longest, which finds a cat that sprang away.
	func _order() -> Array:
		var turn := func(d: Dictionary) -> float:
			if d.kind == "hound":
				var dir: Vector3 = d.plan.get("dir", Vector3.ZERO)
				return 0.0 if standing_cats().any(func(c: Dictionary) -> bool:
					var at := _along(d.pos, dir, c.pos, M.DOG.hound.bite)
					return at >= 0.0 and at <= M.CHARGE_LEN) else INF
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
			"knocked": [], "got_up": false, "gave_up": false, "joined": [], "chances": []}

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
		# [ASSUMPTION] A side counts as "without reach" when no cat is near and low enough, not when a bite is dodged.
		var could := standing_cats().any(func(c: Dictionary) -> bool: return _in(dog, c, _reach_up(dog), geo))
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
		if dog.plan.get("shape", "") == "patch":
			_leap(dog, e, geo)
		elif dog.plan.get("shape", "") == "line":
			_charge(dog, e, geo)
		elif dog.kind == "leader":
			_ram(dog, e, geo)
		else:
			_chase(dog, e, geo)
		var caught: bool = not e.bit.is_empty() or not e.chances.is_empty()
		if dog.state == "up" and not caught and e.shaken.is_empty() and (dog.plan.get("shape", "") in ["line", "patch"] or dog.kind == "whippet"):
			if dog.kind == "leader":                           # [ASSUMPTION] every cat that acts moves, so its lunge and its leap meet air often: that costs it a shield and no more
				_crack(dog, 1)
			else:
				dog.open = true                                # [ASSUMPTION] it ran itself out and caught nobody: its side is open on the cats' next turn
		if (could and not e.has("short")) or caught:
			dog.misses = 0
			return
		dog.misses += 1
		if dog.misses >= GIVE_UP and dog.state == "up":
			dog.merge({"gone": true, "wary": true}, true)      # it keeps what it lost, as Tux does (owner's play: "it has all of its lives again, not fair")
			e.gave_up = true

	## Down on the three tiles by three it was shown to land on, at any height, and back to where it stood.
	func _leap(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var to: Vector3 = dog.plan.to
		e.leap = to
		for cat: Dictionary in standing_cats():
			var under: bool = geo.danger.call(dog, cat) if geo.has("danger") else maxf(absf(cat.pos.x - to.x), absf(cat.pos.z - to.z)) <= LEAP_R and absf(cat.pos.y - to.y) <= LEAP_R
			if under:
				_bite(dog, cat, e, geo, R._flat_dir(to, cat.pos) if R.flat_dist(to, cat.pos) > 0.1 else R._flat_dir(dog.pos, to), to)

	func _chase(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var cat := _prey(dog, _reach_up(dog), geo)
		if not cat.is_empty():
			if _run_to(dog, cat, geo):
				_bite(dog, cat, e, geo, R._flat_dir(dog.pos, cat.pos), dog.pos)
			else:
				e.short = true
			return
		if dog.kind == "terrier" and not dog.yapped:
			dog.yapped = true
			for other: Dictionary in R._ask(geo, "others", [dog.pos, M.HEAR_YOWL], []):   # [ASSUMPTION] a yap carries as far as a Yowl
				if _join(other):
					e.word = "yap"
					e.joined.append(other)
					return
		if dog.kind == "bulldog":                              # it does not chase
			return
		cat = _close_in(dog, geo)
		if not cat.is_empty():
			_bite(dog, cat, e, geo, R._flat_dir(dog.pos, cat.pos), dog.pos)

	## The cat this dog goes for inside its ring, or {}: one that can still lose a heart on this side first. A whippet
	## takes the one furthest from the other cats, the rest the nearest.
	func _prey(dog: Dictionary, up: float, geo: Dictionary) -> Dictionary:
		var best := {}
		var most := -INF
		for cat: Dictionary in standing_cats():
			if not _in(dog, cat, up, geo):
				continue
			var score := -R.flat_dist(dog.pos, cat.pos)
			if dog.kind == "whippet" and standing_cats().size() > 1:
				score = INF
				for other: Dictionary in standing_cats():
					if not is_same(other, cat):
						score = minf(score, R.flat_dist(cat.pos, other.pos))
			if cat.bitten:
				score -= 1000.0
			if score > most:
				most = score
				best = cat
		return best

	## Is this cat where that dog bites on this side? The tiles the player was shown, or the ring when nobody drew tiles.
	func _in(dog: Dictionary, cat: Dictionary, up: float, geo: Dictionary) -> bool:
		if geo.has("danger"):
			return geo.danger.call(dog, cat)
		return R.flat_dist(dog.pos, cat.pos) <= M.DOG[dog.kind].move and cat.pos.y - dog.pos.y <= up + 0.001 \
			and R._ask(geo, "reach", [dog, cat], true)

	## No cat in reach: use the run to come nearer. Returns a cat it can bite from there (round a corner, inside its ring), or {}.
	func _close_in(dog: Dictionary, geo: Dictionary) -> Dictionary:
		var cat := _wanted(dog)
		if cat.is_empty():
			return {}
		var run: float = M.DOG[dog.kind].move
		var near: float = M.DOG[dog.kind].bite
		var ring: Vector3 = dog.pos
		_come(dog, cat, geo)
		cat = _nearest(dog, _reach_up(dog), near + 0.01, geo)
		return cat if not cat.is_empty() and not geo.has("danger") and R.flat_dist(ring, cat.pos) <= run else {}      # outside the shown ring is safe, and off the shown tiles always

	func _come(dog: Dictionary, cat: Dictionary, geo: Dictionary) -> void:
		var run: float = M.DOG[dog.kind].move
		var near: float = M.DOG[dog.kind].bite
		if geo.has("way"):
			dog.pos = geo.way.call(dog.pos, cat.pos, run, near)
		elif not geo.has("ground"):                            # a real town that gives no way: stay, the straight line may end in the sea
			dog.pos += R._flat_dir(dog.pos, cat.pos) * clampf(R.flat_dist(dog.pos, cat.pos) - near, 0.0, run)

	func _ram(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var cat := _prey(dog, RAM_UP, geo)
		if cat.is_empty():
			cat = _close_in(dog, geo)
		if cat.is_empty():
			return
		if not _run_to(dog, cat, geo):
			e.short = true
			return
		# [ASSUMPTION] "On the ground" is up to the terrier's reach, 1.3. Above that the leader rams and does not bite.
		if cat.pos.y - dog.pos.y <= M.DOG.terrier.bite_up:
			_bite(dog, cat, e, geo, R._flat_dir(dog.pos, cat.pos), dog.pos)
			return
		cat.pos.y = R._ask(geo, "ground", [cat.pos], dog.pos.y)
		if cat.pos.y - dog.pos.y > M.STEP:                     # it stands on a box and there is no ground under it: it lands beside the dog
			var out := R._flat_dir(cat.pos, dog.pos)
			for way: Vector3 in [out.cross(Vector3.UP), Vector3.UP.cross(out), out]:
				var spot: Vector3 = dog.pos + way * float(M.DOG[dog.kind].bite)
				var y: float = R._ask(geo, "ground", [spot], dog.pos.y)
				if absf(y - dog.pos.y) <= M.STEP and R._ask(geo, "line", [dog.pos, spot], {}).is_empty():
					cat.pos = Vector3(spot.x, y, spot.z)
					break
		cat.no_jump = true
		e.shaken.append(cat)

	## Runs the shown direction from where the dog stands now, so a push moves the line with it.
	func _charge(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var from: Vector3 = dog.pos
		var dir: Vector3 = dog.plan.dir
		var wide: float = M.DOG.hound.bite                     # [ASSUMPTION] the line is as wide as the hound's bite each way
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
			var at := _along(from, dir, c.pos, wide)
			var up: float = c.pos.y - from.y
			# a cat on the low box that ends the line is still at its mouth: it bites up to 2.5
			return at >= 0.0 and at <= far + (wide if ends == "wall" and up > M.STEP else 0.01) and up <= float(M.DOG[dog.kind].bite_up))
		on_line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _along(from, dir, a.pos, wide) < _along(from, dir, b.pos, wide))
		for cat: Dictionary in on_line:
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
		_snap(cat, e, geo, away, mouth)

	## The teeth are at this cat, and the player has a chance: a block, or with its Pounce kept a leap clear. `clear` says which.
	func _snap(cat: Dictionary, e: Dictionary, geo: Dictionary, away: Vector3, mouth: Vector3) -> void:
		if cat.bitten or cat.out:
			return
		var to: Vector3 = cat.pos
		var clear: bool = cat.jump and cat.kind != "tom"       # [ASSUMPTION] he does not jump: he only blocks
		if clear:
			to = mouth + away * M.DODGE
			to.y = R._ask(geo, "ground", [to], e.dog.pos.y)
			to = R._ask(geo, "step", [cat.pos, to], to)
		e.chances.append({"cat": cat, "to": to, "clear": clear})

	func _hurt(cat: Dictionary, e: Dictionary) -> void:
		if cat.bitten:
			return
		cat.bitten = true
		cat.hearts -= 1
		cat.out = cat.hearts <= 0
		e.bit.append(cat)

	## Up to the cat, by the lanes when the town gives them: straight on, a dog on the street below ran into the ground under him
	## and no move reached it there (owner's play). False when it is not at him after its run.
	func _run_to(dog: Dictionary, cat: Dictionary, geo: Dictionary) -> bool:
		var near: float = M.DOG[dog.kind].bite
		var gap := R.flat_dist(dog.pos, cat.pos) - near
		if gap <= 0.0:
			return true
		if not geo.has("way"):
			dog.pos += R._flat_dir(dog.pos, cat.pos) * gap
			return true
		dog.pos = geo.way.call(dog.pos, cat.pos, float(M.DOG[dog.kind].move) + 1.0, near)
		return R.flat_dist(dog.pos, cat.pos) <= near + 0.75 and cat.pos.y - dog.pos.y <= _reach_up(dog) + 0.001      # the way goes from tile to tile

	func _reach_up(dog: Dictionary) -> float:
		return RAM_UP if dog.kind == "leader" else float(M.DOG[dog.kind].bite_up)

	func _nearest(dog: Dictionary, up: float, far: float, geo: Dictionary) -> Dictionary:
		var best := {}
		for cat: Dictionary in standing_cats():
			var d := R.flat_dist(dog.pos, cat.pos)
			if d <= far and cat.pos.y - dog.pos.y <= up + 0.001 and R._ask(geo, "reach", [dog, cat], true) \
					and (best.is_empty() or d < R.flat_dist(dog.pos, best.pos)):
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
