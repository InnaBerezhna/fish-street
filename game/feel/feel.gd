extends Node
## The small and medium tiers of features/feel/design.md: camera shake, hit-stop, the effects and the flash switch.
## The one owner of Engine.time_scale outside a cut-scene. The calls are in README.md beside this file.

const Fx := preload("res://look/fx/fx.gd")

const DECAY := 1.2           # shake per second, real time
const LONGEST := 0.15        # seconds, the longest hit-stop, extensions included
const SLOW := 0.05           # the time scale during a stop, as the fight had it
const REACH := 0.4           # [ASSUMPTION] metres of offset at shake 1.0; the note gives no distance
const LANDING := 0.5         # [ASSUMPTION] a fall no higher than this is a step, as main.gd has it
const POP := 0.18            # number pop, seconds

# [shake, hit-stop seconds]. [ASSUMPTION] where each sits inside its tier's range; a dog flat gets the top of medium.
const SMALL := [0.1, 0.0]
const HIT := [0.3, 0.04]
const BACK := [0.4, 0.05]
const TOP := [0.5, 0.06]
const BITE := [0.3, 0.04]

var offset := Vector3.ZERO   # add to the camera's target
var kick := 0.0              # add to the zoom; only the large tier zooms, so it stays 0 here
var trauma := 0.0            # the shake now, on the note's 0 to 1 scale
static var shake := 0.7      # the player's strength; the three settings are kept through a new game
static var flashing := false # "reduce flashing" is on
static var motion := false   # "reduce camera motion" is on

var _start := 0              # msec at which the running stop began; 0 means no stop
var _end := 0
var _last := Time.get_ticks_msec()


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	calm()


func hit(where: Vector3, _dealt: int, result: String, _chain := 0) -> void:
	_fx(Fx.hit(self, where, result != "hit"))
	_play({"back": BACK, "flat": TOP}.get(result, HIT))


func stomp(where: Vector3, dealt: int) -> void:
	hit(where, dealt, "flat")


func land(where: Vector3, fallen: float) -> void:
	if fallen <= LANDING:
		return
	_fx(Fx.land(self, where, fallen))
	_play(HIT)


func hurt(where: Vector3) -> void:
	_fx(Fx.hurt(self, where))
	_play(BITE)


## A death is large tier, which is not built: it only clears the bite's stop, so the card does not open slowed.
func death() -> void:
	calm()


func again(_chain: int) -> void:
	_play(TOP)


## A mark, a chip, a small fish: the small tier.
func small() -> void:
	_play(SMALL)


## The white frame of a hit, unless "reduce flashing" is on. `animal` is a look/animals node.
func flash(animal: Node, seconds := 0.12) -> void:
	if not flashing:
		animal.flash(seconds)


## A number pops in, overshooting.
func pop(label: Control) -> void:
	label.pivot_offset = label.size * 0.5
	label.create_tween().set_ignore_time_scale(true).tween_property(label, "scale", Vector2.ONE, POP) \
		.from(Vector2.ONE * 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_option(what: String, value: float) -> void:
	match what:
		"shake": shake = clampf(value, 0.0, 1.0)
		"flashing": flashing = value > 0.5
		"motion": motion = value > 0.5
	_aim()


## Seconds left of the running stop.
func stop_left() -> float:
	return maxf(0.0, (_end - Time.get_ticks_msec()) / 1000.0) if _start > 0 else 0.0


## Everything back at once: a new morning, a cut-scene.
func calm() -> void:
	if _start > 0:
		Engine.time_scale = 1.0
	_start = 0
	trauma = 0.0
	offset = Vector3.ZERO


func _fx(effect: Node) -> void:
	effect.process_mode = Node.PROCESS_MODE_PAUSABLE      # this node runs through a pause, an effect does not


func _play(tier: Array) -> void:
	trauma = maxf(trauma, tier[0])
	_aim()
	if tier[1] <= 0.0:
		return
	var now := Time.get_ticks_msec()
	if _start == 0:
		_start = now
		_end = now
		Engine.time_scale = SLOW
	_end = mini(maxi(_end, now + roundi(tier[1] * 1000.0)), _start + roundi(LONGEST * 1000.0))


func _aim() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var reach := 0.0 if motion else trauma * shake * REACH
	offset = Vector3(sin(t * 47.0), sin(t * 61.0 + 1.0), 0.0) * reach


# Real time, so a stop does not slow the shake or itself.
func _process(_dt: float) -> void:
	var now := Time.get_ticks_msec()
	var passed := now - _last
	_last = now
	if get_tree().paused:                  # the stop waits and ends after the pause
		if _start > 0:
			_start += passed
			_end += passed
		return
	trauma = maxf(0.0, trauma - DECAY * passed / 1000.0)
	_aim()
	if _start > 0 and now >= _end:
		_start = 0
		Engine.time_scale = 1.0
