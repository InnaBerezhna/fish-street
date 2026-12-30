extends Node3D
## The day's shut gates and what a paw does to them. See README.md for how the game calls it.

const M := preload("res://levels/metrics.gd")
const TownScript := preload("res://levels/town.gd")
const Ui := preload("res://look/ui/fight.gd")

const REACH := M.CLAW_REACH  # [ASSUMPTION] a paw on a gate reaches as far as a Claw, as at the shutter
const UP := 2.0              # [ASSUMPTION] a cat on a ledge or a roof beside the gate has no paw on it; a stair's slope still counts
const SWING := 0.5           # [ASSUMPTION] seconds the leaf takes to stand open
const SHAKE := 0.4           # [ASSUMPTION] seconds the refusal shakes, and
const READ := 1.4            # [ASSUMPTION] how long it can be read after that

signal opened(gate: Dictionary)

var _town: TownScript
var _shut: Array = []        # {gate, solid: [bodies], leaves: [the drawn Leaf nodes]}
var _all: Array = []         # the same, for every gate the day dealt shut
var _swings: Array = []      # tweens under way
var _layer := CanvasLayer.new()
var _chip: Control


func _ready() -> void:
	add_child(_layer)


## Every gate as the day was dealt. Call it before pack.start and cats.start: they read the town.
func start(town: TownScript, stage: Dictionary, dressed: Dictionary, solid_gates: Array) -> void:
	for t: Tween in _swings:
		t.kill()
	_swings = []
	if is_instance_valid(_chip):
		_chip.queue_free()
	_town = town
	_all = []
	for gate: Dictionary in stage.gates:
		if gate.open:
			continue
		var on := func(at: Vector3) -> bool: return town.idx(floori(at.x), floori(at.z)) in gate.tiles
		var one := {"gate": gate, "solid": solid_gates.filter(func(g: Node3D) -> bool: return on.call(g.position)), "leaves": []}
		for p: Node3D in dressed.gates:
			if on.call(p.transform * Vector3(0.5, 0, 0)):      # a drawn gate's origin is its post, half a tile in is over its own tiles
				one.leaves.append(p.get_node("Leaf"))
		for body: CollisionObject3D in one.solid:
			body.collision_layer = 1
		for leaf: Node3D in one.leaves:
			leaf.rotation.y = 0.0
		for i: int in gate.tiles:
			if town.cell[i] != TownScript.GATE:                # only what was opened: the cats' thread may be reading the town
				town.cell[i] = TownScript.GATE
		_all.append(one)
	_shut = _all.duplicate()


## The shut gate a paw reaches from here, as the deal made it, or {}.
func near(at: Vector3) -> Dictionary:
	return _near(at).get("gate", {})


## A paw on the gate. `push` is the highest Push among Tux and the cats beside him. {} when no shut gate is in reach.
func try(at: Vector3, push: int) -> Dictionary:
	var one := _near(at)
	if one.is_empty():
		return {}
	var needed := int(one.gate.weight)
	var passed := push >= needed                               # a tie passes
	if passed:
		_open(one, at)
	else:
		_refuse(one.solid[0], push, needed)
	return {"gate": one.gate, "opened": passed, "needed": needed}


func _near(at: Vector3) -> Dictionary:
	var best := {}
	var reach := REACH
	for one: Dictionary in _shut:
		for body: Node3D in one.solid:
			var size: Vector3 = body.get_child(0).shape.size
			var half := Vector2(size.x, size.z) / 2.0
			var p := Vector2(at.x - body.position.x, at.z - body.position.z)
			var far := p.distance_to(p.clamp(-half, half))
			if far <= reach and absf(at.y - body.position.y) < UP:
				reach = far
				best = one
	return best


func _open(one: Dictionary, at: Vector3) -> void:
	_shut.erase(one)
	for body: CollisionObject3D in one.solid:
		body.collision_layer = 0
	for i: int in one.gate.tiles:                              # as Deal.apply leaves an open gate
		_town.cell[i] = TownScript.STAIRS if _town.stair_dir[i] > 0 else TownScript.LANE
	for leaf: Node3D in one.leaves:                            # it turns on its post, away from the paw
		var side := signf((leaf.get_parent() as Node3D).to_local(at).z)
		var t := create_tween()
		t.tween_property(leaf, "rotation:y", PI / 2.0 * (side if side != 0.0 else 1.0), SWING).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_swings.append(t)
	Sound.play("gate_hinges", one.solid[0].global_position)
	opened.emit(one.gate)


## "2 on 6, not enough" over the gate, shaking.
func _refuse(body: Node3D, push: int, needed: int) -> void:
	Sound.play("dull_knock", body.global_position)
	if is_instance_valid(_chip):
		_chip.queue_free()
	var chip := Ui.PounceChip.new()
	_chip = chip
	_layer.add_child(chip)
	chip.set_pounce(push, needed, "not enough")
	chip.pin(get_viewport().get_camera_3d(), body, Vector3(0, 2.6, 0))
	var t := chip.create_tween()
	t.tween_method(func(v: float) -> void: chip.nudge.x = sin(v * 30.0) * 12.0 * (1.0 - v), 0.0, 1.0, SHAKE)
	t.tween_interval(READ)
	t.tween_callback(chip.queue_free)
