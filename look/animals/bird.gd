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
const Animal := preload("res://look/animals/animal.gd")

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
var _wings: Array[Node3D] = []     # spread, for the air
var _folded: Array[Node3D] = []    # laid along the sides, for a perch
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
	var ink := tall * 1.45                             # the line is as heavy for its size as the sheet's
	# Body, neck and head share one outline: their colour counts as nearer than their lines. Wings, tail and beak have their own.
	var one := {"flat": true, "tall": ink, "lift": 0.06, "line_lift": 0.0}
	var over := {"flat": true, "tall": ink, "lift": 0.12, "line_lift": 0.09}
	var paint := {"flat": true, "tall": ink, "line": 0.0, "lift": 0.14}
	var under := {"flat": true, "tall": ink}
	_rig = Node3D.new()
	_rig.scale = Vector3.ONE * float(l["size"])
	add_child(_rig)
	_body = Node3D.new()
	_body.position = Vector3(0, 0.148, 0)
	_rig.add_child(_body)
	Look.ball(_body, Vector3(0.25, 0.165, 0.17), Vector3.ZERO, coat, one.merged({"colour2": l["belly"],
		"blots": [[Vector3(0.1, -0.22, 0.0), Vector3(0.5, 0.36, 0.7)]], "rot": Vector3(0, 0, 0.42)}))
	Look.ball(_body, Vector3(0.12, 0.13, 0.13), Vector3(0.068, 0.045, 0), l["band"], one.merged({"rot": Vector3(0, 0, 0.5)}))     # the neck: teal on the pigeon
	# the tail: a wedge, and for the crow three feather ends
	_part(_body, [Vector3(-0.07, 0.005, 0), Vector3(-0.23, -0.055, 0), Vector3(-0.21, -0.095, 0), Vector3(-0.07, -0.07, 0)], 0.07, l["tail"], under, "tail")
	for i in 3:                                       # three feather ends, fanned; the crow's are longest
		var end := Vector3(-0.245 - (0.02 if kind == "crow" else 0.0) + 0.014 * i, -0.055 - 0.028 * i, 0)
		_part(_body, [Vector3(-0.12, -0.02 - 0.018 * i, 0), end, end + Vector3(0.028, -0.024, 0), Vector3(-0.12, -0.05 - 0.018 * i, 0)], 0.04, l["tail"], under, "tail%d" % i)
	_head = Node3D.new()
	_head.position = Vector3(0.085, 0.1, 0)
	_body.add_child(_head)
	var mean: bool = kind != "pigeon"                 # the crow and the gull look cross
	_head_mat = Look.flat(coat, one.merged({"face": {"eye_pos": Vector3(0.2, 0.1, 0.34), "eye_r": 0.16 if kind != "gull" else 0.11, "eye_ring": 0.045,
		"eye_colour": Look.INK if kind == "gull" else l["eye"], "pupil": Vector2(0.5, 0.56), "cross_eyed": 0.25,
		"lid_top": 0.3 if mean else 0.0, "lid_slant": 0.8 if mean else 0.0, "nose": Vector2(0.0, -9.0)}}))
	var ball := Look.ball(_head, Vector3.ONE * 0.128, Vector3.ZERO, coat, one)
	ball.material_override = _head_mat
	var beak: Color = l["beak"]
	match kind:
		"pigeon":
			_part(_head, [Vector3(0.05, 0.012, 0), Vector3(0.102, -0.012, 0), Vector3(0.092, -0.022, 0), Vector3(0.05, -0.028, 0)], 0.036, beak, over, "beak")
			Look.ball(_head, Vector3(0.028, 0.018, 0.03), Vector3(0.066, 0.008, 0), Look.PAPER, over)
		"crow":
			_part(_head, [Vector3(0.045, 0.03, 0), Vector3(0.11, 0.024, 0), Vector3(0.152, -0.014, 0), Vector3(0.14, -0.036, 0), Vector3(0.045, -0.032, 0)], 0.052, beak, over, "beak")
		"gull":
			_part(_head, [Vector3(0.05, 0.018, 0), Vector3(0.125, 0.012, 0), Vector3(0.15, -0.008, 0), Vector3(0.135, -0.02, 0), Vector3(0.05, -0.025, 0)], 0.04, beak, over, "beak")
			_part(_head, [Vector3(0.122, 0.002, 0), Vector3(0.153, -0.008, 0), Vector3(0.14, -0.032, 0)], 0.036, beak, over, "hook")
			for s: float in [-1.0, 1.0]:                  # the gull's flat brow
				Look.bar(_head, Vector3(0.058, 0.022, s * 0.022), Vector3(0.028, 0.038, s * 0.058), 0.012, Look.INK, paint)
	var wing_colour: Color = l["wing"]
	var tip: Color = l["bar"] if kind != "gull" else Color("5f6078")
	for s: float in [-1.0, 1.0]:
		# folded: a long drop along the side, its point over the tail
		var side := Node3D.new()
		side.position = Vector3(0, 0, s * 0.088)
		_body.add_child(side)
		_part(side, [Vector3(0.062, 0.032, 0), Vector3(-0.01, 0.052, 0), Vector3(-0.195, -0.048, 0), Vector3(-0.08, -0.07, 0), Vector3(0.035, -0.045, 0)], 0.028, wing_colour, over, "folded")
		match kind:
			"pigeon", "gull":                             # the dark flight feathers past the wing
				_part(side, [Vector3(-0.085, -0.012, s * 0.012), Vector3(-0.215, -0.058, s * 0.012), Vector3(-0.095, -0.066, s * 0.012)], 0.02, tip, over, "point")
			"crow":                                       # the sheen along its back
				Look.bar(side, Vector3(0.035, 0.028, s * 0.02), Vector3(-0.09, -0.012, s * 0.02), 0.01, Color("8a8fa8"), paint)
		if kind == "pigeon":                              # the two dark bars across its wing
			for x: float in [-0.035, -0.085]:
				Look.bar(side, Vector3(x + 0.028, 0.016 + x * 0.25, s * 0.022), Vector3(x - 0.01, -0.052 + x * 0.1, s * 0.022), 0.018, tip, paint)
		_folded.append(side)
		# spread: the arm of the wing, then what makes each bird: round scallops, fingers or a long point
		var wing := Node3D.new()
		wing.position = Vector3(0.0, 0.04, s * 0.055)
		_body.add_child(wing)
		var flat := func(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x, y, s * z)
		match kind:
			"pigeon":
				for i in 4:
					_part(wing, [flat.call(0.0, 0.1), flat.call(-0.02 - 0.035 * i, 0.3 - 0.035 * i), flat.call(-0.06 - 0.03 * i, 0.27 - 0.04 * i), flat.call(-0.06, 0.08)], 0.018, l["belly"] if i < 2 else wing_colour, over, "feather%d %s" % [i, s])
				_part(wing, [flat.call(0.03, 0.0), flat.call(0.07, 0.11), flat.call(-0.01, 0.2, 0.008), flat.call(-0.11, 0.09), flat.call(-0.045, 0.0)], 0.03, wing_colour, over, "arm %s" % s)
			"crow":
				for i in 5:
					_part(wing, [flat.call(0.02 - 0.03 * i, 0.14), flat.call(0.015 - 0.055 * i, 0.38 - 0.028 * i), flat.call(-0.025 - 0.052 * i, 0.365 - 0.03 * i), flat.call(-0.04 - 0.022 * i, 0.12)], 0.016, wing_colour, over, "feather%d %s" % [i, s])
				_part(wing, [flat.call(0.03, 0.0), flat.call(0.075, 0.12), flat.call(-0.01, 0.23, 0.008), flat.call(-0.12, 0.12), flat.call(-0.05, 0.0)], 0.032, wing_colour, over, "arm %s" % s)
			"gull":
				_part(wing, [flat.call(0.06, 0.16), flat.call(-0.08, 0.48), flat.call(-0.075, 0.32), flat.call(-0.05, 0.15)], 0.018, tip, over, "point %s" % s)
				_part(wing, [flat.call(0.035, 0.0), flat.call(0.075, 0.14), flat.call(0.0, 0.31, 0.008), flat.call(-0.075, 0.15), flat.call(-0.045, 0.0)], 0.03, wing_colour, over, "arm %s" % s)
		_wings.append(wing)
	_legs = Node3D.new()
	_rig.add_child(_legs)
	var legs: Color = l["legs"]
	for s: float in [-1.0, 1.0]:
		var x := 0.012 * s
		Look.bar(_legs, Vector3(x, 0.012, s * 0.034), Vector3(x - 0.012, 0.09, s * 0.034), 0.02, legs, under)
		var foot := Node3D.new()
		foot.position = Vector3(x, 0.0, s * 0.034)
		_legs.add_child(foot)
		if kind == "gull":                               # webbed
			Look.ball(foot, Vector3(0.08, 0.026, 0.055), Vector3(0.018, 0.012, 0), legs, under)
		else:                                            # toes
			for t: Array in [[0.052, 0.0, 0.0], [0.042, 0.022, 0.0], [-0.03, 0.0, 0.0]]:
				Look.bar(foot, Vector3(0, 0.012, 0), Vector3(t[0], 0.008, t[1]), 0.017, legs, under)
	_no_cast(self)
	_seed = float(get_instance_id() % 97)
	_pose(0.0)


# A flat rounded piece with the outline of `corners`: a feather, a beak, a tail.
func _part(parent: Node3D, corners: Array, thick: float, colour: Color, o: Dictionary, key: String) -> void:
	var m := MeshInstance3D.new()
	m.mesh = Animal._flap_mesh(corners, thick, "bird %s %s" % [kind, key])
	m.material_override = Look.flat(colour, o)
	parent.add_child(m)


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
			pitch = -0.75
			wing = -0.95                             # wings raised and swept hard back: an arrow head coming down
			span = 0.9
	_rig.position = at
	_rig.rotation = Vector3(bank, turn, 0)
	var perched := state == "perch" or state == "peck"
	_body.rotation.z = pitch
	_body.scale = Vector3(1.0 / sqrt(squash), squash, 1.0 / sqrt(squash))
	_head.position = head
	_head.rotation.y = head_turn
	_head.scale = Vector3.ONE / _body.scale * (1.0 + (squash - 1.0) * 0.35)        # the head squashes a third as much as the body
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_wings[i].rotation.x = s * wing
		_wings[i].scale = Vector3(1, 1, span)
		_wings[i].visible = not perched
		_wings[i].rotation.y = -s * 0.6 if state == "dive" else 0.0
		_folded[i].visible = perched
	_legs.visible = perched or state == "dive"
	_legs.position = Vector3(0.05, 0.035, 0) if state == "dive" else Vector3.ZERO      # a diving bird throws its feet forward
	_legs.rotation.z = 0.7 if state == "dive" else 0.0
