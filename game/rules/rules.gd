extends RefCounted
## The fight's rules, from features/fight/design.md. No nodes. README.md here shows how to call them.
## Dogs and cats are Dictionaries. `==` on them compares what they hold, so two fresh terriers are
## equal: always compare with is_same().

const M := preload("res://levels/metrics.gd")

# the cats, from the move table in the cats note
const HEARTS := {"tux": 3, "tom": 2}
const CLAW := {"tux": 2, "tom": 3}
const YOWL := {"tux": 1, "tom": 0}         # the growl deals nothing
const BAT_ALONG := {"tux": 2, "tom": 4}
const BAT_FALL_MIN := 2
const SLAM := 2                            # the big tomcat's Pounce: the height he stands at plus this
const GROWL_MAX := 4                       # dogs of this number or less back off from the growl
const GUARD := 3.0                         # he takes the first bite aimed at a cat this near

# the rest of the fight note's table that levels/metrics.gd does not hold
const PILE := 3
const TAG_FIRST := 2
const TIMED := 1
const GIVE_UP := 2
const KITTEN_LEFT := 2
const LOUD_ROUND := 3
const RAM_UP := 4.0                        # hole 12: the leader's ram reaches 4
const PILE_MIN_DOGS := 2                   # hole 8


static func new_dog(kind: String, opts := {}) -> Dictionary:
	var data: Dictionary = M.DOG[kind]
	var dog := {
		"kind": kind, "n": data.n, "full": 0, "weak": data.weak, "shrug": data.shrug,
		"state": "up", "pos": Vector3.ZERO, "noticed": false, "wary": false, "ate": false, "plan": {},
		"eating": false, "bait": null, "skip": false, "down": 0, "misses": 0, "yapped": false, "gone": false,
	}
	dog.merge(opts, true)
	if not opts.has("full"):
		dog.full = dog.n
	return dog


static func new_cat(kind: String, opts := {}) -> Dictionary:
	var cat := {
		"kind": kind, "hearts": HEARTS[kind], "max_hearts": 0, "hit": 0, "pos": Vector3.ZERO, "start": Vector3.ZERO,
		"jump": true, "paw": true, "no_jump": false, "out": false,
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
				return 1 + int(cat.hit)
			var fall := fall_hit(facts.get("top", ground), ground)
			return fall + int(cat.hit) if fall > 0 else 0
		"claw":
			return CLAW[cat.kind] + int(cat.hit)
		"bat":
			return maxi(BAT_FALL_MIN, roundi(facts.fall)) if facts.has("fall") else BAT_ALONG[cat.kind]
		"yowl":
			return YOWL[cat.kind]
	return 0


## How a fight that starts now is named (rule 3).
static func start_of(dog: Dictionary, dogs: Array, move: String, bitten := false) -> String:
	if bitten:
		return "caught"
	if move != "pounce" or dog.wary or dogs.any(func(d: Dictionary) -> bool: return d.noticed):
		return "faceoff"
	return "ambush"


## opts: ambush, timed, eating, street (all bool), tag (the bonus, a number).
static func preview(dog: Dictionary, move: String, amount: int, opts := {}) -> Dictionary:
	var out := {"dealt": 0, "left": dog.n, "result": "none", "weak": false, "shrugged": false, "again": false, "words": ""}
	if dog.state == "flat":
		return out
	var ambush: bool = opts.get("ambush", false) and move == "pounce" and not dog.wary
	# [ASSUMPTION] An ambush sets a shrug aside altogether: the hit is not halved either.
	var shrugged: bool = dog.shrug == move and not ambush
	var hit := amount
	if amount > 0:                          # a growl or a missed fall is no hit, so no bonus makes it one
		hit += int(opts.get("tag", 0)) + (TIMED if opts.get("timed", false) and move != "yowl" else 0)
	if shrugged:
		hit >>= 1
	var was_back: bool = dog.state == "back"
	if was_back:
		hit *= 2
	out.dealt = hit
	out.left = maxi(0, int(dog.n) - hit)
	out.weak = dog.weak == move
	out.shrugged = shrugged
	if hit <= 0:
		out.words = "0 on %d: nothing" % dog.n
		return out
	var as_weak: bool = out.weak or ambush or opts.get("eating", false) or dog.eating
	# [ASSUMPTION] "never knocks a dog over" holds for a street jump on a weak point and in an ambush too.
	var knocks: bool = not was_back and not shrugged and not opts.get("street", false)
	if out.left == 0:
		out.result = "flat"
		out.words = "%d on %d: flat" % [hit, dog.n]
	elif knocks and hit * 2 >= int(dog.n):
		out.result = "back"
		out.words = "%d on %d: on its back" % [hit, dog.n]
	elif knocks and as_weak:
		out.result = "back"
		out.words = "weak point"
	else:
		out.result = "hit"
		out.words = "%d on %d%s" % [hit, dog.n, ": still down" if was_back else ""]
	out.again = out.result != "hit"
	return out


static func apply(dog: Dictionary, move: String, amount: int, opts := {}) -> Dictionary:
	var out := preview(dog, move, amount, opts)
	dog.n = out.left
	if out.result == "flat" or out.result == "back":
		dog.state = out.result
	return out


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
	var tag_bonus := TAG_FIRST

	var _handed: Array = []        # cats handed to in this chain
	var _again: Dictionary = {}    # the cat that has just earned Again
	var _before: Dictionary = {}   # what that cat had left before it
	var _earned := false           # the last action earned Again, so the chain lives
	var _heard: Array = []         # where a Yowl was given this round
	var _loud_called := false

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
		loud = loud or round >= LOUD_ROUND
		_end_chain()
		_again = {}
		for cat: Dictionary in standing_cats():
			cat.merge({"jump": not cat.no_jump, "paw": true, "no_jump": false, "start": cat.pos, "done": false,
				"tag": 0, "tag_used": false, "saved": {}, "baited": false}, true)
		var shown: Array = []
		for dog: Dictionary in active():
			dog.plan = {}
			if dog.state == "up" or dog.kind == "leader":      # a leader gets up and still acts, so it shows its move
				dog.plan = _plan(dog)
				var row: Dictionary = dog.plan.duplicate()
				row.dog = dog                                  # not in the plan itself: that would be a ring of references
				shown.append(row)
		return shown

	func _plan(dog: Dictionary) -> Dictionary:
		var cat := _nearest(dog, _reach_up(dog), INF, {})
		if cat.is_empty():
			cat = _nearest(dog, INF, INF, {})
		var dir := R._flat_dir(dog.pos, cat.pos) if not cat.is_empty() else Vector3.RIGHT
		var far: float = M.DOG[dog.kind].move
		var line: bool = dog.kind == "hound"
		return {
			"word": "charge" if line else ("ram" if dog.kind == "leader" else "chase"),
			"shape": "line" if line else "ring", "cat": cat, "dir": dir, "reach": far,
			"from": dog.pos, "to": dog.pos + dir * M.CHARGE_LEN if line else cat.get("pos", dog.pos),
		}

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
		var o: Dictionary = opts.merged({"tag": cat.tag})
		var out := R.apply(dog, move, amount, o)
		if out.dealt > 0:
			cat.tag_used = true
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
		dog.state = "flat" if sea else "back"
		if sea:
			dog.n = 0
		_give_again(cat)
		return true

	## Spend "paw" first. Hits every dog within 4 tiles and calls the ones further off (geo.others) at the end of the dogs' side.
	func yowl(cat: Dictionary) -> Array:
		var out: Array = []
		_heard.append(cat.pos)
		for dog: Dictionary in active():
			if R.flat_dist(cat.pos, dog.pos) > M.YOWL_R:         # [ASSUMPTION] measured flat, as the range is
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

	## Once on a cat's turn. The fish itself is the caller's to take away. Returns the dog that will come, or {}.
	func bait(cat: Dictionary, pos: Vector3, geo := {}) -> Dictionary:
		if side != "cats" or cat.out or cat.done or cat.baited:
			return {}
		var best := {}
		for dog: Dictionary in active():
			if dog.state == "up" and not dog.ate and R._ask(geo, "sees", [dog, pos], true) \
					and (best.is_empty() or R.flat_dist(dog.pos, pos) < R.flat_dist(best.pos, pos)):
				best = dog
		if not best.is_empty():
			cat.baited = true
			best.ate = true
			best.bait = pos
		return best

	## One cat is finished. A jump it did not use stays with it as its dodge.
	func end_turn(cat: Dictionary) -> void:
		if cat.saved.is_empty():
			cat.done = true
		else:
			_own_turn(cat)

	func pile_offered() -> bool:
		var left := active()
		return side == "cats" and left.size() >= PILE_MIN_DOGS \
			and left.all(func(d: Dictionary) -> bool: return d.state == "back")

	## Ends the cats' side too: do not call end_cats_side() after it.
	func pile_on() -> Array:
		if not pile_offered():
			return []
		var out: Array = []
		for dog: Dictionary in active():
			var sum := 0
			for cat: Dictionary in standing_cats():            # Hit is not in it: movement rule 12, the number is the height
				sum += maxi(0, roundi(cat.pos.y - dog.pos.y)) + PILE
			dog.n = maxi(0, int(dog.n) - sum)
			if dog.n == 0:
				dog.state = "flat"
			out.append({"dog": dog, "word": "pile-on", "dealt": sum, "left": dog.n, "result": "flat" if dog.n == 0 else "hit"})
		return out + end_cats_side()

	## geo.kitten(dog) -> bool: can the kitten get to it.
	func end_cats_side(geo := {}) -> Array:
		if side != "cats":
			return []
		side = "dogs"
		for cat: Dictionary in cats:
			cat.jump = cat.jump or cat.saved.get("jump", false)
			cat.saved = {}
		var out: Array = []
		for dog: Dictionary in active():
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
	func dogs_side(geo := {}) -> Array:
		var events: Array = []
		if side != "dogs":
			return events
		for cat: Dictionary in cats:
			cat.bitten = false
			cat.guarded = false
		for dog: Dictionary in active():                       # [ASSUMPTION] in the order they joined
			var e := _event(dog, dog.plan.get("word", ""))
			events.append(e)
			_act(dog, e, geo)
			e.to = dog.pos
			if over() == "lost":
				return events
		if active().is_empty():
			return events
		# [ASSUMPTION] Dogs that join do so after the others have moved: they had no move to show.
		for pos: Vector3 in _heard:
			_call(pos, M.HEAR_YOWL, events, geo)
		_heard = []
		if loud and not _loud_called:
			_loud_called = true
			_call(standing_cats()[0].pos, M.HEAR_YOWL, events, geo)
		return events

	func over() -> String:
		if cats.any(func(c: Dictionary) -> bool: return c.kind == "tux" and c.hearts <= 0):
			return "lost"
		if not active().is_empty():
			return ""
		# [ASSUMPTION] One dog that gave up makes it "left", even when others were flattened.
		return "left" if dogs.any(func(d: Dictionary) -> bool: return d.gone) else "won"

	func _event(dog: Dictionary, word: String) -> Dictionary:
		return {"dog": dog, "word": word, "from": dog.pos, "to": dog.pos, "bit": [], "dodged": [], "shaken": [],
			"knocked": [], "got_up": false, "gave_up": false, "joined": []}

	func _act(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		if dog.state == "back":
			dog.eating = false
			dog.bait = null
			if dog.down > 0:
				dog.down -= 1
				e.word = "stays down"
				return
			dog.state = "up"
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
			dog.pos = Vector3(dog.bait.x, dog.pos.y, dog.bait.z)
			dog.bait = null
			dog.eating = true                                  # through the cats' next side
			e.word = "eats"
			return
		# [ASSUMPTION] A side counts as "without reach" when no cat is near and low enough, not when a bite is dodged.
		var could := not _nearest(dog, _reach_up(dog), M.DOG[dog.kind].move, geo).is_empty()
		match dog.kind:
			"hound": _charge(dog, e, geo)
			"leader": _ram(dog, e, geo)
			_: _chase(dog, e, geo)
		if could or not e.bit.is_empty() or not e.dodged.is_empty():
			dog.misses = 0
			return
		dog.misses += 1
		if dog.misses >= GIVE_UP and dog.state == "up":
			dog.merge({"gone": true, "wary": true, "n": dog.full}, true)
			e.gave_up = true

	func _chase(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var cat := _nearest(dog, _reach_up(dog), M.DOG[dog.kind].move, geo)
		if not cat.is_empty():
			_run_to(dog, cat)
			_bite(dog, cat, e, geo, R._flat_dir(dog.pos, cat.pos), dog.pos)
		elif not dog.yapped:
			dog.yapped = true
			e.word = "yap"
			for other: Dictionary in R._ask(geo, "others", [dog.pos, M.HEAR_YOWL], []):   # [ASSUMPTION] a yap carries as far as a Yowl
				if _join(other):
					e.joined.append(other)
					return

	func _ram(dog: Dictionary, e: Dictionary, geo: Dictionary) -> void:
		var cat := _nearest(dog, RAM_UP, M.DOG[dog.kind].move, geo)
		if cat.is_empty():
			return
		_run_to(dog, cat)
		# [ASSUMPTION] "On the ground" is up to the terrier's reach, 1.3. Above that the leader rams and does not bite.
		if cat.pos.y - dog.pos.y <= M.DOG.terrier.bite_up:
			_bite(dog, cat, e, geo, R._flat_dir(dog.pos, cat.pos), dog.pos)
			return
		cat.pos.y = R._ask(geo, "ground", [cat.pos], dog.pos.y)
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
		var hit := {}
		for other: Dictionary in active():
			var at := _along(from, dir, other.pos, wide)
			if not is_same(other, dog) and at > 0.0 and at <= far:
				far = at
				hit = other
		var on_line := standing_cats().filter(func(c: Dictionary) -> bool:
			var at := _along(from, dir, c.pos, wide)
			return at >= 0.0 and at <= far + 0.01 and c.pos.y - from.y <= _reach_up(dog))
		on_line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _along(from, dir, a.pos, wide) < _along(from, dir, b.pos, wide))
		for cat: Dictionary in on_line:
			var side_way := dir.cross(Vector3.UP)
			if side_way.dot(cat.pos - from) < 0.0:
				side_way = -side_way
			_bite(dog, cat, e, geo, side_way, from + dir * _along(from, dir, cat.pos, wide))
		dog.pos = from + dir * far
		if not hit.is_empty():
			dog.state = "back"
			hit.state = "back"
			e.knocked = [dog, hit]
		elif ends == "wall":
			dog.state = "back"
			e.knocked = [dog]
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
		if cat.jump and cat.kind != "tom":                     # [ASSUMPTION] he does not jump, so he does not dodge
			cat.jump = false
			var to := mouth + away * M.DODGE
			to.y = R._ask(geo, "ground", [to], dog.pos.y)
			cat.pos = to
			e.dodged.append(cat)
			return
		cat.bitten = true
		cat.hearts -= 1
		cat.out = cat.hearts <= 0
		e.bit.append(cat)

	func _run_to(dog: Dictionary, cat: Dictionary) -> void:
		var gap := R.flat_dist(dog.pos, cat.pos) - float(M.DOG[dog.kind].bite)
		if gap > 0.0:
			dog.pos += R._flat_dir(dog.pos, cat.pos) * gap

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
		if dog.state == "flat" or R._has(dogs, dog):
			return false
		dog.merge({"gone": false, "misses": 0, "yapped": false, "ate": false, "bait": null, "skip": false}, true)
		dogs.append(dog)
		return true

	func _call(pos: Vector3, radius: float, events: Array, geo: Dictionary) -> void:
		for other: Dictionary in R._ask(geo, "others", [pos, radius], []):
			if _join(other):
				var e := _event(other, "joins")
				e.joined = [other]
				events.append(e)
