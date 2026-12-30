extends SceneTree
## The troubles of the roofs, in the real main scene with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/hazards/selftest.gd
## It names no seed and no tile: for each kind of trouble it takes the first day the deal gives one that can be
## tested, and it fails if the first SEEDS seeds deal none.

const Deal := preload("res://levels/deal.gd")
const Kit := preload("res://look/town/kit.gd")
const TownScript := preload("res://levels/town.gd")

const SEEDS := 100

var failed := 0
var whole: TownScript              # the map before any deal
var months := {}                   # seed -> its month
var picked: Dictionary             # the row of stage.troubles under test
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

	whole = TownScript.new()
	whole.load_places()

	if _find("a flock with room for a run", "pigeons", func(e: Dictionary) -> bool: return _runway(Vector3(e.x + 0.5, e.y, e.z + 0.5)) != Vector3.ZERO):
		await _pigeons()
		_again()
	if _find("a crow over a roof with a chimney and open tiles", "crow", func(e: Dictionary) -> bool: return _crow_spots(e).size() == 2):
		await _crow()
		_again()
	if _find("a cracked strip beside a lane", "tiles", func(e: Dictionary) -> bool: return _brink(e) != Vector2i(-1, -1)):
		await _strips()
		_again()
	if _find("a live wire", "wire", func(_e: Dictionary) -> bool: return true):
		await _wires()
		_again()
	if _find("a wet day", "", func(_e: Dictionary) -> bool: return true):
		await _wet()

	var all: Dictionary = _month(1).stages[1].duplicate(true)      # every strip of the map at once: none may be a trap
	all.troubles = []
	for th: Dictionary in whole.things_of(["tiles"]):
		all.troubles.append({"row": th.id, "type": "tiles", "x": th.x, "z": th.z, "w": th.w, "d": th.d, "y": th.y, "place": th.place})
	main.month = {"stages": [all, all]}
	_day(1)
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
	var f: Dictionary = _mine(hz.flocks)
	var flocks: int = hz.flocks.size()
	var way := _runway(f.at)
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
	_ok(hz.flocks.size() == flocks and hz.flocks.all(func(a: Dictionary) -> bool: return not a.gone), "a new morning brings it back")


func _crow() -> void:
	var c: Dictionary = _mine(hz.crows)
	c.wait = 1000.0
	var spots := _crow_spots(picked)
	var open: Vector3 = spots[0]
	var by: Vector3 = spots[1]
	var shade: Vector3 = c.ring.position
	await _wait(0.4)
	_ok(c.ring.position.distance_to(shade) > 0.1 and absf(c.ring.position.y - c.y) < 0.1, "its ring shadow circles on the roof")
	cat.put(open)
	c.wait = 0.2
	_clear()
	await _until(func() -> bool: return c.caw > 0.0, 1.0)
	var beside: float = acos(clampf((open.x - c.home.x) / c.bird.circle_radius, -1.0, 1.0))
	c.bird._clock = beside / 0.8 - 0.45 - c.bird._seed                      # it comes from the north, where the roof is clear behind him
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
	var s: Dictionary = _mine(hz.strips)
	_ok(s.piece != null and s.piece.is_visible_in_tree(), "the cracked strip is drawn")
	var tile := _brink(picked)
	var at := Vector3(tile.x + 0.5, s.y, tile.y + 0.5)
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
	var live: Dictionary = _mine(hz.wires)
	var plain: Dictionary = hz.wires.filter(func(a: Dictionary) -> bool: return a.type == "wire" and not a.live)[0]
	_ok(live.live, "the wire the deal names is the live one")
	_ok(live.bolts.size() == 2 and plain.bolts.is_empty(), "the live wire wears its two bolts and no other does")
	var along := Vector3.RIGHT if plain.along_x else Vector3.BACK
	var on := Vector3(plain.box.position.x + 0.5, plain.y, plain.box.position.y + 0.5) + along
	cat.put(on)
	await _wait(0.3)
	_ok(absf(cat.position.y - plain.y) < 0.1, "he stands on the wire")
	_clear()
	await _go(along, 0.7, true)
	_ok(throws.is_empty() and absf(cat.position.y - plain.y) < 0.1, "a walk along it holds")
	cat.put(on)
	await _wait(0.2)
	_clear()
	await _go(along, 0.5)
	await _wait(0.6)
	_ok(throws == ["wire"] and cat.position.y < plain.y - 1.0, "a run is shaken off: %s, %.1f lower" % [throws, plain.y - cat.position.y])

	cat.put(Vector3(live.box.position.x + live.box.size.x * 0.5, live.y, live.box.position.y + live.box.size.y * 0.5))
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
	Kit.set_live(live.piece, true)                     # as if he died in the middle of a burst
	hz.start(main.town, main.stage, cat, main.dressed)
	_ok(not live.piece.get_node("Sparks").visible, "the morning after a death in a burst shows no sparks on a safe wire")


## Every trouble back as dealt, after a part has used them.
func _again() -> void:
	hz.start(main.town, main.stage, cat, main.dressed)
	_dealt("started again")
	_ok(hz.crows.all(func(c: Dictionary) -> bool: return c.caw == 0.0 and c.bird.state == "circle") \
		and hz.strips.all(func(s: Dictionary) -> bool: return not s.broken and s.t < 0.0) \
		and hz.flocks.all(func(f: Dictionary) -> bool: return not f.gone), "and none is spent")


func _wet() -> void:
	var tin := _long(["tin"])
	var roof := _long(["house"])
	_ok(tin != Vector3.INF and roof != Vector3.INF, "the map has a tin roof and a house long enough to turn on")
	_ok(hz.wet.any(func(r: Rect2i) -> bool: return r.has_point(Vector2i(int(tin.x), int(tin.z)))), "the tin roof is wet")
	var slow := await _turn(tin)
	_ok(cat.grip < 0.4, "the paws do not hold on it")
	hz.frozen = true
	_ok(cat.grip == 1.0, "frozen, they do")
	hz.frozen = false
	var dry := await _turn(roof)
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
	if not months.has(seed_value):
		months[seed_value] = Deal.month(seed_value, whole)
	return months[seed_value]


## Builds the first dealt day with a trouble of this type that `fits`, and keeps its row in `picked`. "" asks for a wet day.
func _find(what: String, type: String, fits: Callable) -> bool:
	for n in range(1, SEEDS + 1):
		for i in 5:
			var stage: Dictionary = _month(n).stages[i]
			var rows: Array = stage.troubles.filter(func(e: Dictionary) -> bool: return e.type == type and fits.call(e))
			if rows.is_empty() if type != "" else not stage.wet:
				continue
			picked = rows[0] if type != "" else {}
			main.month = _month(n)
			_day(i)
			for c: Dictionary in hz.crows:             # only the crow under test dives
				c.wait = 1000.0
			_dealt("%s, seed %d, day %d" % [what, n, i])
			return true
	_ok(false, "FINDING FOR THE LEAD: the first %d seeds never deal %s, so it is NOT TESTED" % [SEEDS, what])
	return false


## The game's own entry for the picked row.
func _mine(list: Array) -> Dictionary:
	return list.filter(func(a: Dictionary) -> bool: return a.box.position == Vector2i(picked.x, picked.z))[0]


func _day(index: int) -> void:
	main.day(index)
	cat = main.cat
	hz = main.hazards
	hz.noise.connect(func(at: Vector3, r: float) -> void: noises.append([at, r]))
	hz.hurt.connect(func(by: String) -> void: hurts.append(by))
	hz.thrown.connect(func(by: String) -> void: throws.append(by))
	for other: Node in [main.pack, main.today, main.cats, main.ways]:          # only the roofs are tested here
		other.process_mode = Node.PROCESS_MODE_DISABLED
	cat.dogs = []
	cat.drive = _still()


## The top of a tile of the map, or -99 where a strip could open under the cat.
func _top(x: int, z: int) -> int:
	if not whole.inside(x, z) or whole.things_of(["tiles"]).any(func(th: Dictionary) -> bool: return Rect2i(th.x, th.z, th.w, th.d).has_point(Vector2i(x, z))):
		return -99
	return whole.top[whole.idx(x, z)]


## A way to run 4 tiles up to a place and 1 past it, all on one level.
func _runway(at: Vector3) -> Vector3:
	for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		if range(-4, 2).all(func(k: int) -> bool: return _top(int(at.x + dir.x * k), int(at.z + dir.z * k)) == int(at.y)):
			return dir
	return Vector3.ZERO


## On a crow's roof: a tile with no chimney near and 3 clear tiles south of it, and a tile right beside a chimney. Empty if it lacks either.
func _crow_spots(e: Dictionary) -> Array:
	var chimneys: Array[Vector2i] = []
	for z in range(e.z - 2, e.z + e.d + 2):
		for x in range(e.x - 2, e.x + e.w + 2):
			if whole.inside(x, z) and whole.block_name(whole.idx(x, z)) == "chimney":
				chimneys.append(Vector2i(x, z))
	if chimneys.is_empty():
		return []
	var roof: int = whole.top[whole.idx(chimneys[0].x, chimneys[0].y)] - 2
	var open := Vector3.INF
	var by := Vector3.INF
	for z in range(e.z, e.z + e.d):
		for x in range(e.x, e.x + e.w):
			if _top(x, z) != roof:
				continue
			var near: float = chimneys.map(func(c: Vector2i) -> float: return Vector2(c - Vector2i(x, z)).length()).min()
			if near == 1.0:
				by = Vector3(x + 0.5, roof, z + 0.5)
			elif near >= 2.0 and range(1, 4).all(func(k: int) -> bool: return _top(x, z + k) == roof):
				open = Vector3(x + 0.5, roof, z + 0.5)
	return [open, by] if open != Vector3.INF and by != Vector3.INF else []


## A tile of a strip with a lane or a low top 3 or more below it on one side, or (-1, -1).
func _brink(e: Dictionary) -> Vector2i:
	var box := Rect2i(e.x, e.z, e.w, e.d)
	for z in range(e.z, e.z + e.d):
		for x in range(e.x, e.x + e.w):
			if whole.top[whole.idx(x, z)] != int(e.y):
				continue                               # the strip hangs over a lower ledge here: nobody stands on it
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
				var n := Vector2i(x, z) + d
				if not box.has_point(n) and whole.inside(n.x, n.y) and whole.standable(whole.idx(n.x, n.y)) and whole.top[whole.idx(n.x, n.y)] <= int(e.y) - 3:
					return Vector2i(x, z)
	return Vector2i(-1, -1)


## The middle of a tile of this block with 3 more of the same height south of it, to run and turn on.
func _long(types: Array) -> Vector3:
	for i in whole.w * whole.d:
		var x := i % whole.w
		var z := i / whole.w
		if range(0, 4).all(func(k: int) -> bool: return whole.inside(x, z + k) and whole.block_name(whole.idx(x, z + k)) in types and _top(x, z + k) == whole.top[i]):
			return Vector3(x + 0.5, whole.top[i], z + 0.5)
	return Vector3.INF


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
