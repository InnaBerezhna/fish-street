extends RefCounted
## The seed. One number deals a whole month: the opening, the three played days and the last day.
##
##   var town := preload("res://levels/town.gd").new()
##   town.load_places()
##   var m: Dictionary = Deal.month(1234, town)     # plain data, see docs/deal.md
##   Deal.apply(town, m.stages[1])                  # leaves in this town only what the first day holds
##
## The deal picks from the rows of the place files and never adds one, so it follows the map.
## The mark, the finds, the weather and the leaders come from the same sub-seeds as the balance
## model, so one seed is the same month in both. The checks are in levels/checks/deal_checks.gd.

const TownScript := preload("res://levels/town.gd")
const M := preload("res://levels/metrics.gd")
const Ways := preload("res://levels/deal/ways.gd")          # written by levels/deal/make_ways.gd: run it after the map changes

## For each played day, the posts where that day's leader may stand (the tag of a "leader" row).
## A post is legal when nothing in reach is high enough for one jump to put that leader on its
## back, and when no open sleeping place is a doorstep from it. The level check "leaders" proves it.
const POSTS := [["arcade", "quay"], ["arcade", "quay", "slip"], ["arcade", "quay", "slip"]]

const STAGES := ["opening", "day 1", "day 2", "day 3", "last day"]
const MOVES := ["pounce", "claw", "bat", "yowl"]
const TRAITS := ["collared", "never alone", "under cover", "light sleeper", "hungry", "old"]
const WAYS := ["road", "wall", "shutter"]
const KINDS := ["terrier", "hound", "whippet", "bulldog"]
const KINDS_BY_DAY := [["terrier", "hound"], ["terrier", "hound", "whippet"], KINDS, KINDS]
const NEW_KIND := ["", "whippet", "bulldog", ""]          # the kind that comes to every valley on this day (dogs note, rule 11)
const TROUBLES := ["pigeons", "crow", "tiles", "wire"]     # what can wait for a cat on a roof
const ORDERS := 48                                         # how many orders of leader posts a month tries
const TRIES := 40                                          # and how many hands of dogs for each
const OLD_DOOR := 4                                        # the weight of the quay door on the old cat's round (ruling 10)
const CLEAR := 5                                           # a way is clear this many columns to each side of its gate [ASSUMPTION]
const LEAN := [1.0, 0.2, 0.3, 0.7]                         # how often a valley's new dog is dealt off the ways (day 1) or onto them (later) [ASSUMPTION]
const ROOF_LEAN := [1.0, 0.75, 0.75, 0.75]                  # the same for its roof troubles: the later days must cost more than a first day that is no longer free [ASSUMPTION]
const LAP := 4.0                                           # no sitting or sleeping dog this near a leader's post [ASSUMPTION]
const MEET := 3.0                                          # a dog is met when its round comes this near a way [ASSUMPTION]
const TROUBLE_WAIT := {"pigeons": 1.0, "crow": 3.0, "tiles": 1.0, "wire": 2.0}     # seconds a cat loses to pass one [ASSUMPTION]
const GENTLE := {"yard-1": "terrier", "yard-7": "terrier", "yard-2": "hound"}   # the home valley on the first day, in every month
const COLLAR := "yard-1"                                   # the story's terrier with the collar: a 4 in the opening, so a 4 on every day
const STOP_TWO := "hs-1"                                   # the terrier that goes for the old cat on the first day

## The twelve finds, as the balance model lists them. cond: counts only while this holds.
const FINDS := [
	{"id": "H1", "mark": "hit", "cond": ""}, {"id": "H2", "mark": "hit", "cond": ""},
	{"id": "H3", "mark": "hit", "cond": ""}, {"id": "H4", "mark": "hit", "cond": "alone"},
	{"id": "L1", "mark": "leap", "cond": ""}, {"id": "L2", "mark": "leap", "cond": ""},
	{"id": "L3", "mark": "leap", "cond": "wet"}, {"id": "L4", "mark": "leap", "cond": "dry"},
	{"id": "P1", "mark": "push", "cond": ""}, {"id": "P2", "mark": "push", "cond": ""},
	{"id": "P3", "mark": "push", "cond": ""}, {"id": "P4", "mark": "push", "cond": "pack"},
]

## Every number of the deal. The first block has the balance model's names and values, so its
## finished rule set can be passed to month() as it is. The second block is this file's own.
const RULES := {
	"leaders": M.LEADERS, "last_leader": M.LAST_LEADER, "last_leader_marked": 24,
	"wall": 9, "wall_marked": 11, "shutter": 7, "shutter_marked": 9,
	"pack": [3, 4, 5], "last_pack": 5, "wet_chance": 0.3, "old_plus": 2,
	"dog_n": {"terrier": 4, "hound": 8, "whippet": 6, "bulldog": 10}, "dog_scale": 1.0, "day_scale": [1.0, 1.15, 1.3, 1.45],
	"steady": ["whippet"],         # kinds that day_scale leaves alone: the story's whippet on the third day is a 6
	# --- this file's own, all [ASSUMPTION]. One entry for each of day 1, 2, 3 and the last day ---
	"gate_plus": 2,                # added to a dog whose row is behind a shut gate that day (see behind)
	"dogs": [2, 3, 4, 5],          # dogs in each valley; the home valley has its three gentle ones on day 1
	"troubles": [2, 3, 4, 5],      # roof troubles in each valley: one more than before the owner's playtest ("the platforming is almost free")
	"home_more": [1, 2, 2, 2],     # and this many more in the home valley (the owner's playtest)
	"near_home": 30.0,             # on day 1 a crow, a cracked strip and the live wire (or wet tin) lie this near home (the owner's playtest)
	"fish": [12, 9, 6, 3],         # small fish in the town: the food runs out
	"loose": 0.67,                 # share of the loose things that lie there, away from the leader
	"milk": 2,
	"earshot": 8.0,                # a find is loud this far (the day note)
	"watch_home": true,            # from the second day one of the day's dogs looks across the quick way home from the leader's post
	"trap_reach": 6.0,             # the dog of the trap lies this near its fish
}


## One seed for each day and each purpose. The same arithmetic as the balance model's.
static func sub(seed_value: int, a: int, b: int) -> int:
	var x: int = seed_value * 73856093 + a * 19349663 + b * 83492791 + 12345
	x = x ^ (x >> 29)
	x = x * 1540483477
	x = x ^ (x >> 32)
	x = x * 668265263
	x = x ^ (x >> 27)
	return x & 0x7FFFFFFFFFFF


static func _rng(seed_value: int, day: int, purpose: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = sub(seed_value, day, purpose)
	return r


static func _shuffle(a: Array, r: RandomNumberGenerator) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j: int = r.randi_range(0, i)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t
	return a


static func _front(a: Array, f: Callable) -> Array:           # those that pass come first; the order is kept otherwise
	return a.filter(f) + a.filter(func(e: Variant) -> bool: return not f.call(e))


static func _marks(r: RandomNumberGenerator) -> Array:       # a leader's weak point and what it shrugs off
	var weak: String = MOVES[r.randi_range(0, 3)]
	var shrug := ""
	if r.randf() < 0.75:
		shrug = MOVES[r.randi_range(0, 3)]
		if shrug == weak:
			shrug = ""
	return [weak, shrug]


## The whole month for one seed. `town` is a loaded town; `rules` changes any number of RULES.
static func month(seed_value: int, town: TownScript, rules := {}) -> Dictionary:
	var R: Dictionary = RULES.merged(rules, true)
	var m := {"seed": seed_value}

	# --- the part the balance model shares: do not reorder these draws ---
	var r := _rng(seed_value, 0, 1)
	var mark: String = WAYS[r.randi_range(0, 2)]
	m.mark = mark
	m.ways = {
		"road": {"n": int(R.last_leader), "marked": int(R.last_leader_marked)},
		"wall": {"n": int(R.wall), "marked": int(R.wall_marked)},
		"shutter": {"n": int(R.shutter), "marked": int(R.shutter_marked)},
	}
	for w: String in m.ways:
		m.ways[w].trap = w == mark
	var shown: Array = _shuffle(range(12), _rng(seed_value, 0, 2)).slice(0, 9)
	r = _rng(seed_value, 0, 3)
	var wet: Array = []
	for i in 4:
		wet.append(r.randf() < float(R.wet_chance))
	r = _rng(seed_value, 0, 4)
	var last_marks := _marks(r)
	var road_pack: Array = []
	for i in int(R.last_pack):
		road_pack.append(KINDS[r.randi_range(0, 3)])
	var k: Array = _shuffle(KINDS.duplicate(), _rng(seed_value, 0, 5))
	m.kitten_ways = {"roofs": [k[0]], "ground": [k[1], k[2]], "dogs": [k[0], k[1], k[3]]}

	# --- the part that lies on the map ---
	var home: Dictionary = town.things_of(["home"])[0]
	var valleys := {}                                        # each place that has dogs -> its rows
	for p in town.places.size():
		var rows := town.things_of(["dog"], p)
		if not rows.is_empty():
			valleys[p] = {"dogs": rows, "troubles": town.things_of(TROUBLES, p)}
	var gates := _gates(seed_value, town)
	# where the leaders stand, then the dogs and roof troubles: dealt again until every stage is harder than the one before
	var stages: Array = []
	var best: Array = []
	var fewest := 99
	for o in ORDERS:
		var plan := _plan(seed_value, o, town, valleys, home, gates, wet, last_marks, road_pack, k, shown, R)
		for t in TRIES:
			var hand := _hand(seed_value, o * TRIES + t, town, valleys, home, plan, R)
			var faults := 0
			for d in range(1, 4):
				faults += int(hand[d].unwatched) + 10 * int(hand[d].missing) + (0 if hand[d].load.ground > hand[d - 1].load.ground and hand[d].plain > hand[d - 1].plain else 10) + (0 if hand[d].load.roofs > hand[d - 1].load.roofs else 10)
			if faults < fewest:
				fewest = faults
				best = hand
				stages = plan
			if faults == 0:
				break
		if fewest == 0:
			break
	for d in 4:
		stages[d].merge(best[d])
		stages[d].erase("on_ground")
		stages[d].erase("on_roofs")
		stages[d].erase("on_fast")
		stages[d].erase("posts")
		stages[d].erase("missing")
		stages[d].erase("unwatched")
		stages[d].erase("plain")
		stages[d].erase("watch")
		stages[d].erase("barred")
		stages[d].erase("must")
		stages[d].pack = _pack(seed_value, d, town, stages[d], R) if d < 3 else []
		stages[d].erase("behind")
		_small_things(seed_value, d, town, stages[d], R)
	var opening: Dictionary = stages[3].duplicate(true)       # the opening is the last day itself, dog for dog
	opening.name = STAGES[0]
	stages.push_front(opening)
	m.stages = stages
	return m


## The four stages with their leaders, gates and finds, before any dog is dealt.
static func _plan(seed_value: int, o: int, town: TownScript, valleys: Dictionary, home: Dictionary, gates: Array, wet: Array, last_marks: Array, road_pack: Array, kinds: Array, shown: Array, R: Dictionary) -> Array:
	var used := {}                                           # find spots already dealt this month
	gates = _crossings(_rng(seed_value, 0, 60 + o * 100), gates.duplicate(true))
	_tolls(_rng(seed_value, 0, 61 + o * 100), town, gates)
	var barred := _barred(town, gates)
	var stood := {}                                          # posts a leader has had this month
	var posts: Array = []                                    # every leader of the month, the same list on each stage
	var stages: Array = []
	for d in 4:
		var s := {"name": STAGES[d + 1], "day": d, "wet": wet[d], "gates": [], "last": []}
		for g: Dictionary in gates:
			s.gates.append({"tiles": g.tiles, "x": g.x, "z": g.z, "weight": g.weight, "clear": g.clear, "toll": g.toll, "open": g.clear == "door" or (g.old and d == 0)})
		s.behind = behind(s, town)
		if d < 3:
			var r := _rng(seed_value, d + 1, 10)             # shared with the balance model
			var marks := _marks(r)
			var trait_name: String = TRAITS[r.randi_range(0, 5)]
			var free: Array = town.things_of(["leader"]).filter(func(th: Dictionary) -> bool: return th.tag in POSTS[d] and not stood.has(th.tag))
			var at: Dictionary = free[_rng(seed_value, d + 1, 30 + o * 100).randi_range(0, free.size() - 1)]   # never the same post twice in a month, so the near cat is another one each day
			stood[at.tag] = true
			s.leader = _leader(int(R.leaders[d]), marks, trait_name, at, R)
			for c: Dictionary in town.things_of(["cover"]):
				if c.tag == at.tag:
					s.leader.cover = Vector2i(c.x, c.z)
			s.finds = _finds(seed_value, d, town, valleys, home, s.leader, used, barred, shown, R)
		else:
			var at: Dictionary = town.things_of(["last"]).filter(func(th: Dictionary) -> bool: return th.kinds == "L")[0]
			s.leader = _leader(int(R.last_leader), last_marks, "", at, R)
			s.finds = []
			s.last = _last(town, road_pack, kinds, s.behind, R)
		posts.append(s.leader)
		s.posts = posts
		s.barred = barred
		var on: Dictionary = _rows_on(s, town)
		s.on_ground = on.ground
		s.on_roofs = on.roofs
		s.on_fast = on.fast
		s.must = {}                                           # the roof troubles this stage has to have
		for g: Dictionary in s.gates:
			if not g.open and g.toll >= 0:
				s.must[g.toll] = true
		if d == 0:
			s.must.merge(_first_roofs(_rng(seed_value, 0, 62 + o * 100), town, home, s, R))
		s.watch = ways_of(s).get("watch", []) if R.watch_home and d in [1, 2] else []   # not on day 1: from the quay only a whippet can
		stages.append(s)
	return stages


## One try at the dogs and roof troubles of the whole month: [{dogs, troubles, load}, ...] for day 1, 2, 3 and the last day.
## Yesterday's stay, a find brings its watcher, then each valley fills up to its number.
static func _hand(seed_value: int, t: int, town: TownScript, valleys: Dictionary, home: Dictionary, stages: Array, R: Dictionary) -> Array:
	var dogs: Array = []
	var troubles: Array = []
	var out: Array = []
	var kept := {}                                           # posts kept free for the whippet of day 2 and the bulldog of day 3
	for p: int in valleys:
		for d in [1, 2]:
			var s: Dictionary = stages[d]
			var r := _rng(seed_value, d + 1, 70 + p + t * 100)
			var able: Array = _shuffle(valleys[p].dogs.duplicate(), r).filter(func(row: Dictionary) -> bool:
				return NEW_KIND[d] in _kinds(row, d) and may_stand(row, s) and not kept.has(row.id) and not GENTLE.has(row.name) and row.name != STOP_TWO \
					and range(0, d).all(func(e: int) -> bool: return stages[e].finds.all(func(f: Dictionary) -> bool: return f.watch != row.id)))
			if r.randf() < float(LEAN[d]):
				able = _front(able, func(row: Dictionary) -> bool: return s.on_ground.has(row.id) or s.on_fast.has(row.id))
			able = _front(able, func(row: Dictionary) -> bool: return s.finds.any(func(f: Dictionary) -> bool: return f.watch == row.id))   # one dog for both, or the valley goes over its number
			able = _front(able, func(row: Dictionary) -> bool: return range(d, 3).any(func(e: int) -> bool: return "%s %s" % [row.name, NEW_KIND[d]] in stages[e].watch))
			if not able.is_empty():
				kept[able[0].id] = d
	for d in 4:
		var s: Dictionary = stages[d]
		for p: int in valleys:
			var r := _rng(seed_value, d + 1, 40 + p + t * 100)
			_fill_dogs(d, valleys[p].dogs, dogs, kept, s, r, r.randf() < float(LEAN[d]), R)
			_fill_troubles(d, valleys[p].troubles, troubles, s, home, r, r.randf() < ROOF_LEAN[d], stages if t % TRIES >= TRIES / 2 else [], R)
		var day := {"dogs": dogs.map(func(g: Dictionary) -> Dictionary: return _dog(g.row, g.kind, d, s.behind, R, g.flip, d == 0 and GENTLE.has(g.row.name))),
			"troubles": troubles.map(_spot)}
		day.unwatched = 0 if s.watch.is_empty() or day.dogs.any(func(g: Dictionary) -> bool: return "%s %s" % [g.name, g.kind] in s.watch) else 1
		day.missing = 0                                       # valleys that did not get the day's new kind
		for p: int in valleys:
			if NEW_KIND[d] != "" and not day.dogs.any(func(g: Dictionary) -> bool: return g.place == p and g.kind == NEW_KIND[d]):
				day.missing += 1
		day.load = {"ground": 0, "roofs": 0.0}
		day.plain = 0                                         # the same sum in the kinds' own numbers: it must rise too, so a change of scale does not deal a seed another month
		for g: Dictionary in day.dogs + s.last:
			day.load.ground += int(g.n) if s.on_ground.has(g.row) else 0
			day.plain += int(R.dog_n[g.kind]) if s.on_ground.has(g.row) else 0
		for th: Dictionary in day.troubles:
			day.load.roofs += float(TROUBLE_WAIT[th.type]) if s.on_roofs.has(th.row) else 0.0
		out.append(day)
	return out


## The quickest ground way, the quickest roof way and the quickest way of all on this stage, as [x, z, height, ...], from the table the map tool writes.
static func ways_of(s: Dictionary) -> Dictionary:
	return Ways.WAYS.get("%s %s" % [s.leader.post, doors(s)], {"ground": [], "roofs": [], "fast": []})


static func doors(s: Dictionary) -> String:                  # which gates stand open on this stage, for example "0+3"
	return "+".join(range(s.gates.size()).filter(func(g: int) -> bool: return s.gates[g].open).map(str))


static var _on := {}                                         # town and way -> the rows that way passes: worked out once


static func _rows_on(s: Dictionary, town: TownScript) -> Dictionary:
	var way := ways_of(s)
	var key := [town.get_instance_id(), hash(way)]
	if not _on.has(key):
		var out := {"ground": {}, "roofs": {}, "fast": {}}
		for row: Dictionary in met(town.things_of(["dog", "last"]), way.ground, town):
			out.ground[row.id] = true
		for row: Dictionary in met_up(town.things_of(TROUBLES), way.roofs):
			out.roofs[row.id] = true
		for row: Dictionary in met(town.things_of(["dog"]), way.get("fast", []), town) + met_up(town.things_of(TROUBLES), way.get("fast", [])):
			out.fast[row.id] = true
		_on[key] = out
	return _on[key]


## The dogs whose round comes within MEET tiles of a way, on the way's own level.
static func met(dogs: Array, way: Array, town: TownScript) -> Array:
	return dogs.filter(func(g: Dictionary) -> bool:
		for i in range(0, way.size(), 3):
			if meets(g.round, way[i], way[i + 1], way[i + 2], MEET, town):
				return true
		return false)


## Is a cat on this tile and at this height within reach of the round, on the round's level there? A round may climb stairs.
static func meets(walk: Array, x: int, z: int, y: int, reach: float, town: TownScript) -> bool:
	var q := near_point(walk, x, z)
	return q.distance_to(Vector2(x, z)) <= reach and absi(y - town.ground[town.idx(int(round(q.x)), int(round(q.y)))]) <= 1


## The roof troubles that lie on a way. A flock is flushed from two tiles off.
static func met_up(troubles: Array, way: Array) -> Array:
	return troubles.filter(func(th: Dictionary) -> bool:
		for i in range(0, way.size(), 3):
			if absi(int(way[i + 2]) - int(th.y)) <= 1 and _box_gap(th, way[i], way[i + 1]) <= (2.0 if th.type == "pigeons" else 0.0):
				return true
		return false)


static func _spot(th: Dictionary) -> Dictionary:             # a row as plain data
	return {"row": th.id, "type": th.type, "x": th.x, "z": th.z, "w": th.w, "d": th.d, "y": th.get("y", 0), "place": th.place}


static func _leader(n: int, marks: Array, trait_name: String, at: Dictionary, R: Dictionary) -> Dictionary:
	return {"row": at.id, "kind": "leader", "post": at.get("tag", at.get("name", "")), "x": at.x, "z": at.z, "place": at.place,
		"n": int(round(n * float(R.dog_scale))) + (int(R.old_plus) if trait_name == "old" else 0),
		"weak": marks[0], "shrug": marks[1], "trait": trait_name}


static func _dog(row: Dictionary, kind: String, day: int, back: Dictionary, R: Dictionary, flip := false, gentle := false) -> Dictionary:
	var n := int(R.dog_n[kind])
	if not gentle and row.name != COLLAR:
		n = int(round(n * float(R.dog_scale) * (1.0 if kind in R.steady else float(R.day_scale[day]))))
	n += int(R.gate_plus) if back.has(row.id) else 0
	var walk: Array = row.round.duplicate()
	if flip:
		walk.reverse()
	return {"row": row.id, "name": row.name, "kind": kind, "n": n, "how": row.how, "round": walk, "x": walk[0].x, "z": walk[0].y, "place": row.place}


static func _kinds(row: Dictionary, day: int) -> Array:      # the kinds this row may hold on this day
	return KINDS_BY_DAY[day].filter(func(kind: String) -> bool: return row.kinds == "any" or kind[0] in String(row.kinds))


## The point of a dog's round that is nearest to a tile, and how far that is.
static func round_gap(walk: Array, x: int, z: int) -> float:
	return near_point(walk, x, z).distance_to(Vector2(x, z))


static func near_point(walk: Array, x: int, z: int) -> Vector2:
	var best := Vector2(-9999, -9999)
	var p := Vector2(x, z)
	for i in walk.size():
		var a := Vector2(walk[i])
		var b := Vector2(walk[mini(i + 1, walk.size() - 1)])
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best


static func _box_gap(th: Dictionary, x: int, z: int) -> float:
	return Vector2(maxi(maxi(int(th.x) - x, x - int(th.x) - int(th.w) + 1), 0), maxi(maxi(int(th.z) - z, z - int(th.z) - int(th.d) + 1), 0)).length()


## Three finds a day, in three valleys if the spots allow it, on spots not used before this month, each with something watching it.
static func _finds(seed_value: int, d: int, town: TownScript, valleys: Dictionary, home: Dictionary, leader: Dictionary, used: Dictionary, barred: Dictionary, shown: Array, R: Dictionary) -> Array:
	var out: Array = []
	var taken := {}
	var spots := _shuffle(town.things_of(["find"]), _rng(seed_value, d + 1, 31))
	for k in spots.size() * 2:                                # the second time round a valley may hold two
		var th: Dictionary = spots[k % spots.size()]
		if out.size() == 3:
			break
		if used.has(th.id) or (taken.has(th.place) and k < spots.size()) or not (th.place in valleys) or _box_gap(th, leader.x, leader.z) < 3.0:
			continue
		var watch := {}
		var near := 9999.0
		for w: Dictionary in town.things_of(["dog"] + TROUBLES, th.place):
			if w.type == "wire" or barred.has(w.id) or (w.type == "dog" and _kinds(w, d).is_empty()):
				continue
			if d == 0 and th.place == home.place and (not GENTLE.has(w.name) if w.type == "dog" else _box_gap(w, home.x, home.z) < 12.0):
				continue                                      # the first day is gentle near home
			var gap: float = round_gap(w.round, th.x, th.z) - 3.0 if w.type == "dog" else _box_gap(w, th.x, th.z)
			if gap < near and gap <= (float(R.earshot) - 3.0 if w.type == "dog" else 3.0):
				near = gap
				watch = w
		if watch.is_empty():
			continue                                          # a find nobody watches is free, so it is not dealt
		var f: Dictionary = FINDS[shown[d * 3 + out.size()]].duplicate()
		f.merge(_spot(th))
		f.skill = th.tag
		f.watch = watch.id
		out.append(f)
		taken[th.place] = true
		used[th.id] = true
	return out


static func may_stand(row: Dictionary, s: Dictionary) -> bool:     # not on a clear way, and nobody sits in a leader's lap on any day
	return not s.barred.has(row.id) and (row.how == "round" or s.posts.all(func(L: Dictionary) -> bool: return round_gap(row.round, L.x, L.z) > LAP))


static func _fill_dogs(d: int, rows: Array, dogs: Array, kept: Dictionary, s: Dictionary, r: RandomNumberGenerator, lean: bool, R: Dictionary) -> void:
	var first := rows.filter(func(row: Dictionary) -> bool:     # these come before the dealt ones
		return (d == 0 and (GENTLE.has(row.name) or row.name == STOP_TWO)) or kept.get(row.id, -1) == d or s.finds.any(func(f: Dictionary) -> bool: return f.watch == row.id))
	var only_gentle := d == 0 and rows.any(func(row: Dictionary) -> bool: return GENTLE.has(row.name))
	var rest: Array = [] if only_gentle else _shuffle(rows.duplicate(), r)
	if lean:                                                 # off the way on the first day, on it afterwards
		var on: Dictionary = s.on_fast if d > 0 and r.randf() < 0.5 else s.on_ground
		rest = _front(rest, func(row: Dictionary) -> bool: return on.has(row.id) == (d > 0))
	rest = rest.filter(func(row: Dictionary) -> bool: return may_stand(row, s) and int(kept.get(row.id, d)) <= d)
	var here := dogs.filter(func(g: Dictionary) -> bool: return g.row.place == rows[0].place)
	var count := here.size()
	for row: Dictionary in first + rest:
		var kinds := _kinds(row, d)
		if NEW_KIND[d] in kinds:
			kinds = [NEW_KIND[d]]
		if kinds.is_empty() or here.any(func(g: Dictionary) -> bool: return g.row.id == row.id):
			continue
		if count >= int(R.dogs[d]) and not (row in first):
			continue
		var kind: String = kinds[r.randi_range(0, kinds.size() - 1)]
		if d == 0:
			kind = GENTLE.get(row.name, "terrier" if row.name == STOP_TWO else kind)
		var g := {"row": row, "kind": kind, "flip": r.randf() < 0.5 and not only_gentle}
		dogs.append(g)
		here.append(g)
		count += 1


static func _fill_troubles(d: int, rows: Array, troubles: Array, s: Dictionary, home: Dictionary, r: RandomNumberGenerator, lean: bool, ahead: Array, R: Dictionary) -> void:
	var here := troubles.filter(func(th: Dictionary) -> bool: return not rows.is_empty() and th.place == rows[0].place).size()
	var first := rows.filter(func(th: Dictionary) -> bool: return s.must.has(th.id) or s.finds.any(func(f: Dictionary) -> bool: return f.watch == th.id))
	var most := int(R.troubles[d]) + (int(R.home_more[d]) if not rows.is_empty() and rows[0].place == home.place else 0)
	var rest := _shuffle(rows.duplicate(), r)
	if not ahead.is_empty():                                  # half the tries of an order failed: deal for the roof way of this day or a later one
		var to: Dictionary = ahead[r.randi_range(maxi(d, 1), 3)].on_roofs
		rest = _front(rest, func(th: Dictionary) -> bool: return to.has(th.id) and (d > 0 or not s.on_roofs.has(th.id)))
	elif lean:
		var on: Dictionary = s.on_fast if d > 0 and r.randf() < 0.5 else s.on_roofs
		rest = _front(rest, func(th: Dictionary) -> bool: return on.has(th.id) == (d > 0))
	for th: Dictionary in first + rest:
		if here >= most and not (th in first):
			break
		if th in troubles or s.barred.has(th.id) or (d == 0 and not s.must.has(th.id) and _box_gap(th, home.x, home.z) < 12.0):
			continue
		if th.type == "wire" and not s.must.has(th.id) and (d == 0 and not s.wet or troubles.any(func(t: Dictionary) -> bool: return t.type == "wire")):
			continue                                          # one live wire in the town, and on a dry first day it is the one near home
		troubles.append(th)
		here += 1


## When the fish is taken: one dog on the way to each open sleeping place, and the rest by the leader.
static func _pack(seed_value: int, d: int, town: TownScript, s: Dictionary, R: Dictionary) -> Array:
	var r := _rng(seed_value, d + 1, 32)
	var rows := town.things_of(["pack"]).filter(func(th: Dictionary) -> bool: return not _kinds(th, d).is_empty())
	var out: Array = []
	var places: Array = town.things_of(["sleep"]).filter(func(th: Dictionary) -> bool: return th.tag != ("kitten" if d == 0 else "old"))
	for i in int(R.pack[d]):
		var to: Dictionary = places[i] if i < places.size() else s.leader
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var ga := round_gap(a.round, to.x, to.z)
			var gb := round_gap(b.round, to.x, to.z)
			return ga < gb if ga != gb else a.id < b.id)
		var row: Dictionary = rows.pop_at(r.randi_range(0, mini(1, rows.size() - 1)))   # one of the two nearest
		var kinds := _kinds(row, d)
		out.append(_dog(row, kinds[r.randi_range(0, kinds.size() - 1)], d, s.behind, R))
	return out


## The last day: the pack on the road, and a dog before each of the other two ways.
static func _last(town: TownScript, road_pack: Array, kinds: Array, back: Dictionary, R: Dictionary) -> Array:
	var out: Array = []
	var road := 0
	var other := 0
	for row: Dictionary in town.things_of(["last"]):
		if row.kinds == "L":
			continue
		if String(row.name).begins_with("road"):
			if road < road_pack.size():
				out.append(_dog(row, road_pack[road], 3, back, R))
			road += 1
		else:
			out.append(_dog(row, kinds[other % 4], 3, back, R))
			other += 1
	return out


## At every rock that has a gate one way is clear for the whole month: the door, the ground or the roofs (but for the gate's toll).
## One door in the town stands open. The kitten's gate is not a crossing: the hole beside it has to stop a dog.
## The door of the old cat's round stands open on the first day only (rulings 10 and 11 of the town note).
static func _crossings(r: RandomNumberGenerator, gates: Array) -> Array:
	for g: Dictionary in gates:
		g.clear = "" if g.hole else ["ground", "roofs"][r.randi_range(0, 1)]
	var free: Array = gates.filter(func(g: Dictionary) -> bool: return not g.hole and not g.old)
	if not free.is_empty():
		free[r.randi_range(0, free.size() - 1)].clear = "door"
	return gates


## The trouble on the roof way past each gate, for the whole month: the roofs are the way round a shut gate, so they cost something.
## Ways.PAST lists what lies there, from the map. The kitten's gate has none: its own hole is the way round. [ASSUMPTION] the owner's playtest
static func _tolls(r: RandomNumberGenerator, town: TownScript, gates: Array) -> void:
	for g: Dictionary in gates:
		var at: Array = Ways.PAST.get("%d,%d" % [g.x, g.z], [])
		var rows := town.things_of(TROUBLES).filter(func(th: Dictionary) -> bool: return [th.x, th.z] in at)
		g.toll = rows[r.randi_range(0, rows.size() - 1)].id if not rows.is_empty() else -1


## The first day's troubles near home: a crow, a cracked strip and, on a dry day, the live wire (a wet one has the tin roof).
## One on the day's own roof way comes first. [ASSUMPTION] the owner's playtest
static func _first_roofs(r: RandomNumberGenerator, town: TownScript, home: Dictionary, s: Dictionary, R: Dictionary) -> Dictionary:
	var out := {}
	for type: String in ["crow", "tiles"] if s.wet else ["crow", "tiles", "wire"]:
		var near := _shuffle(town.things_of([type]), r).filter(func(th: Dictionary) -> bool: return not s.barred.has(th.id) and _box_gap(th, home.x, home.z) <= float(R.near_home))
		out[_front(near, func(th: Dictionary) -> bool: return s.on_roofs.has(th.id))[0].id] = true
	return out


## The rows that would hold a way that is clear this month: dogs or roof troubles within CLEAR columns of the gate, but not the toll of a gate.
static func _barred(town: TownScript, gates: Array) -> Dictionary:
	var out := {}
	for g: Dictionary in gates:
		for th: Dictionary in town.things_of(["dog"] if g.clear == "ground" else (TROUBLES if g.clear == "roofs" else [])):
			if near_gate(th, g) and not GENTLE.has(th.get("name", "")) and th.get("name", "") != STOP_TWO and not gates.any(func(e: Dictionary) -> bool: return e.toll == th.id):
				out[th.id] = true
	return out


static func near_gate(th: Dictionary, g: Dictionary) -> bool:
	var walk: Array = th.round if th.has("round") else [Vector2i(th.x, th.z), Vector2i(int(th.x) + int(th.w) - 1, th.z)]
	var x0: int = walk.reduce(func(m: int, p: Vector2i) -> int: return mini(m, p.x), 9999)
	var x1: int = walk.reduce(func(m: int, p: Vector2i) -> int: return maxi(m, p.x), -1)
	return x0 <= int(g.x) + CLEAR and x1 >= int(g.x) - CLEAR


static var _behind := {}                                     # town and open doors -> the rows behind the shut ones: worked out once


## The rows of dogs behind a shut gate on this stage: the walk to them from home, with no jump, is longer than it
## would be with every gate open, or there is none left. [ASSUMPTION] The town has no rooms, and nearly every row can still be
## walked to over the top lane, so "behind" means that a shut gate takes the short way.
static func behind(s: Dictionary, town: TownScript) -> Dictionary:
	var key := [town.get_instance_id(), doors(s)]
	if not _behind.has(key):
		var shut := {}
		for g: Dictionary in s.gates:
			if not g.open:
				for i: int in g.tiles:
					shut[i] = true
		var free := _walk(town, {})
		var now := _walk(town, shut)
		var out := {}
		for row: Dictionary in town.things_of(["dog", "pack", "last"]):
			var i := town.idx(row.x, row.z)
			if now[i] != free[i]:
				out[row.id] = true
		_behind[key] = out
	return _behind[key]


## Steps from the lane nearest home to every tile of ground, stairs and raised steps included; -1 where no walk leads.
static func _walk(town: TownScript, shut: Dictionary) -> PackedInt32Array:
	var home: Dictionary = town.things_of(["home"])[0]
	var from := -1
	for i in town.w * town.d:
		if town.is_dog_ground(i) and (from < 0 or _box_gap(home, i % town.w, i / town.w) < _box_gap(home, from % town.w, from / town.w)):
			from = i
	var dist := PackedInt32Array()
	dist.resize(town.w * town.d)
	dist.fill(-1)
	dist[from] = 0
	var todo := [from]
	for i: int in todo:                                       # grows as it goes
		for step: int in [1, -1, town.w, -town.w]:
			var j := i + step
			if j >= 0 and j < dist.size() and dist[j] < 0 and town.is_ground(j) and not shut.has(j) and town.gate_weight(j) < int(RULES.shutter) and absi(town.ground[j] - town.ground[i]) <= 1:
				dist[j] = dist[i] + 1
				todo.append(j)
	return dist


## The gates of the town but not the shutter. They share out their weights anew each month, but the door of
## the old cat's round always wears its 4.
static func _gates(seed_value: int, town: TownScript) -> Array:
	var out: Array = []
	var seen := {}
	for i in town.w * town.d:
		if town.gate_weight(i) == 0 or town.gate_weight(i) >= int(RULES.shutter) or seen.has(i):
			continue
		var tiles: Array = [i]
		seen[i] = true
		var beside_hole := false
		var head := 0
		while head < tiles.size():
			for step: int in [1, -1, town.w, -town.w]:
				var j: int = int(tiles[head]) + step
				if j < 0 or j >= town.w * town.d:
					continue
				beside_hole = beside_hole or town.cell[j] == TownScript.OPENING
				if town.gate_weight(j) == town.gate_weight(i) and not seen.has(j):
					seen[j] = true
					tiles.append(j)
			head += 1
		out.append({"tiles": tiles, "x": i % town.w, "z": i / town.w, "weight": town.gate_weight(i), "hole": beside_hole, "old": town.gate_weight(i) == OLD_DOOR})
	var r := _rng(seed_value, 0, 33)
	var share: Array = out.filter(func(g: Dictionary) -> bool: return not g.old)
	var weights: Array = _shuffle(share.map(func(g: Dictionary) -> int: return g.weight), r)
	for g in share.size():
		share[g].weight = weights[g]
	return out


## Food, loose things, the trap and the grey cat's seat.
static func _small_things(seed_value: int, d: int, town: TownScript, s: Dictionary, R: Dictionary) -> void:
	var L: Dictionary = s.leader
	var near := func(a: Dictionary, b: Dictionary) -> bool:
		var ga := _box_gap(a, L.x, L.z)
		var gb := _box_gap(b, L.x, L.z)
		return ga < gb if ga != gb else a.id < b.id
	var fish := town.things_of(["fish"])
	fish.sort_custom(near)
	var bait: Dictionary = fish.pop_front()                   # the fish nearest the leader is always there: bait is one way to win a day
	s.fish = ([bait] + _shuffle(fish, _rng(seed_value, d + 1, 34)).slice(0, int(R.fish[d]) - 1)).map(_spot)
	s.milk = _shuffle(town.things_of(["milk"]), _rng(seed_value, d + 1, 35)).slice(0, int(R.milk)).map(_spot)
	s.catnip = _shuffle(town.things_of(["catnip"]), _rng(seed_value, d + 1, 36)).slice(0, 1).map(_spot)
	var r := _rng(seed_value, d + 1, 37)
	s.loose = []
	for th: Dictionary in town.things_of(["loose"]):
		var there := r.randf() < float(R.loose)
		if there or _box_gap(th, L.x, L.z) <= M.TURN_RANGE or (d == 0 and th.place == town.things_of(["home"])[0].place):
			s.loose.append(_spot(th))
	s.trap = {}
	if d == 1 or d == 2:                                      # a fish on the ground, and the dog that lies by it
		for th: Dictionary in _shuffle(town.things_of(["fish"]), _rng(seed_value, d + 1, 38)):
			var g: int = town.ground[town.idx(th.x, th.z)]
			if int(th.y) - g > 2 or not s.trap.is_empty():
				continue
			for dog: Dictionary in s.dogs:
				if round_gap(dog.round, th.x, th.z) <= float(R.trap_reach) and town.ground[town.idx(dog.x, dog.z)] == g:
					s.trap = _spot(th)
					s.trap.dog = dog.name
					if not s.fish.any(func(f: Dictionary) -> bool: return f.row == th.id):
						s.fish[s.fish.size() - 1] = _spot(th)
					break
	var seats: Array = town.things_of(["cat"]).filter(func(th: Dictionary) -> bool: return th.tag == "grey")
	s.grey_seat = _spot(seats[_rng(seed_value, d + 1, 39).randi_range(0, seats.size() - 1)]) if d < 3 and not seats.is_empty() else {}


## Leaves in a freshly loaded town only what this stage holds, so that the loader, the dresser and the
## graph see one day. Dogs get the thing's "dealt" entry; a wire, a tin roof or a gate changes in place.
static func apply(town: TownScript, s: Dictionary) -> void:
	var keep := {}
	for list: Array in [s.dogs, s.pack, s.last, s.troubles, s.finds, s.fish, s.milk, s.catnip, s.loose, [s.leader], [s.grey_seat] if not s.grey_seat.is_empty() else []]:
		for e: Dictionary in list:
			keep[e.row] = e
	var out: Array = []
	for th: Dictionary in town.things:
		var e: Dictionary = keep.get(th.id, {})
		var dealt: bool = th.type in ["dog", "pack", "last", "leader", "find", "fish", "milk", "catnip", "loose", "pigeons", "crow", "tiles"] or (th.type == "cat" and th.tag == "grey")
		if (dealt and e.is_empty()) or (th.type == "old" and s.day != 0) or (th.type == "cover" and th.tag != s.leader.post):
			continue
		if not e.is_empty():
			th.dealt = e
			if e.has("round"):
				th.kinds = "%s %d" % [e.kind, e.n]
				th.round = e.round
			elif e.has("weak"):
				th.tag = "%d weak to %s, %s" % [e.n, e.weak, e["trait"]]
				th.kinds = th.tag
		out.append(th)
	town.things = out
	for g: Dictionary in s.gates:
		for i: int in g.tiles:
			town.btype[i] = int(g.weight)
			if g.open:
				town.cell[i] = TownScript.STAIRS if town.stair_dir[i] > 0 else TownScript.LANE
