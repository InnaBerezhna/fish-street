extends RefCounted
## The town kit: every piece of the town, each built by one call and each a thing the player uses.
##     const Kit := preload("res://look/town/kit.gd")
##     add_child(Kit.house(5, 4, 6, 7))             # 5 wide, 4 deep, 6 high, look number 7
## A piece's origin is the north-west corner of its footprint, on the ground it stands on. It grows toward +x
## (east) and +z (south, toward the camera). Sizes are in tiles: 1 tile is 1 metre. The kit is look only:
## no piece has a collision shape. Each piece notes its solid boxes and standing places as plain data (see
## piece.gd). What the player does with each piece is in README.md.

const Look := preload("res://look/look.gd")
const Stack := preload("res://look/stack/stack.gd")
const Cloth := preload("res://look/anim/cloth.gd")
const Piece := preload("res://look/town/piece.gd")
const Structure := preload("res://look/town/structure.gd")
const Loose := preload("res://look/town/props_loose.gd")

# The house colours. Walls stay pale so the cream edge, the windows and the animals lead.
const WALLS: Array[Color] = [Color("f2e6cc"), Color("f2e6cc"), Color("f2e6cc"), Color("fff3d9"), Color("fff3d9"), Color("fff3d9"), Color("f0c9b0"), Color("f0c9b0"),
	Color("f7dcae"), Color("f7dcae"), Color("ecab8c")]
const ROOFS: Array[Color] = [Color("c8ced6"), Color("d5d9e4"), Color("bcc3d6"), Color("c8ced6")]
const TRIMS: Array[Color] = [Color("18b5a4"), Color("18b5a4"), Color("2d8d9e"), Color("3f9a5a"), Color("9a6f42"), Color("e58c4d")]
const DOORS: Array[Color] = [Color("5f6078"), Color("18b5a4"), Color("c99a5b"), Color("3f9a5a"), Color("9a6f42")]
const BANDS: Array[Color] = [Color("ecab8c"), Color("8fd9cb"), Color("c8ced6"), Color("f7c95c")]
const CLOTHS: Array[Color] = [Color("ffc21a"), Color("ffc21a"), Color("18b5a4"), Color("63c06e"), Color("f08a5d")]
const NAVY := Color("2b3152")            # iron: lamp posts, bollards, grilles
const WATER := Color("7fe0d2")


static func rng_of(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 7919 + 13
	return rng


## The look of one house, drawn from a seed: wall, roof, shutters, door and the painted band at its foot.
static func style(rng: RandomNumberGenerator) -> Dictionary:
	var wall: Color = WALLS[rng.randi() % WALLS.size()]
	var band: Color = BANDS[rng.randi() % BANDS.size()]
	if band.is_equal_approx(wall):
		band = BANDS[1]
	return {
		"wall": wall,
		"roof": ROOFS[rng.randi() % ROOFS.size()],
		"trim": TRIMS[rng.randi() % TRIMS.size()],
		"door": DOORS[rng.randi() % DOORS.size()],
		"band": band,
		"band_h": [0.0, 0.5, 0.7, 0.9][rng.randi() % 4],
		"shutters": rng.randf() < 0.6,
		"lit": rng.randf_range(0.25, 0.7),
		"boxes": [0.0, 0.0, 0.35, 0.7][rng.randi() % 4],
		"win": [0, 0, 0, 1, 2][rng.randi() % 5],
		"attic": rng.randf() < 0.3,
		"ivy": rng.randf() < 0.22,
	}


# A node whose x runs along a wall to the right, y up and z out of the wall, at the wall's left foot.
static func _on(parent: Node3D, at: Vector3, along: Vector3, n: Vector3) -> Node3D:
	var f := Node3D.new()
	f.transform = Transform3D(Basis(along, Vector3.UP, n), at)
	parent.add_child(f)
	return f


## A window on a wall: `f` is the wall's frame (see _on), (u, v) the middle of its sill. Lit at dusk when `lit`.
static func window(f: Node3D, u: float, v: float, st: Dictionary, lit := false, size := Vector2(0.8, 1.05)) -> void:
	var trim: Color = st["trim"]
	var hw := size.x * 0.5
	Look.box(f, Vector3(size.x + 0.16, size.y + 0.16, 0.05), Vector3(u, v + size.y * 0.5, 0.025), Look.PAPER)
	Look.box(f, Vector3(size.x, size.y, 0.03), Vector3(u, v + size.y * 0.5, 0.055), Look.GLASS, {"lamp": true, "line": 0.0} if lit else {"line": 0.0})
	Look.box(f, Vector3(0.05, size.y, 0.02), Vector3(u, v + size.y * 0.5, 0.075), Look.PAPER, {"line": 0.0, "edges": 0})
	Look.box(f, Vector3(size.x, 0.05, 0.02), Vector3(u, v + size.y * 0.62, 0.075), Look.PAPER, {"line": 0.0, "edges": 0})
	Look.box(f, Vector3(size.x + 0.3, 0.09, 0.18), Vector3(u, v - 0.045, 0.09), Look.PAPER)
	if st.get("shutters", false):
		for side: float in [-1.0, 1.0]:
			Look.box(f, Vector3(0.36, size.y + 0.1, 0.05), Vector3(u + side * (hw + 0.27), v + size.y * 0.5, 0.03), trim)


## A door on a wall, its foot at (u, v).
static func door(f: Node3D, u: float, v: float, st: Dictionary, size := Vector2(0.9, 1.65)) -> void:
	Look.box(f, Vector3(size.x + 0.2, size.y + 0.1, 0.06), Vector3(u, v + (size.y + 0.1) * 0.5, 0.03), Look.PAPER)
	Look.box(f, Vector3(size.x, size.y, 0.04), Vector3(u, v + size.y * 0.5, 0.07), st["door"], {"line": 0.0})
	Look.box(f, Vector3(0.09, 0.09, 0.05), Vector3(u + size.x * 0.3, v + size.y * 0.5, 0.11), Look.MARIGOLD, {"line": 0.0})
	Look.box(f, Vector3(size.x + 0.4, 0.1, 0.34), Vector3(u, v + 0.05, 0.17), Look.STONE)


## Dresses one run of wall (from Structure.build) as a house front: a window in most bays of every floor and,
## with {"door": true}, one door on the ground floor. Options: "foot" the height of the house's own floor
## (default the run's foot); "blocked" a Callable(u, y0, y1) that returns true where something stands before
## the wall; "balconies" a list of [u, y] where a balcony hangs, each of which gets a door.
static func front(parent: Node3D, run: Dictionary, st: Dictionary, rng: RandomNumberGenerator, o: Dictionary = {}) -> void:
	var length: float = run["len"]
	var y0: float = run["y0"]
	var y1: float = run["y1"]
	var foot: float = o.get("foot", y0)
	var floors := int((y1 - foot + 0.01) / 2.0)
	if length < 0.99 or y1 - maxf(y0, foot) < 1.5:
		return
	var a: Vector3 = run["a"]
	var f := _on(parent, Vector3(a.x, 0, a.z), run["along"], run["n"])
	f.name = "Front"
	var bays := maxi(1, int((length + 0.3) / 1.7))
	var gap := length / bays
	var door_bay := rng.randi() % bays if o.get("door", false) else -1
	var blocked: Callable = o.get("blocked", Callable())
	if st.get("kind", "") == "laundry" and int(run["dir"]) == 2 and y1 - foot >= 3.5 and length >= 3.0:
		laundry_sign(f, length * 0.5, foot + 2.55)
	for b: Array in o.get("balconies", []):
		door(f, float(b[0]), float(b[1]), st, Vector2(0.8, 1.6))
	if st.get("ivy", false) and y1 - y0 > 3.0 and length >= 3.0:
		ivy(f, 0.42 if rng.randf() < 0.5 else length - 0.42, y1 - 0.05, 0.9, rng.randf_range(1.2, 2.6), rng)
	for fl in maxi(floors, 1):
		var fy := foot + fl * 2.0
		if fy < y0 - 0.01:
			continue
		for bay in bays:
			var u := (bay + 0.5) * gap
			var roll := rng.randf()
			var lit := rng.randf() < float(st["lit"])
			if blocked.is_valid() and blocked.call(u, fy + 0.1, minf(fy + 1.9, y1)):
				continue
			if fl == 0 and bay == door_bay:
				door(f, u, fy, st)
			elif y1 - fy >= 1.9 and roll < 0.88:
				var kind := int(st.get("win", 0))
				if st.get("attic", false) and fl == floors - 1 and floors > 1:
					window(f, u, fy + 0.8, {"trim": st["trim"]}, lit, Vector2(0.62, 0.62))
				elif kind == 1 and fl > 0:                      # a tall window with a small iron rail
					window(f, u, fy + 0.3, st, lit, Vector2(minf(0.72, gap - 0.5) if st.get("shutters", false) else 0.72, 1.4))
					Look.box(f, Vector3(0.84, 0.05, 0.05), Vector3(u, fy + 0.78, 0.14), NAVY, {"line": 0.0, "edges": 0})
					for bx: float in [-0.36, -0.12, 0.12, 0.36]:
						Look.box(f, Vector3(0.035, 0.46, 0.035), Vector3(u + bx, fy + 0.54, 0.14), NAVY, {"line": 0.0, "edges": 0})
				elif kind == 2 and gap >= 1.9:
					window(f, u, fy + 0.7, st, lit, Vector2(1.1, 0.95))
				else:
					window(f, u, fy + 0.62, st, lit, Vector2(minf(0.8, gap - 0.5), 1.05) if st.get("shutters", false) and gap < 1.75 else Vector2(0.8, 1.05))
					if fl > 0 and rng.randf() < float(st.get("boxes", 0.0)):
						flower_box(f, u, fy + 0.62, rng)
			elif y1 - fy >= 1.4 and roll < 0.88:
				window(f, u, fy + 0.5, {"trim": st["trim"]}, lit, Vector2(0.7, 0.6))


## Ivy hanging from the top of a wall: flat leaves in one green, drawn on the wall's frame (see _on). (u, v) is
## the middle of its top. It never reaches the ground: a clump on the ground is a hiding place, ivy on a wall is paint.
static func ivy(f: Node3D, u: float, v: float, width: float, drop: float, rng: RandomNumberGenerator) -> void:
	var rows := maxi(2, int(drop / 0.36))
	for r in rows:
		var t := float(r) / rows
		var wide := width * (1.0 - 0.75 * t)
		var n := maxi(1, int(wide / 0.34))
		var lean := sin(float(r) * 0.9 + u) * 0.2
		for i in n:
			var size := rng.randf_range(0.42, 0.62) * (1.0 - 0.3 * t)
			var x := u + lean + (float(i) + 0.5 - n * 0.5) * (wide / n) + rng.randf_range(-0.06, 0.06)
			var y := v - t * drop - rng.randf_range(0.0, 0.14)
			Look.cyl(f, Vector3(size, 0.04, size), Vector3(x, y, 0.24 + 0.012 * ((i + r) % 3)), Look.LEAF if (i + r * 2) % 5 != 0 else Look.LEAF_DARK,
				{"line": 1.8, "edges": 0, "rot": Vector3(PI * 0.5, 0, 0), "shadow": false})


## A flower box under a window, on the wall's frame: (u, v) is the middle of the sill.
static func flower_box(f: Node3D, u: float, v: float, rng: RandomNumberGenerator) -> void:
	Look.box(f, Vector3(0.84, 0.2, 0.2), Vector3(u, v - 0.17, 0.2), Look.BRICK)
	for i in 4:
		var x := u - 0.3 + 0.2 * i
		Look.cyl(f, Vector3(0.26, 0.04, 0.26), Vector3(x, v - 0.02 + 0.03 * (i % 2), 0.3), Look.LEAF, {"line": 1.6, "edges": 0, "rot": Vector3(PI * 0.5, 0, 0), "shadow": false})
	for i in 3:
		var x := u - 0.2 + 0.2 * i + rng.randf_range(-0.03, 0.03)
		Look.cyl(f, Vector3(0.15, 0.04, 0.15), Vector3(x, v + 0.07 + 0.03 * ((i + 1) % 2), 0.33), Look.MARIGOLD, {"line": 1.4, "edges": 0, "rot": Vector3(PI * 0.5, 0, 0), "shadow": false})


## The laundromat's sign, on the wall's frame: a navy board with three round machine doors. It marks home.
static func laundry_sign(f: Node3D, u: float, v: float) -> void:
	Look.box(f, Vector3(2.4, 0.62, 0.08), Vector3(u, v, 0.05), NAVY)
	for i in 3:
		var c := Vector3(u - 0.72 + 0.72 * i, v, 0.1)
		Look.cyl(f, Vector3(0.44, 0.04, 0.44), c, Look.PAPER, {"line": 0.0, "rot": Vector3(PI * 0.5, 0, 0), "shadow": false})
		Look.cyl(f, Vector3(0.26, 0.04, 0.26), c + Vector3(0, 0, 0.02), WATER if i != 1 else Look.MARIGOLD, {"line": 0.0, "edges": 0, "rot": Vector3(PI * 0.5, 0, 0), "shadow": false})


## A house block: walls with windows, a door and shutters, and a flat roof that is a road for a cat.
static func house(w: int, d: int, h: int, seed_value := 1, o: Dictionary = {}) -> Node3D:
	var p := Piece.make("House")
	var rng := rng_of(seed_value)
	var st: Dictionary = o.get("style", style(rng))
	var s := Structure.new(w, d)
	s.base = 0.0
	for i in w * d:
		s.top[i] = float(h)
		s.ground[i] = 0.0
		s.face[i] = 1
		s.edge[i] = 1
		s.walls[i] = 1
		s.lot[i] = 1
		s.top_col[i] = st["roof"]
		s.wall_col[i] = st["wall"]
		s.band_col[i] = st["band"]
		s.band_h[i] = st["band_h"]
	var made := s.build()
	p.add_child(made["node"])
	for r: Dictionary in made["runs"]:
		if int(r["dir"]) != 0:                         # the north side is never seen
			front(p, r, st, rng, {"door": int(r["dir"]) == 2})
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## A flat roof alone, `t` thick, for a top that is not a house: the cream edge marks it as a place to stand.
static func roof(w: float, d: float, colour := Look.STONE, t := 0.3) -> Node3D:
	var p := Piece.make("Roof")
	Look.slab(p, 0, w, -t, 0, 0, d, colour, {"top": 0.16})
	Piece.top(p, 0, w, 0, d, 0.0)
	return p


## An awning: cloth that throws the cat up. Its origin is the north-west corner of the cloth, at the cloth's
## height; it is `w` by `d` and its front posts reach `h` down to the ground. Call bounce() on the node
## named "Cloth" when a cat lands on it.
static func awning(w: float, d: float, h: float, seed_value := 1, o: Dictionary = {}) -> Node3D:
	var p := Piece.make("Awning", "cloth")
	var rng := rng_of(seed_value)
	var colour: Color = o.get("colour", CLOTHS[rng.randi() % CLOTHS.size()])
	var stripes := maxi(4, int(w * 2.0) * 2 / 2 * 2)
	var cloth := Cloth.sheet(Vector2(w, d), Look.PAPER, {"colour2": colour, "stripes": stripes, "pin": "corners", "sag": 0.008, "wind": 0.006})
	cloth.name = "Cloth"
	cloth.position = Vector3(w * 0.5, 0, 0)
	p.add_child(cloth)
	var fall := Cloth.sheet(Vector2(w, 0.34), Look.PAPER, {"colour2": colour, "stripes": stripes, "hang": true, "pin": "top", "wind": 0.03})
	fall.name = "Fall"
	fall.position = Vector3(w * 0.5, -0.02, d)
	p.add_child(fall)
	for x: float in [0.06, w - 0.06]:
		Look.bar(p, Vector3(x, -h, d - 0.06), Vector3(x, 0.0, d - 0.06), 0.08, NAVY, {"line": 0.0})
		Look.bar(p, Vector3(x, -0.04, 0.0), Vector3(x, -0.04, d), 0.06, NAVY, {"line": 0.0})
	Look.bar(p, Vector3(0, -0.04, d - 0.06), Vector3(w, -0.04, d - 0.06), 0.06, NAVY, {"line": 0.0})
	Piece.top(p, 0, w, 0, d, 0.0, "cloth")
	return p


## A balcony: a ledge with room under it. Its origin is the north-west corner of its floor, at floor height.
## The rail is low and thin: it is there to say "balcony", and a cat goes over it.
static func balcony(w: float, d: float, seed_value := 1) -> Node3D:
	var p := Piece.make("Balcony")
	var rng := rng_of(seed_value)
	Look.slab(p, 0, w, -0.16, 0, 0, d, Look.STONE, {"top": 0.14})
	for x: float in [0.25, w - 0.25]:                   # the two stone brackets that carry it
		Look.slab(p, x - 0.1, x + 0.1, -0.5, -0.16, 0, d * 0.7, Look.STONE)
	var rail := 0.42
	var posts := maxi(2, int(w / 0.33))
	for i in posts + 1:
		var x := 0.05 + (w - 0.1) * i / posts
		Look.bar(p, Vector3(x, 0, d - 0.05), Vector3(x, rail, d - 0.05), 0.05, Look.WOOD, {"line": 0.0, "square": true, "edges": 0})
	Look.slab(p, 0, w, rail, rail + 0.07, d - 0.09, d - 0.01, Look.WOOD)
	for x: float in [0.04, w - 0.04]:
		Look.slab(p, x - 0.04, x + 0.04, rail, rail + 0.07, 0, d - 0.05, Look.WOOD)
	if rng.randf() < 0.75:                              # a flower box on the rail
		flowers(p, Vector3(w * 0.5, rail + 0.07, d - 0.05), minf(w - 0.3, 1.2), rng)
	Piece.top(p, 0, w, 0, d, 0.0)
	return p


## A roof of boards on four posts: a hard top with room under it (a stall roof, a lean-to). Its origin is the
## north-west corner of the boards, at their height; `h` is the room below.
static func lean_to(w: float, d: float, h: float) -> Node3D:
	var p := Piece.make("LeanTo")
	Look.slab(p, 0, w, -0.12, 0, 0, d, Look.WOOD, {"top": 0.1, "pattern": "planks", "size": Vector2(0.34, 0.34), "pattern_ink": 0.4})
	for x: float in [0.08, w - 0.08]:
		for z: float in [0.08, d - 0.08]:
			Look.bar(p, Vector3(x, -h, z), Vector3(x, -0.12, z), 0.1, Look.WOOD_DARK, {"line": 0.0, "square": true})
	Look.slab(p, 0, w, -0.26, -0.12, d - 0.1, d - 0.02, Look.WOOD_DARK, {"line": 0.0})
	Piece.top(p, 0, w, 0, d, 0.0)
	return p


## Flowers: a few marigold heads over a few leaves, `width` wide, standing at `at`.
static func flowers(parent: Node3D, at: Vector3, width: float, rng: RandomNumberGenerator, colour := Look.MARIGOLD) -> void:
	var n := maxi(2, int(width / 0.28))
	for i in n:
		var x := at.x - width * 0.5 + width * (i + 0.5) / n
		Look.ball(parent, Vector3(0.34, 0.26, 0.3), Vector3(x, at.y + 0.08, at.z + rng.randf_range(-0.03, 0.03)), Look.LEAF, {"line": 1.6})
	for i in n:
		var x := at.x - width * 0.5 + width * (i + 0.5) / n + rng.randf_range(-0.05, 0.05)
		Look.ball(parent, Vector3(0.2, 0.18, 0.2), Vector3(x, at.y + 0.24 + rng.randf_range(0.0, 0.07), at.z + 0.03), colour, {"line": 1.6})


## A street lamp with a hood: a single perch two tiles up. Lit at dusk. Its origin is the corner of its tile.
static func lamp(h := 2.0) -> Node3D:
	var p := Piece.make("Lamp")
	Look.cyl(p, Vector3(0.46, 0.18, 0.46), Vector3(0.5, 0.09, 0.5), NAVY)
	Look.cyl(p, Vector3(0.3, 0.14, 0.3), Vector3(0.5, 0.25, 0.5), NAVY, {"line": 0.0})
	Look.cyl(p, Vector3(0.14, h - 1.1, 0.14), Vector3(0.5, 0.32 + (h - 1.1) * 0.5, 0.5), NAVY)
	Look.box(p, Vector3(0.26, 0.08, 0.26), Vector3(0.5, h - 0.74, 0.5), NAVY, {"line": 0.0})
	Look.box(p, Vector3(0.34, 0.56, 0.34), Vector3(0.5, h - 0.42, 0.5), Color("fdeeb5"), {"lamp": true})
	Look.box(p, Vector3(0.54, 0.14, 0.54), Vector3(0.5, h - 0.07, 0.5), NAVY, {"top": 0.09})
	Piece.block(p, 0.11, 0.89, 0, h, 0.11, 0.89)
	return p


## A thing the stack kit has, drawn by the stack kit so a fixed one and a loose one are the same thing. Its foot
## is at `at`; it is stretched in height alone so its top is `high` above the foot (0 leaves its own height).
## Fixed scenery does not run its springs, and a fixed crate or barrel wears the strap: strap means it stays.
static func stacked(parent: Node3D, kind: String, at: Vector3, high := 0.0, fixed := true) -> Node3D:
	var holder := Node3D.new()
	holder.position = at
	var s := Stack.make(kind, {"strapped": true}) if fixed and kind in ["crate", "barrel"] else Stack.make(kind)
	if high > 0.0:
		holder.scale.y = high / (Stack.bake(kind)["body"] as AABB).end.y
	holder.add_child(s)
	if fixed:
		holder.process_mode = Node.PROCESS_MODE_DISABLED
	parent.add_child(holder)
	return holder


## A stack of crates filling `w` by `d` by `h` tiles: a way up from the ground.
static func crates(w: int, d: int, h: int) -> Node3D:
	var p := Piece.make("Crates")
	for x in w:
		for z in d:
			for y in h:
				var c := stacked(p, "crate", Vector3(x + 0.5, y, z + 0.5), 1.0)
				if y > 0:                                   # only the lowest of a stack lays a shade
					(c.get_child(0).get_node("shade") as Node3D).visible = false
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## Barrels, one to a tile, stacked `h` high: a way up from the ground.
static func barrels(w: int, d: int, h: int) -> Node3D:
	var p := Piece.make("Barrels")
	for x in w:
		for z in d:
			for y in h:
				var c := stacked(p, "barrel", Vector3(x + 0.5, y, z + 0.5), 1.0)
				if y > 0:                                   # only the lowest of a stack lays a shade
					(c.get_child(0).get_node("shade") as Node3D).visible = false
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## One tile of stairs, `wide` tiles across: three steps that climb one tile. `at` is the north-west corner of
## its foot, `dir` the way it climbs (1 north, 2 south, 3 east, 4 west). Steps are cool stone with a thin cream
## nose, so a stair never looks like a lane.
static func steps(parent: Node3D, at: Vector3, wide: int, dir: int) -> void:
	for i in 3:
		var lo := i / 3.0
		var hi := (i + 1) / 3.0
		var x0 := at.x
		var x1 := at.x + (wide if dir <= 2 else 1)
		var z0 := at.z
		var z1 := at.z + (1 if dir <= 2 else wide)
		match dir:
			1:
				z0 = at.z + 1.0 - hi
				z1 = at.z + 1.0 - lo
			2:
				z0 = at.z + lo
				z1 = at.z + hi
			3:
				x0 = at.x + lo
				x1 = at.x + hi
			4:
				x0 = at.x + 1.0 - hi
				x1 = at.x + 1.0 - lo
		var slab := Look.slab(parent, x0, x1, at.y, at.y + hi, z0, z1, Look.STEP, {"top": 0.07, "line": 0.0, "steps": true})
		(slab.material_override as ShaderMaterial).set_shader_parameter("edge_px", 0.7)


## A flight of stairs `wide` across and `rise` tiles high, climbing the way `dir` says.
static func stairs(wide: int, rise: int, dir := 1) -> Node3D:
	var p := Piece.make("Stairs")
	var step: Vector3 = [Vector3.ZERO, Vector3(0, 0, -1), Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-1, 0, 0)][dir]
	for k in rise:
		var at := step * k + Vector3(0, k, 0)
		if dir == 1:
			at.z += rise - 1
		elif dir == 4:
			at.x += rise - 1
		steps(p, at, wide, dir)
	return p


## A low wall: its top is a tightrope that holds a walking cat. `len` tiles long along x, 1 tile deep.
static func low_wall(length: int, h := 1.0) -> Node3D:
	var p := Piece.make("Wall", "narrow")
	Look.slab(p, 0, length, 0, h, 0.2, 0.8, Look.BANK, {"pattern": "blocks", "size": Vector2(0.8, 0.4), "pattern_ink": 0.3})
	Look.slab(p, -0.04, length + 0.04, h - 0.14, h, 0.12, 0.88, Look.STONE, {"top": 0.1})
	Piece.block(p, 0, length, 0, h, 0.12, 0.88, "narrow")
	return p


# ---------- things with a top and room below ----------

## Any thin thing of the level data by its type name: "line", "wire", "rail", "plank", "branch", "hull", "arcade".
## Its origin is the north-west corner of its footprint at the height of its top; `h` is the room below it.
static func thin(type: String, w: float, d: float, h: float, seed_value := 1, note := "") -> Node3D:
	match type:
		"line": return washing(w, d, seed_value)
		"wire": return wire(w, d)
		"rail": return rail(w, d, "pipe" in note)
		"plank": return plank(w, d)
		"branch": return branch(w, d)
		"hull": return hull(w, d, h)
		"arcade": return arcade(w, d, h)
		"awning": return awning(w, d, h, seed_value)
		"balcony": return lean_to(w, d, h) if "roof" in note or "lean-to" in note or "boards" in note else balcony(w, d, seed_value)
	var p := roof(w, d, Look.WOOD, 0.16)
	return p


## Washing on two lines: a strip of cloth one tile wide that throws the cat up. It runs along its longer side.
static func washing(w: float, d: float, seed_value := 1) -> Node3D:
	var p := Piece.make("Washing", "cloth")
	var rng := rng_of(seed_value)
	var along_x := w >= d
	var length := w if along_x else d
	var f := Node3D.new()                               # inside f the line runs along x
	f.name = "Line"
	if not along_x:
		f.rotation.y = -PI * 0.5
		f.position.x = 1.0
	p.add_child(f)
	for z: float in [0.12, 0.88]:
		Look.bar(f, Vector3(0.5, -0.025, z), Vector3(length - 0.5, -0.025, z), 0.05, Look.WOOD_DARK, {"line": 0.0, "square": true, "edges": 0})
	for x: float in [0.5, length - 0.5]:
		Look.slab(f, x - 0.06, x + 0.06, -0.3, 0.0, 0.06, 0.94, Look.WOOD_DARK)
	var x := 1.0
	var n := 0
	while x < length - 1.01:
		var wide := minf(1.0 if rng.randf() < 0.6 else 2.0, length - 1.0 - x)       # sheets meet on tile borders, so the middle of every tile is cloth
		var colour: Color = [Look.PAPER, Look.MARIGOLD, Look.PAPER, WATER, Look.PAPER, Color("f0c9b0")][(n + rng.randi() % 2) % 6]
		var sheet := Cloth.sheet(Vector2(wide - 0.08, 0.76), colour, {"pin": "ends", "sag": 0.008, "wind": 0.006})
		sheet.name = "Cloth%d" % n
		sheet.position = Vector3(x + wide * 0.5, 0.0, 0.12)
		f.add_child(sheet)
		var tail := Cloth.sheet(Vector2(wide - 0.08, rng.randf_range(0.35, 0.8)), colour, {"hang": true, "pin": "top", "wind": 0.05})
		tail.position = Vector3(x + wide * 0.5, -0.01, 0.9)
		f.add_child(tail)
		x += wide
		n += 1
	if along_x:
		Piece.top(p, 0, w, 0, 1, 0.0, "cloth")
	else:
		Piece.top(p, 0, 1, 0, d, 0.0, "cloth")
	return p


## A wire between two tops: a tightrope. set_live(wire, true) shows the coral sparks of the day's live stretch.
static func wire(w: float, d: float) -> Node3D:
	var p := Piece.make("Wire", "narrow")
	var a := Vector3(0.5, -0.03, 0.5)
	var b := Vector3(w - 0.5, -0.03, d - 0.5)
	Look.bar(p, a + Vector3(0, -0.075, 0), b + Vector3(0, -0.075, 0), 0.13, Look.INK, {"line": 0.0, "square": true, "edges": 0})
	Look.bar(p, a + Vector3(0, -0.005, 0), b + Vector3(0, -0.005, 0), 0.07, Look.PAPER, {"line": 0.0, "square": true, "edges": 0, "top": 0.2})
	for e: Vector3 in [a, b]:
		Look.cyl(p, Vector3(0.2, 0.6, 0.2), e + Vector3(0, -0.1, 0), Look.MARIGOLD, {"line": 1.6})
	for e: Vector3 in [a, b]:
		Look.cyl(p, Vector3(0.16, 0.2, 0.16), e + Vector3(0, -0.06, 0), Look.PAPER)
	var sparks := Node3D.new()
	sparks.name = "Sparks"
	sparks.visible = false
	p.add_child(sparks)
	var n := maxi(2, int((b - a).length() / 1.2))
	for i in n:
		var c := a.lerp(b, (i + 0.5) / n) + Vector3(0, 0.03, 0)
		for k in 4:                                     # a little coral star on the wire: danger
			var ang := k * PI * 0.25
			Look.bar(sparks, c - Vector3(cos(ang), sin(ang), 0) * 0.2, c + Vector3(cos(ang), sin(ang), 0) * 0.2, 0.05, Look.CORAL, {"line": 0.0, "glow": 1.0, "square": true, "edges": 0})
	Piece.top(p, minf(a.x, b.x) - 0.06, maxf(a.x, b.x) + 0.06, minf(a.z, b.z) - 0.06, maxf(a.z, b.z) + 0.06, 0.0, "narrow")
	return p


## Shows or hides the sparks of a live wire.
static func set_live(wire_piece: Node3D, on: bool) -> void:
	(wire_piece.get_node("Sparks") as Node3D).visible = on


## A rail, a gutter or a pipe: a tightrope along a wall. With `pipe` it is a round grey pipe with collars.
static func rail(w: float, d: float, pipe := false) -> Node3D:
	var p := Piece.make("Rail", "narrow")
	var a := Vector3(0.5, 0, 0.5)
	var b := Vector3(w - 0.5, 0, d - 0.5)
	if w >= d:
		a.x = 0.0
		b.x = w
	else:
		a.z = 0.0
		b.z = d
	if pipe:
		Look.bar(p, a + Vector3(0, -0.07, 0), b + Vector3(0, -0.07, 0), 0.14, Look.METAL, {"line": 1.0})
		var n := maxi(2, int((b - a).length() / 1.5))
		for i in n + 1:
			var c := a.lerp(b, float(i) / n)
			Look.bar(p, c.lerp(a, 0.02) + Vector3(0, -0.07, 0), c.lerp(b, 0.02) + Vector3(0, -0.07, 0), 0.2, NAVY, {"line": 0.0})
	else:
		Look.bar(p, a + Vector3(0, -0.04, 0), b + Vector3(0, -0.04, 0), 0.08, NAVY, {"line": 0.0, "square": true, "edges": 0})
		Look.bar(p, a + Vector3(0, -0.015, 0), b + Vector3(0, -0.015, 0), 0.03, Look.PAPER, {"line": 0.0, "square": true, "edges": 0})
		var n := maxi(1, int((b - a).length() / 1.0))
		for i in n + 1:
			var c := a.lerp(b, float(i) / n)
			Look.bar(p, c + Vector3(0, -0.5, 0), c + Vector3(0, -0.04, 0), 0.06, NAVY, {"line": 0.0, "square": true, "edges": 0})
	Piece.top(p, minf(a.x, b.x) - 0.06, maxf(a.x, b.x) + 0.06, minf(a.z, b.z) - 0.06, maxf(a.z, b.z) + 0.06, 0.0, "narrow")
	return p


## A gutter along the edge of a roof, `length` long along x: a tightrope one step out from the wall.
static func gutter(length: float) -> Node3D:
	var p := Piece.make("Gutter", "narrow")
	Look.slab(p, 0, length, -0.14, 0.0, 0.0, 0.16, Look.METAL, {"top": 0.04})
	for x: float in [0.3, length - 0.3]:
		Look.slab(p, x - 0.04, x + 0.04, -0.2, -0.14, -0.02, 0.18, NAVY, {"line": 0.0})
	Piece.top(p, 0, length, 0, 0.16, 0.0, "narrow")
	return p


## A pipe down a wall, `h` tall, standing against the wall behind it (to the north). It marks a way up: the
## dresser puts one beside every ladder of ledges.
static func downpipe(h: float) -> Node3D:
	var p := Piece.make("Pipe")
	Look.bar(p, Vector3(0, 0.1, 0.1), Vector3(0, h - 0.2, 0.1), 0.13, Look.METAL, {"line": 1.0})
	var n := maxi(2, int(h / 1.6))
	for i in n + 1:
		Look.slab(p, -0.11, 0.11, 0.25 + (h - 0.6) * i / n, 0.33 + (h - 0.6) * i / n, 0.0, 0.2, NAVY, {"line": 0.0})
	Look.bar(p, Vector3(0, 0.1, 0.1), Vector3(0, 0.1, 0.32), 0.13, Look.METAL, {"line": 1.0})
	return p


## One tile of parapet or railing, `h` high over the roof it stands on, with an arm toward each neighbour in
## `arms`. A railing is thin iron posts under a cream rail, so what is behind it stays visible; a parapet is a
## low plain wall under a cream cap. Either top is walked.
static func barrier(arms: Array[Vector2i], h: float, iron: bool) -> Node3D:
	var p := Piece.make("Railing" if iron else "Parapet", "narrow")
	var ends := arms.duplicate()
	if ends.is_empty():
		ends = [Vector2i(-1, 0), Vector2i(1, 0)]
	elif ends.size() == 1:
		ends.append(-ends[0])
	var half := 0.13 if iron else 0.27
	for e: Vector2i in ends:
		var x0 := 0.5 - half if e.x >= 0 else 0.0
		var x1 := 0.5 + half if e.x <= 0 else 1.0
		var z0 := 0.5 - half if e.y >= 0 else 0.0
		var z1 := 0.5 + half if e.y <= 0 else 1.0
		if iron:
			Look.slab(p, x0, x1, h - 0.09, h, z0, z1, Look.PAPER, {"line": 0.0, "edges": 0, "top": 0.2})       # no outline: tiles join into one rail
			Look.slab(p, x0, x1, h - 0.15, h - 0.09, z0, z1, NAVY, {"line": 0.0, "edges": 0})
			for t: float in [0.25]:
				var at := Vector2(0.5, 0.5) + Vector2(e) * t
				Look.bar(p, Vector3(at.x, 0, at.y), Vector3(at.x, h - 0.1, at.y), 0.08, NAVY, {"line": 0.0, "square": true, "edges": 0})
		else:
			Look.slab(p, x0, x1, 0, h - 0.14, z0, z1, Color("d9c3b4"), {"line": 1.4, "pattern": "blocks", "size": Vector2(1.0, 0.5), "pattern_ink": 0.18})
			Look.slab(p, x0 - 0.04, x1 + 0.04, h - 0.14, h, z0 - 0.04, z1 + 0.04, Look.PAPER, {"line": 1.6, "top": 0.4})
	Piece.block(p, 0, 1, 0, h, 0, 1, "narrow")
	return p


## A plank between two tops: a bridge.
static func plank(w: float, d: float) -> Node3D:
	var p := Piece.make("Plank")
	var in_x := 0.6 if w > 2.0 and w >= d else 0.02            # its end tiles lie on the roofs it joins
	var in_z := 0.6 if d > 2.0 and d > w else 0.1
	Look.slab(p, in_x, w - in_x, -0.12, 0, in_z, d - in_z, Look.WOOD, {"top": 0.07, "pattern": "planks", "size": Vector2(0.4, 0.4), "pattern_ink": 0.4})
	Piece.top(p, 0, w, 0.1, d - 0.1, 0.0)
	return p


## A branch of a tree: a step of the ladder up its crown.
static func branch(w: float, d: float) -> Node3D:
	var p := Piece.make("Branch")
	Look.slab(p, 0, w, -0.2, 0, 0.15, d - 0.15, Look.WOOD_DARK, {"top": 0.08})
	for i in maxi(2, int(maxf(w, d))):
		var t := (i + 0.5) / maxi(2, int(maxf(w, d)))
		Look.ball(p, Vector3(0.7, 0.45, 0.7), Vector3(w * t if w >= d else w * 0.5, -0.32, d * 0.5 if w >= d else d * t), Look.LEAF, {"line": 1.8})
	Piece.top(p, 0, w, 0.15, d - 0.15, 0.0)
	return p


## A boat upside down on trestles: stand on its keel, or hide under it.
static func hull(w: float, d: float, h: float) -> Node3D:
	var p := Piece.make("Hull", "hollow")
	var deep := minf(0.7, h - 0.5)
	Look.slab(p, 0.0, w, -0.18, 0.0, 0.14, d - 0.14, Look.WOOD_DARK, {"top": 0.08})
	Look.slab(p, 0.06, w - 0.06, -deep * 0.55, -0.18, 0.06, d - 0.06, Look.PAPER)
	Look.slab(p, 0.0, w, -deep, -deep * 0.55, 0.0, d, Look.TEAL)
	for x: float in [0.5, w - 0.5] if w >= d else [w * 0.5]:
		for z: float in [d * 0.5] if w >= d else [0.5, d - 0.5]:
			var across := Vector3(0, 0, 0.42) if w >= d else Vector3(0.42, 0, 0)
			Look.bar(p, Vector3(x, -deep, z) - across * 0.3, Vector3(x, -h, z) - across, 0.09, Look.WOOD, {"line": 0.0, "square": true, "edges": 0})
			Look.bar(p, Vector3(x, -deep, z) + across * 0.3, Vector3(x, -h, z) + across, 0.09, Look.WOOD, {"line": 0.0, "square": true, "edges": 0})
	Piece.top(p, 0, w, 0.14, d - 0.14, 0.0, "hollow")
	return p


## The arcade: a roof on posts. Cats walk on it, dogs stand under it, and nothing dropped from above reaches
## a dog below. Its posts stand along its south side.
static func arcade(w: float, d: float, h: float) -> Node3D:
	var p := Piece.make("Arcade")
	Look.slab(p, 0, w, -0.3, 0, 0, d, Look.STONE, {"top": 0.16})
	var bays := maxi(1, int(round(w / 2.4)))
	for i in bays + 1:
		var x := clampf(w * i / bays, 0.22, w - 0.22)
		Look.slab(p, x - 0.2, x + 0.2, -h, -0.72, d - 0.42, d - 0.02, Look.PAPER)
		Look.slab(p, x - 0.28, x + 0.28, -0.72, -0.3, d - 0.5, d, Look.STONE)
		Look.slab(p, x - 0.28, x + 0.28, -h, -h + 0.22, d - 0.5, d, Look.STONE)
	for i in bays:                                      # a shallow arch in each bay: three flat stones
		var x0 := clampf(w * i / bays, 0.22, w - 0.22) + 0.28
		var x1 := clampf(w * (i + 1) / bays, 0.22, w - 0.22) - 0.28
		Look.slab(p, x0, x0 + 0.34, -0.62, -0.3, d - 0.4, d - 0.04, Look.PAPER, {"line": 0.0})
		Look.slab(p, x1 - 0.34, x1, -0.62, -0.3, d - 0.4, d - 0.04, Look.PAPER, {"line": 0.0})
	Piece.top(p, 0, w, 0, d, 0.0)
	return p


# ---------- gates ----------

## A gate that shows its weight: `length` wide along x from its origin and GATE_H high, too tall to jump.
## Light gates are planks; from 4 they carry iron bands; from 7 they are iron. The weight is painted on both
## faces at the middle. The top is all points, so it never reads as a place to stand.
const GATE_H := 4.0       # as levels/collide GATE_UP

static func gate(length: float, weight: int, shop := false) -> Node3D:
	if shop:
		return shutter(length, weight)
	var p := Piece.make("Gate")
	p.set_meta("weight", weight)
	var leaf := Node3D.new()
	leaf.name = "Leaf"
	p.add_child(leaf)
	var iron := weight >= 7
	for x: float in [0.0, length]:
		Look.slab(p, x - 0.16, x + 0.16, 0, GATE_H + 0.15, -0.16, 0.16, Look.STONE if not iron else NAVY)
		Look.ball(p, Vector3(0.34, 0.34, 0.34), Vector3(x, GATE_H + 0.3, 0), Look.STONE if not iron else NAVY)
	var points := maxi(2, int((length - 0.28) / 0.3))
	var step := (length - 0.28) / points
	for i in points:
		var x := 0.14 + step * (i + 0.5)
		if iron:
			Look.bar(leaf, Vector3(x, 0.05, 0), Vector3(x, GATE_H - 0.3, 0), 0.09, NAVY, {"line": 0.0, "square": true, "edges": 0})
		Look.prism(leaf, Vector3(0.18 if iron else step, 0.3, 0.1), Vector3(x, GATE_H - 0.15, 0), NAVY if iron else Look.WOOD)
	if not iron:
		Look.slab(leaf, 0.14, length - 0.14, 0.06, GATE_H - 0.3, -0.06, 0.06, Look.WOOD, {"pattern": "planks", "size": Vector2(0.3, 0.3), "pattern_ink": 0.45})
	var bands := clampi(weight / 2, 2, 4) if weight >= 4 else 2
	for i in bands:
		var y := 0.35 + (GATE_H - 1.0) * i / (bands - 1)
		Look.slab(leaf, 0.1, length - 0.1, y - 0.09, y + 0.09, -0.1, 0.1, NAVY if weight >= 4 else Look.WOOD_DARK)
	var tall := 0.9
	var half := minf(length * 0.5 - 0.12, 0.85 if weight >= 10 else 0.55)
	Look.slab(leaf, length * 0.5 - half, length * 0.5 + half, 1.45, 1.75 + tall, -0.12, 0.12, NAVY)
	for side: float in [1.0, -1.0]:
		var n := number(weight, false, tall)
		n.position = Vector3(length * 0.5, 1.6, 0.13 * side)
		n.rotation.y = 0.0 if side > 0 else PI
		leaf.add_child(n)
	Piece.solid(p, 0, length, 0, GATE_H, -0.1, 0.1)
	return p


## The stone over a gate in a wall of rock: `w` by `d` and `h` high, from the top of the leaf up. The leaf stands edge-on to the
## camera, so the number hangs here too, on a board that faces the sea. It is what a player reads from a street away.
## `over`: how far up the rock in front of the arch hides it. The board hangs as low as it can be read.
static func arch(w: float, d: float, h: float, weight: int, rock: Color, rock_top: Color, over := 0.0) -> Node3D:
	var p := Piece.make("Arch")
	Look.slab(p, 0, w, 0, h, 0, d, rock)
	Look.slab(p, -0.12, w + 0.12, h - 0.3, h, -0.12, d + 0.12, rock_top)
	for z: float in [0.0, d]:                          # a cut stone at each end of the way through
		Look.slab(p, -0.14, w + 0.14, 0, 0.5, z - 0.3 if z > 0.0 else -0.04, z + 0.04 if z > 0.0 else 0.3, Look.STONE)
	var board := Node3D.new()
	board.position = Vector3(w * 0.5, minf(over + 0.15, h - 1.9), d)
	p.add_child(board)
	Look.slab(board, -0.95, 0.95, 0, 1.9, 0.06, 0.2, NAVY)
	var n := number(weight, false, 1.5)
	n.position = Vector3(0, 0.2, 0.21)
	board.add_child(n)
	Piece.solid(p, 0, w, 0, h, 0, d)
	return p


## The fish shop's shutter: a teal roller shutter under its box, with a fish on the box.
static func shutter(length: float, weight := 7) -> Node3D:
	var p := Piece.make("Shutter")
	p.set_meta("weight", weight)
	var leaf := Node3D.new()
	leaf.name = "Leaf"
	p.add_child(leaf)
	Look.slab(leaf, 0.06, length - 0.06, 0.0, 2.0, -0.05, 0.05, Look.TEAL, {"pattern": "planks", "size": Vector2(0.22, 0.22), "pattern_ink": 0.5})
	Look.slab(leaf, 0.06, length - 0.06, 0.0, 0.16, -0.08, 0.08, NAVY)
	Look.slab(leaf, length * 0.5 - 0.2, length * 0.5 + 0.2, 0.28, 0.36, 0.05, 0.11, Look.MARIGOLD, {"line": 0.0})
	Look.slab(p, -0.1, length + 0.1, 2.0, 2.45, -0.16, 0.16, NAVY)
	for x: float in [-0.04, length + 0.04]:
		Look.slab(p, x - 0.08, x + 0.08, 0, 2.0, -0.1, 0.1, NAVY)
	var fish := Node3D.new()                            # the sign: a small fish in cream on the box
	fish.position = Vector3(length * 0.5, 2.22, 0.17)
	p.add_child(fish)
	Look.ball(fish, Vector3(0.62, 0.26, 0.04), Vector3.ZERO, Look.PAPER, {"line": 0.0})
	Look.prism(fish, Vector3(0.24, 0.2, 0.04), Vector3(-0.38, 0, 0), Look.PAPER, {"line": 0.0, "rot": Vector3(0, 0, -PI * 0.5)})
	Piece.solid(p, 0, length, 0, 2.2, -0.1, 0.1)
	return p


# ---------- blocks that are pieces of their own ----------

const PIECES := ["crate", "barrel", "lamp", "post", "bollard", "fountain", "tree", "boat", "mast", "cart", "dryer", "vending", "winch", "bell", "fan", "bin", "fishbox"]


static func has_piece(what: String) -> bool:
	return what in PIECES


## Any solid block of the level data that is a piece of its own, by its type name. `w`, `d` and `h` are its
## size in tiles; its whole top can be stood on, at exactly `h`.
static func piece(what: String, w: int, d: int, h: float, seed_value := 1) -> Node3D:
	match what:
		"crate": return crates(w, d, int(h))
		"barrel": return barrels(w, d, int(h))
		"lamp": return lamp(h)
		"post": return post(h)
		"bollard": return bollard(h)
		"fountain": return fountain(w, d, h)
		"tree": return tree(w, d, h, seed_value)
		"boat": return boat(w, d, h)
		"mast": return mast(h)
		"cart": return cart(w, d, h)
		"dryer", "vending", "winch", "bell", "fan": return machine(what, w, d, h)
		"bin", "fishbox": return smelly(what, w, d, h)
	return block(w, d, h, Look.BANK)


## A plain block with a standable top.
static func block(w: float, d: float, h: float, colour: Color) -> Node3D:
	var p := Piece.make("Block")
	Look.slab(p, 0, w, 0, h, 0, d, colour, {"top": 0.14})
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## A pole: a single high tile, and an end for a wire.
static func post(h: float) -> Node3D:
	var p := Piece.make("Post", "narrow")
	Look.cyl(p, Vector3(0.34, 0.24, 0.34), Vector3(0.5, 0.12, 0.5), NAVY)
	Look.cyl(p, Vector3(0.18, h - 0.36, 0.18), Vector3(0.5, 0.24 + (h - 0.36) * 0.5, 0.5), Look.WOOD_DARK)
	Look.box(p, Vector3(0.5, 0.12, 0.5), Vector3(0.5, h - 0.06, 0.5), Look.WOOD, {"top": 0.08})
	Piece.block(p, 0.25, 0.75, 0, h, 0.25, 0.75, "narrow")
	return p


## A mooring stump on the quay: one jump from the ground.
static func bollard(h: float) -> Node3D:
	var p := Piece.make("Bollard")
	Look.cyl(p, Vector3(0.62, h - 0.3, 0.62), Vector3(0.5, (h - 0.3) * 0.5, 0.5), NAVY)
	Look.cyl(p, Vector3(0.74, 0.1, 0.74), Vector3(0.5, h * 0.45, 0.5), Look.METAL, {"line": 0.0})
	Look.cyl(p, Vector3(0.96, 0.3, 0.96), Vector3(0.5, h - 0.15, 0.5), NAVY, {"top": 0.1})
	Piece.block(p, 0.02, 0.98, 0, h, 0.02, 0.98)
	return p


## The fountain: a square stone basin whose whole top is a rim to stand on, out of a terrier's reach.
static func fountain(w: float, d: float, h: float) -> Node3D:
	var p := Piece.make("Fountain")
	Look.slab(p, 0.12, w - 0.12, 0, h - 0.3, 0.12, d - 0.12, Look.STONE)
	Look.slab(p, 0, w, h - 0.3, h, 0, d, Look.STONE, {"top": 0.3})
	Look.slab(p, 0.55, w - 0.55, h, h + 0.006, 0.55, d - 0.55, WATER, {"line": 0.0, "shadow": false})
	Look.cyl(p, Vector3(0.5, 0.5, 0.5), Vector3(w * 0.5, h + 0.25, d * 0.5), Look.STONE)
	Look.ball(p, Vector3(0.36, 0.36, 0.36), Vector3(w * 0.5, h + 0.62, d * 0.5), Look.PAPER)
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## A tree: a trunk and a crown with a flat top, the top of a ladder of branches.
static func tree(w: float, d: float, h: float, seed_value := 1) -> Node3D:
	var p := Piece.make("Tree")
	var rng := rng_of(seed_value)
	var crown := minf(1.5, h * 0.5)
	Look.cyl(p, Vector3(0.6, h - crown, 0.6), Vector3(w * 0.5, (h - crown) * 0.5, d * 0.5), Look.WOOD_DARK)
	Look.slab(p, 0, w, h - crown, h, 0, d, Look.LEAF, {"top": 0.14})
	for i in 8:                                         # leaves round the crown, all below its top
		var ang := i * TAU / 8.0 + rng.randf_range(-0.2, 0.2)
		var r := Vector2(w * 0.5 + 0.1, d * 0.5 + 0.1)
		var size := rng.randf_range(0.9, 1.3)
		Look.ball(p, Vector3(size, size * 0.8, size), Vector3(w * 0.5 + cos(ang) * r.x, h - crown * 0.55 - rng.randf_range(0.0, 0.25), d * 0.5 + sin(ang) * r.y),
			Look.LEAF if i % 3 != 0 else Look.LEAF_DARK, {"line": 2.0})
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## A boat: a deck that catches a bad jump. Its bow points along its longer side, past its footprint.
static func boat(w: float, d: float, h: float) -> Node3D:
	var p := Piece.make("Boat")
	var mid := h * 0.5
	Look.slab(p, 0.08, w - 0.08, 0, mid, 0.08, d - 0.08, Look.TEAL)
	Look.slab(p, 0, w, mid, h - 0.14, 0, d, Look.PAPER)
	Look.slab(p, -0.05, w + 0.05, mid - 0.08, mid + 0.08, -0.05, d + 0.05, NAVY, {"line": 0.0})
	Look.slab(p, 0, w, h - 0.14, h, 0, d, Look.WOOD, {"top": 0.14, "pattern": "planks", "size": Vector2(0.3, 0.3), "pattern_ink": 0.35})
	var bow := minf(w, d) * 0.6
	if d >= w:                                          # the bow: two wedges, lower than the deck so they do not read as a place to stand
		Look.prism(p, Vector3(w, bow, h - 0.3 - mid), Vector3(w * 0.5, (mid + h - 0.3) * 0.5, d + bow * 0.5), Look.PAPER, {"rot": Vector3(PI * 0.5, 0, 0)})
		Look.prism(p, Vector3(w - 0.16, bow - 0.1, mid), Vector3(w * 0.5, mid * 0.5, d + bow * 0.5 - 0.05), Look.TEAL, {"rot": Vector3(PI * 0.5, 0, 0)})
	else:
		Look.prism(p, Vector3(d, bow, h - 0.3 - mid), Vector3(w + bow * 0.5, (mid + h - 0.3) * 0.5, d * 0.5), Look.PAPER, {"rot": Vector3(PI * 0.5, PI * 0.5, 0)})
		Look.prism(p, Vector3(d - 0.16, bow - 0.1, mid), Vector3(w + bow * 0.5 - 0.05, mid * 0.5, d * 0.5), Look.TEAL, {"rot": Vector3(PI * 0.5, PI * 0.5, 0)})
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## A step of the harbour light: an iron post with a small deck on top.
static func mast(h: float) -> Node3D:
	var p := Piece.make("Mast")
	Look.slab(p, 0.3, 0.7, 0, h - 0.16, 0.3, 0.7, NAVY)
	for y in range(1, int(h)):
		Look.slab(p, 0.24, 0.76, y - 0.06, y + 0.06, 0.24, 0.76, Look.METAL, {"line": 0.0})
	Look.slab(p, 0, 1, h - 0.16, h, 0, 1, Look.WOOD, {"top": 0.12})
	Piece.block(p, 0, 1, 0, h, 0, 1)
	return p


## A hand cart: a low top in open ground.
static func cart(w: float, d: float, h: float) -> Node3D:
	var p := Piece.make("Cart")
	Look.slab(p, 0.05, w - 0.05, 0.4, h, 0.05, d - 0.05, Look.WOOD, {"top": 0.12, "pattern": "planks", "size": Vector2(0.3, 0.3), "pattern_ink": 0.4})
	for x: float in [0.3, w - 0.3]:
		for z: float in [0.0, d]:
			Look.bar(p, Vector3(x, 0.3, z - 0.05), Vector3(x, 0.3, z + 0.05), 0.6, NAVY)
	Piece.block(p, 0, w, 0, h, 0, d)
	return p


## A machine: bat it and it runs, loud, and the dogs come to look. One to a tile; the marigold button blinks.
## "dryer" is a washing machine, "vending" a drinks machine, "fan" a roof fan, "winch" and "bell" harbour gear.
static func machine(what: String, w: int, d: int, h: float) -> Node3D:
	var p := Piece.make("Machine", "machine")
	var body: Color = {"dryer": Look.PAPER, "vending": Look.TEAL, "fan": Look.STONE, "winch": NAVY, "bell": Look.WOOD}.get(what, Look.PAPER)
	for x in w:
		for z in d:
			if what == "dryer":                         # the stack kit's washer, one to a tile of height
				for y in int(h):
					var c := stacked(p, "washer", Vector3(x + 0.5, y, z + 0.5), 1.0)
					if y > 0:
						(c.get_child(0).get_node("shade") as Node3D).visible = false
			else:
				Look.slab(p, x + 0.03, x + 0.97, 0, h, z + 0.05, z + 0.95, body, {"top": 0.12})
			var f := Vector3(x + 0.5, 0, z + 0.95)
			if what == "vending":
				Look.slab(p, x + 0.12, x + 0.62, h * 0.35, h * 0.9, z + 0.95, z + 0.99, Look.GLASS, {"lamp": Color("fff3d9")})
				Look.slab(p, x + 0.14, x + 0.6, h * 0.1, h * 0.22, z + 0.95, z + 0.99, NAVY, {"line": 0.0})
			elif what == "fan":
				Look.bar(p, f + Vector3(0, h * 0.5, -0.02), f + Vector3(0, h * 0.5, 0.05), 0.7, NAVY)
				Look.bar(p, f + Vector3(0, h * 0.5, 0.0), f + Vector3(0, h * 0.5, 0.08), 0.2, Look.METAL, {"line": 0.0})
			var button := MeshInstance3D.new()          # the same blinking button on every machine
			button.name = "Button"
			button.mesh = Look._unit("box")
			button.scale = Vector3(0.14, 0.14, 0.06)
			button.position = Vector3(x + 0.8, h * 0.83, z + 0.99)
			var m := ShaderMaterial.new()
			m.shader = preload("res://look/town/props_blink.gdshader")
			button.material_override = Look.register(m)
			p.add_child(button)
	Piece.block(p, 0, w, 0, h, 0, d, "machine")
	return p


## A thing that smells: dogs nose at it, and a cat beside it is not smelled. "fishbox" is a crate of fish on ice,
## "bin" a dustbin. Pale wisps rise from it.
static func smelly(what: String, w: int, d: int, h: float) -> Node3D:
	var p := Piece.make("Smelly", "smell")
	if what == "bin":
		for x in w:
			for z in d:
				Look.cyl(p, Vector3(0.84, h - 0.12, 0.84), Vector3(x + 0.5, (h - 0.12) * 0.5, z + 0.5), Look.METAL)
				Look.cyl(p, Vector3(0.96, 0.12, 0.96), Vector3(x + 0.5, h - 0.06, z + 0.5), NAVY, {"top": 0.1})
	else:
		Look.slab(p, 0.02, w - 0.02, 0, h - 0.1, 0.02, d - 0.02, Look.WOOD, {"pattern": "planks", "size": Vector2(0.3, 0.3), "pattern_ink": 0.45})
		Look.slab(p, 0, w, h - 0.1, h, 0, d, Color("eaf4f6"), {"top": 0.12})
		for i in int(w * d):                            # fish laid flat on the ice
			var at := Vector3(0.5 + (i % int(w)) + 0.1 * (i % 2), h + 0.004, 0.5 + int(i / int(w)))
			Look.cyl(p, Vector3(0.62, 0.008, 0.2), at, Look.FISH, {"line": 0.0, "shadow": false})
			Look.cyl(p, Vector3(0.16, 0.008, 0.24), at + Vector3(-0.34, 0, 0), Look.FISH_DARK, {"line": 0.0, "edges": 0, "shadow": false})
	wisps(p, Vector3(w * 0.5, h + 0.75, d * 0.5))
	Piece.block(p, 0, w, 0, h, 0, d, "smell")
	return p


## The sign of a smell: three pale curls that rise, on one card that faces the camera.
static func wisps(parent: Node3D, at: Vector3, size := 1.3) -> MeshInstance3D:
	var card := MeshInstance3D.new()
	card.name = "Wisps"
	var q := QuadMesh.new()
	card.mesh = q
	card.scale = Vector3(size * 0.75, size, 1.0)
	card.position = at
	var m := ShaderMaterial.new()
	m.shader = preload("res://look/town/props_wisps.gdshader")
	card.material_override = Look.register(m)
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(card)
	return card


# ---------- things that lie or stand on a top ----------

## Any other thing of the level data by its type name, or null when the kit has nothing to draw for it
## (animals, pickups and marks belong to other kits). Its origin is the north-west corner of its tile, on the top.
static func thing(type: String, w: float, d: float, seed_value := 1, note := "", tag := "") -> Node3D:
	match type:
		"hide": return hide(w, d, note, seed_value)
		"loose": return loose(note, seed_value)
		"tiles": return cracked(w, d)
		"puddle": return puddle(w, d, seed_value)
		"kerb": return kerb(w, d)
		"tin": return tin()
		"sleep": return hollow() if tag == "old" else null
		"way_out": return number(int(note.to_int()) if note.to_int() > 0 else _first_int(note), true)
	return null


static func _first_int(text: String) -> int:
	var rx := RegEx.new()
	rx.compile("[0-9]+")
	var m := rx.search(text)
	return int(m.get_string()) if m != null else 0


## A hiding place: a low cat in it is not seen. Weeds, lobster pots, or open boxes and baskets, by its note.
static func hide(w: float, d: float, note := "", seed_value := 1) -> Node3D:
	var p := Piece.make("Hide", "hollow")
	var rng := rng_of(seed_value)
	var n := int(maxf(w, d))
	for i in n:
		var c := Vector3(i + 0.5, 0, 0.5) if w >= d else Vector3(0.5, 0, i + 0.5)
		if "weed" in note or "ivy" in note:
			for k in 5:
				var at := c + Vector3(rng.randf_range(-0.38, 0.38), 0, rng.randf_range(-0.3, 0.3))
				var tall := rng.randf_range(0.5, 0.95)
				Look.cone(p, Vector3(0.34, tall, 0.34), at + Vector3(0, tall * 0.5, 0), Look.LEAF if k % 2 == 0 else Look.LEAF_DARK, {"line": 1.6, "rot": Vector3(rng.randf_range(-0.2, 0.2), 0, rng.randf_range(-0.25, 0.25))})
		elif "pot" in note or "net" in note:
			Look.ball(p, Vector3(0.86, 1.1, 0.8), c, Look.WOOD, {"line": 2.0})
			Look.bar(p, c + Vector3(0, 0.26, 0.38), c + Vector3(0, 0.26, 0.44), 0.3, Look.INK, {"line": 0.0, "edges": 0})
			for y: float in [0.12, 0.34]:
				Look.cyl(p, Vector3(0.9 - y * 0.5, 0.04, 0.84 - y * 0.5), c + Vector3(0, y, 0), Look.WOOD_DARK, {"line": 0.0, "edges": 0})
		else:
			Look.slab(p, c.x - 0.42, c.x + 0.42, 0, 0.5, c.z - 0.36, c.z + 0.36, Look.WOOD, {"pattern": "planks", "size": Vector2(0.28, 0.28), "pattern_ink": 0.4})
			Look.slab(p, c.x - 0.34, c.x + 0.34, 0.5, 0.506, c.z - 0.28, c.z + 0.28, Look.INK, {"line": 0.0, "edges": 0, "shadow": false})
	return p


## The stack kit's kind for a loose thing with this note, or "" when the kit has none (a jar, a float, a tile, a box).
static func stack_kind(note: String) -> String:
	for other: String in ["jar", "bottle", "float", "tile", "box", "crate"]:
		if other in note and not "can" in note:
			return ""
	return "tin" if "can" in note else "pot"


## A loose thing: bat it off its ledge onto a dog. It sits a little crooked and rocks when nudged (props_loose.gd).
## The note picks it: a pot, a jar, a can, a float, a tile, a fish box or a crate.
static func loose(note := "", seed_value := 1) -> Node3D:
	var p: Node3D = Loose.new()
	p.name = "Loose"
	p.set_meta("kind", "loose")
	p.set_meta("solids", [])
	p.set_meta("tops", [])
	var body := Node3D.new()
	body.position = Vector3(0.5, 0, 0.5)
	p.add_child(body)
	p.remove_child(p.tilt)
	body.add_child(p.tilt)
	var t: Node3D = p.tilt
	var rng := rng_of(seed_value)
	var same := stack_kind(note)
	if same != "":
		stacked(t, same, Vector3.ZERO, 0.0, false)
		return p
	if "jar" in note or "bottle" in note:
		Look.cyl(t, Vector3(0.3, 0.42, 0.3), Vector3(0, 0.21, 0), Look.TEAL)
		Look.cyl(t, Vector3(0.14, 0.16, 0.14), Vector3(0, 0.5, 0), Look.TEAL)
		Look.cyl(t, Vector3(0.18, 0.06, 0.18), Vector3(0, 0.6, 0), Look.WOOD, {"line": 0.0})
	elif "float" in note:
		Look.ball(t, Vector3(0.44, 0.44, 0.44), Vector3(0, 0.22, 0), Look.MARIGOLD, {"line": 2.0})
		Look.cyl(t, Vector3(0.45, 0.1, 0.45), Vector3(0, 0.22, 0), Look.TEAL, {"line": 0.0, "edges": 0})
	elif "tile" in note:
		Look.box(t, Vector3(0.5, 0.08, 0.4), Vector3(0, 0.04, 0), Look.BRICK)
	elif "box" in note or "crate" in note:
		Look.box(t, Vector3(0.6, 0.36, 0.44), Vector3(0, 0.18, 0), Look.WOOD, {"pattern": "planks", "size": Vector2(0.2, 0.2), "pattern_ink": 0.4})
	return p


## Cracked tiles: a strip that gives way a third of a second after a step. Coral marks it as unsafe.
static func cracked(w: float, d: float) -> Node3D:
	var p := Piece.make("Cracked", "broken")
	Look.slab(p, 0.04, w - 0.04, 0.0, 0.008, 0.04, d - 0.04, Color("ecab8c"), {"pattern": "blocks", "size": Vector2(0.5, 0.34), "pattern_ink": 0.5, "shadow": false})
	var long_x := w >= d
	for side: float in [0.04, (d if long_x else w) - 0.12]:
		if long_x:
			Look.slab(p, 0.04, w - 0.04, 0.008, 0.01, side, side + 0.08, Look.CORAL, {"line": 0.0, "edges": 0, "shadow": false})
		else:
			Look.slab(p, side, side + 0.08, 0.008, 0.01, 0.04, d - 0.04, Look.CORAL, {"line": 0.0, "edges": 0, "shadow": false})
	var n := int(maxf(w, d))
	for i in n:                                         # one forked crack to a tile
		var c := Vector3(i + 0.5, 0.01, 0.5) if long_x else Vector3(0.5, 0.01, i + 0.5)
		for seg: Array in [[Vector3(-0.3, 0, -0.25), Vector3(0.02, 0, 0.0)], [Vector3(0.02, 0, 0.0), Vector3(0.28, 0, -0.08)], [Vector3(0.02, 0, 0.0), Vector3(-0.05, 0, 0.3)]]:
			Look.bar(p, c + seg[0], c + seg[1], 0.035, Look.INK, {"line": 0.0, "square": true, "edges": 0, "shadow": false})
	return p


## Wet ground: the cat keeps its speed and can hardly turn. Flat pale water with a soft outline.
static func puddle(w: float, d: float, seed_value := 1) -> Node3D:
	var p := Piece.make("Puddle", "wet")
	var rng := rng_of(seed_value)
	var n := int(maxf(w, d))
	for i in n:
		var c := Vector3(i + 0.5, 0.004, 0.5) if w >= d else Vector3(0.5, 0.004, i + 0.5)
		var size := Vector3(rng.randf_range(1.1, 1.5), 0.006, rng.randf_range(0.6, 0.86)) if w >= d else Vector3(rng.randf_range(0.6, 0.86), 0.006, rng.randf_range(1.1, 1.5))
		Look.cyl(p, size, c, WATER, {"line": 0.0, "edges": 0, "shadow": false})
	return p


## A low lip on the quay: it stops a run into the sea and does not stop a jump.
static func kerb(w: float, d: float) -> Node3D:
	var p := Piece.make("Kerb")
	if w >= d:
		Look.slab(p, 0, w, 0, 0.3, 0.35, 0.65, Look.STONE, {"pattern": "blocks", "size": Vector2(1.0, 0.3), "pattern_ink": 0.4})
		Piece.solid(p, 0, w, 0, 0.3, 0.35, 0.65)
	else:
		Look.slab(p, 0.35, 0.65, 0, 0.3, 0, d, Look.STONE, {"pattern": "blocks", "size": Vector2(1.0, 0.3), "pattern_ink": 0.4})
		Piece.solid(p, 0.35, 0.65, 0, 0.3, 0, d)
	return p


## The fish tin: it shows the month. set_tin(tin, 1.0) is full, the first morning; 0.0 is empty, the last day.
## Batted off its ledge it rings in the lane.
static func tin() -> Node3D:
	var p := loose("tile")                              # the home tin keeps its own drawing: it shows how full it is
	p.name = "Tin"
	for c in p.tilt.get_children():
		c.queue_free()
	var t: Node3D = p.tilt
	Look.cyl(t, Vector3(0.62, 0.36, 0.62), Vector3(0, 0.18, 0), Look.METAL)
	Look.cyl(t, Vector3(0.63, 0.16, 0.63), Vector3(0, 0.17, 0), Look.MARIGOLD, {"line": 0.0, "edges": 0})
	Look.cyl(t, Vector3(0.5, 0.01, 0.5), Vector3(0, 0.362, 0), Look.INK, {"line": 0.0, "edges": 0, "shadow": false})
	var fill := Node3D.new()
	fill.name = "Fill"
	t.add_child(fill)
	for k in 5:                                         # five small fish stand in it when it is full
		var ang := k * TAU / 5.0
		var fish := Look.ball(fill, Vector3(0.12, 0.34, 0.08), Vector3(cos(ang) * 0.14, 0.42, sin(ang) * 0.14), Look.FISH, {"line": 1.6, "rot": Vector3(0.25 * sin(ang), ang, 0.25 * cos(ang))})
		fish.name = "Fish%d" % k
	return p


## Shows how full the tin is: `amount` from 0 (empty) to 1 (full, five fish).
static func set_tin(tin_piece: Node3D, amount: float) -> void:
	var fill := tin_piece.find_child("Fill", true, false)
	for k in 5:
		(fill.get_child(k) as Node3D).visible = k < int(round(clampf(amount, 0.0, 1.0) * 5.0))


## The hollow worn in the floor where the old cat lies: a shallow oval, flat on the top it lies on.
static func hollow() -> Node3D:
	var p := Piece.make("Hollow")
	Look.cyl(p, Vector3(1.0, 0.004, 0.72), Vector3(0.5, 0.003, 0.5), Color("b9a37c"), {"line": 0.0, "shadow": false})
	Look.cyl(p, Vector3(0.74, 0.004, 0.5), Vector3(0.5, 0.006, 0.52), Color("a8916b"), {"line": 0.0, "edges": 0, "shadow": false})
	return p


# ---------- the faded numbers at the edge of town ----------

const SEGMENTS := ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcdfg"]


## A number painted on a wall in stencil strokes, standing upright and facing +z, its foot at the origin and
## `tall` metres high. Faded, it is the pale mark of a way out that is seen from the first morning;
## set_number_lit() makes it the month's mark.
static func number(value: int, faded := true, tall := 1.6) -> Node3D:
	var p := Piece.make("Number")
	p.set_meta("value", value)
	var m := Look.mat(Look.MARIGOLD, {"unique": true, "line": 0.0})
	p.set_meta("paint", m)
	var text := str(maxi(value, 0))
	var wide := tall * 0.52
	var gap := tall * 0.16
	var t := tall * 0.15
	var x0 := -(text.length() * wide + (text.length() - 1) * gap) * 0.5
	for i in text.length():
		var segs: String = SEGMENTS[int(text[i])]
		var x := x0 + i * (wide + gap)
		var bars := {"a": [0.0, tall - t, wide, tall], "d": [0.0, 0.0, wide, t], "g": [0.0, (tall - t) * 0.5, wide, (tall + t) * 0.5],
			"f": [0.0, tall * 0.5, t, tall], "e": [0.0, 0.0, t, tall * 0.5], "b": [wide - t, tall * 0.5, wide, tall], "c": [wide - t, 0.0, wide, tall * 0.5]}
		for s in segs:
			var r: Array = bars[s]
			var bar := MeshInstance3D.new()
			bar.mesh = Look._unit("box")
			bar.material_override = m
			bar.scale = Vector3(float(r[2]) - float(r[0]), float(r[3]) - float(r[1]), 0.02)
			bar.position = Vector3(x + (float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5, 0.012)
			bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			p.add_child(bar)
	set_number_lit(p, not faded)
	return p


## Lights a painted number (the month's mark) or fades it again. `on_colour` is the colour of the wall it is on.
static func set_number_lit(number_piece: Node3D, lit: bool, wall := Color("d5d9e4")) -> void:
	var m: ShaderMaterial = number_piece.get_meta("paint")
	m.set_meta("day", Look.MARIGOLD if lit else wall.lerp(Look.MARIGOLD, 0.45))
	m.set_shader_parameter("base", m.get_meta("day"))
	m.set_shader_parameter("glow", 1.0 if lit else 0.0)
	m.set_meta("glow", 1.0 if lit else 0.0)


# ---------- two whole corners of the town, as pieces ----------

## The quay: stone along the water, the sea before it, and wet sand at its east end. `length` tiles along x and
## `depth` tiles of ground; the last `sand` tiles are beach. The sea is the only thing here that kills a cat.
static func quay(length: int, depth: int, sand := 3) -> Node3D:
	var p := Piece.make("Quay")
	var s := Structure.new(length, depth)
	for z in depth:
		for x in length:
			var i := s.idx(x, z)
			var beach := x >= length - sand
			var edge_row := z == depth - 1 and not beach
			s.top[i] = 0.0
			s.ground[i] = 0.0
			s.face[i] = 1
			s.edge[i] = 1
			s.walls[i] = 1
			s.lot[i] = 3 if beach else (2 if edge_row else 1)
			s.top_col[i] = Color("e6d2a4") if beach else (Look.STONE if edge_row else Look.SAND)
			s.top_pat[i] = 4 if beach and z == depth - 1 else 0
			s.base_col[i] = Color("cbb98f") if beach else Look.STONE
			s.base_pat[i] = 0 if beach else 1
	p.add_child(s.build()["node"])
	var k := kerb(length - sand - 2, 1)
	k.position = Vector3(1, 0, depth - 1)
	p.add_child(k)
	Look.sea(p, -6.0, length + 6.0, depth - 0.2, depth + 8.0, -0.6)
	Piece.block(p, 0, length, -2, 0, 0, depth)
	return p


## Home: the laundromat. Its roof is where every day starts; before it is the porch with the washing machines,
## the hollow worn in the floor where the old cat lies, and the fish tin on the porch's edge.
static func laundromat(w: int, d: int, h: int, seed_value := 1) -> Node3D:
	var p := Piece.make("Laundromat")
	var rng := rng_of(seed_value)
	var st := style(rng)
	st["kind"] = "laundry"
	st["wall"] = Look.PAPER
	st["trim"] = Look.TEAL
	st["band"] = WATER
	st["band_h"] = 0.7
	var porch := 3
	var s := Structure.new(w, d + porch)
	s.base = 0.0
	for z in d + porch:
		for x in w:
			var i := s.idx(x, z)
			var front := z == d + porch - 1
			s.ground[i] = 0.0
			s.face[i] = 1
			s.edge[i] = 2
			s.walls[i] = 1
			if z < d:
				s.top[i] = float(h)
				s.lot[i] = 1
				s.top_col[i] = st["roof"]
				s.wall_col[i] = st["wall"]
				s.band_col[i] = st["band"]
				s.band_h[i] = st["band_h"]
			elif front and x < 2:                       # the machines stand here
				s.top[i] = 0.0
				s.lot[i] = 3
				s.top_col[i] = Look.SAND
				s.edge[i] = 1
			elif front and x == 3:                      # the hollow: a gap in the porch front, at ground level
				s.top[i] = 0.0
				s.lot[i] = 4
				s.top_col[i] = Color("cfe9df")
				s.edge[i] = 1
			else:
				s.top[i] = 2.0
				s.lot[i] = 2
				s.top_col[i] = Look.STONE
				s.wall_col[i] = Look.BANK
	var made := s.build()
	p.add_child(made["node"])
	for r: Dictionary in made["runs"]:
		if int(r["lot"]) == 1 and int(r["dir"]) != 0:
			front(p, r, st, rng, {"foot": 0.0})
	var m := machine("dryer", 2, 1, 2.0)
	m.position = Vector3(0, 0, d + porch - 1)
	p.add_child(m)
	var hole := hollow()
	hole.position = Vector3(3, 0, d + porch - 1)
	p.add_child(hole)
	var t := tin()
	t.position = Vector3(5, 2, d + porch - 1)
	p.add_child(t)
	Piece.block(p, 0, w, 0, h, 0, d)
	Piece.block(p, 0, w, 0, 2, d, d + porch)
	return p
