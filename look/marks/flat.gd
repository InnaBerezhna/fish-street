extends RefCounted
## A drawing board for marks: add flat shapes, then take them all as one mesh.
##     const Flat := preload("res://look/marks/flat.gd")
##     var f := Flat.new()                              # shapes lie on the ground: x across, y away from the camera
##     f.ring(Vector2.ZERO, 1.0, 1.2)
##     f.ground(parent, Look.CORAL)                     # one node, a few centimetres over the ground, no shadow
## A mark is one flat colour. Set `colour` before adding a shape to make it see-through (its alpha) or to give
## it a colour of its own; the tint of ground() multiplies it. Nothing here is filled with dots.
## Flat.new(true) makes shapes that stand up and face the camera side instead (x across, y up).
## Marks are not lit: they keep their colours at dusk and in the fight freeze, so they can always be read.

const Look := preload("res://look/look.gd")
const _SIGN := preload("res://look/marks/sign.gdshader")
const _MARK := preload("res://look/marks/mark.gdshader")
const FONT_PX := 64             # the size letters are drawn at before they are scaled into the world

static var _mats := {}

var upright := false
var colour := Color.WHITE       # the colour and the alpha of what is added next
var height := 0.0               # how high the next ground shapes lie, for a trail that climbs steps
var _v := PackedVector3Array()
var _uv := PackedVector2Array()
var _c := PackedColorArray()


func _init(stands := false) -> void:
	upright = stands


func _put(p: Vector2, uv := Vector2.ZERO) -> void:
	_v.append(Vector3(p.x, p.y, 0.0) if upright else Vector3(p.x, height, -p.y))
	_uv.append(uv)
	_c.append(colour)


func tri(a: Vector2, b: Vector2, c: Vector2) -> void:
	_put(a)
	_put(b)
	_put(c)


func quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	tri(a, b, c)
	tri(a, c, d)


## Four corners, the first two at one height and the last two at another: a piece of a band through the air.
func slope(a: Vector2, b: Vector2, low: float, c: Vector2, d: Vector2, high: float) -> void:
	for one: Array in [[a, low], [b, low], [c, high], [a, low], [c, high], [d, high]]:
		height = one[1]
		_put(one[0])


## A straight stroke from `a` to `b`, `w` wide.
func line(a: Vector2, b: Vector2, w: float) -> void:
	var n := (b - a).orthogonal().normalized() * w * 0.5
	quad(a + n, b + n, b - n, a - n)


## A stroke through all the points, with round joints and ends.
func path(points: PackedVector2Array, w: float, closed := false) -> void:
	var n := points.size()
	for i in (n if closed else n - 1):
		line(points[i], points[(i + 1) % n], w)
	for p in points:
		disc(p, w * 0.5, 8)


## A filled circle. `stretch` makes it an oval, taller than it is wide.
func disc(c: Vector2, r: float, n := 16, stretch := 1.0) -> void:
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		tri(c, c + Vector2(cos(a), sin(a) * stretch) * r, c + Vector2(cos(b), sin(b) * stretch) * r)


## A band between two radii, all the way round or from one angle to another.
func ring(c: Vector2, r0: float, r1: float, from := 0.0, to := TAU, n := 48) -> void:
	for i in n:
		var a := lerpf(from, to, float(i) / n)
		var b := lerpf(from, to, float(i + 1) / n)
		var da := Vector2(cos(a), sin(a))
		var db := Vector2(cos(b), sin(b))
		quad(c + da * r0, c + da * r1, c + db * r1, c + db * r0)


## A ring cut into `count` dashes. `gap` is the share of each step left empty.
func dashes(c: Vector2, r0: float, r1: float, count: int, gap := 0.4) -> void:
	for i in count:
		ring(c, r0, r1, TAU * i / count, TAU * (i + 1.0 - gap) / count, maxi(2, 96 / count))


## A filled shape with any outline that does not cross itself.
func poly(points: PackedVector2Array) -> void:
	var idx := Geometry2D.triangulate_polygon(points)
	for i in range(0, idx.size(), 3):
		tri(points[idx[i]], points[idx[i + 1]], points[idx[i + 2]])


## The outline of a star, to hand to poly() or path().
static func star(c: Vector2, r_out: float, r_in: float, points := 5, turn := PI * 0.5) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points * 2:
		var a := turn + PI * i / points
		out.append(c + Vector2(cos(a), sin(a)) * (r_out if i % 2 == 0 else r_in))
	return out


## A fan from the origin out to a row of points: what a dog sees.
func fan(points: PackedVector2Array) -> void:
	var far := 0.001
	for p in points:
		far = maxf(far, p.length())
	for i in points.size() - 1:
		_put(Vector2.ZERO)
		_put(points[i], Vector2(0.0, points[i].length() / far))
		_put(points[i + 1], Vector2(0.0, points[i + 1].length() / far))


## Everything added so far as one mesh. Pass a mesh to fill it again instead of making a new one.
func mesh(into: ArrayMesh = null) -> ArrayMesh:
	var m := into if into != null else ArrayMesh.new()
	m.clear_surfaces()
	if _v.is_empty():
		return m
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _v
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_COLOR] = _c
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


## The shapes as one node `lift` metres over the ground, tinted. A higher `layer` is drawn over a lower one.
func ground(parent: Node3D, tint := Color.WHITE, lift := 0.04, layer := 0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh()
	m.material_override = mat(tint, layer)
	m.position.y = lift
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m


## The shapes as one sign that always faces the camera and is never hidden, each shape in the colour it was added with.
func sign(parent: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh()
	if not _mats.has("sign"):
		var s := ShaderMaterial.new()
		s.shader = _SIGN
		s.render_priority = 4
		_mats["sign"] = s
	m.material_override = _mats["sign"]
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 3.0
	parent.add_child(m)
	return m


## The flat material of a mark, shared by every mark of that tint and layer.
static func mat(tint: Color, layer := 0) -> ShaderMaterial:
	var key := tint.to_html() + str(layer)
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = _MARK
		m.set_shader_parameter("tint", tint)
		m.render_priority = layer
		_mats[key] = m
	return _mats[key]


## Heavy letters or digits that float, face the camera and are never hidden. `cap` is the height of a capital
## letter in metres, `at` moves the text across and up in the plane of the sign, also in metres.
static func text(parent: Node3D, words: String, cap: float, tint: Color, at := Vector2.ZERO, outline := Look.INK, layer := 1) -> Label3D:
	var l := Label3D.new()
	var style = load("res://look/ui/style.gd")         # the one font of the game; without it Godot's own font is used
	if style != null:
		l.font = style.font()
	l.text = words
	l.font_size = FONT_PX
	l.outline_size = FONT_PX * 3 / 10
	l.pixel_size = cap / (FONT_PX * 0.72)
	l.modulate = tint
	l.outline_modulate = outline
	l.offset = at / l.pixel_size
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.outline_render_priority = layer * 2
	l.render_priority = layer * 2 + 1
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(l)
	return l


## Forgets the shared materials. Call it before quitting a test.
static func clear() -> void:
	_mats.clear()
