extends RefCounted
## One month, played by one bot on one seed: the opening death and the scar, three days with their
## steps of light, the fish, the way home and the dusk, then the last day and the ending.
## The same seed, the same bot and the same salt always give the same month.

const Rules := preload("res://balance/rules.gd")
const Deal := preload("res://balance/deal.gd")
const Fight := preload("res://balance/fight.gd")

const CAT_NAME := {"O": "the old cat", "T": "the big tomcat", "G": "the grey cat", "K": "the kitten", "-": "nobody"}
const DAY_NAME := ["Thirty days left", "Twenty days left", "Ten days left", "The last day"]


static func play(seed_value: int, bot: Dictionary, R: Dictionary, salt: int = 0, story: Variant = null) -> Dictionary:
	var M: Dictionary = Deal.deal(seed_value, R)
	var rng := RandomNumberGenerator.new()
	rng.seed = Rules.sub(seed_value, 99, 7 + salt)          # the play's own stream, apart from the deal
	var S := {"scar": "", "row": [], "nights": {"O": 0, "T": 0, "G": 0, "K": 0}, "slept": [], "learned": {},
		"known": {}, "K": [{}, {}, {}, {}], "tap": false, "mark_known": false, "grey_gone": false,
		"deaths": 0, "blanks": 0, "fear": 0, "mornings": 0, "minutes": float(R["min_opening"]),
		"time": {"roofs": 0.0, "ground": 0.0, "dogs": 0.0}, "first_death_min": -1.0, "first_death_day": -1,
		"day_deaths": [0, 0, 0, 0], "day_tries": [0, 0, 0, 0], "gentle": [-1, -1, -1], "steps_lost": 0,
		"fights": 0, "fights_won": 0, "bites": 0, "leader_bites": [-1, -1, -1], "fish_by": ["", "", ""],
		"finds_taken": 0, "owed": -1, "after_won": 0, "after_met": 0, "death_at": {}, "phase": "", "log": story, "ending": "", "with": "", "out": false}
	if bot["knows_kinds"]:
		for k: String in Deal.ALL_KINDS:
			for mv: String in Deal.MOVES:
				S["known"][k + "|" + mv] = true
	# the opening: the last day with nothing, a death nobody can avoid, and the scar it leaves
	var way: String = bot["way"]
	if way == "road" or way == "wall" or way == "shutter":
		S["scar"] = Deal.MARK_OF[way]
	elif way == "auto":
		S["scar"] = "hit"
	else:
		S["scar"] = ["hit", "hit", "leap", "push"][rng.randi_range(0, 3)]   # [A] a first-timer mostly runs at the road
	_say(S, "Seed %d. The mark of the month is the %s (nobody knows yet). The last leader is weak to %s." % [seed_value, M["mark"], M["last"]["weak"]])
	_say(S, "The opening: Tux dies on the last day and wakes a month back with a scar: +1 %s." % S["scar"])
	for d in 3:
		var tries := 0
		while true:
			tries += 1
			S["mornings"] += 1
			S["day_tries"][d] += 1
			var res: Dictionary = _play_day(M, d, S, bot, R, rng, tries)
			if res["ok"]:
				break
			_death(S, d, int(res["new"]), String(res["why"]))
			if tries >= int(R["day_max_tries"]):
				S["ending"] = "gave up"
				_say(S, "After %d mornings the player puts the pad down. The month is not finished." % tries)
				return _result(S, M, R)
		S["fear"] = 0
	_play_last(M, S, bot, R, rng)
	return _result(S, M, R)


static func _say(S: Dictionary, text: String) -> void:
	if S["log"] != null:
		S["log"].append(text)


static func _death(S: Dictionary, d: int, new_facts: int, why: String) -> void:
	S["deaths"] += 1
	var at: String = "%d %s" % [d + 1, S["phase"]]
	S["death_at"][at] = int(S["death_at"].get(at, 0)) + 1
	S["day_deaths"][d] += 1
	if S["phase"] == "the leader":                    # the road is left out: nothing can be gained on the last day
		S["owed"] = d
		if d < 3:
			S["K"][d]["lead_died"] = true
	if S["first_death_min"] < 0.0:
		S["first_death_min"] = S["minutes"]
		S["first_death_day"] = d
	if new_facts <= 0:
		S["blanks"] += 1
		S["fear"] = mini(2, int(S["fear"]) + 1)
		_say(S, "   Tux dies (%s). The receipt is blank: he wakes afraid, with %d heart(s) grey." % [why, S["fear"]])
	else:
		S["fear"] = 0
		_say(S, "   Tux dies (%s). The receipt: %d new thing(s) written on the town. The morning starts again." % [why, new_facts])


static func _result(S: Dictionary, M: Dictionary, R: Dictionary) -> Dictionary:
	var two: String = ""
	for c: String in ["T", "G", "K"]:
		if int(S["nights"][c]) >= 2:
			two = c
	var score := 0.0
	var e: String = S["ending"]
	if e == "road" or e == "wall" or e == "shutter":
		S["out"] = true
		if two != "" and not (e == "wall" and two == "T") and not (e == "shutter" and two == "G"):
			S["with"] = two
		score = 1.0 + (0.15 if S["with"] != "" else 0.0)
	elif e == "kitten":
		S["with"] = two
		score = 0.4 + (0.1 if two != "" else 0.0)
	var ids: Array = []
	for f: Dictionary in S["row"]:
		ids.append(f["id"])
	return {"ending": e, "out": S["out"], "with": S["with"], "score": score, "deaths": S["deaths"], "blanks": S["blanks"],
		"mornings": S["mornings"], "minutes": S["minutes"], "slept": S["slept"], "nights": S["nights"], "row": ids,
		"scar": S["scar"], "learned": S["learned"].keys(), "day_deaths": S["day_deaths"], "day_tries": S["day_tries"],
		"first_death_min": S["first_death_min"], "first_death_day": S["first_death_day"], "gentle": S["gentle"],
		"steps_lost": S["steps_lost"], "fights": S["fights"], "fights_won": S["fights_won"], "bites": S["bites"],
		"death_at": S["death_at"], "leader_bites": S["leader_bites"], "fish_by": S["fish_by"], "finds_taken": S["finds_taken"], "two": two,
		"mark": M["mark"], "after_won": S["after_won"], "after_met": S["after_met"], "mark_known": S["mark_known"], "nums": S.get("nums", {}), "last_tries": S["day_tries"][3], "last_deaths": S["day_deaths"][3]}


# ---------------------------------------------------------------- one fight, with the day around it

static func _nums(C: Dictionary, beside: bool) -> Dictionary:
	var S: Dictionary = C["S"]
	return Deal.numbers(S["scar"], S["row"], C["wet"], beside, C["R"])


static func _fight(C: Dictionary, dogs: Array, arena: Dictionary, start: String, open_h: int, more: Array = []) -> Dictionary:
	var S: Dictionary = C["S"]
	var R: Dictionary = C["R"]
	var tom: bool = C["tom"] and not C["tom_out"]
	var grey: bool = C["grey"] and not C["grey_out"]
	var n: Dictionary = _nums(C, tom or grey)
	var f := {"dogs": dogs, "more": more, "hearts": C["hearts"], "hit": n["hit"], "leap": n["leap"], "push": n["push"],
		"catnip": C["catnip"], "bait": C["small_fish"] > 0 and C["bot"]["items"], "tom": tom, "grey": grey,
		"kit2": int(S["nights"]["K"]) >= 2, "learned": S["learned"], "arena": arena.duplicate(), "start": start,
		"open_h": open_h, "known": S["known"], "bot": C["bot"], "R": R, "rng": C["rng"]}
	var out: Dictionary = Fight.run(f)
	C["hearts"] = out["hearts"]
	S["fights"] += 1
	S["bites"] += int(out["bites"])
	S["minutes"] += float(R["min_round"]) * int(out["rounds"])
	S["time"]["dogs"] += float(R["min_round"]) * int(out["rounds"]) + 0.5
	C["met"] = true
	if out["catnip_used"]:
		C["catnip"] = false
	if out["bait_used"]:
		C["small_fish"] = 0
	if out["tom_out"]:
		C["tom_out"] = true
	if out["grey_out"]:
		C["grey_out"] = true
	for k: String in out["lessons"]:
		if not C["lessons"].has(k):
			C["lessons"].append(k)
	if out["loud"] and C["steps"] > 0:
		C["steps"] -= 1                       # a fight that reaches its third round spends a step of light
		S["steps_lost"] += 1
	if out["dead"]:
		C["dead"] = true
		C["why"] = "bitten in a fight of %d round(s)" % out["rounds"]
		return out
	if out["won"]:
		S["fights_won"] += 1
		C["small_fish"] = 1                   # a flattened dog drops a small fish
	if C["hearts"] < C["max_hearts"] and C["milk"] > 0 and C["bot"]["items"]:
		C["milk"] -= 1
		C["hearts"] += 1
	return out


static func _start(C: Dictionary, known_key: String, factor: float = 1.0) -> String:
	var R: Dictionary = C["R"]
	var extra: float = float(R["know_bonus"]) if C["K"].has(known_key) else 0.0
	var p: float = Rules.p(R["ambush_p"], C["bot"]["skill"], extra) * factor
	return "ambush" if C["rng"].randf() < p else "faceoff"


static func _unseen(C: Dictionary, known_key: String, extra: float = 0.0) -> bool:
	var R: Dictionary = C["R"]
	var e: float = extra + (float(R["know_bonus"]) if C["K"].has(known_key) else 0.0)
	if C["bot"]["travel"] == "sneak":
		e += 0.1
	return C["rng"].randf() < Rules.p(R["unseen_p"], C["bot"]["skill"], e)


static func _street_dog(C: Dictionary, sd: Dictionary) -> Dictionary:
	var dg: Dictionary = Deal.dog(sd["kind"], C["R"], false, C["d"])
	dg["cover"] = sd["cover"]
	return dg


static func _standing(C: Dictionary) -> Array:
	var a: Array = []
	for sd: Dictionary in C["street"]:
		if not sd["flat"]:
			a.append(sd)
	return a


## A fight with one dog of the street. Marks it flat if it is won.
static func _meet(C: Dictionary, sd: Dictionary, start: String, open_h: int) -> Dictionary:
	var out: Dictionary = _fight(C, [_street_dog(C, sd)], sd["arena"], start, open_h)
	if out["won"]:
		sd["flat"] = true
	return out


# ---------------------------------------------------------------- one day

static func _play_day(M: Dictionary, d: int, S: Dictionary, bot: Dictionary, R: Dictionary, rng: RandomNumberGenerator, tries: int) -> Dictionary:
	var day: Dictionary = M["days"][d]
	var K: Dictionary = S["K"][d]
	var max_hearts: int = int(R["hearts"]) + (int(R["gift_heart"]) if int(S["nights"]["T"]) >= 2 else 0)
	var C := {"M": M, "d": d, "S": S, "bot": bot, "R": R, "rng": rng, "K": K, "day": day, "tries": tries,
		"max_hearts": max_hearts, "hearts": maxi(1, max_hearts - int(S["fear"])), "steps": int(R["steps"]),
		"tom": int(S["nights"]["T"]) >= 1, "grey": int(S["nights"]["G"]) >= 1 and not S["grey_gone"],
		"tom_out": false, "grey_out": false, "lessons": [], "small_fish": 0, "catnip": false, "milk": int(R["milk"]),
		"dead": false, "why": "", "met": false, "met_pack": false, "met_haz": false, "wet": day["wet"],
		"street": [], "grey_seat_gone": false, "known0": S["known"].size(), "row0": S["row"].duplicate()}
	for sd: Dictionary in day["street"]:
		var c: Dictionary = sd.duplicate()
		c["flat"] = false
		C["street"].append(c)
	var lead: Dictionary = day["leader"]
	var lkey: String = "L%d" % d
	if S["tap"]:
		for mv: String in Deal.MOVES:
			S["known"][lkey + "|" + mv] = true         # the tap shows a leader's marks without a death
	if tries == 1:
		_say(S, "")
		_say(S, "%s. The leader on %s is a %d, weak to %s%s, %s. %s" % [DAY_NAME[d], day["post"]["name"],
			int(lead["n"]) * int(R["dog_scale"]), lead["weak"], (", shrugs " + String(lead["shrug"])) if lead["shrug"] != "" else "",
			lead["trait"], "It is a wet day." if day["wet"] else ""])
		var fl: Array = []
		for f: Dictionary in day["finds"]:
			fl.append("%s (%s%s, reached by a %s)" % [f["id"], f["mark"], (", only " + String(f["cond"])) if f["cond"] != "" else "", f["spot"]])
		_say(S, "   Dealt: finds %s. Dogs in the street: %s. The pack: %s." % [", ".join(fl), _kinds(day["street"]), ", ".join(day["pack"])])
	S["minutes"] += float(R["min_day"])

	# a bot that learns by dying spends the first morning of each day reading it
	S["phase"] = "on purpose"
	if bot["scout"] and tries == 1:
		S["minutes"] += 3.0
		return {"ok": false, "new": 0, "why": "on purpose"}      # story: a death you choose teaches nothing

	S["phase"] = "the gentle start"
	if d == 0:
		_gentle(C)
		if C["dead"]:
			return _lost(C)
	S["phase"] = "the way in"
	_way_in(C)
	if C["dead"]:
		return _lost(C)
	S["phase"] = "a step of light"
	for act: Dictionary in _plan_steps(C):
		if C["steps"] <= 0:
			break
		_do_step(C, act)
		if C["dead"]:
			return _lost(C)
	S["phase"] = "the leader"
	_take_fish(C)
	if int(S["owed"]) == d:
		S["owed"] = -1
		S["after_met"] += 1
		S["after_won"] += 0 if C["dead"] else 1
	if C["dead"]:
		return _lost(C)
	var place: String = _choose_place(C)
	S["phase"] = "the way home to " + place
	var night_ok: bool = _go_home(C, place)
	if C["dead"]:
		return _lost(C)
	# dusk
	S["minutes"] += float(R["min_home"])
	var cat: String = place if night_ok else "-"
	if cat == "T" and C["tom_out"] and not R["hurt_cat_keeps_night"]:
		cat = "-"
	if cat == "G" and (C["grey_out"] and not R["hurt_cat_keeps_night"]):
		cat = "-"
	S["slept"].append(cat)
	if cat != "-":
		S["nights"][cat] += 1
	if cat == "O":
		S["tap"] = true
	for k: String in C["lessons"]:
		S["learned"][k] = true
	if d == 2 and not (int(S["nights"]["G"]) >= 2 or cat == "G"):
		S["grey_gone"] = true
	var n: Dictionary = _nums(C, false)
	_say(S, "   Dusk: Tux lies down beside %s. %s Hit %d, Leap %d, Push %d. The kitten knows: %s." % [CAT_NAME[cat], _night_gives(S, cat),
		n["hit"], n["leap"], n["push"], ", ".join(S["learned"].keys()) if not S["learned"].is_empty() else "nothing"])
	return {"ok": true, "new": 0, "why": ""}


static func _kinds(street: Array) -> String:
	var a: Array = []
	for sd: Dictionary in street:
		a.append(sd["kind"])
	return ", ".join(a)


static func _night_gives(S: Dictionary, cat: String) -> String:
	if cat == "-":
		return "The place was empty, so the night counts for nobody."
	var n: int = S["nights"][cat]
	match cat:
		"O": return "He gives the tap: marks and weights show without a death. He will be gone in the morning."
		"T": return "He walks with Tux from now on." if n == 1 else ("His gift: a fourth heart." if n == 2 else "A third night gives nothing more.")
		"G": return "She walks with Tux from now on." if n == 1 else ("She will stay in town to the end." if n == 2 else "A third night gives nothing more.")
		"K": return "It adds a bottle cap to its row. Nothing else changes." if n == 1 else "It goes first now: a dog left for it is finished at once."
	return ""


static func _lost(C: Dictionary) -> Dictionary:
	var S: Dictionary = C["S"]
	var K: Dictionary = C["K"]
	var new_facts: int = S["known"].size() - int(C["known0"])
	if C["met"] and not K.has("rounds"):
		K["rounds"] = true
		new_facts += 1
	if C["met_pack"] and not K.has("pack"):
		K["pack"] = true
		new_facts += 1
	if C["met_haz"] and not K.has("hazards"):
		K["hazards"] = true
		new_facts += 1
	S["row"] = C["row0"]                               # the morning starts again whole: today's finds are back where they lay
	return {"ok": false, "new": new_facts, "why": C["why"]}


## The first five minutes of the first day, always dealt gently (regression note, rule 16).
static func _gentle(C: Dictionary) -> void:
	var S: Dictionary = C["S"]
	var R: Dictionary = C["R"]
	var a := {"perch": 2, "loose": 0, "loose_h": 2, "cloth": -1, "wall": 0.8, "crate": false}
	S["minutes"] += float(R["min_gentle"]) if C["tries"] == 1 else 1.0
	var first: bool = int(S["gentle"][0]) < 0
	var o1: Dictionary = _fight(C, [Deal.dog("terrier", R, true)], a, "ambush", 2)
	if first:
		S["gentle"][0] = 1 if (o1["won"] and int(o1["hits"]) == 1 and int(o1["misses"]) == 0) else 0
	if C["dead"]:
		return
	var o2: Dictionary = _fight(C, [Deal.dog("terrier", R, true)], a, "faceoff", 0)
	if first:
		S["gentle"][1] = 1 if o2["won"] else 0
	if C["dead"]:
		return
	var a3: Dictionary = a.duplicate()
	a3["loose"] = 1
	S["known"]["hound|bat"] = true                      # its weak point is in plain sight
	var o3: Dictionary = _fight(C, [Deal.dog("hound", R, true)], a3, "faceoff", 2)
	if first:
		S["gentle"][2] = 1 if o3["won"] else 0
		_say(S, "   The gentle start: the first terrier %s, the fight from the ground is %s, the hound is %s." % [
			"is flattened by one jump" if S["gentle"][0] == 1 else "takes more than one jump",
			"won" if o2["won"] else "not won", "beaten" if o3["won"] else "not beaten"])


## Crossing the town to the leader.
static func _way_in(C: Dictionary) -> void:
	var S: Dictionary = C["S"]
	var R: Dictionary = C["R"]
	var bot: Dictionary = C["bot"]
	var rng: RandomNumberGenerator = C["rng"]
	var skill: float = bot["skill"]
	var travel: String = bot["travel"]
	var did: Array = []
	if travel == "roof":
		S["time"]["roofs"] += 2.5
		C["catnip"] = rng.randf() < 0.9                 # it lies on a roof
		var knocks := 0
		for h in int(C["day"]["hazards"]):
			var p: float = (1.0 - skill) * 0.5 * (0.4 if C["K"].has("hazards") else 1.0)
			C["met_haz"] = true
			if rng.randf() < p:
				knocks += 1
				var st: Array = _standing(C)
				if not st.is_empty() and rng.randf() < 0.5:
					_meet(C, st[0], "faceoff", 0)        # knocked off a roof among the dogs
					if C["dead"]:
						return
		did.append("over the roofs, knocked down %d time(s)" % knocks)
	else:
		S["time"]["ground"] += 1.0 if travel == "fight" else 2.5
		C["catnip"] = rng.randf() < (0.5 if travel == "fight" else 0.25)
		var near: int = R["near_leader"][C["d"]]
		var count: int = C["street"].size() - (near if travel != "fight" else 0)   # the dogs by the leader are met there
		var stomped := 0
		var fought := 0
		var passed := 0
		for i in maxi(0, count):
			var sd: Dictionary = C["street"][i]
			if travel == "fight":
				var out: Dictionary = _meet(C, sd, _start(C, "rounds"), 6)   # a drop from the roofs: 6 and a jump
				if out["won"] and int(out["rounds"]) <= 1:
					stomped += 1
				else:
					fought += 1
			elif travel == "sneak":
				if _unseen(C, "rounds"):
					passed += 1
				elif rng.randf() < 0.3 + 0.5 * skill:
					passed += 1                          # seen, and away before the bite
					C["met"] = true
				else:
					_meet(C, sd, "caught", 0)
					fought += 1
			else:                                       # the first-time player
				if rng.randf() < 0.6:
					_meet(C, sd, "ambush" if rng.randf() < 0.3 else "faceoff", 2)
					fought += 1
				elif rng.randf() < 0.6:
					_meet(C, sd, "caught", 0)
					fought += 1
				else:
					passed += 1
			if C["dead"]:
				return
		did.append("%d dog(s) beaten within one turn, %d fought longer, %d passed" % [stomped, fought, passed])
	_say(S, "   The way in: %s. Hearts %d." % [did[0], C["hearts"]])


# ---------------------------------------------------------------- the steps of light

static func _target_mark(C: Dictionary) -> String:
	var bot: Dictionary = C["bot"]
	var way: String = bot["way"]
	if Deal.MARK_OF.has(way):
		var own: String = Deal.MARK_OF[way]
		if not C["S"]["mark_known"] or C["M"]["mark"] != way:
			return own
		return _other_mark(C, own)
	if way != "auto":
		return ""
	var best: String = "hit"
	var bestc := -1
	for mk: String in ["hit", "leap", "push"]:
		var c := 0
		for f: Dictionary in C["S"]["row"]:
			if f["mark"] == mk:
				c += 1
		for f: Dictionary in C["day"]["finds"]:
			if f["mark"] == mk:
				c += 1
		if C["S"]["scar"] == mk:
			c += 1
		if c > bestc:
			bestc = c
			best = mk
	return best


## [A] With the print read and its own way marked, it moves to the other mark it holds most of,
## and stays if it already holds two finds of its own.
static func _other_mark(C: Dictionary, own: String) -> String:
	var held := {"hit": 0, "leap": 0, "push": 0}
	for f: Dictionary in C["S"]["row"]:
		held[f["mark"]] += 1
	if held[own] >= 2:
		return own
	var best := ""
	var top := -1.0
	for mk: String in ["push", "leap", "hit"]:
		var v: float = float(held[mk]) + (0.5 if C["S"]["scar"] == mk else 0.0)
		if mk != own and v > top:
			top = v
			best = mk
	return best


static func _plan_steps(C: Dictionary) -> Array:
	var S: Dictionary = C["S"]
	var bot: Dictionary = C["bot"]
	var d: int = C["d"]
	var target: String = _target_mark(C)
	var cands: Array = []
	var held := 0
	for f: Dictionary in S["row"]:
		if f["mark"] == target:
			held += 1
	for i in 3:
		var f: Dictionary = C["day"]["finds"][i]
		var w := 0.0
		if bot["way"] == "none":
			w = 2.0 if S["row"].size() < 3 else 0.0     # takes what it sees until the row is full
		elif f["mark"] == target:
			w = 3.0
			if f["cond"] != "":
				if S["tap"]:
					w = 3.0 if Deal.find_counts(f, C["M"]["wet"][3], int(S["nights"]["T"]) + int(S["nights"]["G"]) > 0) else 0.0
				else:
					w = 1.2                              # it wears a sign; whether it counts is not known yet
		elif S["row"].size() < 3 and held < 2:
			w = 0.6
		if f["spot"] == "cross" and Rules.p(C["R"]["jump_p"], bot["skill"]) < 0.6 and bot["way"] == "none":
			w = 0.0
		if C["tries"] >= 3 and f["spot"] != "climb" and w < 3.0:
			w = 0.0                                      # after two deaths it stops reaching for extras
		if w > 0.0:
			cands.append([w, {"t": "find", "i": i}])
	var tonight: String = _choose_place(C)
	if bot["lend"] and (tonight == "T" or tonight == "G"):
		var walking: bool = C["tom"] if tonight == "T" else C["grey"]
		if not walking:
			cands.append([1.5, {"t": "act", "cat": tonight}])
	var stops: Array = [0.0, 0.0, 0.0]
	if d == 0:
		if bot["planner"] and not S["mark_known"]:
			stops[2] = 2.5
		if bot["travel"] == "fight" and bot["planner"] and not C["K"].has("rounds"):
			stops[1] = 2.0
		if bot["taste"] == "first":
			stops = [2.5, 1.5, 1.5]                      # the old cat says "keep up", so it keeps up
	cands.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var plan: Array = []
	if d == 0:
		# the old cat walks one stop for each step, in order: stop k can only be seen as step k
		var others: Array = cands.duplicate()
		for k in 3:
			var take_stop: bool = stops[k] > 0.0 and (others.is_empty() or stops[k] >= float(others[0][0]))
			if not take_stop and others.is_empty() and _stops_after(stops, k) > 0:
				take_stop = true                         # a later stop is wanted: walk this one to get there
			if take_stop:
				plan.append({"t": "stop", "k": k})
			elif not others.is_empty():
				plan.append(others.pop_front()[1])
	else:
		for c: Array in cands.slice(0, 3):
			plan.append(c[1])
	return plan


static func _stops_after(stops: Array, k: int) -> int:
	var c := 0
	for j in range(k + 1, 3):
		if stops[j] > 0.0:
			c += 1
	return c


static func _get_small_fish(C: Dictionary) -> void:
	if C["small_fish"] > 0:
		return
	var rng: RandomNumberGenerator = C["rng"]
	if C["day"]["trap"] and not C["K"].has("trap") and rng.randf() < 0.5:
		C["K"]["trap"] = true                           # the easy-looking fish was a trap
		var kinds: Array = Deal.KINDS_BY_DAY[C["d"]]
		_fight(C, [Deal.dog(kinds[kinds.size() - 1], C["R"], false, C["d"])], C["day"]["home_arena"], "caught", 0)
		if C["dead"]:
			return
	C["small_fish"] = 1


static func _noise_fight(C: Dictionary, start: String) -> void:
	var st: Array = _standing(C)
	if not st.is_empty():
		_meet(C, st[st.size() - 1], start, 0)
	else:
		var kinds: Array = Deal.KINDS_BY_DAY[C["d"]]
		_fight(C, [Deal.dog(kinds[0], C["R"], false, C["d"])], C["day"]["home_arena"], start, 0)


static func _do_step(C: Dictionary, act: Dictionary) -> void:
	var S: Dictionary = C["S"]
	var R: Dictionary = C["R"]
	var bot: Dictionary = C["bot"]
	var rng: RandomNumberGenerator = C["rng"]
	var skill: float = bot["skill"]
	S["minutes"] += float(R["min_step"])
	if act["t"] == "stop":
		var k: int = act["k"]
		if int(R["steps"]) - int(C["steps"]) != k:
			return                                   # a loud fight spent a step: the old cat walked this stop alone
		C["steps"] -= 1
		if rng.randf() > (0.95 if bot["planner"] else 0.7):
			_say(S, "   Step: Tux breaks into a run and loses the old cat's stop. The step is spent.")
			return
		if k == 0:
			S["gates_known"] = true
			_say(S, "   Step: the old cat's first stop. Every gate wears its weight now.")
		elif k == 1:
			C["K"]["rounds"] = true
			C["K"]["pack"] = true
			for mv: String in Deal.MOVES:
				S["known"]["L0|" + mv] = true
			if not C["lessons"].has("terrier"):
				C["lessons"].append("terrier")           # he leaves a terrier on its back for the kitten
			_say(S, "   Step: the old cat's second stop. Today's pack and its leader are drawn true, and he leaves a terrier for the kitten.")
		else:
			S["mark_known"] = true
			_say(S, "   Step: the old cat's third stop. The print lights the %s: that is the month's mark." % C["M"]["mark"])
		return
	if act["t"] == "act":
		if act["cat"] == "T":
			_get_small_fish(C)
			if C["dead"]:
				return
			if bot["travel"] != "roof" and not _unseen(C, "rounds", 0.1):
				_noise_fight(C, "faceoff")
				if C["dead"]:
					return
			C["small_fish"] = 0
			C["steps"] -= 1
			C["tom"] = true
			_say(S, "   Step: Tux puts a small fish down in front of the big tomcat. He is lent until the night.")
		else:
			if C["grey_seat_gone"]:
				return
			C["steps"] -= 1
			C["grey"] = true
			_say(S, "   Step: Tux sits with his back to the grey cat until she comes. She is lent until the night.")
		return
	# a find
	var f: Dictionary = C["day"]["finds"][act["i"]]
	var spot: String = f["spot"]
	var roof: bool = bot["travel"] == "roof"
	var got := true
	match spot:
		"climb", "time":
			got = rng.randf() < Rules.p(R["jump_p"], skill, 0.15 if roof else 0.0) + 0.2
			if not got and spot == "time":
				C["met_haz"] = true
				if rng.randf() < 0.5:
					_noise_fight(C, "faceoff")           # the tiles gave way over the dogs
		"cross":
			got = rng.randf() < Rules.p(R["jump_p"], skill, 0.15 if roof else 0.0)
			if not got and rng.randf() < 0.5:
				C["dead"] = true
				C["why"] = "fell into the sea reaching for a find"
		"sneak", "dash":
			if not _unseen(C, "rounds", -0.1 if spot == "dash" else 0.0):
				_noise_fight(C, "caught")
		"fight":
			var kinds: Array = Deal.KINDS_BY_DAY[C["d"]]
			var o: Dictionary = _fight(C, [Deal.dog(kinds[kinds.size() - 1], R, false, C["d"])], C["day"]["home_arena"], _start(C, "rounds"), 2)
			got = o["won"]
	if C["dead"] or not got or C["steps"] <= 0:
		if not C["dead"] and not got:
			_say(S, "   Step: Tux reaches for %s and does not get it." % f["id"])
		return
	C["steps"] -= 1
	S["finds_taken"] += 1
	var target: String = _target_mark(C)
	if S["row"].size() >= 3:
		for j in S["row"].size():
			if S["row"][j]["mark"] != target:
				S["row"].remove_at(j)                    # a dropped find is gone
				break
	if S["row"].size() < 3:
		S["row"].append(f)
	if int(C["day"]["grey_seat"]) == int(act["i"]):
		C["grey_seat_gone"] = true                       # the grey cat sat here, and the noise sent her off
	_say(S, "   Step: Tux takes %s (%s). It is loud." % [f["id"], f["mark"]])
	if (spot == "sneak" or spot == "dash" or spot == "fight") and rng.randf() > 0.4 + 0.5 * skill:
		_noise_fight(C, "faceoff")                       # the dogs that heard it found him


# ---------------------------------------------------------------- the fish and the way home

static func _take_fish(C: Dictionary) -> void:
	var S: Dictionary = C["S"]
	var R: Dictionary = C["R"]
	var bot: Dictionary = C["bot"]
	var rng: RandomNumberGenerator = C["rng"]
	var d: int = C["d"]
	var lead: Dictionary = C["day"]["leader"]
	var lkey: String = "L%d" % d
	var method: String = bot["fish"]
	if C["K"].has("lead_died"):
		method = "bait"                    # [A] it has died to this leader: it takes the fish without the fight
	if C["tries"] >= 5:
		method = "bait" if method == "fight" else "fight"   # four deaths the same way: try the other way
	if method == "bait" and not (R["bait_any_leader"] or lead["trait"] == "hungry"):
		method = "fight"
	var near: Array = []
	var st: Array = _standing(C)
	for i in range(maxi(0, st.size() - int(R["near_leader"][d])), st.size()):
		near.append(st[i])
	var hearts0: int = C["hearts"]
	if method == "bait":
		_get_small_fish(C)
		if C["dead"]:
			return
		var seen := false
		for sd: Dictionary in near:
			if not _unseen(C, "rounds", 0.15 if bot["travel"] == "roof" else 0.0):
				seen = true
		if lead["trait"] == "hungry" and rng.randf() > 0.5 + 0.4 * float(bot["skill"]):
			seen = true                                  # it eats in half the time
		if not seen:
			C["small_fish"] = 0
			S["fish_by"][d] = "bait"
			S["leader_bites"][d] = 0
			_say(S, "   The fish: Tux drops a small fish, the leader puts the big one down to eat, and Tux takes it. The leader was never fought.")
			C["met_pack"] = true
			return
	var dogs: Array = [Deal.leader(int(lead["n"]), lead["weak"], lead["shrug"], lead["trait"], lkey, R)]
	for sd: Dictionary in near:
		dogs.append(_street_dog(C, sd))
	if lead["trait"] == "never alone":
		dogs.append(Deal.dog("hound", R, false, d))
	var more: Array = []
	for i in mini(2, maxi(0, st.size() - int(R["near_leader"][d]))):
		more.append(_street_dog(C, st[i]))
	var start: String = "caught" if method == "bait" else _start(C, "rounds", 0.25 if lead["trait"] == "light sleeper" else 1.0)
	var out: Dictionary = _fight(C, dogs, C["day"]["post"], start, 0 if method == "bait" else int(C["day"]["post"]["perch"]), more)
	if C["dead"]:
		return
	if out["left"]:
		if R["left_heals"]:
			for dg: Dictionary in dogs:
				if int(dg["n"]) > 0:
					dg["n"] = dg["n0"]
		out = _fight(C, dogs, C["day"]["post"], "faceoff", int(C["day"]["post"]["perch"]), more)
		if C["dead"]:
			return
		if out["left"]:
			C["dead"] = true
			C["why"] = "the leader could not be brought down, so the morning is started again"
			return
	for sd: Dictionary in near:
		sd["flat"] = true
	S["fish_by"][d] = "fight"
	S["leader_bites"][d] = hearts0 - int(C["hearts"])
	C["met_pack"] = true
	_say(S, "   The fish: the leader is flattened in %d round(s) and drops the big fish. Hearts %d." % [out["rounds"], C["hearts"]])


static func _choose_place(C: Dictionary) -> String:
	var bot: Dictionary = C["bot"]
	var d: int = C["d"]
	var dusk: String = bot["dusk"]
	var opts: Array = ["O", "T", "G"] if d == 0 else ["K", "T", "G"]
	if dusk.begins_with("plan:"):
		return dusk.substr(5 + d, 1)
	if dusk.begins_with("same:"):
		var c: String = dusk.substr(5, 1)
		if c == "K" and d == 0:
			return "O"
		return c
	if dusk == "random":
		var r := RandomNumberGenerator.new()
		r.seed = Rules.sub(int(C["M"]["seed"]), d + 1, 21)
		return opts[r.randi_range(0, 2)]
	if dusk == "fit":
		var nxt: Dictionary = C["M"]["days"][d + 1]["leader"] if d < 2 else C["M"]["last"]
		var t := 0.0
		var g := 0.0
		if nxt["weak"] == "claw" or nxt["weak"] == "bat":
			t += 2.0
		if nxt["weak"] == "pounce" or nxt["weak"] == "yowl":
			g += 2.0
		if nxt["shrug"] == "claw":
			t -= 1.0
		if nxt["shrug"] == "yowl" or nxt["shrug"] == "pounce":
			g -= 1.0
		if d == 2:
			g -= 2.0                                     # nothing stands over the road: she has no perch there
		return "T" if t >= g else "G"
	# "favoured": the cat the day favoured
	if C["tom"] and int(C["S"]["nights"]["T"]) == 0 and not C["tom_out"]:
		return "T"
	if C["grey"] and int(C["S"]["nights"]["G"]) == 0 and not C["grey_out"]:
		return "G"
	match String(bot["travel"]):
		"roof": return "G"
		"fight": return "T"
		"sneak": return "O" if d == 0 else "K"
	return "O" if d == 0 else opts[int(C["M"]["seed"] + d) % 3]


## One group of dogs on the way home. Returns true if a fight there got loud.
static func _pass_group(C: Dictionary, group: Array, quiet: bool) -> bool:
	var R: Dictionary = C["R"]
	var rng: RandomNumberGenerator = C["rng"]
	var skill: float = C["bot"]["skill"]
	if quiet:
		var seen := false
		var whippet := false
		for k: String in group:
			if not _unseen(C, "pack", -0.15):            # he is slower with the fish
				seen = true
				whippet = whippet or k == "whippet"
		if not seen:
			return false
		if not whippet and rng.randf() < 0.2 + 0.4 * skill:
			return false                                 # seen, and away over a ledge
	var dogs: Array = []
	for k: String in group:
		dogs.append(Deal.dog(k, R, false, C["d"]))
	var arena: Dictionary = C["day"]["home_arena"]
	var out: Dictionary = _fight(C, dogs, arena, "caught" if quiet else _start(C, "pack"), 0 if quiet else mini(4, int(arena["perch"])))
	return out["loud"]


static func _go_home(C: Dictionary, place: String) -> bool:
	var S: Dictionary = C["S"]
	var R: Dictionary = C["R"]
	var bot: Dictionary = C["bot"]
	var rng: RandomNumberGenerator = C["rng"]
	var skill: float = bot["skill"]
	var travel: String = bot["travel"]
	var pack: Array = C["day"]["pack"].duplicate()
	var st: Array = _standing(C)
	for i in int(ceil(st.size() / 2.0)):
		pack.append(st[i]["kind"])                       # dogs left standing in the street are on the way home too
	var groups: Array = []
	while not pack.is_empty():
		groups.append(pack.slice(0, 2))
		pack = pack.slice(2)
	var quiet: bool = travel == "sneak" or travel == "roof"
	var ok := true
	var how: String = ""
	match place:
		"T":
			S["time"]["ground"] += 1.5
			var from: int = groups.size() - 1 if travel == "roof" else 0   # nothing high leads down to his wall
			for gi in range(from, groups.size()):
				var loud: bool = _pass_group(C, groups[gi], quiet)
				if C["dead"]:
					return false
				if loud and gi == groups.size() - 1:
					ok = false                           # a loud fight at a sleeping place empties it
			how = "along the ground and through the pack to the wall behind the fish shop"
		"G":
			S["time"]["roofs"] += 1.5
			for h in int(C["day"]["hazards"]):
				C["met_haz"] = true
				if rng.randf() < (1.0 - skill) * 0.5 * (0.4 if C["K"].has("hazards") else 1.0) and rng.randf() < 0.5:
					_pass_group(C, groups[0], false)
					if C["dead"]:
						return false
			if rng.randf() > Rules.p(R["jump_p"], skill, 0.05 if travel == "roof" else -0.1):
				C["dead"] = true
				C["why"] = "fell into the sea at the gap before the harbour light, with the fish"
				return false
			if C["day"]["grey_scared"]:
				ok = false
			how = "over the roofs and across the water to the harbour light"
		"O":
			S["time"]["ground"] += 1.5
			if rng.randf() > (0.95 if bot["planner"] else 0.6):
				var loud2: bool = _pass_group(C, groups[0], false)   # he ran, and the pack came
				if C["dead"]:
					return false
				if loud2:
					ok = false
			how = "beside the old cat, at his pace, straight through the pack"
		"K":
			if C["grey"] and not C["grey_out"]:       # story: she takes him over a gap the hounds cannot cross
				S["time"]["roofs"] += 1.5
				_say(S, "   The way home: the grey cat takes him over the gap to the kitten's hole, without a fight. Hearts %d." % C["hearts"])
				return true
			S["time"]["ground"] += 1.5
			var loud3: bool = _pass_group(C, groups[0], quiet)
			if C["dead"]:
				return false
			var push: int = int(_nums(C, C["tom"] and not C["tom_out"])["push"])
			if C["tom"] and not C["tom_out"]:
				push = maxi(push, int(R["tom_push"]))
			if push >= 6:
				how = "through the gate that weighs 6, which no dog can open"
			else:
				S["known"]["hound|bat"] = true
				var a := {"perch": 4, "loose": 1, "loose_h": 4, "cloth": -1, "wall": 0.8, "crate": false}
				var o: Dictionary = _fight(C, [Deal.dog("hound", R, false, C["d"])], a, _start(C, "pack"), 4)
				if C["dead"]:
					return false
				if o["loud"] or not o["won"]:
					ok = false
				how = "past the hound that sits in front of the kitten's hole"
	_say(S, "   The way home: %s. Hearts %d.%s" % [how, C["hearts"], "" if ok else " The place is empty when he gets there."])
	return ok


# ---------------------------------------------------------------- the last day

static func _play_last(M: Dictionary, S: Dictionary, bot: Dictionary, R: Dictionary, rng: RandomNumberGenerator) -> void:
	var tom: bool = int(S["nights"]["T"]) >= 1
	var grey: bool = (int(S["nights"]["G"]) >= 2 or (S["slept"].size() == 3 and S["slept"][2] == "G")) and not S["grey_gone"]
	var n: Dictionary = Deal.numbers(S["scar"], S["row"], M["wet"][3], tom or grey, R)
	S["nums"] = n
	var mark: String = M["mark"]
	var marked: bool = int(n["count"][Deal.MARK_OF[mark]]) >= 2
	var wall: float = float(R["wall_marked"]) if (mark == "wall" and marked) else float(R["wall"])
	var shutter: int = int(R["shutter_marked"]) if (mark == "shutter" and marked) else int(R["shutter"])
	var ln: int = int(R["last_leader_marked"]) if (mark == "road" and marked) else int(R["last_leader"])
	_say(S, "")
	_say(S, "%s. Tux has Hit %d, Leap %d, Push %d%s%s. The road wears %d, the wall %d, the shutter %d." % [DAY_NAME[3],
		n["hit"], n["leap"], n["push"], ", the big tomcat beside him" if tom else "", ", the grey cat beside him" if grey else "",
		ln * int(R["dog_scale"]), int(wall), shutter])
	S["mornings"] += 1
	S["day_tries"][3] += 1
	S["minutes"] += float(R["min_day"])
	if float(R["bounce"]) + int(n["leap"]) >= wall:
		S["ending"] = "wall"
		_say(S, "   A bounce off the last awning throws him %.1f tiles. He is over the sea wall, and the kitten after him." % (float(R["bounce"]) + int(n["leap"])))
		return
	if int(n["push"]) >= shutter:
		S["ending"] = "shutter"
		_say(S, "   He puts a paw to the shutter of the fish shop and it lifts. He is through, and the kitten after him.")
		return
	# the road: the last leader and the whole pack, in the open, with nothing to stand on
	S["phase"] = "the road"
	var lkey: String = "L3"
	if S["tap"]:
		for mv: String in Deal.MOVES:
			S["known"][lkey + "|" + mv] = true
	var max_hearts: int = int(R["hearts"]) + (int(R["gift_heart"]) if int(S["nights"]["T"]) >= 2 else 0)
	var tries := 0
	while tries < int(R["last_tries"]):
		tries += 1
		if tries > 1:
			S["mornings"] += 1
			S["day_tries"][3] += 1
		if bot["scout"] and tries == 1 and not S["known"].has(lkey + "|yowl"):
			for mv: String in Deal.MOVES:
				S["known"][lkey + "|" + mv] = true
			_death(S, 3, 0, "on purpose")
			continue
		var C := {"M": M, "d": 3, "S": S, "bot": bot, "R": R, "rng": rng, "K": S["K"][3], "tries": tries,
			"max_hearts": max_hearts, "hearts": maxi(1, max_hearts - int(S["fear"])), "steps": 0, "tom": tom, "grey": grey,
			"tom_out": false, "grey_out": false, "lessons": [], "small_fish": 0, "catnip": false, "milk": 0,
			"dead": false, "why": "", "met": false, "wet": M["wet"][3]}
		var dogs: Array = [Deal.leader(ln, M["last"]["weak"], M["last"]["shrug"], "", lkey, R)]
		for k: String in M["road_pack"]:
			dogs.append(Deal.dog(k, R, false, C["d"]))
		dogs[0]["stands"] = not R["last_down"]
		var known0: int = S["known"].size()
		var arena := {"perch": 0, "loose": 0, "loose_h": 0, "cloth": -1, "wall": 0.2, "crate": false}
		var out: Dictionary = _fight(C, dogs, arena, "faceoff", 0)
		if out["won"]:
			S["ending"] = "road"
			_say(S, "   The road: the last leader and its pack are flattened in %d round(s). The road is open for every cat." % out["rounds"])
			return
		_death(S, 3, S["known"].size() - known0, "on the road, in round %d" % out["rounds"])
	# stay, so that the kitten gets out
	var total: float = float(S["time"]["roofs"]) + float(S["time"]["ground"]) + float(S["time"]["dogs"])
	var way: String = ""
	for w: String in ["roofs", "ground", "dogs"]:
		if total > 0.0 and float(S["time"][w]) / total > 0.4:
			way = w
	var ok: bool = way != ""
	if ok:
		for k: String in M["kitten_ways"][way]:
			if not S["learned"].has(k):
				ok = false
	S["ending"] = "kitten" if ok else "corner"
	if way == "":
		_say(S, "   Tux stays. He spent the month on no one way, so the kitten has none to copy. It sits at the corner.")
	elif ok:
		_say(S, "   Tux stays. The kitten leaves %s, the way it saw him take most, past dogs it has finished before." % _way_words(way))
	else:
		_say(S, "   Tux stays. The kitten tries to leave %s, meets a kind of dog it never finished, and goes back to the corner." % _way_words(way))


static func _way_words(way: String) -> String:
	return {"roofs": "over the roofs", "ground": "along the ground", "dogs": "through the dogs"}[way]
