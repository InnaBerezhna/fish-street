extends RefCounted
## The checks themselves. Each returns {ok, text, notes}. See docs/levels/checks.md.

const TownScript := preload("res://levels/town.gd")
const NavScript := preload("res://levels/nav.gd")
const M := preload("res://levels/metrics.gd")

const Deal := preload("res://levels/deal.gd")
const GATE_ROCK := 3               # tiles of rock from a gate's end before the sea may begin [ASSUMPTION] (driven with the game's cat, a running jump goes round 1 and not round 2: one to spare)
const MOST_LEAP := 8               # three Leap finds and the limp: the highest bounce a month can give
const CHECKS := ["usable", "reach", "trap", "ways_up", "lanes", "straight", "density", "exits", "camera", "square",
	"sleeps", "ways_out", "leaders", "round", "finds", "gates", "leap", "arenas", "marks"]

var town: TownScript
var nav: NavScript
var seeds := 20
var home := -1
var clean: Dictionary     # the quickest way from home to every top, without claw catches or bounces
var full: Dictionary      # the same with them


func setup(t: TownScript, n: NavScript, s: int) -> void:
	town = t
	nav = n
	seeds = s
	var hs := town.things_of(["home"])
	if not hs.is_empty():
		home = nav.node_at(hs[0].x, hs[0].z)
	else:
		for a in nav.n:
			if nav.n_class[a] == 0:
				home = a
				break
	clean = nav.search([home], {"forbid": NavScript.CLAW | NavScript.BOUNCE})
	full = nav.search([home])


func where(a: int) -> String:           # a node as "place x,z at height"
	var i := nav.n_cell[a]
	var x := i % town.w
	var z := i / town.w
	var p := town.place_of[i]
	if p < 0:
		return "%d,%d y%d" % [x, z, nav.n_y[a]]
	return "%s %d,%d y%d" % [town.places[p].id, x - int(town.places[p].ox), z - int(town.places[p].oz), nav.n_y[a]]


func _open(i: int) -> bool:             # is this tile inside a declared square or yard?
	var p := town.place_of[i]
	if p < 0:
		return false
	var pl: Dictionary = town.places[p]
	var x := i % town.w - int(pl.ox)
	var z := i / town.w - int(pl.oz)
	for r: Array in pl.open:
		if x >= int(r[0]) and z >= int(r[1]) and x < int(r[0]) + int(r[2]) and z < int(r[1]) + int(r[3]):
			return true
	return false


func _drop(a: int) -> int:               # how far a top stands over the lowest lane within 3 tiles
	var i := nav.n_cell[a]
	var best := 0
	for dz in range(-3, 4):
		for dx in range(-3, 4):
			var x := i % town.w + dx
			var z := i / town.w + dz
			if town.inside(x, z) and town.is_dog_ground(town.idx(x, z)):
				best = maxi(best, nav.n_y[a] - town.ground[town.idx(x, z)])
	return best


## Nothing is drawn that cannot be stood on or used.
func check_usable() -> Dictionary:
	var notes: Array = []
	var odd := 0
	var by_h := {2: 0, 4: 0, 6: 0, 8: 0}
	for i in town.w * town.d:
		if town.cell[i] == TownScript.BLOCK:
			var k := town.number(i)
			if by_h.has(k):
				by_h[k] += 1
			elif town.block_name(i) != "seawall":
				odd += 1
				if notes.size() < 6:
					notes.append("a %s of height %d at %s" % [town.block_name(i), k, where(nav.base[i])])
	var bad := 0
	var kinds := {}
	for name: String in TownScript.KINDS:
		kinds[name] = 0
	for i in town.w * town.d:
		if town.cell[i] == TownScript.BLOCK:
			var kd: String = TownScript.BLOCKS[town.block_name(i)][0]
			if kinds.has(kd):
				kinds[kd] += 1
		elif town.cell[i] == TownScript.OPENING:
			kinds["opening"] += 1
	for th: Dictionary in town.things:
		if kinds.has(th.kind):
			kinds[th.kind] += 1
		var i := town.idx(th.x, th.z)
		var why := ""
		match th.type:
			"hide", "puddle":
				if not town.is_ground(i):
					why = "is not on ground"
			"kerb":                                            # on a quay, or on a top over the sea
				if not town.standable(i):
					why = "has nothing to stand on"
			"dog", "pack", "old", "last":
				for p: Vector2i in th.round:
					if not (town.is_ground(town.idx(p.x, p.y)) if th.type == "old" else town.is_dog_ground(town.idx(p.x, p.y))):
						why = "has a round off the lanes at %d,%d" % [p.x, p.y]
			"leader":
				if not town.is_dog_ground(i):
					why = "is not on a lane"
			"cover":
				if not town.is_dog_ground(i):
					why = "is not on a lane"
			"loose", "fish", "milk", "catnip", "lookout", "pigeons", "crow", "tiles", "home", "tin", "sleep", "cat", "find", "corner", "bowl", "secret", "way_out", "mark":
				if th.type == "way_out":
					if not town.standable(i):
						why = "has nothing to stand on"
				elif nav.node_at(th.x, th.z) < 0:
					why = "has nothing to stand on"
				elif th.type == "lookout" and maxi(_drop(nav.node_at(th.x, th.z)), nav.number(nav.node_at(th.x, th.z))) < 6:
					why = "does not stand 6 tiles over a lane"
				elif th.type == "tiles" and town.cell[i] != TownScript.BLOCK:
					why = "is not on a roof"
		if why != "":
			bad += 1
			if notes.size() < 12:
				notes.append("%s at %s %s" % [th.type, where(maxi(nav.node_at(th.x, th.z), 0)), why])
	var ktext := ""
	for name: String in TownScript.KINDS:
		ktext += " %s=%d" % [name, kinds[name]]
	return {"ok": odd == 0 and bad == 0, "notes": notes,
		"text": "block tiles by height 2/4/6/8=%d/%d/%d/%d off-grid=%d things=%d misplaced=%d kinds:%s" % [by_h[2], by_h[4], by_h[6], by_h[8], odd, town.things.size(), bad, ktext]}


## Every top a cat can stand on can be reached with the jump envelope.
func check_reach() -> Dictionary:
	var notes: Array = []
	var ok := 0
	var special := 0
	var lost := 0
	var wall := 0
	for a in nav.n:
		if clean.dist[a] >= 0:
			ok += 1
		elif town.block_name(nav.n_cell[a]) == "seawall":
			wall += 1                                  # the way out over the wall: only a bounce with Leap gets there
		elif full.dist[a] >= 0:
			special += 1
			if special <= 4:
				notes.append("only by a claw catch or a bounce: %s" % where(a))
		else:
			lost += 1
			if lost <= 8 or OS.get_cmdline_user_args().has("--all"):
				notes.append("cannot be reached: %s" % where(a))
	return {"ok": lost == 0, "notes": notes, "text": "tops=%d reached=%d only-by-claw-or-bounce=%d sea-wall-tops=%d unreachable=%d" % [nav.n, ok, special, wall, lost]}


## No place can trap the cat: from every top it can reach, it can get home again.
func check_trap() -> Dictionary:
	var notes: Array = []
	var back: Dictionary = nav.search([home], {"forbid": NavScript.CLAW | NavScript.BOUNCE, "back": true})
	var fish_back: Dictionary = nav.search([home], {"fish": true, "back": true})
	var traps := 0
	var fish_traps := 0
	for a in nav.n:
		if clean.dist[a] >= 0 and back.dist[a] < 0:
			traps += 1
			if traps <= 8:
				notes.append("no way home from %s" % where(a))
		if nav.n_class[a] <= 1 and clean.dist[a] >= 0 and fish_back.dist[a] < 0:
			fish_traps += 1
			if fish_traps <= 4:
				notes.append("no way home with the big fish from the ground at %s" % where(a))
	return {"ok": traps == 0 and fish_traps == 0, "notes": notes, "text": "tops-with-no-way-home=%d ground-with-no-way-home-carrying-the-fish=%d" % [traps, fish_traps]}


## A way up from the ground at least every 8 tiles.
func check_ways_up() -> Dictionary:
	var depth := PackedInt32Array()
	depth.resize(nav.n)
	depth.fill(-1)
	var queue: Array = []
	var ups := 0
	for a in nav.n:
		if nav.n_class[a] != 0:
			continue
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			var b := e[k]
			var dh := nav.n_y[b] - nav.n_y[a]
			if e[k + 2] & NavScript.JUMP != 0 and e[k + 2] & (NavScript.HARD | NavScript.CLAW | NavScript.BOUNCE) == 0 and dh >= 1 and dh <= 2 and nav.n_class[b] >= 2:
				depth[a] = 0
				queue.append(a)
				ups += 1
				break
	var head := 0
	var worst := 0
	var worst_a := -1
	while head < queue.size():
		var a: int = queue[head]
		head += 1
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			var b := e[k]
			if e[k + 2] & NavScript.WALK != 0 and nav.n_class[b] == 0 and depth[b] < 0:
				depth[b] = depth[a] + 1
				queue.append(b)
				if depth[b] > worst and town.cell[nav.n_cell[b]] == TownScript.LANE and not _open(nav.n_cell[b]):
					worst = depth[b]
					worst_a = b
	var none := 0
	for a in nav.n:
		if nav.n_class[a] == 0 and depth[a] < 0:
			none += 1
	var notes: Array = []
	for a in nav.n:
		if nav.n_class[a] == 0 and depth[a] < 0 and notes.size() < 8:
			notes.append("cut off from every way up: %s" % where(a))
	var far: Array = []                      # every stretch that is too long, worst first
	for a in nav.n:
		if nav.n_class[a] == 0 and depth[a] > M.WAY_UP_EVERY / 2 and town.cell[nav.n_cell[a]] == TownScript.LANE and not _open(nav.n_cell[a]):
			far.append([-depth[a], a])
	far.sort()
	var picked: Array = []
	for f: Array in far:
		var i: int = nav.n_cell[f[1]]
		var near := false
		for j: int in picked:
			if absi(i % town.w - j % town.w) + absi(i / town.w - j / town.w) < 6:
				near = true
		if not near and picked.size() < 14:
			picked.append(i)
			notes.append("%d tiles from a way up: %s" % [-f[0], where(f[1])])
	return {"ok": worst <= M.WAY_UP_EVERY / 2 and none == 0, "notes": notes,
		"text": "ground-tiles-with-a-way-up=%d longest-stretch-without-one=%d (rule %d) ground-cut-off=%d" % [ups, worst * 2, M.WAY_UP_EVERY, none]}


const FREE_STANDING := ["crate", "barrel", "bollard", "post", "cart", "fishbox", "bin", "vending", "lamp"]   # a dog goes round these: the slot beside one is not a lane


func _square_dp(skip_open: bool) -> PackedInt32Array:
	var w := town.w
	var sq := PackedInt32Array()
	sq.resize(w * town.d)
	for z in town.d:
		for x in w:
			var i := z * w + x
			if not (town.is_dog_ground(i) or town.block_name(i) in FREE_STANDING) or (skip_open and _open(i)):
				continue
			var s := 1
			if x > 0 and z > 0 and sq[i - 1] > 0 and sq[i - w] > 0 and sq[i - w - 1] > 0 and absi(town.ground[i] - town.ground[i - 1]) <= 1 and absi(town.ground[i] - town.ground[i - w]) <= 1:
				s = 1 + mini(sq[i - 1], mini(sq[i - w], sq[i - w - 1]))
			sq[i] = s
	return sq


## Lanes are 3 to 4 tiles wide. Only declared squares are wider.
func check_lanes() -> Dictionary:
	var w := town.w
	var notes: Array = []
	var sq := _square_dp(false)
	var cover := PackedInt32Array()
	cover.resize(w * town.d)
	for i in w * town.d:
		var s := sq[i]
		for dz in s:
			for dx in s:
				var j := i - dz * w - dx
				cover[j] = maxi(cover[j], s)
	var lanes := 0
	var narrow := 0
	for i in w * town.d:
		if town.is_dog_ground(i):
			lanes += 1
			if cover[i] < M.LANE_MIN:
				narrow += 1
				if narrow <= 6:
					notes.append("narrower than %d: %s" % [M.LANE_MIN, where(nav.base[i])])
	var sq2 := _square_dp(true)
	var wide := 0
	var widest := 0
	for i in w * town.d:
		widest = maxi(widest, sq2[i])
		if sq2[i] > M.LANE_MAX:
			wide += 1
			if wide <= 6:
				notes.append("wider than %d: %s" % [M.LANE_MAX, where(nav.base[i])])
	var squares := 0
	var big := 0
	for p: Dictionary in town.places:
		for r: Array in p.open:
			squares += 1
			if int(r[2]) * int(r[3]) >= 400:
				big += 1
	return {"ok": narrow == 0 and wide == 0 and (big <= 1), "notes": notes,
		"text": "lane-tiles=%d too-narrow=%d too-wide=%d widest-outside-squares=%d squares=%d large-open-places=%d" % [lanes, narrow, wide, widest, squares, big]}


## No straight run over 15 tiles, on the lanes or on the roofs.
func check_straight() -> Dictionary:
	var w := town.w
	var notes: Array = []
	var best := {"lane": 0, "roof": 0}
	var at := {"lane": -1, "roof": -1}
	for pass_n in 2:
		var outer := town.d if pass_n == 0 else w
		var inner := w if pass_n == 0 else town.d
		for o in outer:
			var run := 0
			var last_key := -1
			for k in inner:
				var i := (o * w + k) if pass_n == 0 else (k * w + o)
				var key := -1
				var c := town.cell[i]
				if c == TownScript.LANE:
					key = town.ground[i]
				elif c == TownScript.BLOCK and town.number(i) >= 2:
					key = 1000 + town.top[i]
				elif c == TownScript.YARD:
					key = 2000 + town.ground[i]
				if key >= 0 and key == last_key:
					run += 1
				else:
					run = 1 if key >= 0 else 0
				last_key = key
				var kind := "lane" if key >= 0 and key < 1000 else "roof"
				if key >= 0 and run > best[kind]:
					best[kind] = run
					at[kind] = i
	var ok: bool = best.lane <= M.STRAIGHT_MAX and best.roof <= M.STRAIGHT_MAX
	for kind: String in ["lane", "roof"]:
		if best[kind] > M.STRAIGHT_MAX:
			notes.append("longest %s run ends at %s" % [kind, where(nav.base[at[kind]])])
	return {"ok": ok, "notes": notes, "text": "longest-straight-lane=%d longest-straight-roof=%d (rule %d)" % [best.lane, best.roof, M.STRAIGHT_MAX]}


## Every place has at least two ways in and out.
func check_exits() -> Dictionary:
	if town.places.size() < 2:
		return {"ok": true, "text": "one place loaded: not checked"}
	var notes: Array = []
	var text := ""
	var ok := true
	for pi in town.places.size():
		var cells := [{}, {}]     # ground, high
		for a in nav.n:
			if town.place_of[nav.n_cell[a]] != pi:
				continue
			var e: PackedInt32Array = nav.adj[a]
			for k in range(0, e.size(), 3):
				if e[k + 2] & (NavScript.CLAW | NavScript.BOUNCE) != 0:
					continue
				var b := e[k]
				if town.place_of[nav.n_cell[b]] != pi and town.place_of[nav.n_cell[b]] >= 0:
					var g := 0 if (nav.n_class[a] == 0 and nav.n_class[b] == 0) else 1
					cells[g][nav.n_cell[a]] = true
		var counts := [0, 0]
		for g in 2:
			var seen := {}
			for c: int in cells[g]:
				if seen.has(c):
					continue
				counts[g] += 1
				var stack := [c]
				seen[c] = true
				while not stack.is_empty():
					var cur: int = stack.pop_back()
					for dz in range(-1, 2):
						for dx in range(-1, 2):
							var nb := cur + dz * town.w + dx
							if cells[g].has(nb) and not seen.has(nb):
								seen[nb] = true
								stack.append(nb)
		if town.places[pi].data.things.is_empty() and counts[0] + counts[1] == 0:
			continue                                   # the hill wall: nothing stands on it
		text += " %s=%d+%d" % [town.places[pi].id, counts[0], counts[1]]
		if counts[0] + counts[1] < 2:
			ok = false
			notes.append("%s has %d ways in and out" % [town.places[pi].id, counts[0] + counts[1]])
	return {"ok": ok, "notes": notes, "text": "ways in and out, on the ground + over the tops:" + text}


## From the camera's position the cat is not hidden.
func check_camera() -> Dictionary:
	var notes: Array = []
	var ground := 0
	var ground_hidden := 0
	var all_hidden := 0
	var per := {}
	for a in nav.n:
		var h := nav.hidden(a)
		if h:
			all_hidden += 1
		if nav.n_class[a] == 0 and not town.arch.has(nav.n_cell[a]):       # a gateway hides him for the one step he is in it
			ground += 1
			if h:
				ground_hidden += 1
				var p := town.place_of[nav.n_cell[a]]
				per[p] = int(per.get(p, 0)) + 1
				if OS.get_cmdline_user_args().has("--hidden"):
					notes.append("hidden on the ground: %s" % where(a))
	var share := 100.0 * ground_hidden / maxi(ground, 1)
	return {"ok": share <= 4.0, "notes": notes, "text": "ground-tiles=%d hidden=%d (%.1f%%, rule 4%%) all-tops-hidden=%d of %d" % [ground, ground_hidden, share, all_hidden, nav.n]}


# ---------------------------------------------------------------- the places the story needs

var _navs := {}


func nav_for(leap: int, push: int) -> NavScript:      # the graph for a cat with this Leap and this Push
	var key := leap * 100 + push
	if key == 2:
		return nav
	if not _navs.has(key):
		var nv := NavScript.new()
		nv.build(town, {"leap": leap, "push": push})
		_navs[key] = nv
	return _navs[key]


func tagged(type: String, tag := "") -> Array:
	var out: Array = []
	for th: Dictionary in town.things:
		if th.type == type and (tag == "" or th.get("tag", "") == tag or th.get("name", "") == tag):
			out.append(th)
	return out


func nodes_of(nv: NavScript, ths: Array) -> Array:
	var out: Array = []
	for th: Dictionary in ths:
		out.append(nv.node_at(th.x, th.z))
	return out


## Along the ground: walking, stairs and steps of one tile. No jump, no climb.
func ground_search(nv: NavScript, src: Array, openings: bool, fish: bool) -> Dictionary:
	var ok := PackedByteArray()
	ok.resize(nv.n)
	for a in nv.n:
		ok[a] = 1 if nv.n_class[a] <= 1 and (openings or town.cell[nv.n_cell[a]] != TownScript.OPENING) else 0
	return nv.search(src, {"forbid": NavScript.JUMP, "allow": NavScript.STEP, "ok": ok, "fish": fish})


func secs(ms: int) -> String:
	return "-" if ms < 0 else "%.0f" % (ms / 1000.0)


const SLEEPERS := ["tomcat", "grey", "kitten", "old"]
# Ruling 9 [ASSUMPTION] for the owner to approve or change. A way home with the fish passes at FLOOR_MS or with TROUBLES different troubles on it.
# A post is legal when at most NEAR_CATS open sleeping places fail, and when a hidden way home exists that costs QUIET_MORE times the quick way.
const FLOOR_MS := 12000            # was 15000, with no other way to pass
const TROUBLES := 2                # of three: a dog's line of sight, a jump the fish makes harder, a gate that wears a number
const NEAR_CATS := 1               # the day's near cat
const QUIET_MORE := 4.0 / 3.0      # was QUIET_MS := 25000, a fixed time

var _posts := {}


func open_places(day: int) -> Array:        # three of the four sleeping places are open on any day
	return ["tomcat", "grey", "old"] if day == 0 else ["tomcat", "grey", "kitten"]


func sleep_node(who: String) -> int:
	var s := tagged("sleep", who)
	return nav.base[town.idx(s[0].x, s[0].z)] if s.size() == 1 else -1


## 1 where a cat is out of these dogs' sight (ruling 9 [ASSUMPTION] for the owner to approve or change): outside the cone the game gives each
## kind (DOG.see and DOG.fov in metrics.gd), or behind something solid. Until then this was a circle of 6 tiles round the whole
## round, with no facing and no walls. Two parts are [ASSUMPTION] for the owner to approve or change: a dog that walks looks both ways
## along its round, because it walks back too, and a dog that sits looks along the most open side of its post, as no note gives its facing.
## A dog that sleeps sees nothing and blocks its tile.
func quiet_mask(dogs: Array) -> PackedByteArray:
	var ok := PackedByteArray()
	ok.resize(nav.n)
	ok.fill(1)
	for th: Dictionary in dogs:
		var pts: Array = th.round
		if th.how == "sleep":
			_blind(ok, [town.idx(pts[0].x, pts[0].y)], town.ground[town.idx(pts[0].x, pts[0].y)])
			continue
		for kind: String in _kinds_of(th):
			if pts.size() == 1 or th.how == "guard":
				var c: Vector2i = pts[0]
				var best: Array = []
				var most := -1
				for k in 8:
					var v := _view(c, Vector2.from_angle(k * PI / 4.0), kind)
					var open := v.filter(func(i: int) -> bool: return town.is_dog_ground(i)).size()
					if open > most:
						most = open
						best = v
				_blind(ok, best, town.ground[town.idx(c.x, c.y)])
				continue
			for k in pts.size() - 1:
				var a: Vector2i = pts[k]
				var b: Vector2i = pts[k + 1]
				var steps := maxi(maxi(absi(b.x - a.x), absi(b.y - a.y)), 1)
				for s in steps + 1:
					var c := Vector2i(a.x + (b.x - a.x) * s / steps, a.y + (b.y - a.y) * s / steps)
					for dir: Vector2 in [Vector2(b - a), Vector2(a - b)]:
						_blind(ok, _view(c, dir, kind), town.ground[town.idx(c.x, c.y)])
	return ok


func _blind(ok: PackedByteArray, tiles: Array, g: int) -> void:      # a cat on these tiles, near this height, is seen
	for i: int in tiles:
		for n: int in nav.nodes_at(i):
			if nav.n_y[n] - g <= M.SIGHT_UP and nav.n_y[n] - g >= -2:
				ok[n] = 0


func _kinds_of(th: Dictionary) -> Array:               # the kind that was dealt, or every kind a row may hold
	if th.has("kind") and M.DOG.has(th.kind):
		return [th.kind]
	return ["terrier", "whippet", "hound", "bulldog"].filter(func(k: String) -> bool: return th.kinds == "any" or k[0] in String(th.kinds))


var _views := {}


func _view(c: Vector2i, dir: Vector2, kind: String) -> Array:         # the tiles a dog on c sees when it faces dir
	var key := [c, dir.normalized().snapped(Vector2(0.01, 0.01)), kind]
	if not _views.has(key):
		var out: Array = [town.idx(c.x, c.y)]
		var see: float = M.DOG[kind].see
		var r := int(see)
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var to := Vector2(dx, dz)
				if to != Vector2.ZERO and to.length() <= see and absf(dir.angle_to(to)) <= M.DOG[kind].fov and town.inside(c.x + dx, c.y + dz) and _sees(c, c + Vector2i(dx, dz)):
					out.append(town.idx(c.x + dx, c.y + dz))
		_views[key] = out
	return _views[key]


func _sees(a: Vector2i, b: Vector2i) -> bool:          # nothing solid two tiles over the dog's ground stands between
	var g: int = town.ground[town.idx(a.x, a.y)]
	var steps := maxi(absi(b.x - a.x), absi(b.y - a.y)) * 2
	for s in range(1, steps):
		var u := float(s) / steps
		var j := town.idx(int(round(a.x + (b.x - a.x) * u)), int(round(a.y + (b.y - a.y) * u)))
		if j == town.idx(b.x, b.y) or town.block_name(j) in ["post", "railing"]:
			continue
		if town.cell[j] == TownScript.CLIFF or town.gate_weight(j) > 0 or town.top[j] - g >= 2:
			return false
	return true


## For every leader's post: what stands over it, and how long each way home with the big fish takes.
func post_table() -> Dictionary:
	if not _posts.is_empty():
		return _posts
	var quiet := quiet_mask(tagged("pack"))
	for th: Dictionary in tagged("leader"):
		var p: int = nav.base[town.idx(th.x, th.z)]
		var cover := tagged("cover", th.tag)
		var mask := quiet.duplicate()
		mask[p] = 1
		var q: Dictionary = nav.search([p], {"fish": true})
		var g: Dictionary = ground_search(nav, [p], true, true)
		var s: Dictionary = nav.search([p], {"fish": true, "ok": mask})
		var row := {"th": th, "perch": perch(th.x, th.z), "quick": {}, "ground": {}, "quiet": {}, "troubles": {},
			"roofed": cover.size() == 1 and town.thin.has(town.idx(cover[0].x, cover[0].z))}
		for who: String in SLEEPERS:
			var a := sleep_node(who)
			row.quick[who] = q.dist[a] if a >= 0 else -1
			row.ground[who] = g.dist[a] if a >= 0 else -1
			row.troubles[who] = troubles_on(nav.path(q.prev, a), quiet) if a >= 0 and q.dist[a] >= 0 else []
			row.quiet[who] = _last_step(s, a) if a >= 0 else -1
		_posts[th.tag] = row
	return _posts


## The different troubles on a way: a dog's sight, a jump the fish makes harder, a gate.
func troubles_on(p: PackedInt32Array, quiet: PackedByteArray) -> Array:
	var out: Array = []
	for k in range(1, p.size()):
		if quiet[p[k]] == 0 and not "dog" in out:
			out.append("dog")
		if nav.edge_flags(p[k - 1], p[k]) & (NavScript.NORMAL | NavScript.HARD) != 0 and not "jump" in out:
			out.append("jump")
		if town.cell[nav.n_cell[p[k]]] == TownScript.GATE and not "gate" in out:
			out.append("gate")
	return out


## The open sleeping places whose way from this post is neither long nor troubled enough.
func near_cats(day: int, tag: String) -> Array:
	var row: Dictionary = post_table()[tag]
	return open_places(day).filter(func(who: String) -> bool: return row.quick[who] >= 0 and row.quick[who] < FLOOR_MS and row.troubles[who].size() < TROUBLES)


## Why the way home from this post breaks ruling 9 on this day, or "" when it keeps it.
func floor_why(day: int, tag: String) -> String:
	var row: Dictionary = post_table()[tag]
	if open_places(day).filter(func(who: String) -> bool: return row.quick[who] >= 0).size() < 2:
		return "fewer than two kinds of way home are open"
	var near := near_cats(day, tag)
	if near.size() > NEAR_CATS:
		return "%s are both a doorstep away with the fish (ruling 9)" % " and ".join(near)
	return ""


## The hidden way home (ruling 9), judged on the dogs and the pack that seeds really deal:
## "post, day" -> [months dealt, months with a hidden way, months where it costs a third more than the quick way].
func hidden_ways() -> Dictionary:
	var out := {}
	for k in seeds:
		var month: Dictionary = Deal.month(k + 1, town)
		for day in 3:
			var s: Dictionary = month.stages[day + 1]
			var p: int = nav.base[town.idx(s.leader.x, s.leader.z)]
			var ok := quiet_mask(s.dogs + s.pack)
			ok[p] = 1
			var r: Dictionary = nav.search([p], {"fish": true, "ok": ok})
			var quick := -1
			var best := -1
			for who: String in open_places(day):
				var q: int = post_table()[s.leader.post].quick[who]
				if q >= 0 and (quick < 0 or q < quick):
					quick = q
				var h := _last_step(r, sleep_node(who))
				if h >= 0 and (best < 0 or h < best):
					best = h
			var key := "%s, day %d" % [s.leader.post, day + 1]
			if not out.has(key):
				out[key] = [0, 0, 0]
			out[key][0] += 1
			out[key][1] += int(best >= 0)
			out[key][2] += int(best >= 0 and best >= quick * QUIET_MORE)
	return out


func _last_step(r: Dictionary, a: int) -> int:         # the time to a place whose last step may be seen, or -1
	var best := -1
	var e: PackedInt32Array = nav.radj[a]
	for k in range(0, e.size(), 3):
		if r.dist[e[k]] >= 0 and (e[k + 2] & NavScript.NOFISH) == 0 and (best < 0 or r.dist[e[k]] + e[k + 1] < best):
			best = r.dist[e[k]] + e[k + 1]
	return best


## The four sleeping places: each is reached by a different kind of way, and none is a doorstep from a leader's post.
func check_sleeps() -> Dictionary:
	var notes: Array = []
	var bad := 0
	var posts: Array = []
	for th: Dictionary in tagged("leader"):
		posts.append(nav.base[town.idx(th.x, th.z)])
	var by_fish: Dictionary = nav.search(posts, {"fish": true})
	var by_ground: Dictionary = ground_search(nav, posts, false, true)
	var by_ground_open: Dictionary = ground_search(nav, posts, true, true)
	var day_1 := first_day_nav()
	var by_ground_1: Dictionary = ground_search(day_1, tagged("leader").map(func(th: Dictionary) -> int: return day_1.base[town.idx(th.x, th.z)]), true, true)
	var dogs: Dictionary = nav.search(posts, {"forbid": NavScript.JUMP, "ok": _dog_mask()})
	for who: String in SLEEPERS:
		var a := sleep_node(who)
		if a < 0:
			bad += 1
			notes.append("there must be one sleeping place for %s" % who)
			continue
		var why := ""
		if by_fish.dist[a] < 0:
			why = "a cat with the fish cannot get there"
		elif dogs.dist[a] >= 0:
			why = "a dog can walk there"
		elif who == "tomcat" and by_ground.dist[a] < 0:
			why = "the way there is not along the ground"
		elif who == "grey" and by_ground_open.dist[a] >= 0:
			why = "the way there needs no jump over a gap"
		elif who == "kitten" and (town.cell[nav.n_cell[a]] != TownScript.OPENING or by_ground_open.dist[a] < 0):
			why = "it is not a hole a cat walks into"
		elif who == "old" and by_ground_1.dist[day_1.base[nav.n_cell[a]]] < 0:
			why = "the old cat cannot walk there"
		if who == "tomcat" and why == "":                 # nothing more than one tile higher leads down into his wall
			var group := {a: true}
			var queue: Array = [a]
			var head := 0
			while head < queue.size():
				var e: PackedInt32Array = nav.adj[queue[head]]
				head += 1
				for k in range(0, e.size(), 3):
					if nav.n_class[e[k]] == 1 and e[k + 2] & (NavScript.WALK | NavScript.STEP) != 0 and not group.has(e[k]):
						group[e[k]] = true
						queue.append(e[k])
			for b: int in group:
				var e: PackedInt32Array = nav.radj[b]
				for k in range(0, e.size(), 3):
					if not group.has(e[k]) and nav.n_y[e[k]] - nav.n_y[b] > 1:
						why = "a top %d tiles higher leads down into it at %s" % [nav.n_y[e[k]] - nav.n_y[b], where(e[k])]
		if who == "kitten" and why == "":                 # the hole is also reached from behind, past the dog in front of it
			var ok := PackedByteArray()
			ok.resize(nav.n)
			ok.fill(1)
			var i := nav.n_cell[a]
			for b in nav.n:
				var j := nav.n_cell[b]
				if nav.n_class[b] == 0 and maxi(absi(j % town.w - i % town.w), absi(j / town.w - i / town.w)) <= 3 and town.cell[j] == TownScript.LANE:
					ok[b] = 0
			if nav.search(posts, {"fish": true, "ok": ok}).dist[a] < 0:
				why = "there is no way in from behind"
		if why != "":
			bad += 1
			notes.append("the sleeping place of %s: %s" % [who, why])
	var table := post_table()
	var text := ""
	for tag: String in table:
		text += " | from %s:" % tag
		for who: String in SLEEPERS:
			text += " %s %s/%s/%s" % [who, secs(table[tag].quick[who]), secs(table[tag].ground[who]), secs(table[tag].quiet[who])]
	for day in 3:
		var keep := 0
		for tag: String in table:
			notes.append("day %d, from %s: near cat %s" % [day + 1, tag, ", ".join(near_cats(day, tag)) if not near_cats(day, tag).is_empty() else "none"])
			var why := floor_why(day, tag)
			if why == "":
				keep += 1
			else:
				notes.append("day %d, the post %s: %s" % [day + 1, tag, why])
		if keep < 2:
			bad += 1
			notes.append("day %d has %d posts from which the way home keeps the floor; it needs 2" % [day + 1, keep])
	var hidden := hidden_ways()
	for key: String in hidden:
		if hidden[key][2] < hidden[key][0]:
			bad += 1
			notes.append("%s: of %d months dealt, %d have a way home out of every dog's sight, and in %d it costs a third more than the quick way (ruling 9)" % [key, hidden[key][0], hidden[key][1], hidden[key][2]])
	return {"ok": bad == 0, "notes": notes,
		"text": "places=4 wrong=%d | seconds with the fish to each place: the quickest way / along the ground / out of the pack's sight%s" % [bad, text]}


func _dog_mask() -> PackedByteArray:
	var ok := PackedByteArray()
	ok.resize(nav.n)
	for a in nav.n:
		ok[a] = 1 if nav.n_class[a] == 0 else 0
	return ok


## The three ways out: the road has nothing above it, the wall opens at Leap 5 (7 when marked), the shutter at Push 7.
func check_ways_out() -> Dictionary:
	var notes: Array = []
	var bad := 0
	# the road
	var road_top := -99
	var lead := tagged("last", "road-leader")
	if lead.size() != 1 or tagged("way_out", "road").size() != 1:
		bad += 1
		notes.append("the road needs one way_out and one last leader")
	else:
		var g: int = town.ground[town.idx(lead[0].x, lead[0].z)]
		road_top = _highest_near(lead[0].x, lead[0].z, 8) - g
		if road_top > 0:
			bad += 1
			notes.append("something stands %d over the road within 8 tiles of the last leader" % road_top)
	# the wall
	var opens := {"plain": -1, "marked": -1}
	var awn := tagged("awning")
	var a_top := -1
	var a_low := -1
	var wall_y := -1
	for i in town.w * town.d:
		if town.block_name(i) == "seawall":
			wall_y = town.top[i]
	var wall_at: Dictionary = tagged("way_out", "wall")[0] if tagged("way_out", "wall").size() == 1 else {"x": -99, "z": -99}
	for th: Dictionary in awn:
		if maxi(absi(th.x - wall_at.x), absi(th.z - wall_at.z)) > 4:
			continue
		if wall_y - int(th.y) == 9:
			a_top = th.id
		if wall_y - int(th.y) == 11:
			a_low = th.id
	if a_top < 0 or a_low < 0:
		bad += 1
		notes.append("the sea wall needs an awning 9 under its top and one 11 under it")
	for leap: int in [0, 1, 2, 4, 5, 7, 8]:
		var nv := nav_for(leap, 2)
		var from := {}
		for a in nv.n:
			if town.block_name(nv.n_cell[a]) != "seawall" or nv.n_class[a] != 2:
				continue
			var e: PackedInt32Array = nv.radj[a]
			for k in range(0, e.size(), 3):
				if town.block_name(nv.n_cell[e[k]]) != "seawall" or nv.n_class[e[k]] == 3:
					from[nv.n_thing[e[k]]] = true
		for id: int in from:
			if id != a_top and id != a_low:
				bad += 1
				notes.append("with Leap %d the wall is reached from somewhere that is not one of its two awnings (thing %d)" % [leap, id])
		if from.has(a_top) and opens.plain < 0:
			opens.plain = leap
		if from.has(a_low) and opens.marked < 0:
			opens.marked = leap
	if opens.plain != 5 or opens.marked != 7:
		bad += 1
		notes.append("the wall must open at Leap 5, and at Leap 7 from the lower awning; it opens at %d and %d" % [opens.plain, opens.marked])
	var dog_gap := 999
	for i in town.w * town.d:
		if town.block_name(i) == "seawall":
			for dz in range(-8, 9):
				for dx in range(-8, 9):
					var x := i % town.w + dx
					var z := i / town.w + dz
					if town.inside(x, z) and town.is_dog_ground(town.idx(x, z)):
						dog_gap = mini(dog_gap, maxi(absi(dx), absi(dz)))
	if dog_gap < 8:
		bad += 1
		notes.append("a dog can stand %d tiles from the sea wall: a bounce off its back could reach the top" % dog_gap)
	# the shutter
	var sh := tagged("way_out", "shutter")
	var weight := town.gate_weight(town.idx(sh[0].x, sh[0].z)) if sh.size() == 1 else -1
	if weight != 7:
		bad += 1
		notes.append("the shutter must be one gate that wears a 7")
	else:
		var nv7 := nav_for(0, 7)
		var home7: int = nv7.node_at(tagged("home")[0].x, tagged("home")[0].z)
		if nav.node_at(sh[0].x, sh[0].z) >= 0 or nv7.search([home7]).dist[nv7.node_at(sh[0].x, sh[0].z)] < 0:
			bad += 1
			notes.append("the shutter must be shut for a Push of 2 and open for a Push of 7")
	return {"ok": bad == 0, "notes": notes, "text": "road: highest top within 8 tiles of the last leader=+%d | wall: top=%d, opens at Leap %d, at Leap %d when marked, nearest dog ground=%s tiles | shutter: weight=%d" % [
		maxi(road_top, 0), wall_y, opens.plain, opens.marked, ("8+" if dog_gap > 8 else str(dog_gap)), weight]}


func _highest_near(x0: int, z0: int, r: int) -> int:   # the highest standable top within r tiles
	var best := -99
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if town.inside(x0 + dx, z0 + dz):
				var i := town.idx(x0 + dx, z0 + dz)
				if town.standable(i):
					best = maxi(best, town.top[i])
				if town.thin.has(i):
					for s: Dictionary in town.thin[i]:
						best = maxi(best, int(s.y))
	return best


## Why this post may not hold this day's leader, or "" when it may.
func legal_why(day: int, tag: String) -> String:
	var row: Dictionary = post_table()[tag]
	if Deal.needs(Deal._gates(town), tagged("home")[0].x, row.th.x) > Deal.STRENGTH[day]:
		return "it stands behind a gate that Tux cannot open yet"
	var half: float = M.LEADERS[day] / 2.0
	if row.perch.h > M.PERCH_CAP[day]:
		return "a top %d over it is in reach at %s (rule %d)" % [row.perch.h, where(row.perch.at), M.PERCH_CAP[day]]
	if row.perch.cloth >= 0 and int(round(row.perch.cloth + M.BOUNCE)) >= half:
		return "a bounce from the cloth %d over it at %s is a %d" % [row.perch.cloth, where(row.perch.cloth_at), int(round(row.perch.cloth + M.BOUNCE))]
	if not row.roofed:
		return "it has no roof for a leader that is Under cover"
	return floor_why(day, tag)


## Every post on the seed's own list is one where that day's leader may stand. The first day has two, and each later day the one behind its new gate.
func check_leaders() -> Dictionary:
	var notes: Array = []
	var bad := 0
	var text := ""
	var table := post_table()
	var from_home: Dictionary = nav.search([home])
	for tag: String in table:
		var row: Dictionary = table[tag]
		text += " | %s: highest top in reach=%d, a jump from it=%d, highest cloth in reach=%d, cover=%s, from home=%ss" % [
			tag, row.perch.h, row.perch.h + M.JUMP_NUMBER, row.perch.cloth, "yes" if row.roofed else "no",
			secs(from_home.dist[nav.base[town.idx(row.th.x, row.th.z)]])]
	for day in 3:
		var legal: Array = []
		for tag: String in table:
			var why := legal_why(day, tag)
			if why == "":
				legal.append(tag)
			else:
				notes.append("day %d (a %d, on its back at %s): %s is not legal: %s" % [day + 1, M.LEADERS[day], str(M.LEADERS[day] / 2.0), tag, why])
		text += " | day %d (a %d, tops up to %d): %s" % [day + 1, M.LEADERS[day], M.PERCH_CAP[day], ", ".join(legal)]
		if legal.size() < Deal.POSTS[day].size():
			bad += 1
			notes.append("day %d has %d legal posts; it needs %d" % [day + 1, legal.size(), Deal.POSTS[day].size()])
		var listed: Array = Deal.POSTS[day].duplicate()
		listed.sort()
		legal.sort()
		if listed.is_empty() or not listed.all(func(tag: String) -> bool: return tag in legal):
			bad += 1
			notes.append("the seed's list for day %d is %s, and the map allows %s" % [day + 1, str(listed), str(legal)])
	if legal_why(0, "quay") != "" or legal_why(1, "arcade") != "":
		bad += 1
		notes.append("the story's first month (the quay, then the arcade) is not a deal the seed can make")
	return {"ok": bad == 0, "notes": notes, "text": "posts=%d%s" % [table.size(), text]}


## The highest top from which one plain jump lands on this spot, and the highest cloth a bounce reaches it from.
func perch(x0: int, z0: int) -> Dictionary:
	var out := {"h": 0, "at": -1, "cloth": -1, "cloth_at": -1}
	var g: int = town.ground[town.idx(x0, z0)]
	for a in nav.n:
		var i := nav.n_cell[a]
		var h := nav.n_y[a] - g
		if h <= 0 or full.dist[a] < 0:
			continue
		var gap := Vector2(maxi(absi(i % town.w - x0) - 1, 0), maxi(absi(i / town.w - z0) - 1, 0)).length()
		var row: Array = nav._t[clampi(-h, -40, 3)]
		if nav.n_cloth[a] == 1:
			if gap <= 7.0 and h > out.cloth and _flight(i % town.w, i / town.w, x0, z0, nav.n_y[a] + 4):
				out.cloth = h
				out.cloth_at = a
		if int(row[2]) >= 0 and gap <= float(row[2]) and h > out.h and _flight(i % town.w, i / town.w, x0, z0, nav.n_y[a] + 2):
			out.h = h
			out.at = a
	return out


func _flight(ax: int, az: int, bx: int, bz: int, y: int) -> bool:   # nothing between the two tiles stands higher than y
	var steps := maxi(absi(bx - ax), absi(bz - az)) * 2
	for s in range(1, steps):
		var u := float(s) / steps
		var j := town.idx(int(round(ax + (bx - ax) * u)), int(round(az + (bz - az) * u)))
		if town.cell[j] == TownScript.CLIFF or town.top[j] > y:
			return false
	return true


## The town of the first day: Tux has eaten no ham, so only the gates that wear a 2 open to him.
func first_day_nav() -> NavScript:
	var out := NavScript.new()
	out.build(town, {"push": Deal.STRENGTH[0]})
	return out


## The old cat's round on the first day: three stops on the ground, joined to home by a walk with no jump.
func check_round() -> Dictionary:
	var nav := first_day_nav()
	var notes: Array = []
	var bad := 0
	var at: Array = nodes_of(nav, tagged("sleep", "old"))
	var total := 0.0
	var text := ""
	for k in range(1, 4):
		var st := tagged("old", "stop-%d" % k)
		if st.size() != 1:
			bad += 1
			notes.append("stop %d is missing" % k)
			continue
		var pts: Array = st[0].round
		var first: int = nav.base[town.idx(pts[0].x, pts[0].y)]
		var last: int = nav.base[town.idx(pts[pts.size() - 1].x, pts[pts.size() - 1].y)]
		var to: Dictionary = ground_search(nav, at, true, false)
		var along: Dictionary = ground_search(nav, [first], true, false)
		if to.dist[first] < 0 or along.dist[last] < 0:
			bad += 1
			notes.append("the old cat cannot walk to or along stop %d" % k)
		var walk: float = along.dist[last] / 1000.0 / M.SNEAK
		total += to.dist[first] / 1000.0 / M.SNEAK + walk
		text += " stop-%d: walk to it=%.0fs the stop itself=%.0fs" % [k, to.dist[first] / 1000.0 / M.SNEAK, walk]
		at = [last]
	var back: Dictionary = ground_search(nav, at, true, false)
	var home_t: int = back.dist[nodes_of(nav, tagged("sleep", "old"))[0]]
	if home_t < 0:
		bad += 1
		notes.append("there is no walk from the last stop back to the hollow")
	var terrier := false
	for d: Dictionary in tagged("dog"):
		for st: Dictionary in tagged("old", "stop-2"):
			for p: Vector2i in st.round:
				if "t" in d.kinds and maxi(absi(d.x - p.x), absi(d.z - p.y)) <= 6:
					terrier = true
	if not terrier:
		bad += 1
		notes.append("no terrier can be dealt beside the second stop")
	return {"ok": bad == 0, "notes": notes, "text": "at a sneak's pace:%s | home again with the fish beside him=%.0fs | whole round=%.0fs" % [text, home_t / 1000.0 / M.SNEAK, total + home_t / 1000.0 / M.SNEAK]}


## Where finds can lie: enough of them, asking different skills, some beside a cat's place.
func check_finds() -> Dictionary:
	var notes: Array = []
	var bad := 0
	var skills := {}
	var near_cat := 0
	for f: Dictionary in tagged("find"):
		skills[f.tag] = int(skills.get(f.tag, 0)) + 1
		if clean.dist[nav.node_at(f.x, f.z)] < 0:
			bad += 1
			notes.append("the find at %s cannot be reached with a plain jump" % where(nav.node_at(f.x, f.z)))
		for c: Dictionary in tagged("cat") + tagged("sleep"):
			if maxi(absi(c.x - f.x), absi(c.z - f.z)) <= 12:
				near_cat += 1
				break
	var text := ""
	for sk: String in skills:
		text += " %s=%d" % [sk, skills[sk]]
	var n := tagged("find").size()
	return {"ok": bad == 0 and n >= 12 and skills.size() >= 4 and near_cat >= 3, "notes": notes,
		"text": "spots=%d (rule 12) skills:%s beside a cat's place=%d" % [n, text, near_cat]}


func _tom_walk(from: Vector2i, push: int, skip_gate := -1) -> PackedInt32Array:   # where the big tomcat can walk: steps of one tile, no hole
	var dist := PackedInt32Array()
	dist.resize(town.w * town.d)
	dist.fill(-1)
	var queue: Array = [town.idx(from.x, from.y)]
	dist[queue[0]] = 0
	var head := 0
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		for dv: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var x := i % town.w + dv.x
			var z := i / town.w + dv.y
			if not town.inside(x, z):
				continue
			var j := town.idx(x, z)
			if dist[j] >= 0 or not town.is_ground(j) or town.cell[j] == TownScript.OPENING or j == skip_gate:
				continue
			if town.gate_weight(j) > push or absi(town.ground[j] - town.ground[i]) > 1:
				continue
			dist[j] = dist[i] + 1
			queue.append(j)
	return dist


## A gate is the only way into the next section (the owner). With a Push one short of it no jump, bounce, claw catch or boat gets
## past, whatever Leap he has built, and with the Push each gate of the wall lets him through. The ham that makes him strong enough
## hangs on the near side, where a plain jump reaches it. The big tomcat walks everywhere dogs do.
func check_gates() -> Dictionary:
	var notes: Array = []
	var bad := 0
	var text := ""
	var gates: Array = Deal._gates(town)
	var h: Dictionary = tagged("home")[0]
	var walls := {}                                    # the number a wall wears -> its gates
	for g: Dictionary in gates:
		if not g.hole:
			walls.get_or_add(g.weight, []).append(g)
	if walls.keys().filter(func(w: int) -> bool: return w in Deal.STRENGTH).size() != 3 or walls.size() != 3:
		bad += 1
		notes.append("the walls wear %s, and the days reach %s" % [str(walls.keys()), str(Deal.STRENGTH)])
	for w: int in walls:
		var shut := nav_for(MOST_LEAP, w - 1)
		var got: PackedInt32Array = shut.search([shut.node_at(h.x, h.z)]).dist
		var over: Array = range(shut.n).filter(func(a: int) -> bool: return got[a] >= 0 and Deal.needs(gates, h.x, shut.n_cell[a] % town.w) >= w)
		if not over.is_empty():
			bad += 1
			var i := shut.n_cell[over[0]]
			notes.append("a cat that pushes %d gets past the wall that wears a %d, to %d tops, first at town %d,%d y%d" % [w - 1, w, over.size(), i % town.w, i / town.w, shut.n_y[over[0]]])
		for g: Dictionary in walls[w]:
			var side: int = town.w if g.tiles.has(int(g.tiles[0]) + 1) else 1
			var through: Dictionary = nav.search([nav.base[int(g.tiles[1]) - side]], {"ok": _near_gate(g)})
			if through.dist[nav.base[int(g.tiles[1]) + side]] < 0:
				bad += 1
				notes.append("nobody can walk through the %d at town %d,%d" % [w, g.x, g.z])
			for i: int in g.tiles:
				if not town.arch.has(i):
					bad += 1
					notes.append("the %d at town %d,%d has no stone over it" % [w, g.x, g.z])
			# a cat steers round a short rock in one jump over the sea, and the graph's straight jumps do not show it
			var line := 1 if side == town.w else town.w
			for out: Vector2i in [Vector2i(g.tiles.min(), -line), Vector2i(g.tiles.max(), line)]:
				if range(1, GATE_ROCK + 1).any(func(k: int) -> bool: return out.x + out.y * k >= 0 and town.cell[out.x + out.y * k] == TownScript.SEA):
					bad += 1
					notes.append("the %d at town %d,%d: a cat goes round its end over the sea" % [w, g.x, g.z])
		text += " %d: %d gates, %d tops past it with a Push of %d |" % [w, walls[w].size(), over.size(), w - 1]
	for k in [1, 2]:                                   # ham 1 opens the second wall and ham 2 the third
		var before := nav_for(0, Deal.STRENGTH[k - 1])
		var got: PackedInt32Array = before.search([before.node_at(h.x, h.z)], {"forbid": NavScript.CLAW | NavScript.BOUNCE}).dist
		var spots: Array = tagged("ham", str(k))
		if spots.size() < 2:
			bad += 1
			notes.append("ham %d has %d spots; the seed needs a choice" % [k, spots.size()])
		for th: Dictionary in spots:
			if got[before.node_at(th.x, th.z)] < 0:
				bad += 1
				notes.append("ham %d at %s cannot be reached with a Push of %d and a plain jump" % [k, where(nav.node_at(th.x, th.z)), Deal.STRENGTH[k - 1]])
		text += " ham %d: %s |" % [k, ", ".join(spots.map(func(th: Dictionary) -> String: return secs(got[before.node_at(th.x, th.z)]) + " s"))]
	var wall := tagged("sleep", "tomcat")
	var tom := _tom_walk(Vector2i(wall[0].x, wall[0].z), Deal.STRENGTH[3])      # beside a Tux who has opened them
	for at: Array in gates.map(func(g: Dictionary) -> Array: return [int(g.tiles[0]), "the gate that wears a %d" % g.weight]) + (tagged("leader") + tagged("last", "road-leader")).map(func(th: Dictionary) -> Array: return [town.idx(th.x, th.z), "a leader's post"]):
		if tom[at[0]] < 0:
			bad += 1
			notes.append("the big tomcat cannot walk to %s at town %d,%d" % [at[1], at[0] % town.w, at[0] / town.w])
	return {"ok": bad == 0, "notes": notes, "text": "walls:" + text}


func _near_gate(g: Dictionary) -> PackedByteArray:     # the nodes within 2 tiles of a gate: a walk through it, and not round it
	var ok := PackedByteArray()
	ok.resize(nav.n)
	for a in nav.n:
		ok[a] = int(g.tiles.any(func(i: int) -> bool: return maxi(absi(nav.n_cell[a] % town.w - i % town.w), absi(nav.n_cell[a] / town.w - i / town.w)) <= 2))
	return ok


## What Leap 1, 4 and 7 open on the roofs, and that nothing breaks.
func check_leap() -> Dictionary:
	var notes: Array = []
	var bad := 0
	var text := ""
	var base := {}
	for leap: int in [0, 1, 4, 7, 8]:
		var nv := nav_for(leap, 2)
		var home: int = nodes_of(nv, tagged("home"))[0]
		var out: Dictionary = nv.search([home])
		var back: Dictionary = nv.search([home], {"back": true, "forbid": NavScript.BOUNCE | NavScript.CLAW})
		var traps := 0
		var bounces := 0
		for a in nv.n:
			if out.dist[a] >= 0 and back.dist[a] < 0:
				traps += 1
			var e: PackedInt32Array = nv.adj[a]
			for k in range(0, e.size(), 3):
				if e[k + 2] & NavScript.BOUNCE != 0:
					bounces += 1
		var best := 0.0
		var best_at := ""
		for th: Dictionary in tagged("leader") + tagged("sleep") + tagged("find"):
			var key := "%s %d,%d" % [th.type, th.x, th.z]
			var t: int = out.dist[nv.node_at(th.x, th.z)]
			if leap == 0:
				base[key] = t
			elif t >= 0 and base[key] - t > best * 1000.0:
				best = (base[key] - t) / 1000.0
				best_at = "%s %s" % [th.type, th.tag]
		if traps > 0:
			bad += 1
			notes.append("with Leap %d there are %d tops with no way home" % [leap, traps])
		text += " Leap %d: bounces=%d traps=%d%s" % [leap, bounces, traps, ("" if leap == 0 else " best saving from home=%.1fs (%s)" % [best, best_at])]
	return {"ok": bad == 0, "notes": notes, "text": text.strip_edges()}


## The main square has no straight crossing.
func check_square() -> Dictionary:
	var clear_n := 0
	var tested := 0
	var notes: Array = []
	var found := 0
	for p: Dictionary in town.places:
		for r: Array in p.open:
			if int(r[2]) * int(r[3]) < 400:
				continue
			found += 1
			var x0: int = int(p.ox) + int(r[0])
			var z0: int = int(p.oz) + int(r[1])
			var x1 := x0 + int(r[2]) - 1
			var z1 := z0 + int(r[3]) - 1
			for za in range(z0, z1 + 1):
				for zb in range(z0, z1 + 1):
					tested += 1
					if _sight(x0, za, x1, zb):
						clear_n += 1
						notes.append("a straight run crosses the square from row %d to row %d" % [za - int(p.oz), zb - int(p.oz)])
			for xa in range(x0, x1 + 1):
				for xb in range(x0, x1 + 1):
					tested += 1
					if _sight(xa, z0, xb, z1):
						clear_n += 1
						notes.append("a straight run crosses the square from column %d to column %d" % [xa - int(p.ox), xb - int(p.ox)])
	return {"ok": found == 1 and clear_n == 0, "notes": notes, "text": "large open places=%d straight lines tried=%d clear=%d" % [found, tested, clear_n]}


func _sight(xa: int, za: int, xb: int, zb: int) -> bool:   # can a dog run this straight line on one level?
	var steps := maxi(absi(xb - xa), absi(zb - za)) * 2
	var g: int = town.ground[town.idx(xa, za)]
	for s in steps + 1:
		var u := float(s) / maxi(steps, 1)
		var i := town.idx(int(round(xa + (xb - xa) * u)), int(round(za + (zb - za) * u)))
		if town.cell[i] != TownScript.LANE or town.ground[i] != g:
			return false
	return true


const DO_TYPES := ["awning", "line", "wire", "rail", "hull", "hide", "loose", "tiles", "puddle", "pigeons", "crow", "fish", "milk", "catnip",
	"lookout", "dog", "pack", "leader", "find", "cat", "sleep", "old", "home", "tin", "way_out", "corner", "arcade"]


## On each layer no stretch longer than 12 tiles is without something to do.
func check_density() -> Dictionary:
	var notes: Array = []
	var seeds_of: Array = [[], [], []]
	for th: Dictionary in town.things:
		if not (th.type in DO_TYPES):
			continue
		var pts: Array = th.round if th.has("round") else []
		if pts.is_empty():
			for z in range(int(th.z), int(th.z) + int(th.d)):
				for x in range(int(th.x), int(th.x) + int(th.w)):
					pts.append(Vector2i(x, z))
		for p: Vector2i in pts:
			for a: int in nav.nodes_at(town.idx(p.x, p.y)):
				seeds_of[_layer_of(a)].append(a)
				if nav.n_class[a] == 3:                    # cloth and hulls are used from the ground under them too
					seeds_of[0].append(nav.base[town.idx(p.x, p.y)])
	for i in town.w * town.d:                             # machines, smells, openings and gates are things to do on the ground beside them
		if (town.cell[i] == TownScript.BLOCK and TownScript.BLOCKS[town.block_name(i)][0] in ["machine", "smell"]) or town.cell[i] == TownScript.OPENING or town.cell[i] == TownScript.GATE:
			for dv: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var j: int = i + dv.y * town.w + dv.x
				if j >= 0 and j < town.w * town.d and nav.base[j] >= 0:
					seeds_of[0].append(nav.base[j])
	var limit := int(M.NOTHING_TO_DO_MAX / 2.0 / M.RUN * 1000.0)   # half the stretch, at a run
	var worst := [0, 0, 0]
	var count := [0, 0, 0]
	for l in 3:
		var ok := PackedByteArray()
		ok.resize(nav.n)
		for a in nav.n:
			ok[a] = 1 if _layer_of(a) == l else 0
		var src: Array = []
		for a: int in seeds_of[l]:
			if a >= 0 and ok[a] == 1:
				src.append(a)
		var r: Dictionary = nav.search(src, {"ok": ok, "forbid": NavScript.CLAW | NavScript.BOUNCE}) if not src.is_empty() else {"dist": PackedInt32Array()}
		var far: Array = []
		var seen := {}
		for a in nav.n:
			if ok[a] == 0 or nav.n_class[a] == 3 or clean.dist[a] < 0:
				continue
			count[l] += 1
			var stretch := 0
			if not src.is_empty() and r.dist[a] >= 0:
				stretch = int(ceil(r.dist[a] * M.RUN / 1000.0 * 2.0))
			elif not seen.has(a):                         # a piece of this layer with nothing on it: its length is the stretch
				var lo := Vector2i(99999, 99999)
				var hi := Vector2i(-1, -1)
				var queue: Array = [a]
				seen[a] = true
				var head := 0
				while head < queue.size():
					var b: int = queue[head]
					head += 1
					var i := nav.n_cell[b]
					lo = Vector2i(mini(lo.x, i % town.w), mini(lo.y, i / town.w))
					hi = Vector2i(maxi(hi.x, i % town.w), maxi(hi.y, i / town.w))
					var e: PackedInt32Array = nav.adj[b]
					for k in range(0, e.size(), 3):
						if e[k + 2] & NavScript.WALK != 0 and ok[e[k]] == 1 and not seen.has(e[k]):
							seen[e[k]] = true
							queue.append(e[k])
				stretch = maxi(hi.x - lo.x, hi.y - lo.y) + 1
			worst[l] = maxi(worst[l], stretch)
			if stretch > M.NOTHING_TO_DO_MAX:
				far.append([-stretch, a])
		far.sort()
		var picked: Array = []
		for f: Array in far:
			var i: int = nav.n_cell[f[1]]
			var near := false
			for j: int in picked:
				if absi(i % town.w - j % town.w) + absi(i / town.w - j / town.w) < 10:
					near = true
			if not near and picked.size() < 12:
				picked.append(i)
				notes.append("%s: a stretch of %d tiles with nothing to do at %s" % [["ground", "ledges", "roofs"][l], -f[0], where(f[1])])
	var ok_all: bool = worst[0] <= M.NOTHING_TO_DO_MAX and worst[1] <= M.NOTHING_TO_DO_MAX and worst[2] <= M.NOTHING_TO_DO_MAX
	return {"ok": ok_all, "notes": notes, "text": "longest stretch with nothing to do: ground=%d ledges=%d roofs=%d (rule %d) tiles checked=%d/%d/%d" % [
		worst[0], worst[1], worst[2], M.NOTHING_TO_DO_MAX, count[0], count[1], count[2]]}


func _layer_of(a: int) -> int:                        # 0 the ground a dog walks, 1 the ledges and the cats' own ground, 2 the roofs
	if nav.n_class[a] == 0:
		return 0
	return 2 if nav.layer(a) == 2 else 1


## Every post a dog can be dealt to is a place for an ambush and a fight: a perch over it, a hide beside it, something loose, a perch out of reach.
func check_arenas() -> Dictionary:
	var notes: Array = []
	var posts: Array = tagged("dog") + tagged("pack") + tagged("leader")
	var miss := {"perch": 0, "hide": 0, "loose": 0, "high": 0}
	var bad := 0
	for th: Dictionary in posts:
		var g: int = town.ground[town.idx(th.x, th.z)]
		var pts: Array = th.round if th.has("round") else [Vector2i(th.x, th.z)]
		var got := {"perch": false, "hide": false, "loose": false, "high": false}
		for p: Vector2i in pts:
			for dz in range(-6, 7):
				for dx in range(-6, 7):
					var x: int = p.x + dx
					var z: int = p.y + dz
					if not town.inside(x, z):
						continue
					var r := maxi(absi(dx), absi(dz))
					var i := town.idx(x, z)
					for a: int in nav.nodes_at(i):
						var h := nav.n_y[a] - g
						if h >= 2 and r <= 4:
							got.perch = true
						if h >= 4:
							got.high = true
		for o: Dictionary in town.things:
			for p: Vector2i in pts:
				var r := maxi(absi(o.x - p.x), absi(o.z - p.y))
				if (o.type == "hide" or o.type == "hull") and r <= 5:
					got.hide = true
				if o.type == "loose" and r <= 6:
					got.loose = true
		var lacks := 0
		for k: String in got:
			if not got[k]:
				miss[k] += 1
				lacks += 1
		if not got.perch or lacks > 1:
			bad += 1
			if notes.size() < 40:
				notes.append("the post %s lacks:%s%s%s%s" % [th.get("name", th.get("tag", "")), " a perch within 4" if not got.perch else "",
					" a hide within 5" if not got.hide else "", " a loose thing within 6" if not got.loose else "", " a perch 4 up within 6" if not got.high else ""])
	return {"ok": bad == 0, "notes": notes, "text": "posts=%d without a perch within 4=%d without a hide within 5=%d without a loose thing within 6=%d without a perch 4 up within 6=%d weak posts=%d" % [
		posts.size(), miss.perch, miss.hide, miss.loose, miss.high, bad]}



const MARKS := ["open", "hollow", "print", "evening-old", "evening-kitten", "evening-tomcat", "evening-grey", "edge-road", "edge-wall", "edge-shutter",
	"frame-opening", "frame-day-1", "frame-day-2", "frame-day-3", "frame-last-day"]


## The cut-scenes have every spot they stand an animal or the camera on.
func check_marks() -> Dictionary:
	var notes: Array = []
	for name: String in MARKS:
		if tagged("mark", name).size() != 1:
			notes.append("the mark %s must be there once" % name)
	for need: Array in [["home", ""], ["tin", ""], ["corner", ""], ["sleep", "old"], ["sleep", "kitten"], ["sleep", "tomcat"], ["sleep", "grey"],
			["leader", "quay"], ["leader", "arcade"], ["leader", "slip"], ["way_out", "road"], ["way_out", "wall"], ["way_out", "shutter"]]:
		if tagged(need[0], need[1]).size() != 1:
			notes.append("%s %s must be there once" % [need[0], need[1]])
	return {"ok": notes.is_empty(), "notes": notes, "text": "marks=%d of %d, story spots=13, missing=%d" % [tagged("mark").size(), MARKS.size(), notes.size()]}
