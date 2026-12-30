extends "res://game/cats/cats.gd"
## The day without you: after "stay" the last day plays once more, the kitten is alone in it, and nobody has the
## controls. features/the-end/design.md, rules 10 to 15. The beats are docs/cutscenes/06-the-day-without-you.md.
## It walks the kitten with the trail and the graphs of game/cats/. See README.md.

const Look := preload("res://look/look.gd")
const Fx := preload("res://look/fx/fx.gd")
const Film := preload("res://look/ui/cutscene.gd")

const LEAST := 40.0               # rule 10: 40 to 60 seconds
const LEG := 8.0                  # [ASSUMPTION] seconds of the way to the corner that are shown at each end: the whole way takes 30
const LAST_FRAME := 6.0           # the script, beat 15
const SPOTS := [1, 4, 8]          # [ASSUMPTION] how many tiles out of the corner the dogs of its way stand
const OUT := Vector3(0, 0, 2)     # [ASSUMPTION] beside the last leader, which sits a tile in front of the road's number: the kitten turns round to an empty road

var clock := 0.0                  # seconds of the day so far
var film: Film.Layer

var _game: Node3D
var _goes := false                # the kitten is under way on its trail
var _skipped := false


## Plays the day in the town of the last day, whose morning stands. `behind` is the kit's name of the cat that had
## two nights, or "". It gives {"out": bool, "way": "roofs" | "ground" | "dogs" | "", "stopped_by": kind or ""}.
static func play(game: Node3D, track: Node, behind := "") -> Dictionary:
	var stay := new()
	stay.name = "Stay"
	game.add_child(stay)
	return await stay._play(game, track.most(), track.kinds, behind)


func _play(game: Node3D, way: String, knows: Array, behind: String) -> Dictionary:
	var meets: Array = game.month.kitten_ways.get(way, [])      # the kinds the seed put on each way
	var stopped_by := ""
	for kind: String in meets:
		if not knows.has(kind):
			stopped_by = kind
			break
	var out := way != "" and stopped_by == ""

	_take(game)
	var home := _spot("home")
	var corner := _spot("corner")
	var road: Vector3 = game.ways.where.road + OUT
	kitten = _make("kitten_grown", home, "sit")
	_tux = kitten                                      # the cat behind follows the kitten as he followed Tux
	game.eye = home
	game.zoom = 1.0
	var first := _way_down(home, corner)
	var last := first
	if way in ["", "roofs"]:                           # the script, beat 4a
		first = _path(true, home, corner) + [corner]
		last = first
	elif way == "dogs":
		last = _lanes(road, corner)
	if behind != "":
		game.cats.get(behind).visible = false          # or the grey cat is there twice
		tom = _make(behind, _way_down(home, corner)[1], "")
		_wake(tom)
		with_tux = [tom]
	var lane := _path(false, corner, road)
	var dogs: Array = []
	for i in meets.size():
		dogs.append(_stand(meets[i], lane[mini(SPOTS[i], lane.size() - 1)], dogs))

	# the roof at noon, then the way to the corner
	await _wait(1.5)
	kitten.look.feel.state = ""
	await _wait(1.5)
	_cut_trail()
	_lay(first)
	await _walk_trail(LEG)
	if last != first:
		_cut_to(last[0])
		_lay(last)
	_k = maxi(_k, _trail.size() - 1 - int(LEG / get_physics_process_delta_time()))
	while not _floor[_k]:
		_k += 1                                        # a cut never falls into a jump
	_put(_trail[_k])
	_bring(_trail[maxi(_k - 100, 0)])                  # six tiles back
	await _walk_trail()

	# the old cat's tap
	for i in 2:
		await _wait(0.7)
		kitten.look.feel.act("claw")
		_sound("land")
	await _wait(1.0)

	# the dogs of its way
	for i in dogs.size():
		var dog: Node3D = dogs[i]
		if i > 0:
			await _go_to(lane[SPOTS[i] - 2], way)
		kitten.look.feel.face_toward(dog.position - kitten.position)
		dog.look.feel.state = "alert"
		dog.look.feel.face_toward(kitten.position - dog.position)
		await _wait(1.0)
		if dog.kind == stopped_by:
			_sound("dog_notices")
			await _hop_sideways()
			break
		if i == 0:                                     # it wiggles as long as Tux does, and pounces
			kitten.look.crouch(1.0)
			await _wait(1.0)
			_cut_trail()
			for q: Vector3 in _arc(kitten.position, dog.position):
				_add(q, false)
			_add(dog.position, true)
			await _walk_trail()
			dog.set_down("flat")
			if not _skipped:
				Fx.hit(game, dog.position)
				Sound.play("land_dog", dog.position, dog.n)
		else:                                          # it lifts its head and lets the kitten by
			dog.look.feel.state = "sit"
		await _wait(1.0)
		kitten.look.feel.clear_facing()

	if out:
		await _go_to(lane[-4], way)
		film.line.set_line("the kitten", "This way.")
		kitten.look.feel.face_toward(Vector3.RIGHT)
		await _wait(2.5)
		film.line.set_line("", "")
		kitten.look.feel.clear_facing()
		await _go_to(road, way)
		kitten.look.feel.face_toward(Vector3.RIGHT)    # it turns round to touch noses, and no one is there
		await _wait(3.0)
		kitten.look.feel.face_toward(Vector3.LEFT)
		await _wait(1.0)
	else:
		if way == "":                                  # it looks at every way and sets off on none
			for to: Vector3 in [Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]:
				kitten.look.feel.face_toward(to)
				await _wait(1.0)
		kitten.look.feel.clear_facing()
		await _go_to(corner, way)
	if _skipped:
		_cut_to(road if out else corner)
		_bring(kitten.position + Vector3.RIGHT * TOM_STOPS)
		film.line.set_line("", "")
	if not out:
		kitten.look.feel.state = "sit"
		kitten.look.feel.face_toward(Vector3.LEFT)
	await _wait(LEAST - LAST_FRAME - clock)
	await _last_frame()
	film.queue_free()
	return {"out": out, "way": way, "stopped_by": stopped_by}


## Takes the street from the player and Tux out of it. Nothing gives them back: the month is over.
func _take(game: Node3D) -> void:
	_game = game
	_town = game.town
	game.cats._wait_for_graphs()
	_ground = game.cats._ground
	_hops = game.cats._hops
	game.get_tree().paused = false
	game.set_process(false)                            # the camera is this node's, from here on
	game.set_process_unhandled_input(false)
	game.street.visible = false
	game.labels.visible = false
	for node: Node in [game.cat, game.flow, game.today, game.ways]:
		node.process_mode = Node.PROCESS_MODE_DISABLED
	game.cat.visible = false
	game.pack.cat = null                               # rule 11: they pay the kitten no attention
	game.cats.set_physics_process(false)
	for body: Node3D in [game.cats.kitten, game.cats.old]:      # the grown one is this node's; the hollow is empty
		body.visible = false
	Look.set_grade("noon", game.sun)
	Music.set_state("without_you", true)
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	film = Film.Layer.new()
	layer.add_child(film)
	film.bars.set_bars(true)
	film.skipped.connect(func() -> void: _skipped = true)


func _spot(type: String) -> Vector3:
	var row: Dictionary = _town.things_of([type])[0]
	return Vector3(row.x + 0.5, row.y, row.z + 0.5)


## Down from the home roof, which is an island in the ground's graph, and along the ground to the corner.
func _way_down(home: Vector3, corner: Vector3) -> Array:
	var hops := _path(true, home, corner)
	for i in hops.size():
		var way := _path(false, hops[i], corner)
		if way.size() > 5 and _flat(way[0], hops[i]) < 3.0 and way[-1].distance_to(corner) < 5.0:
			return hops.slice(0, i + 1) + way + [corner]
	push_error("no way along the ground from home to the corner")
	return hops + [corner]


## The lanes the dogs walk, as far back from the corner as is shown.
func _lanes(road: Vector3, corner: Vector3) -> Array:
	var graph = _game.pack.ground
	var foot: Vector3 = _path(false, corner, road)[0]
	var found: Dictionary = graph.search([graph.node_at(floori(foot.x), floori(foot.z))])
	var far := 0
	for a: int in graph.n:
		if found.dist[a] > found.dist[far] and found.dist[a] <= LEG * M.RUN * 1000.0:      # its edges cost 1000 a tile
			far = a
	var out: Array = []
	for a: int in graph.path(found.prev, far):
		out.push_front(graph.point(a))
	return out + [corner]


## A dog of this kind across the way. One that stood there takes its old place.
func _stand(kind: String, at: Vector3, taken: Array) -> Node3D:
	var those: Array = _game.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == kind and not d in taken)
	those.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.distance_to(at) < b.position.distance_to(at))
	var dog: Node3D = those[0]                         # the last day deals every kind before the wall and the shutter
	for other: Node3D in _game.pack.dogs:
		if other != dog and not other in taken and other.position.distance_to(at) < 0.9:
			_move(other, dog.position)
	_move(dog, at)
	dog.look.feel.state = "" if taken.is_empty() else "asleep"
	dog.look.feel.face_toward(Vector3.RIGHT)
	return dog


func _move(dog: Node3D, to: Vector3) -> void:
	dog.frozen = true
	dog.position = to
	dog.home_y = to.y
	dog.look.feel.settle()


# --- the kitten ---

func _physics_process(dt: float) -> void:
	if kitten == null:
		return
	clock += dt
	var was := kitten.position
	if _goes and _k < _trail.size() - 1:
		_k += 1
		kitten.position = _trail[_k]
	kitten.look.feel.feed((kitten.position - was) / dt, not _goes or bool(_floor[_k]))
	if tom != null:
		_tom_step(dt)


func _process(dt: float) -> void:
	if _game == null or not is_processing() or kitten == null:
		return
	_game.eye = _game.eye.lerp(kitten.position, 1.0 - exp(-8.0 * dt))
	Look.aim(_game.cam, _game.eye, _game.zoom)


## Along the trail to its end, or for so many seconds of it.
func _walk_trail(seconds := INF) -> void:
	_goes = true
	while _k < _trail.size() - 1 and (seconds > 0.0 or not _floor[_k]) and not _skipped:
		await get_tree().physics_frame
		seconds -= get_physics_process_delta_time()
	_goes = false


## Its own way to a place, round every dog that stands there.
func _go_to(to: Vector3, way: String) -> void:
	if _skipped:
		return
	var graph := _hops if way == "roofs" else _ground
	var shut: Array = []
	for dog: Node3D in _game.pack.dogs:
		var a := graph.get_closest_point(dog.position)
		if _flat(graph.get_point_position(a), dog.position) < 0.8 and not graph.is_point_disabled(a):
			graph.set_point_disabled(a)
			shut.append(a)
	var points := _path(way == "roofs", kitten.position, to)
	for a: int in shut:
		graph.set_point_disabled(a, false)
	_cut_trail()
	_lay(points + [to])
	await _walk_trail()


func _hop_sideways() -> void:
	var from := kitten.position
	var side := _beside_spot(from, from + Vector3.BACK)
	for to: Vector3 in [from + side, from]:
		_cut_trail()
		for q: Vector3 in _arc(kitten.position, to):
			_add(q, false)
		_add(to, true)
		await _walk_trail()
		await _wait(0.4)


func _put(at: Vector3) -> void:
	kitten.position = at
	kitten.look.feel.settle()
	_game.eye = at


## The cat behind comes through a cut too: to the ground nearest to `at`.
func _bring(at: Vector3) -> void:
	if tom != null:
		tom.put(_ground.get_point_position(_ground.get_closest_point(at)))


func _cut_to(at: Vector3) -> void:
	_put(at)
	_cut_trail()


func _sound(event: String) -> void:
	if not _skipped:
		Sound.play(event, kitten.position)


func _wait(seconds: float) -> void:
	while seconds > 0.0 and not _skipped:
		await get_tree().physics_frame
		seconds -= get_physics_process_delta_time()


## Rule 15: the whole street from far back at dusk, with no label. The view stays there for the end card.
func _last_frame() -> void:
	set_process(false)
	Look.set_grade("dusk", _game.sun)
	Music.fade_out(LAST_FRAME)
	var at := kitten.position
	var place: int = _town.place_of[_town.idx(floori(at.x), floori(at.z))]
	var far: float = _town.places[place].w / M.SCREEN_W        # as wide as game/end/dusk.gd pulls back
	var eye: Vector3 = _game.eye
	var t := 0.0
	while t < LAST_FRAME and not _skipped:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		Look.aim(_game.cam, eye.lerp(at, minf(t, 1.0)), lerpf(1.0, far, smoothstep(0.0, 1.0, t / LAST_FRAME)))
	_game.eye = at
	_game.zoom = far
	Look.aim(_game.cam, at, far)
