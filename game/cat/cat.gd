extends CharacterBody3D
## A cat's body: movement from features/movement/design.md. Every number is in levels/metrics.gd.
## The kit's animal is a child and only watches. The game fills `dogs` and listens to `landed_on`.
## Tux by default. Set `kind` before it enters the tree for another cat: "tom" does not jump or catch a
## ledge and steps up 1 tile; a cat that follows is moved through `drive`, the same way a test moves one.

const M := preload("res://levels/metrics.gd")
const Animal := preload("res://look/animals/animal.gd")
const Probe := preload("res://look/anim/probe.gd")
const Ghost := preload("res://look/town/ghost.gd")

const WINDUP := 0.05          # the crouch between the press and the take-off
const BACK := 0.9             # [ASSUMPTION] a dog's back is this far over its feet; no note gives it, judge by eye

signal landed_on(dog: Node3D, top: float, street: bool, timed: bool)   # a fall came down on a dog; top is the top of the fall
signal touched(fallen: float)     # feet on the ground again, and how far the fall was
signal jumped                     # a jump took off: the fight spends it
signal sea

var kind := "tux"                 # the kit's name for the animal
var jump_h := M.JUMP_H            # how high a held jump rises
var catches := true               # the claw catch on a ledge
var pace := 1.0                   # a cat that hurries after Tux runs faster than he does
var grip := 1.0                   # how well the paws hold: a wet roof sets it low, and the cat can hardly turn or stop
var town                          # levels/town.gd, for cloth
var look: Node3D                  # the kit's animal
var dogs: Array = []              # the dogs a fall can land on: the game takes a flat dog out
var control := true               # false: the player's input is not read
var drive := {}                   # a test's input: {move, jump, held, sneak}; empty means the player's
var carry := false                # the big fish is in his mouth
var leap := 0.0                   # added to a bounce off cloth
var sneak := false
var top := 0.0                    # the top of this fall, or where he stands
var can_jump := true              # the fight takes the jump away once it is spent
var leash := Vector3.INF          # in a fight: where the turn began, and
var leash_r := 0.0                # how far from it he may walk
var field := {}                   # in a fight: the tiles he may walk on, {Vector2i(x, z): height}
var _kept := Vector3.ZERO         # where he last stood on one
var _past := 0.0                  # how far a bounce or a throw carried him: he walks back from there and no further out

var _run := Vector2.ZERO          # the speed the stick asked for, without the pull
var _coyote := 0.0
var _buffer := 0.0
var _windup := 0.0
var _rise := 0.0
var _jumping := false
var _since_land := 1.0
var _fall_v := 0.0
var _launch := 0.0                # the height of the last floor he left
var _air_presses := 0             # more than one press in the air spoils the timed press
var _aim: Node3D                  # the dog this fall is pulled to; it does not change in the air
var _thrown_by: Node3D            # a bounce never lands on the dog that threw him


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(50)          # stairs are 45 degree ramps
	floor_constant_speed = true
	floor_snap_length = 0.2
	var shape := CapsuleShape3D.new()
	shape.radius = M.R
	shape.height = 0.7
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 0.35
	add_child(col)
	if kind == "tom":                         # cats note: he never climbs, and steps up 1 tile and no higher
		jump_h = 1.1
		catches = false
	look = Animal.make(kind)
	add_child(look)
	look.feel.ray = Probe.physics(self, 1)
	Ghost.on(look)


func put(at: Vector3) -> void:
	position = at + Vector3.UP * 0.05
	velocity = Vector3.ZERO
	_run = Vector2.ZERO
	_jumping = false
	_windup = 0.0
	_aim = null
	_thrown_by = null
	top = position.y
	_launch = position.y
	look.feel.settle()


## What he was doing is over: he stands where he is.
func halt() -> void:
	velocity = Vector3.ZERO
	_run = Vector2.ZERO
	_windup = 0.0
	_buffer = 0.0
	_jumping = false
	_aim = null
	top = position.y
	_launch = position.y


## Thrown up by a dog he flattened or put on its back.
func throw(height: float, by: Node3D = null) -> void:
	velocity.y = sqrt(2.0 * M.G * height)
	_jumping = false
	_windup = 0.0
	_air_presses = 0
	_aim = null
	_thrown_by = by
	_launch = INF                 # not a jump from the street
	look.feel.bump(0.22)          # the stretch of a take-off: the look sees none, he never touched the ground
	top = position.y


## The way the stick asks him to go, one tile long, or zero.
func wish() -> Vector3:
	return Vector3(_run.x, 0, _run.y).normalized()


## The dog a fall is going to, or null.
func aim() -> Node3D:
	return _aim


func _physics_process(dt: float) -> void:
	if not drive.is_empty():
		step(dt, drive.get("move", Vector2.ZERO), drive.get("jump", false), drive.get("held", false), drive.get("sneak", false))
		drive["jump"] = false                  # a press lasts one tick
	elif control:
		step(dt, Input.get_vector("left", "right", "up", "down"), Input.is_action_just_pressed("jump"), Input.is_action_pressed("jump"), Input.is_action_pressed("sneak") and leash == Vector3.INF)      # in a fight that button is Tag
	else:
		step(dt, Vector2.ZERO, false, false, false)


func step(dt: float, want: Vector2, pressed: bool, held: bool, sneak_held: bool) -> void:
	var floored := is_on_floor()
	var push := want.length()
	sneak = floored and (sneak_held or (push > 0.05 and push < 0.5))      # a light push of the stick sneaks
	var target := Vector2.ZERO
	if push > 0.05:
		target = want / push * M.RUN * pace * (M.CARRY_RUN if carry else 1.0) * (M.SNEAK if sneak else 1.0)
		_run = _run.move_toward(target, (M.ACCEL * grip if floored else M.AIR) * dt)
	else:
		_run = _run.move_toward(Vector2.ZERO, (M.ACCEL * grip if floored else M.AIR * 0.35) * dt)
	_coyote = M.COYOTE if floored else _coyote - dt
	if pressed and not floored:
		_air_presses += 1
	_buffer = M.BUFFER if pressed else _buffer - dt
	_since_land += dt
	var vy := velocity.y
	if _buffer > 0.0 and _coyote > 0.0 and _windup <= 0.0 and can_jump:
		var bounce := not carry and _since_land <= 0.05 and _fall_v >= 6.0 and _on_cloth()
		_rise = minf(M.JUMP_CARRY, jump_h) if carry else (M.BOUNCE + leap if bounce and kind == "tux" else jump_h)
		_coyote = 0.0
		_buffer = 0.0
		_windup = WINDUP
		look.crouch(WINDUP)
	if _windup > 0.0:
		_windup -= dt
		if _windup <= 0.0:
			vy = sqrt(2.0 * M.G * _rise)
			_jumping = true
			if kind == "tux":
				_coyote = 0.0                      # or a second press just after the take-off jumps again in the air. shortcut: the tomcat still climbs a step with that second jump, drop the test on kind when cats._walk gets him up without it
			floored = false
			_air_presses = 0
			_thrown_by = null
			jumped.emit()
			if _rise > jump_h:
				get_node("/root/Sound").play("cloth_bounce", position)
	if _jumping and not held and vy > 0.0:
		vy *= M.CUT
		_jumping = false
	if floored and vy <= 0.0:
		vy = -1.0
		_jumping = false
	else:
		vy -= M.G * (M.FALL if vy < 0.0 else 1.0) * dt
		if vy < 0.0 and push > 0.3 and not carry and catches:
			vy = _claw(want / push, vy)
	var flat := _run
	if not floored and vy < 0.0:
		flat += _pull(want, dt)
	velocity = Vector3(flat.x, vy, flat.y)
	var was_up := not is_on_floor()
	move_and_slide()
	if was_up and vy < 0.0 and _land_on_dog():
		pass
	elif is_on_floor():
		if was_up:
			_since_land = 0.0
			_air_presses = 0
			_past = Vector2(position.x - leash.x, position.z - leash.z).length() if leash != Vector3.INF else 0.0
			_fall_v = -vy
			_aim = null
			_thrown_by = null
			touched.emit(top - position.y)
		top = position.y
		_launch = position.y
		_hold_leash(was_up)
	else:
		top = maxf(top, position.y)
		_hold_air()
	look.feel.state = "sneak" if sneak else ""
	look.feel.carry = carry
	look.feel.feed(get_real_velocity(), is_on_floor())
	if position.y < -3.0:
		sea.emit()


## Rule 13: falling, the feet reach the dog's back, and the fall began at least 0.9 above the dog's ground.
func _land_on_dog() -> bool:
	for dog: Node3D in dogs:
		if dog == _thrown_by or top - dog.home_y < M.STOMP_MIN or roofed(dog, top):
			continue
		var gap := Vector2(dog.position.x - position.x, dog.position.z - position.z).length()
		if gap <= M.STOMP_MIN and position.y <= dog.position.y + BACK and position.y >= dog.position.y - 0.3:
			_aim = null
			_thrown_by = dog                           # one landing is one hit: he is not on it again until he has touched the ground
			landed_on.emit(dog, top, _launch - dog.home_y < M.STOMP_MIN, _buffer > 0.0 and _air_presses == 1)
			return true
	return false


## Rule 14: a falling cat is pulled toward a dog it could hit, unless the stick is pushed away.
func _pull(want: Vector2, dt: float) -> Vector2:
	if _aim == null or not dogs.has(_aim):
		_aim = null
		var best := M.PULL_R
		for dog: Node3D in dogs:
			var d := Vector2(dog.position.x - position.x, dog.position.z - position.z).length()
			if dog != _thrown_by and d <= best and position.y > dog.position.y + BACK and top - dog.home_y >= M.STOMP_MIN and not roofed(dog, top):
				best = d
				_aim = dog
	if _aim == null:
		return Vector2.ZERO
	var to := Vector2(_aim.position.x - position.x, _aim.position.z - position.z)
	if to.length() < 0.02 or want.dot(to.normalized()) < -0.3:
		return Vector2.ZERO
	return to.normalized() * minf(M.PULL_V, to.length() / dt)


## Rule 16: nothing drops through a roof, so a dog under one is not aimed at nor landed on in a fall from `from_y`, past its edge either.
func roofed(dog: Node3D, from_y: float) -> bool:
	var q := PhysicsRayQueryParameters3D.create(Vector3(dog.position.x, from_y + 0.1, dog.position.z), dog.position + Vector3.UP * BACK, 1)
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Rule 4: a cat a little short of a ledge catches its edge and is up.
func _claw(dir: Vector2, vy: float) -> float:
	var at := position + Vector3(dir.x, 0, dir.y) * (M.R + M.CLAW_IN)
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * M.CLAW, at + Vector3.UP * 0.05, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit.normal.y < 0.7 or not test_move(transform, Vector3(dir.x, 0, dir.y) * M.CLAW_IN):
		return vy
	get_node("/root/Sound").play("ledge_catch", position)
	return sqrt(2.0 * M.G * (hit.position.y - position.y + 0.15))


func _on_cloth() -> bool:
	if town == null:
		return false
	for s: Dictionary in town.thin.get(town.idx(int(position.x), int(position.z)), []):
		if s.type in ["awning", "line"] and absf(s.y - position.y) < 0.15:
			return true
	return false


## In a fight he jumps no further than his turn goes. Only a dog that throws him up may carry him past it.
func _hold_air() -> void:
	if field.is_empty() or leash == Vector3.INF or _thrown_by != null:
		return
	var out := Vector2(position.x - leash.x, position.z - leash.z)
	if out.length() > leash_r + 0.5:
		out = out.normalized() * (leash_r + 0.5)
		position.x = leash.x + out.x
		position.z = leash.z + out.y


## In a fight the last tile stops walking, and he slides along it. A tile he got to by a real jump is his too.
func _hold_leash(landed := false) -> void:
	if leash == Vector3.INF:
		return
	if not field.is_empty():
		var at := Vector2i(floori(position.x), floori(position.z))
		if landed and not field.has(at):
			field[at] = position.y
		if field.has(at):
			_kept = position
		elif field.has(Vector2i(at.x, floori(_kept.z))):
			position.z = _kept.z
		elif field.has(Vector2i(floori(_kept.x), at.y)):
			position.x = _kept.x
		else:
			position.x = _kept.x
			position.z = _kept.z
		return
	var out := Vector2(position.x - leash.x, position.z - leash.z)
	_past = clampf(out.length(), leash_r, maxf(_past, leash_r))
	if out.length() > _past:
		out = out.normalized() * _past
		position.x = leash.x + out.x
		position.z = leash.z + out.y
		_run = _run.slide(out.normalized()) if _run.dot(out) > 0.0 else _run
