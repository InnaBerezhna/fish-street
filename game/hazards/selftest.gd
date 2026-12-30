extends SceneTree
## The troubles of the roofs, in the real main scene with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/hazards/selftest.gd
## Day 1 of seed 1234 deals four flocks and nothing else, so the crow, the strips, the live wire and the wet tin
## are tested on days that the same deal gives to other seeds.

const Deal := preload("res://levels/deal.gd")
const Kit := preload("res://look/town/kit.gd")
const TownScript := preload("res://levels/town.gd")

var failed := 0
var main: Node3D
var hz: Node3D
var cat: CharacterBody3D
var noises: Array = []
var hurts: Array = []
var throws: Array = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(1)
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _wait(0.3)

	_day(1234, 1)
	_dealt("day 1 of seed 1234")
	await _pigeons()

	_day(7, 2)
	_dealt("day 2 of seed 7")
	await _crow()

	_day(1, 2)
	_dealt("day 2 of seed 1")
	await _strips()
	await _wires()
	await _again()

	_day(1234, 3)
	_dealt("day 3 of seed 1234")
	await _wet()

	var all: Dictionary = _month(1).stages[2].duplicate(true)      # every strip of the map at once: none may be a trap
	all.troubles = []
	var whole := TownScript.new()
	whole.load_places()
	for th: Dictionary in whole.things_of(["tiles"]):
		all.troubles.append({"row": th.id, "type": "tiles", "x": th.x, "z": th.z, "w": th.w, "d": th.d, "y": th.y, "place": th.place})
	_stage(all)
	await _no_trap()

	print("RESULT failed=%d" % failed)
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/marks/flat.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


# ---------- the parts ----------

func _dealt(what: String) -> void:
	var here := {"pigeons": [], "crow": [], "tiles": [], "wire": []}
	for f: Dictionary in hz.flocks: here.pigeons.append(f.box.position)
	for c: Dictionary in hz.crows: here.crow.append(c.box.position)
	for s: Dictionary in hz.strips: here.tiles.append(s.box.position)
	for w: Dictionary in hz.wires:
		if w.live: here.wire.append(w.box.position)
	var dealt := {"pigeons": [], "crow": [], "tiles": [], "wire": []}
	for e: Dictionary in main.stage.troubles:
		dealt[e.type].append(Vector2i(e.x, e.z))
	for list: Array in here.values() + dealt.values():
		list.sort()
	_ok(here == dealt and not main.stage.troubles.is_empty(), "%s: each trouble stands where the deal put it: %s" % [what, here])


func _pigeons() -> void:
	var f: Dictionary = hz.flocks.filter(func(a: Dictionary) -> bool: return a.box.position == Vector2i(190, 11))[0]
	var way := _runway(f.at)
	_ok(way != Vector3.ZERO, "the roof with the flock has room for a run")
	cat.put(f.at - way * 3.9)
	await _wait(0.2)
	_clear()
	await _go(way, 1.3, true)
	_ok(throws.is_empty() and noises.is_empty() and not f.gone, "a sneak past the pigeons leaves them be")
	cat.put(f.at - way * 3.9)
	await _wait(0.2)
	_clear()
	hz.frozen = true
	await _go(way, 0.4)
	_ok(throws.is_empty(), "frozen, a run does not flush them")
	hz.frozen = false
	cat.put(f.at - way * 3.9)
	await _wait(0.2)
	_clear()
	var from := Vector3.INF
	cat.drive = _input(way)
	for i in 60:
		await physics_frame
		if not throws.is_empty():
			from = cat.position
			break
	_ok(throws == ["pigeons"], "a run past them bursts them up: %s" % [throws])
	_ok(from != Vector3.INF and from.distance_to(f.at) > 1.5 and from.distance_to(f.at) < 2.8, "within 2 tiles of their tile: %.1f" % from.distance_to(f.at))
	_ok(noises.size() == 1 and noises[0][1] == 8.0 and noises[0][0].y < f.at.y - 1.0, "and the dogs on the ground below hear a crash: %s" % [noises])
	await _wait(0.42)
	var back := (cat.position - from).dot(-way)
	_ok(back > 1.9 and back < 3.0, "he is thrown 2.5 tiles back though he pushes on: %.2f" % back)
	cat.drive = _still()
	await _wait(1.2)
	_ok(f.birds.all(func(b: Node3D) -> bool: return not b.visible), "the flock has flown")
	hz.start(main.town, main.stage, cat, main.dressed)
	_ok(hz.flocks.size() == 4 and hz.flocks.all(func(a: Dictionary) -> bool: return not a.gone), "a new morning brings it back")


func _crow() -> void:
	var c: Dictionary = hz.crows.filter(func(a: Dictionary) -> bool: return a.box.position == Vector2i(208, 2))[0]
	var town = main.town
	var open := Vector3.INF
	var by := Vector3.INF
	for z in range(c.box.position.y, c.box.end.y):
		for x in range(c.box.position.x, c.box.end.x):
			if town.top[town.idx(x, z)] != int(c.y) or hz.strips.any(func(s: Dictionary) -> bool: return s.box.has_point(Vector2i(x, z))):
				continue
			var at := Vector3(x + 0.5, c.y, z + 0.5)
			cat.position = at
			if hz._covered(c.y): by = at
			else: open = at
	_ok(open != Vector3.INF and by != Vector3.INF, "the crow's roof has open tiles and tiles beside a chimney")
	var shade: Vector3 = c.ring.position
	await _wait(0.4)
	_ok(c.ring.position.distance_to(shade) > 0.1 and absf(c.ring.position.y - c.y) < 0.1, "its ring shadow circles on the roof")
	cat.put(open)
	c.wait = 0.2
	_clear()
	await _until(func() -> bool: return c.caw > 0.0, 1.0)
	_ok(c.mark.visible and throws.is_empty(), "it caws, and the mark shows where it will strike")
	var t := 0.0
	var from := cat.position
	while throws.is_empty() and t < 1.5:
		await physics_frame
		t += _tick()
	_ok(throws == ["crow"] and absf(t - 0.8) < 0.08, "the dive hits a cat in the open 0.8 s after the caw: %s %.2f" % [throws, t])
	await _wait(0.47)
	var far := Vector2(cat.position.x - from.x, cat.position.z - from.z).length()
	_ok(far > 2.2 and far < 3.8, "and throws him 3 tiles: %.2f" % far)
	_ok(c.wait >= 2.0 and c.wait <= 5.0, "the next is 3 to 5 seconds off")
	await _wait(1.0)
	cat.put(by)
	c.wait = 0.0
	_clear()
	await _wait(1.5)
	_ok(throws.is_empty() and c.caw <= 0.0, "beside a chimney he is left alone")
	cat.put(open)
	await _until(func() -> bool: return c.caw > 0.0, 1.0)
	cat.put(by)
	await _wait(1.2)
	_ok(throws.is_empty() and c.caw <= 0.0, "it misses a cat that moved")
	cat.put(open)
	c.wait = 0.0
	await _until(func() -> bool: return c.caw > 0.0, 1.0)
	hz.frozen = true
	await _wait(1.2)
	_ok(throws.is_empty(), "frozen, the dive hangs in the air")
	hz.frozen = false
	await _wait(1.0)
	_ok(throws == ["crow"], "and goes on after")


func _strips() -> void:
	var s: Dictionary = hz.strips.filter(func(a: Dictionary) -> bool: return a.box.position == Vector2i(153, 23))[0]
	for c: Dictionary in hz.crows:
		c.wait = 1000.0
	_ok(s.piece != null and s.piece.is_visible_in_tree(), "the cracked strip is drawn")
	var at := Vector3(153.5, s.y, 25.5)
	cat.put(at)
	await _until(func() -> bool: return s.t > 0.0, 0.5)
	_clear()
	hz.frozen = true
	await _wait(0.6)
	_ok(not s.broken, "frozen, the strip holds")
	hz.frozen = false
	var before := cat.position.y
	await _wait(0.25)
	_ok(not s.broken and absf(cat.position.y - before) < 0.05, "it holds for less than 0.35 s")
	await _wait(0.2)
	_ok(s.broken and noises.size() == 1, "then it gives way, and the crash is heard below: %s" % [noises])
	await _wait(1.2)
	_ok(cat.position.y < before - 2.5, "and he is down in the lane: %.1f lower" % (before - cat.position.y))
	_ok(not s.piece.visible, "the strip is gone from the roof")
	hz.start(main.town, main.stage, cat, main.dressed)
	cat.put(at + Vector3.UP * 0.5)
	await _wait(0.25)
	_ok(hz.strips.all(func(a: Dictionary) -> bool: return not a.broken and a.piece.visible) and absf(cat.position.y - at.y) < 0.1, "a new morning mends the strip, and it carries him again")


func _wires() -> void:
	for c: Dictionary in hz.crows:
		c.wait = 1000.0
	var live: Dictionary = hz.wires.filter(func(a: Dictionary) -> bool: return a.live)[0]
	var plain: Dictionary = hz.wires.filter(func(a: Dictionary) -> bool: return a.type == "wire" and a.box.position == Vector2i(30, 10))[0]
	_ok(live.bolts.size() == 2 and plain.bolts.is_empty(), "the live wire wears its two bolts and no other does")
	var on := Vector3(plain.box.position.x + 1.5, plain.y, plain.box.position.y + 0.5)
	cat.put(on)
	await _wait(0.3)
	_ok(absf(cat.position.y - plain.y) < 0.1, "he stands on the wire")
	_clear()
	await _go(Vector3.RIGHT, 0.7, true)
	_ok(throws.is_empty() and absf(cat.position.y - plain.y) < 0.1, "a walk along it holds")
	cat.put(on)
	await _wait(0.2)
	_clear()
	await _go(Vector3.RIGHT, 0.5)
	await _wait(0.6)
	_ok(throws == ["wire"] and cat.position.y < plain.y - 1.0, "a run is shaken off: %s, %.1f lower" % [throws, plain.y - cat.position.y])

	cat.put(Vector3(live.box.position.x + 3.5, live.y, live.box.position.y + 0.5))
	live.clock = 0.0
	Kit.set_live(live.piece, false)
	_clear()
	await _wait(1.7)
	_ok(hurts.is_empty() and not live.piece.get_node("Sparks").visible, "the live wire is safe for 1.8 s")
	await _wait(0.2)
	_ok(hurts == ["wire"] and live.piece.get_node("Sparks").visible, "then it sparks, and it hurts: %s" % [hurts])
	await _wait(1.0)
	_ok(hurts.size() == 1, "once in one burst")
	await _wait(0.3)
	_ok(not live.piece.get_node("Sparks").visible, "the sparks stop after 1.2 s")
	await _wait(1.0)
	_ok(hurts.size() == 1, "and between them it does not hurt")
	hz.frozen = true
	await _wait(3.0)
	_ok(hurts.size() == 1, "frozen, it does not spark")
	hz.frozen = false


func _again() -> void:
	hz.start(main.town, main.stage, cat, main.dressed)
	_dealt("started again")
	_ok(hz.crows.all(func(c: Dictionary) -> bool: return c.caw == 0.0 and c.bird.state == "circle"), "every crow circles again")


func _wet() -> void:
	var r: Array = hz.wet.filter(func(a: Rect2i) -> bool: return a.position == Vector2i(107, 21))
	_ok(r.size() == 1, "the tin roof by the laundry is wet and shows its water")
	var top: float = main.town.top[main.town.idx(107, 21)]
	var tin := Vector3(108.0, top, 21.5)
	var slow := await _turn(tin)
	_ok(cat.grip < 0.4, "the paws do not hold on it")
	hz.frozen = true
	_ok(cat.grip == 1.0, "frozen, they do")
	hz.frozen = false
	var dry := await _turn(Vector3(113.0, main.town.top[main.town.idx(113, 9)], 9.5))
	_ok(cat.grip == 1.0, "off the tin the paws hold again")
	_ok(dry > 0.0 and slow >= dry * 3.0, "a full turn on wet tin takes three times as long: %.2f s against %.2f s" % [slow, dry])


## Seconds from a run one way to a run the other way.
func _turn(at: Vector3) -> float:
	cat.put(at)
	await _wait(0.15)
	cat._run = Vector2(0, 7.5)
	cat.drive = _input(Vector3.FORWARD)
	var t := 0.0
	while cat._run.y > -7.4 and t < 2.0:
		await physics_frame
		t += _tick()
	cat.drive = _still()
	return t


func _no_trap() -> void:
	var stuck: Array = []
	var high: Array = []
	for s: Dictionary in hz.strips:
		for t: Vector2i in [s.box.position, s.box.position + s.box.size / 2, s.box.end - Vector2i.ONE]:
			if not s.broken:
				cat.put(Vector3(t.x + 0.5, s.y, t.y + 0.5))
				await _until(func() -> bool: return s.broken, 1.0)
			else:
				cat.put(Vector3(t.x + 0.5, s.y, t.y + 0.5))
			await _wait(1.3)
			if not cat.is_on_floor():
				stuck.append([s.box.position, t, cat.position])
			if cat.position.y > s.y - 1.5:
				high.append([s.box.position, t, cat.position])
	_ok(hz.strips.size() == 10, "all the strips of the map: %d" % hz.strips.size())
	_ok(stuck.is_empty(), "nobody is wedged under one: %s" % [stuck])
	_ok(high.is_empty(), "and each drops him: %s" % [high])


# ---------- the tools ----------

func _month(seed_value: int) -> Dictionary:
	var fresh := TownScript.new()
	fresh.load_places()
	return Deal.month(seed_value, fresh)


func _day(seed_value: int, index: int) -> void:
	_stage(_month(seed_value).stages[index])


func _stage(stage: Dictionary) -> void:
	main.month.stages[1] = stage
	main.day(1)
	cat = main.cat
	hz = main.hazards
	hz.noise.connect(func(at: Vector3, r: float) -> void: noises.append([at, r]))
	hz.hurt.connect(func(by: String) -> void: hurts.append(by))
	hz.thrown.connect(func(by: String) -> void: throws.append(by))
	for other: Node in [main.pack, main.today, main.cats, main.ways]:          # only the roofs are tested here
		other.process_mode = Node.PROCESS_MODE_DISABLED
	cat.dogs = []
	cat.drive = _still()


## A way to run 4 tiles up to a place and 2 past it, all on one level.
func _runway(at: Vector3) -> Vector3:
	for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var level := true
		for k in range(-4, 2):
			var p := at + dir * k
			level = level and main.town.top[main.town.idx(int(p.x), int(p.z))] == int(at.y)
		if level:
			return dir
	return Vector3.ZERO


func _still() -> Dictionary:
	return {"move": Vector2.ZERO}


func _input(dir: Vector3, sneak := false) -> Dictionary:
	return {"move": Vector2(dir.x, dir.z), "sneak": sneak}


func _go(dir: Vector3, seconds: float, sneak := false) -> void:
	cat.drive = _input(dir, sneak)
	await _wait(seconds)
	cat.drive = _still()


func _clear() -> void:
	noises.clear()
	hurts.clear()
	throws.clear()


func _until(yes: Callable, longest: float) -> void:
	var t := 0.0
	while not yes.call() and t < longest:
		await physics_frame
		t += _tick()


func _wait(seconds: float) -> void:
	var t := 0.0
	while t < seconds - 0.001:
		await physics_frame
		t += _tick()


## The game's own time: a hit-stop after a hard landing slows it.
func _tick() -> float:
	return root.get_physics_process_delta_time()


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
