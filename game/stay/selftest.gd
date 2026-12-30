extends SceneTree
## The track and the day without you, in the real main scene with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/stay/selftest.gd

const FAST := 8                   # the days run this much faster than the frames, in the game's own steps of 1/120
const Track := preload("res://game/stay/track.gd")

var failed := 0
var main: Node3D
var Stay: GDScript                 # loaded late: it names the autoloads, which a script run this way does not have yet


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	Engine.max_physics_steps_per_frame = 2 * FAST
	Stay = load("res://game/stay/stay.gd")
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _wait(0.5)
	await _track()

	var ways: Dictionary = main.month.kitten_ways
	for way: String in ["roofs", "ground", "dogs"]:
		await _day(way, ways[way], true, "")
	await _day("ground", [ways.ground[0]], false, ways.ground[1])
	await _day("dogs", ways.dogs.slice(1), false, ways.dogs[0], "tom")
	await _day("", ["terrier", "hound", "whippet", "bulldog"], false, "")
	await _skip()

	print("RESULT failed=%d" % failed)
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


func _track() -> void:
	var track := Track.new()
	main.add_child(track)
	_ok(track.most() == "", "a month with no time in it has no way")
	for want: Array in [["roofs", 6, 99], ["ledges", 2, 5], ["ground", 0, 0]]:
		main.cat.put(_top(want[1], want[2]))
		await _wait(0.3)
		var before: Dictionary = track.time.duplicate()
		await _wait(1.0)
		for bin: String in track.time:
			var more: float = track.time[bin] - before[bin]
			_ok(absf(more - (1.0 if bin == want[0] else 0.0)) < 0.05, "a second on the %s adds %.2f to %s" % [want[0], more, bin])
	main.cat.put(_top(0, 0))
	await _wait(0.3)
	var ground: float = track.time.ground
	main.cat.drive = {"move": Vector2.ZERO, "jump": true, "held": true}
	await _wait(0.5)
	main.cat.drive = {}
	_ok(track.time.ground - ground > 0.45, "a jump belongs to the place it left")
	track.set_physics_process(false)
	track.time = {"roofs": 40.0, "ledges": 25.0, "ground": 30.0, "dogs": 5.0}
	_ok(track.most() == "", "40 percent is not more than 40 percent")
	track.time.roofs = 45.0
	_ok(track.most() == "roofs", "45 of 105 is the roofs")
	track.time.dogs = 80.0
	_ok(track.most() == "dogs", "and with 80 in fights it is the dogs")
	track.finished("hound")
	track.finished("hound")
	track.fight()
	_ok(track.kinds == ["hound"], "a kind is finished once")
	var rows: Array = track.played()
	_ok(rows.all(func(r: Array) -> bool: return r.size() == 2 and r[1] is String) and rows[3][1] == "44%" and rows[4][1] == "1" and rows[5][1] == "1", "the end card's rows: %s" % [rows])
	track.queue_free()


## One whole day without Tux.
func _day(way: String, kinds: Array, out: bool, stopped_by: String, behind := "") -> void:
	var track := _month(way, kinds)
	Engine.time_scale = FAST
	Engine.physics_ticks_per_second = 120 * FAST
	var ticks := Engine.get_physics_frames()
	var got: Dictionary = await Stay.play(main, track, behind)
	var seconds := float(Engine.get_physics_frames() - ticks) / 120.0
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 120
	var stay := main.get_node("Stay")
	var at: Vector3 = stay.kitten.position
	var name := "by \"%s\" knowing %s" % [way, kinds]
	_ok(got == {"out": out, "way": way, "stopped_by": stopped_by}, "%s: %s" % [name, got])
	_ok(seconds >= 39.9 and seconds <= 60.0, "  in %.1f seconds" % seconds)
	var end: Vector3 = main.ways.where.road + stay.OUT if out else stay._spot("corner")
	_ok(at.distance_to(end) < 0.3, "  the kitten ends %s: %s" % ["on the road out" if out else "at the corner", at])
	_ok(out or stay.kitten.look.feel.state == "sit", "  and sits only at the corner")
	_ok(not main.cat.visible and main.pack.dogs.all(func(d: Node3D) -> bool: return not d.has_noticed), "  Tux is not in it and no dog hunts")
	if not main.month.kitten_ways.get(way, []).is_empty():
		var first: String = main.month.kitten_ways[way][0]
		var flat: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.down == "flat").map(func(d: Node3D) -> String: return d.kind)
		_ok(flat == ([first] if first != stopped_by else []), "  the first dog of its way goes flat only if it has finished that kind: %s" % [flat])
	if behind != "":
		_ok(stay.tom.position.distance_to(at) < 9.0, "  the cat of two nights is behind it: %.1f" % stay.tom.position.distance_to(at))
		_ok(not main.cats.get(behind).visible, "  and is there once")


## The pause button, held for a second.
func _skip() -> void:
	var track := _month("roofs", main.month.kitten_ways.roofs)
	var got := []
	var ticks := Engine.get_physics_frames()
	(func() -> void: got.append(await Stay.play(main, track))).call()
	await _wait(5.0)
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.physical_keycode = KEY_ESCAPE
	key.pressed = true
	Input.parse_input_event(key)
	await _wait(1.5)
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	var seconds := float(Engine.get_physics_frames() - ticks) / 120.0
	_ok(got.size() == 1 and got[0].out and seconds < 8.0, "held for a second the pause button ends it, with the same end: %s" % [got])
	_ok(main.get_node("Stay").kitten.position.distance_to(main.ways.where.road + main.get_node("Stay").OUT) < 0.3, "and the kitten is on the road out")
	_ok(not main.screens.up(), "and no pause card opens")


## The last day's morning, and a month played this way.
func _month(way: String, kinds: Array) -> Node:
	if main.has_node("Stay"):
		main.get_node("Stay").free()
		for node: Node in [main.cat, main.flow, main.today, main.ways]:      # the game itself deals a new month; the same town is quicker here
			node.process_mode = Node.PROCESS_MODE_INHERIT
		main.cat.visible = true
		main.pack.cat = main.cat
		main.cats.set_physics_process(true)
		main.set_process(true)
		main.set_process_unhandled_input(true)
		main.morning()
	else:
		main.day(4)
	var track := Track.new()
	for bin: String in track.time:
		track.time[bin] = 60.0 if bin == way else 10.0
	for kind: String in kinds:
		track.finished(kind)
	root.add_child(track)
	track.set_physics_process(false)
	return track


## The middle of the nearest open top so many tiles over its own ground, away from its edges.
func _top(low: int, high: int) -> Vector3:
	var town = main.town
	var best := Vector3.INF
	var home: Vector3 = main.cat.position
	for z in range(1, town.d - 1):
		for x in range(1, town.w - 1):
			var i: int = town.idx(x, z)
			var up: int = town.top[i] - town.ground[i]
			if not town.standable(i) or up < low or up > high or town.stair_dir[i] > 0 or town.gate_weight(i) > 0:
				continue
			var open := true
			for n: int in [i, i - 1, i + 1, i - town.w, i + town.w]:
				if town.top[n] != town.top[i] or town.thin.has(n) or not town.standable(n):
					open = false
			var at := Vector3(x + 0.5, town.top[i], z + 0.5)
			if open and at.distance_to(home) < best.distance_to(home) \
					and main.pack.dogs.all(func(d: Node3D) -> bool: return d.position.distance_to(at) > 12.0):
				best = at
	return best


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
