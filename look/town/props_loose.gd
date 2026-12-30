extends Node3D
## A loose thing (a pot, a can) or a clump that rustles (tall weeds). Everything drawn hangs under `tilt`,
## which rocks about the thing's foot on a spring. Call nudge() when a cat bats it, lands beside it or pushes
## through it. The rocking is for the eye only: the game itself moves and drops the thing.

const Spring := preload("res://look/anim/spring.gd")

var tilt := Node3D.new()
var rest := 0.09                 # how crooked it sits, in radians
var idle := 0.05                 # how far it rocks by itself now and then (0 never)
var _rock := Spring.new(3.0, 0.14)
var _axis := Vector3.BACK
var _wait := 2.0


func _init() -> void:
	add_child(tilt)
	tilt.rotation.z = rest


## Rocks it. `strength` 1 is a cat's paw. `from` is where the push came from, in world space; leave it out and
## the thing rocks the way it already leans.
func nudge(strength := 1.0, from := Vector3.INF) -> void:
	if from != Vector3.INF and is_inside_tree():
		var d := global_position - from
		d.y = 0.0
		if d.length() > 0.01:
			_axis = Vector3(d.z, 0.0, -d.x).normalized()          # tips away from the push
	_rock.kick(0.32 * strength)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:                                              # it rocks a little by itself now and then: that is how loose things show
		_wait = 5.0 + fmod(absf(position.x * 3.1 + position.z * 5.3), 4.0)
		if idle > 0.0:
			_rock.kick(idle)
	tilt.basis = Basis(_axis, rest + _rock.advance(delta))
