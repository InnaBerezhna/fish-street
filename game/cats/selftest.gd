extends SceneTree
## Checks the kitten, the big tomcat and the old cat in the real town. Exits 1 on failure; scan the log for script errors as well.
##   godot --headless --fixed-fps 60 --path . --script res://game/cats/selftest.gd

const Cats := preload("res://game/cats/cats.gd")
const Cat := preload("res://game/cat/cat.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Deal := preload("res://levels/deal.gd")
const TownScript := preload("res://levels/town.gd")

var town: TownScript
var stage: Dictionary
var world: Node3D
var tux: CharacterBody3D
var cats: Cats
var heard: Array = []
var cries := 0
var failed := 0


func _initialize() -> void:
	await process_frame                                        # before the first frame no node gets its _ready
	Engine.physics_ticks_per_second = 120                      # as in the game
	town = TownScript.new()
	town.load_places()
	stage = Deal.month(1234, town).stages[1]
	town = TownScript.new()
	town.load_places()
	Deal.apply(town, stage)
	world = Node3D.new()
	root.add_child(world)
	Collide.build(town, world)
	tux = Cat.new()
	tux.town = town
	tux.control = false
	world.add_child(tux)
	cats = Cats.new()
	world.add_child(cats)
	cats.kitten_cries.connect(func() -> void: cries += 1)
	cats.act_done.connect(func(who: String) -> void: heard.append(who))
	cats.stop_walked.connect(func(k: int) -> void: heard.append("walked %d" % k))
	cats.stop_lost.connect(func(k: int) -> void: heard.append("lost %d" % k))
	await morning()
	await places()
	await kitten()
	await tomcat()
	await freeze()
	await old_cat()
	await again()
	print("RESULT failed=%d" % failed)
	world.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                             # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


func ok(good: bool, what: String) -> void:
	print(("ok    " if good else "FAIL  ") + what)
	failed += int(not good)


func secs(s: float) -> void:
	for i in roundi(s * 120.0):
		await physics_frame


## Seconds until `what` is true, or -1 after `most` seconds.
func until(what: Callable, most: float) -> float:
	for i in roundi(most * 120.0):
		if what.call():
			return i / 120.0
		await physics_frame
	return -1.0


func morning() -> void:
	tux.drive = {"move": Vector2.ZERO}
	tux.put(spot("home"))
	cats.start(town, stage, tux)
	heard.clear()
	cries = 0
	await secs(1.0)


func spot(type: String, tag := "") -> Vector3:
	for th: Dictionary in town.things_of([type]):
		if th.tag == tag:
			return Vector3(th.x + 0.5, th.y, th.z + 0.5)
	return Vector3.INF


func top(x: float, z: float) -> Vector3:
	return Vector3(x, town.top[town.idx(floori(x), floori(z))], z)


func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func grounded(body: CharacterBody3D) -> bool:                  # solid ground right under its feet
	var at := body.global_position
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.2, at + Vector3.DOWN * 0.2, 1)
	return not body.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func on_lane(body: CharacterBody3D) -> bool:
	return grounded(body) and town.is_ground(town.idx(floori(body.position.x), floori(body.position.z)))


func seat(tux_at: Vector3, kitten_at: Vector3) -> void:        # Tux and the kitten somewhere else, with no trail behind them
	tux.drive = {"move": Vector2.ZERO}
	tux.put(tux_at)
	cats.kitten.position = kitten_at
	cats._cut_trail()
	cats._lost = false
	cats._cried = false
	heard.clear()
	cries = 0
	await secs(0.3)


## Drives Tux along the ground to a place.
func go(to: Vector3, slow := false) -> void:
	var way: Array = cats._path(false, tux.position, to)
	while cats._walk(tux, way, slow):
		await physics_frame


func places() -> void:
	ok(flat(cats.kitten.position, tux.position) <= 1.5 and grounded(cats.kitten), "the kitten stands beside Tux at home")
	ok(cats.tom.position.distance_to(spot("cat", "tomcat")) < 0.2 and grounded(cats.tom), "the big tomcat is on his wall")
	ok(cats.tom.look.feel.state == "sit", "and sits")
	ok(cats.old.position.distance_to(spot("sleep", "old")) < 0.2 and grounded(cats.old), "the old cat is in his hollow")
	ok(cats.old.look.feel.state == "asleep", "and lies down")
	ok(cats.with_tux.is_empty(), "nobody walks with Tux yet")


func kitten() -> void:
	# ten tiles along a roof of the fish market
	await seat(top(149.4, 7.5), top(149.4, 8.5))
	tux.drive = {"move": Vector2.RIGHT}
	var most := 0.0
	while tux.position.x < 159.3:
		await physics_frame
		most = maxf(most, tux.position.distance_to(cats.kitten.position))
	tux.drive = {"move": Vector2.ZERO}
	ok(most > 2.5 and most < 6.5, "it runs a beat behind him: %.1f tiles at most" % most)
	await secs(2.0)
	var d := tux.position.distance_to(cats.kitten.position)
	ok(d <= 2.0 and d > 0.8 and grounded(cats.kitten), "after ten tiles of roof it stops a tile short: %.2f" % d)

	# a jump two tiles up, onto a crate
	await seat(top(124.5, 19.5), top(123.6, 19.5))
	await go(top(126.2, 19.5))
	tux.drive = {"move": Vector2.ZERO, "jump": true, "held": true}
	await secs(0.3)
	for i in 120:                                              # steers onto the middle of the crate
		var off: float = 127.5 - tux.position.x - tux.velocity.x * 0.1
		tux.drive = {"move": Vector2(signf(off), 0) if absf(off) > 0.05 and not tux.is_on_floor() else Vector2.ZERO, "held": true}
		await physics_frame
	await secs(1.5)
	ok(tux.position.y > 7.9 and tux.is_on_floor(), "Tux is up on the crate: %s" % tux.position)
	ok(cats.kitten.position.y > 7.9 and grounded(cats.kitten) and cries == 0, "and the kitten followed him two tiles up: %s" % cats.kitten.position)

	# a gap of four tiles between two roofs
	var here := top(151.5, 16.5)
	var there := top(156.5, 16.5)
	await seat(here, here + Vector3.LEFT)                      # it goes as far as the edge he left from
	tux.put(there)
	await secs(3.0)
	ok(cats.kitten.position.distance_to(here) < 0.3 and cries == 1, "at a gap of four it stays and cries once: %s %s" % [cats.kitten.position, cries])
	tux.put(here + Vector3.LEFT * 2.0)
	await secs(2.0)
	ok(cats.kitten.position.distance_to(tux.position) <= 2.0 and cries == 1, "it comes when he is back")
	await seat(here, here + Vector3.LEFT)
	tux.put(there)
	var t := await until(func() -> bool: return cats.kitten.position.distance_to(tux.position) <= 2.0, 25.0)
	ok(t > 4.0 and grounded(cats.kitten) and cries == 1, "when he stands over there for 4 seconds it goes round to him: %.1f s, %s" % [t, cats.kitten.position])


func tomcat() -> void:
	await morning()
	var wall: Vector3 = cats.tom.position
	tux.put(top(133.5, 19.5))
	await secs(3.0)
	ok(cats.tom.position.distance_to(wall) < 0.01, "he does not move before he is fed")
	cats.fed_tom()
	await secs(2.5)
	ok(cats.tom.position.distance_to(wall) < 0.01 and cats.tom.look.feel.state == "eat" and heard.is_empty(), "he eats for about three seconds")
	await secs(1.0)
	ok(heard == ["tom"] and cats.with_tux == [cats.tom], "then the act is done and he is with Tux: %s" % [heard])
	await go(top(136.5, 27.5))
	await secs(6.0)
	var d := flat(cats.tom.position, tux.position)
	ok(d >= 4.0 and d <= 8.0 and on_lane(cats.tom), "after a walk down to the quay he is %.1f behind, on the ground at %s" % [d, cats.tom.position])
	tux.put(top(130.5, 23.5))
	var off := 0                                               # ticks on anything that is not ground
	for i in 600:
		await physics_frame
		off += int(not town.is_ground(town.idx(floori(cats.tom.position.x), floori(cats.tom.position.z))))
	ok(tux.position.y > 5.9 and tux.is_on_floor() and off == 0 and on_lane(cats.tom), "with Tux on the shop's roof he stays on the ground: %s" % cats.tom.position)


func freeze() -> void:
	tux.put(top(165.5, 19.5))                                  # all three have somewhere to go
	cats.light_spent(1)
	await secs(1.0)
	tux.drive = {"move": Vector2.RIGHT}
	await secs(0.2)
	cats.frozen = true
	await secs(0.5)                                            # a step begun is finished
	var was: Array = [cats.kitten.position, cats.tom.position, cats.old.position]
	await secs(1.0)
	ok(was == [cats.kitten.position, cats.tom.position, cats.old.position], "a frozen street stops all three")
	cats.tom.drive = {"move": Vector2.LEFT}
	await secs(0.2)
	ok(cats.tom.position.x < was[1].x - 0.5, "the fight may move the tomcat itself")
	tux.drive = {"move": Vector2.ZERO}
	cats.frozen = false
	await secs(1.0)
	ok(cats.tom.position != was[1] and cats.old.position != was[2], "and afterwards they go on")


func old_cat() -> void:
	await morning()
	var bed: Vector3 = cats.old.position
	await secs(3.0)
	ok(cats.old.position == bed, "the old cat lies until light is spent")
	var stops: Array = town.things_of(["old"]).map(func(th: Dictionary) -> Vector3: return top(th.round[-1].x + 0.5, th.round[-1].y + 0.5))
	cats.light_spent(1)
	await secs(1.0)
	var v := Vector2(cats.old.velocity.x, cats.old.velocity.z).length()
	ok(absf(v - 7.5 * 0.45) < 0.1, "he walks at a sneak's pace: %.2f" % v)
	var t := await until(func() -> bool: return cats._stop == 1, 40.0)
	ok(t > 0.0 and cats.old.position.distance_to(stops[0]) < 0.6 and on_lane(cats.old), "he reaches his first stop in %.0f s: %s" % [t, cats.old.position])
	ok(heard.is_empty(), "a stop Tux was never at passes with no signal")
	cats.light_spent(3)
	t = await until(func() -> bool: return cats._stop == 3, 90.0)
	ok(t > 0.0 and cats.old.position.distance_to(stops[2]) < 0.6 and heard.is_empty(), "alone he walks the last two as well, in %.0f s: %s" % [t, cats.old.position])

	await morning()
	await beside()
	cats.light_spent(1)
	await keep_up(func() -> bool: return cats._stop == 1)
	ok(heard == ["walked 0"], "beside him all the way the stop is walked: %s" % [heard])
	cats.light_spent(2)
	await keep_up(func() -> bool: return flat(cats.old.position, stops[0]) > 5.0)
	ok(heard == ["walked 0"] and flat(tux.position, cats.old.position) < 2.0, "Tux is beside him on the second walk")
	tux.drive = {"move": Vector2.RIGHT}                        # past him: he is still within 3 tiles when the run counts
	await secs(0.5)
	tux.drive = {"move": Vector2.ZERO}
	ok(heard == ["walked 0", "lost 1"], "a run beside him loses the stop: %s" % [heard])
	await until(func() -> bool: return cats._stop == 2, 60.0)
	ok(heard == ["walked 0", "lost 1"] and cats.old.position.distance_to(stops[1]) < 0.6, "and he goes on alone")


func beside() -> void:
	tux.put(cats.old.position)
	await secs(0.3)


func keep_up(done: Callable) -> void:                          # Tux sneaks beside the old cat, along the same way
	await physics_frame
	var way: Array = cats._old_route.duplicate()
	tux.jump_h = cats.old.jump_h                               # the walker jumps when a step stops it: a small hop is enough
	for i in 40 * 120:
		if done.call():
			break
		cats._walk(tux, way, true)
		await physics_frame
	tux.jump_h = 3.0
	tux.drive = {"move": Vector2.ZERO}


func again() -> void:
	cats.fed_tom()
	await secs(3.5)
	await morning()
	ok(cats.with_tux.is_empty() and cats.tom.position.distance_to(spot("cat", "tomcat")) < 0.2, "a new morning: the tomcat is on his wall, unfed")
	ok(cats.old.position.distance_to(spot("sleep", "old")) < 0.2 and cats.old.look.feel.state == "asleep", "the old cat lies at home")
	ok(flat(cats.kitten.position, tux.position) <= 1.5, "and the kitten is beside Tux")
	await secs(1.0)
	ok(cats.old.position.distance_to(spot("sleep", "old")) < 0.2 and heard.is_empty(), "and nothing of the day before goes on")
