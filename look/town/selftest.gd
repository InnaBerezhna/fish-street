extends SceneTree
## The town kit's self-test. It runs without a window and quits with 1 if anything fails.
##   Godot --headless --path . -s res://look/town/selftest.gd
##   ... -- --place harbour_square,laundry      which places to dress (default all four with maps)
##   ... -- --sabotage                          lifts every awning by 5 centimetres: the test must then fail
## It checks:
##   1. every piece of the kit builds and draws something;
##   2. no piece and no dressed place holds a collision shape (the level data owns collision);
##   3. in each dressed place, every top the level data says can be stood on has a drawn, level, upward
##      surface within 0.01 of that height at the middle of every tile of it, for three seeds;
##   4. the same check does fail when an awning is moved, so a pass means something.
## Script errors do not change Godot's exit code, so scan the log for `SCRIPT ERROR` and `ERROR:`.

const Look := preload("res://look/look.gd")
const Kit := preload("res://look/town/kit.gd")
const Dress := preload("res://look/town/dress.gd")
const Structure := preload("res://look/town/structure.gd")
const TownScript := preload("res://levels/town.gd")
const Loader := preload("res://levels/loader.gd")

const NOT_STOOD_ON := ["sea", "cliff", "under", "leaf"]
const TOLERANCE := 0.01

var failures := 0
var _faces := {}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var places := PackedStringArray(["harbour_square", "laundry", "fish_market", "road_end"])
	var i := args.find("--place")
	if i >= 0 and i + 1 < args.size():
		places = args[i + 1].split(",")
	_pieces()
	for id in places:
		for seed_value: int in ([1, 2, 3] if id == places[0] else [1]):
			var made := Dress.place(id, seed_value)
			get_root().add_child(made["node"])
			if args.has("--sabotage"):
				_lift_awnings(made["node"])
			_check("%s seed %d: no collision shapes" % [id, seed_value], _collisions(made["node"]) == 0, "")
			var miss := _missing_tops(made["town"], made["node"])
			_check("%s seed %d: every standable top is drawn (%d tops, %d points)" % [id, seed_value, miss["boxes"], miss["points"]],
				(miss["missing"] as Array).is_empty(), "\n    ".join((miss["missing"] as Array).slice(0, 8)))
			if id == places[0] and seed_value == 1 and not args.has("--sabotage"):
				_lift_awnings(made["node"])                 # the check must be able to fail
				var broken := _missing_tops(made["town"], made["node"])
				_check("the top check fails when the awnings are lifted 5 cm (%d misses)" % (broken["missing"] as Array).size(), not (broken["missing"] as Array).is_empty(), "")
			made["node"].free()
	Look.clear()
	print("TOWN SELFTEST: %s (%d failed)" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)


func _check(what: String, ok: bool, detail: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failures += 1
		if detail != "":
			print("    " + detail)


# ---------- 1 and 2: the pieces ----------

func _pieces() -> void:
	var made := {
		"house": Kit.house(5, 4, 6, 3), "roof": Kit.roof(3, 2), "awning": Kit.awning(3, 1.5, 2, 1), "balcony": Kit.balcony(2, 1, 2),
		"lean_to": Kit.lean_to(3, 1, 2), "stairs": Kit.stairs(3, 2, 1), "low_wall": Kit.low_wall(4), "lamp": Kit.lamp(2.0), "post": Kit.post(4.0),
		"wire": Kit.wire(5, 1), "rail": Kit.rail(4, 1), "pipe": Kit.rail(4, 1, true), "gutter": Kit.gutter(4), "downpipe": Kit.downpipe(6),
		"gate 2": Kit.gate(3, 2), "gate 5": Kit.gate(3, 5), "gate 8": Kit.gate(3, 8), "shutter": Kit.shutter(2, 7), "arcade": Kit.arcade(14, 2, 4),
		"quay": Kit.quay(8, 3), "washing": Kit.washing(5, 1, 2), "plank": Kit.plank(3, 1), "branch": Kit.branch(2, 1), "hull": Kit.hull(3, 1, 2),
		"crates": Kit.crates(2, 1, 2), "barrels": Kit.barrels(1, 1, 2), "bollard": Kit.bollard(2), "fountain": Kit.fountain(4, 4, 2), "tree": Kit.tree(2, 2, 4),
		"boat": Kit.boat(2, 4, 2), "mast": Kit.mast(4), "cart": Kit.cart(2, 2, 2), "washing machines": Kit.machine("dryer", 2, 1, 2), "vending": Kit.machine("vending", 1, 1, 2),
		"fan": Kit.machine("fan", 1, 1, 1), "fishbox": Kit.smelly("fishbox", 2, 4, 2), "bin": Kit.smelly("bin", 1, 1, 1), "laundromat": Kit.laundromat(7, 7, 6, 1),
		"weeds": Kit.hide(2, 1, "weeds"), "lobster pots": Kit.hide(3, 1, "lobster pots"), "boxes": Kit.hide(3, 1, "under the awning"),
		"pot": Kit.loose("a pot"), "jar": Kit.loose("a jar"), "can": Kit.loose("a can"), "float": Kit.loose("a float"), "tile": Kit.loose("a tile"),
		"cracked tiles": Kit.cracked(1, 4), "puddle": Kit.puddle(11, 1), "kerb": Kit.kerb(9, 1), "fish tin": Kit.tin(), "hollow": Kit.hollow(),
		"number 9": Kit.number(9), "number 20": Kit.number(20), "number 7": Kit.number(7, false),
	}
	var bad := PackedStringArray()
	var shapes := 0
	for name: String in made:
		var p: Node3D = made[name]
		if p == null or _count_meshes(p) == 0:
			bad.append(name)
			continue
		get_root().add_child(p)
		shapes += _collisions(p)
		p.free()
	_check("all %d pieces build and draw something" % made.size(), bad.is_empty(), "did not build: " + ", ".join(bad))
	_check("no piece holds a collision shape", shapes == 0, "%d collision nodes" % shapes)
	for name: String in ["crate", "barrel", "lamp", "post", "bollard", "fountain", "tree", "boat", "mast", "cart", "dryer", "vending", "winch", "bell", "fan", "bin", "fishbox"]:
		var p := Kit.piece(name, 1, 1, 2.0)                # every block type the level data may ask for
		if p == null or _count_meshes(p) == 0:
			bad.append(name)
		if p != null:
			p.free()
	_check("every block type of the level data that is a piece builds", bad.is_empty(), ", ".join(bad))


func _count_meshes(n: Node) -> int:
	var c := 1 if n is MeshInstance3D and (n as MeshInstance3D).mesh != null else 0
	for ch in n.get_children():
		c += _count_meshes(ch)
	return c


func _collisions(n: Node) -> int:
	var c := 1 if n is CollisionObject3D or n is CollisionShape3D or n is CollisionPolygon3D or (n is CSGShape3D and (n as CSGShape3D).use_collision) else 0
	for ch in n.get_children():
		c += _collisions(ch)
	return c


func _lift_awnings(n: Node) -> void:
	if n is Node3D and n.has_node("Fall"):              # an awning, whatever name the tree gave it
		(n as Node3D).position.y += 0.05
	for ch in n.get_children():
		_lift_awnings(ch)


# ---------- 3: every standable top is drawn ----------

# Every level, upward triangle that is drawn below `root`, by the tiles it lies over: Vector2i -> Array of [a, b, c].
# Transforms are multiplied by hand: inside _init the nodes are not in the tree yet, so global_transform is not there.
func _drawn_tops(root: Node, into: Dictionary, above := Transform3D.IDENTITY) -> void:
	var xf := above
	if root is Node3D:
		if not (root as Node3D).visible:
			return
		xf = above * (root as Node3D).transform
	if root.get_script() == Kit.Stack:                  # a sprite stack's mesh is only its box: its top is the thing's
		var made: AABB = Kit.Stack.bake(root.kind)["body"]
		var q: Array = [Vector3(made.position.x, made.end.y, made.position.z), Vector3(made.end.x, made.end.y, made.position.z),
			Vector3(made.end.x, made.end.y, made.end.z), Vector3(made.position.x, made.end.y, made.end.z)]
		for tri: Array in [[0, 1, 2], [0, 2, 3]]:
			var a: Vector3 = xf * (q[tri[0]] as Vector3)
			var b: Vector3 = xf * (q[tri[1]] as Vector3)
			var c: Vector3 = xf * (q[tri[2]] as Vector3)
			for z in range(int(floor(minf(a.z, minf(b.z, c.z)))), int(ceil(maxf(a.z, maxf(b.z, c.z))))):
				for x in range(int(floor(minf(a.x, minf(b.x, c.x)))), int(ceil(maxf(a.x, maxf(b.x, c.x))))):
					var key := Vector2i(x, z)
					if not into.has(key):
						into[key] = []
					(into[key] as Array).append([a, b, c])
		return
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		var mesh := mi.mesh
		var skip := mesh == null or mesh is SphereMesh or mesh is CapsuleMesh or mesh is PrismMesh or mesh is QuadMesh
		if mesh is CylinderMesh and (mesh as CylinderMesh).top_radius <= 0.0:
			skip = true
		if not skip:
			if not _faces.has(mesh):
				_faces[mesh] = mesh.get_faces()
			var f: PackedVector3Array = _faces[mesh]
			var sag := 0.0                                  # cloth hangs below where its mesh lies: count the lowest it rests
			var m := mi.material_override as ShaderMaterial
			if m != null and m.get_shader_parameter("sag") != null:
				sag = float(m.get_shader_parameter("sag"))
			for t in f.size() / 3:
				var a := xf * f[t * 3]
				var b := xf * f[t * 3 + 1]
				var c := xf * f[t * 3 + 2]
				var n := (c - a).cross(b - a)
				if n.length_squared() < 1e-12 or n.y / n.length() < 0.95:
					continue
				a.y -= sag
				b.y -= sag
				c.y -= sag
				var x0 := int(floor(minf(a.x, minf(b.x, c.x)) + 0.001))
				var x1 := int(floor(maxf(a.x, maxf(b.x, c.x)) - 0.001))
				var z0 := int(floor(minf(a.z, minf(b.z, c.z)) + 0.001))
				var z1 := int(floor(maxf(a.z, maxf(b.z, c.z)) - 0.001))
				if (x1 - x0 + 1) * (z1 - z0 + 1) > 4096:
					continue
				for z in range(z0, z1 + 1):
					for x in range(x0, x1 + 1):
						var key := Vector2i(x, z)
						if not into.has(key):
							into[key] = []
						(into[key] as Array).append([a, b, c])
	for ch in root.get_children():
		_drawn_tops(ch, into, xf)


static func _inside(p: Vector2, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var d1 := (p.x - b.x) * (a.z - b.z) - (a.x - b.x) * (p.y - b.z)
	var d2 := (p.x - c.x) * (b.z - c.z) - (b.x - c.x) * (p.y - c.z)
	var d3 := (p.x - a.x) * (c.z - a.z) - (c.x - a.x) * (p.y - a.z)
	var neg := d1 < -1e-5 or d2 < -1e-5 or d3 < -1e-5
	var pos := d1 > 1e-5 or d2 > 1e-5 or d3 > 1e-5
	return not (neg and pos)


# The height of triangle (a, b, c) at point p of the ground plan.
static func _height(p: Vector2, a: Vector3, b: Vector3, c: Vector3) -> float:
	var n := (b - a).cross(c - a)
	if absf(n.y) < 1e-9:
		return a.y
	return a.y - (n.x * (p.x - a.x) + n.z * (p.y - a.z)) / n.y


func _missing_tops(town: TownScript, root: Node) -> Dictionary:
	var drawn := {}
	_drawn_tops(root, drawn)
	var missing: Array = []
	var points := 0
	var boxes := 0
	for b: Dictionary in Dress._boxes(town):
		if b["what"] in NOT_STOOD_ON:
			continue
		boxes += 1
		var xs := _middles(float(b["x0"]), float(b["x1"]))
		var zs := _middles(float(b["z0"]), float(b["z1"]))
		var want := float(b["y1"])
		for pz: float in zs:
			for px: float in xs:
				points += 1
				var best := INF
				for tri: Array in drawn.get(Vector2i(int(floor(px)), int(floor(pz))), []):
					if _inside(Vector2(px, pz), tri[0], tri[1], tri[2]):
						var y := _height(Vector2(px, pz), tri[0], tri[1], tri[2])
						if absf(y - want) < absf(best - want):
							best = y
				if absf(best - want) > TOLERANCE:
					missing.append("%s at (%.2f, %.2f): the level says %.2f, the nearest drawn top is %s" % [b["what"], px, pz, want, "none" if best == INF else "%.3f" % best])
	return {"missing": missing, "points": points, "boxes": boxes}


# The middle of every whole tile between a and b, or the middle of the span when it is narrower than a tile.
static func _middles(a: float, b: float) -> Array:
	if b - a < 0.999:
		return [(a + b) * 0.5]
	var out: Array = []
	var x := floorf(a + 0.001)
	while x + 0.5 < b:
		if x + 0.5 > a:
			out.append(x + 0.5)
		x += 1.0
	return out
