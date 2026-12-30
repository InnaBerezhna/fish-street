extends Node3D
## The other cats in the street on day 1: the kitten, the big tomcat and the old cat. See README.md.
## Rules: features/cats/design.md and features/the-day/design.md, 18 and 19.

const Cat := preload("res://game/cat/cat.gd")
const Collide := preload("res://levels/collide/collide.gd")
const M := preload("res://levels/metrics.gd")
const Nav := preload("res://levels/nav.gd")
const TownScript := preload("res://levels/town.gd")

signal act_done(who: String)
signal stop_walked(index: int)
signal stop_lost(index: int)
signal kitten_cries

const LATE := 0.6                 # seconds the kitten is behind Tux
const SHORT := 1.0                # tiles it stops short of him when he stands
const KITTEN_JUMP := 3.0          # cats note: the longest gap and the highest step it follows
const KITTEN_WAITS := 4.0         # [ASSUMPTION] seconds Tux stands on the far side before it goes round
const TOM_GOES := 6.0             # cats note: 4 to 8 tiles behind. [ASSUMPTION] he sets off at 6 and stops at 5
const TOM_STOPS := 5.0
const EATS := 3.0                 # rule 16: an act takes about three seconds
const BESIDE := 3.0               # day note, rule 19
const PACE_SLACK := 0.5           # [ASSUMPTION] tiles a second over a sneak that do not count as a run yet
const RUN_T := 0.2                # [ASSUMPTION] seconds on his feet at more than that before it is a run: a hop up a step is not one
const REPLAN := 0.3

var kitten: CharacterBody3D
var tom: CharacterBody3D
var old: CharacterBody3D
var with_tux: Array = []
var frozen := false:              # a fight or a cut-scene has the street
	set(v):
		if frozen and not v:
			_fresh = true
		frozen = v
		if v:
			for body: CharacterBody3D in [tom, old]:
				if body != null:
					body.drive = _idle()

var _town: TownScript
var _tux: CharacterBody3D
var _job := -1                    # the thread that builds the two graphs
var _ground: AStar3D              # what the big tomcat and the old cat walk: ground, stairs, steps of one tile
var _hops: AStar3D                # what the kitten can do by itself: the same and every easy jump

# the kitten walks the trail Tux left: one sample for each tick he moved in
var _trail := PackedVector3Array()
var _floor := PackedByteArray()   # 1 where he had ground under his feet
var _k := 0                       # the sample the kitten stands on
var _off := Vector3.ZERO          # how far beside the trail it is, so that it does not land inside Tux
var _off_from := Vector3.ZERO
var _off_to := Vector3.ZERO
var _hop_from := 0
var _hop_to := 0
var _still := 0.0                 # seconds Tux has stood
var _aside := false               # it is stepping out of Tux
var _lost := false
var _cried := false
var _fresh := false               # the street was frozen: the old trail is worth nothing

var _tom_route: Array = []
var _tom_goes := false
var _eat := 0.0
var _plan := 0.0

var _round: Array = []            # for each stop, the points he walks through
var _old_route: Array = []
var _stop := 0                    # the stop he walks now, or next
var _due := 0                     # how many stops the light has paid for
var _walking := false
var _ran := 0.0                   # seconds Tux has been running
var _with := false                # Tux has been beside him since this walk began


## A new morning of day 1. Tux must already stand at home. Again after a death: everyone is back.
func start(town: TownScript, _stage: Dictionary, tux: CharacterBody3D) -> void:
	if town != _town:
		_wait_for_graphs()
		_town = town
		_job = WorkerThreadPool.add_task(_build_graphs)        # 1.5 s of work: nobody needs it in the first seconds
	for body: CharacterBody3D in [kitten, tom, old]:
		if body != null:
			body.queue_free()
	_tux = tux
	with_tux = []
	frozen = false
	kitten = _make("kitten", tux.position + _beside_spot(tux.position, tux.position + Vector3.LEFT), "")
	_trail = [kitten.position]
	_floor = [1]
	_k = 0
	_off = Vector3.ZERO
	_aside = false
	_still = 0.0
	_lost = false
	_cried = false
	_fresh = false
	tom = _make("tom", _place("cat", "tomcat"), "sit")
	_tom_route = []
	_tom_goes = false
	_eat = 0.0
	old = _make("old", _place("sleep", "old"), "asleep")
	old.jump_h = tom.jump_h                                    # he walks: a step of one tile and no more
	old.catches = false
	_round = town.things_of(["old"])
	_round.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.name < b.name)
	_round = _round.map(func(th: Dictionary) -> Array: return th.round.map(
		func(p: Vector2i) -> Vector3: return Vector3(p.x + 0.5, town.top[town.idx(p.x, p.y)], p.y + 0.5)))
	_old_route = []
	_stop = 0
	_due = 0
	_walking = false
	_with = false
	_ran = 0.0


## Tux put a small fish down in front of him.
func fed_tom() -> void:
	if tom == null or _eat > 0.0 or tom in with_tux:
		return
	_eat = EATS
	_rest(tom, "eat")


## Steps spent so far today. The old cat owes that many stops, and walks them in order.
func light_spent(steps_spent: int) -> void:
	_due = maxi(_due, steps_spent)


func _exit_tree() -> void:
	_wait_for_graphs()


func _physics_process(dt: float) -> void:
	if not is_instance_valid(_tux) or kitten == null:
		return
	_kitten_step(dt)
	for body: CharacterBody3D in [tom, old]:
		if not body.is_physics_processing():
			body.look.feel.feed(Vector3.ZERO, true)
	if frozen:
		return
	_tom_step(dt)
	_old_step(dt)


# --- the big tomcat ---

func _tom_step(dt: float) -> void:
	if _eat > 0.0:
		_eat -= dt
		if _eat <= 0.0:
			_wake(tom)
			with_tux = [tom]
			act_done.emit("tom")
		return
	if not tom in with_tux:
		tom.look.feel.face_toward(_tux.position - tom.position)     # he watches Tux instead of eating
		return
	var far := _flat(tom.position, _tux.position)
	_tom_goes = far > (TOM_STOPS if _tom_goes else TOM_GOES)
	if not _tom_goes:
		tom.drive = _idle()
		_plan = 0.0
		return
	_plan -= dt
	if _plan <= 0.0:
		_plan = REPLAN
		_tom_route = _path(false, tom.position, _tux.position)
	_walk(tom, _tom_route, far < TOM_GOES + 1.0 and _slow())


# --- the old cat's round ---

func _old_step(dt: float) -> void:
	if _slow():
		_ran = 0.0
	elif _tux.is_on_floor():
		_ran += dt
	if not _walking:
		if _stop < mini(_due, _round.size()):
			_old_route = []
			var at := old.position
			for p: Vector3 in _round[_stop]:
				_old_route.append_array(_path(false, at, p))
				at = p
			_wake(old)
			_walking = true
			_with = _beside()
		return
	if _with and not _beside():
		_with = false
		stop_lost.emit(_stop)
	if not _walk(old, _old_route, true) and old.is_on_floor():
		_walking = false
		_rest(old, "sit")
		_stop += 1
		if _with:
			stop_walked.emit(_stop - 1)


func _beside() -> bool:
	return _flat(old.position, _tux.position) <= BESIDE and absf(old.position.y - _tux.position.y) <= M.JUMP_H + 1.0 and _ran < RUN_T     # a jump beside him is allowed, also from a step


func _slow() -> bool:                                          # nothing chases a cat that does not run
	return Vector2(_tux.velocity.x, _tux.velocity.z).length() <= M.RUN * M.SNEAK + PACE_SLACK


# --- the kitten ---

func _kitten_step(dt: float) -> void:
	var was := kitten.position
	if not _floor[_k]:                                         # a hop that began is finished, also in a frozen street
		_k += 1
		_off = _off_from.lerp(_off_to, float(_k - _hop_from) / (_hop_to - _hop_from))
		kitten.position = _trail[_k] + _off
	elif not frozen:
		if _fresh:
			_fresh = false
			_still = 0.0
			_cut_trail()
			if kitten.position.distance_to(_tux.position) > SHORT + 0.5:
				_go_round()
		_record(dt)
		_follow(dt)
	kitten.look.feel.feed((kitten.position - was) / dt, bool(_floor[_k]))


func _record(dt: float) -> void:
	var p := _tux.position
	var last := _trail[-1]
	var floored := _tux.is_on_floor()
	if p.distance_to(last) < 0.005 and floored == bool(_floor[-1]):
		_still += dt
		return
	_still = 0.0
	if p.distance_to(last) > 1.5:                              # he was put there: the kitten sees one long jump
		for q: Vector3 in _arc(last, p):
			_add(q, false)
	_add(p, floored)
	if _k > 4000:
		_trail = _trail.slice(_k)
		_floor = _floor.slice(_k)
		_k = 0


func _follow(dt: float) -> void:
	var far := kitten.position.distance_to(_tux.position)
	if far <= 2.0:
		_cried = false
	if _lost:
		if _tux.is_on_floor() and _can(kitten.position, _tux.position):
			_cut_trail()
			_lay([_tux.position])
			_lost = false
		elif _still >= KITTEN_WAITS:
			_go_round()
		return
	if _still > 0.3 and far < 0.5 and not _aside:              # he stopped where it landed: it steps out of him
		var spot := _beside_spot(_tux.position, kitten.position)
		if spot != Vector3.ZERO:
			_cut_trail()
			_lay([_tux.position + spot])
			_aside = true
	var late := _trail.size() - 1 - _k
	if late < 1:
		_aside = false
		return
	if not (_aside or late > LATE / dt or (_still > 0.0 and far > SHORT + 0.05)):
		return
	if not _floor[_k + 1]:
		_begin_hop()
		return
	_k += 1
	if late > 1.2 * LATE / dt and _floor[_k + 1] and Engine.get_physics_frames() % 4 == 0:
		_k += 1                                                # a jump made it later: a quarter faster until it is back in step
	_off = _off.move_toward(Vector3.ZERO, 2.0 * dt)
	kitten.position = _trail[_k] + _off


func _begin_hop() -> void:
	var to := _k + 1
	var top := -INF
	while to < _trail.size() and not _floor[to]:
		top = maxf(top, _trail[to].y)
		to += 1
	if to == _trail.size():
		return                                                 # Tux is still in the air: a beat late, it goes when he is down
	var a := _trail[_k]
	var b := _trail[to]
	if not _can(a, b):
		_lost = true
		if not _cried:
			_cried = true
			kitten.look.feel.act("yowl")
			kitten_cries.emit()
		return
	if top > maxf(a.y, b.y) + KITTEN_JUMP + 0.3 or _flat(a, b) > 6.5:      # Tux was thrown: it makes its own way over
		var rest := _trail.slice(to + 1)
		var rest_floor := _floor.slice(to + 1)
		_trail.resize(_k + 1)
		_floor.resize(_k + 1)
		_lay([b])
		_trail.append_array(rest)
		_floor.append_array(rest_floor)
		if _floor[_k + 1]:
			return
		to = _k + 1
		while not _floor[to]:
			to += 1
	_hop_from = _k
	_hop_to = to
	_off_from = _off
	_off_to = _beside_spot(b, a) if _still > 0.0 and b.distance_to(_tux.position) < SHORT else Vector3.ZERO
	_k += 1


## Its own way to Tux, or to the nearest place it can reach. It stays lost when that is where it stands.
func _go_round() -> void:
	_cut_trail()
	var way := _path(true, kitten.position, _tux.position)
	for i in way.size():
		way[i].y = Collide.height_at(_town, way[i].x, way[i].z, way[i].y + 0.1)       # the middle of a stair is lower than its tile
	if _can(kitten.position if way.is_empty() else way[-1], _tux.position):
		way.append(_tux.position)
	_lost = way.is_empty() or _flat(way[-1], kitten.position) < 1.0
	if not _lost:
		_lay(way)


func _cut_trail() -> void:
	_trail = [kitten.position]
	_floor = [1]
	_k = 0
	_off = Vector3.ZERO
	_aside = false


func _add(p: Vector3, floored: bool) -> void:
	_trail.append(p)
	_floor.append(int(floored))


## Adds a walk or a hop to each point at the end of the trail.
func _lay(points: Array) -> void:
	var step := M.RUN * get_physics_process_delta_time()
	for b: Vector3 in points:
		var a := _trail[-1]
		if _level(a, b):
			var y := a.y
			var n := ceili(_flat(a, b) / step)
			for i in range(1, n):
				var p := a.lerp(b, float(i) / n)
				var next := Collide.height_at(_town, p.x, p.z, y + 0.6)
				y = y if is_nan(next) else next                # the line may clip a corner that _level's coarser look missed
				_add(Vector3(p.x, y, p.z), true)
		else:
			for q: Vector3 in _arc(a, b):
				_add(q, false)
		_add(b, true)


## Can the kitten get from a to b in one go: a gap of up to 3 tiles, up to 3 tiles up, any drop?
func _can(a: Vector3, b: Vector3) -> bool:
	if b.y - a.y > KITTEN_JUMP + 0.1:
		return false
	var n := ceili(_flat(a, b) / 0.25)
	var gap := 0
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		if _top(p) > maxf(a.y, b.y) + KITTEN_JUMP:
			return false                                       # a wall between them
		var y := Collide.height_at(_town, p.x, p.z, maxf(a.y, b.y) + 0.6)
		gap = gap + 1 if is_nan(y) or y < minf(a.y, b.y) - 0.6 else 0
		if gap * 0.25 > KITTEN_JUMP + 0.25:
			return false
	return _flat(a, b) <= 8.0 or _level(a, b)


## Floor all the way, with no step in it.
func _level(a: Vector3, b: Vector3) -> bool:
	var y := a.y
	var n := ceili(_flat(a, b) / 0.25)
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		var next := Collide.height_at(_town, p.x, p.z, y + 0.6)
		if is_nan(next) or absf(next - y) > M.STEP + 0.05:
			return false
		y = next
	return absf(y - b.y) < 0.2


## The points of a jump from a to b, without its ends.
func _arc(a: Vector3, b: Vector3) -> Array:
	var apex := maxf(a.y, b.y)
	for i in range(1, 8):
		var top := _top(a.lerp(b, i / 8.0))
		if top <= apex + KITTEN_JUMP:
			apex = maxf(apex, top)
	apex += 0.8
	var up := sqrt(2.0 * (apex - a.y) / M.G)
	var down := sqrt(2.0 * (apex - b.y) / (M.G * M.FALL))
	var dt := get_physics_process_delta_time()
	var out: Array = []
	for i in range(1, ceili((up + down) / dt)):
		var t := i * dt
		var p := a.lerp(b, t / (up + down))
		p.y = apex - 0.5 * M.G * (up - t) ** 2 if t < up else apex - 0.5 * M.G * M.FALL * (t - up) ** 2
		out.append(p)
	return out


## From `at` to a free spot a tile beside it on the same floor, the side of `toward` first.
func _beside_spot(at: Vector3, toward: Vector3) -> Vector3:
	var side := Vector3(toward.x - at.x, 0, toward.z - at.z).normalized()
	if side == Vector3.ZERO:
		side = Vector3.LEFT
	for r: float in [SHORT, 0.6]:
		for turn: float in [0.0, PI / 2.0, -PI / 2.0, PI]:
			var to := side.rotated(Vector3.UP, turn) * r
			var y := Collide.height_at(_town, at.x + to.x, at.z + to.z, at.y + 0.1)
			if absf(y - at.y) < 0.1:
				return Vector3(to.x, y - at.y, to.z)
	return Vector3.ZERO


# --- what they share ---

func _make(kind: String, at: Vector3, state: String) -> CharacterBody3D:
	var body := Cat.new()
	body.kind = kind
	body.town = _town
	body.control = false
	body.drive = _idle()
	add_child(body)
	body.put(at)
	body.position = at
	_rest(body, state)                                         # the kitten never leaves this: the trail moves it
	return body


## Still, in a pose: the body's own step would clear the pose each tick.
func _rest(body: CharacterBody3D, state: String) -> void:
	body.velocity = Vector3.ZERO
	body.set_physics_process(false)
	body.look.feel.state = state


func _wake(body: CharacterBody3D) -> void:
	body.look.feel.state = ""
	body.look.feel.clear_facing()
	body.drive = _idle()
	body.set_physics_process(true)


func _idle() -> Dictionary:
	return {"move": Vector2.ZERO}


## Drives a body along its route. False when it has arrived.
func _walk(body: CharacterBody3D, route: Array, slow: bool) -> bool:
	while not route.is_empty() and _flat(body.position, route[0]) < 0.2:
		route.pop_front()
	if route.is_empty():
		body.drive = _idle()
		return false
	var to: Vector3 = route[0] - body.position
	var going := body.get_real_velocity()
	var step: bool = body.is_on_floor() and body.is_on_wall() and Vector2(going.x, going.z).length() < 0.5     # a step of one tile stops him
	body.drive = {"move": Vector2(to.x, to.z).normalized(), "jump": step, "held": true, "sneak": slow}
	return true


func _path(hopping: bool, from: Vector3, to: Vector3) -> Array:
	_wait_for_graphs()
	var graph := _hops if hopping else _ground
	var out := Array(graph.get_point_path(graph.get_closest_point(from), graph.get_closest_point(to), true))
	if out.size() > 1:
		out.pop_front()                                        # the tile it stands on
	return out


func _place(type: String, tag: String) -> Vector3:
	for th: Dictionary in _town.things_of([type]):
		if th.tag == tag:
			return Vector3(th.x + 0.5, th.y, th.z + 0.5)
	push_error("the town has no %s of the %s" % [type, tag])
	return Vector3.ZERO


func _top(p: Vector3) -> float:
	return _town.top[_town.idx(floori(p.x), floori(p.z))] if _town.inside(floori(p.x), floori(p.z)) else 0


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(b.x - a.x, b.z - a.z).length()


## In a thread. Ground.way() has only what dogs walk, and home and the tomcat's wall are islands in that:
## these are the kit's own edges, with the moves levels/checks/check_lib.gd gives a cat that does not climb.
func _build_graphs() -> void:
	var nav := Nav.new()
	nav.build(_town, {"push": 0})
	var ground := AStar3D.new()
	var hops := AStar3D.new()
	for a in nav.n:
		var p := Vector3(nav.n_cell[a] % _town.w + 0.5, nav.n_y[a], nav.n_cell[a] / _town.w + 0.5)
		hops.add_point(a, p)
		if nav.n_class[a] <= 1:
			ground.add_point(a, p)
	for a in nav.n:
		var e: PackedInt32Array = nav.adj[a]
		for i in range(0, e.size(), 3):
			if e[i + 2] & (Nav.NORMAL | Nav.HARD | Nav.CLAW | Nav.BOUNCE) == 0:
				hops.connect_points(a, e[i], false)
			if (e[i + 2] & Nav.JUMP == 0 or e[i + 2] & Nav.STEP != 0) and ground.has_point(a) and ground.has_point(e[i]):
				ground.connect_points(a, e[i], false)
	_ground = ground
	_hops = hops


func _wait_for_graphs() -> void:
	if _job >= 0:
		WorkerThreadPool.wait_for_task_completion(_job)
		_job = -1
