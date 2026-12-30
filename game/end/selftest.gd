extends SceneTree
## The ways out and the dusk frame, in the real main scene with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/end/selftest.gd

const Collide := preload("res://levels/collide/collide.gd")

var failed := 0
var main: Node3D
var tries: Array = []        # [way, passed, reached, needed]
var outs: Array = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	main = load("res://game/main.tscn").instantiate()
	if not "cats" in main:                            # until the game's scene holds the other cats
		var with_cats := GDScript.new()
		with_cats.source_code = 'extends "res://game/main.gd"\nvar cats := {}\n'
		with_cats.reload()
		main.set_script(with_cats)
	main.with_title = false
	root.add_child(main)
	await create_timer(0.3).timeout
	var cat: CharacterBody3D = main.cat
	var town = main.town
	var roof: Dictionary = town.things_of(["home"])[0]      # the first morning begins in the lane under it
	var home := Vector3(roof.x + 0.5, roof.y, roof.z + 0.5)

	# the three numbers
	var ways: Node3D = load("res://game/end/ways.gd").new()
	main.add_child(ways)
	ways.start(town, cat, main.pack)
	ways.start(town, cat, main.pack)
	await process_frame
	await process_frame
	ways.tried.connect(func(way: String, passed: bool, reached: float, needed: float) -> void: tries.append([way, passed, reached, needed]))
	ways.out.connect(func(way: String) -> void: outs.append(way))
	_ok(ways.where.size() == 3 and ways.get_child_count() == 3, "three numbers stand, and a second start does not double them: %d" % ways.get_child_count())
	_ok(main.month.stages[4].leader.n == 20, "the last day's leader is the 20 the road wears")
	for want: Array in [["road", "20"], ["wall", "9"], ["shutter", "7"]]:
		var way: String = want[0]
		var at: Vector3 = ways.where.get(way, Vector3.ZERO)
		var number := ways.get_node_or_null(way)
		_ok(number != null and number.get_child(0).text == want[1], "the %s wears %s" % want)
		_ok(number != null and Vector2(number.position.x - at.x, number.position.z - at.z).length() < 0.1, "its number stands at the %s" % way)
		var floor_y := Collide.height_at(town, at.x, at.z, at.y + 0.5)
		_ok(absf(floor_y - at.y) < 0.1, "the %s is on solid ground: %s" % [way, at])
		_ok(ways.nearest(at + Vector3(-2 if way == "wall" else 2, 0, 1)) == way, "a spot beside it belongs to the %s" % way)
	_ok(ways.where.road.x < 3.0 and ways.where.wall.x > town.w - 4.0, "the road and the wall are the two ends of the town")
	_ok(ways.nearest(home) == "", "home belongs to no way")
	_ok(ways.nearest(home, INF) == "shutter", "with no limit home's nearest is the shutter")

	# the shutter
	var door: Vector3 = ways.where.shutter
	_ok(ways.at_shutter(door + Vector3(0, 0, 1.2)) and not ways.at_shutter(door + Vector3(0, 0, 3)) and not ways.at_shutter(home), "he is at the shutter only in front of it")
	_ok(not ways.at_shutter(door + Vector3(3.0, 0, 1.0)), "and not at the gate beside it")
	_ok(not ways.try_shutter(2) and tries == [["shutter", false, 2.0, 7.0]] and outs.is_empty(), "a Push of 2 does not lift it: %s" % [tries])
	_ok(not ways.try_shutter(6), "nor does 6")
	_ok(ways.try_shutter(7) and outs == ["shutter"], "a Push of 7 does: a tie passes")

	# the wall, with real bounces off the real awning
	await _bounce(ways, 0.0, false)
	_ok(tries.is_empty() and outs.is_empty(), "a plain jump off the awning is no try: %s" % [tries])
	await _bounce(ways, 0.0)
	_ok(tries.size() == 1 and tries[0][0] == "wall" and not tries[0][1] and is_equal_approx(tries[0][2], 4.5) and tries[0][3] == 9.0 and outs.is_empty(), "the first day's bounce is 4.5 of 9: %s" % [tries])
	await _bounce(ways, 4.0)
	_ok(tries.size() == 1 and not tries[0][1] and outs.is_empty(), "8.5 does not pass: %s" % [tries])
	await _bounce(ways, 4.5)
	_ok(tries.size() == 1 and tries[0][1] and is_equal_approx(tries[0][2], 9.0) and outs == ["wall"], "9 of 9 passes: %s %s" % [tries, outs])
	_reset(ways)
	cat.put(ways.where.wall)
	await create_timer(0.3).timeout
	_ok(outs == ["wall"], "a cat that stands on the wall's top is out, once: %s" % [outs])

	# the road
	_reset(ways)
	ways.leader_flat()
	_ok(tries == [["road", true, 20.0, 20.0]] and outs == ["road"], "a flat leader opens the road")

	# the dusk frame at each sleeping place
	var dusk = load("res://game/end/dusk.gd")
	var tom: CharacterBody3D = main.cats.get("tom")
	if tom == null:
		tom = load("res://game/cat/cat.gd").new()
		tom.kind = "tom"
		tom.control = false
		main.add_child(tom)
		main.cats = {"tom": tom}
	for bed: Dictionary in town.things_of(["sleep"]):
		var whose: String = {"tomcat": "tom"}.get(bed.tag, bed.tag)
		var at := Vector3(bed.x + 0.5, bed.y, bed.z + 0.5)
		cat.put(at)
		main.eye = at
		main.zoom = 1.0
		await process_frame
		await process_frame
		var near: float = main.cam.position.distance_to(at)
		var seen := {"frames": 0, "over": false}
		_count(seen)
		await dusk.frame(main, bed, whose)
		seen.over = true
		var took: float = seen.frames / 60.0
		_ok(took >= 4.0 and took < 5.5, "the frame at %s's place holds five seconds: %.1f" % [whose, took])
		_ok(main.cam.position.distance_to(at) > near * 1.5, "the view is further back: %.0f, was %.0f" % [main.cam.position.distance_to(at), near])
		_ok(main.cam.is_position_in_frustum(at), "Tux is in it")
		_ok(cat.position.distance_to(at) < 0.2 and cat.look.feel.pose == "asleep", "Tux lies at the place: %s" % cat.look.feel.pose)
		_ok(cat.look.feel.face == "calm", "with open eyes: %s" % cat.look.feel.face)
		if whose == "tom":
			_ok(tom.position.distance_to(at) < 0.8 and tom.position.distance_to(cat.position) > 0.4 and tom.look.feel.pose == "asleep", "the big tomcat lies against him: %.1f" % tom.position.distance_to(cat.position))
		_ok(load("res://look/look.gd").grade() == "dusk", "in the dusk light")
		_ok(not root.get_node("Sound")._held.has(dusk.PURRS[whose]), "the purr has ended")
		_ok(main.is_processing() and main.pack.cat == cat, "the game goes on")
		load("res://look/look.gd").set_grade("noon")
	await dusk.frame(main, town.things_of(["sleep"])[0], "")
	_ok(root.get_node("Sound")._held.keys().filter(func(held: String) -> bool: return held.begins_with("purr")).is_empty(), "a night for nobody runs too")

	await _last_frames(home)

	print("RESULT failed=%d" % failed)
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


## The month's last frame, for each way out and for "stay".
func _last_frames(home: Vector3) -> void:
	root.size = Vector2i(1920, 1080)                  # with no window it is square, and the view would go back twice as far
	main.day(4)
	await create_timer(0.3).timeout
	var dusk = load("res://game/end/dusk.gd")
	for one: Array in [
			[["tux", "kitten", "grey"], ["tom"], "wall"],
			[["tux", "kitten", "tom"], ["grey"], "shutter"],
			[["tux", "kitten"], ["tom", "grey", "old"], "road"],
			[["kitten", "tom"], ["tux", "grey"], "roofs"],
			[[], ["tux", "kitten", "tom", "grey"], ""]]:
		var name := "%s out, %s" % [one[0], one[2] if one[2] != "" else "no way"]
		var town = main.town
		var bodies := {"tux": main.cat, "kitten": main.cats.kitten, "tom": main.cats.tom, "grey": main.cats.grey, "old": main.cats.old}
		var seen := {"frames": 0, "over": false}
		_count(seen)
		await dusk.last(main, one[0], one[1], one[2])
		seen.over = true
		var took: float = seen.frames / 60.0
		_ok(took > 5.0 and took < 8.0, "%s: about six seconds: %.1f" % [name, took])
		var gate: Vector3 = main.ways.where.get(one[2], main.ways.where.road)
		for who: String in one[0]:
			var body: CharacterBody3D = bodies[who]
			_ok(body.visible and body.position.distance_to(home) > gate.distance_to(home), "%s is out past the way: %s" % [who, body.position])
			_ok(main.cam.is_position_in_frustum(body.position), "and in the frame")
		for who: String in one[1]:
			var body: CharacterBody3D = bodies[who]
			var at := body.position
			match who:
				"tux":
					_ok(body.visible and at.distance_to(home) < 0.5, "Tux is on his roof: %s" % at)
				"kitten":
					var corner: Dictionary = town.things_of(["corner"])[0]
					_ok(body.visible and at.distance_to(Vector3(corner.x + 0.5, corner.y, corner.z + 0.5)) < 0.1, "the kitten sits at the corner")
				"tom":
					var i: int = town.idx(int(at.x), int(at.z))
					_ok(body.visible and town.is_dog_ground(i) and town.cell[i + town.w] == town.SEA and absf(at.y - town.top[i]) < 0.1 and absf(at.x - gate.x) < 20.0, "the big tomcat is on the quay near the way: %s" % at)
				"grey":
					var bell := main.get_node_or_null("Bell")
					_ok(not body.visible and bell != null and main.ways.at_shutter(bell.position), "the grey cat's bell is outside the shutter")
					at = bell.position if bell != null else at
				"old":
					var bed: Dictionary = town.things_of(["sleep"]).filter(func(b: Dictionary) -> bool: return b.tag == "old")[0]
					at = Vector3(bed.x + 0.5, bed.y, bed.z + 0.5)
					_ok(not body.visible, "the old cat's hollow is empty")
			_ok(main.cam.is_position_in_frustum(at), "%s's sign is in the frame" % who)
		for who: String in bodies:
			_ok(who in one[0] or who in one[1] or not bodies[who].visible, "nobody else is seen: %s" % who)
		_ok(not main.street.visible and not main.labels.visible and not main.ways.visible, "no label")
		_ok(load("res://look/look.gd").grade() == "dusk", "in the dusk light")
		_ok(main.zoom < 6.0, "a cat is still more than a dot: %.1f times as far back as in play" % main.zoom)
		for made: String in ["Bell", "RoadOut"]:
			if main.has_node(made):
				main.get_node(made).free()


func _count(seen: Dictionary) -> void:
	while not seen.over:
		await process_frame
		seen.frames += 1


func _reset(ways: Node3D) -> void:
	ways.start(main.town, main.cat, main.pack)
	tries.clear()
	outs.clear()


## Drops Tux on the last awning and jumps from it: timed on the landing, or a second later.
func _bounce(ways: Node3D, leap: float, timed := true) -> void:
	_reset(ways)
	var cat: CharacterBody3D = main.cat
	var cloth: Dictionary = main.town.things_of(["awning"]).filter(func(a: Dictionary) -> bool: return a.x > 230 and a.y == ways.where.wall.y - 9)[0]
	cat.leap = leap
	cat.put(Vector3(cloth.x + 0.8, cloth.y + 3.0, cloth.z + 0.5))
	cat.drive = {"held": true}
	while cat.position.y > cloth.y + 0.5 and cat.position.y < cloth.y + 4.0:
		await physics_frame
	if not timed:
		await create_timer(1.0).timeout
	cat.drive["jump"] = true
	await create_timer(1.6).timeout
	cat.drive = {}
	cat.leap = 0.0


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
