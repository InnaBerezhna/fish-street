extends RefCounted
## The fight as numbers. One call to run() plays one fight to its end.
##
## Nothing here knows where anything stands. A place is four facts (the highest top in reach,
## cloth, loose things, walls) and a cat is a height. What is kept from the notes is the sum:
## the height of a drop against a dog's number, half and on its back, double, Again, Tag,
## the pile-on, the dogs' shown moves as a chance to be bitten, hearts, and the kitten's share.
##
## The fight takes a Dictionary:
##   dogs    the dogs in it (from deal.gd), changed as the fight goes
##   more    dogs that come when the fight gets loud, or when a terrier yaps or Tux yowls
##   hearts, hit, leap, push, catnip, bait     Tux
##   tom, grey, kit2                           the cats beside him; kit2 is the kitten's two nights
##   learned                                   the kinds the kitten already has
##   arena   {perch, cloth, loose, loose_h, wall, crate}
##   start   "ambush", "faceoff" or "caught";  open_h  the height Tux drops from to open it
##   known   the marks found so far ("hound|bat": true); shared with the month and added to
##   bot, R, rng

const Rules := preload("res://balance/rules.gd")


static func run(f: Dictionary) -> Dictionary:
	var R: Dictionary = f["R"]
	var out := {"won": false, "dead": false, "left": false, "rounds": 0, "loud": false, "flat": 0, "lessons": [],
		"tom_out": false, "grey_out": false, "bait_used": false, "catnip_used": false,
		"hearts": int(f["hearts"]), "max_hit": 0, "again": 0, "bites": 0, "hits": 0, "misses": 0}
	f["out"] = out
	f["th"] = int(f["open_h"])
	f["tom_hp"] = int(R["tom_hearts"]) if f["tom"] else 0
	f["grey_hp"] = int(R["grey_hearts"]) if f["grey"] else 0
	f["grey_h"] = int(f["arena"]["perch"])
	f["catnip_turns"] = 0
	f["ambush"] = f["start"] == "ambush"
	f["no_jump"] = false
	f["dodge"] = false
	f["near"] = null
	f["tom_near"] = null
	f["first"] = true          # the hit that opens the fight is made on a walking dog
	f["crate_used"] = false
	if f["start"] == "caught":
		out["hearts"] -= 1
		out["bites"] += 1
		f["th"] = 0
		f["no_jump"] = true
		if out["hearts"] <= 0:
			out["dead"] = true
			return out
	var idle := 0
	for round_i in range(1, 16):
		out["rounds"] = round_i
		if round_i == int(R["loud_round"]):
			out["loud"] = true
			for d: Dictionary in f["more"]:
				f["dogs"].append(d)
			f["more"] = []
		# --- the cats' side ---
		f["handed"] = {}
		f["tag_i"] = 0
		f["side_over"] = false
		for d: Dictionary in f["dogs"]:
			d["first_hit"] = true
		if f["grey_hp"] > 0:
			_grey_go(f, 0)
		if not f["side_over"]:
			_tux_go(f, 0)
		if not f["side_over"] and f["tom_hp"] > 0:
			_tom_go(f, 0)
		if not f["side_over"]:
			_offer_pile(f, true)
		_kitten(f)
		_sweep(f)
		if f["dogs"].is_empty():
			out["won"] = true
			return out
		# --- the dogs' side ---
		if f.has("trace"):
			f["trace"].append("-- dogs side, round %d: Tux at height %d with %d hearts, dodge %s, %d dogs left" % [round_i, f["th"], out["hearts"], f["dodge"], f["dogs"].size()])
		var reached: bool = _dogs_side(f)
		_sweep(f)
		if out["hearts"] <= 0:
			out["dead"] = true
			return out
		if f["dogs"].is_empty():
			out["won"] = true
			return out
		idle = 0 if reached else idle + 1
		if idle >= int(R["give_up"]):
			out["left"] = true
			return out
		f["ambush"] = false
	out["left"] = true
	return out


# ---------------------------------------------------------------- the three lines of a hit

## Lands one hit. Returns 2 if the dog is flat, 1 if it has just gone on its back, 0 otherwise.
static func _hit(f: Dictionary, d: Dictionary, move: String, base: int) -> int:
	var R: Dictionary = f["R"]
	f["known"][String(d["key"]) + "|" + move] = true
	var n: int = base
	var ambush: bool = f["ambush"] and (move == "pounce" or not R["ambush_pounce_only"])
	var shrugged: bool = d["shrug"] == move and not ambush
	var weak: bool = d["weak"] == move or d["eat"] or ambush
	if d["trait"] == "collared" and d["first_hit"]:
		n = n >> 1
	d["first_hit"] = false
	if shrugged:
		n = n >> 1
	var was_back: bool = d["back"] > 0
	if was_back:
		n *= 2
	var before: int = d["n"]
	d["n"] = before - n
	f["out"]["hits"] += 1
	if f.has("trace") and f.has("who"):
		f["trace"].append("      by " + String(f["who"]))
	if f.has("trace"):
		f["trace"].append("%s %d on the %s of %d%s%s" % [move, n, d["kind"], before, " (on its back)" if was_back else "", " (shrugged)" if shrugged else ""])
	f["out"]["max_hit"] = maxi(int(f["out"]["max_hit"]), n)
	if not R["ambush_all"]:
		f["ambush"] = false
	f["first"] = false
	if d["n"] <= 0:
		return 2
	var low: bool = move == "pounce" and f.get("low", false) and not R["street_downs"]
	if not was_back and not shrugged and not low and not d.get("stands", false) and (weak or (n * 2 >= before and (not d["leader"] or R["leader_half"]))):
		d["back"] = 2 if d["trait"] == "old" else 1
		d["cover"] = false
	if d["back"] > 0 and d["n"] <= int(R["kitten_left"]) and f["kit2"]:
		_kitten_takes(f, d)        # after its two nights the kitten does not wait
		return 2
	return 1 if (not was_back and d["back"] > 0) else 0


## What the player expects of a hit, from the marks found so far. [class, dealt]
static func _expect(f: Dictionary, d: Dictionary, move: String, base: int) -> Array:
	var n: int = base
	var known: bool = f["known"].has(String(d["key"]) + "|" + move)
	var ambush: bool = f["ambush"] and (move == "pounce" or not f["R"]["ambush_pounce_only"])
	var shrugged: bool = known and d["shrug"] == move and not ambush
	var weak: bool = (known and d["weak"] == move) or d["eat"] or ambush
	if d["trait"] == "collared" and d["first_hit"]:
		n = n >> 1
	if shrugged:
		n = n >> 1
	var was_back: bool = d["back"] > 0
	if was_back:
		n *= 2
	if n >= int(d["n"]):
		return [2, n]
	var low: bool = move == "pounce" and f.get("low", false) and not f["R"]["street_downs"]
	if not was_back and not shrugged and not low and not d.get("stands", false) and (weak or (n * 2 >= int(d["n"]) and (not d["leader"] or f["R"]["leader_half"]))):
		return [1, n]
	return [0, n]


## How much the player wants this outcome.
static func _value(f: Dictionary, d: Dictionary, e: Array, move: String) -> float:
	var R: Dictionary = f["R"]
	var bot: Dictionary = f["bot"]
	var cls: int = e[0]
	var dealt: int = e[1]
	var left: int = int(d["n"]) - dealt
	var teach: bool = bot["teach"] and not d["leader"] and not f["learned"].has(d["kind"]) and not f["out"]["lessons"].has(d["kind"])
	var kl: int = R["kitten_left"]
	if teach and d["back"] > 0 and int(d["n"]) <= kl:
		return -50.0                      # it is the kitten's: leave it
	var v: float = 0.0
	if cls == 2:
		v = 100.0 + float(d["n"])
	elif cls == 1:
		v = 60.0 + dealt
		if teach and left >= 1 and left <= kl:
			v += 80.0
	else:
		v = float(dealt) + (5.0 if d["back"] > 0 else 0.0)
		if teach and d["back"] > 0 and left >= 1 and left <= kl:
			v += 120.0
	if bot["probe"] and d["leader"] and not f["known"].has(String(d["key"]) + "|" + move):
		v += 15.0                         # an untried move on a leader may be its weak point
	return v


static func _acting(f: Dictionary) -> int:
	var c := 0
	for d: Dictionary in f["dogs"]:
		if d["n"] > 0 and d["back"] <= 0 and not d["eat"] and not d["skip"] and d["bell"] <= 0:
			c += 1
	return c


static func _sweep(f: Dictionary) -> void:
	var keep: Array = []
	for d: Dictionary in f["dogs"]:
		if d["n"] > 0:
			keep.append(d)
		else:
			f["out"]["flat"] += 1
	f["dogs"] = keep


static func _kitten_takes(f: Dictionary, d: Dictionary) -> void:
	d["n"] = 0
	if not d["leader"] and not f["out"]["lessons"].has(d["kind"]):
		f["out"]["lessons"].append(d["kind"])


## When the cats' side ends, a dog on its back with 2 or less left is the kitten's.
static func _kitten(f: Dictionary) -> void:
	for d: Dictionary in f["dogs"]:
		if d["n"] > 0 and d["back"] > 0 and d["n"] <= int(f["R"]["kitten_left"]):
			_kitten_takes(f, d)


static func _offer_pile(f: Dictionary, end_of_side: bool) -> bool:
	var R: Dictionary = f["R"]
	_sweep(f)
	var dogs: Array = f["dogs"]
	if dogs.is_empty() or dogs.size() < int(R["pile_min_dogs"]):
		return false
	for d: Dictionary in dogs:
		if d["back"] <= 0:
			return false
	if f["bot"]["teach"]:
		for d: Dictionary in dogs:
			if d["n"] <= int(R["kitten_left"]) and not d["leader"] and not f["learned"].has(d["kind"]):
				return false                # the pile-on would take the kitten's dog
	var s: int = int(f["th"]) + int(R["pile_tux"])
	if f["tom_hp"] > 0:
		s += int(R["pile_tom"])
	if f["grey_hp"] > 0:
		s += int(f["grey_h"]) + int(R["pile_grey"])
	var kills := 0
	for d: Dictionary in dogs:
		if s >= int(d["n"]):
			kills += 1
	if kills == dogs.size() or (end_of_side and kills > 0):
		if f.has("trace"):
			f["trace"].append("PILE-ON for %d on %d dogs" % [s, dogs.size()])
		for d: Dictionary in dogs:
			d["n"] -= s
		f["side_over"] = true
		f["out"]["max_hit"] = maxi(int(f["out"]["max_hit"]), s)
		_sweep(f)
		return true
	return false


# ---------------------------------------------------------------- Tux

static func _climb(f: Dictionary) -> int:
	var best: int = f["th"]
	var top: int = f["arena"]["perch"]
	for h: int in [2, 4, 5, 6, top]:
		if h <= top and h <= int(f["th"]) + 3 and h > best:
			best = h
	return best


static func _pounce_number(f: Dictionary, timed_cloth: bool) -> int:
	var R: Dictionary = f["R"]
	var n: int = int(f["th"]) + int(R["jump"]) if int(f["th"]) > 0 else int(R["street_jump"])
	var cloth: int = f["arena"]["cloth"]
	if cloth >= 0 and int(f["th"]) <= cloth:
		var c: int = cloth + int(R["jump"])
		if timed_cloth:
			c = int(floor(cloth + float(R["bounce"]) + int(f["leap"]) + 0.5))
		n = maxi(n, c)
	return n + int(f["hit"]) + (int(R["catnip"]) if f["catnip_turns"] > 0 else 0)


## The best thing Tux can do now: [value, move, dog].
static func _pick_tux(f: Dictionary, jump: bool, paw: bool, bonus: int) -> Array:
	var R: Dictionary = f["R"]
	var bot: Dictionary = f["bot"]
	var best: Array = [0.0, "", null]
	var danger: float = 12.0 * _acting(f) * float(bot["caution"])
	var skill: float = bot["skill"]
	var cloth_ok: bool = Rules.p(R["timed_p"], skill) >= 0.4
	for d: Dictionary in f["dogs"]:
		if d["n"] <= 0:
			continue
		if jump and not d["cover"]:
			f["low"] = int(f["th"]) == 0 and not (int(f["arena"]["cloth"]) >= 0)
			var e: Array = _expect(f, d, "pounce", _pounce_number(f, cloth_ok) + bonus)
			f["low"] = false
			var v: float = _value(f, d, e, "pounce")
			if e[0] == 0:
				v -= danger           # a Pounce that is not enough leaves him in the street
			# the chip says it will not do it, so a new player too climbs instead
			var weak_low: bool = e[0] == 0 and int(f["th"]) == 0 and not R["street_downs"] and int(f["arena"]["perch"]) > 0
			if v > best[0] and not weak_low:
				best = [v, "pounce", d]
		if not paw:
			continue
		var e2: Array = _expect(f, d, "claw", int(R["claw"]) + int(f["hit"]) + bonus)
		var v2: float = _value(f, d, e2, "claw")
		if not jump and e2[0] == 0 and int(f["th"]) > 0:
			v2 -= danger              # he has to come down for it and cannot get back up
		if v2 > best[0]:
			best = [v2, "claw", d]
		if bot["pounce_only"]:
			continue
		if int(f["arena"]["loose"]) > 0 and not (d["cover"] and int(f["th"]) > 0):
			var b: int = maxi(int(f["arena"]["loose_h"]), int(R["bat_min"])) if int(f["th"]) > 0 else int(R["bat_slide"])
			var e3: Array = _expect(f, d, "bat", b + bonus)
			var v3: float = _value(f, d, e3, "bat") + 1.0     # it is thrown from where he stands
			if v3 > best[0]:
				best = [v3, "bat", d]
		var e4: Array = _expect(f, d, "yowl", int(R["yowl"]) + bonus)
		var v4: float = _value(f, d, e4, "yowl") - (10.0 if not f["more"].is_empty() else 0.0)
		if v4 > best[0]:
			best = [v4, "yowl", d]
	return best


static func _tux_go(f: Dictionary, bonus: int) -> void:
	f["who"] = "Tux"
	var R: Dictionary = f["R"]
	var bot: Dictionary = f["bot"]
	var rng: RandomNumberGenerator = f["rng"]
	var skill: float = bot["skill"]
	var jump: bool = not f["no_jump"]
	var paw: bool = true
	f["no_jump"] = false
	_sweep(f)
	if f["dogs"].is_empty():
		return
	if bot["items"] and bonus == 0:
		if f["catnip"] and f["catnip_turns"] <= 0 and (f["dogs"].size() >= 2 or f["dogs"][0]["leader"]):
			f["catnip"] = false
			f["catnip_turns"] = 2
			f["out"]["catnip_used"] = true
		if f["bait"]:
			var big: Dictionary = {}
			for d: Dictionary in f["dogs"]:
				if d["back"] <= 0 and not d["baited"] and (big.is_empty() or int(d["n"]) > int(big["n"])):
					big = d
			if not big.is_empty():
				big["eat"] = true
				big["baited"] = true
				big["cover"] = false
				f["bait"] = false
				f["out"]["bait_used"] = true
	var guard := 0
	while guard < 14 and not f["side_over"]:
		guard += 1
		_sweep(f)
		if f["dogs"].is_empty() or _offer_pile(f, false):
			break
		var act: Array = _pick_tux(f, jump, paw, bonus)
		if act[1] == "":
			break
		var d: Dictionary = act[2]
		var move: String = act[1]
		if rng.randf() > float(bot["aim"]):
			var other: Dictionary = f["dogs"][rng.randi_range(0, f["dogs"].size() - 1)]
			if not (move == "pounce" and other["cover"]):
				d = other                     # a new player does not always pick the best dog
		var res := 0
		var t: int = int(R["timed"]) if rng.randf() < Rules.p(R["timed_p"], skill) else 0
		if move == "pounce":
			jump = false
			var land: float = Rules.p(R["land_street"] if f["first"] else R["land_fight"], skill)
			var n: int = _pounce_number(f, rng.randf() < Rules.p(R["timed_p"], skill)) + bonus + t
			f["low"] = int(f["th"]) == 0 and int(f["arena"]["cloth"]) < 0
			f["th"] = 0
			f["near"] = d
			if rng.randf() < land:
				res = _hit(f, d, "pounce", n)
				f["low"] = false
				if res > 0:
					_bounce(f, d, res)
			else:
				f["low"] = false
				f["out"]["misses"] += 1
				f["ambush"] = false       # he lands beside it and it turns round
				f["first"] = false
		elif move == "claw":
			paw = false
			f["th"] = 0
			f["near"] = d
			d["cover"] = false
			res = _hit(f, d, "claw", int(R["claw"]) + int(f["hit"]) + bonus + t)
		elif move == "bat":
			paw = false
			f["arena"]["loose"] -= 1
			var b: int = maxi(int(f["arena"]["loose_h"]), int(R["bat_min"])) if int(f["th"]) > 0 else int(R["bat_slide"])
			res = _hit(f, d, "bat", b + bonus + t)
		else:
			paw = false
			res = _yowl(f, d, int(R["yowl"]) + bonus)
		bonus = 0
		f["ambush"] = false
		if res > 0:
			f["out"]["again"] += 1
			_sweep(f)
			if f["dogs"].is_empty():
				break
			if not _try_tag(f, "tux"):
				jump = true
				paw = true
	# where he ends his go
	if f["catnip_turns"] > 0 and bonus == 0:
		f["catnip_turns"] -= 1
	f["dodge"] = false
	if f["dogs"].is_empty() or not jump:
		return
	var up: int = _climb(f)
	var reach := 0
	for d: Dictionary in f["dogs"]:
		if d["back"] <= 0:
			if d["kind"] == "hound":
				reach = maxi(reach, int(R["hound_reach"]))
			elif d["leader"]:
				reach = maxi(reach, int(R["ram_reach"]))
	if up > reach or (up > int(f["th"]) and _acting(f) >= 2) or (not R["street_downs"] and int(f["th"]) == 0 and up > 0):
		f["th"] = up
	else:
		f["dodge"] = true                 # he keeps his jump and springs away from the first bite


## A dog he flattens or puts on its back throws him up, and he can come down on the next one.
static func _bounce(f: Dictionary, from: Dictionary, res: int) -> void:
	var R: Dictionary = f["R"]
	var rng: RandomNumberGenerator = f["rng"]
	var skill: float = f["bot"]["skill"]
	if res == 1 and not R["bounce_on_back"]:
		return
	var thrown: int = int(R["thrown"][from["kind"]])
	if rng.randf() < Rules.p(R["timed_p"], skill):
		thrown += int(R["thrown_timed"])
	if not R["chain"]:
		var top0: int = f["arena"]["perch"]
		f["th"] = top0 if top0 <= thrown else 0
		return
	var best: Array = [0.0, null]
	var n: int = thrown + int(f["hit"]) + (int(R["catnip"]) if f["catnip_turns"] > 0 else 0)
	for d: Dictionary in f["dogs"]:
		if d["n"] <= 0 or is_same(d, from) or d["cover"]:
			continue
		var v: float = _value(f, d, _expect(f, d, "pounce", n), "pounce")
		if v > best[0]:
			best = [v, d]
	if best[1] != null and rng.randf() < Rules.p(R["chain_p"], skill):
		var d2: Dictionary = best[1]
		f["near"] = d2
		var r2: int = _hit(f, d2, "pounce", n)
		if r2 > 0:
			f["out"]["again"] += 1
			_bounce(f, d2, r2)
		else:
			f["th"] = 0
		return
	var top: int = f["arena"]["perch"]
	f["th"] = top if top <= thrown else 0


static func _yowl(f: Dictionary, d: Dictionary, base: int) -> int:
	var rng: RandomNumberGenerator = f["rng"]
	var res: int = _hit(f, d, "yowl", base)
	d["cover"] = false
	var all: bool = f["R"]["ambush_all"]
	for o: Dictionary in f["dogs"]:
		if not is_same(o, d) and o["n"] > 0 and rng.randf() < 0.5:      # [A] half of the others stand within 4 tiles
			o["cover"] = false
			res = maxi(res, _hit(f, o, "yowl", base))
	if not all:
		f["ambush"] = false
	if not f["more"].is_empty() and rng.randf() < 0.5:        # it is heard at 9 tiles
		f["dogs"].append(f["more"].pop_back())
	return res


## Handing the go on. Returns true if the Again was given away.
static func _try_tag(f: Dictionary, from: String) -> bool:
	var bot: Dictionary = f["bot"]
	if not bot["tag"] or f["side_over"]:
		return false
	var R: Dictionary = f["R"]
	var tags: Array = R["tag"]
	var bonus: int = tags[mini(int(f["tag_i"]), tags.size() - 1)]
	var own: float = 0.0
	if from == "tux":
		own = _pick_tux(f, true, true, 0)[0]
	elif from == "tom":
		own = _pick_tom(f, true, true, 0)[0]
	else:
		own = _pick_grey(f, true, true, 0)[0]
	var best: float = own
	var to: String = ""
	if from != "tux" and not f["handed"].has("tux"):
		var v: float = _pick_tux(f, true, true, bonus)[0]
		if v > best:
			best = v
			to = "tux"
	if from != "tom" and f["tom_hp"] > 0 and not f["handed"].has("tom"):
		var v2: float = _pick_tom(f, true, true, bonus)[0]
		if v2 > best:
			best = v2
			to = "tom"
	if from != "grey" and f["grey_hp"] > 0 and not f["handed"].has("grey"):
		var v3: float = _pick_grey(f, true, true, bonus)[0]
		if v3 > best:
			best = v3
			to = "grey"
	if to == "":
		return false
	f["handed"][to] = true
	f["tag_i"] += 1
	if to == "tux":
		_tux_go(f, bonus)
	elif to == "tom":
		_tom_go(f, bonus)
	else:
		_grey_go(f, bonus)
	return true


# ---------------------------------------------------------------- the big tomcat

static func _pick_tom(f: Dictionary, slam: bool, paw: bool, bonus: int) -> Array:
	var R: Dictionary = f["R"]
	var best: Array = [0.0, "", null]
	var growl := 0
	for d: Dictionary in f["dogs"]:
		if d["n"] <= 0:
			continue
		if slam:
			var e: Array = _expect(f, d, "pounce", int(R["tom_slam"]) + bonus)
			var v: float = _value(f, d, e, "pounce")
			if v > best[0]:
				best = [v, "slam", d]
		if not paw:
			continue
		var e2: Array = _expect(f, d, "claw", int(R["tom_claw"]) + bonus)
		var v2: float = _value(f, d, e2, "claw")
		if e2[0] == 0 and d["back"] <= 0 and d["shrug"] != "claw":
			v2 += 55.0 * float(f["arena"]["wall"])        # it slides 3 tiles, and a wall puts it on its back
		if v2 > best[0]:
			best = [v2, "claw", d]
		if f["arena"]["crate"] and not f["crate_used"]:
			var e3: Array = _expect(f, d, "bat", int(R["tom_crate"]) + bonus)
			var v3: float = _value(f, d, e3, "bat") + 2.0 * f["dogs"].size()
			if v3 > best[0]:
				best = [v3, "crate", d]
		if d["back"] <= 0 and not d["skip"] and int(d["n"]) <= int(R["growl_max"]):
			growl += 1
	if paw and growl > 0:
		var vg: float = 30.0 * growl
		if vg > best[0]:
			best = [vg, "growl", null]
	return best


static func _tom_go(f: Dictionary, bonus: int) -> void:
	f["who"] = "the tomcat"
	var R: Dictionary = f["R"]
	var rng: RandomNumberGenerator = f["rng"]
	var slam := true
	var paw := true
	var guard := 0
	while guard < 10 and not f["side_over"]:
		guard += 1
		_sweep(f)
		if f["dogs"].is_empty() or _offer_pile(f, false):
			break
		var act: Array = _pick_tom(f, slam, paw, bonus)
		var move: String = act[1]
		if move == "":
			break
		var res := 0
		if move == "growl":
			paw = false
			for d: Dictionary in f["dogs"]:
				if d["back"] <= 0 and int(d["n"]) <= int(R["growl_max"]):
					d["skip"] = true
					f["known"][String(d["key"]) + "|yowl"] = true
					if d["weak"] == "yowl" and R["growl_backs"] and not d.get("stands", false):  # it deals nothing and still counts as a Yowl
						d["back"] = 1
						res = 1
		else:
			var d: Dictionary = act[2]
			f["tom_near"] = d
			if move == "slam":
				slam = false
				res = _hit(f, d, "pounce", int(R["tom_slam"]) + bonus)
				if res == 1:
					d["back"] += 1                          # a dog he puts on its back stays down a turn longer
			elif move == "claw":
				paw = false
				d["cover"] = false
				res = _hit(f, d, "claw", int(R["tom_claw"]) + bonus)
				if res == 0 and d["back"] <= 0 and d["shrug"] != "claw" and not d.get("stands", false) and rng.randf() < float(f["arena"]["wall"]):
					d["back"] = 2 if d["trait"] == "old" else 1
					res = 1
					for o: Dictionary in f["dogs"]:
						if not is_same(o, d) and o["n"] > 0 and o["back"] <= 0 and rng.randf() < 0.3:
							o["back"] = 1
							break
			else:
				paw = false
				f["crate_used"] = true
				res = _hit(f, d, "bat", int(R["tom_crate"]) + bonus)
				for o: Dictionary in f["dogs"]:
					if not is_same(o, d) and o["n"] > 0 and rng.randf() < 0.4:     # [A] the others in the line of 5 tiles
						res = maxi(res, _hit(f, o, "bat", int(R["tom_crate"])))
		bonus = 0
		f["ambush"] = false
		if res > 0:
			f["out"]["again"] += 1
			_sweep(f)
			if f["dogs"].is_empty():
				break
			if not _try_tag(f, "tom"):
				slam = true
				paw = true


# ---------------------------------------------------------------- the grey cat

static func _pick_grey(f: Dictionary, jump: bool, paw: bool, bonus: int) -> Array:
	var R: Dictionary = f["R"]
	var best: Array = [0.0, "", null]
	var gh: int = f["grey_h"]
	for d: Dictionary in f["dogs"]:
		if d["n"] <= 0:
			continue
		if jump and not d["cover"]:
			var e: Array = _expect(f, d, "pounce", gh + int(R["grey_jump"]) + bonus)
			var v: float = _value(f, d, e, "pounce")
			if v > best[0]:
				best = [v, "pounce", d]
		if not paw:
			continue
		if gh <= 2:
			var e2: Array = _expect(f, d, "claw", int(R["grey_claw"]) + bonus)
			var v2: float = _value(f, d, e2, "claw")
			if v2 > best[0]:
				best = [v2, "claw", d]
		if int(f["arena"]["loose"]) > 0 and gh > 0 and not d["cover"]:
			var e3: Array = _expect(f, d, "bat", maxi(int(f["arena"]["loose_h"]), int(R["bat_min"])) + bonus)
			var v3: float = _value(f, d, e3, "bat")
			if v3 > best[0]:
				best = [v3, "bat", d]
		if d["back"] <= 0 and d["bell"] <= 0 and not d["eat"] and not d["skip"]:
			var known: bool = f["known"].has(String(d["key"]) + "|yowl")
			if not (known and d["shrug"] == "yowl"):
				var vb: float = 20.0 + float(d["n"])           # the bell leads one dog away for two moves
				if known and d["weak"] == "yowl":
					vb += 60.0
				if vb > best[0]:
					best = [vb, "bell", d]
	return best


static func _grey_go(f: Dictionary, bonus: int) -> void:
	f["who"] = "the grey cat"
	var R: Dictionary = f["R"]
	var rng: RandomNumberGenerator = f["rng"]
	var skill: float = f["bot"]["skill"]
	var jump := true
	var paw := true
	var guard := 0
	while guard < 10 and not f["side_over"]:
		guard += 1
		_sweep(f)
		if f["dogs"].is_empty() or _offer_pile(f, false):
			break
		var act: Array = _pick_grey(f, jump, paw, bonus)
		var move: String = act[1]
		if move == "":
			break
		var d: Dictionary = act[2]
		var res := 0
		if move == "pounce":
			jump = false
			if rng.randf() < Rules.p(R["land_fight"], skill):
				res = _hit(f, d, "pounce", int(f["grey_h"]) + int(R["grey_jump"]) + bonus)
		elif move == "claw":
			paw = false
			d["cover"] = false
			res = _hit(f, d, "claw", int(R["grey_claw"]) + bonus)
		elif move == "bat":
			paw = false
			f["arena"]["loose"] -= 1
			res = _hit(f, d, "bat", maxi(int(f["arena"]["loose_h"]), int(R["bat_min"])) + bonus)
		else:
			paw = false
			f["known"][String(d["key"]) + "|yowl"] = true
			d["cover"] = false
			if d["shrug"] != "yowl":
				d["bell"] = int(R["bell_moves"])
				if d["weak"] == "yowl" and not d.get("stands", false):
					d["back"] = 1
					res = 1
		bonus = 0
		f["ambush"] = false
		if res > 0:
			f["out"]["again"] += 1
			_sweep(f)
			if f["dogs"].is_empty():
				break
			if not _try_tag(f, "grey"):
				jump = true
				paw = true


# ---------------------------------------------------------------- the dogs' side

## Every dog makes the move it showed. Returns true if any dog could reach a cat.
static func _dogs_side(f: Dictionary) -> bool:
	var R: Dictionary = f["R"]
	var rng: RandomNumberGenerator = f["rng"]
	var out: Dictionary = f["out"]
	var skill: float = f["bot"]["skill"]
	var reached := false
	var bitten := {}
	var tom_took := false
	var dogs: Array = f["dogs"].duplicate()
	for d: Dictionary in dogs:
		if d["n"] <= 0:
			continue
		if d["back"] > 0:
			d["back"] -= 1
			if d["back"] > 0:
				continue
			var acts: bool = (not R["up_is_turn"]) or (d["leader"] and R["leader_up_acts"])
			if not acts:
				continue
		if d["eat"]:
			d["eat"] = false
			continue
		if d["skip"]:
			d["skip"] = false
			continue
		if d["bell"] > 0:
			d["bell"] -= 1
			continue
		var k: String = d["kind"]
		var th: int = f["th"]
		var tux := 0                                   # 0 out of reach, 1 a bite, 2 a ram
		if th == 0:
			tux = 1
		elif k == "hound" and th <= int(R["hound_reach"]):
			tux = 1
		elif k == "leader" and th <= int(R["ram_reach"]):
			tux = 2
		if k == "bulldog" and not is_same(f["near"], d):
			tux = 0                                    # it guards: it bites what ends its turn beside it
		var tom: bool = f["tom_hp"] > 0 and (k != "bulldog" or is_same(f["tom_near"], d))
		var gh: int = f["grey_h"]
		var grey := 0
		if f["grey_hp"] > 0 and k != "bulldog":
			if gh == 0 or (k == "hound" and gh <= int(R["hound_reach"])):
				grey = 1
			elif k == "leader" and gh <= int(R["ram_reach"]):
				grey = 2
		var who: String = ""
		if tux > 0 and (not tom or rng.randf() < 0.6):
			who = "tux"
		elif tom:
			who = "tom"
		elif grey > 0:
			who = "grey"
		if who == "":
			if k == "terrier" and not d.has("yapped") and not f["more"].is_empty():
				d["yapped"] = true                     # it can reach nobody, so it yaps one more dog in
				f["dogs"].append(f["more"].pop_back())
			continue
		reached = true
		if k == "hound" and rng.randf() < float(R["wall_crash"]) * float(f["arena"]["wall"]):
			d["back"] = 1                              # its charge ends in a wall
		var bite: bool = rng.randf() < float(R["bite"][k]) * (1.0 - float(R["bite_skill"]) * skill)
		if who == "tux":
			if tux == 2:
				f["th"] = 0                            # rammed off a low top: no heart, no jump next turn
				f["no_jump"] = true
				continue
			if not bite:
				continue
			if f["dodge"] and R["dodge"]:
				f["dodge"] = false
				if R["dodge_costs_jump"]:
					f["no_jump"] = true
				continue
			if R["tom_guard"] and f["tom_hp"] > 0 and not tom_took and not bitten.has("tom"):
				tom_took = true                        # he takes the first bite aimed at a cat beside him
				bitten["tom"] = true
				_tom_bitten(f)
				continue
			if not bitten.has("tux"):
				bitten["tux"] = true
				out["hearts"] -= 1
				out["bites"] += 1
		elif who == "tom":
			if bite and not bitten.has("tom"):
				bitten["tom"] = true
				_tom_bitten(f)
		else:
			if grey == 2:
				f["grey_h"] = 0
			elif bite and not bitten.has("grey"):
				bitten["grey"] = true
				f["grey_hp"] -= 1
				if f["grey_hp"] <= 0:
					out["grey_out"] = true         # she leaves at her first bite
	return reached


static func _tom_bitten(f: Dictionary) -> void:
	f["tom_hp"] -= 1
	if f["tom_hp"] <= 0:
		f["out"]["tom_out"] = true                     # he leaves at his second bite
