extends Node3D
## The other cats in the street: the kitten, the big tomcat, the old cat and the grey cat. See README.md.
## Rules: features/cats/design.md and features/the-day/design.md, 18 and 19.

const Cat := preload("res://game/cat/cat.gd")
const Collide := preload("res://levels/collide/collide.gd")
const M := preload("res://levels/metrics.gd")
const Nav := preload("res://levels/nav.gd")
const TownScript := preload("res://levels/town.gd")
const Deal := preload("res://levels/deal.gd")

signal sets_off(stop: int)        # the old cat leaves for a stop
signal act_done(who: String)
signal stop_walked(index: int)
signal taps                       # the old cat taps the shut gate he sits at
signal stop_lost(index: int)
signal home_lost                  # on the old cat's walk home at dusk Tux ran or fell behind: the pack comes
signal kitten_cries

const LATE := 0.6                 # seconds the kitten is behind Tux
const SHORT := 1.0                # tiles it stops short of him when he stands
const KITTEN_JUMP := 3.0          # cats note: the longest gap and the highest step it follows
const KITTEN_WAITS := 4.0         # [ASSUMPTION] seconds Tux stands on the far side before it goes round
const TOM_GOES := 3.0             # [ASSUMPTION] he sets off when Tux is this far and stops at the next: the owner wants the cats close when a fight starts. It was 6 and 5
const TOM_STOPS := 2.0
const HURRY := 7.0                # [ASSUMPTION] further off than this he runs half as fast again
const LOST_T := 2.0               # [ASSUMPTION] seconds a cat of the party is out of reach before it turns up beside Tux
const LOST_R := 16.0              # [ASSUMPTION] and how far off that is: about off the screen
const EATS := 3.0                 # rule 16: an act takes about three seconds
const BESIDE := 3.0               # day note, rule 19
const PACE_SLACK := 0.5           # [ASSUMPTION] tiles a second over a sneak that do not count as a run yet
const ASK_T := 1.0                # [ASSUMPTION] seconds Tux stands beside the resting old cat before he gets up for his next stop
const ASK_NEAR := 2.0             # [ASSUMPTION] and how near "beside" is then, in tiles
const ASK_STOPS := 2              # [ASSUMPTION] he gets up for the doors and the pack; the print shows nothing yet, so only the light sends him there
const LEAD_WAITS := 5.5           # [ASSUMPTION] leading, he waits when Tux is further than this, in tiles
const LEAD_CALM := 7.0            # [ASSUMPTION] and no dog goes for a cat this near him: the first walk teaches, it does not bite
const JOIN_T := 2.0               # [ASSUMPTION] and he is joined on the way after this long beside him: a cat that runs past him is not, and loses no light
const TAPS := 2.5                 # [ASSUMPTION] seconds between his taps on a shut gate
const RUN_T := 0.2                # [ASSUMPTION] seconds on his feet at more than that before it is a run: a hop up a step is not one
const REPLAN := 0.3
const AGES: Array[String] = ["kitten", "kitten_half", "kitten_grown"]     # one for each played day
const GREY_JUMP := 4              # cats note: her jump rises 4 tiles
const GREY_CARRY := 8.0           # and carries 8
const GREY_SPEED := 8.2           # tiles a second in the air: what a jump 4 high needs to carry 8
const GATE_LANE := 3              # [ASSUMPTION] this many tiles of lane on each side of a gate the grey cat crosses on the ground: a wall has no other way through
const PERCH := 2                  # [ASSUMPTION] a high place is a top this far above its ground: the lowest ledge in the levels
const NEAR_GREY := 3.0            # cats note: her act
const GREY_WAITS := 3.0
const SITS_DOWN := 0.5            # [ASSUMPTION] seconds Tux stands still before he sits down by himself
const AWAY := Vector3(0, -100, 0) # where the body of a cat that is not in town is kept

var kitten: CharacterBody3D
var tom: CharacterBody3D
var old: CharacterBody3D
var grey: CharacterBody3D
var gone: Array = []              # kit names of the cats that have left the town: set it before start()
var with_tux: Array = []
var frozen := false:              # a fight or a cut-scene has the street
	set(v):
		if frozen and not v:
			_fresh = true
		frozen = v
		if v:
			if _sat > 0.0:                                     # he was sitting beside her: he is on his feet for this
				_sat = 0.0
				_tux.look.feel.pose_override = ""
			_lend_grey()
			for body: CharacterBody3D in [tom, old]:
				if body != null:
					body.pace = 1.0
					body.drive = _idle()

var _town: TownScript
var _tux: CharacterBody3D
var _job := -1                    # the thread that builds the two graphs
var _ground: AStar3D              # what the big tomcat and the old cat walk: ground, stairs, steps of one tile
var _hops: AStar3D                # what the kitten can do by itself: the same and every easy jump
var _heights: AStar3D             # what the grey cat keeps to: everything a dog cannot walk on, and her jumps between
var _perches := {}                # of those, the high places she waits on
var _gateways: Array = []         # [graph, point, tile] of each gateway in a wall: off while its gate is shut
var _part := {}                   # each point of _heights -> the part of town she can get around in from there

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
var _stood := Vector3.INF         # where Tux stands while it is out of him: the trail ends at its own spot then, not at him
var _lost := false
var _cried := false
var _fresh := false               # the street was frozen: the old trail is worth nothing

var _tom_route: Array = []
var _tom_goes := false
var _tom_lost := 0.0              # seconds he has been too far off, or in the water
var _eat := 0.0
var _plan := 0.0

var _round: Array = []            # for each stop, the points he walks through
var _old_route: Array = []
var _stop := 0                    # the stop he walks now, or next
var _due := 0                     # how many stops the light has paid for
var _asked := 0                   # how many stops Tux has asked for, by standing beside him
var _home := 0                    # his walk home at dusk: 0 not begun, 1 walking, 2 he lies in his hollow, 3 a loud fight lost him
var _by := 0.0                    # seconds Tux has stood beside him while he rests
var _walking := false
var _leg := PackedVector3Array()  # the grey cat's walk or jump to the next perch, one place for each tick
var _leg_k := 0
var _leg_air := false
var _grey_route: Array = []
var _grey_goes := false
var _grey_plan := 0.0
var _grey_at := Vector3.ZERO      # where she was left: anywhere else, and somebody has put her there
var _lent := false                # a fight has her body
var _sat := 0.0                   # seconds Tux has been still beside her
var _ran := 0.0                   # seconds Tux has been running
var _with := false                # Tux has joined him on this walk
var _tap := 0.0
var _lead := false                # he shows the way to the first gate, and waits for Tux
var _left := false                # and has lost him again: this stop is over for him


## A new morning of the stage's day. Tux must already stand at home. Again after a death: everyone is back.
## `walking`: the kit names ("tom", "grey") of the cats that walk with him from the morning, for a night they had.
func start(town: TownScript, stage: Dictionary, tux: CharacterBody3D, walking := []) -> void:
	if town != _town:
		_wait_for_graphs()
		_town = town
		_job = WorkerThreadPool.add_task(_build_graphs)        # 1.5 s of work: nobody needs it in the first seconds
	else:
		gates_moved()
	for body: CharacterBody3D in [kitten, tom, old, grey]:
		if body != null:
			body.queue_free()
	if is_instance_valid(_tux):
		_tux.look.feel.pose_override = ""
	_tux = tux
	with_tux = []
	frozen = false
	var day := int(stage.day)                                  # 0 is the first day; the opening is the last day itself
	kitten = _make(AGES[day] if day in [0, 1, 2] else AGES[2], tux.position + _beside_spot(tux.position, tux.position + Vector3.LEFT), "")
	_trail = [kitten.position]
	_floor = [1]
	_k = 0
	_off = Vector3.ZERO
	_aside = false
	_still = 0.0
	_lost = false
	_cried = false
	_fresh = false
	if "tom" in gone:
		tom = _make_away("tom")
	elif "tom" in walking:
		tom = _make("tom", _free_spot(tux.position), "")
		_wake(tom)
		with_tux.append(tom)
	else:
		tom = _make("tom", _place("cat", "tomcat"), "sit")
	_tom_route = []
	_tom_goes = false
	_eat = 0.0
	old = _make("old", _place("sleep", "old"), "asleep") if day == 0 and not "old" in gone else _make_away("old")
	if "grey" in gone or not ("grey" in walking or stage.grey_seat):
		grey = _make_away("grey")
	elif "grey" in walking:
		grey = _make("grey", _free_spot(tux.position), "")
		with_tux.append(grey)
	else:
		grey = _make("grey", _place("cat", "grey"), "sit")
	grey.jump_h = GREY_JUMP
	_leg = []
	_leg_k = 0
	_grey_route = []
	_grey_goes = false
	_grey_plan = 0.0
	_grey_at = grey.position
	_lent = false
	_sat = 0.0
	old.jump_h = tom.jump_h                                    # he walks: a step of one tile and no more
	old.catches = false
	_round = town.things_of(["old"]) if old.visible else []
	_round.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.name < b.name)
	_round = _round.map(func(th: Dictionary) -> Array: return th.round.map(
		func(p: Vector2i) -> Vector3: return Vector3(p.x + 0.5, town.top[town.idx(p.x, p.y)], p.y + 0.5)))
	_old_route = []
	_stop = 0
	_due = 0
	_tap = 0.0
	_lead = false
	_asked = 0
	_by = 0.0
	_home = 0
	_walking = false
	_with = false
	_ran = 0.0


## Tux put a small fish down in front of him.
func fed_tom() -> void:
	if tom == null or not tom.visible or _eat > 0.0 or tom in with_tux:
		return
	_eat = EATS
	_rest(tom, "eat")


## The first film ends with him on his way ("Keep up. I'll show you once."): he is here, and goes on to his first stop.
## Every start of the first day is beside him (the owner's word), also after a death. `from`: where he is by now, or his hollow.
func lead_on(small: Vector3, from: Variant = null) -> void:
	kitten.put(small)
	_trail = [small]
	if from != null:
		old.put(from)
	_wake(old)
	_asked = 1
	_lead = true


## Is he on the way to his first stop, for a cat to keep up with?
func leads() -> bool:
	return old.visible and _stop == 0 and (_walking or _asked == 1) and _shut_near(_round[0][-1])      # a cat that opened the gate alone needs no lead


## Nothing chases Tux here: beside the old cat, and anywhere near him while he leads the way to the first gate.
func calms() -> bool:
	return beside_old() or (_lead and is_instance_valid(old) and leads() and _flat(old.position, _tux.position) <= LEAD_CALM)


## Does he sit at the first gate, and is it still shut? He taps it until it opens, and then goes on by himself.
func at_gate() -> bool:
	return old.visible and _stop == 1 and not _walking and _shut_near(old.position)


func _shut_near(at: Vector3) -> bool:
	for z in range(floori(at.z) - 2, floori(at.z) + 3):
		for x in range(floori(at.x) - 2, floori(at.x) + 3):
			if _town.inside(x, z) and _town.cell[_town.idx(x, z)] == TownScript.GATE:
				return true
	return false


## Is he on the walk to the pack? Beside him to its end is a step of light.
func shows_pack() -> bool:
	return old.visible and _stop == 1 and _walking


## Steps spent so far today. The old cat owes that many stops, and walks them in order. `free`: his first stop costs no step,
## so it is owed on top: counted among them, he sat at the gate until the second sun was gone (owner's play).
func light_spent(steps_spent: int, free := 0) -> void:
	_due = maxi(_due, steps_spent + free)


func _exit_tree() -> void:
	_wait_for_graphs()


func _physics_process(dt: float) -> void:
	if not is_instance_valid(_tux) or kitten == null:
		return
	_kitten_step(dt)
	_grey_step(dt)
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
			with_tux.append(tom)
			act_done.emit("tom")
		return
	if not tom in with_tux:
		tom.look.feel.face_toward(_tux.position - tom.position)     # he watches Tux instead of eating
		return
	var far := _flat(tom.position, _tux.position)
	_tom_lost = _tom_lost + dt if far > LOST_R or tom.position.y < -1.0 else 0.0
	if (_tom_lost >= LOST_T or tom.position.y < -3.0) and _graphs_ready():
		tom.put(_ground.get_point_position(_ground.get_closest_point(_tux.position)))
		_tom_lost = 0.0
		return
	tom.pace = 1.5 if far > HURRY else 1.0
	_tom_goes = far > (TOM_STOPS if _tom_goes else TOM_GOES)
	if not _tom_goes:
		tom.drive = _idle()
		_plan = 0.0
		return
	if not _graphs_ready():                                    # he may walk from the first second of a morning
		return
	_plan -= dt
	if _plan <= 0.0 and tom.is_on_floor():                     # from the air the nearest tile may be one he cannot climb to
		_plan = REPLAN
		_tom_route = _path(false, tom.position, _tux.position)
	_walk(tom, _tom_route, far < TOM_GOES + 1.0 and _slow())


# --- the old cat's round ---

func _old_step(dt: float) -> void:
	if _slow():
		_ran = 0.0
	elif _tux.is_on_floor():
		_ran += dt
	if _home > 0:
		if _home == 1:
			var with := _beside()
			if _with and not with:
				home_lost.emit()
			_with = with
			if not _walk(old, _old_route, true) and old.is_on_floor():
				_home = 2
				_rest(old, "asleep")
		return
	# dusk note, rule 6: he waits at the last stop, and gets up when Tux comes within 3 tiles of him with the big fish
	if not _walking and not _round.is_empty() and _stop == _round.size() and _tux.carry and _beside():
		_old_route = _path(false, old.position, _place("sleep", "old"))
		_wake(old)
		_home = 1
		_with = true
		return
	if not _walking:
		if _stop == 1 and at_gate():                           # story, the first day: "He taps a gate twice with his white front paw"
			_tap -= dt
			if _tap <= 0.0:
				_tap = TAPS
				old.look.feel.act("bat")
				taps.emit()
		elif _stop == 1:
			_asked = 2                                         # it is open, and he sat there until Tux came to stand beside him (owner's play: "the cat is frozen")
		var asks: bool = _stop < ASK_STOPS and _tux.is_on_floor() and _tux.velocity.length() < 0.2 \
			and _flat(old.position, _tux.position) <= ASK_NEAR and absf(old.position.y - _tux.position.y) <= 1.5
		_by = _by + dt if asks else 0.0
		if _by >= ASK_T:
			_asked = _stop + 1                                 # he must wait for a cat that stands: a stop he walked off alone would cost its light
		if _stop < mini(maxi(_due, _asked), _round.size()):
			_by = 0.0
			sets_off.emit(_stop)
			_old_route = []
			var at := old.position
			for p: Vector3 in _round[_stop]:
				_old_route.append_array(_path(false, at, p))
				at = p
			_wake(old)
			_walking = true
			_with = false
			_left = false
		return
	if not _with and not _left:
		_by = _by + dt if _beside() else 0.0
		_with = _by >= JOIN_T                                  # [ASSUMPTION] he may be joined anywhere on the way: rule 19 does not say when
	elif _with and not _beside():
		_with = false
		_left = true
		stop_lost.emit(_stop)
	if _lead and _stop == 0 and leads() and _flat(old.position, _tux.position) > LEAD_WAITS:
		old.drive = _idle()                                    # "Keep up": he stops and looks back
		old.look.feel.face_toward(_tux.position - old.position)
		return
	old.look.feel.clear_facing()                               # or he goes on looking back at Tux, and walks sideways (owner's play)
	if not _walk(old, _old_route, true) and old.is_on_floor():
		_walking = false
		_rest(old, "sit")
		_stop += 1
		if _with:
			stop_walked.emit(_stop - 1)


## The old cat walks home now, with the big fish beside him or behind him.
func walking_home() -> bool:
	return _home == 1


## He is in his hollow, or a step from it at the end of that walk: the night there is his.
func old_home() -> bool:
	return _home in [1, 2] and _flat(old.position, _place("sleep", "old")) <= BESIDE


## A fight got loud on the walk home: he is gone for the night (dusk note, rule 6).
func old_leaves() -> void:
	_home = 3
	_rest(old, "")
	old.visible = false
	old.collision_layer = 0


## Tux is with the old cat now: within 3 tiles of him and not running. For the dogs' calm: nothing chases a cat beside him.
func beside_old() -> bool:
	return is_instance_valid(old) and old.visible and is_instance_valid(_tux) and _beside()


func _beside() -> bool:
	return _flat(old.position, _tux.position) <= BESIDE and absf(old.position.y - _tux.position.y) <= M.JUMP_H + 1.0 and _ran < RUN_T     # a jump beside him is allowed, also from a step


func _slow() -> bool:                                          # nothing chases a cat that does not run
	return Vector2(_tux.velocity.x, _tux.velocity.z).length() <= M.RUN * M.SNEAK + PACE_SLACK


# --- the grey cat ---

func _grey_step(dt: float) -> void:
	if _lent:
		if frozen or not grey.is_on_floor():
			return
		_lent = false
		_rest(grey, "")
		grey.look.feel.clear_facing()
		_grey_at = grey.position
	if grey.position != _grey_at:                              # the dusk frame has laid her down: her way is over
		_leg = []
		_leg_k = 0
		_grey_route = []
		_grey_at = grey.position
	var was := grey.position
	if _leg_k == _leg.size() and not frozen and grey.visible:
		if grey in with_tux:
			_grey_follows(dt)
		else:
			_grey_waits(dt)
	if _leg_k < _leg.size():                                   # a jump that began is finished, also in a frozen street
		grey.position = _leg[_leg_k]
		_leg_k += 1
	var down := _leg_k == _leg.size()
	_grey_at = grey.position
	grey.look.feel.feed((grey.position - was) / dt, down or not _leg_air)
	if frozen and down:
		_lend_grey()


## Her act: Tux stands still near her with his back to her and presses nothing.
func _grey_waits(dt: float) -> void:
	grey.look.feel.face_toward(grey.position - _tux.position)   # her back is turned to him too
	var to_her := grey.position - _tux.position
	var heading: float = _tux.look.feel.heading
	var nose := Vector3(cos(heading), 0, -sin(heading))
	if _due >= 3 or to_her.length() > NEAR_GREY or nose.dot(to_her) >= 0.0 or not _tux.is_on_floor() \
			or _tux.velocity.length() > 1.1 or Input.is_anything_pressed():       # a cat on the ground keeps a pull of 1 downward
		if _sat > 0.0:
			_tux.look.feel.pose_override = ""
		_sat = 0.0
		return
	_sat += dt
	if _sat >= SITS_DOWN:
		_tux.look.feel.pose_override = "sit"
	if _sat >= SITS_DOWN + GREY_WAITS:
		_sat = 0.0
		_tux.look.feel.pose_override = ""
		grey.look.feel.state = ""
		grey.look.feel.clear_facing()
		with_tux.append(grey)
		act_done.emit("grey")


## Along the high places, as near to Tux as the big tomcat. Where no perch leads on, she waits.
func _grey_follows(dt: float) -> void:
	if not _graphs_ready():
		return
	var far := _flat(grey.position, _tux.position)
	_grey_goes = far > (TOM_STOPS if _grey_goes else TOM_GOES)
	var here := _heights.get_closest_point(grey.position)
	var high := _perches.has(here) and _heights.get_point_position(here).distance_to(grey.position) < 0.75
	if not _grey_goes and high:
		_grey_plan = 0.0
		_grey_route = []
		return
	_grey_plan -= dt * maxi(_leg.size(), 1)                    # it is asked once for each leg
	if _grey_plan <= 0.0:
		_grey_plan = REPLAN
		var to_perch := _perch_near(_tux.position if _grey_goes else grey.position, _part[here])
		_grey_route = Array(_heights.get_point_path(here, to_perch))
	while not _grey_route.is_empty() and grey.position.distance_to(_grey_route[0]) < 0.1:
		_grey_route.pop_front()
	_leg = []
	_leg_k = 0
	if _grey_route.is_empty():
		return
	var to: Vector3 = _grey_route.pop_front()
	_leg_air = absf(to.y - grey.position.y) > 0.1 or _flat(grey.position, to) > 1.5
	if _leg_air:
		_leg = PackedVector3Array(_arc(grey.position, to, true))
	else:
		var n := ceili(_flat(grey.position, to) / (M.RUN * (M.SNEAK if far < TOM_GOES + 1.0 and _slow() else 1.0) * dt))
		for i in range(1, n):
			_leg.append(grey.position.lerp(to, float(i) / n))
	_leg.append(to)


func _perch_near(p: Vector3, part: int) -> int:
	var best := -1
	var least := INF
	for a: int in _perches:
		var d: float = _perches[a].distance_squared_to(p)
		if d < least and _part[a] == part:
			least = d
			best = a
	return best


## A fight moves her through `drive`, so her own body has to be awake for it.
func _lend_grey() -> void:
	if grey != null and grey in with_tux and not _lent and _leg_k == _leg.size():
		_wake(grey)
		_lent = true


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
	var last := _trail[-1] if _stood == Vector3.INF else _stood     # or its step aside reads as his move, and it walks back into him for ever
	var floored := _tux.is_on_floor()
	if p.distance_to(last) < 0.005 and floored == bool(_floor[-1]):
		_still += dt
		return
	_still = 0.0
	if _stood != Vector3.INF:                                  # he moves again: it walks back onto his trail from where it sits
		_lay([_stood])
		_stood = Vector3.INF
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
			_still = 0.0                                       # no way: it looks again in 4 seconds, not on every tick
		return
	if _still > 0.3 and far < 0.5 and not _aside:              # he stopped where it landed: it steps out of him
		var spot := _beside_spot(_tux.position, kitten.position)
		if spot != Vector3.ZERO:
			_cut_trail()
			_lay([_tux.position + spot])
			_aside = true
			_stood = _tux.position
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


## The kitten stops where it is, on the ground, also in the middle of a hop.
func kitten_waits(at: Vector3) -> void:
	kitten.position = at
	_cut_trail()


func _cut_trail() -> void:
	_stood = Vector3.INF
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


## The points of a jump from a to b, without its ends. The grey cat's rises as high as its length asks for.
func _arc(a: Vector3, b: Vector3, hers := false) -> Array:
	var apex := maxf(a.y, b.y)
	for i in range(1, 8):
		var top := _top(a.lerp(b, i / 8.0))
		if top <= apex + KITTEN_JUMP:
			apex = maxf(apex, top)
	apex += 0.8
	while hers and apex < a.y + GREY_JUMP and _air(a.y, b.y, apex) < _flat(a, b) / GREY_SPEED:
		apex += 0.1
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


func _air(from: float, to: float, apex: float) -> float:      # seconds
	return sqrt(2.0 * (apex - from) / M.G) + sqrt(2.0 * (apex - to) / (M.G * M.FALL))


## A place beside Tux where no other cat of his stands yet.
func _free_spot(at: Vector3) -> Vector3:
	var taken: Array = [kitten] + with_tux
	for r: float in [SHORT, 1.5, 2.0]:
		for i in 8:
			var p := at + Vector3.RIGHT.rotated(Vector3.UP, i * PI / 4.0) * r
			var y := Collide.height_at(_town, p.x, p.z, at.y + 0.1)
			if absf(y - at.y) < 0.1 and taken.all(func(b: CharacterBody3D) -> bool: return _flat(b.position, p) > 0.7):
				return Vector3(p.x, y, p.z)
	return at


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


## A cat that is not in town keeps a body, so that nobody has to ask first: unseen, still and far from everything.
func _make_away(kind: String) -> CharacterBody3D:
	var body := _make(kind, AWAY, "")
	body.collision_layer = 0
	body.visible = false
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
	var ahead := Vector3(to.x, 0, to.z).normalized()
	var step: bool = body.is_on_floor() and body.is_on_wall() and (Vector2(going.x, going.z).length() < 0.5     # a step of one tile stops him
		or (to.y > M.STEP and body.get_wall_normal().dot(ahead) < -0.5))      # beside a stair he would slide down along it until it is too high
	body.drive = {"move": Vector2(ahead.x, ahead.z), "jump": step, "held": true, "sneak": slow}
	return true


## What a cat can walk, climb and jump by itself, as a graph of tiles: the big tomcat keeps to the ground.
func steps(kind: String) -> AStar3D:
	_wait_for_graphs()
	return _ground if kind == "tom" else _hops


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
	nav.build(_town, {"push": Deal.STRENGTH[-1]})              # the gates of the walls are ways, the kitten's is not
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
	var islands := _islands(ground, ground.get_point_ids())
	var lanes := {}
	for a: int in islands:
		if nav.n_class[a] == 0:
			lanes[islands[a]] = true
	for a: int in islands:                                     # the yards on the hill at home hang together with no lane: from there a cat walks straight down to one
		if not lanes.has(islands[a]):
			ground.remove_point(a)
	_ground = ground
	_hops = hops
	_build_heights(nav)
	_gateways = []
	for graph: AStar3D in [_ground, _hops, _heights]:
		for a: int in graph.get_point_ids():
			if _town.arch.has(nav.n_cell[a]):
				_gateways.append([graph, a, nav.n_cell[a]])


## Where the grey cat goes. Yards and cloth are only on her way. Every move can be made back, so she is never stranded.
func _build_heights(nav: Nav) -> void:
	var graph := AStar3D.new()
	var at := {}                                               # tile -> its points
	var perches := {}
	for a in nav.n:
		if nav.n_class[a] >= 1 or _in_gateway(nav.n_cell[a]):      # she walks no lane, but for the step through a gate
			var p := Vector3(nav.n_cell[a] % _town.w + 0.5, nav.n_y[a], nav.n_cell[a] / _town.w + 0.5)
			var high := nav.n_class[a] >= 2 and nav.number(a) >= PERCH and nav.n_cloth[a] == 0
			graph.add_point(a, p, 1.0 if high else 3.0)
			if high:
				perches[a] = p
			at.get_or_add(nav.n_cell[a], []).append(a)
	var carry: Array = range(GREY_JUMP + 1).map(func(up: int) -> float: return minf(GREY_CARRY, M.max_gap(GREY_JUMP, GREY_SPEED, up, up > 0)))
	var reach := int(GREY_CARRY) + 1
	for a: int in graph.get_point_ids():
		var e: PackedInt32Array = nav.adj[a]
		var beside := 0
		for i in range(0, e.size(), 3):
			if e[i + 2] & Nav.WALK and graph.has_point(e[i]):
				graph.connect_points(a, e[i])
				beside += 1
		if beside == 8:
			continue                                           # she jumps from an edge
		var x := nav.n_cell[a] % _town.w
		var z := nav.n_cell[a] / _town.w
		for tz in range(maxi(z - reach, 0), mini(z + reach + 1, _town.d)):
			for tx in range(maxi(x - reach, 0), mini(x + reach + 1, _town.w)):
				for b: int in at.get(_town.idx(tx, tz), []):
					var up := absi(nav.n_y[b] - nav.n_y[a])
					var gap := Vector2(maxi(absi(tx - x) - 1, 0), maxi(absi(tz - z) - 1, 0)).length()
					if b <= a or up > GREY_JUMP or gap > carry[up] or (up == 0 and gap == 0.0) or (tx == x and tz == z):
						continue
					if mini(nav._ceiling(a), nav._ceiling(b)) >= maxi(nav.n_y[a], nav.n_y[b]) + 2 and nav._clear(x, z, tx, tz, nav.n_y[a], nav.n_y[b]):
						graph.connect_points(a, b)
	var part := _islands(graph, PackedInt64Array(perches.keys()))
	for a: int in graph.get_point_ids():
		if not part.has(a):
			graph.remove_point(a)                              # a yard with no high place to reach from it
	_heights = graph
	_perches = perches
	_part = part


## A gate was opened, or a new morning shut them all.
func gates_moved() -> void:
	if not _graphs_ready():
		return                                                 # it is called again when they are
	for g: Array in _gateways:
		g[0].set_point_disabled(g[1], _town.cell[g[2]] == TownScript.GATE)


func _in_gateway(i: int) -> bool:
	return range(-GATE_LANE, GATE_LANE + 1).any(func(k: int) -> bool: return _town.arch.has(i + k))


## For each point that can be reached from one of `from`: the first of them it hangs together with.
func _islands(graph: AStar3D, from: PackedInt64Array) -> Dictionary:
	var out := {}
	for first: int in from:
		if out.has(first):
			continue
		out[first] = first
		var open: Array = [first]
		while not open.is_empty():
			for b: int in graph.get_point_connections(open.pop_back()):
				if not out.has(b):
					out[b] = first
					open.append(b)
	return out


func _graphs_ready() -> bool:
	if _job >= 0 and WorkerThreadPool.is_task_completed(_job):
		_wait_for_graphs()
	return _job < 0


func _wait_for_graphs() -> void:
	if _job >= 0:
		WorkerThreadPool.wait_for_task_completion(_job)
		_job = -1
		gates_moved()
