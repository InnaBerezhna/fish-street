extends RefCounted
## Look two, "ink and marigold": the palette, the materials, the simple solids and the two lights.
## Everything else in this folder builds on this file. Use it as
##     const Look := preload("res://look/look.gd")
##     Look.box(parent, Vector3(2, 1, 1), Vector3(0, 0.5, 0), Look.WOOD)
## Nothing here needs an autoload, an input map or a project setting.

# ---------- the palette ----------
const INK := Color("151a30")          # lines, dark shapes, panels
const PAPER := Color("fff3d9")        # cream: paper, light text, cats' chests
const MARIGOLD := Color("ffc21a")     # the lead accent: numbers, the chosen button, eyes
const TEAL := Color("18b5a4")         # the second accent: sea, rim light, block shadows
const CORAL := Color("ff5a5f")        # danger, and nothing else
const SAND := Color("ecdcb9")         # open ground
const STONE := Color("c8ced6")        # paving, quay, roof slabs
const STEP := Color("a9b0c4")         # stairs: a cooler, darker stone, so steps never look like a lane
const WALL := Color("f2e6cc")
const PINK := Color("f0c9b0")         # a second wall colour
const BANK := Color("d8c9a8")         # retaining walls between terraces
const BRICK := Color("d9765a")        # brick, roof tiles, pots
const WOOD := Color("c99a5b")
const WOOD_DARK := Color("9a6f42")
const LEAF := Color("63c06e")
const LEAF_DARK := Color("3f9a5a")
const METAL := Color("7d86a0")
const GLASS := Color("254a6b")        # window panes by day
const SEA_PALE := Color("7fe0d2")
const SEA_DARK := Color("0f8f84")
const CLOTH := Color("fff3d9")
const MILK := Color("ffffff")
const FISH := Color("b9c4d6")
const FISH_DARK := Color("7d8aa6")
const EAR := Color("fa9189")          # inner ears and tongues: the sheet's salmon pink, paler than the danger coral
# coats
const TUX := Color("363b53")          # the coat on the chosen sheet: light enough that the ink line reads as a line
const GREY := Color("9a9aab")
const GREY_DARK := Color("5f6078")
const KITTEN := Color("faac4a")
const CALICO_ORANGE := Color("e8893c")
const CALICO_BLACK := Color("3a3550")
const TERRIER := Color("f1b96d")
const TERRIER_PALE := Color("fde1ad")
const HOUND := Color("d3764b")
const HOUND_PATCH := Color("844a33")
const WHIPPET := Color("f3e3c8")
const WHIPPET_PATCH := Color("6f7d9c")
const BULLDOG := Color("f6ead8")
const BULLDOG_PATCH := Color("8a5a3c")
const LEADER := Color("c4673f")
const LEADER_DARK := Color("6c4d4a")
const PIGEON := Color("9aa3b8")
const CROW := Color("343a5e")

# ---------- the two lights ----------
const GRADES := {
	"noon": {"lit": Color(1, 1, 1), "shade": Color(0.40, 0.42, 0.66), "sun": Vector3(-48, -34, 0),
		"sky_top": Color("18b5a4"), "sky_low": Color("bfeee6"), "sea": Color("18b5a4"), "sea_pale": Color("7fe0d2"), "sea_dark": Color("0f8f84"), "lamps": 0.0},
	"dusk": {"lit": Color(1.0, 0.84, 0.66), "shade": Color(0.34, 0.33, 0.62), "sun": Vector3(-24, -62, 0),
		"sky_top": Color("fdb525"), "sky_low": Color("fc8c54"), "sea": Color("025b71"), "sea_pale": Color("fc8c54"), "sea_dark": Color("013f55"), "lamps": 1.0},
}

const _TOON := preload("res://look/shaders/toon.gdshader")
const _TOON_CLOTH := preload("res://look/shaders/toon_cloth.gdshader")
const _TOON_SOFT := preload("res://look/shaders/toon_soft.gdshader")
const _FLAT := preload("res://look/shaders/flat.gdshader")
const _FLAT_SOFT := preload("res://look/shaders/flat_soft.gdshader")
const _SHADOW := preload("res://look/shaders/shadow.gdshader")
const _HULL := preload("res://look/shaders/hull.gdshader")
const _HULL_SOFT := preload("res://look/shaders/hull_soft.gdshader")
static var _veils := {}
const _INKED := "ALBEDO = finish(col, mark);"
const _DOTS := preload("res://look/shaders/dots.gdshader")
const _SEA := preload("res://look/shaders/sea.gdshader")
const _SKY := preload("res://look/shaders/sky.gdshader")

static var _mats := {}                 # key -> ShaderMaterial, shared by everything of that colour and kind
static var _hulls := {}
static var _all: Array[WeakRef] = []   # every lit material ever made, so the dusk tint and the freeze reach them all
static var _meshes := {}
static var _grade := "noon"
static var _freeze := 0.0
static var _seas: Array[WeakRef] = []
static var _skies: Array[WeakRef] = []


# ---------- materials ----------

## The lit material of the look for one colour. Materials with the same colour and options are shared.
## Options (all optional):
##   line   width of the ink outline in pixels on a 720 pixel tall screen (default 2.5, 0 for none)
##   hull   how the outline grows: 0 smooth shapes, 1 unit boxes, 2 cones and cylinders
##   edges  ink on the mesh's own edges: 0 none, 1 unit box, 2 unit cylinder, 3 the border of a sheet's UV
##   rim    1 gives the teal edge light (animals)
##   glow   1 ignores the shade (marks, sparks)
##   lamp   true makes it turn marigold and glow at dusk only (lamps, windows); a Color gives another lit colour
##   pattern  "stripes", "blocks", "planks", "tiles" or "paving"; size (Vector2, metres); colour2; pattern_ink (0 to 1)
##   blots  patches of a second colour: a list of [centre, radii] or [centre, radii, 1] in the mesh's own space
##          (a unit ball is 1 across). They are painted in colour2, or in colour3 when the third entry is 1
##   top    true gives the cream top edge that says "a cat can stand here" (boxes and cylinders); a number sets its width in metres
##   cloth  true draws both sides (sheets; see anim/cloth.gd, which also uses pin, sag and wind)
##   soft   true bends the mesh by a 7 by 5 grid (see anim/soft_body.gd); such a material is never shared
##   unique true makes a material of its own, for something that changes its colour
static func mat(colour: Color, o: Dictionary = {}) -> ShaderMaterial:
	if o.get("flat", false):
		return flat(colour, o)
	var soft: bool = o.get("soft", false)
	var key := ""
	if not soft and not o.get("unique", false):
		key = colour.to_html() + str(o)
		if _mats.has(key):
			return _mats[key]
	var m := ShaderMaterial.new()
	m.shader = _TOON_SOFT if soft else (_TOON_CLOTH if o.get("cloth", false) else _TOON)
	m.set_shader_parameter("base", colour)
	m.set_shader_parameter("base2", o.get("colour2", colour.darkened(0.15)))
	m.set_shader_parameter("rim", float(o.get("rim", 0.0)))
	m.set_shader_parameter("edges", int(o.get("edges", 0)))
	m.set_shader_parameter("pattern", ["", "stripes", "blocks", "planks", "tiles", "paving"].find(o.get("pattern", "")))
	m.set_shader_parameter("pattern_size", o.get("size", Vector2(1.0, 0.5)))
	m.set_shader_parameter("pattern_ink", float(o.get("pattern_ink", 0.6)))
	var top = o.get("top", false)
	m.set_shader_parameter("cap", 0.0 if top is bool and not top else (0.14 if top is bool else float(top)))
	if o.get("cloth", false):
		m.set_shader_parameter("pin", ["top", "ends", "corners", "edges", "pole"].find(o.get("pin", "top")))
		m.set_shader_parameter("sag", float(o.get("sag", 0.0)))
		m.set_shader_parameter("wind", float(o.get("wind", 0.03)))
	_blots(m, colour, o)
	m.set_meta("lamp", o.get("lamp", false))
	m.set_meta("day", colour)
	m.set_meta("glow", float(o.get("glow", 0.0)))
	_grade_one(m)
	var line: float = o.get("line", 2.5)
	if line > 0.0:
		m.next_pass = _hull(line, int(o.get("hull", 0)), soft)
	_all.append(weakref(m))
	if key != "":
		_mats[key] = m
	return m


static func _blots(m: ShaderMaterial, colour: Color, o: Dictionary) -> void:
	var blots: Array = o.get("blots", [])
	if blots.is_empty():
		return
	var at := PackedVector3Array()
	var size := PackedVector3Array()
	var pick := PackedFloat32Array()
	for b: Array in blots:
		at.append(b[0])
		size.append(b[1])
		pick.append(float(b[2]) if b.size() > 2 else 0.0)
	m.set_shader_parameter("blots", blots.size())
	m.set_shader_parameter("blot_at", at)
	m.set_shader_parameter("blot_size", size)
	m.set_shader_parameter("blot_pick", pick)
	m.set_shader_parameter("base3", o.get("colour3", colour))


## The material of a character: flat colour with no light on it, and one ink line whose width follows the
## character's size on screen. Pass {"flat": true} to any solid to get it. Options (all optional):
##   tall     the character's height in metres: the line is 2.4 percent of that on screen, never thinner than `line`
##   line     the thinnest the line may be, in pixels on a 720 pixel tall screen (default 1.9, 0 for no line)
##   colour2, colour3, blots   painted patches, as in mat(); a third entry of 2 paints the base colour again
##   sock     below this height in the mesh's own space the colour is colour2 (a paw)
##   lift     metres this piece counts as nearer than it is: a head with a lift lies over the body, line and all
##   line_lift  the same for its ink line alone (default: lift). Pieces that share a smaller line_lift than their
##            lift are outlined as one shape: no line shows where one of them lies over another (a head and its ears)
##   rim      the width of the teal crescent on the upper back edge (about 0.3 on a head, 0 for none)
##   face     a Dictionary of the face's numbers (see flat_core.gdshaderinc): the mesh must come from Look.blob()
##   soft, unique   as in mat()
static func flat(colour: Color, o: Dictionary = {}) -> ShaderMaterial:
	var soft: bool = o.get("soft", false)
	var key := ""
	if not soft and not o.get("unique", false) and not o.has("face"):
		key = "flat" + colour.to_html() + str(o)
		if _mats.has(key):
			return _mats[key]
	var m := ShaderMaterial.new()
	m.shader = _FLAT_SOFT if soft else _FLAT
	m.set_shader_parameter("base", colour)
	m.set_shader_parameter("base2", o.get("colour2", colour))
	m.set_shader_parameter("rim", float(o.get("rim", 0.0)))
	m.set_shader_parameter("sock", float(o.get("sock", -99.0)))
	m.set_shader_parameter("lift", float(o.get("lift", 0.0)))
	if o.has("rim_dir"):
		m.set_shader_parameter("rim_dir", o["rim_dir"])
	_blots(m, colour, o)
	if o.has("face"):
		m.set_shader_parameter("face", 1)
		for name: String in o["face"]:
			m.set_shader_parameter(name, o["face"][name])
	_grade_one(m)
	var line: float = o.get("line", 1.9)
	if line > 0.0:
		m.next_pass = _hull(line, int(o.get("hull", 0)), soft, float(o.get("tall", 0.0)), float(o.get("line_lift", o.get("lift", 0.0))))
	_all.append(weakref(m))
	if key != "":
		_mats[key] = m
	return m


static func _hull(px: float, mode: int, soft: bool, tall := 0.0, lift := 0.0) -> ShaderMaterial:
	var key := "%s %d %s %s" % [px, mode, tall, lift]
	if not soft and _hulls.has(key):
		return _hulls[key]
	var h := ShaderMaterial.new()
	h.shader = _HULL_SOFT if soft else _HULL
	h.set_shader_parameter("px", px)
	h.set_shader_parameter("mode", mode)
	h.set_shader_parameter("tall", tall)
	h.set_shader_parameter("lift", lift)
	h.set_shader_parameter("ink", INK)
	if not soft:
		_hulls[key] = h
	return h


static func _grade_one(m: ShaderMaterial) -> void:
	var g: Dictionary = GRADES[_grade]
	m.set_shader_parameter("lit_tint", g["lit"])
	m.set_shader_parameter("shade", g["shade"])
	m.set_shader_parameter("freeze", _freeze)
	if m.has_meta("glow"):
		var lamp = m.get_meta("lamp", false)
		if lamp is Color or lamp == true:              # a lamp or a window: its day colour by day, lit and glowing at dusk
			var on: bool = float(g["lamps"]) > 0.5
			m.set_shader_parameter("glow", 1.0 if on else 0.0)
			m.set_shader_parameter("base", (lamp if lamp is Color else MARIGOLD) if on else m.get_meta("day"))
		else:
			m.set_shader_parameter("glow", float(m.get_meta("glow", 0.0)))


## Makes a material of your own follow the dusk tint and the fight freeze. Its shader needs the uniforms
## lit_tint, shade and freeze (a shader that includes toon_core has them).
static func register(m: ShaderMaterial) -> ShaderMaterial:
	_grade_one(m)
	_all.append(weakref(m))
	return m


static func _each_mat() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	var keep: Array[WeakRef] = []
	for w in _all:
		var m: ShaderMaterial = w.get_ref()
		if m != null:
			out.append(m)
			keep.append(w)
	_all = keep
	return out


## A flat, even tint with a clean edge (what a dog sees, rings, trails). `fill` 0 to 1 is how solid it is.
static func dots(colour: Color, fill := 0.5, o: Dictionary = {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _DOTS
	m.set_shader_parameter("colour", colour)
	m.set_shader_parameter("fill", fill)
	m.set_shader_parameter("edge", float(o.get("edge", 0.0)))
	return m


# ---------- the simple solids: every one is a shared unit mesh, sized by the node's scale ----------

static func _unit(kind: String) -> Mesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var mesh: Mesh
	match kind:
		"box":
			mesh = BoxMesh.new()
		"ball":
			var s := SphereMesh.new()
			s.radial_segments = 24
			s.rings = 12
			mesh = s
		"cone":
			var c := CylinderMesh.new()
			c.top_radius = 0.0
			c.bottom_radius = 0.5
			c.height = 1.0
			c.radial_segments = 16
			mesh = c
		"cyl":
			var c := CylinderMesh.new()
			c.top_radius = 0.5
			c.bottom_radius = 0.5
			c.height = 1.0
			c.radial_segments = 20
			mesh = c
		"prism":
			mesh = PrismMesh.new()
		"sheet":                                       # 7 by 5 points lying flat: x from -0.5 to 0.5, z from 0 to 1
			var verts := PackedVector3Array()
			var norms := PackedVector3Array()
			var uvs := PackedVector2Array()
			var index := PackedInt32Array()
			for r in 5:
				for c in 7:
					verts.append(Vector3(c / 6.0 - 0.5, 0.0, r / 4.0))
					norms.append(Vector3.UP)
					uvs.append(Vector2(c / 6.0, r / 4.0))
			for r in 4:
				for c in 6:
					var i := r * 7 + c
					index.append_array([i, i + 1, i + 7, i + 1, i + 8, i + 7])
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = verts
			arrays[Mesh.ARRAY_NORMAL] = norms
			arrays[Mesh.ARRAY_TEX_UV] = uvs
			arrays[Mesh.ARRAY_INDEX] = index
			var sheet := ArrayMesh.new()
			sheet.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			mesh = sheet
		"quad":
			var q := QuadMesh.new()
			q.orientation = PlaneMesh.FACE_Y
			mesh = q
	_meshes[kind] = mesh
	return mesh


static func _put(parent: Node3D, mesh: Mesh, size: Vector3, at: Vector3, material: Material, o: Dictionary) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = material
	m.position = at
	m.scale = size
	if o.has("rot"):
		m.rotation = o["rot"]
	if o.get("shadow", true) == false:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if parent != null:
		parent.add_child(m)
	return m


## A box `size` metres big with its middle at `at`. Its twelve edges get an ink line.
static func box(parent: Node3D, size: Vector3, at: Vector3, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var oo := {"hull": 1, "edges": 1, "line": 1.3}       # the edge ink carries the line; the hull only makes the outer edge a little heavier
	oo.merge(o, true)
	oo.erase("rot")
	oo.erase("shadow")
	return _put(parent, _unit("box"), size, at, mat(colour, oo), o)


## A box given by its two corners, as level code likes it: from (x0, y0, z0) to (x1, y1, z1).
static func slab(parent: Node3D, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	return box(parent, Vector3(x1 - x0, y1 - y0, z1 - z0), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), colour, o)


## A ball or an egg: `size` is its width, height and depth.
static func ball(parent: Node3D, size: Vector3, at: Vector3, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var oo := o.duplicate()
	oo.erase("rot")
	oo.erase("shadow")
	return _put(parent, _unit("ball"), size, at, mat(colour, oo), o)


## A cone: `size` is the width of its base, its height and the depth of its base. The point is up.
static func cone(parent: Node3D, size: Vector3, at: Vector3, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var oo := {"hull": 2}
	oo.merge(o, true)
	oo.erase("rot")
	oo.erase("shadow")
	return _put(parent, _unit("cone"), size, at, mat(colour, oo), o)


## A cylinder standing up: `size` is its width, height and depth. Its two rims get an ink line.
static func cyl(parent: Node3D, size: Vector3, at: Vector3, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var oo := {"hull": 2, "edges": 2, "line": 1.3}
	oo.merge(o, true)
	oo.erase("rot")
	oo.erase("shadow")
	return _put(parent, _unit("cyl"), size, at, mat(colour, oo), o)


## A wedge (a roof with one ridge): `size` is its width, height and depth.
static func prism(parent: Node3D, size: Vector3, at: Vector3, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var oo := {"hull": 1}
	oo.merge(o, true)
	oo.erase("rot")
	oo.erase("shadow")
	return _put(parent, _unit("prism"), size, at, mat(colour, oo), o)


## A pill (a capsule) standing up, `radius` thick and `length` long from tip to tip.
static func pill(parent: Node3D, radius: float, length: float, at: Vector3, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var long := maxf(length, radius * 2.0)
	var key := "pill %d" % roundi(long / radius * 20.0)        # one mesh per proportion, sized by the node
	if not _meshes.has(key):
		var c := CapsuleMesh.new()
		c.radius = 0.5
		c.height = long / radius * 0.5
		c.radial_segments = 28
		c.rings = 8
		_meshes[key] = c
	var oo := o.duplicate()
	oo.erase("rot")
	oo.erase("shadow")
	return _put(parent, _meshes[key], Vector3.ONE * radius * 2.0, at, mat(colour, oo), o)


## A bar from point `a` to point `b`: a rail, a post, a wire, a rope. Round by default, square with {"square": true}.
static func bar(parent: Node3D, a: Vector3, b: Vector3, thick: float, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var d := b - a
	var long := d.length()
	var m: MeshInstance3D
	var oo := o.duplicate()
	oo.erase("square")
	if o.get("square", false):
		m = box(parent, Vector3(thick, long, thick), (a + b) * 0.5, colour, oo)
	else:
		m = cyl(parent, Vector3(thick, long, thick), (a + b) * 0.5, colour, oo)
	if long > 0.0001:
		var up := d / long
		var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		m.basis = Basis(side * thick, up * long, side.cross(up) * thick)
	return m


## A smooth shape grown from a ball, for heads, ears and bodies. `shape` takes a direction (a unit Vector3) and
## returns where that point of the surface is, in metres. The mesh remembers each point's direction, which is
## how a face is drawn onto a head. Give a `key` to share the mesh between animals of one kind.
static func blob(shape: Callable, key := "", segments := 48, rings := 28) -> ArrayMesh:
	if key != "" and _meshes.has(key):
		return _meshes[key]
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var index := PackedInt32Array()
	for i in rings + 1:
		var lat := PI * i / rings
		for j in segments + 1:
			var lon := TAU * j / segments
			var d := Vector3(sin(lat) * cos(lon), cos(lat), sin(lat) * sin(lon))
			var p: Vector3 = shape.call(d)
			var t1 := d.cross(Vector3.UP)
			t1 = Vector3.RIGHT if t1.length() < 0.01 else t1.normalized()
			var t2 := d.cross(t1).normalized()
			var n := ((shape.call((d + t1 * 0.02).normalized()) as Vector3) - p).cross((shape.call((d + t2 * 0.02).normalized()) as Vector3) - p).normalized()
			verts.append(p)
			norms.append(n if n.dot(d) > 0.0 else -n)       # the same on both sides of the seam, so the ink line never cracks
			uv.append(Vector2(d.x, d.y))
			uv2.append(Vector2(d.z, 0.0))
	for i in rings:
		for j in segments:
			var a := i * (segments + 1) + j
			var b := a + segments + 1
			index.append_array([a, b, a + 1, a + 1, b, b + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if key != "":
		_meshes[key] = mesh
	return mesh


## The drawn shadow under an animal or a prop: one clean ellipse in the shade colour, `size` metres wide and deep.
static func shadow(parent: Node3D, size: Vector2, at := Vector3(0, 0.02, 0)) -> MeshInstance3D:
	if not _mats.has("shadow"):
		var sm := ShaderMaterial.new()
		sm.shader = _SHADOW
		_mats["shadow"] = register(sm)
	return _put(parent, _unit("quad"), Vector3(size.x, 1.0, size.y), at, _mats["shadow"], {"shadow": false})


## A flat tinted disc on the ground, for marks. `colour` and `fill` as in dots().
static func disc(parent: Node3D, radius: float, at: Vector3, colour: Color, fill := 0.5, o: Dictionary = {}) -> MeshInstance3D:
	var m := _put(parent, _unit("cyl"), Vector3(radius * 2.0, 0.01, radius * 2.0), at, dots(colour, fill, o), {"shadow": false})
	return m


# ---------- light, sky and sea ----------

## Sets a viewport up for the look: smooth edges on every shape and line, and clean sun shadows.
## Call it once on the game's viewport, for example Look.setup(get_viewport()) in the first scene.
static func setup(vp: Viewport) -> void:
	vp.msaa_3d = Viewport.MSAA_8X
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED     # it would blur the ink line; the samples above do the work
	vp.use_taa = false
	vp.use_debanding = true
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)


## Adds the sun and the sky to `parent` and tints every material for "noon" or "dusk".
## Returns {"sun": DirectionalLight3D, "world": WorldEnvironment}.
static func light(parent: Node, grade := "noon") -> Dictionary:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.shadow_enabled = true
	sun.shadow_blur = 1.0                          # a soft edge, which the shader cuts in the middle: one clean line round every shadow
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 80.0
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 2.0
	parent.add_child(sun)
	RenderingServer.directional_shadow_atlas_set_size(8192, true)      # sharp shadow edges across a whole screen of town
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR               # the palette lands on screen exactly as written
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = _SKY
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.sky = sky
	_skies.append(weakref(sm))
	var world := WorldEnvironment.new()
	world.name = "World"
	world.environment = env
	parent.add_child(world)
	sun.set_meta("look_sun", true)
	set_grade(grade, sun)
	return {"sun": sun, "world": world}


## Switches every material, sky and sea to "noon" or "dusk". Pass the sun to turn it as well.
static func set_grade(grade: String, sun: DirectionalLight3D = null) -> void:
	_grade = grade
	var g: Dictionary = GRADES[grade]
	for m in _each_mat():
		_grade_one(m)
	for w in _skies:
		var s: ShaderMaterial = w.get_ref()
		if s != null:
			s.set_shader_parameter("top", g["sky_top"])
			s.set_shader_parameter("low", g["sky_low"])
			s.set_shader_parameter("cloud", PAPER if grade == "noon" else Color("ffd9a0"))
	for w in _seas:
		var s: ShaderMaterial = w.get_ref()
		if s != null:
			s.set_shader_parameter("colour", g["sea"])
			s.set_shader_parameter("pale", g["sea_pale"])
			s.set_shader_parameter("dark", g["sea_dark"])
	if sun != null:
		sun.rotation_degrees = g["sun"]


static func grade() -> String:
	return _grade


## The fight freeze: 1 turns the whole world blue-violet. Animals in the fight keep their colours
## (see Animal.set_kept). Tween this value over about 0.2 seconds.
static func set_freeze(amount: float) -> void:
	_freeze = amount
	for m in _each_mat():
		m.set_shader_parameter("freeze", amount)
	for w in _seas:
		var s: ShaderMaterial = w.get_ref()
		if s != null:
			s.set_shader_parameter("freeze", amount)


static func freeze() -> float:
	return _freeze


## The sea: one big flat sheet at height `y`, from z0 (near the quay) out to z1.
static func sea(parent: Node3D, x0: float, x1: float, z0: float, z1: float, y := -0.6) -> MeshInstance3D:
	var sm := ShaderMaterial.new()
	sm.shader = _SEA
	_seas.append(weakref(sm))
	var m := _put(parent, _unit("quad"), Vector3(x1 - x0, 1.0, z1 - z0), Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5), sm, {"shadow": false})
	set_grade(_grade)
	return m


## The game camera: field of view 40, looking down about 28 degrees, one screen about 31 metres wide.
## `zoom` below 1 moves it closer (a fight uses about 0.85).
static func camera(parent: Node, target: Vector3, zoom := 1.0, yaw_degrees := 0.0) -> Camera3D:
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.5
	cam.far = 400.0
	parent.add_child(cam)
	aim(cam, target, zoom, yaw_degrees)
	return cam


## `tilt_degrees` more than its 28 looks down on the ground: a fight's board is read from above.
static func aim(cam: Camera3D, target: Vector3, zoom := 1.0, yaw_degrees := 0.0, tilt_degrees := 0.0) -> void:
	var look_at := target + Vector3(0, 1.5, 0)
	cam.look_at_from_position(look_at + Vector3(0, 11.24, 21.54).rotated(Vector3.LEFT, deg_to_rad(tilt_degrees)).rotated(Vector3.UP, deg_to_rad(yaw_degrees)) * zoom, look_at, Vector3.UP)


## Sets a per-object shader value on every mesh below `node`: "keep" (1 stays in colour during the fight freeze),
## "flash" (1 is paper white, for the frame a hit lands) or "veil" (1 turns a house that hides the cat see-through as a whole: a pale tint inside its ink line).
static func set_all(node: Node, what: StringName, value: float) -> void:
	if node is GeometryInstance3D:
		if what == &"veil":
			_veil(node, value)
		(node as GeometryInstance3D).set_instance_shader_parameter(what, value)
	for c in node.get_children():
		set_all(c, what, value)


## Swaps a node's material for the see-through one, or back. A material cannot be solid and see-through at once,
## so the veil is three passes of its own: depth, then tint, then the ink line.
## shortcut: a veiled cloth or soft shape stops waving, and a veiled node casts no shadow; fine for a house.
static func _veil(g: GeometryInstance3D, value: float) -> void:
	if value <= 0.0:
		if g.has_meta("unveiled"):
			g.material_override = g.get_meta("unveiled")[0]
			g.remove_meta("unveiled")
		return
	if g.has_meta("unveiled"):
		return
	var was: Material = g.material_override
	if was == null and g is MeshInstance3D and (g as MeshInstance3D).mesh != null and (g as MeshInstance3D).mesh.get_surface_count() > 0:
		was = (g as MeshInstance3D).get_active_material(0)
	if was is ShaderMaterial and (was as ShaderMaterial).shader.resource_path.get_file() in ["stack.gdshader", "props_wisps.gdshader"]:
		return                                  # its mesh is only the box it is painted in: the tint would show that box
	var colour := WALL
	var hull: ShaderMaterial = null
	if was is ShaderMaterial:
		var base = (was as ShaderMaterial).get_shader_parameter("base")
		if base is Color:
			colour = base
		hull = was.next_pass as ShaderMaterial
	var own: Shader = null                      # a shader that draws its own ink lines (the town's walls and tops)
	if was is ShaderMaterial and (was as ShaderMaterial).shader.code.contains(_INKED):
		own = (was as ShaderMaterial).shader
	var key := "%s %s %s" % [colour.to_html(), hull.get_instance_id() if hull != null else 0, own.get_instance_id() if own != null else 0]
	if not _veils.has(key):
		var depth := ShaderMaterial.new()
		depth.shader = preload("res://look/shaders/veil_depth.gdshader")
		depth.render_priority = 20       # after everything else, so what is behind is already drawn
		var tint := ShaderMaterial.new()
		tint.shader = preload("res://look/shaders/veil_tint.gdshader")
		tint.render_priority = 21
		tint.set_shader_parameter("tint", colour.lerp(PAPER, 0.5))
		if own != null:                        # the same shader, turned pale: its ink lines and cream edges stay
			var pale := Shader.new()
			pale.code = own.code.replace("render_mode ", "render_mode unshaded, depth_draw_never, ") \
				.replace("void vertex()", "instance uniform float veil : instance_index(2) = 0.0;\nvoid vertex()") \
				.replace(_INKED, "ALBEDO = mix(mix(col, cream, mix(0.5, 1.0, cream_on)), ink, clamp(mark, 0.0, 1.0));\n\tALPHA = mix(1.0, max(0.33, max(mark, cream_on)), veil);")
			tint.shader = pale
		depth.next_pass = tint
		if hull != null and hull.get_shader_parameter("px") != null:
			var line := ShaderMaterial.new()
			line.shader = preload("res://look/shaders/hull_veil.gdshader")
			line.render_priority = 22
			for name: String in ["px", "mode", "tall", "lift", "ink"]:
				line.set_shader_parameter(name, hull.get_shader_parameter(name))
			tint.next_pass = line
		_veils[key] = depth
	g.set_meta("unveiled", [g.material_override])
	g.material_override = _veils[key]


## Forgets every shared material and mesh. Call it before quitting a test so nothing is left behind.
static func clear() -> void:
	_mats.clear()
	_hulls.clear()
	_veils.clear()
	_all.clear()
	_meshes.clear()
	_seas.clear()
	_skies.clear()
	_grade = "noon"
	_freeze = 0.0
