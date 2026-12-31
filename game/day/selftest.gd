extends SceneTree
## Checks one day in the real town: the light, what lies there, the big fish and the sleeping places.
##   godot --headless --fixed-fps 60 --path . --script res://game/day/selftest.gd

const Cat := preload("res://game/cat/cat.gd")
const Pack := preload("res://game/dogs/pack.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Pickup := preload("res://look/town/props_pickup.gd")
const Deal := preload("res://levels/deal.gd")
const TownScript := preload("res://levels/town.gd")

var Day: GDScript           # loaded at run time: the autoload Sound has no name yet while this file compiles
var failed := 0
var town: TownScript
var stage: Dictionary
var world: Node3D
var cat: CharacterBody3D
var pack: Node3D
var day: Node3D
var home: Vector3
var heard: Array = []       # every signal in order: [name, arguments]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	Day = load("res://game/day/day.gd")
	create_timer(200.0).timeout.connect(func() -> void:       # game seconds: a script error stops the checks without quitting
		print("FAIL  the checks did not finish\nRESULT failed=%d" % (failed + 1))
		quit(1))
	physics_frame.connect(OS.delay_msec.bind(1))       # a breath for Jolt's workers, as in levels/collide/selftest.gd
	town = TownScript.new()
	town.load_places()
	stage = Deal.month(1234, town).stages[1]
	Deal.apply(town, stage)
	world = Node3D.new()
	root.add_child(world)
	Collide.build(town, world)
	cat = Cat.new()
	cat.town = town
	cat.control = false
	world.add_child(cat)
	pack = Pack.new()
	world.add_child(pack)
	pack.watch(cat, func() -> bool: return true)
	day = Day.new()
	world.add_child(day)
	day.light_changed.connect(func(left: int) -> void: heard.append(["light", left]))
	day.dusk.connect(func() -> void: heard.append(["dusk"]))
	day.find_taken.connect(func(find: Dictionary, where: Vector3) -> void: heard.append(["find", find, where]))
	day.milk_drunk.connect(func() -> void: heard.append(["milk"]))
	day.big_fish_taken.connect(func() -> void: heard.append(["big"]))
	day.won.connect(func(place: Dictionary) -> void: heard.append(["won", place]))
	home = Day._middle(town.things_of(["home"])[0])

	await _light()
	await _ground()
	await _small()
	await _finds()
	await _bait()
	await _full()
	await _leader()
	await _eating()
	await _beds()
	await _again()

	print("RESULT failed=%d" % failed)
	world.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)                                # real time: with a fixed frame rate a timer of the tree's would pass at once
	await process_frame
	quit(1 if failed > 0 else 0)


func _light() -> void:
	await _fresh()
	_ok(day.light == 3 and day.small_fish == 0 and not day.has_big, "a morning has three steps of light and no fish")
	_ok(day.spend("act") and day.spend("loud") and _count("dusk") == 0, "two steps are spent and it is not dusk")
	_ok(day.spend("stop") and day.light == 0 and _count("dusk") == 1, "the third step brings dusk")
	_ok(not day.spend("loud") and day.light == 0 and _count("dusk") == 1, "a fourth is refused, and dusk does not come twice")
	_ok(_lying("find") == 0 and _lying("fish") == stage.fish.size(), "at dusk the finds are gone and the small fish are not")
	await _put(Day._middle(stage.finds[0]), 1.5)
	_ok(_count("find") == 0, "and no find is taken where one lay")


func _ground() -> void:
	await _fresh()
	_ok(_lying("fish") == stage.fish.size() and _lying("find") == 3 and _lying("milk") == stage.milk.size() + 1, "all that was dealt lies in the town")
	var bad: Array = []
	for row: Dictionary in stage.fish + stage.finds + stage.milk:
		var at: Vector3 = Day._middle(row)
		await _put(at, 0.4)
		if not cat.is_on_floor() or not day._on(at):
			bad.append([row.type, at, cat.position])
	_ok(bad.is_empty(), "every small fish, find and milk lies on ground Tux can stand on %s" % [bad])
	bad = []
	for bed: Dictionary in day._beds:
		await _put(Day._middle(bed), 0.4)
		if not cat.is_on_floor() or not day._on(Day._middle(bed)):
			bad.append([bed.tag, cat.position])
	_ok(bad.is_empty() and day._beds.map(func(b: Dictionary) -> String: return b.tag) == ["old", "tomcat", "grey"], "day 1 has the old cat's, the tomcat's and the grey cat's place, all on solid ground %s" % [bad])


func _small() -> void:
	await _fresh()
	await _put(Day._middle(stage.fish[0]))
	_ok(day.small_fish == 1 and _lying("fish") == stage.fish.size() - 1, "walking onto a small fish picks it up, once")
	var milk: Vector3 = Day._middle(stage.milk[0])
	await _put(milk, 1.5)
	_ok(_count("milk") == 0 and _lying("milk") == stage.milk.size() + 1, "milk waits at full hearts")
	day.offer_milk(true)
	await _wait(0.3)
	_ok(_count("milk") == 1 and _lying("milk") == stage.milk.size(), "and is drunk once when Tux is hurt")


func _finds() -> void:
	await _fresh()
	var row: Dictionary = stage.finds[1]
	var at: Vector3 = Day._middle(row)
	await _run_into(at, "find")
	_ok(day.light == 2 and _count("find") == 1 and _first("find")[1].id == row.id and _first("find")[2] == at, "running into it takes it without a stop, and costs one step")
	await _wait(1.5)
	_ok(day.light == 2 and _count("find") == 1, "and only one")
	_ok(day.ham() == null, "no ham hangs in the town on the first day")
	await _put(home)
	day._lay("ham", at, {"which": "1"})
	await _run_into(at, "ham")
	_ok(_lying("ham") == 0 and day.light == 2, "a ham is eaten the same way, and costs no step")


## At a run from a tile beside it: nowhere does he stand still on it.
func _run_into(at: Vector3, what: String) -> void:
	for side: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		if absf(Collide.height_at(town, at.x + side.x, at.z + side.z, at.y + 0.5) - at.y) < 0.1:
			var light: int = day.light
			await _put(at + side * 0.9)
			_ok(day.light == light and _count("won") == 0, "a tile beside the %s nothing happens" % what)
			cat.drive = {"move": Vector2(-side.x, -side.z)}
			await _wait(0.2)
			cat.drive = {}
			return
	_ok(false, "no level ground beside the %s" % what)


func _bait() -> void:
	await _fresh()
	_ok(not day.drop_bait(), "without a small fish there is no bait")
	await _put(Day._middle(stage.fish[0]))
	await _put(home)
	_ok(day.drop_bait() and day.small_fish == 0 and pack.baits.size() == 1, "a small fish is put down and the pack is told")
	await _wait(0.5)
	_ok(day.small_fish == 0, "it stays down while Tux stands on it")
	await _put(home + Vector3(2, 0, 0))
	await _put(home)
	_ok(day.small_fish == 1 and pack.baits.is_empty(), "he takes it back by stepping off and on")
	day.drop_bait()
	var lying := _lying("fish")
	pack.eaten(pack.baits[0])
	_ok(_lying("fish") == lying - 1, "a fish a dog has eaten is gone")
	var dog: Node3D = pack.dogs[0]
	day.dog_flat(dog)
	await _put(dog.position)
	_ok(day.small_fish == 1, "a flattened dog drops a small fish")


func _leader() -> void:
	await _fresh()
	var boss := _boss()
	_ok(boss.look.feel.carry and pack.dogs.filter(func(d: Node3D) -> bool: return d.look.feel.carry) == [boss], "the leader, and no other dog, has the big fish in its mouth")
	await _put(boss.position, 0.5)
	_ok(not day.has_big, "it cannot be taken from its mouth")
	boss.set_down("flat")
	day.dog_flat(boss)
	await _wait(0.5)
	_ok(not boss.look.feel.carry and day._big != null and not day.has_big and day.light == 3, "flattened, it drops the fish, and the light lasts")
	var at: Vector3 = day._big.position
	_ok(absf(Collide.height_at(town, at.x, at.z, at.y + 0.5) - at.y) < 0.15, "the fish lies on solid ground")
	await _put(home)
	await _put(at)
	_ok(cat.carry and day.has_big and day._big == null, "walking onto it puts it in his mouth")
	_ok(day.light == 0 and _names(["big", "dusk"]) == ["big", "dusk"], "that ends the light: big_fish_taken, then dusk")
	await _put(home)
	day.put_down()
	await _wait(0.5)
	_ok(not cat.carry and not day.has_big and day._big.position.distance_to(cat.position) < 0.1, "put down, it lies at his feet and stays there")
	await _put(home + Vector3(2, 0, 0))
	await _put(home)
	_ok(cat.carry and day.has_big, "he picks it up again after stepping off")
	_ok(_count("big") == 1 and _count("dusk") == 1, "with no second big_fish_taken and no second dusk")


func _eating() -> void:
	await _fresh()
	var boss := _boss()
	for turn in 2:              # the first time nobody takes the fish, the second time Tux does
		pack.bait(boss.position + Vector3(0.5, 0, 0))
		for i in 240:
			await physics_frame
			if day._big != null:
				break
		_ok(day._big != null and boss.mind == "eat" and not boss.look.feel.carry, "eating bait, the leader lays the big fish down")
		if turn == 0:
			for i in 400:
				await physics_frame
				if boss.mind != "eat":
					break
			await _wait(0.1)
			_ok(boss.look.feel.carry and day._big == null and _count("big") == 0, "and takes it up again when it has eaten")
	await _put(day._big.position)
	_ok(day.has_big and boss.mind == "eat", "Tux can take it while the leader eats")
	await _put(home)
	await _wait(5.0)
	_ok(day.has_big and not boss.look.feel.carry, "and then the leader has none")


func _beds() -> void:
	await _fresh()
	var bed: Dictionary = town.things_of(["sleep"]).filter(func(b: Dictionary) -> bool: return b.tag == "tomcat")[0]
	await _put(Day._middle(bed), 1.5)
	_ok(_count("won") == 0, "without the fish a sleeping place does nothing")
	await _take_the_fish()
	var shut: Dictionary = town.things_of(["sleep"]).filter(func(b: Dictionary) -> bool: return b.tag == "kitten")[0]
	await _put(Day._middle(shut), 1.5)
	_ok(_count("won") == 0, "the kitten's hole is no sleeping place on the first day")
	day.home_yet = func(_tag: String) -> bool: return false
	await _run_into(Day._middle(bed), "empty bed")
	_ok(_count("won") == 0 and day.has_big, "running over a bed with no cat in it ends no day")
	day.put_down()
	_ok(_count("won") == 1, "with the fish laid down on it he sleeps there alone")
	await _fresh()
	await _take_the_fish()
	day.home_yet = func(_tag: String) -> bool: return true
	await _put(Day._middle(bed) + Vector3(0.9, 0.0, 0.0), 0.1)
	_ok(_count("won") == 1 and _first("won")[1].tag == "tomcat", "beside the cat the fish is given at once: %d" % _count("won"))
	await _wait(2.5)
	_ok(_count("won") == 1, "and once")


## The owner: "having 20 fish is too much".
func _full() -> void:
	await _fresh()
	var said: Array = []
	day.refused.connect(func(what: String) -> void: said.append(what))
	day.small_fish = day.CARRIES
	var lying := _lying("fish")
	await _put(Day._middle(stage.fish[0]), 1.0)
	_ok(day.small_fish == day.CARRIES and _lying("fish") == lying and said == ["fish"], "with %d small fish the next one stays, and he is told once: %s" % [day.CARRIES, said])
	await _put(Day._middle(stage.milk[0]), 1.0)
	_ok(said == ["fish", "milk"], "milk at full hearts says why it stays: %s" % [said])
	day.eat()
	_ok(day.small_fish == day.CARRIES - 1, "a small fish he eats is gone")


func _again() -> void:
	await _fresh()
	await _put(Day._middle(stage.fish[0]))
	await _put(Day._middle(stage.finds[0]))
	day.drop_bait()
	day.dog_flat(pack.dogs[0])
	await _take_the_fish()
	await _fresh()
	_ok(day.light == 3 and day.small_fish == 0 and not day.has_big and not cat.carry and day._big == null, "a new morning: the light, the fish and his mouth as they were")
	_ok(_lying("fish") == stage.fish.size() and _lying("find") == 3 and _lying("milk") == stage.milk.size() + 1 and day.get_children().filter(func(n: Node) -> bool: return n is Pickup).size() == day._things.size(), "everything lies where it was dealt, and nothing else")
	_ok(_boss().look.feel.carry, "and the leader has the big fish")
	await _take_the_fish()
	_ok(_count("big") == 1 and _count("dusk") == 1, "taking it again ends this day's light")


## The same morning again, with Tux at home.
func _fresh() -> void:
	cat.put(home)
	pack.start(town, stage)
	day.start(town, stage, cat, pack, {})
	heard = []
	await _wait(0.2)


func _take_the_fish() -> void:
	var boss := _boss()
	boss.set_down("flat")
	day.dog_flat(boss)
	await _wait(0.1)
	await _put(day._big.position)


func _boss() -> Node3D:
	return pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "leader")[0]


func _put(at: Vector3, seconds := 0.2) -> void:
	cat.put(at)
	await _wait(seconds)


func _wait(seconds: float) -> void:
	for i in roundi(seconds * Engine.physics_ticks_per_second):
		await physics_frame


func _lying(what: String) -> int:
	return day._things.filter(func(t: Dictionary) -> bool: return t.what == what).size()


func _count(what: String) -> int:
	return _names([what]).size()


func _names(which: Array) -> Array:
	return heard.map(func(h: Array) -> String: return h[0]).filter(func(n: String) -> bool: return n in which)


func _first(what: String) -> Array:
	for h: Array in heard:
		if h[0] == what:
			return h
	return ["", {}, Vector3.INF]


func _ok(good: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if good else "FAIL", what])
	failed += int(not good)
