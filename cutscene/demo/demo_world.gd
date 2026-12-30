extends "res://cutscene/world.gd"
## The demo's answer to what a cut-scene asks of the game: it hands every question on to the demo stage.

const Stage := preload("res://cutscene/demo/stage.gd")

var stage: Stage
var day_target := Vector3(87.6, 8.0, 15.5)      # the porch: the roof above it and the lane below are both in the frame


func actor(n: String) -> Node3D:
	return stage.actors.get(n)


func mark(n: String) -> Variant:
	return Stage.MARKS.get(n)


func solids() -> Array[AABB]:
	return stage.solids


func game_camera() -> Camera3D:
	return stage.game_cam


func day_pose() -> Dictionary:
	var look := day_target + Vector3(0, 1.5, 0)
	return {"at": look + Vector3(0, 11.24, 21.54), "look": look, "fov": 40.0}


func dial(n: String) -> float:
	return stage.dials.get(n, 0.0)


func set_dial(n: String, v: float) -> void:
	stage.set_dial(n, v)


func number(key: String, at: Vector3, value: int, pale: float, shown: float) -> void:
	stage.number(key, at, value, pale, shown)
