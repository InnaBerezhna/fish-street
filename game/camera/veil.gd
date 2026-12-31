extends Node
## The see-through house: whatever stands between the camera and a watched body turns pale, then solid again.
##     var veil := Veil.new(); add_child(veil); veil.watch(cam, cat, dressed)     # watch once for each town
## The dressed town draws every house's walls and roof in two shared meshes, so watch() cuts each house out
## into meshes of its own (same material, same arrays) before Look's veil can be put on one house.

const Look := preload("res://look/look.gd")
const Dress := preload("res://look/town/dress.gd")
const TownScript := preload("res://levels/town.gd")
const Ghost := preload("res://look/town/ghost.gd")

const FADE := 0.25                  # [ASSUMPTION] seconds from solid to see-through and back: the note gives none
const POINTS := [0.15, 0.55]        # [ASSUMPTION] the heights on a cat that are looked for
const TALL := 1.5                   # [ASSUMPTION] a piece standing alone (an awning) this tall can hide a cat
const FORMAT := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) \
	| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)        # as look/town/structure.gd packs them

var also: Array = []                # other bodies that must stay seen: the cats of a fight
var pack: Node3D                    # its dogs show as a flat coral shape behind a house (camera rule 4)
var items: Array[Dictionary] = []   # {box: AABB, nodes: Array, amount: float}
var _cam: Camera3D
var _cat: Node3D
var _turn := 0


func watch(cam: Camera3D, cat: Node3D, dressed: Dictionary) -> void:
	for it in items:
		if it.amount > 0.0:
			_show(it, 0.0)
	items = []
	also = []
	_cam = cam
	_cat = cat
	var town: TownScript = dressed.town
	var root: Node3D = dressed.node
	var houses := {}                                    # tile (Vector2i) -> index in items
	_cut_houses(root.get_node("Body"), town, houses)
	for child: Node in root.get_children():
		var piece := child as Node3D
		if piece == null or piece.is_queued_for_deletion() or String(piece.name) in ["Body", "Stairs", "CatDoors"]:
			continue
		var box := _box_of(piece)
		if not box.has_volume():
			continue
		var framed := piece.get_class() == "Node3D" and not piece.has_meta("kind")     # windows and doors on a wall
		var at := box.get_center() - (piece.global_basis.z * 0.3 if framed else Vector3.ZERO)
		var tile := Vector2i(floori(at.x), floori(at.z))
		if houses.has(tile) and box.position.y >= -0.6:
			items[houses[tile]].nodes.append(piece)
		elif piece.has_meta("kind") and box.size.y >= TALL and not dressed.gates.has(piece):     # a gate moves: its box would go stale
			items.append({"box": box, "nodes": [piece], "amount": 0.0})


## A film looks through its own camera at its own cats, until the next watch().
func look_from(cam: Camera3D, bodies: Array) -> void:
	_cam = cam
	also = bodies


func _process(dt: float) -> void:
	if not is_instance_valid(_cam):
		return
	var from := _cam.global_position
	var seen: Array[Vector3] = []
	for body: Variant in [_cat] + also:
		if is_instance_valid(body) and (body as Node3D).is_visible_in_tree():
			for h: float in POINTS:
				seen.append((body as Node3D).global_position + Vector3(0, h, 0))
	for it in items:
		var want := 0.0
		for p in seen:
			if (it.box as AABB).intersects_segment(from, p) != null:
				want = 1.0
				break
		if it.amount != want:
			_show(it, move_toward(it.amount, want, dt / FADE))
	_ghost_dog(from)


# One dog a frame: a ghost is about 195 draw calls, so only a dog hidden now wears one
func _ghost_dog(from: Vector3) -> void:
	if not is_instance_valid(pack) or pack.dogs.is_empty():
		return
	_turn = (_turn + 1) % pack.dogs.size()
	var dog: Node3D = pack.dogs[_turn]
	var at := dog.global_position + Vector3(0, 0.5, 0)
	var hidden: bool = _cam.is_position_in_frustum(at) and items.any(func(it: Dictionary) -> bool: return (it.box as AABB).intersects_segment(from, at) != null)
	if hidden and not dog.look.has_node("Ghost"):
		Ghost.on(dog.look, Look.CORAL)
	elif not hidden and dog.look.has_node("Ghost"):
		dog.look.get_node("Ghost").free()
		for m: MeshInstance3D in dog.look.find_children("*", "MeshInstance3D", true, false):
			m.material_overlay = null


func _show(it: Dictionary, amount: float) -> void:
	it.amount = amount
	for n: Variant in it.nodes:
		if is_instance_valid(n):
			Look.set_all(n, &"veil", amount)


static func _box_of(node: Node) -> AABB:
	var out := AABB()
	for m: Node in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		var mi := m as MeshInstance3D
		var b := mi.global_transform * mi.get_aabb()
		out = b if out == AABB() else out.merge(b)
	return out


# A house is a run of roof tiles of one height with no ink seam between them, one of them a house block.
func _cut_houses(body: Node3D, town: TownScript, houses: Dictionary) -> void:
	var tops: MeshInstance3D = null
	var walls: MeshInstance3D = null
	for m: MeshInstance3D in body.get_children():
		if (m.material_override as ShaderMaterial).shader.resource_path.ends_with("town_top.gdshader"):
			tops = m
		else:
			walls = m
	if tops == null or walls == null:
		return
	var ta := tops.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = ta[Mesh.ARRAY_VERTEX]
	var state: PackedFloat32Array = ta[Mesh.ARRAY_CUSTOM0]      # per vertex: 3 bits for each side n e s w, 0 is "no seam"
	var quad := {}
	for q in verts.size() / 4:
		quad[Vector2i(roundi(verts[q * 4].x), roundi(verts[q * 4].z))] = q
	var done := {}
	var groups: Array = []                                      # [tiles, height]
	for start: Vector2i in quad:
		if done.has(start):
			continue
		done[start] = true
		var tiles: Array[Vector2i] = [start]
		var y := verts[int(quad[start]) * 4].y
		var house := false
		var head := 0
		while head < tiles.size():
			var t := tiles[head]
			head += 1
			var i := town.idx(t.x, t.y)
			house = house or (town.cell[i] == TownScript.BLOCK and town.block_name(i) in Dress.HOUSES)
			var edges := int(state[int(quad[t]) * 16])
			for k in 4:
				var n: Vector2i = t + [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)][k]
				if (edges >> (3 * k)) & 7 == 0 and quad.has(n) and not done.has(n) and absf(verts[int(quad[n]) * 4].y - y) < 0.01:
					done[n] = true
					tiles.append(n)
		if house:
			for t in tiles:
				houses[t] = groups.size()
			groups.append([tiles, y])
	var top_quads: Array = groups.map(func(g: Array) -> Array: return (g[0] as Array).map(func(t: Vector2i) -> int: return quad[t]))
	var wall_quads: Array = groups.map(func(_g: Array) -> Array: return [])
	var wa := walls.mesh.surface_get_arrays(0)
	var wv: PackedVector3Array = wa[Mesh.ARRAY_VERTEX]
	var wn: PackedVector3Array = wa[Mesh.ARRAY_NORMAL]
	var rest: Array = []
	for q in wv.size() / 4:
		var a := wv[q * 4]
		var p := a + (wv[q * 4 + 3] - a).normalized() * 0.5 - wn[q * 4] * 0.5      # the tile behind its first metre
		var g: int = houses.get(Vector2i(floori(p.x), floori(p.z)), -1)
		if g >= 0 and absf(wv[q * 4 + 1].y - float(groups[g][1])) < 0.01:          # not the ground's wall under the house
			wall_quads[g].append(q)
		else:
			rest.append(q)
	var top_rest: Array = []
	for t: Vector2i in quad:
		if not houses.has(t):
			top_rest.append(quad[t])
	var first := items.size()
	for g in groups.size():
		var nodes := [_part(body, tops, ta, top_quads[g])]
		if not wall_quads[g].is_empty():
			nodes.append(_part(body, walls, wa, wall_quads[g]))
		var box := _box_of(nodes[0])
		for n: Node in nodes:
			box = box.merge(_box_of(n))
		items.append({"box": box, "nodes": nodes, "amount": 0.0})
	for t: Vector2i in houses:
		houses[t] += first
	tops.mesh = _mesh_of(ta, top_rest)
	walls.mesh = _mesh_of(wa, rest)


func _part(body: Node3D, of: MeshInstance3D, arrays: Array, quads: Array) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = _mesh_of(arrays, quads)
	m.material_override = of.material_override
	body.add_child(m)
	return m


static func _mesh_of(arrays: Array, quads: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if quads.is_empty():
		return mesh
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	for slot: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2,
			Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2]:
		var from: Variant = arrays[slot]
		var per: int = from.size() / (arrays[Mesh.ARRAY_VERTEX].size() / 4)     # entries for each quad
		var to: Variant = from.slice(0, 0)
		for q: int in quads:
			to.append_array(from.slice(q * per, (q + 1) * per))
		out[slot] = to
	var index := PackedInt32Array()
	for q in quads.size():
		var b := q * 4
		index.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	out[Mesh.ARRAY_INDEX] = index
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, FORMAT)
	return mesh
