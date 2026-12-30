extends RefCounted
## The deal: everything one seed decides about a month, before anybody plays.
## Each part of the deal draws from its own sub-seed, so changing how one part is dealt
## does not move the others, and the play never shares a random number with the deal.

const Rules := preload("res://balance/rules.gd")

const MOVES: Array[String] = ["pounce", "claw", "bat", "yowl"]
const TRAITS: Array[String] = ["collared", "never alone", "under cover", "light sleeper", "hungry", "old"]
const WAYS: Array[String] = ["road", "wall", "shutter"]
const MARK_OF := {"road": "hit", "wall": "leap", "shutter": "push"}
const KINDS_BY_DAY := [["terrier", "hound"], ["terrier", "hound", "whippet"], ["terrier", "hound", "whippet", "bulldog"]]
const ALL_KINDS: Array[String] = ["terrier", "hound", "whippet", "bulldog"]
const WEAK := {"terrier": "yowl", "hound": "bat", "whippet": "pounce", "bulldog": "claw"}
const SHRUG := {"terrier": "", "hound": "", "whippet": "claw", "bulldog": "yowl"}

## [A] The twelve finds. The notes say four marks' worth exist and about one in three is conditional;
## the list itself is not in the notes. "alone": counts while no cat fights beside Tux. "pack": counts
## while one does. "wet" and "dry": count by the weather of the day.
const FINDS := [
	{"id": "H1", "mark": "hit", "cond": ""}, {"id": "H2", "mark": "hit", "cond": ""},
	{"id": "H3", "mark": "hit", "cond": ""}, {"id": "H4", "mark": "hit", "cond": "alone"},
	{"id": "L1", "mark": "leap", "cond": ""}, {"id": "L2", "mark": "leap", "cond": ""},
	{"id": "L3", "mark": "leap", "cond": "wet"}, {"id": "L4", "mark": "leap", "cond": "dry"},
	{"id": "P1", "mark": "push", "cond": ""}, {"id": "P2", "mark": "push", "cond": ""},
	{"id": "P3", "mark": "push", "cond": ""}, {"id": "P4", "mark": "push", "cond": "pack"},
]

## How a find is reached, from the "find" rows of the level data (read on 30 December; a stand-in
## until the level work ships its own deal). Day 1 plays in the yard and the harbour square,
## day 2 in the fish market, day 3 at the road end.
const SPOTS := [
	["dash", "climb", "cross", "time", "sneak", "fight"],
	["sneak", "climb", "cross", "time"],
	["climb", "sneak", "cross", "time"],
]

## The three leader posts, from the level data: loose things within a throw, cloth to bounce from
## (its height, or -1), how often a slide or a charge ends in a wall, and crates to roll.
const POSTS := [
	{"name": "the quay of the square", "loose": 2, "cloth": -1, "wall": 0.3, "crate": true},
	{"name": "the wharf by the arcade", "loose": 1, "cloth": -1, "wall": 0.8, "crate": true},
	{"name": "the boat stage of the slip", "loose": 1, "cloth": 2, "wall": 0.6, "crate": false},
]


static func _rng(seed_value: int, day: int, purpose: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = Rules.sub(seed_value, day, purpose)
	return r


static func _shuffle(a: Array, r: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j: int = r.randi_range(0, i)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t


static func dog(kind: String, R: Dictionary, gentle: bool = false, day: int = -1) -> Dictionary:
	var n: int = int(R["dog_n"][kind])
	if not gentle:
		n = int(round(n * float(R["dog_scale"]) * (float(R["day_scale"][day]) if day >= 0 and not kind in R["steady"] else 1.0)))
	return {"kind": kind, "key": kind, "n": n, "n0": n, "weak": WEAK[kind], "shrug": SHRUG[kind], "trait": "",
		"back": 0, "cover": false, "eat": false, "bell": 0, "skip": false, "leader": false, "first_hit": true, "baited": false}


static func leader(n: int, weak: String, shrug: String, trait_name: String, key: String, R: Dictionary) -> Dictionary:
	var d: Dictionary = dog("terrier", R)
	d["kind"] = "leader"
	d["key"] = key
	d["n"] = int(round(n * float(R["dog_scale"]))) + (int(R["old_plus"]) if trait_name == "old" else 0)
	d["n0"] = d["n"]
	d["weak"] = weak
	d["shrug"] = shrug
	d["trait"] = trait_name
	d["leader"] = true
	d["cover"] = trait_name == "under cover"
	return d


static func _marks(r: RandomNumberGenerator) -> Array:
	var weak: String = MOVES[r.randi_range(0, 3)]
	var shrug: String = ""
	if r.randf() < 0.75:
		shrug = MOVES[r.randi_range(0, 3)]
		if shrug == weak:
			shrug = ""
	return [weak, shrug]


static func _arena(r: RandomNumberGenerator) -> Dictionary:
	return {"perch": [2, 4, 4, 6][r.randi_range(0, 3)], "loose": r.randi_range(0, 2), "loose_h": [2, 4][r.randi_range(0, 1)],
		"cloth": 2 if r.randf() < 0.3 else -1, "wall": 0.8 if r.randf() < 0.75 else 0.3, "crate": r.randf() < 0.3}


## The whole month for one seed.
static func deal(seed_value: int, R: Dictionary) -> Dictionary:
	var m := {"seed": seed_value}
	var r: RandomNumberGenerator = _rng(seed_value, 0, 1)
	m["mark"] = WAYS[r.randi_range(0, 2)]

	# nine of the twelve finds, three a day
	r = _rng(seed_value, 0, 2)
	var order: Array = range(12)
	_shuffle(order, r)
	var shown: Array = order.slice(0, 9)

	r = _rng(seed_value, 0, 3)
	var wet: Array = []
	for i in 4:
		wet.append(r.randf() < float(R["wet_chance"]))
	m["wet"] = wet

	# the last leader and the pack on the road
	r = _rng(seed_value, 0, 4)
	var lm: Array = _marks(r)
	m["last"] = {"weak": lm[0], "shrug": lm[1]}
	var road: Array = []
	for i in int(R["last_pack"]):
		road.append(ALL_KINDS[r.randi_range(0, 3)])
	m["road_pack"] = road

	# the kinds of dog on each way the kitten may leave by
	r = _rng(seed_value, 0, 5)
	var kinds: Array = ALL_KINDS.duplicate()
	_shuffle(kinds, r)
	m["kitten_ways"] = {"roofs": [kinds[0]], "ground": [kinds[1], kinds[2]], "dogs": [kinds[0], kinds[1], kinds[3]]}

	var days: Array = []
	for d in 3:
		var day := {}
		r = _rng(seed_value, d + 1, 10)
		var mk: Array = _marks(r)
		var trait_name: String = TRAITS[r.randi_range(0, 5)]
		day["leader"] = {"n": int(R["leaders"][d]), "weak": mk[0], "shrug": mk[1], "trait": trait_name}
		var post: Dictionary = POSTS[d].duplicate()
		post["perch"] = int(R["perch_cap"][d])
		post["loose_h"] = maxi(2, int(R["perch_cap"][d]))   # [A] a loose thing near a leader lies no higher than the cap
		day["post"] = post

		r = _rng(seed_value, d + 1, 11)
		var street: Array = []
		for i in int(R["street_dogs"][d]):
			var k: String = KINDS_BY_DAY[d][r.randi_range(0, KINDS_BY_DAY[d].size() - 1)]
			street.append({"kind": k, "arena": _arena(r), "cover": k == "bulldog" and r.randf() < 0.7})
		day["street"] = street

		r = _rng(seed_value, d + 1, 12)
		var pack: Array = []
		for i in int(R["pack"][d]):
			pack.append(KINDS_BY_DAY[d][r.randi_range(0, KINDS_BY_DAY[d].size() - 1)])
		day["pack"] = pack
		day["home_arena"] = _arena(r)

		r = _rng(seed_value, d + 1, 13)
		var spots: Array = SPOTS[d].duplicate()
		_shuffle(spots, r)
		var finds: Array = []
		for i in 3:
			var f: Dictionary = FINDS[shown[d * 3 + i]].duplicate()
			f["spot"] = spots[i]
			f["day"] = d
			finds.append(f)
		day["finds"] = finds

		r = _rng(seed_value, d + 1, 14)
		day["hazards"] = r.randi_range(1, 3)
		r = _rng(seed_value, d + 1, 15)
		day["grey_seat"] = r.randi_range(0, 2) if r.randf() < 0.4 else -1
		day["grey_scared"] = r.randf() < float(R["scared_chance"])
		r = _rng(seed_value, d + 1, 16)
		day["trap"] = r.randf() < 0.3
		day["wet"] = wet[d]
		days.append(day)
	m["days"] = days
	return m


## A find counts on the last day only if its condition holds then.
static func find_counts(f: Dictionary, wet_day: bool, cat_beside: bool) -> bool:
	match String(f["cond"]):
		"alone": return not cat_beside
		"pack": return cat_beside
		"wet": return wet_day
		"dry": return not wet_day
	return true


## Hit, Leap and Push from a scar and a row of finds.
static func numbers(scar: String, row: Array, wet_day: bool, cat_beside: bool, R: Dictionary) -> Dictionary:
	var count := {"hit": 0, "leap": 0, "push": 0}
	for f: Dictionary in row:
		if find_counts(f, wet_day, cat_beside):
			count[f["mark"]] += 1
	var out := {"hit": 0, "leap": 0, "push": int(R["push0"])}
	for k: String in count:
		out[k] += int(R["set_worth"][mini(3, int(count[k]))])
	if scar != "":
		out[scar] += int(R["scar"])
	out["count"] = count
	return out
