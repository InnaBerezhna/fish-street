extends Node3D
## A pigeon, a crow or a gull, built in code as flat sticker art: flat colour and one ink line.
##     const Bird := preload("res://look/animals/bird.gd")
##     var pigeon := Bird.make("pigeon")      # or "crow", or "gull"
##     wire.add_child(pigeon)                 # its origin is at its feet; turn the node to face it somewhere
##     pigeon.state = "startle"               # perch, peck, startle, fly, circle, dive
## What the player does with it: pigeons sit on narrow places and burst up when a running cat comes within two
## tiles, which throws the cat and calls the dogs below, so the player sneaks past or flushes them on purpose.
## A crow circles over a roof and dives at a cat that stays in the open, so the player keeps moving.
## The bird only draws itself. The game decides when it is startled. In "startle" the picture flies up and away
## by itself while the node stays where it is, and `flown` tells the game when it is gone. In "circle" the
## picture flies a ring around the node; over() says where it is, for the ring shadow on the roof below.

const Look := preload("res://look/look.gd")
const Spring := preload("res://look/anim/spring.gd")

const KINDS: Array[String] = ["pigeon", "crow", "gull"]
const LOOKS := {             # colours sampled from the chosen sheet; "size" scales the whole bird, a pigeon being 0.3 m tall
	"pigeon": {"coat": Color("777886"), "belly": Color("c0b8c1"), "band": Look.TEAL, "wing": Color("c0b8c1"), "bar": Color("666a7f"), "tail": Color("5f6078"), "beak": Look.EAR, "legs": Look.EAR, "eye": Look.MARIGOLD, "size": 1.0, "beak_long": 0.045, "beak_thick": 0.032},
	"crow": {"coat": Color("353f53"), "belly": Color("353f53"), "band": Color("353f53"), "wing": Color("293348"), "bar": Color("293348"), "tail": Color("293348"), "beak": Color("5f6078"), "legs": Look.INK, "eye": Look.MARIGOLD, "size": 1.4, "beak_long": 0.085, "beak_thick": 0.05},
	"gull": {"coat": Look.PAPER, "belly": Look.PAPER, "band": Look.PAPER, "wing": Color("88899d"), "bar": Color("88899d"), "tail": Color("88899d"), "beak": Look.MARIGOLD, "legs": Look.MARIGOLD, "eye": Look.MARIGOLD, "size": 1.5, "beak_long": 0.08, "beak_thick": 0.04},
}
const STATES: Array[String] = ["perch", "peck", "startle", "fly", "circle", "dive"]

signal flown                       # a startled bird has left the screen's attention; the game may free it or bring it back with "perch"

var kind := "pigeon"
var state := "perch": set = set_state
var circle_radius := 3.0           # the ring a circling crow flies, in metres
var circle_height := 5.0
var away := Vector3(0.6, 0.0, -1.0)   # which way a startled bird leaves, in its own space

var _rig: Node3D
var _body: Node3D
var _head: Node3D
var _head_mat: ShaderMaterial
var _wings: Array[Node3D] = []
var _legs: Node3D
var _clock := 0.0
var _since := 0.0                  # seconds in this state
var _held := false
var _gone := false
var _squash := Spring.new(5.0, 0.35)
var _seed := 0.0


static func make(bird_kind := "pigeon") -> Node3D:
	var b: Node3D = new()
	b.kind = bird_kind
	b.name = bird_kind.capitalize()
	b._build()
	return b


func _build() -> void:
	var l: Dictionary = LOOKS[kind]
	var coat: Color = l["coat"]
	var tall: float = 0.3 * float(l["size"])
	# Body, head and beak share one outline: their colour counts as nearer than their lines. The wings lie over them with their own line.
	var one := {"flat": true, "tall": tall, "lift": 0.06, "line_lift": 0.0}
	var over := {"flat": true, "tall": tall, "lift": 0.12, "line_lift": 0.09}
	_rig = Node3D.new()
	_rig.scale = Vector3.ONE * float(l["size"])
	add_child(_rig)
	_body = Node3D.new()
	_body.position = Vector3(0, 0.13, 0)
	_rig.add_child(_body)
	Look.ball(_body, Vector3(0.25, 0.17, 0.17), Vector3.ZERO, coat, one.merged({"colour2": l["belly"], "colour3": l["band"],
		"blots": [[Vector3(-0.05, -0.3, 0.0), Vector3(0.5, 0.3, 0.6)], [Vector3(0.36, 0.2, 0.0), Vector3(0.16, 0.2, 0.6), 1]], "rot": Vector3(0, 0, 0.3)}))
	Look.ball(_body, Vector3(0.16, 0.035, 0.1), Vector3(-0.15, -0.045, 0), l["tail"], {"flat": true, "tall": tall, "rot": Vector3(0, 0, 0.3)})
	_head = Node3D.new()
	_head.position = Vector3(0.085, 0.09, 0)
	_body.add_child(_head)
	var mean: bool = kind != "pigeon"                 # the crow and the gull look cross
	_head_mat = Look.flat(coat, one.merged({"face": {"eye_pos": Vector3(0.2, 0.1, 0.34), "eye_r": 0.13, "eye_ring": 0.05, "eye_colour": l["eye"], "pupil": Vector2(0.5, 0.5), "cross_eyed": 0.3,
		"lid_top": 0.3 if mean else 0.0, "lid_slant": 0.9 if mean else 0.0, "nose": Vector2(0.0, -9.0)}}))
	var ball := Look.ball(_head, Vector3.ONE * 0.115, Vector3.ZERO, coat, one)
	ball.material_override = _head_mat
	var bl: float = l["beak_long"]
	Look.cone(_head, Vector3(float(l["beak_thick"]), bl, float(l["beak_thick"])), Vector3(0.045 + bl * 0.5, -0.008, 0), l["beak"], one.merged({"rot": Vector3(0, 0, -PI * 0.5)}))
	for s: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.position = Vector3(0.0, 0.04, s * 0.055)
		_body.add_child(wing)
		var feathers := MeshInstance3D.new()
		feathers.mesh = _wing_mesh(s)
		feathers.material_override = Look.flat(l["wing"], over.merged({"colour2": l["bar"],
			"blots": [[Vector3(-0.03, 0.0, s * 0.15), Vector3(0.3, 0.1, 0.011)], [Vector3(-0.03, 0.0, s * 0.19), Vector3(0.3, 0.1, 0.011)]]}))
		wing.add_child(feathers)
		_wings.append(wing)
	_legs = Node3D.new()
	_rig.add_child(_legs)
	for s: float in [-1.0, 1.0]:
		Look.bar(_legs, Vector3(0.0, 0.0, s * 0.03), Vector3(0.0, 0.07, s * 0.03), 0.014, l["legs"], {"flat": true, "line": 0.0})
		Look.ball(_legs, Vector3(0.05, 0.016, 0.03), Vector3(0.012, 0.008, s * 0.03), l["legs"], {"flat": true, "line": 0.0})       # a foot: a small flat toe pad
	_no_cast(self)
	_seed = float(get_instance_id() % 97)
	_pose(0.0)


# A wing: its root at the origin, its tip out to the side `s`, swept back, with a feathered back edge.
static func _wing_mesh(s: float) -> ArrayMesh:
	return Look.blob(func(d: Vector3) -> Vector3:
		var t := (d.y + 1.0) * 0.5
		var r := Vector2(d.x, d.z)
		if r.length() < 0.0001:
			return Vector3(-0.09 * t * t, 0, s * t * 0.26)
		r = r.normalized()
		var chord := 0.17 * pow(1.0 - t, 0.45) * smoothstep(-0.15, 0.12, t)
		chord *= 1.0 + 0.16 * maxf(-r.y, 0.0) * absf(sin(t * 4.0 * PI))       # four feather ends along the back edge
		return Vector3(r.y * chord * 0.5 - 0.09 * t * t, s * r.x * 0.012, s * t * 0.26), "wing %s" % s, 48, 40)


func _no_cast(n: Node) -> void:                       # a flat bird casts no sun shadow; the game draws a ring under a circling crow
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_no_cast(c)


func set_state(to: String) -> void:
	if to == state:
		return
	if to == "startle":
		_squash.kick(0.35)                         # it stretches as it leaps off
	elif (state == "fly" or state == "circle" or state == "startle") and (to == "perch" or to == "peck"):
		_squash.kick(-0.3)                         # it squashes as it sets down
	state = to
	_since = 0.0
	_gone = false
	visible = true


## Holds one state still at one moment, `seconds` into it, for a picture.
func hold(what: String, seconds := 0.3) -> void:
	state = what
	_held = true
	_since = seconds
	_clock = seconds
	_pose(0.0)


## Where the bird's picture is now, in the world. A circling crow's ring shadow goes on the roof under this point.
func over() -> Vector3:
	return _rig.global_position


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam != null:                                  # seen from the side, only the near eye is drawn, as on a sticker
		var to_cam := (_head.global_basis.inverse() * (cam.global_position - _head.global_position)).normalized()
		var a := absf(atan2(to_cam.z, to_cam.x))
		_head_mat.set_shader_parameter("eye_far", -signf(to_cam.z))
		_head_mat.set_shader_parameter("eye_narrow", clampf((0.46 - 0.2 * sin(a) - 0.34 * cos(a)) / 0.18, 0.0, 1.0))
	if _held or _gone:
		return
	_clock += delta
	_since += delta
	_pose(delta)
	if state == "startle" and _since > 1.3:
		_gone = true
		visible = false
		flown.emit()


func _pose(delta: float) -> void:
	var t := _since
	var c := _clock + _seed
	var squash := 1.0 + _squash.advance(delta)
	var at := Vector3.ZERO
	var pitch := 0.0
	var bank := 0.0
	var turn := 0.0
	var wing := 1.35                               # folded: the wings hang down along the body
	var span := 0.55
	var head := Vector3(0.085, 0.09, 0)
	var head_turn := 0.0
	match state:
		"perch":
			head_turn = 0.7 * signf(sin(c * 0.9)) * smoothstep(0.75, 0.95, absf(sin(c * 0.9)))     # it looks left, then right, in quick turns
			head.y += 0.004 * sin(c * 2.0)
		"peck":
			var down := smoothstep(0.55, 0.9, fposmod(c * 1.6, 1.0)) * smoothstep(1.0, 0.92, fposmod(c * 1.6, 1.0))
			pitch = -0.7 * down
			head += Vector3(0.03, -0.05, 0) * down
		"startle":
			var k := minf(t / 1.3, 1.0)
			at = away.normalized() * (4.0 * k * k) + Vector3(0, 3.2 * k * (2.0 - k) + 0.3 * k, 0)
			pitch = 0.5 * (1.0 - k)
			turn = atan2(-away.z, away.x) * smoothstep(0.0, 0.3, k)
			wing = -0.35 + 1.0 * sin(c * 34.0)
			span = 1.0
		"fly":
			wing = -0.25 + 0.85 * sin(c * 16.0)
			span = 1.0
			at.y = 0.04 * sin(c * 16.0 + 1.5)
		"circle":
			var a := c * 0.8
			at = Vector3(cos(a), 0, -sin(a)) * circle_radius + Vector3(0, circle_height, 0)
			turn = a + PI * 0.5
			bank = -0.35
			wing = -0.12 + 0.1 * sin(c * 3.0)        # it glides, with a slow beat now and then
			span = 1.0
		"dive":
			pitch = -0.95
			wing = 0.5
			span = 0.75
	_rig.position = at
	_rig.rotation = Vector3(bank, turn, 0)
	_body.rotation.z = pitch
	_body.scale = Vector3(1.0 / sqrt(squash), squash, 1.0 / sqrt(squash))
	_head.position = head
	_head.rotation.y = head_turn
	_head.scale = Vector3.ONE / _body.scale * (1.0 + (squash - 1.0) * 0.35)        # the head squashes a third as much as the body
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_wings[i].rotation.x = s * wing
		_wings[i].scale = Vector3(1, 1, span)
	_legs.visible = state == "perch" or state == "peck"
