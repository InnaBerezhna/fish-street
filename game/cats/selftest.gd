extends SceneTree
## Checks the kitten, the big tomcat, the old cat and the grey cat in the real town, on all three days. Exits 1 on failure; scan the log for script errors as well.
##   godot --headless --fixed-fps 60 --path . --script res://game/cats/selftest.gd

const Cats := preload("res://game/cats/cats.gd")
const Cat := preload("res://game/cat/cat.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Deal := preload("res://levels/deal.gd")
const TownScript := preload("res://levels/town.gd")

var town: TownScript
var stages: Array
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
	stages = Deal.month(1234, town).stages
	build(1)
	await morning()
	await places()
	await kitten()
	await tomcat()
	await freeze()
	await old_cat()
	await walk_home()
	await again()
	await day_two()
	await day_three()
	await last_day()
	print("RESULT failed=%d" % failed)
	world.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                             # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


## The town as one stage holds it, with Tux and the cats in it.
func build(index: int) -> void:
	if world != null:
		world.free()
	stage = stages[index]
	town = TownScript.new()
	town.load_places()
	Deal.apply(town, stage)
	world = Node3D.new()
	root.add_child(world)
	var leaves: Array = Collide.build(town, world).gates
	tux = Cat.new()
	tux.town = town
	tux.control = false
	world.add_child(tux)
	cats = Cats.new()
	world.add_child(cats)
	cats.kitten_cries.connect(func() -> void: cries += 1)
	cats.sets_off.connect(func(stop: int) -> void:             # as the game does: the gate he tapped opens before he goes on
		if stop > 0:
			for g: Dictionary in stage.gates:
				if g.weight <= Deal.STRENGTH[0]:
					for i: int in g.tiles:
						town.cell[i] = TownScript.LANE
					for leaf: Node3D in leaves:
						if town.idx(floori(leaf.position.x), floori(leaf.position.z)) in g.tiles:
							leaf.collision_layer = 0
			cats.gates_moved())
	cats.act_done.connect(func(who: String) -> void: heard.append(who))
	cats.stop_walked.connect(func(k: int) -> void: heard.append("walked %d" % k))
	cats.stop_lost.connect(func(k: int) -> void: heard.append("lost %d" % k))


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


func morning(walking := []) -> void:
	tux.drive = {"move": Vector2.ZERO}
	tux.put(spot("home"))
	cats.start(town, stage, tux, walking)
	cats._wait_for_graphs()                                    # headless ticks run ahead of the thread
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
	ok(cats.kitten.kind == "kitten", "the kitten is small")
	ok(at_seat(), "the grey cat sits where the deal put her: %s" % cats.grey.position)


func kitten() -> void:
	# the owner's play: "sometimes the kitten glitches: he moves in circles". Tux walks into it and stands
	await seat(top(149.4, 7.5), top(149.4, 8.5))
	tux.drive = {"move": Vector2.DOWN}
	await until(func() -> bool: return flat(tux.position, cats.kitten.position) < 0.3, 2.0)
	tux.drive = {"move": Vector2.ZERO}
	await secs(1.5)                                            # it steps out of him
	var went := 0.0
	var was: Vector3 = cats.kitten.position
	for i in 480:
		await physics_frame
		went += cats.kitten.position.distance_to(was)
		was = cats.kitten.position
	ok(went < 0.5 and flat(tux.position, was) > 0.5, "Tux stands where the kitten was: it steps out of him once and sits, %.1f tiles in the next 4 s, %.2f from him" % [went, flat(tux.position, was)])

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
	tux.put(wall + Vector3.LEFT)
	await secs(1.0)
	ok(heard.is_empty() and cats.tom.look.feel.state == "sit", "nor for a cat that comes with no fish")
	var fish := [1]
	cats.gives_fish = func() -> bool:
		fish[0] -= 1
		return fish[0] >= 0
	await secs(0.1)
	ok(cats.tom.look.feel.state == "eat" and cats.tom.position.distance_to(wall) < 0.01, "touched by a cat with a small fish he eats at once")
	await secs(0.5)
	ok(heard == ["tom"] and cats.with_tux == [cats.tom] and fish == [0], "and half a second later he is with Tux, for one fish: %s" % [heard])
	tux.put(top(133.5, 19.5))
	await go(top(136.5, 27.5))
	await secs(6.0)
	var d := flat(cats.tom.position, tux.position)
	ok(d >= 1.0 and d <= 3.5 and on_lane(cats.tom), "after a walk down to the quay he is %.1f behind, on the ground at %s" % [d, cats.tom.position])
	tux.put(top(130.5, 23.5))
	var off := 0                                               # ticks on anything that is not ground
	for i in 600:
		await physics_frame
		off += int(not town.is_ground(town.idx(floori(cats.tom.position.x), floori(cats.tom.position.z))))
	ok(tux.position.y > 5.9 and tux.is_on_floor() and off == 0 and on_lane(cats.tom), "with Tux on the shop's roof he stays on the ground: %s" % cats.tom.position)
	cats.tom.put(top(175.5, 21.5))                             # a step up beside a stair: he hopped there for good
	tux.put(top(150.5, 21.5))
	ok(await until(func() -> bool: return flat(cats.tom.position, tux.position) < 6.0, 8.0) >= 0.0, "he gets past the step beside a stair: %s" % cats.tom.position)
	tux.put(top(130.5, 23.5))
	await secs(5.0)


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
	await secs(0.1)
	ok(cats.at_gate(), "he sits at the gate, and waits for the light or for Tux")
	await beside()
	ok(cats._walking and cats._stop == 1, "reached, he gets up for the next one")
	tux.put(spot("home"))
	cats.light_spent(3)
	t = await until(func() -> bool: return cats._stop == 3, 90.0)
	ok(t > 0.0 and cats.old.position.distance_to(stops[2]) < 0.6 and heard.is_empty(), "alone he walks the last two as well, in %.0f s: %s" % [t, cats.old.position])

	await morning()
	await beside()
	cats.light_spent(1)
	await keep_up(func() -> bool: return cats._stop == 1)
	ok(heard == ["walked 0"], "beside him all the way the stop is walked: %s" % [heard])
	cats.light_spent(2)
	await keep_up(func() -> bool: return flat(cats.old.position, stops[0]) > 10.0)      # past the step behind the gate, where nobody can run
	ok(heard == ["walked 0"] and flat(tux.position, cats.old.position) < 2.0, "Tux is beside him on the second walk")
	tux.drive = {"move": Vector2.RIGHT}                        # past him: he is still within 3 tiles when the run counts
	await secs(0.5)
	tux.drive = {"move": Vector2.ZERO}
	ok(heard == ["walked 0", "lost 1"], "a run beside him loses the stop: %s" % [heard])
	await until(func() -> bool: return cats._stop == 2, 60.0)
	ok(heard == ["walked 0", "lost 1"] and cats.old.position.distance_to(stops[1]) < 0.6, "and he goes on alone")

	await morning()
	cats.light_spent(1)
	await secs(8.0)
	ok(cats._walking and heard.is_empty(), "he set off alone")
	await beside()
	await keep_up(func() -> bool: return cats._stop == 1)
	ok(heard == ["walked 0"], "Tux joins him halfway and stays: the stop is walked: %s" % [heard])

	await morning()                                            # no light spent: he gets up for a cat that stands beside him
	await secs(2.0)
	ok(not cats._walking and cats._stop == 0, "with no light spent he lies while Tux is far")
	tux.put(top(92.5, 18.5))
	var way: Array = cats._path(false, tux.position, cats.old.position)
	while not cats._walking and cats._walk(tux, way, false):
		await physics_frame
	ok(cats._walking and cats._stop == 0 and not cats._slow(), "Tux runs up to him: he gets up at the touch, with no stop first")
	tux.drive = {"move": Vector2.LEFT}
	await secs(0.5)
	tux.drive = {"move": Vector2.ZERO}
	ok(not cats._with, "a cat that runs on past him has not joined him")
	await beside()
	ok(cats._with and cats.beside_old(), "and one that walks beside him has, at once")
	tux.drive = {"move": Vector2.LEFT}
	await secs(0.5)
	tux.drive = {"move": Vector2.ZERO}
	ok(not cats._with and heard.is_empty(), "to run off again so soon loses nothing: %s" % [heard])
	await beside()
	await keep_up(func() -> bool: return cats._stop == 1)
	tux.put(cats.old.position)
	ok(heard == ["walked 0"], "and the stop is walked: %s" % [heard])
	var taps := [0]
	cats.taps.connect(func() -> void: taps[0] += 1)
	var leaf: Array = []                                       # the first gate, shut again: an earlier part of this test opened it
	for g: Dictionary in stage.gates:
		if absf(g.x - cats.old.position.x) < 4.0:
			leaf.append_array(g.tiles)
	for i: int in leaf:
		town.cell[i] = town.GATE
	await secs(4.0)
	ok(cats.at_gate() and taps[0] >= 1 and cats._stop == 1 and cats.beside_old(), "at the shut gate he sits and taps it, and leaves it to the cat that walked there with him: %d" % taps[0])
	tux.put(spot("home"))
	for i: int in leaf:
		town.cell[i] = town.LANE
	await secs(0.5)
	ok(cats.shows_pack() and not cats._with, "it opens, and he goes on by himself")
	for i in 120 * 120:                                        # carried along: the test's walker hops this leg's steps slower than he does
		if cats._stop == 2:
			break
		if i % 30 == 0:
			tux.put(cats.old.position)
		await physics_frame
	await secs(3.0)
	ok(heard == ["walked 0", "walked 1"] and not cats._walking, "after the second he waits for the light, however long Tux stands there: %s" % [heard])


func walk_home() -> void:                                      # dusk note, rule 6
	var lost := [0]
	cats.home_lost.connect(func() -> void: lost[0] += 1)
	var hollow := spot("sleep", "old")
	for leaves: bool in [false, true]:
		await morning()
		cats.light_spent(3)
		var t := await until(func() -> bool: return cats._stop == 3, 120.0)
		if not leaves:
			tux.put(cats.old.position)
			await secs(1.5)
			ok(t > 0.0 and not cats.walking_home() and not cats.old_home(), "at dusk the old cat waits on the sand, also for a cat with no fish")
		tux.carry = true
		if leaves:
			tux.put(cats._path(false, cats.old.position, hollow)[5])
			var way: Array = cats._path(false, tux.position, cats.old.position)
			while not cats.walking_home() and cats._walk(tux, way, false):
				await physics_frame
			ok(cats.walking_home() and not cats._slow(), "Tux runs up to him with the fish: he gets up at the touch")
			await secs(0.1)
			ok(lost[0] == 0, "and that run does not lose him")
			await beside()
		await secs(0.3)
		if leaves:
			tux.put(spot("home"))
			tux.carry = true
			await secs(0.5)
			ok(lost[0] == 1 and cats.walking_home() and not cats.beside_old(), "a cat that falls behind is told to the game once, and he walks on: %d" % lost[0])
			cats.old_leaves()
			await secs(0.2)
			ok(not cats.old.visible and not cats.walking_home() and not cats.old_home(), "after a loud fight he is gone")
		else:
			ok(cats.walking_home() and cats.beside_old(), "Tux with the fish within 3 tiles: he gets up and walks home")
			for i in 150 * 120:                                # carried along, as on the second stop
				if not cats.walking_home():
					break
				if i % 30 == 0:
					tux.put(cats.old.position)
					tux.carry = true
				await physics_frame
			ok(cats.old_home() and flat(cats.old.position, hollow) < 1.0 and lost[0] == 0, "beside him all the way he lies down in his hollow: %s, it is %s" % [cats.old.position, hollow])
	tux.carry = false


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


# --- the grey cat, and the days after the first ---

func at_seat() -> bool:
	var g: CharacterBody3D = cats.grey
	return g.visible and g.position.distance_to(Vector3(stage.grey_seat.x + 0.5, stage.grey_seat.y, stage.grey_seat.z + 0.5)) < 0.01 and grounded(g) and g.look.feel.state == "sit"


func on_perch(body: CharacterBody3D) -> bool:                 # solid ground under her feet, two tiles or more over the street
	var i := town.idx(floori(body.position.x), floori(body.position.z))
	return grounded(body) and body.position.y >= town.ground[i] + 1.9


func among_dogs(body: CharacterBody3D) -> bool:              # her feet on dog ground: a jump may pass over it
	if cats._leg_air and cats._leg_k < cats._leg.size():
		return false
	var i := town.idx(floori(body.position.x), floori(body.position.z))
	return town.is_dog_ground(i) and body.position.y < town.ground[i] + 0.9


func away(body: CharacterBody3D) -> bool:
	return not body.visible and body.position.y < -50.0 and body.collision_layer == 0


## Tux this many tiles beside her seat.
func near_her(far: float) -> void:
	tux.drive = {"move": Vector2.ZERO}
	tux.put(cats.grey.position + Vector3.RIGHT * far)
	await secs(0.2)


func day_two() -> void:
	build(2)
	await morning()
	ok(cats.kitten.kind == "kitten_half" and cats.kitten.position.distance_to(tux.position) <= 1.5, "day 2: the kitten is half grown, beside Tux")
	ok(cats.tom.position.distance_to(spot("cat", "tomcat")) < 0.2 and cats.tom.look.feel.state == "sit", "the big tomcat is on his wall")
	ok(away(cats.old), "the old cat is gone")
	ok(at_seat() and cats.with_tux.is_empty(), "the grey cat is on her seat: %s" % cats.grey.position)

	cats.light_spent(2, 1)                                     # as the game says it with one step left
	await near_her(1.6)
	await secs(5.0)
	ok(heard.is_empty() and at_seat(), "she does not come to a cat that only sits near her")
	tux.drive = {"move": Vector2.LEFT}
	var met := await until(func() -> bool: return cats.with_tux == [cats.grey], 1.0)
	tux.drive = {"move": Vector2.ZERO}
	ok(met >= 0.0 and met < 0.3 and heard == ["grey"], "he runs up to her, looking at her, and she comes at the touch: %.2f s, %s" % [met, heard])
	await secs(5.0)
	ok(heard == ["grey"], "and that is told once")

	# Tux walks from the wall's lane down to the quay
	tux.put(top(133.5, 19.5))
	await secs(4.0)
	var low := 0
	var way: Array = cats._path(false, tux.position, top(136.5, 27.5))
	while cats._walk(tux, way, false):
		await physics_frame
		low += int(among_dogs(cats.grey))
	for i in 480:
		await physics_frame
		low += int(among_dogs(cats.grey))
	var d := flat(cats.grey.position, tux.position)
	ok(low == 0 and on_perch(cats.grey) and d <= 8.0, "he crossed the lane, she kept to the high places: %.1f behind at %s, %d ticks low" % [d, cats.grey.position, low])

	# a fight takes her body and gives it back
	cats.frozen = true
	await secs(1.0)
	var was: Vector3 = cats.grey.position
	cats.grey.drive = {"move": Vector2.LEFT}
	await secs(0.2)
	ok(flat(cats.grey.position, was) > 0.5 and cats.grey.jump_h == 4.0, "a fight may move her itself, and she jumps 4")
	cats.grey.put(top(135.5, 27.5))                            # it left her on the quay
	await secs(0.3)
	cats.frozen = false
	await secs(3.0)
	ok(on_perch(cats.grey), "after it she goes back up: %s" % cats.grey.position)
	cats.frozen = true                                         # the dusk frame
	cats.grey.set_physics_process(false)
	cats.grey.put(tux.position)
	cats.grey.look.feel.state = "asleep"
	was = cats.grey.position
	await secs(1.0)
	ok(cats.grey.position == was and cats.grey.look.feel.state == "asleep", "laid down at dusk she stays down")

	cats.fed_tom()
	cats.frozen = false
	await secs(4.0)
	ok(cats.with_tux == [cats.grey, cats.tom], "the tomcat joins her")
	await morning()
	cats.light_spent(3)
	await near_her(0.8)
	ok(heard.is_empty() and at_seat(), "after the third step of light her act is over")


func day_three() -> void:
	build(3)
	tux.put(spot("home"))
	cats.start(town, stage, tux, ["tom", "grey"])
	cats._wait_for_graphs()
	ok(cats.with_tux == [cats.tom, cats.grey], "day 3: the cats that had a night are with Tux in the first frame")
	var close := true
	for body: CharacterBody3D in [cats.kitten, cats.tom, cats.grey]:
		close = close and body.position.distance_to(tux.position) <= 2.1
	ok(close and flat(cats.tom.position, cats.grey.position) > 0.6, "and beside him")
	ok(cats.kitten.kind == "kitten_grown" and away(cats.old), "the kitten is grown and the old cat gone")
	heard.clear()
	await secs(2.5)
	cats.fed_tom()
	var low := 0
	tux.put(top(100.5, 15.5))
	for i in 14 * 120:
		await physics_frame
		low += int(among_dogs(cats.grey))
	ok(flat(cats.tom.position, tux.position) <= 8.0 and on_lane(cats.tom), "the tomcat follows on the ground: %s" % cats.tom.position)
	ok(flat(cats.grey.position, tux.position) <= 8.0 and on_perch(cats.grey) and low == 0, "the grey cat follows along the high places: %s" % cats.grey.position)
	ok(heard.is_empty(), "and no act of theirs is offered")
	tux.put(top(60.5, 15.5))                                   # beyond the rock and the rib to the next valley
	var t := await until(func() -> bool: return flat(cats.grey.position, tux.position) <= 8.0 and cats._leg_k == cats._leg.size(), 30.0)
	await secs(2.0)
	ok(t > 0.0 and on_perch(cats.grey), "she crosses to the next valley in %.0f s: %s" % [t, cats.grey.position])
	await morning()
	ok(at_seat(), "with no night she is on her seat: %s" % cats.grey.position)
	cats.gone = ["grey"]
	await morning(["grey"])
	ok(away(cats.grey) and cats.with_tux.is_empty(), "a cat that is gone is not in the town")


func last_day() -> void:
	build(4)
	await morning(["grey"])
	ok(cats.with_tux == [cats.grey] and cats.grey.visible and cats.kitten.kind == "kitten_grown", "the last day: she walks with Tux when she was kept")
	await morning()
	ok(away(cats.grey) and away(cats.old), "and is not there when she was not")
