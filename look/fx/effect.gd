extends MultiMeshInstance3D
## One short effect: a handful of flat shapes that fly, grow, wear away and are gone. The builders in
## fx.gd make it; nothing else needs to. Every shape follows a fixed path, so the effect looks the same at
## any frame rate, can be held at any age for a picture with seek(), and frees itself when its life is over.

class Bit:
	var shape := 0                 # 0 puff, 1 shard, 2 star, 3 streak, 4 splat, 5 ring
	var mode := 0                  # 0 faces the camera, 1 a streak along `axis`, 2 flat on the ground
	var from := Vector3.ZERO
	var go := Vector3.ZERO         # how far it travels in all
	var axis := Vector3.RIGHT
	var size0 := Vector2.ONE
	var size1 := Vector2.ONE
	var t0 := 0.0
	var t1 := 0.3
	var grow := 0.0                # seconds it takes to travel and grow; 0 means its whole life
	var fade_from := 0.7           # the share of its life after which it wears away
	var roll := 0.0
	var pop := false               # it starts with an overshoot
	var seed := 0.0

const GONE := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)

var bits: Array[Bit] = []
var age := 0.0
var life := 0.0                 # the last bit()'s end
var _colours := PackedColorArray()


func bit(shape: int, mode: int, from: Vector3, go: Vector3, size0: Vector2, size1: Vector2, t0: float, t1: float, colour: Color, line := true) -> Bit:
	var b := Bit.new()
	b.shape = shape
	b.mode = mode
	b.from = from
	b.go = go
	b.size0 = size0
	b.size1 = size1
	b.t0 = t0
	b.t1 = t1
	bits.append(b)
	_colours.append(Color(colour.r, colour.g, colour.b, 1.0 if line else 0.0))
	life = maxf(life, t1)
	return b


## Call once after the last bit(). `hold` at or above 0 freezes the effect at that age, for a picture.
func play(mesh: Mesh, material: Material, hold := -1.0) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = bits.size()
	for i in bits.size():
		mm.set_instance_color(i, _colours[i])
	multimesh = mm
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 4.0
	top_level = true
	process_mode = Node.PROCESS_MODE_PAUSABLE
	if hold >= 0.0:
		seek(hold)
	else:
		_pose()


## Holds the effect at `seconds` of age. It then neither moves nor frees itself.
func seek(seconds: float) -> void:
	age = seconds
	set_process(false)
	_pose()


func _process(delta: float) -> void:
	age += delta                   # game time: the effect holds still during a hit-stop, like everything else
	if age >= life:
		queue_free()
	else:
		_pose()


func _pose() -> void:
	for i in bits.size():
		var b := bits[i]
		var u := (age - b.t0) / (b.t1 - b.t0)
		if u < 0.0 or u >= 1.0:
			multimesh.set_instance_transform(i, GONE)
			continue
		var g := u if b.grow <= 0.0 else minf((age - b.t0) / b.grow, 1.0)
		var e := 1.0 - (1.0 - g) * (1.0 - g) * (1.0 - g)                # everything eases out
		var s := b.size0.lerp(b.size1, e)
		if b.pop:
			var x := minf(u * 5.0, 1.0) - 1.0
			s *= 1.0 + 2.70158 * x * x * x + 1.70158 * x * x              # shoots past its size and settles
		var basis: Basis
		var c := cos(b.roll)
		var n := sin(b.roll)
		if b.mode == 0:
			basis = Basis(Vector3(c, n, 0.0) * s.x, Vector3(-n, c, 0.0) * s.y, Vector3.BACK)
		elif b.mode == 1:
			basis = Basis(b.axis * s.x, Vector3(0.0, s.y, 0.0), Vector3.BACK)
		else:
			basis = Basis(Vector3(c, 0.0, n) * s.x, Vector3(n, 0.0, -c) * s.y, Vector3.UP)
		multimesh.set_instance_transform(i, Transform3D(basis, b.from + b.go * e))
		multimesh.set_instance_custom_data(i, Color(b.shape, smoothstep(b.fade_from, 1.0, u), b.mode, b.seed))
