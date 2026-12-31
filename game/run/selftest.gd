extends SceneTree
## Plays the month in the real main scene, from the first morning to the end card, by each way out. Tux is put from place to
## place; every choice is a real input action.
##   godot --headless --fixed-fps 60 --path . --script res://game/run/selftest.gd

const Collide := preload("res://levels/collide/collide.gd")
const Look := preload("res://look/look.gd")
const SIDES: Array[Vector3] = [Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD]

const LIMIT_MS := 300000

var _stopped := false
var failed := 0
var main: Node3D
var cat: CharacterBody3D
var flow: Node
var today: Node3D
var cats: Node3D
var home: Vector3


func _init() -> void:
	_run.call_deferred()


## A script error stops _run without a word: then this ends the test.
func _process(_dt: float) -> bool:
	if Time.get_ticks_msec() > LIMIT_MS and not _stopped:
		_stopped = true
		print("FAIL  the test did not reach its end")
		print("RESULT failed=%d" % (failed + 1))
		quit(1)
	return false


func _run() -> void:
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	main.walk_home = false                             # the test's own: it lies down in the hollow without walking the old cat home, as before that rule
	await _wait(0.5)
	cat = main.cat
	flow = main.flow
	today = main.today
	cats = main.cats
	home = cat.position

	_part("1 the morning")
	_ok(cat.is_on_floor(), "Tux stands at home")
	_ok(cats.kitten.position.distance_to(cat.position) < 3.5, "the kitten is beside him: %.1f" % cats.kitten.position.distance_to(cat.position))
	_ok(today.light == 3, "three steps of light")
	_ok(cats.old.position.distance_to(_row("sleep", "old")) < 1.5, "the old cat is at home")
	var wall := _row("cat", "tomcat")
	_ok(cats.tom.position.distance_to(wall) < 1.0, "the big tomcat is on his wall")
	var leader: Node3D = _dogs("leader")[0]
	_ok(leader.look.feel.carry and not today.has_big, "the leader holds the big fish")
	_ok(_lying("fish").size() == main.stage.fish.size() and _lying("find").size() == 3, "%d small fish and %d finds lie in the town" % [_lying("fish").size(), _lying("find").size()])
	for thing: Dictionary in today._things:
		var y: float = Collide.height_at(main.town, thing.at.x, thing.at.z, thing.at.y + 0.5)
		if is_nan(y) or absf(y - thing.at.y) > 0.3:
			_ok(false, "the %s at %s is not on solid ground: %s" % [thing.what, thing.at, y])

	_ok(main.goal.shout == main.KEEP_UP, "the first morning says once, in the middle, where to go: %s" % main.goal.shout)
	_ok(main.goal.label == "THE OLD CAT" and main.goal.target == cats.old, "and the pointer wears the old cat's name")
	_ok(main.goal.words == main.KEEP_UP, "and the goal line says what to do: %s" % main.goal.words)
	var stood: Vector3 = cat.position                  # no frame passes: only the words are asked
	var shut: Dictionary = main.gates._shut[0].gate
	cat.position = Vector3(shut.x, stood.y, shut.z)
	_ok(main._next() == main.GATE_SHUT % [shut.weight, 2] + main.GATE_NOT_NOW, "beside a gate of a later day it says so: %s" % main._next())
	main.flow.push_more = int(shut.weight) - 2
	_ok(main._next() == main.GATE_OPENS % [shut.weight, shut.weight], "and with Push enough, how: %s" % main._next())
	main.flow.push_more = 0
	cat.position = stood
	_part("the old cat's line")
	main._keep_up()
	await _wait(0.2)
	_ok(main.watch == cats.old and not cat.control and main.pack.process_mode == Node.PROCESS_MODE_DISABLED, "the view is on him, and no dog walks into it")
	await _wait(main.SAYS_T[0] + main.SAYS_T[1])
	_ok(main.watch == null and cat.control and main.pack.process_mode == Node.PROCESS_MODE_INHERIT, "then Tux is the player's and the dogs go on")
	_part("plain play")
	await _hold("down", 400)
	_ok(cat.position.distance_to(home) > 3.0, "holding down walks him off the roof: %s to %s" % [home, cat.position])
	if flow.fight != null or flow.tux.hearts < 3:
		print("      a dog got him on the way: hearts %d" % flow.tux.hearts)
	main.morning()                                     # the test's own reset: the next steps want a whole morning
	await _wait(0.3)

	leader = _dogs("leader")[0]                        # a morning makes new dogs

	_part("the old cat's second stop")
	if "calm" in main.pack:
		cat.put(cats.old.position)
		await _wait(0.2)
		var with_him: bool = main.pack.calm.is_valid() and main.pack.calm.call()
		cat.put(_row("cat", "tomcat"))                 # far from the old cat, who leads from the first morning
		await _wait(0.2)
		_ok(with_him and not main.pack.calm.call(), "the dogs are told when Tux is beside the old cat, and when he is not")
	else:
		print("      the pack has no calm rule yet: not checked")
	var boss: Dictionary = main.stage.leader
	var shown := func() -> bool:
		var knows: Dictionary = flow.learned.get("leader", {})
		return knows.get(boss.weak, "") == "weak" and (String(boss.get("shrug", "")) == "" or knows.get(boss.shrug, "") == "shrug") \
			and main.pack_seen and main.written.get_child_count() >= main.pack.dogs.size() + main.stage.pack.size()
	_ok(not shown.call(), "before the old cat's wall nothing of the leader is known")
	cats.stop_walked.emit(0)
	_ok(today.light == 3 and not shown.call(), "the first stop costs no light and shows nothing")
	cats.stop_walked.emit(1)
	_ok(shown.call() and today.light == 2, "kept up to the low wall: the leader's weak point (%s) and shrug are known, every round and the pack's are drawn, and a step is spent" % boss.weak)
	main._died("sea")
	await _wait(0.3)
	_ok(shown.call() and today.light == 3, "a death that day does not take it back")
	main.memory.calm()                                 # the test's own reset, as above
	main.again = 0
	main.morning()
	await _wait(0.3)
	leader = _dogs("leader")[0]

	_part("the hollow is the old cat's only when he is home")
	main.walk_home = true
	_ok(main.alone_at("old") and not main.alone_at("tomcat"), "the old cat is not in his hollow: a cat that lies down there lies alone, and the other places are their cats'")
	cat.carry = true
	main.today._holder = main.today.TUX
	main._goal()
	_ok(main.goal.words == main.WALK_HOME or not main.goal.words.contains("OLD CAT"), "with the fish the line sends him to walk the old cat home, when he is the nearest: %s" % main.goal.words)
	_ok(main.goal.target is Array and main.goal.target.any(func(t: Variant) -> bool: return t is Vector3 and t.distance_to(cats.old.position) < 0.1), "and his pointer stands on him, not on the empty hollow")
	main.today._holder = main.today.LEADER
	cat.carry = false
	cats._home = 2
	_ok(not main.alone_at("old"), "walked home, he lies in it and the night is his")
	cats._home = 0
	main.walk_home = false
	main._goal()

	_part("the leader's entrance, and its fish on the ground")
	main._meet(leader)
	main._goal()
	_ok(main.watch == leader and not cat.control and leader.frozen and main.goal.words == "", "the view goes to the leader, the street stands still and no goal lies over it")
	await _wait(main.MEET_T + 0.2)
	_ok(main.watch == null and cat.control and not leader.frozen and main.goal.words != "", "and then he has his paws back, and the goal: %s" % main.goal.words)
	_ok(load("res://cutscene/demo/stage.gd").KIND_OF.leader == leader.kind, "the leader a film promises is the dog that stands in the street")
	main.today._lay_big(leader.position)
	main._goal()
	_ok(main.goal.words == main.PICK_UP and main.goal.target == leader.position, "the moment the fish is on the ground the goal is the fish: %s" % main.goal.words)
	main.today._big.queue_free()
	main.today._big = null
	main.today._holder = main.today.LEADER
	main._goal()

	_part("2 a small fish and the big tomcat")
	var fish: Dictionary = _nearest("fish", cats.tom.position)
	cat.put(fish.at)
	await _wait(0.3)
	_ok(today.small_fish == 1, "standing on a small fish takes it: %d" % today.small_fish)
	cat.put(_beside(cats.tom.position, 1.0))
	await _wait(0.2)
	_ok(today.small_fish == 0 and cats._eat > 0.0, "touching him with it gives it to him, with no button")
	await _wait(0.6)
	_ok(today.light == 2 and main.beside == [cats.tom], "and he is beside Tux, for one step")
	main.morning()                                     # the test's own reset, as above: now with the button, from further off
	await _wait(0.3)
	leader = _dogs("leader")[0]
	cat.put(_nearest("fish", cats.tom.position).at)
	await _wait(0.3)
	cat.put(_beside(cats.tom.position, 1.7))
	await _wait(0.3)
	_ok(cat.is_on_floor() and cat.position.distance_to(cats.tom.position) <= 2.0, "Tux can stand within 2 tiles of him: %.1f" % cat.position.distance_to(cats.tom.position))
	await _press("bait")
	_ok(today.small_fish == 0 and cats._eat > 0.0, "the bait button puts it down and he eats")
	await _wait(0.6)
	_ok(today.light == 2, "his act spends a step: %d left" % today.light)
	_ok(main.beside.has(cats.tom), "he is beside Tux")
	_ok(_lying("fish").all(func(t: Dictionary) -> bool: return not t.bait) and main.pack.baits.is_empty(), "the fish he ate is gone from the street")

	_part("5a the old cat's first stop, with the find on the way")
	await _wait(0.5)
	_ok(cats._walking, "after the first step he sets off")

	_part("3 a find")
	var find: Dictionary = _nearest("find", cat.position)
	var before := {"hit": flow.tux.hit, "leap": cat.leap, "push": flow.push_more}
	cat.put(find.at)
	await _wait(0.4)
	_ok(today.light == 1, "touching a find spends a step: %d left" % today.light)
	var after := {"hit": flow.tux.hit, "leap": cat.leap, "push": flow.push_more}
	_ok(after[find.find.mark] == before[find.find.mark] + 1, "and its number rises: %s %s to %s" % [find.find.mark, before[find.find.mark], after[find.find.mark]])

	_part("4 a fight beside the big tomcat")
	if flow.fight != null:
		print("      the find's noise already brought a fight")
	var terrier: Node3D = null
	for dog: Node3D in _dogs("terrier"):                # one with level ground for a cat on both sides
		if _beside(dog.position, 1.0) != dog.position and _beside(dog.position, 2.5) != dog.position:
			terrier = dog
			break
	terrier.frozen = true                              # it stands still while the two are put beside it
	cats.tom.put(_beside(terrier.position, 2.5))
	cat.put(_beside(terrier.position, 1.0))
	await _wait(0.2)
	await _press("claw")
	await _wait(0.4)
	_ok(flow.fight != null and flow.fight.cats.size() == 2, "a Claw opens a fight with both cats in it")
	await _press("end_turn")
	await _wait(0.4)
	_ok(flow.hand == cats.tom, "after Tux's turn the player moves the big tomcat")
	await _press("end_turn")
	await _wait(5.0)
	_ok(flow.fight == null or (flow.fight.round == 2 and not flow.busy and flow.hand == cat), "the dogs' side plays, and it is Tux's turn again or over")
	await _end_fight()
	_ok(flow.fight == null, "the fight ends")
	_ok(not cats.frozen and today.is_physics_processing(), "and the street goes on")

	_part("5b the old cat's stop")
	for dog: Node3D in main.pack.dogs:                  # the walk is the test here, not the dogs along it
		dog.frozen = true
	for turn in 4000:
		if today.light == 0 or (not cats._walking and cats._stop >= cats._due):
			break
		if turn % 15 == 0 and cat.position.distance_to(cats.old.position) > 1.5:
			cat.put(cats.old.position)
		await physics_frame
		await physics_frame
	_ok(today.light == 0, "a stop beside him spends a step: %d left, he is at stop %d of %d due" % [today.light, cats._stop, cats._due])
	_ok(_lying("find").is_empty(), "at dusk the finds are gone")
	for dog: Node3D in main.pack.dogs:
		dog.frozen = false

	_part("6 the big fish")
	await _end_fight()
	flow.facts[leader].open = true                     # off its guard, as after a bite he jumped clear of
	cat.put(leader.position + Vector3.UP * (flow.facts[leader].n + 1.0))      # no perch in the town is this high: a real fall, not a player's
	await _wait(1.0)
	_ok(leader.down == "flat", "a fall of his number flattens the leader: %s %d" % [leader.down, flow.facts[leader].n])
	await _end_fight()
	await _wait(1.0)
	_ok(today._big != null, "he drops the big fish")
	var pack_was: Array = main.pack.dogs.duplicate()
	if today._big != null:
		var at: Vector3 = today._big.position
		cat.put(_beside(at, 1.5))
		await _wait(0.2)
		cat.put(at)
		await _wait(0.3)
	_ok(cat.carry and today.has_big, "walking onto it takes it")
	var fresh: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return not pack_was.has(d))
	_ok(fresh.size() == main.stage.pack.size(), "the pack comes out: %d" % fresh.size())
	_ok(not fresh.is_empty() and fresh.all(func(d: Node3D) -> bool: return cat.dogs.has(d)), "Tux can land on the pack's dogs")
	var carried_at: Vector3 = cat.position             # with the fish: a pointer to each bed that is open today, and the nearest cat named
	var named: Array = []
	var pointed := true
	for bed: Dictionary in today._beds:
		cat.put(Vector3(bed.x + 0.5, bed.y + 3.0, bed.z + 0.5))
		await process_frame
		await process_frame
		named.append(main.goal.words)
		pointed = pointed and main.goal.target is Array and main.goal.target.size() == today._beds.size() and Vector2(main.goal.target[0].x - bed.x, main.goal.target[0].z - bed.z).length() < 1.0
	cat.put(carried_at)
	await process_frame
	_ok(pointed and today._beds.size() == 3 and not today._beds.any(func(b: Dictionary) -> bool: return b.tag == "kitten"), "with the big fish every open bed has a pointer, the nearest first, and the shut one has none")
	_ok(named == ["THE OLD CAT", "THE BIG TOMCAT", "THE GREY CAT"].map(func(who: String) -> String: return main.TONIGHT % who), "and the line names the cat he is nearest to: %s" % [named])

	_part("8 a death on the way")
	today.small_fish = 2
	flow.tux.hearts = 2
	main._hearts()
	await _wait(0.6)
	today.put_down()
	_send("bait", true)
	await _wait(0.5)
	_send("bait", false)
	await _wait(0.1)
	_ok(flow.tux.hearts == 3 and today.small_fish == 1 and main.pack.baits.is_empty(), "the bait button held: he eats a small fish and has a heart back: %d hearts, %d fish" % [flow.tux.hearts, today.small_fish])
	today.take_up()
	if not fresh.is_empty():
		var prey: Node3D = fresh[-1]                   # the owner: "the end hounds are invincible, I can't jump on them"
		prey.frozen = true
		var had: int = flow.facts[prey].n
		cat.put(prey.position + Vector3.UP * 1.6)
		await _wait(0.8)
		_ok(flow.facts[prey].n < had, "with the big fish in his mouth he lands on a dog of the pack: %d of %d left" % [flow.facts[prey].n, had])
		_ok(flow.fight == null or (not cat.carry and today._big != null), "and the fish falls from his mouth as the fight begins")
		flow._close("left")
		await _wait(0.2)
		_ok(cat.carry and today.has_big, "after the fight he has it again")
		var hearts: int = flow.tux.hearts
		await _bitten_by(fresh[0])
		_ok(flow.tux.hearts < hearts, "a dog of the pack bites him")
		_ok(flow.fight != null, "and its bite starts a fight")
		if flow.fight != null:
			_ok(not cat.carry and today._big != null, "and the big fish lies on the ground")
	var line_count: int = main.memory.receipts.size()
	for turn in 40:
		if main.memory.receipts.size() > line_count:
			break
		if flow.fight == null:
			var up: Array = _dogs("terrier").filter(func(d: Node3D) -> bool: return d.down == "" and not d.frozen)
			await _bitten_by(up[0])
			continue
		await _wait(0.4)
		if flow.fight != null:
			flow.tux.merge({"jump": false, "paw": false}, true)      # no move kept, so no shield
		await _my_turn_over()                          # and he presses nothing as they spring
	await _wait(0.5)
	_ok(main.memory.receipts.size() == line_count + 1, "at no hearts the death writes one receipt: %s" % [main.memory.receipts])
	_ok(cat.position.distance_to(home) < 1.0, "Tux wakes at home")
	_ok(main.goal.words == main.KEEP_UP, "after the death the goal line says what to do again: %s" % main.goal.words)
	var crosses: int = main.deaths.size()
	var rounds: int = main.written.get_child_count() - crosses - main.stage.pack.size()
	_ok(crosses == 1 and main.written.get_child(0).position.distance_to(home) > 3.0 and main.pack_seen and rounds >= 1,
		"the death is written on the town: a cross where he died, %d rounds of dogs he watched, and the pack's %d" % [rounds, main.stage.pack.size()])
	_ok(flow.tux.hearts == 3 - main.memory.grey() and flow.fight == null, "with %d hearts, %d grey" % [flow.tux.hearts, main.memory.grey()])
	_ok(today.light == 3 and not cat.carry and today.small_fish == 0, "the light is back and he carries nothing")
	_ok(_lying("fish").size() == main.stage.fish.size() and _lying("find").size() == 3, "the day's things lie where they lay")
	_ok(cats.tom.position.distance_to(wall) < 1.0 and main.beside.is_empty(), "the big tomcat is on his wall again")
	_ok(flow.tux.hit == 0 and cat.leap == 0.0 and flow.push_more == 0, "no find is kept: hit %d leap %d push %d" % [flow.tux.hit, cat.leap, flow.push_more])

	_part("a death in the sea just after a fight")
	var awake: Array = _dogs("terrier").filter(func(d: Node3D) -> bool: return d.down == "" and not d.frozen and d.mind != "sleep")
	await _bitten_by(awake[0])
	_ok(flow.fight != null, "a bite in the street starts a fight: %s" % awake[0].mind)
	flow._close("left")                                # in it he stands on a tile, and no tile is in the water
	cat.put(Vector3(cat.position.x, -4.0, cat.position.z))
	await _wait(0.5)
	_ok(cat.position.distance_to(home) < 1.0 and flow.fight == null, "the sea wakes him at home")
	_ok(today.is_physics_processing(), "and the day still runs: fish can be picked up")

	_part("6b the leader and a small fish")
	cat.put(_nearest("find", cat.position).at)
	await _wait(0.4)
	_ok(today.light == 2, "a find is taken: %d steps left" % today.light)
	await _fish_from_leader()

	_part("7 the way home, on foot")
	var known: Dictionary = flow.learned.duplicate(true)      # from the real hits above
	known.erase("leader")
	var held: int = main.build.finds.size()
	var nodes := main.get_child_count()
	for dog: Node3D in main.pack.dogs:                  # the way is the test here; the pack has had its bite above
		dog.frozen = true
	var bed := _row("sleep", "old")
	for one: Dictionary in main.gates._shut.duplicate():      # he came this way: the test put him at the leader without a walk
		if one.gate.weight <= 2:
			main.gates.try(Vector3(one.gate.x + 0.5, one.solid[0].position.y, one.gate.z + 1.5), 2)
	await _wait(0.6)
	await _walk_to(bed)
	_ok(not is_instance_valid(today) or today._won or (_flat(cat.position, bed) < 0.5 and absf(cat.position.y - bed.y) < 0.5), "Tux walks with the fish from the leader to the hollow at %s" % bed)
	await _lie_down("old", 2)
	_new_day(2, nodes)
	_ok(not cats.old.visible, "the old cat is gone after the first dusk")
	_ok(not known.is_empty() and known.keys().all(func(kind: String) -> bool: return flow.learned.has(kind)), "what the fights taught is still known: %s, now %s" % [known, flow.learned])
	_ok(not flow.learned.has("leader"), "and nothing of the leader of the day before")
	_ok(main.seen.all(func(id: int) -> bool: return main.pack.dogs.any(func(d: Node3D) -> bool: return d.id == id and d.position.distance_to(cat.position) < 14.0)), "no dog of the new day counts as watched yet: %d do" % main.seen.size())
	_ok(held > 0 and main.build.finds.size() == held, "the find he took is kept for the month: %d, now %d" % [held, main.build.finds.size()])

	_part("day 2")
	nodes = main.get_child_count()
	var small: Dictionary = _nearest("fish", cat.position)
	cat.put(small.at)
	await _wait(0.3)
	var kept: int = main.fish + today.small_fish
	_ok(today.small_fish == 1, "a small fish of day 2 can be taken")
	await _fish_from_leader(kept)
	kept = main.fish + today.small_fish
	cat.put(_row("sleep", "kitten"))
	await _lie_down("kitten", 3)
	_ok(main.fish == kept, "the small fish of the day are counted: %d" % main.fish)
	_new_day(3, nodes)

	_part("a death on day 3")
	var lines: int = main.memory.receipts.size()
	await _bitten_by(_dogs("terrier")[0])
	flow._close("left")
	cat.put(Vector3(cat.position.x, -4.0, cat.position.z))
	await _wait(0.5)
	_ok(main.index == 3 and main.memory.receipts.size() == lines + 1 and cat.position.distance_to(main.wakes()) < 1.0, "it is the morning of day 3 again")
	nodes = main.get_child_count()
	await _fish_from_leader()
	cat.put(_row("sleep", "tomcat"))
	await _lie_down("tomcat", 4)
	_new_day(4, nodes)
	_ok(cats.tom in main.beside and cats.tom.position.distance_to(cat.position) < 4.0, "the big tomcat had a night: he is beside Tux from the morning")

	_part("the last day, by the road")
	leader = _dogs("leader")[0]
	_ok(not leader.look.feel.carry, "no leader holds a fish")
	_ok(leader.n == 20, "the last leader wears 20: %d" % leader.n)
	cat.put(_nearest("fish", home).at)
	await _wait(0.4)
	_ok(today.small_fish == 0 and today.light == 3, "nothing can be gained")
	flow.facts[leader].open = true                     # off its guard, as after a bite he jumped clear of
	cat.put(leader.position + Vector3.UP * (flow.facts[leader].n + 1.0))      # as on day 1: no perch is this high
	await _month_over("road")

	_part("the last day, by the shutter")
	await _cold_last_day()
	var door: Vector3 = main.ways.where.shutter
	cat.put(_beside(door, 1.0))
	await _wait(0.3)
	_ok(main.ways.at_shutter(cat.position), "Tux stands at the shutter: %s, it is %s" % [cat.position, door])
	await _press("bat")
	_ok(not main.screens.up(), "a Push of 2 does not lift it")
	flow.push_more = 5                                 # set, not earned: see the report
	await _press("bat")
	await _month_over("shutter")

	_ok(main.why("tom", "tom") == "The big tomcat never goes where he cannot walk back down." and main.why("tom", "grey") == "The big tomcat had fewer than two of your nights."
		and main.why("grey", "") == "The grey cat had fewer than two of your nights.", "the end card gives a cat's own rule only when that rule kept it back: %s" % main.why("tom", "grey"))
	_part("the last day, by the wall")
	await _cold_last_day()
	cat.leap = 4.5                                     # set, not earned: see the report
	var cloth: Dictionary = main.ways._awning
	cat.put(Vector3(cloth.x + cloth.w * 0.5, cloth.y + 3.0, cloth.z + cloth.d * 0.5))
	for i in 300:
		await physics_frame
		if cat.position.y < cloth.y + 0.7:
			break
	_send("jump", true)
	await _month_over("wall")
	_send("jump", false)

	print("RESULT failed=%d" % failed)
	paused = false
	Engine.time_scale = 1.0
	main.free()
	preload("res://look/fx/fx.gd").clear()
	Look.clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


## The leader lays the big fish down for a small one, and Tux takes it. `with_fish`: he has one already.
func _fish_from_leader(with_fish := 0) -> void:
	var leader: Node3D = _dogs("leader")[0]
	if with_fish == 0 or today.small_fish == 0:
		cat.put(_nearest("fish", leader.position).at)
		await _wait(0.3)
	cat.put(_beside(leader.position, 1.6))            # nearer than the edge of his floor on day 1
	await _wait(0.15)
	await _press("bait")
	cat.put(home)                          # out of its sight while it walks to the fish
	for i in 480:
		if today._big != null:
			break
		await physics_frame
	_ok(today._big != null, "the leader lays the big fish down to eat a small one")
	if today._big != null:
		cat.put(today._big.position + Vector3(0, 3, 0))
		await _wait(0.1)
		cat.put(_beside(today._big.position, 1.0))
		await _wait(0.1)
		cat.put(today._big.position)
		await _wait(0.2)
	_ok(cat.carry, "and Tux takes it from under its nose")


## With the fish on a sleeping place: the day is won, the dusk frame plays and the next stage stands.
func _lie_down(tag: String, next: int) -> void:
	await _wait(0.2)
	_ok(not is_instance_valid(today) or today._won, "reaching the place of the %s wins the day" % tag)
	for i in 600:
		if main.index == next:
			break
		await process_frame
	_ok(main.index == next, "after the dusk frame it is stage %d" % main.index)
	cat = main.cat
	flow = main.flow
	today = main.today
	cats = main.cats
	await _wait(0.5)


## What must hold on the first morning of a new day.
func _new_day(index: int, nodes: int) -> void:
	_ok(cat.position.distance_to(main.wakes()) < 1.0 and cat.control and not cat.carry and cat.is_physics_processing(), "Tux wakes where the night left him and can move: %s" % cat.position)
	_ok(index == 4 or cat.position.distance_to(home) > 10.0, "and that is not where the first day began")
	_ok(flow.tux.hearts == main.bonds.hearts() and main.memory.grey() == 0, "with every heart and no fear: %d" % flow.tux.hearts)
	_ok(today.light == 3 and today.small_fish == 0 and not today.has_big, "three steps of light, no fish in hand")
	_ok(today.is_physics_processing() == (index < 4), "the day runs on days 1 to 3 only")
	_ok(main.days_left == 40 - 10 * index, "days left: %d" % main.days_left)
	var due: int = main.stage.dogs.size() + main.stage.last.size() + 1
	_ok(main.pack.dogs.size() == due and flow.facts.size() == due and cat.dogs.size() == due, "every dog of the stage and no other: %d, the fight knows %d, Tux can land on %d" % [main.pack.dogs.size(), flow.facts.size(), cat.dogs.size()])
	_ok(main.beside.size() == cats.with_tux.size() and main.beside.all(is_instance_valid), "the cats beside Tux are of this morning")
	_ok(Look._grade == "noon", "it is noon again: %s" % Look._grade)
	var music := root.get_node("Music")
	var tune := "last_day" if main.last() else "morning"   # the last day and the opening have their own music since the sound audit
	_ok(tune in [music.state, music.pending] and (main.last() or music._top_hz == music.LIGHT_HZ[0]), "the music is the morning's: %s, then %s" % [music.state, music.pending])
	var lights := func(node: Node) -> bool: return node is DirectionalLight3D or node is Camera3D
	_ok(main.get_children().filter(lights).size() == 2, "one sun and one camera in the street")
	_ok(main.get_child_count() <= nodes, "nothing of the day before is left over: %d nodes, it was %d" % [main.get_child_count(), nodes])
	_ok(not paused and Engine.time_scale == 1.0, "the clock runs")


func _month_over(way: String) -> void:
	for i in 300:
		if main.screens.up():
			break
		await process_frame
	_ok(main.screens.up() and paused, "the %s ends the month: the end card is up" % way)
	paused = false


## A fresh scene, taken straight to the last day by the call main.gd makes after the third dusk.
func _cold_last_day() -> void:
	main.free()
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _wait(0.2)
	main.day(4)
	await _wait(0.5)
	cat = main.cat
	flow = main.flow
	today = main.today
	cats = main.cats


## Walks with the stick along the cats' own graph of ground, stairs and steps of one tile.
func _walk_to(to: Vector3) -> void:
	var route: Array = cats._path(false, cat.position, to)
	route.append(to)
	for i in 12000:
		if not is_instance_valid(today) or today._won:   # the fish is given as he comes to the cat
			break
		while not route.is_empty() and _flat(cat.position, route[0]) < 0.25:
			route.pop_front()
		if route.is_empty() or flow.fight != null:
			break
		var way := Vector2(route[0].x - cat.position.x, route[0].z - cat.position.z).normalized()
		_send("right", way.x > 0.0, maxf(way.x, 0.0))
		_send("left", way.x < 0.0, maxf(-way.x, 0.0))
		_send("down", way.y > 0.0, maxf(way.y, 0.0))
		_send("up", way.y < 0.0, maxf(-way.y, 0.0))
		if cat.is_on_floor() and cat.is_on_wall() and main.gates.near(cat.position).is_empty() and Vector2(cat.get_real_velocity().x, cat.get_real_velocity().z).length() < 0.5:
			await _hold("jump", 15)                    # a step of one tile
		await physics_frame
	for action: String in ["right", "left", "down", "up"]:
		_send(action, false)
	print("      %d points left, next %s, fight %s" % [route.size(), route[0] if not route.is_empty() else "", flow.fight if is_instance_valid(flow) else null])


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Ends the turn of the cat in hand and waits until the player has a turn again.
func _my_turn_over() -> void:
	await _press("end_turn")
	for i in 600:
		await process_frame
		if flow.fight == null or not flow.busy:
			return


## Plays a fight to its end with the buttons: every cat does what its paw can, lands on the lit dog, and then ends its turn.
func _end_fight() -> void:
	for turn in 80:
		if flow.fight == null:
			await _wait(flow.RUNS + 0.2)               # the dogs that run off are seen running, and then they are the street's again
			return
		if flow.busy:
			await _wait(0.1)
			continue
		if flow.fight.pile_offered():
			await _press("pile")
			await _wait(0.2)
			continue
		var move := ""
		for one: String in ["claw", "yowl"] + (["pounce"] if flow.me.kind == "tom" else []):
			if move == "" and not flow.board.can[one].is_empty():
				move = flow.BUTTON[one]
		if move == "" and flow.fight.can(flow.me, "jump") and not flow.board.can.pounce.is_empty():
			await _leap_on(flow.board.lit.body)
			if flow.fight == null or not flow.fight.can(flow.me, "jump"):
				continue
		if move == "":
			await _my_turn_over()
			continue
		await _press(move)
		await _wait(0.2)


## The cat in hand jumps and comes down on the dog, or near it when something is in the way.
func _leap_on(dog: Node3D) -> void:
	var body: CharacterBody3D = flow.hand
	for i in 100:
		var to := Vector2(dog.position.x - body.position.x, dog.position.z - body.position.z)
		body.drive = {"move": to.limit_length(1.0) if to.length() > 0.1 else Vector2.ZERO, "jump": i < 2, "held": true}
		await physics_frame
		if flow.fight == null or flow.busy or (i > 5 and body.is_on_floor()):
			break
	body.drive = {}


## Stands beside a dog of the street until it has bitten.
func _bitten_by(dog: Node3D) -> void:
	var hearts: int = flow.tux.hearts
	var deaths: int = main.memory.receipts.size()
	for i in 60:
		if flow.tux.hearts < hearts or main.memory.receipts.size() > deaths:
			break
		cat.put(_beside(dog.position, 0.9))
		await _wait(0.1)
	await _wait(0.4)


## A place on level ground this far beside another, or the place itself when there is none.
func _beside(at: Vector3, far: float) -> Vector3:
	for side: Vector3 in SIDES:
		var p := at + side * far
		var y: float = Collide.height_at(main.town, p.x, p.z, at.y + 0.5)
		if not is_nan(y) and absf(y - at.y) < 0.3:
			return Vector3(p.x, y, p.z)
	return at


func _row(what: String, tag: String) -> Vector3:
	for row: Dictionary in main.town.things_of([what]):
		if row.tag == tag:
			return Vector3(row.x + 0.5, row.y, row.z + 0.5)
	return Vector3.INF


func _dogs(kind: String) -> Array:
	return main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == kind)


func _lying(what: String) -> Array:
	return today._things.filter(func(t: Dictionary) -> bool: return t.what == what)


func _nearest(what: String, to: Vector3) -> Dictionary:
	var all := _lying(what)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(to) < b.at.distance_to(to))
	return all[0]


## A real press: main.gd reads some buttons as events and flow.gd reads the others as actions.
func _press(action: String) -> void:
	await process_frame
	_send(action, true)
	await process_frame
	await process_frame
	_send(action, false)
	await process_frame


func _hold(action: String, frames: int) -> void:
	_send(action, true)
	for i in frames:
		await process_frame
	_send(action, false)


func _send(action: String, down: bool, strength := 1.0) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	e.strength = strength if down else 0.0
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _part(what: String) -> void:
	print("-- %s (at %.0f s)" % [what, Time.get_ticks_msec() / 1000.0])


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
