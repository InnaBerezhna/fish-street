extends Node
## The look layer of one animal. It watches a body that the game moves and turns what the body does into a few
## plain numbers (squash, lean, heading, a step cycle, tail angles, a pose, a face) that a skin draws.
## It never writes to the body: no position, no speed, no collider. Take it away and the game plays the same.
##
## The body can be any Node3D. If it is a CharacterBody3D its velocity and is_on_floor() are read. If the game
## moves plain nodes itself, call feed(velocity, on_floor) after each game step, or let the layer work both out
## from the node's position and the look-ahead ray.

const Spring := preload("res://look/anim/spring.gd")
const Probe := preload("res://look/anim/probe.gd")

signal took_off
signal landed(hit: float)          # 0 a soft step down, 1 a hard landing
signal braced                      # the ground is about to arrive
signal panicked                    # falling further than a normal hop, nothing below yet
signal squinted                    # about to run into a wall
signal plopped                     # rose from a flat puddle on spawn or respawn
signal fidgeted(kind: String)      # "tail", "look" or "stretch"
signal blinked(twice: bool)
signal stepped                     # a foot came down (twice per stride), for dust and sound
signal acted(action: String)       # a one-shot action began

var gravity := 48.0                # the falling gravity of the movement code, as a positive number (32 times 1.5 in this game)
var hop_height := 3.3              # a little more than a full jump; a fall longer than this is frightening
var hard_landing := 14.0           # the landing speed that gives the deepest squash
var stride := 0.9                  # ground covered by one full step cycle at a walk
var run_stride := 2.0              # ground covered by one gallop cycle at a full run: longer, or the legs would blur
var body_length := 0.9
var run_speed := 3.2               # faster than this is a run
var brace_time := 0.14             # how long before touchdown the legs reach for the ground
var look_seed := 7                 # the same seed gives the same blinks and fidgets
var sits := true                   # sits down after standing still for six seconds
var tail_rest: Array[float] = [0.95, 0.3, 0.3, 0.25, 0.2]

var body: Node3D                   # the body to watch
var ray := Callable()              # the look-ahead: see probe.gd. Without one, the layer cannot see the ground coming
var auto_heading := true           # turn to face the way the body moves

# ---- what the game may set ----
var state := ""                    # a lasting state: "", sneak, sit, asleep, alert, catnip, eat, back, flat, giveup, charge, chase
var carry := false                 # the big fish is in its mouth
var face_override := ""            # a face to show whatever else happens

# ---- what a skin reads ----
var squash := 1.0                  # 1 at rest, below 1 flat and wide, above 1 tall and thin
var feature_squash := 1.0          # the same for eyes and face, which squash about a third as much
var lean := 0.0                    # how far the top of the animal slides forward
var roll := 0.0                    # how far it leans into a turn, in radians
var pitch := 0.0                   # nose up (plus) or down (minus), in radians
var heading := 0.0                 # which way it looks: the angle of its nose around the up axis (0 looks along +x)
var arch := 0.0                    # the back curves up (plus) or sags (minus)
var phase := 0.0                   # the step cycle, 0 to 1. It advances with distance covered, never with time
var flail := 0.0                   # a fast clock that only runs during a panic
var clock := 0.0                   # a slow clock for breathing and wagging
var speed := 0.0
var airborne := false
var ground_gap := 0.0              # how far the feet are above the ground below (for the shadow)
var face := "calm"                 # calm, alert, squint, blink, focus, hiss, hurt, fright, sleep, catnip, ko
var pose := "stand"                # sit, stand, walk, run, sneak, crouch, land, jump, fall, brace, panic, or a state or an action
var action := ""                   # the one-shot action that is playing: pounce, claw, bat, yowl, bite, ram, hurt
var action_t := 0.0                # how far through it is, 0 to 1
var tail: Array[float] = [0.95, 0.3, 0.3, 0.25, 0.2]   # five angles, each piece measured from the one before
var ears: Array[float] = [0.0, 0.0]                    # each ear: plus is pricked forward, minus is laid back
var head := Vector2.ZERO           # how far the head lags behind where it should be
var last := ""                     # the name of the last reaction, for a read-out

var _stretch := Spring.new(3.5, 0.4, -0.7)      # starts flat: that is the plop
var _lean := Spring.new(2.5, 0.6)
var _roll := Spring.new(2.5, 0.6)
var _pitch := Spring.new(3.0, 0.7)
var _yaw := Spring.new(4.5, 0.85)
var _arch := Spring.new(3.0, 0.5)
var _head_x := Spring.new(4.0, 0.45)
var _head_y := Spring.new(4.0, 0.45)
var _ear: Array = [Spring.new(7.0, 0.3), Spring.new(6.2, 0.3)]    # the two ears never move in step
var _tail: Array = []
var _rng := RandomNumberGenerator.new()
var _first := true
var _was_airborne := false
var _v := Vector3.ZERO
var _last_v := Vector3.ZERO
var _last_pos := Vector3.ZERO
var _fed := 0.0
var _fed_v := Vector3.ZERO
var _fed_floor := true
var _face_dir := Vector3.ZERO
var _apex := 0.0
var _bracing := false
var _panicking := false
var _squint_left := 0.0
var _land_left := 0.0
var _still := 0.0
var _fidget_in := 2.5
var _look_left := 0.0
var _blink_in := 0.0
var _blink_left := 0.0
var _blink_second := false
var _act_left := 0.0
var _act_total := 1.0
var _step_half := 0
var _travel := 0.0

# ---- for galleries and cut scenes: hold a pose or an action still ----
var pose_override := ""


func _ready() -> void:
	_rng.seed = look_seed
	_blink_in = _rng.randf_range(2.0, 5.0)
	for i in 5:
		var s := Spring.new(lerpf(5.0, 2.5, i / 4.0), 0.35, tail_rest[i])   # slower toward the tip, so a kick runs down the tail as a wave
		s.target = tail_rest[i]
		_tail.append(s)


## Makes every spring slower for a heavy animal (2 for a big dog) or quicker for a small one (0.6 for a kitten).
func set_weight(w: float) -> void:
	var k := 1.0 / sqrt(w)
	_stretch.frequency = 3.5 * k
	_lean.frequency = 2.5 * k
	_roll.frequency = 2.5 * k
	_pitch.frequency = 3.0 * k
	_arch.frequency = 3.0 * k
	_head_x.frequency = 4.0 * k
	_head_y.frequency = 4.0 * k
	for i in _tail.size():
		var s: Spring = _tail[i]
		s.frequency = lerpf(5.0, 2.5, i / 4.0) * k


## For games that move plain nodes: tell the layer the body's velocity and whether it stands on something.
func feed(velocity: Vector3, on_floor: bool) -> void:
	_fed = 0.25
	_fed_v = velocity
	_fed_floor = on_floor


## Look this way until clear_facing() is called (a dog turning to face a cat in a fight).
func face_toward(direction: Vector3) -> void:
	_face_dir = Vector3(direction.x, 0.0, direction.z)


func clear_facing() -> void:
	_face_dir = Vector3.ZERO


## Sets the heading at once, with no turn (use it when the animal is placed).
func snap_heading(angle: float) -> void:
	_yaw.value = angle
	_yaw.target = angle
	_yaw.velocity = 0.0
	heading = angle


## Skips the plop: the animal starts standing at rest. For pictures and for animals that are already there.
func settle() -> void:
	_first = false
	_stretch.value = 0.0
	_stretch.velocity = 0.0
	if body != null:
		_last_pos = body.global_position


## Flatten to a puddle and spring back up. Call it on respawn.
func plop() -> void:
	_stretch.value = -0.7
	_stretch.velocity = 0.0
	last = "plop"
	plopped.emit()


## Plays a one-shot action: pounce, claw, bat, yowl, bite, ram or hurt. The layer adds the kicks that go with it.
func act(what: String, seconds := 0.0) -> void:
	var times := {"pounce": 0.45, "claw": 0.32, "bat": 0.3, "yowl": 0.8, "bite": 0.4, "ram": 0.5, "hurt": 0.45}
	action = what
	_act_total = seconds if seconds > 0.0 else float(times.get(what, 0.4))
	_act_left = _act_total
	action_t = 0.0
	match what:
		"claw", "bat":
			_lean.kick(0.08)
			_kick_tail(0.5)
		"yowl":
			_arch.kick(0.25)
			_kick_tail(1.0)
			_stretch.kick(0.12)
		"bite", "ram":
			_stretch.kick(0.15)
			_lean.kick(0.12)
		"hurt":
			_stretch.kick(-0.3)
			_lean.kick(-0.15)
			_kick_tail(-1.0)
			_kick_ears(-1.0)
	last = what
	acted.emit(what)


## Holds a one-shot action still at one moment (0 to 1), for a picture or a cut scene. act() or hold("", 0) ends it.
func hold(what: String, t := 0.6) -> void:
	action = what
	_act_left = INF if what != "" else 0.0
	_act_total = 1.0
	action_t = t


## A push on the squash spring from outside: a hit taken, a bounce on cloth. Minus is a squash, plus a stretch.
func bump(peak: float) -> void:
	_stretch.kick(peak)
	_kick_tail(peak * 2.0)


func _kick_tail(amount: float) -> void:
	for i in _tail.size():
		var s: Spring = _tail[i]
		s.kick(amount * (0.5 + 0.12 * i))


func _kick_ears(amount: float) -> void:
	for s: Spring in _ear:
		s.kick(amount)


# Events are caught here, on the physics tick, because that is where a body moves.
func _physics_process(delta: float) -> void:
	if body == null or delta <= 0.0:
		return
	var pos := body.global_position
	if _first:
		_last_pos = pos
	var v := Vector3.ZERO
	var on_floor := true
	_fed -= delta
	if _fed > 0.0:
		v = _fed_v
		on_floor = _fed_floor
	elif body is CharacterBody3D:
		v = (body as CharacterBody3D).velocity
		on_floor = (body as CharacterBody3D).is_on_floor()
	else:
		v = (pos - _last_pos) / delta
		if ray.is_valid():
			on_floor = v.y < 0.5 and not (ray.call(pos + Vector3.UP * 0.1, pos + Vector3.DOWN * 0.08) as Dictionary).is_empty()
		else:
			on_floor = absf(v.y) < 0.05
	_v = v
	var flat := Vector2(v.x, v.z)
	speed = flat.length()
	airborne = not on_floor
	if _first:
		_first = false
		if state == "":
			plop()
		else:
			_stretch.value = 0.0
	var forward := Vector3(cos(heading), 0.0, -sin(heading))
	var accel := (v - _last_v).dot(forward) / delta
	var wall := false

	# --- which way it looks ---
	var want := _yaw.target
	if _face_dir.length_squared() > 0.0001:
		want = atan2(-_face_dir.z, _face_dir.x)
	elif auto_heading and speed > 0.3:
		want = atan2(-v.z, v.x)
	var turn := wrapf(want - _yaw.target, -PI, PI)
	if absf(turn) > 1.2:
		_kick_tail(0.5)                                       # the tail whips round on a sharp turn
	_yaw.target += turn

	# --- take-off, the fall, the landing ---
	if airborne and not _was_airborne:
		_apex = pos.y
		if v.y > 1.0:
			_stretch.kick(0.22)
			_head_y.kick(-0.05)
			_kick_tail(-0.5)
			_kick_ears(-0.6)
			last = "jump"
			took_off.emit()
	if airborne:
		_apex = pos.y if v.y > 0.0 else maxf(_apex, pos.y)      # a rise starts a new fall: thrown up off a dog, he is not frightened
		var hit := {}
		if ray.is_valid():
			hit = Probe.landing(ray, pos, v, gravity, 0.6)
		var soon: bool = v.y < 0.0 and hit.has("speed") and float(hit["time"]) <= brace_time
		wall = hit.has("wall") and float(hit["time"]) <= 0.25 and speed > 3.0      # the arc ends on a wall
		if soon and not _bracing:
			_panicking = false
			last = "brace"
			braced.emit()
		elif not soon and not _panicking and _apex - pos.y > hop_height:
			_panicking = true
			last = "panic"
			panicked.emit()
		_bracing = soon
		if ray.is_valid():
			var below: Dictionary = ray.call(pos + Vector3.UP * 0.1, pos + Vector3.DOWN * 30.0)
			ground_gap = pos.y - float(below["position"].y) if not below.is_empty() else 30.0
	elif _was_airborne:
		var strength := clampf(-_last_v.y / hard_landing, 0.0, 1.0)
		_stretch.kick(-lerpf(0.10, 0.35, strength))
		_arch.kick(-0.06 - 0.12 * strength)                   # the belly sags
		_head_y.kick(-0.03 - 0.07 * strength)
		_kick_tail(-0.4 - 0.6 * strength)
		_kick_ears(0.5 + 0.5 * strength)
		_bracing = false
		_panicking = false
		_land_left = 0.08 + 0.14 * strength
		ground_gap = 0.0
		last = "land"
		landed.emit(strength)
	else:
		ground_gap = 0.0
	_land_left = maxf(0.0, _land_left - delta)

	# --- a wall ahead: on the ground only one too tall to hop onto counts, or it would squint at every crate ---
	if on_floor and speed > 3.0 and ray.is_valid():
		var dir := Vector3(flat.x, 0.0, flat.y) / speed
		var from := pos + Vector3.UP * hop_height
		var w: Dictionary = ray.call(from, from + dir * (speed * 0.25 + body_length * 0.5))
		wall = not w.is_empty() and (w["normal"] as Vector3).y < 0.7
	if wall and _squint_left <= 0.0:
		last = "squint"
		_kick_ears(-0.8)
		squinted.emit()
	_squint_left = 0.25 if wall else maxf(0.0, _squint_left - delta)

	# --- standing still: fidgets ---
	if on_floor and speed < 0.1 and state == "" and action == "":
		_still += delta
		_fidget_in -= delta
		if _fidget_in <= 0.0:
			_fidget_in = _rng.randf_range(2.0, 4.0)
			var kind: String = ["tail", "look", "stretch", "ear"][_rng.randi() % 4]
			match kind:
				"tail":
					_kick_tail(0.9)
				"look":
					_look_left = 0.8
				"stretch":
					_stretch.kick(0.13)
					_kick_tail(0.3)
				"ear":
					(_ear[_rng.randi() % 2] as Spring).kick(0.9)
			last = "fidget: " + kind
			fidgeted.emit(kind)
	else:
		_still = 0.0
		_fidget_in = 2.5
	_look_left = maxf(0.0, _look_left - delta)

	# --- blinks ---
	_blink_left = maxf(0.0, _blink_left - delta)
	_blink_in -= delta
	if _blink_in <= 0.0:
		if _squint_left > 0.0 or _panicking:
			_blink_in = 0.3                                   # not now, try again soon
		else:
			_blink_left = 0.12
			if _blink_second:
				_blink_second = false
				_blink_in = _rng.randf_range(2.0, 5.0)
			else:
				_blink_second = _rng.randf() < 0.25           # one time in four it blinks twice
				_blink_in = 0.2 if _blink_second else _rng.randf_range(2.0, 5.0)
				last = "blink twice" if _blink_second else "blink"
				blinked.emit(_blink_second)

	# --- the step cycle and the clocks ---
	if on_floor:
		var moved := pos - _last_pos
		_travel += Vector2(moved.x, moved.z).length() / lerpf(stride, run_stride, smoothstep(run_speed, run_speed * 2.0, speed))
		var half := floori(_travel * 2.0)
		if half != _step_half:
			_step_half = half
			stepped.emit()
		phase = fposmod(_travel, 1.0)
	flail = flail + delta * 7.0 if _panicking else 0.0
	clock += delta
	if _act_left > 0.0 and _act_left != INF:
		_act_left -= delta
		action_t = clampf(1.0 - _act_left / _act_total, 0.0, 1.0)
		if _act_left <= 0.0:
			action = ""

	# --- where the springs want to go ---
	var low := state == "sneak"
	if state == "flat":
		_stretch.target = -0.62
	elif _bracing:
		_stretch.target = 0.2
	elif airborne:
		_stretch.target = clampf(absf(v.y) * 0.012, 0.0, 0.18)
	elif state == "asleep":
		_stretch.target = -0.1 + 0.03 * sin(clock * 1.6)       # breathing
	elif state == "catnip":
		_stretch.target = 0.06 * sin(clock * 5.0)
	else:
		_stretch.target = -0.16 if low else 0.0
	_lean.target = clampf(speed * 0.012 - accel * 0.0025, -0.2, 0.2) - (0.12 if _squint_left > 0.0 else 0.0)
	_roll.target = clampf(-_yaw.velocity * speed * 0.012, -0.3, 0.3)
	_pitch.target = clampf(atan2(v.y, speed + 4.0) * 0.8, -0.6, 0.6) * (0.3 if _bracing else 1.0) if airborne else 0.0
	_arch.target = 0.28 if action == "yowl" else (0.1 if state == "alert" else 0.0)
	_head_x.target = -0.04 if _look_left > 0.0 else 0.0
	_head_y.target = 0.05 if _look_left > 0.0 else 0.0
	var ear := 0.0
	if action == "yowl" or action == "hurt" or _squint_left > 0.0 or state == "giveup" or state == "charge":
		ear = -1.0
	elif low or state == "chase" or speed > run_speed:
		ear = -0.45
	elif state == "alert" or _look_left > 0.0:
		ear = 0.5
	for s: Spring in _ear:
		s.target = ear
	for i in 5:
		var t := tail_rest[i]
		if _panicking or action == "yowl":
			t = PI * 0.5 if i == 0 else 0.0                   # straight up
		elif airborne:
			t += (0.25 if i == 0 else -0.1) - clampf(v.y * 0.03, -0.4, 0.4) * (1.0 if i == 0 else 0.3)
		elif state == "giveup":
			t = -0.9 if i == 0 else -0.1                      # tucked
		elif low:
			t = 0.1 if i == 0 else 0.05                       # held low and straight
		elif state == "eat" or state == "catnip" or state == "alert":
			t += sin(clock * 9.0 + i * 0.6) * 0.25            # wagging
		elif speed > run_speed:
			t = t * 0.45 + sin(phase * TAU) * 0.08            # streams out behind and sways with the steps
		var s: Spring = _tail[i]
		s.target = t

	# --- the pose and the face ---
	if action != "":
		pose = action
	elif state == "flat" or state == "back" or state == "asleep":
		pose = state
	elif airborne:
		pose = "panic" if _panicking else ("brace" if _bracing else ("jump" if v.y > 0.0 else "fall"))
	elif _land_left > 0.0:
		pose = "land"
	elif state == "eat" or state == "sit":
		pose = state
	elif low:
		pose = "sneak" if speed > 0.3 else "crouch"
	elif speed > run_speed:
		pose = "run"
	elif speed > 0.3:
		pose = "walk"
	else:
		pose = "sit" if sits and _still > 6.0 and state == "" else "stand"
	if face_override != "":
		face = face_override
	elif state == "flat":
		face = "ko"
	elif state == "asleep":
		face = "sleep"
	elif action == "hurt" or state == "back" or state == "giveup":
		face = "hurt"
	elif action == "yowl" or action == "bite":
		face = "hiss"
	elif action == "pounce" or action == "claw" or action == "bat" or action == "ram" or state == "charge" or state == "chase":
		face = "focus"
	elif state == "catnip":
		face = "catnip"
	elif _panicking:
		face = "fright"
	elif _squint_left > 0.0:
		face = "squint"
	elif _blink_left > 0.0:
		face = "blink"
	else:
		face = "alert" if airborne or speed > run_speed or _look_left > 0.0 or state == "alert" else "calm"

	if pose_override != "":
		pose = pose_override
	_was_airborne = airborne
	_last_v = v
	_last_pos = pos


# The springs move here, once per drawn frame. They take small fixed steps inside, so a slow frame changes nothing.
func _process(delta: float) -> void:
	squash = clampf(1.0 + _stretch.advance(delta), 0.3, 1.4)
	feature_squash = 1.0 + (squash - 1.0) * 0.35
	lean = _lean.advance(delta)
	roll = _roll.advance(delta)
	pitch = _pitch.advance(delta)
	heading = _yaw.advance(delta)
	arch = _arch.advance(delta)
	head = Vector2(_head_x.advance(delta), _head_y.advance(delta))
	for i in 2:
		ears[i] = (_ear[i] as Spring).advance(delta)
	for i in 5:
		tail[i] = (_tail[i] as Spring).advance(delta)
