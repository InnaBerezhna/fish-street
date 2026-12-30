extends RefCounted
## Solid ground for a loaded town, made from the same boxes the grey view and the checks read.
## See README.md in this folder.

const Loader := preload("res://levels/loader.gd")
const TownScript := preload("res://levels/town.gd")

const L_TOWN := 1          # layer 1
const L_SEA := 1 << 4      # layer 5
const M_WET := 0b1110      # the sea senses cats (2), dogs (3) and loose things (4)
const GATE_UP := 4.0       # nav.gd: a shut gate is a grille 4 tiles high
const KERB_H := 0.3
const KERB_W := 0.12
const WIRE_W := 0.5        # drawn 0.12 wide, which a capsule slides off
const LEAD := 0.4          # a stair ramp starts this far before the first step: a capsule then rests within 0.05 of the data on every
                           # tile, and can step sideways off a flight onto its landing
const UP: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0)]   # stair_dir 1..4


## Adds a node "Collide" under parent. Returns {root, ground, cliff, edge, sea, gates, bodies, shapes, ms}.
static func build(town: TownScript, parent: Node3D) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var root := Node3D.new()
	root.name = "Collide"
	var ground := _body(StaticBody3D.new(), "Ground", root)
	var cliff := _body(StaticBody3D.new(), "Cliff", root)
	var edge := _body(StaticBody3D.new(), "Edge", root)
	var sea := Area3D.new()
	sea.name = "Sea"
	sea.collision_layer = L_SEA
	sea.collision_mask = M_WET
	root.add_child(sea)
	var gates: Array = []
	var top_y := 0.0
	for b: Dictionary in Loader.boxes(town):
		var a := Vector3(b.x0, b.y0, b.z0)
		var z := Vector3(b.x1, b.y1, b.z1)
		top_y = maxf(top_y, z.y)
		match b.what:
			"stairs":
				continue                       # ramps, below
			"sea":
				a.y = -3.0                     # deep, so a fast fall cannot skip it
				_box(sea, a, z)
				continue
			"cliff", "arch":
				_box(cliff, a, z)
				continue
			"gate":
				if town.stair_dir[town.idx(int(b.x0), int(b.z0))] > 0:
					continue                   # the floor of a gate on stairs is part of the ramp
			"leaf":
				var g := AnimatableBody3D.new()
				_body(g, "Gate_%d_%d" % [int(b.x0), int(b.z0)], root)
				g.position = Vector3((a.x + z.x) / 2.0, b.y0, (a.z + z.z) / 2.0)   # its origin is the floor of the gateway
				var half := Vector3((z.x - a.x) / 2.0, 0, (z.z - a.z) / 2.0)
				_box(g, Vector3(-half.x, -1.0, -half.z), Vector3(half.x, GATE_UP, half.z))
				g.set_meta("weight", int(b.weight))
				gates.append(g)
				continue
		if b.thin:
			a.y = z.y - 0.2
			if b.what in ["wire", "rail"]:
				var grow := Vector3(maxf(WIRE_W - (z.x - a.x), 0.0), 0, maxf(WIRE_W - (z.z - a.z), 0.0)) / 2.0
				a -= grow
				z += grow
		_box(ground, a, z)
	for f: Dictionary in flights(town):
		_ramp(ground, f)
	_kerbs(town, ground)
	var hi := top_y + 12.0
	_box(edge, Vector3(-1, -3, -1), Vector3(0, hi, town.d + 1))
	_box(edge, Vector3(town.w, -3, -1), Vector3(town.w + 1, hi, town.d + 1))
	_box(edge, Vector3(0, -3, -1), Vector3(town.w, hi, 0))
	_box(edge, Vector3(0, -3, town.d), Vector3(town.w, hi, town.d + 1))
	parent.add_child(root)
	var shapes := 0
	var bodies := 0
	for c in root.get_children():
		bodies += 1
		shapes += c.get_child_count()
	return {"root": root, "ground": ground, "cliff": cliff, "edge": edge, "sea": sea, "gates": gates,
		"bodies": bodies, "shapes": shapes, "ms": (Time.get_ticks_usec() - t0) / 1000.0}


## The walkable height at a point: the highest floor there that is not above `below`.
## Pass the walker's own height + 0.5 as `below` to stay under cloth and roofs. NAN over sea, rock or nothing.
static func height_at(town: TownScript, x: float, z: float, below := INF) -> float:
	var tx := floori(x)
	var tz := floori(z)
	if not town.inside(tx, tz):
		return NAN
	var i := town.idx(tx, tz)
	var best := NAN
	var found: Array[float] = []
	if town.standable(i):
		var y := float(town.top[i])
		if _is_stair(town, i):
			var dir := town.stair_dir[i]
			var u := _along(dir, x - tx, z - tz)
			y = float(town.ground[i]) - 1.0 + u + LEAD
			if _next(town, tx, tz, 1) < 0:
				y = minf(y, town.ground[i])
		elif town.cell[i] != TownScript.BLOCK:
			for dir in range(1, 5):             # the foot of a ramp reaching into this flat tile
				var n := Vector2i(tx, tz) + UP[dir - 1]
				if not town.inside(n.x, n.y):
					continue
				var j := town.idx(n.x, n.y)
				if not _is_stair(town, j) or town.stair_dir[j] != dir or town.ground[j] - 1 != town.ground[i]:
					continue
				var s := _along(dir, x - tx, z - tz) - 1.0       # 0 at the shared edge, below 0 away from it
				y = maxf(y, town.ground[i] + s + LEAD)
		found.append(y)
	for s: Dictionary in town.thin.get(i, []):
		found.append(float(s.y))
	for y: float in found:
		if y <= below and (is_nan(best) or y > best):
			best = y
	return best


## Stair flights read from the grid: {dir, x, z (the lowest tile), low, len, wide}.
static func flights(town: TownScript) -> Array:
	var groups := {}
	for i in town.w * town.d:
		if not _is_stair(town, i):
			continue
		var x := i % town.w
		var z := i / town.w
		if _next(town, x, z, -1) >= 0:
			continue
		var dir := town.stair_dir[i]
		var n := 1
		var c := Vector2i(x, z)
		while _next(town, c.x, c.y, 1) >= 0:
			c += UP[dir - 1]
			n += 1
		var along := z if dir <= 2 else x
		var key := [dir, town.ground[i] - 1, n, along]
		if not groups.has(key):
			groups[key] = []
		groups[key].append(x if dir <= 2 else z)
	var out: Array = []
	for key: Array in groups:
		var across: Array = groups[key]
		across.sort()
		var k := 0
		while k < across.size():
			var wide := 1
			while k + wide < across.size() and across[k + wide] == across[k] + wide:
				wide += 1
			var dir: int = key[0]
			out.append({"dir": dir, "x": across[k] if dir <= 2 else key[3], "z": key[3] if dir <= 2 else across[k],
				"low": key[1], "len": key[2], "wide": wide})
			k += wide
	return out


static func _is_stair(town: TownScript, i: int) -> bool:
	return town.stair_dir[i] > 0 and (town.cell[i] == TownScript.STAIRS or town.cell[i] == TownScript.GATE)


## The next tile of the same flight, up (step 1) or down (step -1), or -1.
static func _next(town: TownScript, x: int, z: int, step: int) -> int:
	var i := town.idx(x, z)
	var n := Vector2i(x, z) + UP[town.stair_dir[i] - 1] * step
	if not town.inside(n.x, n.y):
		return -1
	var j := town.idx(n.x, n.y)
	if _is_stair(town, j) and town.stair_dir[j] == town.stair_dir[i] and town.ground[j] == town.ground[i] + step:
		return j
	return -1


static func _along(dir: int, fx: float, fz: float) -> float:   # 0 at a tile's low edge, 1 at its high edge
	return [1.0 - fz, fz, fx, 1.0 - fx][dir - 1]


static func _ramp(body: CollisionObject3D, f: Dictionary) -> void:
	var dir: int = f.dir
	var up := Vector3(UP[dir - 1].x, 0, UP[dir - 1].y)
	var side := Vector3(1, 0, 0) if dir <= 2 else Vector3(0, 0, 1)
	var foot := Vector3(f.x, 0, f.z)
	if dir == 1:
		foot.z += 1.0
	elif dir == 4:
		foot.x += 1.0
	var low := float(f.low)
	var n := float(f.len)
	var points := PackedVector3Array()
	for p: Vector2 in [Vector2(-LEAD, low), Vector2(n - LEAD, low + n), Vector2(n, low + n), Vector2(n, -2), Vector2(-LEAD, -2)]:
		for across: float in [0.0, float(f.wide)]:
			points.append(foot + up * p.x + side * across + Vector3(0, p.y, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)


## A low lip on the sea side of each kerb tile: it stops a walk and a jump clears it.
static func _kerbs(town: TownScript, body: CollisionObject3D) -> void:
	for th: Dictionary in town.things_of(["kerb"]):
		for side: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
			var run := Rect2i()
			for z in range(th.z, th.z + th.d):
				for x in range(th.x, th.x + th.w):
					var n := Vector2i(x, z) + side
					if town.inside(n.x, n.y) and town.cell[town.idx(n.x, n.y)] == TownScript.SEA:
						run = Rect2i(x, z, 1, 1) if not run.has_area() else run.merge(Rect2i(x, z, 1, 1))
			if not run.has_area():
				continue
			# shortcut: one lip per side of a kerb row, so a row with a hole in its sea side is bridged; no map has one
			var y := float(town.top[town.idx(run.position.x, run.position.y)])
			var a := Vector3(run.position.x, y, run.position.y)
			var z1 := Vector3(run.end.x, y + KERB_H, run.end.y)
			if side.y == 1:
				a.z = z1.z - KERB_W
			elif side.y == -1:
				z1.z = a.z + KERB_W
			elif side.x == 1:
				a.x = z1.x - KERB_W
			else:
				z1.x = a.x + KERB_W
			_box(body, a, z1)


static func _body(b: PhysicsBody3D, name: String, root: Node3D) -> PhysicsBody3D:
	b.name = name
	b.collision_layer = L_TOWN
	b.collision_mask = 0
	root.add_child(b)
	return b


static func _box(body: CollisionObject3D, a: Vector3, b: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = b - a
	cs.shape = shape
	cs.position = (a + b) / 2.0
	body.add_child(cs)
