extends Node3D
## A thing to pick up. Three marigold ticks throb above it: the same sign on every pickup, so the player
## learns it once.

var ticks: Node3D
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	if ticks != null:
		ticks.scale = Vector3.ONE * (1.0 + 0.22 * sin(_t * 6.0))
