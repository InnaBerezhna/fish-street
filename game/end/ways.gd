extends Node3D
## The three ways out of town: their faded numbers, and what passes each. See README.md.

const M := preload("res://levels/metrics.gd")
const Marks := preload("res://look/marks/marks.gd")
const TownScript := preload("res://levels/town.gd")

const NEAR := 20.0       # [ASSUMPTION] how far a way reaches for nearest(): past the last day's dogs before the wall, the furthest at 15.5
const FLOAT := 2.0       # [ASSUMPTION] a number's middle is this high over its ground
const CLOTH_EDGE := 0.4  # the wind-up may carry him this far off the cloth before he takes off

signal tried(way: String, passed: bool, reached: float, needed: float)
signal out(way: String)

var where := {}          # "road" | "wall" | "shutter" -> Vector3
var needs := {}          # "road" | "wall" | "shutter" -> the number it wears

var _town: TownScript
var _cat: CharacterBody3D
var _awning: Dictionary  # the last awning's row
var _shutter: Rect2      # the shutter's tiles, x and z
var _rising := false     # he took off from the last awning and still goes up
var _peak := 0.0
var _gone := false       # Tux is through a way: out is sent once


## `_pack` is not read: the road wears the last leader's number, and until the last day the pack's leader is another dog.
func start(town: TownScript, cat: CharacterBody3D, _pack: Node3D) -> void:
	for number: Node in get_children():
		number.free()                                   # at once: the new ones take their names
	_town = town
	_cat = cat
	_rising = false
	_gone = false
	for row: Dictionary in town.things_of(["way_out"]):
		where[row.tag] = Vector3(row.x + 0.5, row.y, row.z + 0.5)
	var wall: Vector3 = where.wall
	var cloths := town.things_of(["awning"]).filter(func(a: Dictionary) -> bool: return absf(a.x - wall.x) <= 4.0 and absf(a.z - wall.z) <= 4.0)
	cloths.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y > b.y)
	_awning = cloths[0]
	var door := Vector2i(floori(where.shutter.x), floori(where.shutter.z))
	var weight := town.gate_weight(town.idx(door.x, door.y))
	var wide := 1
	while town.gate_weight(town.idx(door.x + wide, door.y)) == weight:      # the gate beside it wears another weight
		wide += 1
	_shutter = Rect2(door.x, door.y, wide, 1)
	where.shutter.x = _shutter.get_center().x
	needs = {"road": M.LAST_LEADER, "wall": int(wall.y - _awning.y), "shutter": weight}
	for way: String in where:
		var number := Marks.way_number(self, needs[way])
		number.name = way
		number.position = where[way] + Vector3.UP * FLOAT
	# [ASSUMPTION] the wall's top is above the screen from the sand, so its number hangs over the last awning's height
	get_node("wall").position.y = _awning.y + FLOAT
	if not cat.jumped.is_connected(_took_off):
		cat.jumped.connect(_took_off)


## The way out a place belongs to, over the ground, or "" when none is within `reach`. INF always names one.
func nearest(at: Vector3, reach := NEAR) -> String:
	var best := ""
	for way: String in where:
		var far := Vector2(at.x - where[way].x, at.z - where[way].z).length()
		if far <= reach:
			reach = far
			best = way
	return best


func at_shutter(at: Vector3) -> bool:
	var p := Vector2(at.x, at.z)
	return absf(at.y - where.shutter.y) < 1.0 and p.distance_to(p.clamp(_shutter.position, _shutter.end)) <= M.CLAW_REACH


func try_shutter(push: int) -> bool:
	return _try("shutter", push)


## The last leader went flat on the road.
func leader_flat() -> void:
	_try("road", needs.road)


func _try(way: String, reached: float) -> bool:
	var passed: bool = reached >= needs[way]            # a tie passes
	tried.emit(way, passed, reached, float(needs[way]))
	if passed:
		_leave(way)
	return passed


func _leave(way: String) -> void:
	if not _gone:
		_gone = true
		out.emit(way)


func _took_off() -> void:
	var cloth := Rect2(_awning.x, _awning.z, _awning.w, _awning.d).grow(CLOTH_EDGE)
	_rising = cloth.has_point(Vector2(_cat.position.x, _cat.position.z)) and absf(_cat.position.y - _awning.y) < 0.3
	_peak = _cat.position.y


func _physics_process(dt: float) -> void:
	if not is_instance_valid(_cat):
		return
	if _rising:
		_peak = maxf(_peak, _cat.position.y)
		if _cat.velocity.y <= 0.0:
			_rising = false
			var rise: float = _peak - _awning.y
			rise = snappedf(rise + sqrt(2.0 * M.G * maxf(rise, 0.0)) * dt * 0.5, 0.1)      # the physics step loses this much of a rise: a throw of 9 stops at 8.9
			if rise > M.JUMP_H:                             # a plain jump off the cloth is no try
				_try("wall", rise)
	# a big Leap reaches the top from the lower awning too
	elif _cat.is_on_floor() and _cat.position.y > where.wall.y - 0.5 \
			and _town.block_name(_town.idx(floori(_cat.position.x), floori(_cat.position.z))) == "seawall":
		_leave("wall")
