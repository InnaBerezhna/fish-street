extends SceneTree
## Proves the seed's deal against the map, over many seeds. Each check prints one line and PASS or FAIL.
##   godot --headless --path . --script res://levels/checks/deal_checks.gd
##   ... -- --seeds 500        how many seeds (default 500, from seed 1)
##   ... -- --only ramp,ways   only these checks
##   ... -- --balance <folder> where the balance model lies (default res://balance)
## "Harder" and "quickest" are measured on the graph of nav.gd; nobody has played them.

const TownScript := preload("res://levels/town.gd")
const NavScript := preload("res://levels/nav.gd")
const M := preload("res://levels/metrics.gd")
const Deal := preload("res://levels/deal.gd")
const CHECKS := ["same", "differ", "places", "numbers", "gated", "stays", "clear", "posts", "ways", "fish", "watch", "ramp", "quickest", "roofs"]

# --- the measure, all [ASSUMPTION] ---
const WAIT := {"terrier": 2.0, "hound": 4.0, "whippet": 3.0, "bulldog": 5.0, "leader": 0.0}   # seconds a cat waits or goes round to pass one
const WET_TIN := 0.2              # seconds lost on each tile of a wet tin roof
const NEAR := 12.0                # ruling 9: only one cat may be nearer than this with the fish, in seconds
const LAYERS := ["ground", "ledges", "roofs"]

var seeds := 500
var failed := 0
var balance_dir := "res://balance"
var town := TownScript.new()
var months: Array = []
var maps := {}                    # the open gates, for example "0+3" -> {town, nav, home}: the graph with those gates standing open
var work: Array = []              # one entry for each seed and stage: filled by the threads
var lock := Mutex.new()
var stale := 0                    # stages where the deal's own table of ways gives another measure than the graph


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var only: Array = []
	for k in args.size() - 1:
		if args[k] == "--seeds":
			seeds = int(args[k + 1])
		if args[k] == "--balance":
			balance_dir = args[k + 1]
		if args[k] == "--only":
			only = Array(args[k + 1].split(","))
	town.load_places()
	if not town.errors.is_empty():
		_line("data", "the town has %d data errors" % town.errors.size(), false)
	var t0 := Time.get_ticks_msec()
	for i in seeds:
		months.append(Deal.month(i + 1, town))
	print("  %d months dealt in %d ms" % [seeds, Time.get_ticks_msec() - t0])
	for name: String in CHECKS:
		if only.is_empty() or name in only:
			t0 = Time.get_ticks_msec()
			var r: Dictionary = call("check_" + name)
			for note: String in (r.get("notes", []) as Array).slice(0, 30):
				print("  " + note)
			_line(name, "%s (%d ms)" % [r.text, Time.get_ticks_msec() - t0], r.ok)
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)


func _line(name: String, text: String, ok: bool) -> void:
	if not ok:
		failed += 1
	print("CHECK %s: %s %s" % [name, text, "PASS" if ok else "FAIL"])


# ---------------------------------------------------------------- the deal alone

func check_same() -> Dictionary:
	var again := TownScript.new()
	again.load_places()
	var bad := 0
	for i in seeds:
		if var_to_str(Deal.month(i + 1, again)) != var_to_str(months[i]):
			bad += 1
	return {"ok": bad == 0, "text": "seeds dealt twice=%d different the second time=%d" % [seeds, bad]}


func check_differ() -> Dictionary:
	var seen := {}
	var alike := 0
	for m: Dictionary in months:
		var c := m.duplicate()
		c.erase("seed")
		var h := var_to_str(c).hash()
		alike += 1 if seen.has(h) else 0
		seen[h] = true
	return {"ok": alike == 0, "text": "seeds=%d months that repeat another=%d" % [seeds, alike]}


## Every dealt thing lies on a row of its own type, once, and every dog can stand and walk where it is dealt.
func check_places() -> Dictionary:
	var notes := {}
	var dealt := 0
	var rows := {}
	for th: Dictionary in town.things:
		rows[th.id] = th
	for m: Dictionary in months:
		for s: Dictionary in m.stages:
			var seen := {}
			for list: String in ["dogs", "pack", "last", "troubles", "finds", "fish", "milk", "catnip", "loose"]:
				for e: Dictionary in s[list]:
					dealt += 1
					var th: Dictionary = rows.get(e.row, {})
					if th.is_empty():
						notes["%s: no row for %s" % [list, str(e)]] = true
						continue
					if seen.has(e.row):
						notes["%s: the row of %s is dealt twice on one day" % [list, th.type]] = true
					seen[e.row] = true
					if e.has("kind"):
						if not (th.kinds == "any" or String(e.kind)[0] in String(th.kinds)):
							notes["%s cannot hold a %s" % [th.name, e.kind]] = true
						for p: Vector2i in e.round:
							if not town.is_dog_ground(town.idx(p.x, p.y)):
								notes["%s walks where no dog can stand, at %d,%d" % [th.name, p.x, p.y]] = true
			for want: Array in [["finds", 3 if s.day < 3 else 0], ["pack", Deal.RULES.pack[s.day] if s.day < 3 else 0], ["fish", Deal.RULES.fish[s.day]], ["milk", 2], ["catnip", 1]]:
				if (s[want[0]] as Array).size() != int(want[1]):
					notes["%s has %d %s and wants %d, on some seed (first seen: %d)" % [s.name, s[want[0]].size(), want[0], want[1], m.seed] if not notes.has(str(s.name) + want[0]) else ""] = true
					notes[str(s.name) + want[0]] = true
	return {"ok": notes.is_empty(), "notes": notes.keys(), "text": "dealt things=%d faults=%d" % [dealt, notes.size()]}


## The dogs' numbers and the shared part of the month are the balance model's. Read from its files when they are here.
func check_numbers() -> Dictionary:
	var notes: Array = []
	for kind: String in Deal.KINDS:
		if int(Deal.RULES.dog_n[kind]) != int(M.DOG[kind].n):
			notes.append("%s is %d in the deal and %d in metrics.gd" % [kind, Deal.RULES.dog_n[kind], M.DOG[kind].n])
	var dir := balance_dir.path_join("")
	if not FileAccess.file_exists(dir + "deal.gd"):
		return {"ok": notes.is_empty(), "notes": notes, "text": "the balance model is not in this project: compared with metrics.gd only"}
	var rules := GDScript.new()
	rules.source_code = FileAccess.get_file_as_string(dir + "rules.gd")
	var model := GDScript.new()
	model.source_code = FileAccess.get_file_as_string(dir + "deal.gd").replace('const Rules := preload("res://balance/rules.gd")', "static var Rules: GDScript")
	if rules.reload() != OK or model.reload() != OK:
		return {"ok": false, "text": "the balance model does not compile"}
	model.set("Rules", rules)
	var text := ""
	for set_name: String in ["notes", "story", "tuned"]:
		var R: Dictionary = rules.call("named", set_name)
		var diff := 0
		for key: String in Deal.RULES:
			if R.has(key) and var_to_str(R[key]) != var_to_str(Deal.RULES[key]):
				diff += 1
				notes.append("rule set %s: %s is %s there and %s here" % [set_name, key, str(R[key]), str(Deal.RULES[key])])
		var off := 0
		for m: Dictionary in months:
			var b: Dictionary = model.call("deal", m.seed, R)
			var mine: Dictionary = Deal.month(m.seed, town, R) if diff > 0 else m
			var same: bool = b.mark == mine.mark and str(b.kitten_ways) == str(mine.kitten_ways) and b.last.weak == mine.stages[4].leader.weak and b.last.shrug == mine.stages[4].leader.shrug
			for d in 3:
				var a: Dictionary = b.days[d].leader
				var c: Dictionary = mine.stages[d + 1].leader
				same = same and a.weak == c.weak and a.shrug == c.shrug and a["trait"] == c["trait"] and b.days[d].wet == mine.stages[d + 1].wet
				for k in mini(3, mine.stages[d + 1].finds.size()):
					same = same and b.days[d].finds[k].id == mine.stages[d + 1].finds[k].id
			off += 0 if same else 1
		text += " | rule set %s: numbers that differ=%d months that differ=%d" % [set_name, diff, off]
		if off > 0 or (set_name != "tuned" and diff > 0):
			notes.append("FAULT the shared part of the month is not the same as in the balance model (%s)" % set_name)
	return {"ok": not notes.any(func(n: String) -> bool: return n.begins_with("FAULT") or " in metrics.gd" in n), "notes": notes, "text": "compared with the balance model" + text}


## A dog behind a shut gate is gate_plus higher than its kind is on that day, and no other dog is. Which rows are behind
## is measured here on the cat's graph (walking only, with this stage's doors against every gate open) and not by the deal's own walk.
func check_gated() -> Dictionary:
	_build_maps()
	var all := NavScript.new()
	all.build(town, {"push": Deal.RULES.shutter - 1})
	var h: Dictionary = town.things_of(["home"])[0]
	var lane := -1                                  # the lane nearest home
	for a in all.n:
		if all.n_class[a] == 0 and (lane < 0 or _off(all.n_cell[a], h) < _off(all.n_cell[lane], h)):
			lane = a
	var from := all.n_cell[lane]
	var free: PackedInt32Array = all.search([lane], {"forbid": NavScript.JUMP, "allow": NavScript.STEP}).dist
	var far := {}                                   # open doors -> the rows behind the shut ones
	for key: String in maps:
		var nv: NavScript = maps[key].nav
		var now: PackedInt32Array = nv.search([nv.base[from]], {"forbid": NavScript.JUMP, "allow": NavScript.STEP}).dist
		far[key] = {}
		for row: Dictionary in town.things_of(["dog", "pack", "last"]):
			var i := town.idx(row.x, row.z)
			if now[nv.base[i]] != free[all.base[i]]:
				far[key][row.id] = true
	var notes := {}
	var count := [0, 0]
	for m: Dictionary in months:
		for i in range(1, 5):
			var s: Dictionary = m.stages[i]
			for g: Dictionary in s.dogs + s.pack + s.last:
				var kind_n: int = Deal.RULES.dog_n[g.kind]
				if g.name != Deal.COLLAR and not g.kind in Deal.RULES.steady:
					kind_n = int(round(kind_n * float(Deal.RULES.day_scale[i - 1])))
				var back: bool = far[Deal.doors(s)].has(g.row)
				count[int(back)] += 1
				if g.n != kind_n + (2 if back else 0):
					notes["%s, %s %s is a %d and should be a %d%s" % [s.name, g.kind, g.name, g.n, kind_n + (2 if back else 0), ", behind a shut gate" if back else ""]] = true
	return {"ok": notes.is_empty() and count[1] > 0, "notes": notes.keys(), "text": "dogs behind a shut gate=%d others=%d with a wrong number=%d" % [count[1], count[0], notes.size()]}


func _off(i: int, h: Dictionary) -> float:
	return Vector2(i % town.w - int(h.x), i / town.w - int(h.z)).length()


## What was there yesterday is there today: the same dog on the same round, the same trouble on the same roof.
func check_stays() -> Dictionary:
	var bad := 0
	var kinds := 0
	for m: Dictionary in months:
		for i in range(2, 5):
			var a: Dictionary = m.stages[i - 1]
			var b: Dictionary = m.stages[i]
			for g: Dictionary in a.dogs:
				bad += 0 if b.dogs.any(func(h: Dictionary) -> bool: return h.row == g.row and h.kind == g.kind and h.n >= g.n and h.round == g.round) else 1
			for t: Dictionary in a.troubles:
				bad += 0 if t in b.troubles else 1
			for k in a.gates.size():
				bad += 1 if b.gates[k].open and not a.gates[k].open else 0
			bad += 1 if i < 4 and range(1, i).any(func(j: int) -> bool: return m.stages[j].leader.post == b.leader.post) else 0
		for i in range(2, 4):                       # the day's new kind is in every valley
			for p in town.places.size():
				if not town.things_of(["dog"], p).is_empty() and not m.stages[i].dogs.any(func(g: Dictionary) -> bool: return g.place == p and g.kind == Deal.NEW_KIND[i - 1]):
					kinds += 1
		bad += 0 if str(m.stages[0].dogs) == str(m.stages[4].dogs) and str(m.stages[0].leader) == str(m.stages[4].leader) else 1
	return {"ok": bad == 0 and kinds == 0, "text": "valleys without the day's new kind of dog=%d | dogs, troubles or gates that went back on yesterday, leaders that came back to a post, openings that are not the last day=%d" % [kinds, bad]}


# ---------------------------------------------------------------- the deal on the map

func map_for(s: Dictionary) -> Dictionary:       # the graph of this stage, with its doors open
	return maps[Deal.doors(s)]


func _build_maps() -> void:
	if not maps.is_empty():
		return
	for m: Dictionary in months:
		for s: Dictionary in m.stages:
			var g := Deal.doors(s)
			if maps.has(g):
				continue
			var t := TownScript.new()
			t.load_places()
			Deal.apply(t, s)
			t.things = town.things          # only the gates matter to the graph
			var nv := NavScript.new()
			nv.build(t)
			var h: Dictionary = town.things_of(["home"])[0]
			maps[g] = {"town": t, "nav": nv, "home": nv.node_at(h.x, h.z), "layers": [], "paths": {}}
			for layer in 3:                 # a second of walking off this layer counts for much more than one on it
				var c := PackedInt32Array()
				c.resize(nv.n)
				for a in nv.n:
					c[a] = 0 if nv.layer(a) == layer else 1500
				maps[g].layers.append(c)
	print("  graphs built: %d" % maps.size())


func near_nodes(mp: Dictionary, walk: Array, reach: float) -> PackedInt32Array:   # nodes this near a dog's round
	var nv: NavScript = mp.nav
	var out := PackedInt32Array()
	var box := Rect2i(walk[0], Vector2i.ZERO)
	for p: Vector2i in walk:
		box = box.expand(p)
	box = box.grow(int(ceil(reach)))
	for z in range(maxi(box.position.y, 0), mini(box.end.y + 1, town.d)):
		for x in range(maxi(box.position.x, 0), mini(box.end.x + 1, town.w)):
			for a: int in nv.nodes_at(town.idx(x, z)):
				if Deal.meets(walk, x, z, nv.n_y[a], reach, town):
					out.append(a)
	return out


func trouble_nodes(mp: Dictionary, t: Dictionary) -> PackedInt32Array:
	var nv: NavScript = mp.nav
	var out := PackedInt32Array()
	var grow := 2 if t.type == "pigeons" else 0
	for z in range(maxi(t.z - grow, 0), mini(t.z + t.d + grow, town.d)):
		for x in range(maxi(t.x - grow, 0), mini(t.x + t.w + grow, town.w)):
			for a: int in nv.nodes_at(town.idx(x, z)):
				if absi(nv.n_y[a] - int(t.y)) <= 1:
					out.append(a)
	return out


## The quickest way that keeps to one layer, with nothing dealt: the nodes of its path. The map alone decides it.
func way(mp: Dictionary, from: int, to: int, layer: int, fish := false) -> PackedInt32Array:
	var key := "%d %d %d %s" % [from, to, layer, fish]
	if not mp.paths.has(key):
		var r: Dictionary = mp.nav.search([from], {"cost": mp.layers[layer], "fish": fish})
		mp.paths[key] = mp.nav.path(r.prev, to) if r.dist[to] >= 0 else PackedInt32Array()
	return mp.paths[key]


func share(nv: NavScript, path: PackedInt32Array, layer: int) -> float:
	var on := 0
	for a in path:
		on += 1 if nv.layer(a) == layer else 0
	return float(on) / maxi(path.size(), 1)


## Where a stage's way leads: the leader's post, and on the last day the corner before the road, where the pack begins.
func post_node(mp: Dictionary, s: Dictionary) -> int:
	if s.day == 3:
		var c: Dictionary = town.things_of(["corner"])[0]
		return mp.nav.node_at(c.x, c.z)
	return mp.nav.base[town.idx(s.leader.x, s.leader.z)]


func flat(nv: NavScript, path: PackedInt32Array) -> Array:
	var out: Array = []
	for a in path:
		out.append_array([nv.n_cell[a] % town.w, nv.n_cell[a] / town.w, nv.n_y[a]])
	return out


## Ruling 9: with the fish, at most one open sleeping place is nearer than 12 seconds, another is far, and the
## near cat is another one on each played day. The way counts on time alone here, not on two troubles.
func check_posts() -> Dictionary:
	_build_maps()
	var notes := {}
	var bad := 0
	var months_bad := 0
	var gap := 999.0
	var used := {}
	for m: Dictionary in months:
		var nearest := {}
		for i in range(1, 4):
			var s: Dictionary = m.stages[i]
			var mp := map_for(s)
			var key := "day %d at the %s, doors open %s" % [i, s.leader.post, Deal.doors(s) if Deal.doors(s) != "" else "none"]
			if not used.has(key):
				var r: Dictionary = mp.nav.search([post_node(mp, s)], {"fish": true})
				var secs := {}
				for sl: Dictionary in town.things_of(["sleep"]):
					if sl.tag != ("kitten" if i == 1 else "old"):
						secs[sl.tag] = r.dist[mp.nav.base[town.idx(sl.x, sl.z)]] / 1000.0
				var by: Array = secs.values()
				by.sort()
				var ok: bool = by[0] >= 0.0 and by[1] >= NEAR 
				bad += 0 if ok else 1
				used[key] = secs.find_key(by[0])
				notes["%s: %s%s" % [key, str(secs), "" if ok else " <- two cats nearer than 12 seconds"]] = true
				gap = minf(gap, by[2] - by[0])
			nearest[used[key]] = true
		months_bad += 0 if nearest.size() == 3 else 1
	return {"ok": bad == 0 and months_bad == 0, "notes": notes.keys(), "text": "days and posts tried=%d wrong=%d, months where one cat is the near one twice=%d, the far cat is at least %.0f s further than the near one" % [used.size(), bad, months_bad, gap]}


## With watch_home, one of the day's own dogs looks across the quick way home on the second and third day.
## Measured on the graph with the sight of check_lib.gd, not with the deal's own table.
func check_watch() -> Dictionary:
	_build_maps()
	var eyes := {}
	var seen := [0, 0, 0]
	for m: Dictionary in months:
		for i in range(1, 4):
			var s: Dictionary = m.stages[i]
			var key := "%s %s" % [s.leader.post, Deal.doors(s)]
			if not eyes.has(key):
				eyes[key] = watchers(map_for(s), s)
			seen[i - 1] += 1 if s.dogs.any(func(g: Dictionary) -> bool: return "%s %s" % [g.name, g.kind] in eyes[key]) else 0
	return {"ok": not Deal.RULES.watch_home or (seen[1] == seeds and seen[2] == seeds), "text": "switch %s | days with a dog that looks across the quick way home: day 1=%d day 2=%d day 3=%d of %d" % ["on" if Deal.RULES.watch_home else "off", seen[0], seen[1], seen[2], seeds]}


## Every "row kind" that can look across the quick way with the fish from this post to the nearest open sleeping place.
func watchers(mp: Dictionary, s: Dictionary) -> Array:
	var lib: Object = load("res://levels/checks/check_lib.gd").new()
	lib.set("town", town)
	lib.set("nav", mp.nav)
	var r: Dictionary = mp.nav.search([post_node(mp, s)], {"fish": true})
	var to := -1
	for sl: Dictionary in town.things_of(["sleep"]):
		var a: int = mp.nav.base[town.idx(sl.x, sl.z)]
		if sl.tag != ("kitten" if int(s.day) == 0 else "old") and r.dist[a] >= 0 and (to < 0 or r.dist[a] < r.dist[to]):
			to = a
	var out: Array = []
	if to < 0:
		return out
	var path := Array(mp.nav.path(r.prev, to))
	for row: Dictionary in town.things_of(["dog"]):
		for kind: String in Deal.KINDS:
			if row.how == "sleep" or not (row.kinds == "any" or kind[0] in String(row.kinds)):
				continue
			var one := row.duplicate()
			one.kind = kind
			var hidden: PackedByteArray = lib.quiet_mask([one])
			if path.any(func(a: int) -> bool: return hidden[a] == 0):
				out.append("%s %s" % [row.name, kind])
	return out


## Ruling 11: at every gate the way that is clear this month is clear: an open door, no dog, or no roof trouble.
func check_clear() -> Dictionary:
	var bad := 0
	var count := {}
	for m: Dictionary in months:
		for i in range(1, 5):
			var s: Dictionary = m.stages[i]
			for g: Dictionary in s.gates:
				if i == 1 and g.clear != "":
					count[g.clear] = int(count.get(g.clear, 0)) + 1
				bad += 1 if g.clear == "door" and not g.open else 0
				bad += 1 if g.clear != m.stages[1].gates[s.gates.find(g)].clear else 0
				if g.clear == "ground":
					bad += s.dogs.filter(func(e: Dictionary) -> bool: return Deal.near_gate(e, g) and not Deal.GENTLE.has(e.name) and e.name != Deal.STOP_TWO).size()
				if g.clear == "roofs":              # nothing but the gate's toll, or another gate's
					bad += s.troubles.filter(func(e: Dictionary) -> bool: return Deal.near_gate(e, g) and not s.gates.any(func(o: Dictionary) -> bool: return o.toll == e.row)).size()
				bad += 1 if g.weight == Deal.OLD_DOOR and g.open != (i == 1) else 0
	return {"ok": bad == 0, "text": "clear ways that are held, or doors that are wrong=%d | clear over the seeds: %s" % [bad, str(count)]}


var _shut_nav: NavScript          # the graph with every gate shut


## The roof troubles on the ways over the tops from one side of a gate to the other, every gate shut: the way that keeps to the
## roofs, and the quickest.
func past(g: Dictionary) -> Array:
	if _shut_nav == null:
		_shut_nav = NavScript.new()
		_shut_nav.build(town)
	var nv := _shut_nav
	var side: int = town.w if g.tiles.has(int(g.tiles[0]) + 1) else 1
	var cost := PackedInt32Array()
	cost.resize(nv.n)
	for a in nv.n:
		cost[a] = 0 if nv.layer(a) == 2 else 1500
	var met := {}
	for opts: Dictionary in [{"cost": cost}, {}]:
		var r: Dictionary = nv.search([nv.base[int(g.tiles[0]) - side]], opts)
		for th: Dictionary in Deal.met_up(town.things_of(Deal.TROUBLES), flat(nv, nv.path(r.prev, nv.base[int(g.tiles[0]) + side]))):
			met[th.id] = th
	return met.values()


## The owner's playtest: "the platforming is almost free". On day 1 a crow, a cracked strip and the live wire or wet tin lie within
## 30 tiles of home, the quickest roof way costs something on every day, and so does the way over the tops past every shut gate.
func check_roofs() -> Dictionary:
	_build_maps()
	var home: Dictionary = town.things_of(["home"])[0]
	var near := func(e: Dictionary) -> bool: return Deal._box_gap(e, home.x, home.z) <= 30.0
	var tin := range(town.w * town.d).any(func(i: int) -> bool: return town.block_name(i) == "tin" and _off(i, home) <= 30.0)
	var tolls := {}
	for g: Dictionary in months[0].stages[1].gates:
		if not Deal._gates(1, town).any(func(e: Dictionary) -> bool: return e.hole and e.x == g.x and e.z == g.z):
			tolls["%d,%d" % [g.x, g.z]] = past(g).map(func(th: Dictionary) -> int: return th.id)
	var bad := {"home": 0, "gate": 0, "way": 0}
	var count := [0, 0, 0, 0]
	var most := 0
	var best := 0
	for m: Dictionary in months:
		var here: Array = m.stages[1].troubles.filter(near)
		var types: Array = here.map(func(e: Dictionary) -> String: return e.type)
		if not ("crow" in types and "tiles" in types and ("wire" in types or (m.stages[1].wet and tin))):
			bad.home += 1
		if here.size() > most:
			most = here.size()
			best = m.seed
		for i in range(1, 5):
			var s: Dictionary = m.stages[i]
			count[i - 1] += s.troubles.size()
			bad.way += 1 if trouble_of(m, i).roofs <= 0.0 else 0
			for g: Dictionary in s.gates:
				var on: Array = tolls.get("%d,%d" % [g.x, g.z], [])
				if not g.open and tolls.has("%d,%d" % [g.x, g.z]) and not s.troubles.any(func(e: Dictionary) -> bool: return e.row in on):
					bad.gate += 1
	return {"ok": bad.values().max() == 0, "text": "first days without a crow, a strip and a live wire or wet tin near home=%d | shut gates with a free roof way=%d | days with a free roof way to the leader=%d | troubles in the town: %s | most near home on day 1=%d, seed %d" % [
		bad.home, bad.gate, bad.way, str(count.map(func(n: int) -> String: return "%.1f" % (float(n) / seeds))), most, best]}


func _each_stage(f: Callable) -> Array:           # runs f(month, stage index) for every played stage on all cores
	_build_maps()
	work = []
	var n := seeds * 4
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(k: int) -> void:
		var r: Dictionary = f.call(months[k / 4], k % 4 + 1)
		r.k = k
		lock.lock()
		work.append(r)
		lock.unlock(), n))
	work.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.k < b.k)
	return work


## No way leads through a dog that never moves, or through one that sleeps: those tiles are shut.
func _shut(mp: Dictionary, dogs: Array, free: Array) -> PackedByteArray:
	var ok := PackedByteArray()
	ok.resize(mp.nav.n)
	ok.fill(1)
	for g: Dictionary in dogs:
		if g.how != "round":
			for a in near_nodes(mp, g.round, M.SMELL):
				ok[a] = 0
	for a: int in free:
		ok[a] = 1
	return ok


## From home to the leader, at least two ways are open, each with more than half its length on its own layer.
func check_ways() -> Dictionary:
	var res := _each_stage(func(m: Dictionary, i: int) -> Dictionary:
		var s: Dictionary = m.stages[i]
		var mp := map_for(s)
		var to := post_node(mp, s)
		var ok := _shut(mp, s.dogs + s.last, [mp.home, to])
		var open: Array = []
		for layer in 3:
			var r: Dictionary = mp.nav.search([mp.home], {"cost": mp.layers[layer], "ok": ok})
			if r.dist[to] >= 0 and share(mp.nav, mp.nav.path(r.prev, to), layer) > 0.5:
				open.append(LAYERS[layer])
		return {"open": open, "post": s.leader.post, "seed": m.seed, "i": i})
	var notes := {}
	var bad := 0
	var count := {}
	for r: Dictionary in res:
		var key := "+".join(r.open) if not r.open.is_empty() else "none"
		count[key] = int(count.get(key, 0)) + 1
		if r.open.size() < 2:
			bad += 1
			notes["%s, the leader at the %s: only %s is open (seen first on seed %d)" % [Deal.STAGES[r.i], r.post, key, r.seed] if not notes.has(r.post + key) else r.post + key] = true
			notes[r.post + key] = true
	return {"ok": bad == 0, "notes": notes.keys(), "text": "stages=%d with fewer than two ways=%d | open: %s" % [res.size(), bad, str(count)]}


## With the pack out, the fish can be carried to every open sleeping place but one at the worst.
func check_fish() -> Dictionary:
	var worst := 9
	var bad := 0
	var by := {}
	for r: Dictionary in _each_stage(func(m: Dictionary, i: int) -> Dictionary:
		var s: Dictionary = m.stages[i]
		if i == 4:
			return {"n": 3, "miss": []}
		var mp := map_for(s)
		var from := post_node(mp, s)
		var got: Dictionary = mp.nav.search([from], {"fish": true, "ok": _shut(mp, s.dogs + s.pack, [from])})
		var miss: Array = []
		for sl: Dictionary in town.things_of(["sleep"]):
			if sl.tag != ("kitten" if s.day == 0 else "old") and got.dist[mp.nav.base[town.idx(sl.x, sl.z)]] < 0:
				miss.append("%s from the %s" % [sl.tag, s.leader.post])
		return {"n": 3 - miss.size(), "miss": miss}):
		worst = mini(worst, r.n)
		bad += 1 if r.n < 2 else 0
		for w: String in r.miss:
			by[w] = int(by.get(w, 0)) + 1
	return {"ok": bad == 0, "text": "fewest sleeping places in reach with the fish=%d of 3, days with fewer than 2=%d | shut off: %s" % [worst, bad, str(by)]}


## The measure of a stage: the numbers of the dogs met on the quickest ground way, and the seconds the roof
## troubles cost on the quickest roof way. The ways come from the graph here, not from the deal's table.
func trouble_of(m: Dictionary, i: int) -> Dictionary:
	var s: Dictionary = m.stages[i]
	var mp := map_for(s)
	var to := post_node(mp, s)
	var dogs: Array = Deal.met(s.dogs + s.last, flat(mp.nav, way(mp, mp.home, to, 0)), town)
	var up: Array = Deal.met_up(s.troubles, flat(mp.nav, way(mp, mp.home, to, 2)))
	var out := {"ground": 0, "met": dogs.size(), "roofs": 0.0}
	for g: Dictionary in dogs:
		out.ground += int(g.n)
	for t: Dictionary in up:
		out.roofs += float(Deal.TROUBLE_WAIT[t.type])
	if out.ground != s.load.ground or out.roofs != s.load.roofs:
		stale += 1
	return out


func check_ramp() -> Dictionary:
	_build_maps()
	var sums := [[], [], [], [], []]
	var bad := 0
	var bad_g := 0
	var bad_r := 0
	for m: Dictionary in months:
		var row: Array = []
		for i in range(1, 5):
			row.append(trouble_of(m, i))
			sums[i].append(row[i - 1])
		for i in range(1, 4):
			var g: bool = row[i].ground > row[i - 1].ground
			var r: bool = row[i].roofs > row[i - 1].roofs
			bad_g += 0 if g else 1
			bad_r += 0 if r else 1
			bad += 0 if g and r else 1
	var text := ""
	for i in range(1, 5):
		var n: float = sums[i].size()
		var a := [0.0, 0.0, 0.0]
		for r: Dictionary in sums[i]:
			a[0] += r.ground / n
			a[1] += r.met / n
			a[2] += r.roofs / n
		text += " | %s: numbers met on the ground=%.1f (%.1f dogs) seconds lost on the roofs=%.1f" % [Deal.STAGES[i], a[0], a[1], a[2]]
	return {"ok": bad == 0 and stale == 0, "notes": ["the table deal/ways.gd is older than the map (%d stages): run levels/deal/make_ways.gd" % stale] if stale > 0 else [],
		"text": "steps from one stage to the next=%d not harder on the ground=%d not harder on the roofs=%d%s" % [seeds * 3, bad_g, bad_r, text]}


## The quickest way when every dog and trouble costs its wait: does one way win on more than half the seeds?
func check_quickest() -> Dictionary:
	var by := {}
	var total := {}
	for r: Dictionary in _each_stage(func(m: Dictionary, i: int) -> Dictionary:
		var s: Dictionary = m.stages[i]
		var mp := map_for(s)
		var nv: NavScript = mp.nav
		var cost := PackedInt32Array()
		cost.resize(nv.n)
		for g: Dictionary in s.dogs + s.last:
			for a in near_nodes(mp, g.round, Deal.MEET):
				cost[a] += int(WAIT[g.kind] * 1000.0 / (2.0 * Deal.MEET))     # crossing its round costs the whole wait
		for t: Dictionary in s.troubles:
			for a in trouble_nodes(mp, t):
				cost[a] += int(Deal.TROUBLE_WAIT[t.type] * 1000.0 / maxf(mini(t.w, t.d), 1.0))
		if s.wet:
			for a in nv.n:
				if town.block_name(nv.n_cell[a]) == "tin":
					cost[a] += int(WET_TIN * 1000.0)
		var to := post_node(mp, s)
		var r: Dictionary = nv.search([mp.home], {"cost": cost})
		return {"i": i, "post": s.leader.post, "way": name_of(nv, nv.path(r.prev, to))}):
		for key: String in ["%s, all posts" % Deal.STAGES[r.i], "%s, the %s" % [Deal.STAGES[r.i], r.post]]:
			if not by.has(key):
				by[key] = {}
			by[key][r.way] = int(by[key].get(r.way, 0)) + 1
			total[key] = int(total.get(key, 0)) + 1
	var bad := 0
	var notes: Array = []
	for key: String in by:
		var best := ""
		for w: String in by[key]:
			if best == "" or by[key][w] > by[key][best]:
				best = w
		var part: float = float(by[key][best]) / total[key]
		if part > 0.5 and key.ends_with("all posts"):     # a post that is near home has fewer ways: printed, and not a failure
			bad += 1
		notes.append("%s: %d ways are quickest on some seed; the commonest on %d%%: %s" % [key, by[key].size(), int(part * 100), best])
	return {"ok": bad == 0, "notes": notes, "text": "stages=4 where one way wins on more than half the seeds=%d" % bad}


## A way's name: through each place, the lane or the roofs of the row where most of it runs.
func name_of(nv: NavScript, path: PackedInt32Array) -> String:
	var out: Array = []
	var count := {}
	var place := -1
	for a in path + PackedInt32Array([-1]):
		var p: int = town.place_of[nv.n_cell[a]] if a >= 0 else -2
		if p != place:
			if not count.is_empty():
				var best := ""
				for k: String in count:
					if best == "" or count[k] > count[best]:
						best = k
				out.append("%s: %s" % [town.places[place].id, best])
			count = {}
			place = p
		if a >= 0:
			var k: String = "%s of the %s" % [LAYERS[nv.layer(a)], {0: "quay", 6: "middle lane", 12: "top lane"}.get(int(town.ground[nv.n_cell[a]]) / 6 * 6, "hill")]
			count[k] = int(count.get(k, 0)) + 1
	return ", ".join(out)
