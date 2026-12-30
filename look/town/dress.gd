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
## o = {"skip": ["loose", "crate", "barrel"]} leaves those types undrawn, for a game that stands a physics body
## there instead; out["skipped"] lists each as {type, at (north-west corner on its floor), size, note}.
## It returns {"node": Node3D, "town": the level data, "at": Callable(x, z) -> Vector3, "numbers": {tag: Node3D},
## "gates": [Node3D], "cloth": [Node3D], "loose": [Node3D]} so the game can reach the parts that move.

const Look := preload("res://look/look.gd")
const Kit := preload("res://look/town/kit.gd")
const Structure := preload("res://look/town/structure.gd")
const TownScript := preload("res://levels/town.gd")
const Loader := preload("res://levels/loader.gd")

const HOUSES := ["house", "tall", "shop", "laundry", "shed", "tower"]
const GROUNDS := ["sea", "cliff", "lane", "yard", "gate", "opening", "under", "leaf", "stairs", "arch"]

# the ground
const SQUARE := Color("f5e7c6")
const ROOF_TONES: Array[Color] = [Color("a9b4c9"), Color("d5cfe8"), Color("f0cfa8")]     # slate, lavender, warm tile
const TERRACE_FRONTS: Array[Color] = [Color("d8c9a8"), Color("f0c9b0"), Color("f2e6cc"), Color("f7dcae")]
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
	"wall": [Color("e2a88a"), 1, Color("f0c9b0"), 0],
	"cabin": [Color("fff3d9"), 0, Color("18b5a4"), 0],
	"tin": [Color("f2e6cc"), 0, Color("a9d8d2"), 5],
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
	var boxes := _boxes(town)
	var lots := _blocks(town, s, boxes, styles, seed_value, root)
	var made := s.build()
	root.add_child(made["node"])
	_doors(root, town)
	_fronts(root, town, s, made["runs"], styles, seed_value)
	_stairs(root, town)
	_sea(root, town)
	var skip: Array = o.get("skip", [])
	out["skipped"] = []
	out["skip"] = skip
	_pieces(root, town, boxes, seed_value, skip, out)
	_things(root, town, s, styles, seed_value, out)
	_gates(root, boxes, out)
	_pale_edges(root)
	out["lots"] = lots
	return out


# The loader stops on a block type it does not know yet, so such a type is borrowed a name while the boxes are made.
static func _boxes(town: TownScript) -> Array:
	var names := town.bnames.duplicate()
	for k in names.size():
		if not TownScript.BLOCKS.has(names[k]):
			town.bnames[k] = "ledge"
	var boxes := Loader.boxes(town)
	town.bnames = names
	for b: Dictionary in boxes:
		var i := town.idx(int(b["x0"]), int(b["z0"]))
		if not b["thin"] and TownScript.BLOCKS.has(b["what"]) and town.cell[i] == TownScript.BLOCK:
			b["what"] = town.block_name(i)
	return boxes


# Switches on the look shader's cap_pale for every piece of the town that wears a cream edge.
static func _pale_edges(node: Node) -> void:
	if node is MeshInstance3D:
		var m := (node as MeshInstance3D).material_override as ShaderMaterial
		if m != null and m.get_shader_parameter("cap") != null and float(m.get_shader_parameter("cap")) > 0.0:
			m.set_shader_parameter("cap_pale", 1.0)
	for c in node.get_children():
		_pale_edges(c)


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
		s.base_col[i] = TERRACE_FRONTS[((i % town.w) / 6 + town.ground[i]) % TERRACE_FRONTS.size()]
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

static func _blocks(town: TownScript, s: Structure, boxes: Array, styles: Dictionary, seed_value: int, root: Node3D) -> int:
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
							s.top_col[i] = ROOF_TONES[next % ROOF_TONES.size()]
							s.top_pat[i] = 0
							s.wall_col[i] = st["wall"]
							s.wall_pat[i] = int(st.get("pat", 0))
							s.band_col[i] = st["band"]
							s.band_h[i] = st["band_h"]
					next += 1
					x += wide
		elif (what == "wall" or what == "railing") and _barrier(root, town, s, styles, b):
			pass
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
			if what == "chimney":                           # a dark cap with a cream edge: the cat stands on it
				Look.slab(root, x0 - 0.08, x1 + 0.08, float(b["y1"]) - 0.22, float(b["y1"]) + 0.004, z0 - 0.08, z1 + 0.08, Color("5f6078"), {"top": 0.16})
	return next


# A parapet or a railing beside a roof: the roof runs on under it, and it stands thin on the roof's edge, so
# it weighs less than a house. False when no roof touches it (then it is drawn as a plain wall).
static func _barrier(root: Node3D, town: TownScript, s: Structure, styles: Dictionary, b: Dictionary) -> bool:
	var roof := -1
	var tiles: Array[Vector2i] = []
	for z in range(int(b["z0"]), int(b["z1"])):
		for x in range(int(b["x0"]), int(b["x1"])):
			tiles.append(Vector2i(x, z))
			for k in 4:
				var q: Vector2i = Vector2i(x, z) + Structure.DIRS[k]
				if town.inside(q.x, q.y) and styles.has(s.lot[town.idx(q.x, q.y)]) and s.top[town.idx(q.x, q.y)] < float(b["y1"]):
					roof = town.idx(q.x, q.y)
	if roof < 0 and b["what"] == "wall":
		return false
	for t: Vector2i in tiles:
		var i := town.idx(t.x, t.y)
		var floor_y := maxf(float(b["y1"]) - 2.0, s.ground[i])
		s.top[i] = floor_y
		if roof >= 0:
			s.lot[i] = s.lot[roof]
			s.edge[i] = 2
			s.top_col[i] = s.top_col[roof]
			s.top_pat[i] = s.top_pat[roof]
			s.wall_col[i] = s.wall_col[roof]
			s.wall_pat[i] = s.wall_pat[roof]
			s.band_col[i] = s.band_col[roof]
			s.band_h[i] = s.band_h[roof]
		var arms: Array[Vector2i] = []
		for k in 4:
			var q: Vector2i = t + Structure.DIRS[k]
			if town.inside(q.x, q.y) and town.block_name(town.idx(q.x, q.y)) in ["wall", "railing"] and town.top[town.idx(q.x, q.y)] == int(b["y1"]):
				arms.append(Structure.DIRS[k])
		var p := Kit.barrier(arms, float(b["y1"]) - floor_y, b["what"] == "railing")
		p.position = Vector3(t.x, floor_y, t.y)
		root.add_child(p)
	return true


static func _fronts(root: Node3D, town: TownScript, s: Structure, runs: Array, styles: Dictionary, seed_value: int) -> void:
	for r: Dictionary in runs:
		var dir := int(r["dir"])
		if dir == 0:
			continue
		if not r["block"] and int(r["lot"]) == LOT_ROCK and float(r["y1"]) - float(r["y0"]) >= 3.0:
			_rock_face(root, town, r, seed_value)
			continue
		var front: Vector2i = (r["tile"] as Vector2i) + Structure.DIRS[dir]
		if not r["block"] and float(r["y1"]) <= 4.0 and town.inside(front.x, front.y) and town.cell[town.idx(front.x, front.y)] == TownScript.SEA:
			continue                                        # a low wall standing in the sea stays plain quay stone
		if not r["block"] and float(r["len"]) >= 2.0 and float(r["y1"]) - float(r["y0"]) >= 3.0:
			_terrace_front(root, town, r, seed_value)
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
		var blocked := _blocked(town, tile + n2, along)
		var mid := tile + n2 + along * int(float(r["len"]) * 0.5)
		var walk := town.inside(mid.x, mid.y) and town.cell[town.idx(mid.x, mid.y)] == TownScript.LANE and absf(float(town.ground[town.idx(mid.x, mid.y)]) - foot) < 0.01
		Kit.front(root, r, styles[r["lot"]], rng, {"foot": foot, "door": walk and float(r["y0"]) <= foot + 0.01, "blocked": blocked})


# Says whether something stands before a wall at u tiles along it, between the heights ya and yb.
static func _blocked(town: TownScript, first: Vector2i, along: Vector2i) -> Callable:
	return func(u: float, ya: float, yb: float) -> bool:
		var t := first + along * int(floor(u))
		if not town.inside(t.x, t.y):
			return false
		var i := town.idx(t.x, t.y)
		if town.cell[i] != TownScript.SEA and float(town.top[i]) > ya + 0.3:
			return true
		for e: Dictionary in town.thin.get(i, []):
			if float(e["y"]) > ya - 0.3 and float(e["y"]) < yb + 0.5:
				return true
		return false


# A terrace wall is painted as the fronts of the houses cut into the hill: windows, doors and drain pipes.
# All of it is flat paint with no cream top, so none of it reads as a place to stand.
static func _terrace_front(root: Node3D, town: TownScript, r: Dictionary, seed_value: int) -> void:
	var a: Vector3 = r["a"]
	var tile: Vector2i = r["tile"]
	var n2: Vector2i = Structure.DIRS[int(r["dir"])]
	var along := Vector2i(int((r["along"] as Vector3).x), int((r["along"] as Vector3).z))
	var rng := Kit.rng_of(seed_value * 53 + int(a.x) * 11 + int(a.z) * 3 + int(r["dir"]))
	var blocked := _blocked(town, tile + n2, along)
	var f := Kit._on(root, Vector3(a.x, 0, a.z), r["along"], r["n"])
	f.name = "Terrace"
	var foot: float = r["y0"]
	var high: float = float(r["y1"]) - foot
	var st := {}
	var u := 1.0
	var k := 0
	while u < float(r["len"]) - 0.8:
		if k % 3 == 0:
			st = Kit.style(rng)
		var roll := rng.randf()
		for fl in int(high / 2.0):
			var fy := foot + fl * 2.0
			if blocked.call(u, fy + 0.1, fy + 1.9):
				continue
			if fl == 0 and roll < 0.3:
				Kit.door(f, u, fy, st)
			else:
				Kit.window(f, u, fy + 0.62, st, rng.randf() < float(st["lit"]))
				if rng.randf() < float(st["boxes"]):
					Kit.flower_box(f, u, fy + 0.62, rng)
		if k % 3 == 2 and not blocked.call(u + 0.9, foot + 0.1, foot + high):
			var p := Kit.downpipe(high)
			p.position = Vector3(u + 0.9, foot, 0.0)
			f.add_child(p)
		u += 1.9 if k % 3 != 2 else 2.4
		k += 1


# A tall rock face is the back of the hill town: small arched windows and ivy, a column to each tile, chosen by
# where the tile is so that a face cut into several runs still reads as one. No pipes: a pipe means a way up.
static func _rock_face(root: Node3D, town: TownScript, r: Dictionary, seed_value: int) -> void:
	var a: Vector3 = r["a"]
	var along3: Vector3 = r["along"]
	var along := Vector2i(int(along3.x), int(along3.z))
	var blocked := _blocked(town, (r["tile"] as Vector2i) + Structure.DIRS[int(r["dir"])], along)
	var f := Kit._on(root, Vector3(a.x, 0, a.z), along3, r["n"])
	f.name = "RockFace"
	var y0 := maxf(float(r["y0"]), 0.0)
	var y1: float = r["y1"]
	for i in int(r["len"]):
		var c := int(roundf(a.dot(along3))) + i
		var rng := Kit.rng_of(seed_value * 61 + c * 13 + int(roundf(a.dot(r["n"]))) * 7 + int(r["dir"]))
		var u := i + 0.5
		var k := posmod(c, 4)
		if k == 1:
			var drop := (y1 - y0) * rng.randf_range(0.35, 0.7)
			if not blocked.call(u, y1 - drop, y1):
				Kit.ivy(f, u, y1 - 0.05, 0.95, drop, rng)
			continue
		var v := y0 + (1.0 if k != 2 else 2.1)
		while v + 1.3 < y1:
			if rng.randf() < 0.75 and not blocked.call(u, v, v + 1.1):
				var glass := {"line": 0.0, "lamp": rng.randf() < 0.2}
				var flat := {"rot": Vector3(PI * 0.5, 0, 0), "edges": 0, "shadow": false}
				Look.cyl(f, Vector3(0.66, 0.05, 0.66), Vector3(u, v + 0.62, 0.025), Look.PAPER, flat)
				Look.box(f, Vector3(0.66, 0.62, 0.06), Vector3(u, v + 0.31, 0.03), Look.PAPER)
				Look.cyl(f, Vector3(0.48, 0.02, 0.48), Vector3(u, v + 0.62, 0.062), Look.GLASS, flat.merged(glass))
				Look.box(f, Vector3(0.48, 0.56, 0.02), Vector3(u, v + 0.34, 0.07), Look.GLASS, glass)
				Look.box(f, Vector3(0.8, 0.09, 0.16), Vector3(u, v + 0.02, 0.08), Look.PAPER)
			v += 2.4


# ---------- parapets and their cats' doors ----------

static func _is_parapet(town: TownScript, x: int, z: int, above: int) -> bool:
	return town.inside(x, z) and town.block_name(town.idx(x, z)) in ["wall", "railing"] and town.top[town.idx(x, z)] > above


# A gap of one to three tiles in a parapet is a cat's door: a teal sill and a teal face on each side of it.
static func _doors(root: Node3D, town: TownScript) -> void:
	var holder := Node3D.new()
	holder.name = "CatDoors"
	root.add_child(holder)
	for z in town.d:
		for x in town.w:
			var i := town.idx(x, z)
			if not town.standable(i) or town.block_name(i) in ["wall", "railing"]:
				continue
			var y := town.top[i]
			for along: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				if not _is_parapet(town, x - along.x, z - along.y, y):
					continue
				var wide := 0
				for n in [1, 2, 3]:
					var q: Vector2i = Vector2i(x, z) + along * n
					if _is_parapet(town, q.x, q.y, y):
						wide = n
						break
					if not town.inside(q.x, q.y) or town.top[town.idx(q.x, q.y)] != y:
						break
				if wide == 0:
					continue
				var size := Vector2(wide, 1) if along.x == 1 else Vector2(1, wide)
				var out := Vector2i(along.y, along.x)          # across the parapet: the sill reaches a tile out on both sides
				var lo := Vector2(x, z)
				var hi := Vector2(x, z) + size
				for side: int in [-1, 1]:
					var q: Vector2i = Vector2i(x, z) + out * side
					if town.inside(q.x, q.y) and town.top[town.idx(q.x, q.y)] == y:
						if side < 0:
							lo -= Vector2(out)
						else:
							hi += Vector2(out)
				Look.slab(holder, lo.x + 0.08, hi.x - 0.08, y, y + 0.008, lo.y + 0.08, hi.y - 0.08, Look.TEAL, {"line": 1.0, "shadow": false})
				for end: int in [0, wide]:
					var c := Vector3(x, y + 0.18, z) + (Vector3(end, 0, 0.5) if along.x == 1 else Vector3(0.5, 0, end))
					Look.box(holder, Vector3(0.1, 0.36, 1.02) if along.x == 1 else Vector3(1.02, 0.36, 0.1), c, Look.TEAL)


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

static func _pieces(root: Node3D, town: TownScript, boxes: Array, seed_value: int, skip: Array, out: Dictionary) -> void:
	for b: Dictionary in boxes:
		var what: String = b["what"]
		if b["thin"] or what in GROUNDS or what in HOUSES or BODY.has(what) or not Kit.has_piece(what):
			continue
		var w := int(b["x1"]) - int(b["x0"])
		var d := int(b["z1"]) - int(b["z0"])
		var h := float(b["y1"]) - float(b["y0"])
		if what in skip:                                # the game stands a body of its own there
			(out["skipped"] as Array).append({"type": what, "at": Vector3(float(b["x0"]), float(b["y0"]), float(b["z0"])), "size": Vector3(w, h, d), "note": ""})
			continue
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
		if t in (out.get("skip", []) as Array) and (t != "loose" or Kit.stack_kind(String(th.get("note", ""))) != ""):
			(out["skipped"] as Array).append({"type": t, "at": Vector3(x, float(town.top[i]), z), "size": Vector3(w, 0, d), "note": String(th.get("note", ""))})
			continue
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
		if b["what"] == "arch":
			var over := 0.0
			for c: Dictionary in boxes:                # the rock on its sea side
				if c["what"] == "cliff" and float(c["x0"]) <= float(b["x0"]) and float(c["x1"]) > float(b["x0"]) and float(c["z0"]) <= float(b["z1"]) and float(c["z1"]) > float(b["z1"]):
					over = maxf(over, float(c["y1"]) - float(b["y0"]))
			var stone := Kit.arch(float(b["x1"]) - float(b["x0"]), float(b["z1"]) - float(b["z0"]), float(b["y1"]) - float(b["y0"]), int(b["weight"]), ROCK, ROCK_TOP, over)
			stone.position = Vector3(float(b["x0"]), float(b["y0"]), float(b["z0"]))
			root.add_child(stone)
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
