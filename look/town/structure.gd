extends RefCounted
## The body of the town: every flat top and every wall under it, built from a grid of heights as two meshes.
## A tile's top gets the cream edge exactly where the next tile is lower, so the edge always means "a drop",
## and never appears between two tiles of one floor. Walls are joined into straight runs, and build() hands
## the runs back so that windows, doors and pipes can be put on them.
##     const Structure := preload("res://look/town/structure.gd")
##     var s := Structure.new(w, d)                 # then fill the arrays for each tile
##     var made := s.build()                        # {"node": Node3D, "runs": Array of Dictionary}
## The mesh has no collision. The game's own level data owns that.

const Look := preload("res://look/look.gd")
const _TOP := preload("res://look/town/town_top.gdshader")
const _WALL := preload("res://look/town/town_wall.gdshader")

const NONE := -1000.0                    # a tile with nothing on it
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]      # n, e, s, w
const CLIMB: Array[Vector2i] = [Vector2i.ZERO, Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0)]

var w := 0
var d := 0
var base := -2.0                         # walls on the outside of the grid go down to here
var top := PackedFloat32Array()          # the height of the tile's top (NONE for nothing)
var ground := PackedFloat32Array()       # below this the wall belongs to the ground, above it to the block
var face := PackedByteArray()            # 1 draws the top; 0 leaves it to a piece that stands there
var edge := PackedByteArray()            # 1 gives the cream edge where the top drops, 2 also where another lot begins (a roof); 0 for rock nobody stands on
var walls := PackedByteArray()           # 1 draws the tile's walls
var stair := PackedByteArray()           # 0, or the way a stair tile climbs: 1 n, 2 s, 3 e, 4 w
var lot := PackedInt32Array()            # tiles of one house or one piece of ground share a lot; an ink seam runs between lots
var top_col := PackedColorArray()
var top_pat := PackedByteArray()         # 0 plain, 1 paving, 2 planks along x, 3 planks along z, 4 wet sand
var wall_col := PackedColorArray()       # the block's wall
var wall_pat := PackedByteArray()        # 0 plain, 1 stone blocks, 2 planks
var band_col := PackedColorArray()       # the painted band at the foot of the block's wall
var band_h := PackedFloat32Array()       # its height (0 for none)
var base_col := PackedColorArray()       # the wall of the ground under the block
var base_pat := PackedByteArray()


func _init(width: int, depth: int) -> void:
	w = width
	d = depth
	var n := w * d
	top.resize(n)
	ground.resize(n)
	band_h.resize(n)
	face.resize(n)
	edge.resize(n)
	walls.resize(n)
	stair.resize(n)
	top_pat.resize(n)
	wall_pat.resize(n)
	base_pat.resize(n)
	top_col.resize(n)
	wall_col.resize(n)
	band_col.resize(n)
	base_col.resize(n)
	lot.resize(n)
	top.fill(NONE)
	ground.fill(NONE)


func idx(x: int, z: int) -> int:
	return z * w + x


## The height tile (x, z) shows to a neighbour that looks at it from the direction `from` (a step from the
## neighbour to this tile). Outside the grid it is `base`.
func seen(x: int, z: int, from: Vector2i) -> float:
	if x < 0 or z < 0 or x >= w or z >= d:
		return base
	var i := idx(x, z)
	if top[i] <= NONE + 1.0:
		return base
	if stair[i] > 0 and from != -CLIMB[stair[i]]:      # a stair is flush only with the tile at its top end
		return top[i] - 1.0
	return top[i]


func _own(i: int) -> float:                            # the height the tile's own walls reach
	return top[i] - 1.0 if stair[i] > 0 else top[i]


## Builds the two meshes. `origin` moves the whole body. Returns {"node": Node3D, "runs": Array}. Each run is
## {"dir" 0 n 1 e 2 s 3 w (the way it faces), "a" its foot at the left end as seen from outside, "along" the
## step to the right, "n" the way it faces, "len", "y0", "y1", "block" true for a block's wall and false for
## the ground's, "lot", "tile" the first tile it belongs to}.
func build(origin := Vector3.ZERO) -> Dictionary:
	var root := Node3D.new()
	root.name = "Body"
	root.position = origin
	var runs: Array = []
	var tm := _tops()
	if tm != null:
		root.add_child(tm)
	var wm := _walls(runs)
	if wm != null:
		root.add_child(wm)
	for r: Dictionary in runs:
		r["a"] = (r["a"] as Vector3) + origin
	return {"node": root, "runs": runs}


func _material(shader: Shader) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	return Look.register(m)


func _mesh(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, uv: PackedVector2Array, uv2: PackedVector2Array,
		c0: PackedFloat32Array, c1: PackedFloat32Array, c2: PackedFloat32Array, shader: Shader, node_name: String) -> MeshInstance3D:
	if verts.is_empty():
		return null
	var index := PackedInt32Array()
	for q in verts.size() / 4:
		var b := q * 4
		index.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_CUSTOM0] = c0
	arrays[Mesh.ARRAY_CUSTOM1] = c1
	arrays[Mesh.ARRAY_CUSTOM2] = c2
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
		(Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
		| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT))
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = _material(shader)
	return mi


func _tops() -> MeshInstance3D:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var c0 := PackedFloat32Array()
	var c1 := PackedFloat32Array()
	var c2 := PackedFloat32Array()
	for z in d:
		for x in w:
			var i := idx(x, z)
			if face[i] == 0 or top[i] <= NONE + 1.0:
				continue
			var ta := top[i]
			var state := [0, 0, 0, 0]
			var edges := 0
			for k in 4:
				var b := Vector2i(x, z) + DIRS[k]
				var tb := seen(b.x, b.y, DIRS[k])
				if ta > tb + 0.01:
					state[k] = 2 if edge[i] >= 1 else 3
				elif absf(ta - tb) <= 0.01 and b.x >= 0 and b.y >= 0 and b.x < w and b.y < d and lot[idx(b.x, b.y)] != lot[i]:
					state[k] = 4 if edge[i] == 2 else 1
				edges |= int(state[k]) << (3 * k)
			var corners := 0
			if edge[i] >= 1:
				for k in 4:                                 # ne, se, sw, nw: a corner whose two sides do not drop, but the tile across it is lower
					var pair: Array = [[0, 1], [1, 2], [3, 2], [3, 0]][k]
					if int(state[pair[0]]) >= 2 or int(state[pair[1]]) >= 2:
						continue
					var dg: Vector2i = DIRS[pair[0]] + DIRS[pair[1]]
					if ta > seen(x + dg.x, z + dg.y, dg) + 0.01:
						corners |= 1 << k
			verts.append_array([Vector3(x, ta, z), Vector3(x + 1, ta, z), Vector3(x + 1, ta, z + 1), Vector3(x, ta, z + 1)])
			uv.append_array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
			for q in 4:
				norms.append(Vector3.UP)
				cols.append(top_col[i])
				uv2.append(Vector2.ZERO)
				c0.append_array([float(edges), 0.0, 0.0, 0.0])
				c1.append_array([float(corners), float(top_pat[i]), 0.0, 0.0])
				c2.append_array([0.0, 0.0, 0.0, 0.0])
	return _mesh(verts, norms, cols, uv, uv2, c0, c1, c2, _TOP, "Tops")


func _walls(runs: Array) -> MeshInstance3D:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var c0 := PackedFloat32Array()
	var c1 := PackedFloat32Array()
	var c2 := PackedFloat32Array()
	var done: Array = []
	for k in 4:
		var n2 := DIRS[k]
		var n := Vector3(n2.x, 0, n2.y)
		var along := Vector3.UP.cross(n)
		var lines := d if n2.x == 0 else w
		var steps := w if n2.x == 0 else d
		for line in lines:
			var open: Array = [null, null]                   # the run being grown, for the ground's wall and the block's wall
			for s in steps + 1:
				var segs: Array = [null, null]
				var x := 0
				var z := 0
				if s < steps:
					var t := s if along.x + along.z > 0 else steps - 1 - s
					x = t if n2.x == 0 else line
					z = line if n2.x == 0 else t
					segs = _segments(x, z, k)
				for layer in 2:
					var seg = segs[layer]
					var cur = open[layer]
					var joined := false                           # the wall goes on in the same plane and look: no ink line between the two runs
					if cur != null and (seg == null or seg["key"] != cur["key"]):
						joined = seg != null and seg["cont"] == cur["cont"]
						cur["ends"] = int(cur["ends"]) & (5 if joined else 15)
						if not joined and _convex(cur["last"], n2, Vector2i(int(along.x), int(along.z)), float(cur["y0"]), float(cur["y1"])):
							cur["ends"] = int(cur["ends"]) | 8
						done.append(cur)
						cur = null
					if seg != null:
						if cur == null:
							cur = seg
							cur["ends"] = 2 if joined else 3
							if not joined and _convex(Vector2i(x, z), n2, -Vector2i(int(along.x), int(along.z)), float(cur["y0"]), float(cur["y1"])):
								cur["ends"] = int(cur["ends"]) | 4
							cur["dir"] = k
							cur["n"] = n
							cur["along"] = along
							cur["len"] = 0.0
							cur["tile"] = Vector2i(x, z)
							var px := float(x) + (1.0 if n2.x > 0 else 0.0) if n2.x != 0 else float(x) + (0.0 if along.x > 0 else 1.0)
							var pz := float(z) + (1.0 if n2.y > 0 else 0.0) if n2.y != 0 else float(z) + (0.0 if along.z > 0 else 1.0)
							cur["a"] = Vector3(px, cur["y0"], pz)
						cur["len"] = float(cur["len"]) + 1.0
						cur["last"] = Vector2i(x, z)
					open[layer] = cur
	for r: Dictionary in done:
		_emit(r, verts, norms, cols, uv, uv2, c0, c1, c2)
		runs.append(r)
	return _mesh(verts, norms, cols, uv, uv2, c0, c1, c2, _WALL, "Walls")


# Is the end of a wall an outer corner? `t` is the tile at that end, `n` the way the wall faces, `out` the step past the end.
func _convex(t: Vector2i, n: Vector2i, out: Vector2i, y0: float, y1: float) -> bool:
	return seen(t.x + out.x, t.y + out.y, out) < y1 - 0.01 and seen(t.x + out.x + n.x, t.y + out.y + n.y, out + n) <= y0 + 0.01


## The wall tile (x, z) shows on side k: [the ground's part or null, the block's part or null].
func _segments(x: int, z: int, k: int) -> Array:
	var i := idx(x, z)
	if walls[i] == 0 or top[i] <= NONE + 1.0:
		return [null, null]
	var ta := _own(i)
	var b := Vector2i(x, z) + DIRS[k]
	var tb := seen(b.x, b.y, DIRS[k])
	if ta <= tb + 0.01:
		return [null, null]
	var g := minf(ground[i], ta)
	var lip := 1.0 if edge[i] >= 1 and stair[i] == 0 else 0.0
	var foot := base                                      # the ground the wall stands on, whatever is piled before it
	if b.x >= 0 and b.y >= 0 and b.x < w and b.y < d and top[idx(b.x, b.y)] > NONE + 1.0:
		foot = minf(ground[idx(b.x, b.y)], tb)
	var out: Array = [null, null]
	if tb < g - 0.01:
		var l0 := lip if g >= ta - 0.01 else 0.0
		out[0] = {"y0": tb, "y1": g, "block": false, "lot": lot[i], "col": base_col[i], "pat": base_pat[i], "lip": l0, "band": Color.BLACK, "band_h": 0.0, "foot": foot,
			"key": "%.2f %.2f %s %d %.0f" % [tb, g, base_col[i].to_html(false), base_pat[i], l0],
			"cont": "%.2f %s %d %.0f" % [g, base_col[i].to_html(false), base_pat[i], l0]}
	if ta > maxf(tb, g) + 0.01:
		var y0 := maxf(tb, g)
		var bh := band_h[i] if y0 <= g + 0.01 else 0.0     # the band is at the foot of the house, so only a wall that reaches its foot wears it
		out[1] = {"y0": y0, "y1": ta, "block": true, "lot": lot[i], "col": wall_col[i], "pat": wall_pat[i], "lip": lip, "band": band_col[i], "band_h": bh, "foot": foot,
			"key": "%.2f %.2f %d %.0f %.2f" % [y0, ta, lot[i], lip, bh],
			"cont": "%.2f %d %.0f" % [ta, lot[i], lip]}
	return out


func _emit(r: Dictionary, verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray,
		uv: PackedVector2Array, uv2: PackedVector2Array, c0: PackedFloat32Array, c1: PackedFloat32Array, c2: PackedFloat32Array) -> void:
	var a: Vector3 = r["a"]
	var n: Vector3 = r["n"]
	var along: Vector3 = r["along"]
	var length: float = r["len"]
	var h: float = float(r["y1"]) - float(r["y0"])
	var b := a + along * length
	verts.append_array([a, a + Vector3(0, h, 0), b + Vector3(0, h, 0), b])
	uv.append_array([Vector2(0, 0), Vector2(0, h), Vector2(length, h), Vector2(length, 0)])
	var band: Color = r["band"]
	var own := float(absi(int(r["lot"]) * 7 + int(a.x) * 3 + int(a.z) * 5) % 97)
	for q in 4:
		norms.append(n)
		cols.append(r["col"])
		uv2.append(Vector2(length, h))
		c0.append_array([band.r, band.g, band.b, float(r["band_h"])])
		c1.append_array([float(r["lip"]), float(r["pat"]), own, float(r["ends"])])
		c2.append_array([float(r["foot"]), 0.0, 0.0, 0.0])
