extends "res://levels/checks/challenge/measure.gd"
## The table of numbers the rebuilt town must reach, for the whole town and for each place.
##   godot --headless --path . --script res://levels/checks/challenge/numbers.gd
##   ... -- --no-checks        leave out the last row (the level checks), which takes the longest
## Every line starts with NUM, so a run is compared with the one before by: grep ^NUM
## Dogs are counted as if every post were filled, and sight is distance only. Nobody has played it.

const Lib := preload("res://levels/checks/check_lib.gd")
const RIBS := [60, 120, 180]

var home := -1
var full: Dictionary
var _dij := {}
var table: Array = []             # [measure number, what, target, now, passes], one for each row of the acceptance table


func _initialize() -> void:
	quiet = true
	town = TownScript.new()
	town.load_places()
	nav = NavScript.new()
	nav.build(town)
	N = nav.n
	used.resize(N)
	_index()
	home = thing_node("home")
	full = dij([home], {})
	print("NUM town: %d places, %dx%d tiles, %d tops, %d things, %d data errors" % [town.places.size(), town.w, town.d, N, town.things.size(), town.errors.size()])
	_no_jump()
	_walked_roofs()
	_leaders()
	_straight()
	_slabs()
	_lines_over_roofs()
	_ribs()
	print("NUM 11 home roof tiles one step from dog ground: %d of %d" % [home_roof_flush(home_roof()), home_roof().size()])
	row(11, "home roof tiles one step from dog ground", "0", str(home_roof_flush(home_roof())), home_roof_flush(home_roof()) == 0)
	_ambush()
	var by := {}
	for nm: String in amb.free:
		var k := nm.get_slice("-", 0)
		by[k] = int(by.get(k, 0)) + 1
	print("NUM 12 posts whose every perch is free: %d of %d | by the first part of the post's name: %s" % [amb.no_skill, amb.posts, str(by)])
	row(12, "posts whose every perch is free", "0", "%d of %d" % [amb.no_skill, amb.posts], amb.no_skill == 0)
	_fish()
	_hidden_ground()
	if not ("--no-checks" in OS.get_cmdline_user_args()):
		_checks()
	table.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	print("TABLE | # | measure | must be | now | verdict")
	for r: Array in table:
		print("TABLE | %d | %s | %s | %s | %s" % [r[0], r[1], r[2], r[3], "PASS" if r[4] else "FAIL"])
	print("TABLE %d of %d measures pass" % [table.filter(func(r: Array) -> bool: return r[4]).size(), table.size()])
	quit(0)


func row(n: int, what: String, target: String, now: String, ok: bool) -> void:
	table.append([n, what, target, now, ok])


func place_id(a: int) -> String:
	var pi := town.place_of[nav.n_cell[a]]
	return str(town.places[pi].id) if pi >= 0 else "rock"


func per(d: Dictionary, of: Dictionary) -> String:      # "place 12% (34 of 280)" for every place
	var t := ""
	for k: String in of:
		t += " | %s %d%% (%d of %d)" % [k, int(round(100.0 * int(d.get(k, 0)) / maxi(int(of[k]), 1))), int(d.get(k, 0)), int(of[k])]
	return t


func from(a: int, fish: bool) -> Dictionary:             # the quickest ways from one top, kept
	var k := a * 2 + int(fish)
	if not _dij.has(k):
		_dij[k] = dij([a], {"fish": fish})
	return _dij[k]


func _no_jump() -> void:
	var nj := dij([home], {"jump_pen": 1000000})
	var zero := {}
	var all := {}
	var z := 0
	var n := 0
	for a in N:
		if full.dist[a] < 0:
			continue
		var id := place_id(a)
		n += 1
		all[id] = int(all.get(id, 0)) + 1
		if nj.dist[a] < 1000000:
			z += 1
			zero[id] = int(zero.get(id, 0)) + 1
	print("NUM 1 tops reached from home with no jump: %d%% (%d of %d)%s" % [int(round(100.0 * z / maxi(n, 1))), z, n, per(zero, all)])
	row(1, "tops reached from home with no jump", "under 25%", "%.0f%%" % (100.0 * z / n), 100.0 * z / n < 25.0)


func _walked_roofs() -> void:
	var got := {}
	var q: Array = []
	for a in N:
		if nav.n_class[a] != 0:
			continue
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			if e[k + 2] & NavScript.WALK != 0 and nav.n_class[e[k]] == 2 and not got.has(e[k]):
				got[e[k]] = true
				q.append(e[k])
	while not q.is_empty():
		var a: int = q.pop_back()
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			if e[k + 2] & NavScript.WALK != 0 and nav.n_class[e[k]] == 2 and not got.has(e[k]):
				got[e[k]] = true
				q.append(e[k])
	var w := {}
	var all := {}
	var wn := 0
	var n := 0
	for a in N:
		if nav.n_class[a] == 2 and nav.number(a) >= 6:
			var id := place_id(a)
			n += 1
			all[id] = int(all.get(id, 0)) + 1
			if got.has(a):
				wn += 1
				w[id] = int(w.get(id, 0)) + 1
	print("NUM 2 roof tiles walked onto from a lane: %d%% (%d of %d)%s" % [int(round(100.0 * wn / maxi(n, 1))), wn, n, per(w, all)])
	row(2, "roof tiles walked onto from a lane", "under 10%", "%.0f%%" % (100.0 * wn / n), 100.0 * wn / n < 10.0)


func _leaders() -> void:
	var t := ""
	var posts := {}
	for th: Dictionary in town.things:
		if th.type == "leader":
			var b := thing_node("leader", th.tag)
			posts[th.tag] = b
			t += " %s %.1f s" % [th.tag, full.dist[b] / 1000.0]
	print("NUM 3 home to each leader's post, quickest:%s" % t)
	var lo := 1e9
	for k: String in posts:
		lo = minf(lo, full.dist[posts[k]] / 1000.0)
	row(3, "home to each leader's post, quickest", "20 s or more each", t.strip_edges(), lo >= 20.0)
	# the same ways as the long form measures: home to the posts and the ways out, each post to each sleeping place with the fish, each middle lane to the next
	var pairs: Array = []
	for k: String in posts:
		pairs.append([home, posts[k], false])
		for th: Dictionary in town.things:
			if th.type == "sleep":
				pairs.append([posts[k], thing_node("sleep", th.tag), true])
	for th: Dictionary in town.things:
		if th.type == "way_out":
			pairs.append([home, near_ground("way_out", th.tag), false])
	for pi in 3:
		pairs.append([mid_lane(pi), mid_lane(pi + 1), false])
		pairs.append([mid_lane(pi + 1), mid_lane(pi), false])
	var rs: Array = []
	for pr: Array in pairs:
		var a: int = pr[0]
		var b: int = pr[1]
		if a < 0 or b < 0 or from(a, pr[2]).dist[b] < 0:
			continue
		var straight := Vector2(xz(a) - xz(b)).length() / (M.RUN * (M.CARRY_RUN if pr[2] else 1.0))
		if straight >= 1.0:
			rs.append(from(a, pr[2]).dist[b] / 1000.0 / straight)
	rs.sort()
	print("NUM 4 quickest way over the straight line: median %.2f, least %.2f, most %.2f, over %d ways" % [rs[rs.size() / 2], rs[0], rs[-1], rs.size()])
	row(4, "quickest way over the straight line, median", "1.4 or more", "%.2f" % rs[rs.size() / 2], rs[rs.size() / 2] >= 1.4)


func _on_lane(x: float, z: float, y: int) -> bool:
	var xi := int(floor(x))
	var zi := int(floor(z))
	if not town.inside(xi, zi):
		return false
	var i := town.idx(xi, zi)
	return town.cell[i] == TownScript.LANE and town.ground[i] == y and town.top[i] == y


func _straight() -> void:
	var best := {}
	var where := {}
	var over := {}
	var all := {}
	for a in N:
		if nav.n_class[a] != 0 or town.cell[nav.n_cell[a]] != TownScript.LANE:
			continue
		var c := xz(a)
		var id := place_id(a)
		var mine := 0.0
		for k in 36:
			var ang := deg_to_rad(k * 5.0)
			var dir := Vector2(cos(ang), sin(ang))
			var len := 0.0
			for sgn: float in [1.0, -1.0]:
				var t := 0.5
				while t < 80.0 and _on_lane(c.x + 0.5 + dir.x * t * sgn, c.y + 0.5 + dir.y * t * sgn, nav.n_y[a]):
					t += 0.5
				len += t - 0.5
			mine = maxf(mine, len)
		all[id] = int(all.get(id, 0)) + 1
		all["town"] = int(all.get("town", 0)) + 1
		if mine >= 20.0:
			over[id] = int(over.get(id, 0)) + 1
			over["town"] = int(over.get("town", 0)) + 1
		if mine > float(best.get(id, 0.0)):
			best[id] = mine
			where[id] = loc(a)
	var t := ""
	var top := 0.0
	for id: String in best:
		top = maxf(top, best[id])
		t += " | %s %.1f (through %s)" % [id, best[id], where[id]]
	print("NUM 5 longest straight run on dog ground at any angle: %.1f tiles%s" % [top, t])
	print("NUM 6 lane tiles on a straight of 20 or more:%s" % per(over, all).substr(2))
	row(5, "longest straight run on dog ground", "16 tiles or less", "%.1f tiles" % top, top <= 16.0)
	var pct := 100.0 * int(over.get("town", 0)) / int(all.town)
	row(6, "lane tiles on a straight of 20 or more", "under 10%", "%.0f%%" % pct, pct < 10.0)


func _slabs() -> void:
	var seen := PackedByteArray()
	seen.resize(town.w * town.d)
	var big := {}
	var txt := ""
	var total := 0
	for i in town.w * town.d:
		if seen[i] == 1 or town.cell[i] != TownScript.BLOCK or town.top[i] - town.ground[i] < 6:
			continue
		var stack := [i]
		seen[i] = 1
		var sz := 0
		var by := {}
		var x0 := 999
		var x1 := -1
		var z0 := 999
		var z1 := -1
		while not stack.is_empty():
			var c: int = stack.pop_back()
			sz += 1
			by[town.place_of[c]] = int(by.get(town.place_of[c], 0)) + 1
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
		if sz >= 40:
			var pi := -1                       # the place that holds most of it
			for k: int in by:
				if pi < 0 or int(by[k]) > int(by[pi]):
					pi = k
			var id := str(town.places[pi].id) if pi >= 0 else "rock"
			big[id] = int(big.get(id, 0)) + 1
			total += 1
			var pl: Dictionary = town.places[pi]
			txt += " | %s %d tiles x %d..%d z %d..%d" % [id, sz, x0 - int(pl.ox), x1 - int(pl.ox), z0 - int(pl.oz), z1 - int(pl.oz)]
	print("NUM 7 roof slabs of 40 tiles or more: %d %s%s" % [total, str(big), txt])
	row(7, "roof slabs of 40 tiles or more", "at most 1 a place", "%d %s" % [total, str(big)], big.values().all(func(v: int) -> bool: return v <= 1))


func _lines_over_roofs() -> void:
	var all_ok := true
	var now := ""
	for pi in 4:
		var pl: Dictionary = town.places[pi]
		var ok := PackedByteArray()
		ok.resize(N)
		var ok2 := PackedByteArray()
		ok2.resize(N)
		var west: Array = []
		var east: Array = []
		for a in N:
			if town.place_of[nav.n_cell[a]] != pi or nav.n_class[a] == 0:
				continue
			ok[a] = 1
			ok2[a] = 0 if "Z" in events_at(a) else 1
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
			print("NUM 8 the roof line through %s: none that stays off dog ground" % pl.id)
			all_ok = false
			now += " | %s none" % pl.id
			continue
		var s := stats(nav.path(r.prev, best), false, false)
		var way := nav.path(r.prev, best)
		var jumps := PackedStringArray()
		for k in range(1, way.size()):
			var e := edge(way[k - 1], way[k])
			if real_jump(way[k - 1], way[k], e[1]):
				var c0 := xz(way[k - 1]) - Vector2i(int(pl.ox), int(pl.oz))
				var c1 := xz(way[k]) - Vector2i(int(pl.ox), int(pl.oz))
				jumps.append("%d,%d>%d,%d%s" % [c0.x, c0.y, c1.x, c1.y, " timed" if e[1] & TIMED else ""])
		var end := xz(way[way.size() - 1]) - Vector2i(int(pl.ox), int(pl.oz))
		var start := xz(way[0]) - Vector2i(int(pl.ox), int(pl.oz))
		print("TABLE | 8.%s | roof line %d,%d to %d,%d (place tiles), jumps: %s" % [pl.id, start.x, start.y, end.x, end.y, "; ".join(jumps)])
		var r2 := dij(west, {"ok": ok2})
		var best2 := -1
		for b: int in east:
			if r2.dist[b] >= 0 and (best2 < 0 or r2.dist[b] < r2.dist[best2]):
				best2 = b
		var cost := -1 if best2 < 0 else int(r2.dist[best2] - r.dist[best])
		var good: bool = s.jumps >= 8 and s.timed >= 3 and (best2 < 0 or cost >= 1000)
		all_ok = all_ok and good
		now += " | %s %d jumps, %d timed, hazard %s %s" % [pl.id, s.jumps, s.timed, "forced" if best2 < 0 else "%.1f s" % (cost / 1000.0), "ok" if good else "SHORT"]
		print("NUM 8 the roof line through %s: %.1f s, %d jumps, %d timed, %d hard, %d hazards on it | to keep off every hazard: %s" % [
			pl.id, s.ms / 1000.0, s.jumps, s.timed, s.hard, s.hazard.size(),
			"no roof line, so a hazard is forced" if best2 < 0 else "%+.1f s" % ((r2.dist[best2] - r.dist[best]) / 1000.0)])

	row(8, "the roof line through each place", "8+ jumps, 3+ timed, a hazard that costs 1 s", now.substr(3), all_ok)


func _ribs() -> void:
	var two := true
	var shut := true
	var now9 := ""
	var now10 := ""
	for bx: int in RIBS:
		var rows := {}
		var tops := {}
		for a in N:
			var c := xz(a)
			if c.x != bx - 1 and c.x != bx:
				continue
			var e: PackedInt32Array = nav.adj[a]
			for k in range(0, e.size(), 3):
				var q := xz(e[k])
				if (c.x < bx) == (q.x < bx):
					continue
				if nav.n_class[a] == 0 and nav.n_class[e[k]] == 0:
					rows[mini(c.y, q.y)] = nav.n_y[a]
				elif nav.n_class[a] != 0 and nav.n_class[e[k]] != 0:
					var lay: String = ["the cats' own ground", "ledges", "roofs"][nav.layer(a)]
					tops["%s y%d" % [lay, nav.n_y[a]]] = true
		var zs: Array = rows.keys()
		zs.sort()
		var doors := ""
		var nd := 0
		for k in zs.size():
			if k == 0 or int(zs[k]) != int(zs[k - 1]) + 1:
				nd += 1
				doors += " z %d y%d" % [int(zs[k]) - 2, rows[zs[k]]]
		var layers := {}
		for k: String in tops:
			layers[k.get_slice(" y", 0)] = true
		print("NUM 9 crossings at the rib at town x=%d: %d on the ground (%s ) and %d off it, on other layers (%s)" % [bx, nd, doors, layers.size(), ", ".join(tops.keys())])
		var ways := int(nd > 0) + layers.size()
		two = two and ways >= 2
		now9 += " x%d %d" % [bx, ways]
		var ok := PackedByteArray()
		ok.resize(N)
		ok.fill(1)
		for a in N:
			if nav.n_class[a] == 0 and absi(xz(a).x - bx) <= 2:
				ok[a] = 0
		var r := dij([home], {"ok": ok})
		var far := 0
		var far_all := 0
		for a in N:
			var x := xz(a).x
			if (x < bx - 3) if xz(home).x > bx else (x > bx + 3):
				far_all += 1
				if r.dist[a] >= 0:
					far += 1
		print("NUM 10 tops beyond the rib at town x=%d reached from home with its ground door shut: %d%% (%d of %d)" % [bx, int(round(100.0 * far / maxi(far_all, 1))), far, far_all])
		shut = shut and 100.0 * far / maxi(far_all, 1) > 90.0
		now10 += " x%d %.0f%%" % [bx, 100.0 * far / maxi(far_all, 1)]
	row(9, "ways over each rib, on different layers", "2 or more", now9.strip_edges(), two)
	row(10, "tops past a rib reached with its ground door shut", "over 90%", now10.strip_edges(), shut)


func _fish() -> void:
	var least := -1.0
	var t := ""
	for th: Dictionary in town.things:
		if th.type != "leader":
			continue
		var r := from(thing_node("leader", th.tag), true)
		t += " | %s:" % th.tag
		for sl: Dictionary in town.things:
			if sl.type == "sleep":
				var d: float = r.dist[thing_node("sleep", sl.tag)] / 1000.0
				t += " %s %.1f" % [sl.tag, d]
				if d >= 0.0 and (least < 0.0 or d < least):
					least = d
	print("NUM 13 any leader's post to any sleeping place, with the fish: %.1f s at the least%s" % [least, t])
	_ruling9()


# Ruling 9, counted by check_lib itself (post_table, near_cats, floor_why), so the table and the level check cannot drift apart
func _ruling9() -> void:
	var lib := Lib.new()
	lib.setup(town, nav, 20)
	var table9: Dictionary = lib.post_table()
	var bad := PackedStringArray()
	for tag: String in table9:
		var t: Dictionary = table9[tag]
		var txt := PackedStringArray()
		for who: String in t.quick:
			txt.append("%s %.1fs %s" % [who, t.quick[who] / 1000.0, "+".join(PackedStringArray(t.troubles[who]))])
		var near := PackedStringArray()
		for day in 3:
			var why: String = lib.floor_why(day, tag)
			near.append("day %d near: %s" % [day + 1, ",".join(PackedStringArray(lib.near_cats(day, tag)))])
			if why != "" and not tag in bad:
				bad.append(tag)
		print("TABLE | 13.%s | %s | %s" % [tag, "; ".join(txt), "; ".join(near)])
	row(13, "leaders' posts legal with the fish (ruling 9: 12 s or two troubles, one near cat allowed)", "every post, every day", "%d of %d legal%s" % [table9.size() - bad.size(), table9.size(), "" if bad.is_empty() else ", not: " + ", ".join(bad)], bad.is_empty())


func _checks() -> void:
	var lib := Lib.new()
	lib.setup(town, nav, 20)
	var passed := int(town.errors.is_empty())
	var bad := "" if town.errors.is_empty() else " data"
	for name: String in lib.CHECKS:
		if lib.call("check_" + name).ok:
			passed += 1
		else:
			bad += " " + name
	print("NUM 14 the level checks: %d of %d pass | failing:%s" % [passed, lib.CHECKS.size() + 1, bad if bad != "" else " none"])
	row(14, "the level checks", "all pass", "%d of %d, failing:%s" % [passed, lib.CHECKS.size() + 1, bad if bad != "" else " none"], bad == "")


func _hidden_ground() -> void:       # ground the game camera cannot see; a railing is posts and a rail, so it hides nothing
	var n := 0
	var h := 0
	var by := {}
	for a in N:
		if nav.n_class[a] != 0:
			continue
		n += 1
		var i := nav.n_cell[a]
		var eye := Vector3(i % town.w + 0.5, nav.n_y[a] + 0.35, i / town.w + 0.5)
		var cam := Vector3(eye.x, nav.n_y[a] + M.CAM_AIM + M.CAM_UP, eye.z + M.CAM_BACK)
		for s in range(1, 96):
			var p := eye.lerp(cam, s / 96.0)
			if not town.inside(int(p.x), int(p.z)):
				break
			var j := town.idx(int(p.x), int(p.z))
			if j == i or town.block_name(j) in ["railing", "post"]:
				continue
			var c := town.cell[j]
			var shut := c != TownScript.SEA and c != TownScript.VOID and p.y < town.top[j]
			for th: Dictionary in town.thin.get(j, []):
				shut = shut or (th.type != "wire" and th.type != "rail" and p.y < float(th.y) and p.y > float(th.y) - 0.25)
			if shut:
				h += 1
				by[place_id(a)] = int(by.get(place_id(a), 0)) + 1
				break
	print("NUM 15 ground hidden from the camera, railings seen through (rule: 4%% or less): %.1f%% (%d of %d) %s" % [100.0 * h / maxi(n, 1), h, n, str(by)])
	row(15, "ground hidden from the camera, railings see-through (ruling 8)", "4% or less", "%.1f%% %s" % [100.0 * h / maxi(n, 1), str(by)], 100.0 * h / maxi(n, 1) <= 4.0)
