extends SceneTree
## The long form of the challenger's measures: every way, every perch, every dead patch.
## It reads the town and the navigation and prints what the level checks do not.
##   godot --headless --path . --script res://levels/checks/challenge/measure.gd
## The short form, one table for the whole town, is numbers.gd in this folder.

const TownScript := preload("res://levels/town.gd")
const NavScript := preload("res://levels/nav.gd")
const M := preload("res://levels/metrics.gd")

const TIMED := NavScript.NORMAL | NavScript.HARD | NavScript.CLAW | NavScript.BOUNCE
const HARDF := NavScript.HARD | NavScript.CLAW | NavScript.BOUNCE
const SEE := 5.0
const QUIET := 4000

var town: TownScript
var nav: NavScript
var N := 0
var dogs: Array = []            # {id, name, type, tiles: Array[Vector2i], g}
var seen_by := {}               # tile -> Array of dog index (within SEE on the plane)
var under := {}                 # tile -> Array of dog index (within 2 on the plane)
var ev := {}                    # tile -> Array of [letter, y, thing id]
var used := PackedByteArray()   # nodes on any measured route
var rows: Array = []
var quiet := false            # numbers.gd sets this: totals only
var amb := {}                 # the totals of _ambush
var strict := false           # strict: only a timed jump, a find, a hide or a hazard counts as something to do


func _initialize() -> void:
	town = TownScript.new()
	town.load_places()
	nav = NavScript.new()
	nav.build(town)
	N = nav.n
	used.resize(N)
	_index()
	_shape()
	_flush()
	_routes()
	_roof_lines()
	_ambush()
	_teach()
	_dead()
	_doors()
	_need_jump()
	_home_roof()
	_arenas()
	_hazards()
	quit(0)


# ---------- helpers ----------

func xz(a: int) -> Vector2i:
	var i := nav.n_cell[a]
	return Vector2i(i % town.w, i / town.w)


func loc(a: int) -> String:
	var p := xz(a)
	var pi := town.place_of[nav.n_cell[a]]
	if pi < 0:
		return "town %d,%d y%d" % [p.x, p.y, nav.n_y[a]]
	var pl: Dictionary = town.places[pi]
	return "%s %d,%d y%d" % [pl.id, p.x - int(pl.ox), p.y - int(pl.oz), nav.n_y[a]]


func edge(a: int, b: int) -> Array:      # [ms, flags] of the cheapest move a -> b
	var e: PackedInt32Array = nav.adj[a]
	var best := [-1, 0]
	for k in range(0, e.size(), 3):
		if e[k] == b and (int(best[0]) < 0 or e[k + 1] < int(best[0])):
			best = [e[k + 1], e[k + 2]]
	return best


func gap_of(a: int, b: int) -> float:
	var p := xz(a)
	var q := xz(b)
	return Vector2(maxi(absi(p.x - q.x) - 1, 0), maxi(absi(p.y - q.y) - 1, 0)).length()


func real_jump(a: int, b: int, fl: int) -> bool:   # a jump the player presses for: not a step off an edge
	return fl & NavScript.JUMP != 0 and (nav.n_y[b] >= nav.n_y[a] or gap_of(a, b) >= 1.0)


## Dijkstra with penalties. o: forbid, fish, pen (per node entered), jump_pen (per real jump), ok (mask).
func dij(src: Array, o := {}) -> Dictionary:
	var forbid := int(o.get("forbid", 0))
	var fish := bool(o.get("fish", false))
	if fish:
		forbid |= NavScript.NOFISH
	var pen: PackedInt32Array = o.get("pen", PackedInt32Array())
	var ok: PackedByteArray = o.get("ok", PackedByteArray())
	var jump_pen := int(o.get("jump_pen", 0))
	var dist := PackedInt64Array()
	dist.resize(N)
	dist.fill(-1)
	var prev := PackedInt32Array()
	prev.resize(N)
	prev.fill(-1)
	var heap := PackedInt64Array()
	for s: int in src:
		if s >= 0:
			dist[s] = 0
			nav._push(heap, s)
	while not heap.is_empty():
		var key := nav._pop(heap)
		var a := int(key & 0xFFFFF)
		var da := int(key >> 20)
		if da > dist[a]:
			continue
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			var fl := e[k + 2]
			if fl & forbid != 0:
				continue
			var b := e[k]
			if not ok.is_empty() and ok[b] == 0:
				continue
			var ms := e[k + 1]
			if fish and fl & NavScript.WALK != 0:
				ms = int(ms / M.CARRY_RUN)
			if jump_pen > 0 and real_jump(a, b, fl):
				ms += jump_pen
			var nd := da + ms + (0 if pen.is_empty() else pen[b])
			if dist[b] < 0 or nd < dist[b]:
				dist[b] = nd
				prev[b] = a
				heap.append((nd << 20) | b)
				nav._up(heap, heap.size() - 1)
	return {"dist": dist, "prev": prev}


func thing_node(type: String, tag := "") -> int:
	for th: Dictionary in town.things:
		if th.type == type and (tag == "" or th.get("tag", "") == tag):
			return nav.node_at(th.x, th.z)
	return -1


func near_ground(type: String, tag: String) -> int:    # the dog ground nearest to a thing
	for th: Dictionary in town.things:
		if th.type == type and th.get("tag", "") == tag:
			var best := -1
			var bd := 999.0
			for a in N:
				if nav.n_class[a] == 0:
					var c := xz(a)
					var dd := Vector2(c.x - int(th.x), c.y - int(th.z)).length()
					if dd < bd:
						bd = dd
						best = a
			return best
	return -1


func mid_lane(pi: int) -> int:        # the dog ground at the middle height nearest the middle of a place
	var pl: Dictionary = town.places[pi]
	var best := -1
	var bd := 999.0
	for a in N:
		if nav.n_class[a] == 0 and town.place_of[nav.n_cell[a]] == pi and nav.n_y[a] == 6:
			var c := xz(a)
			var dd := Vector2(c.x - int(pl.ox) - 30, c.y - int(pl.oz) - 14).length()
			if dd < bd:
				bd = dd
				best = a
	return best


func _round_tiles(th: Dictionary) -> Array:
	var out: Array = []
	var pts: Array = th.round
	if pts.size() == 1:
		return [pts[0]]
	for k in pts.size() - 1:
		var a: Vector2i = pts[k]
		var b: Vector2i = pts[k + 1]
		var steps := maxi(absi(b.x - a.x), absi(b.y - a.y))
		for s in steps + 1:
			var p := Vector2i(a.x + int(round(float(b.x - a.x) * s / maxi(steps, 1))), a.y + int(round(float(b.y - a.y) * s / maxi(steps, 1))))
			if not (p in out):
				out.append(p)
	return out


func _add_ev(x: int, z: int, r: int, letter: String, y: int, id: int, w := 1, d := 1) -> void:
	for zz in range(z - r, z + d + r):
		for xx in range(x - r, x + w + r):
			if town.inside(xx, zz):
				var i := town.idx(xx, zz)
				if not ev.has(i):
					ev[i] = []
				ev[i].append([letter, y, id])


func _index() -> void:
	for th: Dictionary in town.things:
		var t: String = th.type
		if t in ["dog", "pack", "last"] or t == "leader":
			var tiles: Array = _round_tiles(th) if th.has("round") else [Vector2i(th.x, th.z)]
			var g := town.ground[town.idx(tiles[0].x, tiles[0].y)]
			var di := dogs.size()
			dogs.append({"id": th.id, "name": th.get("name", "leader:" + str(th.get("tag", ""))), "type": t, "tiles": tiles, "g": g, "kinds": th.get("kinds", "L")})
			for p: Vector2i in tiles:
				for dz in range(-5, 6):
					for dx in range(-5, 6):
						var x := p.x + dx
						var z := p.y + dz
						if not town.inside(x, z):
							continue
						var i := town.idx(x, z)
						var dd := Vector2(dx, dz).length()
						if dd <= SEE:
							if not seen_by.has(i):
								seen_by[i] = []
							if not (di in seen_by[i]):
								seen_by[i].append(di)
						if dd <= 2.0:
							if not under.has(i):
								under[i] = []
							if not (di in under[i]):
								under[i].append(di)
		elif t in ["find", "fish", "milk", "catnip", "secret", "lookout", "cat", "tin"]:
			_add_ev(th.x, th.z, 2, "F", th.y, th.id)
		elif t == "hide":
			_add_ev(th.x, th.z, 2, "H", town.ground[town.idx(th.x, th.z)], th.id, th.w, th.d)
		elif t == "hull":
			_add_ev(th.x, th.z, 2, "H", town.ground[town.idx(th.x, th.z)], th.id, th.w, th.d)
		elif t == "pigeons":
			_add_ev(th.x, th.z, 2, "Z", th.y, th.id)
		elif t in ["crow", "tiles", "puddle"]:
			_add_ev(th.x, th.z, 0, "Z", th.y, th.id, th.w, th.d)
		elif t == "loose":
			_add_ev(th.x, th.z, 2, "L", th.y, th.id)
	for i in town.w * town.d:
		if town.cell[i] == TownScript.BLOCK and TownScript.BLOCKS[town.block_name(i)][0] == "machine":
			_add_ev(i % town.w, i / town.w, 2, "L", town.top[i], -2)
		if town.cell[i] in [TownScript.STAIRS, TownScript.GATE, TownScript.OPENING]:
			_add_ev(i % town.w, i / town.w, 2, "C", town.ground[i], -3)


func events_at(a: int) -> String:       # the letters of what there is to do on this node
	var i := nav.n_cell[a]
	var y := nav.n_y[a]
	var out := ""
	if ev.has(i):
		for e: Array in ev[i]:
			var l: String = e[0]
			var dy := absi(int(e[1]) - y)
			var hit := false
			match l:
				"F": hit = dy <= 2
				"L": hit = dy <= 2 and not strict
				"H": hit = dy <= 1
				"Z": hit = dy <= 1 if int(e[2]) >= 0 and town.things[int(e[2])].type == "pigeons" else dy == 0
				"C": hit = dy <= 1 and nav.n_class[a] <= 1 and town.cell[i] != TownScript.STAIRS and not strict
			if hit and not (l in out):
				out += l
	if nav.n_class[a] == 3 and nav.n_narrow[a] == 1 and not ("Z" in out):
		out += "Z"
	if strict:
		return out
	if seen_by.has(i):
		for di: int in seen_by[i]:
			var h := y - int(dogs[di].g)
			if dogs[di].type in ["dog", "pack", "leader"] and h > -1 and h < 2 and not ("D" in out):
				out += "D"
	if under.has(i):
		for di: int in under[i]:
			if dogs[di].type in ["dog", "pack", "leader"] and y - int(dogs[di].g) >= 2 and not ("P" in out):
				out += "P"
	return out


## Everything about one route.
func stats(p: PackedInt32Array, fish: bool, with_pack: bool) -> Dictionary:
	var s := {"ms": 0, "jumps": 0, "timed": 0, "hard": 0, "drops": 0, "dogs": {}, "below": {}, "hides": {}, "ground": 0, "roof": 0, "quiet": [], "longest": 0, "hazard": {}, "len": p.size()}
	var last_t := 0
	var last_a := p[0] if p.size() > 0 else -1
	for k in p.size():
		var a := p[k]
		used[a] = 1
		var busy := false
		if k > 0:
			var e := edge(p[k - 1], a)
			var ms := int(e[0])
			var fl := int(e[1])
			if fish and fl & NavScript.WALK != 0:
				ms = int(ms / M.CARRY_RUN)
			s.ms += ms
			if real_jump(p[k - 1], a, fl):
				s.jumps += 1
				if fl & TIMED != 0:
					s.timed += 1
					busy = true
				if fl & HARDF != 0:
					s.hard += 1
			elif fl & NavScript.JUMP != 0:
				s.drops += 1
		if nav.n_class[a] == 0:
			s.ground += 1
		elif nav.number(a) >= 6:
			s.roof += 1
		var i := nav.n_cell[a]
		var y := nav.n_y[a]
		if seen_by.has(i):
			for di: int in seen_by[i]:
				var h := y - int(dogs[di].g)
				if h > -1 and h < 2 and (dogs[di].type == "dog" or (with_pack and dogs[di].type == "pack")):
					s.dogs[dogs[di].name] = true
		if under.has(i):
			for di: int in under[i]:
				if y - int(dogs[di].g) >= 2 and (dogs[di].type == "dog" or (with_pack and dogs[di].type == "pack")):
					s.below[dogs[di].name] = true
		if ev.has(i):
			for e2: Array in ev[i]:
				if e2[0] == "H" and absi(int(e2[1]) - y) <= 1:
					s.hides[int(e2[2])] = true
				if e2[0] == "Z" and absi(int(e2[1]) - y) <= 1 and int(e2[2]) >= 0:
					s.hazard[int(e2[2])] = true
		if events_at(a) != "":
			busy = true
		if busy or k == p.size() - 1:
			var quiet: int = int(s.ms) - last_t
			if quiet > int(s.longest):
				s.longest = quiet
			if quiet > QUIET:
				s.quiet.append("%.1fs from %s to %s" % [quiet / 1000.0, loc(last_a), loc(a)])
			last_t = s.ms
			last_a = a
	return s


func near_pen(paths: Array, r: int, ms: int) -> PackedInt32Array:   # a penalty on every node within r tiles of earlier routes
	var hot := {}
	for p: PackedInt32Array in paths:
		for a in p:
			var q := xz(a)
			for dz in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if town.inside(q.x + dx, q.y + dz):
						hot[town.idx(q.x + dx, q.y + dz)] = true
	var pen := PackedInt32Array()
	pen.resize(N)
	for a in N:
		if hot.has(nav.n_cell[a]):
			pen[a] = ms
	return pen


func overlap(p: PackedInt32Array, q: PackedInt32Array) -> float:    # the share of p's tiles within 2 tiles of q
	var hot := {}
	for a in q:
		var c := xz(a)
		for dz in range(-2, 3):
			for dx in range(-2, 3):
				hot[Vector2i(c.x + dx, c.y + dz)] = true
	var k := 0
	for a in p:
		if hot.has(xz(a)):
			k += 1
	return float(k) / maxi(p.size(), 1)


# ---------- the shape ----------

func _shape() -> void:
	print("== SHAPE ==")
	# lane widths: for each dog-ground tile the shorter of its row run and column run
	var hist := {}
	for z in town.d:
		for x in town.w:
			var i := town.idx(x, z)
			if town.cell[i] != TownScript.LANE:
				continue
			var g := town.ground[i]
			var rx := 1
			var xx := x - 1
			while xx >= 0 and town.cell[town.idx(xx, z)] == TownScript.LANE and town.ground[town.idx(xx, z)] == g:
				rx += 1
				xx -= 1
			xx = x + 1
			while xx < town.w and town.cell[town.idx(xx, z)] == TownScript.LANE and town.ground[town.idx(xx, z)] == g:
				rx += 1
				xx += 1
			var rz := 1
			var zz := z - 1
			while zz >= 0 and town.cell[town.idx(x, zz)] == TownScript.LANE and town.ground[town.idx(x, zz)] == g:
				rz += 1
				zz -= 1
			zz = z + 1
			while zz < town.d and town.cell[town.idx(x, zz)] == TownScript.LANE and town.ground[town.idx(x, zz)] == g:
				rz += 1
				zz += 1
			var wdt := mini(rx, rz)
			hist[wdt] = int(hist.get(wdt, 0)) + 1
	var keys := hist.keys()
	keys.sort()
	var txt := ""
	for k in keys:
		txt += " %d wide=%d" % [k, hist[k]]
	print("lane tiles by the narrow way across:" + txt)
	# tops by number
	var nums := {}
	for a in N:
		if nav.n_class[a] >= 2:
			var k := nav.number(a)
			nums[k] = int(nums.get(k, 0)) + 1
	keys = nums.keys()
	keys.sort()
	txt = ""
	for k in keys:
		txt += " %d:%d" % [k, nums[k]]
	print("tops a cat stands on, by their number over their own ground:" + txt)
	# how alike are the four places: the same local tile holds the same kind of cell at the same height
	for pa in 4:
		for pb in range(pa + 1, 4):
			var A: Dictionary = town.places[pa]
			var B: Dictionary = town.places[pb]
			var same := 0
			var tot := 0
			for z in 34:
				for x in 60:
					var i := town.idx(int(A.ox) + x, int(A.oz) + z)
					var j := town.idx(int(B.ox) + x, int(B.oz) + z)
					tot += 1
					if town.cell[i] == town.cell[j] and town.top[i] == town.top[j]:
						same += 1
			print("alike %s and %s: %d%% of tiles hold the same cell at the same height" % [A.id, B.id, int(round(100.0 * same / tot))])
	# roof slabs: joined tiles of the same top height
	var seen := PackedByteArray()
	seen.resize(town.w * town.d)
	var slabs: Array = []
	for i in town.w * town.d:
		if seen[i] == 1 or town.cell[i] != TownScript.BLOCK or town.top[i] - town.ground[i] < 6:
			continue
		var stack := [i]
		seen[i] = 1
		var sz := 0
		var x0 := 999
		var x1 := -1
		var z0 := 999
		var z1 := -1
		while not stack.is_empty():
			var c: int = stack.pop_back()
			sz += 1
			var cx := c % town.w
			var cz := c / town.w
			x0 = mini(x0, cx)
			x1 = maxi(x1, cx)
			z0 = mini(z0, cz)
			z1 = maxi(z1, cz)
			for dd: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if town.inside(cx + dd.x, cz + dd.y):
					var j := town.idx(cx + dd.x, cz + dd.y)
					if seen[j] == 0 and town.cell[j] == TownScript.BLOCK and town.top[j] == town.top[c]:
						seen[j] = 1
						stack.append(j)
		slabs.append([sz, x0, z0, x1, z1, town.top[i]])
	slabs.sort_custom(func(a, b): return a[0] > b[0])
	var big := 0
	var big_tiles := 0
	var all_tiles := 0
	for s: Array in slabs:
		all_tiles += int(s[0])
		if int(s[0]) >= 40:
			big += 1
			big_tiles += int(s[0])
	print("roof slabs (joined roof tiles of one height, 6 or more over their ground): %d slabs, %d tiles; %d slabs of 40 tiles or more hold %d tiles (%d%%)" % [slabs.size(), all_tiles, big, big_tiles, int(round(100.0 * big_tiles / maxi(all_tiles, 1)))])
	for k in mini(8, slabs.size()):
		print("  slab of %d tiles, town x %d..%d z %d..%d, top y%d" % [slabs[k][0], slabs[k][1], slabs[k][3], slabs[k][2], slabs[k][4], slabs[k][5]])


# ---------- roofs that are level with a lane ----------

func _flush() -> void:
	print("== ROOFS LEVEL WITH A LANE ==")
	var flush := {}
	for a in N:
		if nav.n_class[a] != 0:
			continue
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			if e[k + 2] & NavScript.WALK != 0 and nav.n_class[e[k]] == 2 and nav.number(e[k]) >= 6:
				flush[e[k]] = true
	# roofs reached from dog ground by walking only
	var q: Array = flush.keys()
	var got := {}
	for a: int in q:
		got[a] = true
	while not q.is_empty():
		var a: int = q.pop_back()
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			var b := e[k]
			if e[k + 2] & NavScript.WALK != 0 and nav.n_class[b] == 2 and not got.has(b):
				got[b] = true
				q.append(b)
	var roofs := 0
	for a in N:
		if nav.n_class[a] == 2 and nav.number(a) >= 6:
			roofs += 1
	var got6 := 0
	for a: int in got:
		if nav.number(a) >= 6:
			got6 += 1
	print("roof tiles a lane tile walks straight onto (no jump, no step): %d" % flush.size())
	print("roof tiles reached from a lane by walking only: %d of %d (%d%%)" % [got6, roofs, int(round(100.0 * got6 / maxi(roofs, 1)))])
	# jumps needed from home to stand over each dog
	var home := thing_node("home")
	var r := dij([home], {"jump_pen": 1000000})
	var by := {}
	var lines: Array = []
	for dg: Dictionary in dogs:
		if dg.type != "dog" and dg.type != "leader":
			continue
		var best := {2: -1, 4: -1, 6: -1}
		for a in N:
			var h := nav.n_y[a] - int(dg.g)
			if h < 2 or r.dist[a] < 0:
				continue
			var c := xz(a)
			var okp := false
			for p: Vector2i in dg.tiles:
				if Vector2(c.x - p.x, c.y - p.y).length() <= 2.9 and not _covered(p, int(dg.g)):
					okp = true
					break
			if not okp:
				continue
			var j := int(r.dist[a] / 1000000)
			for lv: int in [2, 4, 6]:
				if h >= lv and (int(best[lv]) < 0 or j < int(best[lv])):
					best[lv] = j
		lines.append("%s: real jumps from home to stand over it at 2+/4+/6+ = %d / %d / %d" % [dg.name, best[2], best[4], best[6]])
		var key := int(best[6])
		by[key] = int(by.get(key, 0)) + 1
	for l: String in lines:
		print("  " + l)
	print("dogs and leaders by the fewest real jumps from home to a perch 6 or more over them (-1 = no such perch): " + str(by))
	# who sees the cat on the home roof
	var hi := nav.n_cell[home]
	if seen_by.has(hi):
		for di: int in seen_by[hi]:
			print("  home tile is within %d tiles of %s (dog ground y%d, home y%d)" % [int(SEE), dogs[di].name, dogs[di].g, nav.n_y[home]])
	for dg: Dictionary in dogs:
		var dmin := 999.0
		for p: Vector2i in dg.tiles:
			dmin = minf(dmin, Vector2(xz(home).x - p.x, xz(home).y - p.y).length())
		if dmin <= 8.0:
			print("  %s (%s) passes %.1f tiles from the home tile; its ground is y%d and home is y%d" % [dg.name, dg.kinds, dmin, dg.g, nav.n_y[home]])


func _covered(p: Vector2i, g: int) -> bool:
	var i := town.idx(p.x, p.y)
	if town.thin.has(i):
		for th: Dictionary in town.thin[i]:
			if int(th.y) > g and th.type != "wire" and th.type != "rail":
				return true
	return false


# ---------- the ways ----------

func _one(from: String, to: String, kind: String, p: PackedInt32Array, fish: bool, base_ms: int, first: PackedInt32Array) -> Dictionary:
	if p.size() < 2:
		print("ROUTE %s > %s | %s | none" % [from, to, kind])
		return {}
	strict = true
	var ss := stats(p, fish, fish)
	strict = false
	var s := stats(p, fish, fish)
	var ov := overlap(p, first) if first.size() > 0 else 1.0
	print("ROUTE %s > %s | %s | %.1fs | jumps %d (timed %d, hard %d) drops %d | dogs seen %d below %d | hides %d | hazards %d | dog-ground tiles %d roof tiles %d of %d | shares %d%% with the quickest | longest quiet %.1fs" % [
		from, to, kind, s.ms / 1000.0, s.jumps, s.timed, s.hard, s.drops, s.dogs.size(), s.below.size(), s.hides.size(), s.hazard.size(), s.ground, s.roof, s.len, int(round(ov * 100)), s.longest / 1000.0])
	for qs: String in s.quiet:
		print("    QUIET " + qs)
	print("    with no dogs dealt and only timed jumps, finds, hides and hazards counted: longest quiet %.1fs, stretches over 4s: %d" % [ss.longest / 1000.0, ss.quiet.size()])
	for qs: String in ss.quiet:
		print("    QUIET-STRICT " + qs)
	s.from = from
	s.to = to
	s.kind = kind
	return s


func _pair(from: String, a: int, to: String, b: int, fish: bool) -> void:
	if a < 0 or b < 0:
		print("ROUTE %s > %s: a node is missing" % [from, to])
		return
	var pa := xz(a)
	var pb := xz(b)
	var straight := Vector2(pa.x - pb.x, pa.y - pb.y).length() / (M.RUN * (M.CARRY_RUN if fish else 1.0))
	var o := {"fish": fish}
	var r := dij([a], o)
	if r.dist[b] < 0:
		print("ROUTE %s > %s | quickest | none%s" % [from, to, " (with the fish)" if fish else ""])
		return
	var quick := nav.path(r.prev, b)
	var sq := _one(from, to, "quickest" + (" with fish" if fish else ""), quick, fish, 0, PackedInt32Array())
	print("    straight line would take %.1fs: the quickest way is %.2f times that" % [straight, (sq.ms / 1000.0) / maxf(straight, 0.1)])
	# along the ground: every top that is not ground costs 5 seconds
	var pen := PackedInt32Array()
	pen.resize(N)
	for c in N:
		pen[c] = 0 if nav.n_class[c] <= 1 else 5000
	var o2 := o.duplicate()
	o2.pen = pen
	o2.jump_pen = 1500
	var rg := dij([a], o2)
	_one(from, to, "ground", nav.path(rg.prev, b), fish, 0, quick)
	# over the roofs: every tile of dog ground costs 20 seconds
	for c in N:
		pen[c] = 20000 if nav.n_class[c] == 0 else 0
	var o3 := o.duplicate()
	o3.pen = pen
	var rr := dij([a], o3)
	_one(from, to, "roofs", nav.path(rr.prev, b), fish, 0, quick)
	# unseen: every tile in a dog's sight costs 6 seconds
	for c in N:
		pen[c] = 0
		var i := nav.n_cell[c]
		if seen_by.has(i):
			for di: int in seen_by[i]:
				var h := nav.n_y[c] - int(dogs[di].g)
				if h > -1 and h < 2 and (dogs[di].type == "dog" or (fish and dogs[di].type == "pack")):
					pen[c] = 6000
	var o4 := o.duplicate()
	o4.pen = pen
	var ru := dij([a], o4)
	_one(from, to, "unseen", nav.path(ru.prev, b), fish, 0, quick)
	# other ways: keep off everything within 3 tiles of the ways already found
	var found: Array = [quick]
	var others := 0
	for k in 3:
		var o5 := o.duplicate()
		o5.pen = near_pen(found, 3, 1500)
		var ra := dij([a], o5)
		var alt := nav.path(ra.prev, b)
		var sa := _one(from, to, "other %d" % (k + 1), alt, fish, 0, quick)
		if not sa.is_empty() and overlap(alt, quick) < 0.5 and float(sa.ms) <= 1.5 * float(sq.ms):
			others += 1
		found.append(alt)
	print("    ways that share under half their tiles with the quickest and cost at most 1.5 times it: %d" % others)


func _routes() -> void:
	print("== WAYS ==")
	var home := thing_node("home")
	var posts := {"slip": thing_node("leader", "slip"), "arcade": thing_node("leader", "arcade"), "quay": thing_node("leader", "quay")}
	var sleeps := {"old": thing_node("sleep", "old"), "tomcat": thing_node("sleep", "tomcat"), "grey": thing_node("sleep", "grey"), "kitten": thing_node("sleep", "kitten")}
	for k: String in posts:
		_pair("home", home, "leader " + k, posts[k], false)
	for k: String in posts:
		for s: String in sleeps:
			_pair("leader " + k, posts[k], "sleep " + s, sleeps[s], true)
	# each place to its neighbour: the middle of the middle lane
	var mids: Array = []
	for pi in 4:
		mids.append(mid_lane(pi))
	for pi in 3:
		_pair(str(town.places[pi].id) + " middle lane", mids[pi], str(town.places[pi + 1].id) + " middle lane", mids[pi + 1], false)
		_pair(str(town.places[pi + 1].id) + " middle lane", mids[pi + 1], str(town.places[pi].id) + " middle lane", mids[pi], false)
	_pair("home", home, "way out road", thing_node("way_out", "road"), false)
	_pair("home", home, "way out wall (the ground before it)", near_ground("way_out", "wall"), false)
	_pair("home", home, "way out shutter (the ground before it)", near_ground("way_out", "shutter"), false)


# ---------- the pure roof line through each place ----------

func _roof_lines() -> void:
	print("== THE ROOF LINE THROUGH EACH PLACE ==")
	for pi in 4:
		var pl: Dictionary = town.places[pi]
		var ok := PackedByteArray()
		ok.resize(N)
		var west: Array = []
		var east: Array = []
		for a in N:
			if town.place_of[nav.n_cell[a]] != pi or nav.n_class[a] == 0:
				continue
			ok[a] = 1
			var lx := xz(a).x - int(pl.ox)
			if nav.number(a) >= 6 and nav.n_class[a] == 2:
				if lx >= 3 and lx <= 14:
					west.append(a)
				elif lx >= 45 and lx <= 56:
					east.append(a)
		var r := dij(west, {"ok": ok})
		var best := -1
		for b: int in east:
			if r.dist[b] >= 0 and (best < 0 or r.dist[b] < r.dist[best]):
				best = b
		if best < 0:
			print("ROOFLINE %s: no way from the west roofs to the east roofs that stays off dog ground" % pl.id)
			continue
		var p := nav.path(r.prev, best)
		var s := stats(p, false, false)
		var haz := ""
		for id: int in s.hazard:
			var th: Dictionary = town.things[id]
			haz += " %s@%d,%d" % [th.type, th.x - int(pl.ox), th.z - int(pl.oz)]
		print("ROOFLINE %s: %.1fs from %s to %s | jumps %d (timed %d, hard %d) drops %d | things that knock a cat down on it:%s | dogs it passes over: %d | longest quiet %.1fs" % [
			pl.id, s.ms / 1000.0, loc(p[0]), loc(best), s.jumps, s.timed, s.hard, s.drops, haz if haz != "" else " none", s.below.size(), s.longest / 1000.0])
		# the same line with every hazard forbidden
		var ok2 := ok.duplicate()
		var hz := 0
		for a in N:
			if ok[a] == 1 and "Z" in events_at(a):
				ok2[a] = 0
				hz += 1
		var r2 := dij(west, {"ok": ok2})
		var best2 := -1
		for b: int in east:
			if r2.dist[b] >= 0 and (best2 < 0 or r2.dist[b] < r2.dist[best2]):
				best2 = b
		if best2 < 0:
			print("    with every hazard tile (%d) forbidden there is no roof line: the hazards force a choice" % hz)
		else:
			var s2 := stats(nav.path(r2.prev, best2), false, false)
			print("    with every hazard tile (%d) forbidden the roof line takes %.1fs (%+.1fs), jumps %d (timed %d, hard %d)" % [hz, s2.ms / 1000.0, (s2.ms - s.ms) / 1000.0, s2.jumps, s2.timed, s2.hard])
		# easy jumps only
		var r3 := dij(west, {"ok": ok, "forbid": TIMED})
		var best3 := -1
		for b: int in east:
			if r3.dist[b] >= 0 and (best3 < 0 or r3.dist[b] < r3.dist[best3]):
				best3 = b
		print("    with easy jumps only: %s" % ("%.1fs" % (r3.dist[best3] / 1000.0) if best3 >= 0 else "no roof line"))
		# a second and a third line
		var found: Array = [p]
		for k in 2:
			var ra := dij(west, {"ok": ok, "pen": near_pen(found, 2, 1500)})
			var bb := -1
			for b: int in east:
				if ra.dist[b] >= 0 and (bb < 0 or ra.dist[b] < ra.dist[bb]):
					bb = b
			if bb >= 0:
				var alt := nav.path(ra.prev, bb)
				var sa := stats(alt, false, false)
				print("    another roof line: %.1fs, jumps %d (timed %d, hard %d), shares %d%% with the first" % [sa.ms / 1000.0, sa.jumps, sa.timed, sa.hard, int(round(overlap(alt, p) * 100))])
				found.append(alt)
	# from valley to valley without touching dog ground
	var ok := PackedByteArray()
	ok.resize(N)
	for a in N:
		ok[a] = 0 if nav.n_class[a] == 0 else 1
	var home := thing_node("home")
	var r := dij([home], {"ok": ok})
	for nm: Array in [["leader", "slip"], ["leader", "arcade"], ["leader", "quay"], ["sleep", "grey"], ["sleep", "tomcat"], ["sleep", "kitten"]]:
		var b := thing_node(nm[0], nm[1])
		# the nearest top to the target that is not dog ground
		var best := -1
		var bd := 999.0
		var tb := xz(b)
		for a in N:
			if r.dist[a] >= 0:
				var c := xz(a)
				var dd := Vector2(c.x - tb.x, c.y - tb.y).length()
				if dd < bd:
					bd = dd
					best = a
		print("OFF THE GROUND from home toward %s %s: gets within %.1f tiles of it (at %s) in %.1fs without touching dog ground" % [nm[0], nm[1], bd, loc(best), r.dist[best] / 1000.0])


# ---------- ambush ----------

func _ambush() -> void:
	if not quiet:
		print("== PERCHES OVER EACH DOG ==")
	var home := thing_node("home")
	var easy := dij([home], {"forbid": TIMED})
	var norm := dij([home], {"forbid": HARDF})
	var full := dij([home], {})
	var none := 0
	var no_skill := 0
	var top_free := 0
	var count := 0
	var sum_p := 0
	var free: Array = []          # the posts whose every perch is reached with easy jumps only
	for dg: Dictionary in dogs:
		var per := {}            # node -> height over the dog
		for a in N:
			var h := nav.n_y[a] - int(dg.g)
			if h < 2 or full.dist[a] < 0:
				continue
			var c := xz(a)
			var reach := 1.0 + M.RUN * sqrt(2.0 * h / (M.G * M.FALL)) * 0.5 + M.PULL_R    # a step off at half a run, plus the pull
			for p: Vector2i in dg.tiles:
				if Vector2(c.x - p.x, c.y - p.y).length() <= reach and not _covered(p, int(dg.g)) and _line_clear(c, p, nav.n_y[a]):
					per[a] = h
					break
		var by := {}
		var hi := 0
		var hi_easy := 0
		var skill := 0
		var hi_skill := 0
		for a: int in per:
			var h: int = per[a]
			var band := mini(h / 2 * 2, 8)
			by[band] = int(by.get(band, 0)) + 1
			hi = maxi(hi, h)
			if easy.dist[a] >= 0:
				hi_easy = maxi(hi_easy, h)
			else:
				skill += 1
				hi_skill = maxi(hi_skill, h)
		var cov := 0
		for p: Vector2i in dg.tiles:
			if _covered(p, int(dg.g)):
				cov += 1
		if not quiet:
			print("PERCH %s %s (%s): perches %d by height %s | highest %d, highest reached with easy jumps only %d | perches that need a timed jump or better: %d (highest %d) | round tiles under a roof: %d of %d" % [
			dg.type, dg.name, dg.kinds, per.size(), str(by), hi, hi_easy, skill, hi_skill, cov, dg.tiles.size()])
		if dg.type in ["dog", "pack"]:
			count += 1
			sum_p += per.size()
			if per.is_empty():
				none += 1
			if skill == 0:
				no_skill += 1
				free.append(dg.name)
			if hi_easy >= hi:
				top_free += 1
	amb = {"posts": count, "none": none, "no_skill": no_skill, "top_free": top_free, "mean": sum_p / maxi(count, 1), "free": free}
	if quiet:
		return
	print("PERCH TOTAL: %d dog and pack posts | mean perches over one %d | with no perch %d | with no perch that needs skill %d | whose highest perch is reached with easy jumps only %d" % [count, sum_p / maxi(count, 1), none, no_skill, top_free])


func _line_clear(c: Vector2i, p: Vector2i, y: int) -> bool:    # nothing taller than the perch between it and the dog
	var steps := maxi(absi(p.x - c.x), absi(p.y - c.y)) * 2
	for s in range(1, steps):
		var u := float(s) / steps
		var x := int(floor(c.x + 0.5 + (p.x - c.x) * u))
		var z := int(floor(c.y + 0.5 + (p.y - c.y) * u))
		var j := town.idx(x, z)
		if town.cell[j] == TownScript.CLIFF or town.top[j] > y:
			return false
	return true


# ---------- the first minute ----------

func _teach() -> void:
	print("== THE FIRST MINUTE ==")
	var home := thing_node("home")
	var tin := near_ground("tin", "")
	if home < 0 or tin < 0:
		print("no home or no tin")
		return
	var r := dij([home], {})
	var p := nav.path(r.prev, tin)
	var txt := ""
	for k in range(1, p.size()):
		var e := edge(p[k - 1], p[k])
		var fl := int(e[1])
		if real_jump(p[k - 1], p[k], fl):
			txt += " JUMP(%s) at %s;" % ["hard" if fl & HARDF != 0 else ("timed" if fl & TIMED != 0 else "easy"), loc(p[k])]
		elif fl & NavScript.JUMP != 0:
			txt += " drop %d at %s;" % [nav.n_y[p[k - 1]] - nav.n_y[p[k]], loc(p[k])]
	print("home to the lane by the tin (%s): %.1fs:%s" % [loc(tin), r.dist[tin] / 1000.0, txt])
	var nj := dij([home], {"jump_pen": 1000000})
	var zero := 0
	var zero_ground := 0
	for a in N:
		if nj.dist[a] >= 0 and nj.dist[a] < 1000000:
			zero += 1
			if nav.n_class[a] == 0:
				zero_ground += 1
	print("from the home roof with no jump pressed: %d tops are reached (%d of them dog ground)" % [zero, zero_ground])
	var back := dij([tin], {})
	var pb := nav.path(back.prev, home)
	txt = ""
	for k in range(1, pb.size()):
		var e := edge(pb[k - 1], pb[k])
		var fl := int(e[1])
		if real_jump(pb[k - 1], pb[k], fl):
			txt += " jump %+d (%s) to %s;" % [nav.n_y[pb[k]] - nav.n_y[pb[k - 1]], "hard" if fl & HARDF != 0 else ("timed" if fl & TIMED != 0 else "easy"), loc(pb[k])]
	print("the lane back to the home roof: %.1fs:%s" % [back.dist[home] / 1000.0, txt])


# ---------- dead space ----------

func _dead() -> void:
	print("== TILES NOBODY HAS A REASON TO STAND ON ==")
	var reason := PackedByteArray()
	reason.resize(N)
	# near a route
	var hot := {}
	for a in N:
		if used[a] == 1:
			var c := xz(a)
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					hot[Vector2i(c.x + dx, c.y + dz)] = true
	# a perch over a dog: within 3 tiles of a round and 2 or more above it
	for a in N:
		var i := nav.n_cell[a]
		if hot.has(xz(a)) and used[a] == 1:
			reason[a] = 1
		if events_at(a) != "":
			reason[a] = 1
		if nav.n_class[a] >= 2 and nav.number(a) <= 4:
			reason[a] = 1                    # a step of a ladder
		if nav.n_class[a] == 3:
			reason[a] = 1
		if reason[a] == 0:
			var c := xz(a)
			for dg: Dictionary in dogs:
				var h := nav.n_y[a] - int(dg.g)
				if h < 2:
					continue
				for p: Vector2i in dg.tiles:
					if absi(c.x - p.x) <= 3 and absi(c.y - p.y) <= 3:
						reason[a] = 1
						break
				if reason[a] == 1:
					break
	for pi in 4:
		var pl: Dictionary = town.places[pi]
		var tot := {0: 0, 1: 0, 2: 0}
		var dead := {0: 0, 1: 0, 2: 0}
		for a in N:
			if town.place_of[nav.n_cell[a]] != pi:
				continue
			var k := 0 if nav.n_class[a] == 0 else (1 if nav.n_class[a] == 1 else 2)
			tot[k] += 1
			if reason[a] == 0:
				dead[k] += 1
		print("DEAD %s: dog ground %d of %d (%d%%) | cat-only ground %d of %d | roofs and other tops %d of %d (%d%%)" % [pl.id, dead[0], tot[0], int(round(100.0 * dead[0] / maxi(tot[0], 1))), dead[1], tot[1], dead[2], tot[2], int(round(100.0 * dead[2] / maxi(tot[2], 1)))])
	# the largest dead patches
	var seen := {}
	var patches: Array = []
	for a in N:
		if reason[a] == 1 or seen.has(a):
			continue
		var stack := [a]
		seen[a] = true
		var sz := 0
		var x0 := 999
		var x1 := -1
		var z0 := 999
		var z1 := -1
		while not stack.is_empty():
			var c: int = stack.pop_back()
			sz += 1
			var q := xz(c)
			x0 = mini(x0, q.x)
			x1 = maxi(x1, q.x)
			z0 = mini(z0, q.y)
			z1 = maxi(z1, q.y)
			var e: PackedInt32Array = nav.adj[c]
			for k in range(0, e.size(), 3):
				if e[k + 2] & NavScript.WALK != 0 and reason[e[k]] == 0 and not seen.has(e[k]):
					seen[e[k]] = true
					stack.append(e[k])
		patches.append([sz, loc(a), x1 - x0 + 1, z1 - z0 + 1, "dog ground" if nav.n_class[a] == 0 else "tops"])
	patches.sort_custom(func(a, b): return a[0] > b[0])
	for k in mini(12, patches.size()):
		print("  dead patch of %d tiles starting at %s, %d by %d, %s" % patches[k])


# ---------- the doors between the valleys ----------

func _doors() -> void:
	print("== THE DOORS BETWEEN THE VALLEYS ==")
	var home := thing_node("home")
	for bx: int in [60, 120, 180]:
		# ground doors: runs of dog-ground tiles in the column west of the border that walk east across it
		var zs: Array = []
		var tops := 0
		var top_list := ""
		for a in N:
			var c := xz(a)
			var e: PackedInt32Array = nav.adj[a]
			for k in range(0, e.size(), 3):
				var q := xz(e[k])
				if c.x < bx and q.x >= bx:
					if nav.n_class[a] == 0 and nav.n_class[e[k]] == 0 and e[k + 2] & NavScript.WALK != 0 and c.x == bx - 1 and q.y == c.y:
						zs.append(c.y)
					elif nav.n_class[a] != 0 and nav.n_class[e[k]] != 0:
						tops += 1
						if tops <= 6:
							top_list += " %s>%s" % [loc(a), loc(e[k])]
		zs.sort()
		var runs: Array = []
		for z: int in zs:
			if runs.is_empty() or z != int(runs[-1][1]) + 1:
				runs.append([z, z])
			else:
				runs[-1][1] = z
		var txt := ""
		for r: Array in runs:
			txt += " rows z %d..%d (%d wide, ground y%d)" % [int(r[0]) - 2, int(r[1]) - 2, int(r[1]) - int(r[0]) + 1, town.ground[town.idx(bx, int(r[0]))]]
		print("DOOR at town x=%d: ground doors: %d:%s | moves between tops that cross it: %d%s" % [bx, runs.size(), txt, tops, top_list])
		# shut the ground door: is the far side still reached from home?
		var ok := PackedByteArray()
		ok.resize(N)
		ok.fill(1)
		for a in N:
			var c := xz(a)
			if nav.n_class[a] == 0 and absi(c.x - bx) <= 2:
				ok[a] = 0
		var r := dij([home], {"ok": ok})
		var far := 0
		var far_all := 0
		for a in N:
			var c := xz(a)
			var beyond := (c.x < bx - 3) if bx == 60 else (c.x > bx + 3)
			if beyond:
				far_all += 1
				if r.dist[a] >= 0:
					far += 1
		print("    with the dog ground within 2 tiles of the border shut: %d of %d tops on the far side from home are still reached" % [far, far_all])
		var near := ""
		for dg: Dictionary in dogs:
			for p: Vector2i in dg.tiles:
				if absi(p.x - bx) <= 6:
					near += " %s(%s)" % [dg.name, dg.kinds]
					break
		print("    dog posts within 6 tiles of the border:%s" % near)


# ---------- what a jump buys ----------

func _need_jump() -> void:
	print("== WHAT A JUMP BUYS ==")
	var home := thing_node("home")
	var nj := dij([home], {"jump_pen": 1000000})
	var easy := dij([home], {"forbid": TIMED})
	var full := dij([home], {})
	var need := {}
	var no_easy := 0
	var all := 0
	for a in N:
		if full.dist[a] < 0:
			continue
		all += 1
		if easy.dist[a] < 0:
			no_easy += 1
		var j := int(nj.dist[a] / 1000000)
		var key := "class %d number %d" % [nav.n_class[a], nav.number(a)]
		if j > 0:
			need[key] = int(need.get(key, 0)) + 1
	print("tops reached from home: %d | tops that need a timed jump, a claw catch or a bounce: %d" % [all, no_easy])
	print("tops that need at least one real jump, by class (2 solid top, 3 thin top) and number: " + str(need))
	for nm: Array in [["leader", "slip"], ["leader", "arcade"], ["leader", "quay"], ["sleep", "grey"], ["sleep", "tomcat"], ["sleep", "kitten"], ["way_out", "road"]]:
		var b := thing_node(nm[0], nm[1])
		var pj := nav.path(nj.prev, b)
		var real_ms := 0
		for k in range(1, pj.size()):
			real_ms += int(edge(pj[k - 1], pj[k])[0])
		print("home to %s %s: with every jump %.1fs | easy jumps only %.1fs | fewest real jumps %d, and that way takes %.1fs" % [nm[0], nm[1], full.dist[b] / 1000.0, easy.dist[b] / 1000.0, int(nj.dist[b] / 1000000), real_ms / 1000.0])


# ---------- the home roof ----------

func home_roof() -> Array:       # the tops joined to the home tile by walking on one height, off dog ground
	var home := thing_node("home")
	var roof: Array = []
	if home < 0:
		return roof
	var seen := {home: true}
	var q := [home]
	while not q.is_empty():
		var a: int = q.pop_back()
		roof.append(a)
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			var b := e[k]
			if e[k + 2] & NavScript.WALK != 0 and nav.n_class[b] == 2 and nav.n_y[b] == nav.n_y[a] and not seen.has(b) and roof.size() < 400:
				seen[b] = true
				q.append(b)
	return roof


func home_roof_flush(roof: Array) -> int:   # how many of them are one walked step from dog ground
	var flush := 0
	for a: int in roof:
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			if e[k + 2] & NavScript.WALK != 0 and nav.n_class[e[k]] == 0:
				flush += 1
				break
	return flush


func _home_roof() -> void:
	print("== THE HOME ROOF ==")
	var roof := home_roof()
	if roof.is_empty():
		print("no home thing")
		return
	var y := nav.n_y[roof[0]]
	print("home roof tiles at y%d: %d | of them with a dog-ground tile one walked step away: %d" % [y, roof.size(), home_roof_flush(roof)])
	for dg: Dictionary in dogs:
		if int(dg.g) != y:
			continue
		var in5 := 0
		var in7 := 0
		var dmin := 99.0
		for a: int in roof:
			var c := xz(a)
			var dd := 99.0
			for p: Vector2i in dg.tiles:
				dd = minf(dd, Vector2(c.x - p.x, c.y - p.y).length())
			dmin = minf(dmin, dd)
			if dd <= 5.0:
				in5 += 1
			if dd <= 7.0:
				in7 += 1
		if dmin <= 7.0:
			print("  %s (%s), on the same level: nearest roof tile %.1f tiles from its round; roof tiles within a terrier's 5: %d, within a whippet's 7: %d of %d" % [dg.name, dg.kinds, dmin, in5, in7, roof.size()])


# ---------- the ground a fight starts on ----------

func _arenas() -> void:
	print("== THE GROUND A FIGHT STARTS ON ==")
	# free-standing low blocks: a box, a crate or a counter with dog ground on three or four sides
	for pi in 4:
		var free := 0
		var wall := 0
		for i in town.w * town.d:
			if town.place_of[i] != pi or town.cell[i] != TownScript.BLOCK or town.top[i] - town.ground[i] > 4:
				continue
			var x := i % town.w
			var z := i / town.w
			var k := 0
			for dd: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if town.inside(x + dd.x, z + dd.y) and town.is_dog_ground(town.idx(x + dd.x, z + dd.y)):
					k += 1
			if k >= 3:
				free += 1
			elif k >= 1:
				wall += 1
		print("ISLANDS %s: low tops (2 or 4) with dog ground on three or four sides: %d | low tops against a wall: %d" % [town.places[pi].id, free, wall])
	var narrow := 0
	var count := 0
	var lines: Array = []
	for dg: Dictionary in dogs:
		if not (dg.type in ["dog", "pack", "leader"]):
			continue
		count += 1
		# the dog ground within 7 tiles of the post, joined by walking on one level
		var p0: Vector2i = dg.tiles[0]
		var start := nav.node_at(p0.x, p0.y, int(dg.g))
		if start < 0:
			continue
		var seen := {start: true}
		var q := [start]
		var x0 := 999
		var x1 := -1
		var z0 := 999
		var z1 := -1
		while not q.is_empty():
			var a: int = q.pop_back()
			var c := xz(a)
			x0 = mini(x0, c.x)
			x1 = maxi(x1, c.x)
			z0 = mini(z0, c.y)
			z1 = maxi(z1, c.y)
			var e: PackedInt32Array = nav.adj[a]
			for k in range(0, e.size(), 3):
				var b := e[k]
				if e[k + 2] & NavScript.WALK != 0 and nav.n_class[b] == 0 and nav.n_y[b] == nav.n_y[a] and not seen.has(b):
					var cb := xz(b)
					if Vector2(cb.x - p0.x, cb.y - p0.y).length() <= 7.0:
						seen[b] = true
						q.append(b)
		var short := mini(x1 - x0 + 1, z1 - z0 + 1)
		# low tops inside that ground's box
		var low := 0
		for z in range(z0, z1 + 1):
			for x in range(x0, x1 + 1):
				var i := town.idx(x, z)
				if town.cell[i] == TownScript.BLOCK and town.top[i] - town.ground[i] <= 4 and town.ground[i] == int(dg.g):
					low += 1
		if short <= 4:
			narrow += 1
		lines.append("%s %s: flat ground within 7 tiles: %d tiles in a box %d by %d | low tops inside it: %d" % [dg.type, dg.name, seen.size(), x1 - x0 + 1, z1 - z0 + 1, low])
	for l: String in lines:
		print("  " + l)
	print("ARENA TOTAL: %d posts | on flat ground no more than 4 tiles across: %d" % [count, narrow])


# ---------- what knocks a roof runner down ----------

func _hazards() -> void:
	print("== WHAT KNOCKS A ROOF RUNNER DOWN ==")
	var by := {}
	for th: Dictionary in town.things:
		if th.type in ["pigeons", "crow", "tiles", "puddle", "wire", "rail", "line", "awning"]:
			var key := "%s %s" % [town.places[th.place].id, th.type]
			by[key] = int(by.get(key, 0)) + 1
	print(str(by))
	var tin := 0
	for i in town.w * town.d:
		if town.cell[i] == TownScript.BLOCK and town.block_name(i) in ["tin", "wall", "post"]:
			tin += 1
	print("tiles of tin roof, wall top or post in the whole town: %d" % tin)
	var haz := 0
	var roofs := 0
	strict = true
	for a in N:
		if nav.n_class[a] >= 2 and nav.number(a) >= 6:
			roofs += 1
			if "Z" in events_at(a):
				haz += 1
	strict = false
	print("roof tiles (6 or more over their ground): %d | of them inside a hazard: %d (%d%%)" % [roofs, haz, int(round(100.0 * haz / maxi(roofs, 1)))])
	# the dog ground used by the roof way east from home
	var pen := PackedInt32Array()
	pen.resize(N)
	for c in N:
		pen[c] = 20000 if nav.n_class[c] == 0 else 0
	var home := thing_node("home")
	var r := dij([home], {"pen": pen})
	for nm: Array in [["leader", "arcade"], ["sleep", "grey"], ["leader", "quay"]]:
		var b := thing_node(nm[0], nm[1])
		var p := nav.path(r.prev, b)
		var txt := ""
		for a in p:
			if nav.n_class[a] == 0:
				txt += " " + loc(a) + ";"
		print("the roof way from home to %s %s must touch this dog ground:%s" % [nm[0], nm[1], txt])
