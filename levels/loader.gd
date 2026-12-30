extends RefCounted
## Builds any map as grey boxes with labels. It reads a town (levels/town.gd) and returns one
## Node3D. Ground a dog can walk on is sand coloured, steps are drawn as steps, and every top
## only a cat reaches is a shade of blue grey that gets darker with height.
##
##   var town := preload("res://levels/town.gd").new()
##   town.load_places()                       # or load_places(["laundry"])
##   add_child(preload("res://levels/loader.gd").build(town, {"labels": "things", "collide": true}))
##
## Options: labels "none", "things" or "all" (all also writes each top's number);
## collide true adds a StaticBody3D with one box shape for every box.
## boxes(town) returns the same boxes as plain data for a game with its own collision.

const TownScript := preload("res://levels/town.gd")

const C_LANE := Color(0.87, 0.82, 0.70)
const C_STEP := Color(0.78, 0.71, 0.58)
const C_YARD := Color(0.70, 0.80, 0.62)
const C_OPENING := Color(0.25, 0.70, 0.62)
const C_UNDER := Color(0.62, 0.58, 0.54)
const C_CLIFF := Color(0.30, 0.28, 0.30)
const C_SEA := Color(0.33, 0.62, 0.78)
const C_TOP := {2: Color(0.84, 0.85, 0.90), 4: Color(0.72, 0.74, 0.82), 6: Color(0.60, 0.63, 0.74), 8: Color(0.48, 0.50, 0.64)}
const C_KIND := {"cloth": Color(1.0, 0.80, 0.25), "narrow": Color(0.25, 0.22, 0.25), "machine": Color(0.90, 0.55, 0.25),
	"smell": Color(0.55, 0.72, 0.40), "wet": Color(0.55, 0.80, 0.92), "hollow": Color(0.45, 0.36, 0.30), "loose": Color(0.85, 0.40, 0.30),
	"hazard": Color(0.55, 0.30, 0.65), "pickup": Color(0.20, 0.75, 0.85), "view": Color(1.0, 0.92, 0.2), "dog": Color(0.80, 0.25, 0.20),
	"goal": Color(0.20, 0.80, 0.30), "bond": Color(0.95, 0.60, 0.75), "guard": Color(0.55, 0.52, 0.48), "reward": Color(1.0, 0.85, 0.0),
	"lesson": Color(1.0, 1.0, 1.0), "surface": Color(0.80, 0.70, 0.55), "build": Color(0.65, 0.35, 0.85)}
const C_GATE := Color(0.35, 0.25, 0.20)


## Every box of the map as plain data: {x0, x1, z0, z1, y0, y1, what, walk, kind, thin}.
## what is "lane", "stairs", "yard", "opening", "under", "cliff", "sea" or a block or thing type.
static func boxes(town: TownScript) -> Array:
	var out: Array = []
	var w := town.w
	var n := w * town.d
	var done := PackedByteArray()
	done.resize(n)
	for pass_n in 2:                                   # 0: the ground under everything, 1: the blocks on it
		done.fill(0)
		for i in n:
			if done[i] == 1:
				continue
			var key := _key(town, i, pass_n)
			if key == "":
				continue
			var x0 := i % w
			var z0 := i / w
			var x1 := x0
			while x1 + 1 < w and done[z0 * w + x1 + 1] == 0 and _key(town, z0 * w + x1 + 1, pass_n) == key:
				x1 += 1
			var z1 := z0
			var grow := true
			while grow and z1 + 1 < town.d:
				for x in range(x0, x1 + 1):
					if done[(z1 + 1) * w + x] == 1 or _key(town, (z1 + 1) * w + x, pass_n) != key:
						grow = false
						break
				if grow:
					z1 += 1
			for z in range(z0, z1 + 1):
				for x in range(x0, x1 + 1):
					done[z * w + x] = 1
			var c := town.cell[i]
			var b := {"x0": x0, "x1": x1 + 1, "z0": z0, "z1": z1 + 1, "walk": false, "kind": "", "thin": false}
			if pass_n == 0:
				b.y0 = -2.0
				b.y1 = float(town.ground[i])
				match c:
					TownScript.SEA:
						b.what = "sea"
						b.y1 = -0.6
					TownScript.CLIFF: b.what = "cliff"
					TownScript.LANE:
						b.what = "lane"
						b.walk = true
					TownScript.YARD: b.what = "yard"
					TownScript.GATE:
						b.what = "gate"
						b.weight = town.btype[i]
					TownScript.OPENING:
						b.what = "opening"
						b.kind = "opening"
					_: b.what = "under"
			else:
				b.y0 = float(town.ground[i])
				b.y1 = float(town.top[i])
				b.what = town.block_name(i)
				b.kind = TownScript.BLOCKS[b.what][0]
			out.append(b)
	for b: Dictionary in out.duplicate():              # each gate gets a grille 2.2 tiles high across it
		if b.what == "gate":
			var leaf: Dictionary = b.duplicate()
			leaf.what = "leaf"
			leaf.y0 = b.y1
			leaf.y1 = float(b.y1) + 2.2
			if float(b.x1) - float(b.x0) >= float(b.z1) - float(b.z0):
				leaf.z0 = (float(b.z0) + float(b.z1)) / 2.0 - 0.1
				leaf.z1 = float(leaf.z0) + 0.2
			else:
				leaf.x0 = (float(b.x0) + float(b.x1)) / 2.0 - 0.1
				leaf.x1 = float(leaf.x0) + 0.2
			out.append(leaf)
			var high := int(town.arch.get(town.idx(int(b.x0), int(b.z0)), 0))
			if high > 0:                               # and an arch has solid stone from the top of its leaf up
				var stone: Dictionary = b.duplicate()
				stone.what = "arch"
				stone.weight = leaf.weight
				stone.y0 = float(b.y1) + 4.0
				stone.y1 = float(b.y1) + high
				out.append(stone)
	for i in n:                                        # stairs: three steps to a tile
		if town.cell[i] != TownScript.STAIRS:
			continue
		var x := i % w
		var z := i / w
		for s in 3:
			var b := {"x0": float(x), "x1": x + 1.0, "z0": float(z), "z1": z + 1.0, "y0": -2.0, "y1": town.ground[i] - 1.0 + (s + 1) / 3.0,
				"what": "stairs", "walk": true, "kind": "", "thin": false}
			var lo := s / 3.0
			var hi := (s + 1) / 3.0
			match town.stair_dir[i]:
				1:
					b.z0 = z + 1.0 - hi
					b.z1 = z + 1.0 - lo
				2:
					b.z0 = z + lo
					b.z1 = z + hi
				3:
					b.x0 = x + lo
					b.x1 = x + hi
				4:
					b.x0 = x + 1.0 - hi
					b.x1 = x + 1.0 - lo
			out.append(b)
	for th: Dictionary in town.things:                 # thin tops: cloth, planks, wires
		if th.type in TownScript.THIN:
			var narrow: bool = th.type in ["wire", "rail"]
			var b := {"x0": float(th.x), "x1": float(th.x + th.w), "z0": float(th.z), "z1": float(th.z + th.d), "y0": th.y - (0.06 if narrow else 0.18), "y1": float(th.y),
				"what": th.type, "walk": false, "kind": th.kind, "thin": true}
			if narrow:                                 # drawn as a line through the middle of its tiles
				if th.w >= th.d:
					b.z0 += 0.44
					b.z1 -= 0.44
				else:
					b.x0 += 0.44
					b.x1 -= 0.44
			out.append(b)
	return out


static func _key(town: TownScript, i: int, pass_n: int) -> String:
	var c := town.cell[i]
	if pass_n == 0:
		if c == TownScript.VOID or c == TownScript.STAIRS:
			return ""
		if c == TownScript.SEA:
			return "sea"
		if c == TownScript.GATE:
			return "g:%d:%d" % [town.btype[i], town.ground[i]]
		return "%d:%d" % [mini(c, TownScript.BLOCK) if c != TownScript.CLIFF else c, town.ground[i]]
	if c != TownScript.BLOCK:
		return ""
	return "%d:%d:%d" % [town.btype[i], town.ground[i], town.top[i]]


static func color_of(b: Dictionary) -> Color:
	match b.what:
		"sea": return C_SEA
		"cliff", "arch": return C_CLIFF
		"lane", "gate": return C_LANE
		"leaf": return C_GATE
		"stairs": return C_STEP
		"yard": return C_YARD
		"opening": return C_OPENING
		"under": return C_UNDER
	if b.kind != "surface" and C_KIND.has(b.kind):
		return C_KIND[b.kind]
	if b.thin:
		return C_KIND["surface"]
	var k := int(round(float(b.y1) - float(b.y0)))
	return C_TOP.get(k, C_TOP[8].darkened(0.25) if k > 8 else Color(0.9, 0.3, 0.9))


static func build(town: TownScript, opts := {}) -> Node3D:
	var root := Node3D.new()
	root.name = "Level"
	var labels: String = opts.get("labels", "things")
	var mats := {}
	var body: StaticBody3D = null
	if opts.get("collide", false):
		body = StaticBody3D.new()
		body.name = "Solid"
		root.add_child(body)
	for b: Dictionary in boxes(town):
		var size := Vector3(float(b.x1) - float(b.x0), float(b.y1) - float(b.y0), float(b.z1) - float(b.z0))
		var pos := Vector3((float(b.x0) + float(b.x1)) / 2.0, (float(b.y0) + float(b.y1)) / 2.0, (float(b.z0) + float(b.z1)) / 2.0)
		var mi := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = size
		mi.mesh = mesh
		mi.position = pos
		if b.what == "railing":                    # seen as its top rail only; the solid part keeps its full height
			mesh.size.y = 0.2
			mi.position.y = float(b.y1) - 0.1
		elif b.what == "post":                     # a thin pole with a cap to stand on
			mesh.size = Vector3(0.6, 0.15, 0.6)
			mi.position.y = float(b.y1) - 0.075
			var pole := MeshInstance3D.new()
			var leg := BoxMesh.new()
			leg.size = Vector3(0.16, size.y, 0.16)
			pole.mesh = leg
			pole.position.y = -size.y / 2.0
			mi.add_child(pole)
		var col := color_of(b)
		if not mats.has(col):
			var m := StandardMaterial3D.new()
			m.albedo_color = col
			m.roughness = 1.0
			mats[col] = m
		mi.material_override = mats[col]
		if b.what == "sea":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		if b.what == "leaf" and labels != "none":
			_label(root, str(b.weight), Vector3(pos.x, float(b.y1) + 0.5, pos.z), C_GATE, 44)
		if body != null and b.what != "sea":
			var cs := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = size
			cs.shape = shape
			cs.position = pos
			body.add_child(cs)
		if labels == "all" and not (b.what in ["sea", "cliff", "under", "lane", "stairs", "gate", "leaf", "arch"]) and size.x * size.z >= 2.0:
			var num := int(round(size.y)) if not b.thin and b.what != "yard" and b.what != "opening" else -1
			_label(root, (str(num) if num >= 0 else "") , Vector3(pos.x, float(b.y1) + 0.3, pos.z), Color(0.1, 0.1, 0.2), 40)
	if labels != "none":
		for th: Dictionary in town.things:
			_mark(root, town, th, mats)
	return root


static func _mark(root: Node3D, town: TownScript, th: Dictionary, mats: Dictionary) -> void:
	var t: String = th.type
	if t == "beat" or t == "bowl":
		return
	if t in TownScript.THIN and t != "hull":
		if t in ["awning", "line", "wire", "arcade"]:
			_label(root, t, Vector3(th.x + th.w / 2.0, th.y + 0.5, th.z + th.d / 2.0), C_KIND[th.kind].darkened(0.4), 26)
		return
	var col: Color = C_KIND.get(th.kind, Color.WHITE)
	var y := float(town.top[town.idx(th.x, th.z)])
	var text := ""
	if t in TownScript.ROUNDS:                         # a name, a post and the walk from it
		text = "%s %s" % [th.name, th.kinds]
		var pts: Array = th.round
		for k in pts.size() - 1:
			var a: Vector2i = pts[k]
			var b: Vector2i = pts[k + 1]
			var mid := Vector3((a.x + b.x) / 2.0 + 0.5, town.top[town.idx(a.x, a.y)] + 0.06, (a.y + b.y) / 2.0 + 0.5)
			_box(root, mats, mid, Vector3(absf(b.x - a.x) + 0.3, 0.08, absf(b.y - a.y) + 0.3), col.lightened(0.3))
	elif t in ["hide", "kerb", "tiles", "puddle", "crow"]:   # drawn flat on what they lie on
		_box(root, mats, Vector3(th.x + th.w / 2.0, y + 0.04, th.z + th.d / 2.0), Vector3(th.w, 0.3 if t == "kerb" else 0.08, th.d if t != "kerb" else 0.3), col)
		return
	elif t in ["sleep", "way_out", "leader", "cover", "find", "cat"]:
		text = "%s: %s" % [t, th.tag]
	elif t in ["home", "tin", "corner", "lookout", "milk", "catnip"]:
		text = t
	if t == "hull":
		y = float(th.y)
	else:
		_box(root, mats, Vector3(th.x + 0.5, y + 0.3, th.z + 0.5), Vector3(0.5, 0.6, 0.5), col)
	_label(root, text, Vector3(th.x + th.w / 2.0, y + 1.3, th.z + th.d / 2.0), col.darkened(0.45), 30)


static func _box(root: Node3D, mats: Dictionary, pos: Vector3, size: Vector3, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	if not mats.has(col):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 1.0
		mats[col] = m
	mi.material_override = mats[col]
	root.add_child(mi)


static func _label(root: Node3D, text: String, pos: Vector3, col: Color, size: int) -> void:
	if text == "":
		return
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.font_size = size
	l.pixel_size = 0.012
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.modulate = col
	l.outline_size = 8
	l.outline_modulate = Color(1, 1, 1, 0.9)
	root.add_child(l)
