extends CharacterBody3D
## One dog in the street: its look, its sight fan, its round and its mind. pack.gd makes it. See README.md.
## Rules: features/dogs/design.md, "In the street". Numbers: levels/metrics.gd.

const Animal := preload("res://look/animals/animal.gd")
const Marks := preload("res://look/marks/marks.gd")
const Probe := preload("res://look/anim/probe.gd")
const M := preload("res://levels/metrics.gd")

const EYE := 0.6            # where its look starts, and the middle of a cat [ASSUMPTION]
const CAT_MID := 0.35
const REPLAN := 0.15        # seconds between two looks at the way during a chase
const LEAD := 0.5           # [ASSUMPTION] a chase aims at where the cat will be, at most this many seconds ahead
const FOLLOW := 1.0         # [ASSUMPTION] and runs on this many seconds the way a cat went that it lost
const HEAR_LIGHT := 12.0    # dogs note, the leader's traits: a light sleeper turns to a noise this near
const LOOK_T := M.GIVE_UP_T # [ASSUMPTION] no note says how long it looks where a noise was: as long as for a lost cat
const HUNT_RUN := 9.0       # [ASSUMPTION] the opening's pack outruns a cat, who runs 7.5: no note gives a hunting pace
const RING := 0.8           # [ASSUMPTION] a hunting dog stops at this share of its bite's reach from the cat (about one tile), at its own angle, and bites from there: the third playtest saw dogs stand inside Tux
const HUNT_CROUCH := 0.12   # [ASSUMPTION] the hunting pack's bite comes this soon: at the usual 0.35 no cat that turned was ever caught. Its spring keeps the whole crouch
const SPRING := 6.0         # [ASSUMPTION] it springs up to the cat's roof when that is this near and no further: the pack comes down the streets and never flies over a house
const SPRING_UP := 6.5      # [ASSUMPTION] and this high at most, one house over its lane
const FISH_FAR := 14.0      # [ASSUMPTION] the pack smells the big fish on a cat that runs from this far, at any height
const GIVES_WAY := 3.0      # [ASSUMPTION] tiles
const CALM: Array[String] = ["round", "sleep", "sit", "noise", "return", "follow"]

var kind := ""
var n := 0
var id := -1
var home_y := 0.0           # the ground it stands on now
var mind := "round"         # round, sleep, sit, alert, chase, crouch, eat, noise, return, spring
var follows := false        # a dog of the pack that came out for the big fish: it follows the fish
var hunt := false           # the opening's pack: it knows where the cat is, outruns him down the streets, and springs up at him from right below
var has_noticed := false
var frozen := false:        # the fight has it
	set(v):
		frozen = v
		if v:
			velocity = Vector3.ZERO
var down := ""              # "", back or flat: change it with set_down()
var look: Node3D
var fan: MeshInstance3D

var _pack: Node3D
var _num: Dictionary        # its row in M.DOG
var _how := ""
var _loop: PackedVector3Array   # its round, tile by tile; one point for a dog that sits or sleeps
var _at := 0
var _step := 1
var _route: PackedVector3Array  # the points it is walking to now
var _seen := Vector3.ZERO   # where it last noticed the cat
var _went := Vector3.ZERO   # and how fast it was going, flat
var _along := 0.0           # the heading of its last step: it looks round from there
var _trait := ""            # a leader's, from the deal
var _bait := Vector3.ZERO
var _refused: Array = []    # small fish it could not reach
var _t := 0.0               # seconds in this mind, or since it got where it was going
var _lost := 0.0
var _plan := 0.0
var _from := Vector3.ZERO   # where a spring left the ground
var _to := Vector3.ZERO     # and where it comes down: fixed when it leaves
var _air := 0.0             # and how long it flies


## `dealt` is a dog of the deal: {row, kind, n, how, round, ...}.
func setup(dealt: Dictionary, pack: Node3D) -> void:
	_pack = pack
	kind = dealt.kind
	n = dealt.n
	id = dealt.row
	_how = dealt.how
	_trait = dealt.get("trait", "")
	_num = M.DOG[kind]
	name = "Dog_%d" % id
	collision_layer = 4
	collision_mask = 1
	floor_max_angle = deg_to_rad(50)
	floor_constant_speed = true
	floor_snap_length = 0.2
	var tile := func(c: Vector2i) -> Vector3: return Vector3(c.x + 0.5, pack.town.ground[pack.town.idx(c.x, c.y)], c.y + 0.5)
	_loop = [tile.call(dealt.round[0])]
	for k in range(1, dealt.round.size()):
		_loop.append_array(pack.ground.way_tiles(_loop[-1], tile.call(dealt.round[k])))
	position = _loop[0] + Vector3.UP * 0.05
	home_y = _loop[0].y
	look = Animal.make(kind)
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.2 if kind in ["terrier", "bulldog"] else 1.5       # [ASSUMPTION] about the back of the drawn dog, not its ears
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = shape.height / 2.0
	add_child(col)
	add_child(look)
	look.feel.ray = Probe.physics(self, 1)
	look.feel.sits = false
	fan = Marks.sight(self, Marks.arc(_num.see, _num.fov * 2.0))        # fov is half of the cone


func _ready() -> void:
	look.feel.settle()
	if _loop.size() > 1:
		look.feel.snap_heading(_angle(_loop[1] - _loop[0]))
	_settle()


func set_down(state: String) -> void:
	if down == "flat":
		return
	down = state
	velocity = Vector3.ZERO
	if state != "" and sin(look.feel.heading) > 0.3:     # seen from behind, a dog on the ground reads as one that stands
		look.feel.face_toward(Vector3(1.0 if cos(look.feel.heading) >= 0.0 else -1.0, 0, 0))
	look.feel.state = state if state != "" else {"sleep": "asleep", "sit": "sit", "alert": "alert", "chase": "chase", "crouch": "chase"}.get(mind, "")


## A sound at `where`: run over and look round. A dog that is after a cat or eating does not care.
func hear(where: Vector3, radius: float) -> void:
	if hunt or frozen or down != "" or not mind in CALM:
		return
	var far := global_position.distance_to(where)
	if far > radius:
		if _trait == "light sleeper" and far <= HEAR_LIGHT and mind != "sleep":
			_face(where)
		return
	_set_mind("noise", "")
	_route = _pack.ground.way(global_position, where)


## Something woke it where it lies: it sits up and looks. It sleeps again when it next comes home.
func wake() -> void:
	if mind != "sleep" or down == "flat":
		return
	_set_mind("sit", "")
	set_down(down)


## Forget the cat and walk back to the nearest point of the round.
func go_home() -> void:
	has_noticed = false
	_set_mind("return", "")
	_at = 0
	for k in _loop.size():
		if _loop[k].distance_squared_to(global_position) < _loop[_at].distance_squared_to(global_position):
			_at = k
	_route = _pack.ground.way(global_position, _loop[_at])


func _process(_dt: float) -> void:
	fan.visible = not frozen and down == "" and not hunt and not mind in ["sleep", "eat"]     # it is there when the dog can see; the opening's pack knows where he is
	fan.rotation.y = look.feel.heading


func _physics_process(dt: float) -> void:
	if frozen or down != "":
		return
	_t += dt
	if mind == "spring":
		_fly()
		return
	var by: Array = _pack.passes.filter(func(c: Variant) -> bool: return is_instance_valid(c) and _flat(c.global_position).length() < GIVES_WAY) if mind == "round" and _calm() else []
	if not by.is_empty():
		velocity = Vector3.ZERO                        # he walks with the old cat: a dog on its round lets the two pass, and does not walk through them
		_face(by[0].global_position)
		return
	if not hunt and mind != "sleep" and mind != "eat" and mind != "crouch" and _smells_bait():
		has_noticed = false
		_set_mind("eat", "")
		_route = _pack.ground.way(global_position, _bait)
	elif mind in CALM and _notices():
		has_noticed = true
		_set_mind("alert", "alert")
		_face(_seen)
		_pack.noticed.emit(self)
		if not hunt:                                   # the opening's pack hunts already, and its leader keeps the road
			_pack.bark(self)
	elif follows and mind in ["round", "return"] and _smells_fish():
		_set_mind("follow", "alert")
		_lost = 0.0
		_plan = 0.0
	var pace: float = _num.speed * M.TROT
	match mind:
		"round":
			if _route.is_empty():
				if _at + _step < 0 or _at + _step >= _loop.size():
					_step = -_step
				_at = clampi(_at + _step, 0, _loop.size() - 1)
				_route = [_loop[_at]]
		"return":
			if _route.is_empty():
				_settle()
		"follow":                                      # under the fish, as near as the lanes go: it waits for him to come down
			pace = _num.speed
			_lost = 0.0 if _smells_fish() else _lost + dt
			_plan -= dt
			if _lost >= M.GIVE_UP_T:
				go_home()
			elif _lost == 0.0 and _plan <= 0.0:
				_plan = REPLAN * 2.0
				var at: Vector3 = _pack.cat.global_position
				_route = _pack.ground.way(global_position, Vector3(at.x, home_y, at.z))        # under him, not the lane nearest his height
			if _route.is_empty():
				_face(_pack.cat.global_position)
		"noise":
			pace = _num.speed                          # TROT is the round's pace; a dog comes to a noise at its run
			if not _route.is_empty():
				_t = 0.0
			else:
				look.feel.state = "alert"
				_look_round()
				if _t >= LOOK_T:
					go_home()
		"eat":
			if not _route.is_empty():
				_t = 0.0
			elif _flat(_bait).length() > 1.5:
				_refused.append(_bait)
				go_home()
			else:
				look.feel.state = "eat"
				if _t >= M.EAT_T * (0.5 if _trait == "hungry" else 1.0):
					_pack.eaten(_bait)
					go_home()
		"alert":
			_notices()
			if _t >= M.ALERT_T:
				_lost = 0.0
				_plan = 0.0
				_set_mind("chase", "chase")
		"chase":
			pace = maxf(_num.speed, HUNT_RUN) if hunt else _num.speed
			_lost = 0.0 if _notices() else _lost + dt
			_plan -= dt
			if _lost >= M.GIVE_UP_T or _calm():
				get_node("/root/Sound").play("dog_gives_up", global_position)
				go_home()
			elif (not hunt and _can_bite()) or (hunt and _t > 0.4 and (((_route.is_empty() or _went.length() > 1.0) and _can_bite()) or _spot() != Vector3.INF)):     # a hunting dog goes to its own place first, but not beside a cat that runs
				_set_mind("crouch", "chase")
				look.crouch(M.CROUCH_T)
				_face(_pack.cat.global_position)
			elif _plan <= 0.0:
				_plan = REPLAN
				_route = _way_to(_under() if hunt else _seen + _went * (FOLLOW if _lost > 0.0 else minf(_flat(_seen).length() / pace, LEAD)))
		"crouch":
			if _t >= (HUNT_CROUCH if hunt and absf(_pack.cat.global_position.y - home_y) <= _num.bite_up else M.CROUCH_T):
				var hit := _can_bite()                 # the cat may have jumped away in time
				var spot := _spot() if hunt and not hit else Vector3.INF
				if spot != Vector3.INF:
					_set_mind("spring", "chase")
					_from = global_position
					_to = spot
					_air = clampf(_from.distance_to(_to) / 12.0, 0.3, 0.7)
					return
				look.feel.act("bite")
				_set_mind("chase", "chase")
				_plan = 0.0
				if hit:
					frozen = true
					_pack.bit.emit(self)
					return
			elif _notices() and absf(_seen.y - home_y) <= _num.bite_up and _flat(_seen).length() > _num.bite * 0.7:      # [ASSUMPTION] it closes in while it crouches: from a stand, no cat that runs was ever bitten
				pace = maxf(_num.speed, HUNT_RUN) if hunt else _num.speed
				_plan -= dt
				if _plan <= 0.0:
					_plan = REPLAN
					_route = _way_to(_seen)
			else:
				_route = PackedVector3Array()
	_walk(pace, dt)


## The spring of a hunting dog, up to the cat's own roof. It bites him if he is within reach where it lands, or runs him down from there.
func _fly() -> void:
	var k := minf(_t / _air, 1.0)
	global_position = _from.lerp(_to, k) + Vector3.UP * sin(k * PI) * 1.2
	_face(_to)
	if k >= 1.0:
		home_y = _to.y
		velocity = Vector3.ZERO
		look.feel.act("bite")
		_set_mind("chase", "chase")
		_plan = 0.0
		if _can_bite():
			frozen = true
			_pack.bit.emit(self)


## Its own place by a hunted cat: RING from him, every hunting dog at its own angle, so none stands on him or in another.
## shortcut: where its angle hangs over an edge it takes the next eighth, which another dog may hold; give places out together if that shows.
## With no floor round him, in a jump or on a pole, there is no place: INF.
func _ring() -> Vector3:
	var cat: Vector3 = _pack.cat.global_position
	var all: Array = _pack.dogs.filter(func(d: Node3D) -> bool: return is_instance_valid(d) and d.hunt)
	var space := get_world_3d().direct_space_state
	for turn in 8:
		var a := TAU * (float(all.find(self)) / maxi(all.size(), 1) + turn / 8.0)
		var at: Vector3 = cat + Vector3(cos(a), 0.0, sin(a)) * RING * float(_num.bite)
		if not space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, at + Vector3.DOWN * 0.6, 1)).is_empty():
			return at
	return Vector3.INF


## Where a hunting dog can spring to: the floor the cat is on, over its bite, as near to him as it can reach. INF when there is
## none, or when another dog is in the air: they come one at a time.
func _spot() -> Vector3:
	if not hunt or not is_instance_valid(_pack.cat) or _pack.dogs.any(func(d: Node3D) -> bool: return d.mind == "spring"):
		return Vector3.INF
	var at: Vector3 = _pack.cat.global_position
	if at.y - home_y <= _num.bite_up or at.y - home_y > SPRING_UP + 2.0:      # 2: he may be in a jump
		return Vector3.INF
	var to := _flat(at)
	if to.length() > SPRING * 1.5:                 # he is not on the roof over it but on another one, streets away
		return Vector3.INF
	var space := get_world_3d().direct_space_state
	for k in range(int(minf(to.length() - RING * _num.bite, SPRING) * 2.0), 0, -1):
		var p := global_position + to.normalized() * k * 0.5
		p.y = at.y
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, p + Vector3.DOWN * 2.5, 1))
		if not hit.is_empty() and hit.position.y - home_y > _num.bite_up and hit.position.y - home_y <= SPRING_UP:
			return hit.position
	return Vector3.INF


## The way a chase takes: by the lanes, or straight at him for a hunting dog that sprang up to the cat's own roof.
func _way_to(at: Vector3) -> PackedVector3Array:
	if hunt and absf(at.y - home_y) <= _num.bite_up and _pack.ground._dog_node(floori(global_position.x), floori(global_position.z)) < 0:
		return PackedVector3Array([at])
	return _pack.ground.way(global_position, at)


## Where a hunting dog runs to: its place by the cat, or the street under him when he is up where no lane goes.
func _under() -> Vector3:
	var at := _ring()
	if at == Vector3.INF:
		at = _pack.cat.global_position
	return at if at.y - home_y <= _num.bite_up else Vector3(at.x, home_y, at.z)


func _walk(pace: float, dt: float) -> void:
	var go := Vector3.ZERO
	while not _route.is_empty():
		go = _flat(_route[0])
		if go.length() > pace * dt:
			break
		_route.remove_at(0)
		go = Vector3.ZERO
	if go != Vector3.ZERO:
		look.feel.clear_facing()
		_along = _angle(go)
		go = go.normalized() * pace
	elif mind == "chase":
		if _lost > 0.0:
			_look_round()
		else:
			_face(_seen)
	velocity = Vector3(go.x, -1.0 if is_on_floor() else velocity.y - M.G * M.FALL * dt, go.z)
	move_and_slide()
	if is_on_floor():
		home_y = global_position.y


func _set_mind(to: String, state: String) -> void:
	mind = to
	look.feel.state = state
	_t = 0.0
	_route = PackedVector3Array()


## Back at its own business. [ASSUMPTION] a dog that slept goes back to sleep.
func _settle() -> void:
	match _how:
		"sleep":
			_set_mind("sleep", "asleep")
		"guard":
			_set_mind("sit", "sit")
			_open_side.call_deferred()
		_:
			_set_mind("round", "")


## A dog that sits looks along the most open side of its post (docs/levels/README.md, "For the builder").
func _open_side() -> void:
	if not is_inside_tree():                           # a new morning took this dog away before the deferred call came
		return
	await get_tree().physics_frame                     # the town's bodies must be in the physics world
	var best := 0.0
	var most := -1
	for k in 8:
		var open := 0
		for r in range(1, int(_num.see) + 1):
			for s in range(-2, 3):
				var p := global_position + Vector3.RIGHT.rotated(Vector3.UP, k * PI / 4.0 + _num.fov * s / 2.0) * r
				if _pack.ground._dog_node(floori(p.x), floori(p.z)) >= 0 and _clear_to(p):
					open += 1
		if open > most:
			most = open
			best = k * PI / 4.0
	if mind == "sit":
		look.feel.face_toward(Vector3.RIGHT.rotated(Vector3.UP, best))


## Sees or smells the cat now, and remembers where.
func _notices() -> bool:
	if not is_instance_valid(_pack.cat):
		return false
	var at: Vector3 = _pack.cat.global_position
	if hunt:
		_seen = at
		_went = Vector3(_pack.cat.velocity.x, 0, _pack.cat.velocity.z)
		return true
	if not _low(at) or _calm():
		return false
	var quiet: bool = _pack.quiet.is_valid() and _pack.quiet.call()
	# [ASSUMPTION] smell goes through a wall: the note says "whichever way it faces" and names no wall
	if _flat(at).length() > (M.SMELL_QUIET if quiet else M.SMELL) and (mind == "sleep" or _hidden(at) or not _sees(at)):
		return false
	_seen = at
	_went = Vector3(_pack.cat.velocity.x, 0, _pack.cat.velocity.z)
	return true


## Rule 7: weeds, baskets, the space under a boat. Smell still finds a cat in there.
func _hidden(at: Vector3) -> bool:
	return _pack.hides.has(_pack.town.idx(floori(at.x), floori(at.z)))


## [ASSUMPTION] By day too, from the story: "nothing chases a cat that does not run", beside the old cat.
func _calm() -> bool:
	return _pack.calm.is_valid() and _pack.calm.call()


func _low(at: Vector3) -> bool:                        # two tiles down is the level checks' own limit
	var up := at.y - home_y
	return up < M.SIGHT_UP and up >= -2.0


func _sees(at: Vector3) -> bool:
	var to := _flat(at)
	return to.length() <= _num.see and absf(angle_difference(look.feel.heading, _angle(to))) <= _num.fov and _clear_to(at)


func _clear_to(at: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * EYE, at + Vector3.UP * CAT_MID, 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _can_bite() -> bool:
	if not is_instance_valid(_pack.cat) or _calm():
		return false
	var at: Vector3 = _pack.cat.global_position
	var up := at.y - home_y
	return _flat(at).length() <= _num.bite and up <= _num.bite_up and up >= -1.0 and _clear_to(at)


## The big fish, on a cat that runs. Story: "nothing chases a cat that does not run".
func _smells_fish() -> bool:
	return _pack.carried and is_instance_valid(_pack.cat) and not (_pack.quiet.is_valid() and _pack.quiet.call()) \
		and _flat(_pack.cat.global_position).length() <= FISH_FAR


func _smells_bait() -> bool:
	for at: Vector3 in _pack.baits:
		if _low(at) and not at in _refused and (_flat(at).length() <= M.SMELL_FISH * (2.0 if _trait == "hungry" else 1.0) or _sees(at)):
			_bait = at
			return true
	return false


func _flat(to: Vector3) -> Vector3:
	return Vector3(to.x - global_position.x, 0, to.z - global_position.z)


func _face(at: Vector3) -> void:
	look.feel.face_toward(_flat(at))


## Its head and its fan swing a quarter turn to each side of the way it came.
func _look_round() -> void:
	look.feel.face_toward(Vector3.RIGHT.rotated(Vector3.UP, _along + sin(_t * 2.2) * PI / 2.0))


static func _angle(to: Vector3) -> float:              # the heading that looks along `to`: 0 is +x
	return atan2(-to.z, to.x)
