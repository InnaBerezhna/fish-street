extends RefCounted
## The dusk frame: Tux lies down and the view pulls back to the whole street. See README.md.

const Look := preload("res://look/look.gd")
const M := preload("res://levels/metrics.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Stack := preload("res://look/stack/stack.gd")
const TownScript := preload("res://levels/town.gd")

const SECONDS := 5.0     # dusk and bonds, rule 12
const PULL := 2.0        # [ASSUMPTION] of those, the time the view takes to pull back
const BESIDE := 0.6      # [ASSUMPTION] how far the other cat's middle is from his
const PURRS := {"kitten": "purr_kitten", "tom": "purr_tomcat", "old": "purr_old", "grey": "purr_grey"}

const LAST := 6.0        # the last frame, in seconds
const CLOSE := 2.2       # [ASSUMPTION] of those, the view stays with the cats that leave, and then it pulls back
const ROOF_FAR := 125.0  # [ASSUMPTION] tiles: when his roof is further than this from the way out, the picture stops short of it, or the cats are dots
const NEAR := 0.42       # [ASSUMPTION] how near that view is, as a share of the camera note's distance: they walk out large against the sky
const STROLL := 2.0      # [ASSUMPTION] tiles a second: a cat that walks away for good does not run
const IN_LINE := 1.6     # [ASSUMPTION] tiles from one cat that leaves to the next
const ROAD_LONG := 30.0  # the road drawn past the edge of the town
const BELL := 3.0        # [ASSUMPTION] her bell is drawn this much larger, or it is a dot from so far back
const SEA := -0.6        # the height of the kit's sea


static func frame(game: Node3D, place: Dictionary, whose: String) -> void:
	var at := Vector3(place.x + 0.5, place.y, place.z + 0.5)
	_lie(game.cat, at)
	var others = game.get("cats")                    # a Dictionary, or game/cats/cats.gd: both answer get("tom")
	var other = others.get(whose) if others != null and whose != "" else null
	if is_instance_valid(other):
		_lie(other, _spot_beside(game.town, at))
	var watched: CharacterBody3D = game.pack.cat
	for dog: Node3D in game.pack.dogs:               # nobody bites a cat that cannot move: they go back to their rounds
		if dog.has_noticed and dog.down == "":
			dog.go_home()
	game.pack.cat = null
	game.set_process(false)                          # the game aims the camera there
	game.street.visible = false
	game.labels.visible = false
	_dusk(game)
	Music.set_state("dusk_frame", true)
	var hush := Sound.hold.bind(PURRS.get(whose, ""), false)
	if whose != "":
		Sound.hold(PURRS[whose], true)                # the kit makes the controller purr with it
		game.tree_exiting.connect(hush)               # the player may quit from the pause card

	# [ASSUMPTION] "the whole street" is as wide as the place he lies in, with Tux in the middle
	var far: float = game.town.places[place.place].w / M.SCREEN_W
	var eye: Vector3 = game.eye
	var zoom: float = game.zoom
	var pull: Tween = game.create_tween()
	pull.tween_method(func(k: float) -> void: Look.aim(game.cam, eye.lerp(at, k), lerpf(zoom, far, k)), 0.0, 1.0, PULL) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pull.tween_interval(SECONDS - PULL)
	await pull.finished

	if whose != "":
		game.tree_exiting.disconnect(hush)
		hush.call()
	game.eye = at                                    # the game's own camera goes on from the wide view
	game.zoom = far
	game.street.visible = true
	game.labels.visible = true
	game.pack.cat = watched
	game.set_process(true)


## The month's last frame (the end, rule 15): who is on the road out and who is not, with no label. `way` is the way
## out; for "stay" it is what Stay.play gave, and the kitten leaves by the road. Nothing is given back: the month is over.
static func last(game: Node3D, who_out: Array, who_stays: Array, way: String) -> void:
	var town: TownScript = game.town
	var bodies := {"tux": game.cat, "kitten": game.cats.kitten, "tom": game.cats.tom, "grey": game.cats.grey, "old": game.cats.old}
	game.set_process(false)
	game.cats.set_physics_process(false)
	game.pack.cat = null
	for shown: Node in [game.street, game.labels, game.ways, game.get_node_or_null("Stay")]:      # the day without you has cats of its own
		if shown != null:
			shown.visible = false
	Music.set_state("dusk_frame", true)
	Sound.hold("sea", true)
	var shush := Sound.hold.bind("sea", false)
	if not game.tree_exiting.is_connected(shush):
		game.tree_exiting.connect(shush)             # Sound outlives the scene
	for body: CharacterBody3D in bodies.values():
		body.process_mode = Node.PROCESS_MODE_INHERIT
		body.set_physics_process(false)
		body.visible = false

	# who is on the road out
	var road := _road_out(game, way if way in game.ways.where else "road")
	var on_screen: Array[Vector3] = [road.at]
	var walkers: Array = who_out.map(func(who: String) -> CharacterBody3D: return bodies[who])
	for i in walkers.size():                         # the first of them is the furthest along
		_stand(walkers[i], road.at + road.to * IN_LINE * (walkers.size() - 1 - i), road.to)
	if not walkers.is_empty():
		on_screen.append(walkers[0].position + road.to * STROLL * LAST)

	# who is not
	for who: String in who_stays:
		var at := _spot(town, "home")
		match who:
			"tux":
				_stand(bodies.tux, at, Vector3.LEFT, "sit")
			"kitten":
				at = _spot(town, "corner")
				_stand(bodies.kitten, at, Vector3.LEFT, "sit")
			"tom":
				at = _quay(game, road.gate)
				_stand(bodies.tom, at, road.at - at, "sit")
			"grey":                                  # she is not seen: her bell is, outside the shutter
				at = game.ways.where.shutter + Vector3(0, 0, 1.0)
				at.y = Collide.height_at(town, at.x, at.z, at.y + 0.5)
				var bell := Stack.make("bell")
				bell.name = "Bell"
				game.add_child(bell)
				bell.position = at
				bell.scale = Vector3.ONE * BELL
				Sound.play("grey_bell", at)
			"old":                                   # the dresser draws his hollow, and it is empty
				at = _spot(town, "sleep", "old")
		on_screen.append(at)

	# [ASSUMPTION] the whole street is as much of it as holds everyone, his roof and the quay at the way out, and never less than one place
	var roof := _spot(town, "home")
	roof.x = clampf(roof.x, road.gate.x - ROOF_FAR, road.gate.x + ROOF_FAR)
	on_screen.append(roof)
	on_screen.append(_quay(game, road.gate))
	var cam: Camera3D = game.cam
	var was := cam.global_transform
	var box := AABB(on_screen[0], Vector3.ZERO)
	for at: Vector3 in on_screen:
		box = box.expand(at)
	var middle := box.get_center()
	var far: float = town.places[0].w / M.SCREEN_W
	Look.aim(cam, middle, far)
	while far < 12.0 and not on_screen.all(cam.is_position_in_frustum):
		far += 0.1
		Look.aim(cam, middle, far)
	far *= 1.1                                       # room at the edges
	cam.global_transform = was
	var sun: DirectionalLight3D = _dusk(game)        # the kit draws shadows to 80 tiles, and this view is further back
	sun.directional_shadow_max_distance = maxf(80.0, far * Vector2(M.CAM_UP, M.CAM_BACK).length() * 1.5)

	var from: Vector3 = game.eye
	var zoom: float = game.zoom
	var by: Vector3 = on_screen[mini(1, on_screen.size() - 1)] if not walkers.is_empty() else road.at
	var close: Vector3 = (road.at as Vector3).lerp(by, 0.5)
	var step := func(dt: float) -> void:
		for body: CharacterBody3D in bodies.values():
			var walks := body in walkers
			if walks:
				body.position += road.to * STROLL * dt
			body.look.feel.feed(road.to * STROLL if walks else Vector3.ZERO, true)
	var clock := [0.0]
	var film: Tween = game.create_tween()
	film.tween_method(func(t: float) -> void:
		step.call(t - clock[0])
		clock[0] = t
		var there := smoothstep(0.0, 1.0, t)
		var back := smoothstep(CLOSE, LAST - 1.0, t)
		Look.aim(cam, from.lerp(close, there).lerp(middle, back), lerpf(lerpf(zoom, NEAR, there), far, back)), 0.0, LAST, LAST)
	await film.finished
	for body: CharacterBody3D in walkers:            # the street is still behind the end card
		body.look.feel.feed(Vector3.ZERO, true)
	game.eye = middle
	game.zoom = far


## Where the cats that leave are first seen, and which way they go. The town's data ends at its edge, so the road past
## it is drawn here. [ASSUMPTION] What is behind the shutter is never shown (the cut-scenes note): they come out on the hill over it.
static func _road_out(game: Node3D, way: String) -> Dictionary:
	var gate: Vector3 = game.ways.where[way]
	var town: TownScript = game.town
	if way == "shutter":
		return {"gate": gate, "at": Vector3(gate.x + 4.0, town.top[town.idx(int(gate.x), 1)], 1.0), "to": Vector3.RIGHT}
	var to := Vector3.LEFT if way == "road" else Vector3.RIGHT
	var edge := 0.0 if way == "road" else float(town.w)
	var y := gate.y if way == "road" else 0.0            # past the wall it goes on at the height of the sand
	var deep := y - SEA + 0.4
	Look.box(game, Vector3(ROAD_LONG, deep, 4.0), Vector3(edge + to.x * ROAD_LONG * 0.5, y - deep * 0.5, gate.z), Look.SAND).name = "RoadOut"
	return {"gate": gate, "at": Vector3(edge + to.x * 2.0, y, gate.z), "to": to}


## The quay in front of a way out: the nearest tile of it with the sea before it and no dog on it, 6 tiles or more into the town.
static func _quay(game: Node3D, gate: Vector3) -> Vector3:
	var town: TownScript = game.town
	var best := Vector3.INF
	for x in town.w:
		for z in range(1, town.d - 1):
			var i := town.idx(x, z)
			if town.cell[i] != TownScript.LANE or town.ground[i] > 2 or town.cell[town.idx(x, z + 1)] != TownScript.SEA or town.thin.has(i):
				continue
			var at := Vector3(x + 0.5, town.top[i], z + 0.5)
			var free: bool = game.pack.dogs.all(func(dog: Node3D) -> bool: return dog.position.distance_to(at) > 2.0)
			if free and absf(at.x - gate.x) >= 6.0 and absf(at.x - gate.x) < absf(best.x - gate.x):
				best = at
	return best


static func _spot(town: TownScript, type: String, tag := "") -> Vector3:
	var row: Dictionary = town.things_of([type]).filter(func(th: Dictionary) -> bool: return tag == "" or th.tag == tag)[0]
	return Vector3(row.x + 0.5, row.y, row.z + 0.5)


static func _stand(body: CharacterBody3D, at: Vector3, toward: Vector3, state := "") -> void:
	body.visible = true
	body.put(at)
	body.position = at
	body.look.feel.carry = false
	body.look.feel.state = state
	body.look.feel.face_override = ""
	body.look.feel.pose_override = ""
	body.look.feel.face_toward(toward)


static func _dusk(game: Node3D) -> DirectionalLight3D:
	var sun: DirectionalLight3D = game.find_children("*", "DirectionalLight3D", true, false).back()
	Look.set_grade("dusk", sun)
	return sun


## Down, with open eyes: nobody sleeps at dusk. The body stands still until the game gives it back its physics.
static func _lie(body: CharacterBody3D, at: Vector3) -> void:
	body.set_physics_process(false)
	body.put(at)
	body.look.feel.carry = false                     # the fish is down
	body.look.feel.state = "asleep"
	body.look.feel.face_override = "calm"


## A spot at his side on the same floor.
static func _spot_beside(town: RefCounted, at: Vector3) -> Vector3:
	for side: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var to := at + side * BESIDE
		var y := Collide.height_at(town, to.x, to.z, at.y + 0.5)
		if not is_nan(y) and absf(y - at.y) < 0.3:
			return to
	return at
