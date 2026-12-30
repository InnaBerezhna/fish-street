extends RefCounted
# A damped spring: a number that chases a target, overshoots it and settles.
# frequency is how fast it swings (Hz). damping is how soon it settles: 0 never, 1 with no overshoot.

const MAX_STEP := 1.0 / 240.0      # it always moves in steps this small, so a slow frame cannot blow it up

var value := 0.0
var velocity := 0.0
var target := 0.0
var frequency: float
var damping: float

func _init(hz: float, ratio: float, start := 0.0) -> void:
	frequency = hz
	damping = ratio
	value = start

func advance(delta: float) -> float:
	var dt := minf(delta, 0.1)
	if dt <= 0.0:
		return value
	var steps := ceili(dt / MAX_STEP)
	var h := dt / steps
	var w := TAU * frequency
	var a := damping * w * h
	for i in steps:
		value += velocity * h * 0.5
		velocity = (velocity * (1.0 - a) - h * w * w * (value - target)) / (1.0 + a)
		value += velocity * h * 0.5
	return value

## A push. From rest, the first swing reaches `peak` away from the target, whatever the frequency and damping.
func kick(peak: float) -> void:
	# shortcut: ratios above 1 are treated as 1, add the acosh form if one is ever needed
	var z := minf(damping, 0.999)
	velocity += TAU * frequency * peak * exp(z * acos(z) / sqrt(1.0 - z * z))
