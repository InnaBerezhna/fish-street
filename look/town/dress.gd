extends RefCounted
## The dresser: it reads the level data of the town (levels/town.gd) and builds the whole look from the kit,
## so a level looks finished from one call.
##     const Dress := preload("res://look/town/dress.gd")
##     var made := Dress.place("harbour_square", 1)       # or Dress.dress(town, seed) for a town that is loaded
##     add_child(made["node"])
##     camera_target = made["at"].call(30, 21)            # the standing point of tile (30, 21)
## The seed changes how the town looks and nothing else: house widths and colours, windows, shutters, cloth
## colours and washing. Every top a cat or a dog can stand on comes from the level data and stays where the
## data puts it (selftest.gd proves that). The dresser adds no collision.
## It returns {"node": Node3D, "town": the level data, "at": Callable(x, z) -> Vector3, "numbers": {tag: Node3D},
## "gates": [Node3D], "cloth": [Node3D], "loose": [Node3D]} so the game can reach the parts that move.

const Look := preload("res://look/look.gd")
const Kit := preload("res://look/town/kit.gd")
const Structure := preload("res://look/town/structure.gd")
const TownScript := preload("res://levels/town.gd")
const Loader := preload("res://levels/loader.gd")

const HOUSES := ["house", "tall", "shop", "laundry", "shed", "tower"]
const GROUNDS := ["sea", "cliff", "lane", "yard", "gate", "opening", "under", "leaf", "stairs"]

# the ground
const SQUARE := Color("f5e7c6")
const GRASS := Color("bfe0a0")
const BEACH := Color("e6d2a4")
const ROCK := Color("8a8fb8")
const ROCK_TOP := Color("9fa5c9")
const DECK := Color("d9ad6e")
const LOT_LANE := 1
const LOT_STAIR := 2
const LOT_GARDEN := 3
const LOT_OPENING := 4
const LOT_ROCK := 5
const LOT_QUAY := 6
const LOT_DECK := 7
const LOT_BEACH := 8
const LOT_COPING := 9
const LOT_SQUARE := 10

## Blocks drawn as part of the body: [wall colour, wall pattern, top colour, top pattern]. The cream edge marks every one.
const BODY := {
	"terrace": [Color("d8c9a8"), 0, Color("c8ced6"), 0],
	"ledge": [Color("f2e6cc"), 0, Color("c8ced6"), 0],
	"counter": [Color("c99a5b"), 2, Color("e3bb80"), 2],
	"chimney": [Color("d9765a"), 0, Color("ecab8c"), 0],
	"wall": [Color("c8ced6"), 1, Color("d5d9e4"), 0],
	"cabin": [Color("fff3d9"), 0, Color("18b5a4"), 0],
	"tin": [Color("f2e6cc"), 0, Color("a9d8d2"), 3],
	"seawall": [Color("c8ced6"), 1, Color("d5d9e4"), 0],
	"smoker": [Color("9a6f42"), 2, Color("c99a5b"), 2],
}


## Loads one place (or a list of places) and dresses it.
static func place(id: Variant, seed_value := 1, o: Dictionary = {}) -> Dictionary:
	var town := TownScript.new()
	town.load_places(id if id is Array else [id])
	return dress(town, seed_value, o)


static func dress(town: TownScript, seed_value := 1, o: Dictionary = {}) -> Dictionary:
	var root := Node3D.new()
	root.name = "Town"
	var out := {"node": root, "town": town, "numbers": {}, "gates": [], "cloth": [], "loose": []}
	out["at"] = func(x: float, z: float) -> Vector3:
		var i := town.idx(clampi(int(x), 0, town.w - 1), clampi(int(z), 0, town.d - 1))
		return Vector3(x + 0.5, maxf(float(town.top[i]), 0.0), z + 0.5)
	var s := Structure.new(town.w, town.d)
	var styles := {}
	_ground(town, s)
	var boxes := Loader.boxes(town)
	var lots := _blocks(town, s, boxes, styles, seed_value)
	var made := s.build()
	root.add_child(made["node"])
	_fronts(root, town, s, made["runs"], styles, seed_value)
	_stairs(root, town)
	_sea(root, town)
	_pieces(root, town, boxes, seed_value)
	_things(root, town, s, styles, seed_value, out)
	_gates(root, boxes, out)
	out["lots"] = lots
	return out


# ---------- the ground ----------

static func _ground(town: TownScript, s: Structure) -> void:
	var n := town.w * town.d
	for i in n:
		var c := town.cell[i]
		if c == TownScript.VOID or c == TownScript.SEA:
			continue
		var g := float(town.ground[i])
		s.top[i] = g
		s.ground[i] = g
		s.face[i] = 1
		s.edge[i] = 1
		s.walls[i] = 1
		s.lot[i] = LOT_LANE
		s.top_col[i] = Look.SAND
		s.base_col[i] = Look.BANK
		s.base_pat[i] = 3
		match c:
			TownScript.STAIRS:
				s.stair[i] = town.stair_dir[i]
				s.face[i] = 0
				s.edge[i] = 0
				s.lot[i] = LOT_STAIR
				s.base_col[i] = Look.STEP
				s.base_pat[i] = 0
			TownScript.YARD:
				s.lot[i] = LOT_GARDEN
				s.top_col[i] = GRASS
			TownScript.OPENING:
				s.lot[i] = LOT_OPENING
				s.top_col[i] = Color("cfe9df")
			TownScript.CLIFF:
				s.lot[i] = LOT_ROCK
				s.edge[i] = 0
				s.top_col[i] = ROCK_TOP
				s.base_col[i] = ROCK
				s.base_pat[i] = 0
	for pl: Dictionary in town.places:                     # the open places are paved, and jetties are planks
		for r: Array in pl["open"]:
			for z in range(int(r[1]), int(r[1]) + int(r[3])):
				for x in range(int(r[0]), int(r[0]) + int(r[2])):
					var i := town.idx(int(pl["ox"]) + x, int(pl["oz"]) + z)
					if town.cell[i] == TownScript.LANE or town.cell[i] == TownScript.BLOCK or town.cell[i] == TownScript.GATE:
						s.lot[i] = LOT_SQUARE
						s.top_col[i] = SQUARE
						s.top_pat[i] = 1
		for row: Array in (pl["data"] as Dictionary)["terrain"]:
			if row[0] == "jetty":
				for z in range(int(row[2]), int(row[2]) + int(row[4])):
					for x in range(int(row[1]), int(row[1]) + int(row[3])):
						var i := town.idx(int(pl["ox"]) + x, int(pl["oz"]) + z)
						s.lot[i] = LOT_DECK
						s.top_col[i] = DECK
						s.top_pat[i] = 2 if int(row[3]) >= int(row[4]) else 3
						s.base_col[i] = Look.WOOD_DARK
						s.base_pat[i] = 2
	_yards(town, s)
	for z in town.d:                                       # the quay: stone along the sea
		for x in town.w:
			var i := town.idx(x, z)
			if not town.is_dog_ground(i) and town.cell[i] != TownScript.BLOCK and town.cell[i] != TownScript.GATE:
				continue
			for k in 4:
				var b := Vector2i(x, z) + Structure.DIRS[k]
				if town.inside(b.x, b.y) and town.cell[town.idx(b.x, b.y)] == TownScript.SEA:
					s.base_col[i] = Look.STONE
					s.base_pat[i] = 1
					if town.cell[i] != TownScript.STAIRS:
						s.lot[i] = LOT_QUAY
						s.top_col[i] = Look.STONE
						s.top_pat[i] = 0
					break


# A yard by the sea is a beach, a yard one tile thin is the top of a wall, and any other yard is a garden.
static func _yards(town: TownScript, s: Structure) -> void:
	var seen := {}
	for start in town.w * town.d:
		if town.cell[start] != TownScript.YARD or seen.has(start) or s.lot[start] == LOT_DECK:
			continue
		var comp: Array[int] = [start]
		seen[start] = true
		var head := 0
		var wet := false
		var lo := Vector2i(town.w, town.d)
		var hi := Vector2i(-1, -1)
		while head < comp.size():
			var i := comp[head]
			head += 1
			var p := Vector2i(i % town.w, i / town.w)
			lo = Vector2i(mini(lo.x, p.x), mini(lo.y, p.y))
			hi = Vector2i(maxi(hi.x, p.x), maxi(hi.y, p.y))
			for k in 4:
				var b := p + Structure.DIRS[k]
				if not town.inside(b.x, b.y):
					continue
				var j := town.idx(b.x, b.y)
				if town.cell[j] == TownScript.SEA:
					wet = true
				elif town.cell[j] == TownScript.YARD and not seen.has(j) and town.ground[j] == town.ground[i] and s.lot[j] != LOT_DECK:
					seen[j] = true
					comp.append(j)
		var thin := hi.x == lo.x or hi.y == lo.y
		for i in comp:
			if wet:
				s.lot[i] = LOT_BEACH
				s.top_col[i] = BEACH
				s.base_col[i] = BEACH.darkened(0.12)
				s.base_pat[i] = 0
			elif thin:
				s.lot[i] = LOT_COPING
				s.top_col[i] = Look.STONE
				s.base_col[i] = Look.BANK


# ---------- houses and other blocks ----------

static func _blocks(town: TownScript, s: Structure, boxes: Array, styles: Dictionary, seed_value: int) -> int:
	var next := 100
	var order: Array = []                                  # houses first: a ledge takes the colour of the house behind it
	for b: Dictionary in boxes:
		if not b["thin"] and not (b["what"] in GROUNDS) and b["what"] in HOUSES:
			order.append(b)
	for b: Dictionary in boxes:
		if not b["thin"] and not (b["what"] in GROUNDS) and not (b["what"] in HOUSES):
			order.append(b)
	for b: Dictionary in order:
		var what: String = b["what"]
		var x0 := int(b["x0"])
		var x1 := int(b["x1"])
		var z0 := int(b["z0"])
		var z1 := int(b["z1"])
		if what in HOUSES:
			var rng := Kit.rng_of(seed_value * 131 + x0 * 17 + z0 * 29)
			var rows: Array = [[z0, z1]]
			if z1 - z0 >= 8:                               # a deep block is two rows of houses, back to back
				var cut := z0 + rng.randi_range(3, z1 - z0 - 3)
				rows = [[z0, cut], [cut, z1]]
			for row: Array in rows:
				var x := x0
				while x < x1:
					var wide := rng.randi_range(3, 6)
					if x1 - (x + wide) < 3:
						wide = x1 - x
					var st := Kit.style(rng)
					st["kind"] = what
					if what == "shed" and rng.randf() < 0.5:
						st["wall"] = Look.WOOD
						st["pat"] = 2
						st["band_h"] = 0.0
					styles[next] = st
					for z in range(int(row[0]), int(row[1])):
						for xx in range(x, x + wide):
							var i := town.idx(xx, z)
							s.top[i] = float(b["y1"])
							s.lot[i] = next
							s.edge[i] = 2
							s.top_col[i] = st["roof"]
							s.top_pat[i] = 0
							s.wall_col[i] = st["wall"]
							s.wall_pat[i] = int(st.get("pat", 0))
							s.band_col[i] = st["band"]
							s.band_h[i] = st["band_h"]
					next += 1
					x += wide
		elif BODY.has(what) or not Kit.has_piece(what):
			var look: Array = BODY.get(what, [Look.BANK, 0, Look.STONE, 0])
			var wall: Color = look[0]
			if what == "ledge":                            # a ledge is built onto the wall behind it, in that wall's colour
				wall = Look.BANK
				for back: Vector2i in [Vector2i(x0, z0 - 1), Vector2i(x0 - 1, z0), Vector2i(x1, z0)]:
					if town.inside(back.x, back.y) and styles.has(s.lot[town.idx(back.x, back.y)]):
						wall = (styles[s.lot[town.idx(back.x, back.y)]] as Dictionary)["wall"]
						break
			for z in range(z0, z1):
				for x in range(x0, x1):
					var i := town.idx(x, z)
					s.top[i] = float(b["y1"])
					s.lot[i] = next
					s.edge[i] = 2
					s.top_col[i] = look[2]
					s.top_pat[i] = int(look[3])
					s.wall_col[i] = wall
					s.wall_pat[i] = int(look[1])
					s.band_h[i] = 0.0
			next += 1
	return next


static func _fronts(root: Node3D, town: TownScript, s: Structure, runs: Array, styles: Dictionary, seed_value: int) -> void:
	for r: Dictionary in runs:
		var dir := int(r["dir"])
		if dir == 0:
			continue
		if not r["block"] and int(r["pat"]) == 3 and float(r["len"]) >= 3.0 and float(r["y1"]) - float(r["y0"]) >= 3.0:
			var a: Vector3 = r["a"]                         # ivy over the lip of a terrace wall, here and there
			var pick := Kit.rng_of(seed_value * 31 + int(a.x) * 13 + int(a.z) * 7 + dir)
			var f := Kit._on(root, Vector3(a.x, 0, a.z), r["along"], r["n"])
			f.name = "Ivy"
			var u := pick.randf_range(1.0, 5.0)
			while u < float(r["len"]) - 1.0:
				Kit.ivy(f, u, float(r["y1"]) - 0.05, pick.randf_range(1.2, 2.4), pick.randf_range(1.0, 2.8), pick)
				u += pick.randf_range(5.0, 11.0)
			continue
		if not r["block"] or not styles.has(r["lot"]):
			continue
		var tile: Vector2i = r["tile"]
		var n2: Vector2i = Structure.DIRS[dir]
		var along := Vector2i(int((r["along"] as Vector3).x), int((r["along"] as Vector3).z))
		var rng := Kit.rng_of(seed_value * 977 + int(r["lot"]) * 5 + dir)
		var foot := s.ground[town.idx(tile.x, tile.y)]
		var blocked := func(u: float, ya: float, yb: float) -> bool:
			var t := tile + n2 + along * int(floor(u))
			if not town.inside(t.x, t.y):
				return false
			var i := town.idx(t.x, t.y)
			if town.cell[i] != TownScript.SEA and float(town.top[i]) > ya + 0.3:
				return true
			for e: Dictionary in town.thin.get(i, []):
				if float(e["y"]) > ya - 0.3 and float(e["y"]) < yb + 0.5:
					return true
			return false
		var mid := tile + n2 + along * int(float(r["len"]) * 0.5)
		var walk := town.inside(mid.x, mid.y) and town.cell[town.idx(mid.x, mid.y)] == TownScript.LANE and absf(float(town.ground[town.idx(mid.x, mid.y)]) - foot) < 0.01
		Kit.front(root, r, styles[r["lot"]], rng, {"foot": foot, "door": walk and float(r["y0"]) <= foot + 0.01, "blocked": blocked})


# ---------- stairs, sea ----------

static func _stairs(root: Node3D, town: TownScript) -> void:
	var done := {}
	var holder := Node3D.new()
	holder.name = "Stairs"
	root.add_child(holder)
	for i in town.w * town.d:
		if town.cell[i] != TownScript.STAIRS or done.has(i):
			continue
		var x := i % town.w
		var z := i / town.w
		var dir := town.stair_dir[i]
		var across := Vector2i(1, 0) if dir <= 2 else Vector2i(0, 1)     # a flight is joined across its width
		var wide := 1
		while true:
			var q := Vector2i(x, z) + across * wide
			if not town.inside(q.x, q.y):
				break
			var j := town.idx(q.x, q.y)
			if town.cell[j] != TownScript.STAIRS or town.stair_dir[j] != dir or town.ground[j] != town.ground[i] or done.has(j):
				break
			wide += 1
		for k in wide:
			done[town.idx(x + across.x * k, z + across.y * k)] = true
		Kit.steps(holder, Vector3(x, float(town.ground[i]) - 1.0, z), wide, dir)


static func _sea(root: Node3D, town: TownScript) -> void:
	var z0 := town.d
	for i in town.w * town.d:
		if town.cell[i] == TownScript.SEA:
			z0 = mini(z0, i / town.w)
	if z0 < town.d:
		Look.sea(root, -80.0, town.w + 80.0, float(z0) - 0.5, town.d + 120.0, -0.6)


# ---------- pieces that stand on the ground ----------

static func _pieces(root: Node3D, town: TownScript, boxes: Array, seed_value: int) -> void:
	for b: Dictionary in boxes:
		var what: String = b["what"]
		if b["thin"] or what in GROUNDS or what in HOUSES or BODY.has(what) or not Kit.has_piece(what):
			continue
		var w := int(b["x1"]) - int(b["x0"])
		var d := int(b["z1"]) - int(b["z0"])
		var h := float(b["y1"]) - float(b["y0"])
		var p := Kit.piece(what, w, d, h, seed_value + int(b["x0"]) * 3 + int(b["z0"]) * 11)
		p.position = Vector3(float(b["x0"]), float(b["y0"]), float(b["z0"]))
		root.add_child(p)


static func _things(root: Node3D, town: TownScript, s: Structure, styles: Dictionary, seed_value: int, out: Dictionary) -> void:
	for th: Dictionary in town.things:
		var t: String = th["type"]
		var x := float(th["x"])
		var z := float(th["z"])
		var w := float(th["w"])
		var d := float(th["d"])
		var i := town.idx(int(x), int(z))
		var sd := seed_value + int(x) * 7 + int(z) * 13
		var p: Node3D = null
		match t:
			"awning":
				p = Kit.awning(w, d, float(th["y"]) - float(town.ground[i]), sd)
				p.position = Vector3(x, float(th["y"]), z)
				(out["cloth"] as Array).append(p)
			_:
				if t in TownScript.THIN:
					p = Kit.thin(t, w, d, float(th["y"]) - float(town.ground[i]), sd, String(th.get("note", "")))
					p.position = Vector3(x, float(th["y"]), z)
					if t == "line":
						(out["cloth"] as Array).append(p)
				else:
					p = Kit.thing(t, w, d, sd, String(th.get("note", "")), String(th.get("tag", "")))
					if p != null:
						p.position = Vector3(x, float(town.top[i]), z)
						if t == "loose":
							(out["loose"] as Array).append(p)
						elif t == "way_out":
							(out["numbers"] as Dictionary)[String(th.get("tag", ""))] = p
		if p != null:
			p.set_meta("thing", th["id"])
			root.add_child(p)


static func _gates(root: Node3D, boxes: Array, out: Dictionary) -> void:
	for b: Dictionary in boxes:
		if b["what"] != "leaf":
			continue
		var along_x: bool = float(b["x1"]) - float(b["x0"]) >= float(b["z1"]) - float(b["z0"])
		var length := float(b["x1"]) - float(b["x0"]) if along_x else float(b["z1"]) - float(b["z0"])
		var p := Kit.gate(length, int(b["weight"]))
		p.position = Vector3(float(b["x0"]), float(b["y0"]), (float(b["z0"]) + float(b["z1"])) * 0.5) if along_x else Vector3((float(b["x0"]) + float(b["x1"])) * 0.5, float(b["y0"]), float(b["z1"]))
		if not along_x:
			p.rotation.y = PI * 0.5
		root.add_child(p)
		(out["gates"] as Array).append(p)
