extends SceneTree
const M := preload("res://levels/metrics.gd")
const Rules := preload("res://game/rules/rules.gd")
const CatBody := preload("res://game/cat/cat.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Ui := preload("res://look/ui/fight.gd")
## The game's own test of a hit and a fight, played in the real main scene with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/fight/selftest.gd

var failed := 0
var main: Node3D


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _wait(0.5)
	var cat: CharacterBody3D = main.cat
	var flow: Node = main.flow
	var home := cat.position
	_ok(cat.is_on_floor(), "Tux stands on the laundromat roof at the start")
	_ok(main.pack.dogs.size() >= 9, "the day's dogs are in the town: %d" % main.pack.dogs.size())

	# a drop of 4 on a terrier flattens it, throws Tux up, and nothing stops
	var terrier := _dog("terrier")
	terrier.frozen = true
	cat.put(terrier.position + Vector3(0, 4, 0))
	var top := 0.0
	for i in 150:
		await physics_frame
		if flow.facts[terrier].state == "flat":
			top = maxf(top, cat.position.y - terrier.position.y)
	_ok(flow.facts[terrier].state == "flat", "a drop of 4 flattens a terrier of 4")
	_ok(flow.fight == null, "the street does not freeze for a stomp")
	_ok(top > 4.0, "the flattened terrier throws Tux up: %.1f" % top)

	# a drop of 2 on a sleeping hound is an ambush: on its back, and the street freezes
	cat.put(home)                                     # away from the dogs meanwhile: they now come to a noise and search
	await _wait(1.5)
	var hound := _dog("hound")
	cat.put(hound.position + Vector3(0, 2, 0))
	await _wait(0.8)
	_ok(flow.fight != null, "a hit that is not enough freezes the street")
	_ok(flow.fight != null and flow.fight.start == "ambush", "an unseen Pounce is an ambush")
	_ok(flow.facts[hound].state == "back" and flow.facts[hound].n == 6, "the hound is on its back with 6 left: %s %d" % [flow.facts[hound].state, flow.facts[hound].n])
	_ok(flow.tux.jump and flow.tux.paw, "putting a dog on its back gives the go again")
	await _wait(1.5)
	_ok(cat.is_on_floor(), "Tux comes down again")

	# a Claw on a dog on its back counts double: 2 becomes 4
	cat.put(hound.position + Vector3(0.9, 0, 0))
	await _wait(0.2)
	flow.paw("claw")
	await _wait(0.3)
	_ok(flow.facts[hound].n == 2, "a Claw of 2 on a dog on its back takes 4: %d left" % flow.facts[hound].n)
	_ok(not flow.tux.paw, "the paw move is spent")

	# the turn ends, the dogs' side plays, and the cats go again in round 2
	await process_frame                               # a press made here is seen by this frame's _process
	Input.action_press("end_turn")
	await process_frame
	Input.action_release("end_turn")
	await _wait(4.0)
	_ok(flow.fight != null and flow.fight.round == 2 and not flow.busy, "after the dogs' side it is round 2: %s" % [[flow.fight.round, flow.busy] if flow.fight != null else "no fight"])
	_ok(flow.facts[hound].state == "up", "the hound spent its side getting up")

	# at no hearts the morning starts again
	flow.tux.hearts = 1
	flow._close()
	flow.bitten(hound)
	await _wait(0.5)
	_ok(cat.position.distance_to(home) < 1.0, "at no hearts Tux wakes at home")
	_ok(flow.tux.hearts == 3 and flow.fight == null, "with three hearts and no fight")
	_ok(flow.facts[_dog("terrier")].state == "up", "and every dog stands again")

	# a Yowl takes 1 from every dog within 4 tiles, and it is the terrier's weak point
	var pair: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "terrier" and d.n == 4).slice(0, 2)
	for d: Node3D in pair:
		d.frozen = true
	pair[1].position = pair[0].position + Vector3(1.5, 0, 0)
	cat.put(pair[0].position + Vector3(0.7, 0, 1.2))
	await _wait(0.3)
	flow.paw("yowl")
	await _wait(0.3)
	_ok(flow.fight != null and flow.fight.start == "faceoff", "a Yowl opens a face-off, never an ambush")
	for d: Node3D in pair:
		_ok(flow.facts[d].n == 3 and flow.facts[d].state == "back", "a Yowl takes 1 from a terrier and puts it on its back: %d %s" % [flow.facts[d].n, flow.facts[d].state])
	_ok(flow.fight != null and flow.fight.pile_offered(), "with both dogs down the pile-on is offered")

	await _timed(cat, flow)
	await _cut_short(cat, flow, home)
	await _bait(cat, flow)
	await _unknown(cat, flow)

	# Bat: a loose thing slides along the ground into a hound, whose weak point it is
	main.morning()
	await _wait(0.3)
	var big: Node3D = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "hound" and d.n == 8)[0]
	big.frozen = true
	var batted := false
	for thing: Node3D in main.things.list:
		for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
			var spot: Vector3 = thing.position + dir * 2.0
			var y: float = Collide.height_at(main.town, spot.x, spot.z, thing.position.y + 0.5)
			var back: Vector3 = thing.position - dir * 0.8
			var by: float = Collide.height_at(main.town, back.x, back.z, thing.position.y + 0.5)
			if is_nan(y) or absf(y - thing.position.y) > 0.4 or is_nan(by) or absf(by - thing.position.y) > 0.4 or thing.weight > 2:
				continue
			big.position = Vector3(spot.x, y, spot.z)
			big.home_y = y
			if main.things.preview(thing, dir, [big]).dog != big:
				continue
			cat.put(thing.position - dir * 0.8)
			await _wait(0.3)
			_ok(main.things.near(cat.position) == thing, "the thing beside Tux is the one Bat takes")
			flow.paw("bat")
			await _wait(0.04)
			flow.paw("bat")                               # rule 12: again, as it strikes
			await _wait(1.5)
			batted = true
			break
		if batted:
			break
	_ok(batted, "a loose thing of day 1 has a dog's place two tiles along the ground")
	if batted:
		_ok(flow.fight != null and flow.fight.start == "faceoff", "a batted thing opens a face-off")
		_ok(flow.facts[big].n == 5 and flow.facts[big].state == "back", "Bat takes 2, and 1 for the timed press, and is the hound's weak point: %d %s" % [flow.facts[big].n, flow.facts[big].state])
		_ok(flow.learned.get("hound", {}).get("bat", "") == "weak", "and the hound's tag has learned it")

	# the big tomcat beside Tux is drawn in, and the player moves him after Tux
	main.morning()
	await _wait(0.3)
	var tom: CharacterBody3D = CatBody.new()
	tom.kind = "tom"
	tom.town = main.town
	tom.control = false
	main.add_child(tom)
	main.beside = [tom]
	var small: Node3D = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "terrier" and d.n == 4)[0]
	small.frozen = true
	var way := Vector3.ZERO                            # a direction with level ground for all three
	for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var level := true
		for far: float in [1.0, -1.5, -2.5, -3.2]:
			var spot: Vector3 = small.position + dir * far
			var y: float = Collide.height_at(main.town, spot.x, spot.z, small.position.y + 0.5)
			level = level and not is_nan(y) and absf(y - small.position.y) < 0.2
		if level:
			way = dir
			break
	_ok(way != Vector3.ZERO, "the terrier's post has level ground for a cat on each side")
	cat.put(small.position + way * 1.0)
	tom.put(small.position - way * 3.2)
	await _wait(0.3)
	flow.paw("claw")
	await _wait(0.3)
	_ok(flow.fight != null and flow.fight.cats.size() == 2, "the big tomcat beside Tux is drawn into the fight")
	_ok(flow.facts[small].n == 2, "Tux's Claw takes 2 from the terrier: %d" % flow.facts[small].n)
	flow._end_turn()
	await _wait(0.3)
	_ok(flow.hand == tom and tom.control and not cat.control and not flow.busy, "after Tux's turn the player moves the big tomcat")
	_ok(Rules.flat_dist(tom.position, small.position) <= 2.0, "the terrier is within his slam: %.1f" % Rules.flat_dist(tom.position, small.position))
	flow.facts[small].n = 20
	await _slam()
	await _wait(0.03)
	await _slam()
	await _wait(0.3)
	_ok(flow.facts[small].n == 16, "his slam of 2 from behind with a timed press is 4: 20 to %d" % flow.facts[small].n)
	flow.facts[small].n = 2
	flow.me.jump = true
	await _slam()
	await _wait(0.3)
	_ok(flow.facts[small].state == "flat", "his body slam is 2 on the ground and flattens it: %d %s" % [flow.facts[small].n, flow.facts[small].state])
	_ok(tom.is_on_floor(), "and he does not bounce")
	# the owner: "because the cats were far away the game never lets me finish the move"
	main.morning()
	await _wait(0.3)
	small = _dog("terrier")
	small.frozen = true
	main.beside = [tom]
	tom.put(cat.position)
	cat.put(small.position + way * 1.0)
	await _wait(0.3)
	flow._sync()
	flow._open(small, "faceoff")
	flow.facts[small].n = 20
	await _wait(0.6)
	_ok(tom.is_on_floor() and Rules.flat_dist(tom.position, small.position) <= flow.GATHER + 0.5 and tom.look.position.length() < 0.1,
		"a cat that was streets away has leapt in, %.1f from the dog" % Rules.flat_dist(tom.position, small.position))
	flow._end_turn()
	await _wait(0.3)
	_ok(flow.hand == tom, "and has its turn")
	tom.put(Vector3(tom.position.x, -6.0, 40.0))       # off the quay
	flow._end_turn()
	await _wait(8.0)
	_ok(flow.fight == null or (flow.fight.round == 2 and not flow.busy), "a cat that fell into the sea does not hold the turn up")
	_ok(tom.position.y > -1.0, "and it is out of the water: %s" % tom.position)
	flow._close()
	main.beside = []
	tom.queue_free()

	# the leader's traits in the real street: dealt to the rules, a roof keeps a Pounce off, and a hit wakes the hound beside it
	var dealt: String = main.stage.leader["trait"]
	main.stage.leader["trait"] = "under cover"
	main.morning()
	await _wait(0.3)
	var boss: Node3D = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "leader")[0]
	boss.frozen = true
	_ok(flow.facts[boss]["trait"] == "under cover", "the rules know the leader's trait")
	var y: float = Collide.height_at(main.town, boss.position.x, boss.position.z)
	cat.put(Vector3(boss.position.x, y + 1.5, boss.position.z))
	await _wait(0.8)
	_ok(cat.is_on_floor() and cat.position.y > boss.position.y + 1.5 and flow.fight == null, "a drop on a leader under cover ends on the roof")
	var out := Vector3.ZERO
	for dir: Vector3 in [Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]:
		var spot: Vector3 = boss.position + dir * 0.85
		if main.town.is_dog_ground(main.town.idx(floori(spot.x), floori(spot.z))) and is_equal_approx(Collide.height_at(main.town, spot.x, spot.z), boss.home_y):
			out = dir
			break
	cat.put(boss.position + out * 0.85 + Vector3.UP * 4.0)
	await _wait(1.0)
	_ok(out != Vector3.ZERO and flow.fight == null and flow.facts[boss].n == boss.n, "nor does one that comes down past the roof's edge hit it")
	boss.position += out * 1.5
	cat.put(boss.position + Vector3.UP * 3.0)
	await _wait(0.8)
	_ok(flow.facts[boss].n < boss.n, "drawn out, it can be pounced on: %d of %d" % [flow.facts[boss].n, boss.n])
	var tag: Control = flow.tags[boss]
	_ok(tag.shows_marks() and "under cover" in tag.marks, "from the fight's start the aimed leader's line has its trait: \"%s\"" % tag.marks)
	main.stage.leader["trait"] = "never alone"
	main.morning()
	await _wait(0.3)
	boss = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "leader")[0]
	boss.frozen = true
	var mate: Node3D = main.pack._beside
	_ok(mate.mind == "sleep", "the hound beside the leader sleeps")
	cat.put(boss.position + (boss.position - mate.position))
	await _wait(0.2)
	flow.paw("claw")
	await _wait(0.3)
	_ok(flow.fight != null and mate.mind == "sit" and Rules._has(flow.fight.dogs, flow.facts[mate]), "a Claw on the leader wakes it, and it is in the fight")
	main.stage.leader["trait"] = dealt
	main.morning()

	# day rule 8: a first-day Tux cannot fold the leader from the 2 he can stand on. Only its weak point puts it on its back
	await _wait(0.3)
	flow = main.flow
	boss = _dog("leader")
	boss.frozen = true
	cat.put(boss.position + Vector3(0, 2, 0))
	await _wait(0.8)
	var b: Dictionary = flow.facts[boss]
	_ok(flow.fight != null and flow.fight.start == "faceoff" and b.state == "up" and b.n == 11, "an unseen drop of 2 on the leader is a face-off, and its guard takes half of it: %s %s %d" % [flow.fight.start if flow.fight != null else "no fight", b.state, b.n])
	_ok(Rules.preview(b, b.weak, 2).pieces == 3 and b.guard < b.guard_full, "and a hit of 2 with its weak point, %s, takes three pieces of its guard" % b.weak)
	# story: a leader that kills him with a trick he did not know has that trick written down
	var trick: String = b.weak
	_ok(flow.learned.get("leader", {}).get(trick, "") != "weak", "he does not know the leader's weak point yet")
	flow.killer = "leader"
	main._died("dog")
	_ok(main.memory.receipts[-1] == "the leader is weak to %s" % trick.to_upper() and main.flow.learned.leader[trick] == "weak", "killed by the leader, the receipt says its weak point: \"%s\"" % main.memory.receipts[-1])
	main.flow.killer = "terrier"
	main._died("dog")
	_ok(not "shrugs" in main.memory.receipts[-1] and not "weak" in main.memory.receipts[-1], "killed by another dog, nothing more of the leader's tricks is given: \"%s\"" % main.memory.receipts[-1])
	main.morning()

	# the owner's play: a beaten dog wore "4, GETS UP" again as soon as the card of a won fight closed
	await _wait(0.5)
	flow = main.flow
	var beaten := _dog("hound")
	flow._open(beaten, "faceoff")
	for d: Dictionary in flow.fight.dogs:
		d.merge({"n": 0, "state": "flat"}, true)
		flow._pose(d)
	flow._close("won")
	await _wait(0.2)
	flow.hud.card.visible = false
	await _wait(0.2)
	_ok(not flow.tags[beaten].visible, "a beaten dog wears no number and no word after the card has closed")
	main.morning()
	await _wait(0.5)

	# one landing is one hit (the owner saw ten "1"s on one dog)
	var once := _dog("hound")
	once.frozen = true
	var pops: Array = []
	var count := func(n: Node) -> void:
		if n is Ui.HitNumber:
			pops.append(n)
	main.labels.child_entered_tree.connect(count)
	main.cat.put(once.position + Vector3(0, 1.3, 0))
	await _wait(1.2)
	_ok(pops.size() == 1, "one landing on a dog gives one number: %d" % pops.size())
	main.labels.child_entered_tree.disconnect(count)

	# the owner's play: a dog ran into the ground under Tux, and nothing could hit it there. Every kind of dog, a cat anywhere near it, one dogs' side
	var town: Object = main.town
	seed(7)
	var under: Array = []
	var bitten := 0
	var geo: Dictionary = flow._geo()
	geo.erase("danger")                               # these dogs have no tiles drawn: the rings decide
	for n in 600:
		var kind: String = ["terrier", "hound", "whippet", "bulldog", "leader"][n % 5]
		var body: Node3D = main.pack.dogs[randi() % main.pack.dogs.size()]
		var from: Vector3 = body._loop[randi() % body._loop.size()]
		var tile := Vector2i(floori(from.x) + randi_range(-8, 8), floori(from.z) + randi_range(-6, 6))
		if not town.inside(tile.x, tile.y) or not town.standable(town.idx(tile.x, tile.y)):
			continue
		var tux := Rules.new_cat("tux", {"hearts": 9, "pos": Vector3(tile.x + 0.5, town.top[town.idx(tile.x, tile.y)], tile.y + 0.5)})
		if absf(tux.pos.y - from.y) > 3.0:
			continue
		var d := Rules.new_dog(kind, {"pos": from, "noticed": true})
		var f := Rules.Fight.new([tux], [d], "faceoff")
		for side in 3:
			f.begin_cats_side()
			tux.jump = side == 0                       # the first bite is dodged, the next lands
			f.end_cats_side()
			for e: Dictionary in f.dogs_side(geo):
				bitten += e.bit.size()
			for who: Dictionary in [d, tux]:
				var floor_y: float = Collide.height_at(town, who.pos.x, who.pos.z, who.pos.y + 0.5)
				if d.state != "flat" and (is_nan(floor_y) or absf(floor_y - who.pos.y) > 0.3):
					under.append("%s %s from %s, cat %s" % [kind, "dog" if is_same(who, d) else "cat", from, tux.pos])
			if d.state == "flat":
				break
	_ok(under.is_empty(), "nobody ends a dogs' side in the ground: %d, %s" % [under.size(), under.slice(0, 4)])
	_ok(bitten > 60, "and the dogs still bite: %d" % bitten)

	await _grey()
	await _deeper(main.cat, main.flow)
	await _tiles(flow)

	print("RESULT failed=%d" % failed)
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)                                # real time: with a fixed frame rate a timer of the tree's would pass at once
	await process_frame
	quit(1 if failed > 0 else 0)


## Presses jump for the big tomcat's slam.
func _slam() -> void:
	await process_frame
	Input.action_press("jump")
	await process_frame
	await process_frame
	Input.action_release("jump")


## Rule 12: the move's button again, within 0.12 seconds before the hit, adds 1. Pressed too early or twice it adds nothing.
func _timed(cat: CharacterBody3D, flow: Node) -> void:
	var tops: Array = []
	for presses: int in [0, 1, 2]:
		main.morning()
		await _wait(0.3)
		var hound := _dog("hound")
		hound.frozen = true
		cat.put(hound.position + Vector3(0, 2, 0))
		var top := 0.0
		var late := false
		for i in 240:
			await physics_frame
			var up := cat.position.y - hound.position.y
			if (presses == 2 and i == 14) or (presses > 0 and not late and up < 1.3):
				late = up < 1.3
				cat.drive = {"jump": true}                  # a press lasts one tick
			if flow.fight != null:
				top = maxf(top, up)
		cat.drive = {}
		tops.append(top)
		_ok(flow.facts[hound].n == 8 - 2 - int(presses == 1), "a drop of 2 with %d presses in the air leaves a hound of 8 with %d" % [presses, flow.facts[hound].n])
	_ok(tops[1] > tops[0] + 1.5 and tops[2] < tops[0] + 0.5, "a timed press throws Tux about 2 higher: %s" % [tops])

	for at: Array in [[[], 2, "alone"], [[0.1], 3, "with a press as the paw connects"], [[0.02], 2, "with a press too early"], [[0.08, 0.03], 2, "mashed"]]:
		main.morning()
		await _wait(0.3)
		var dog := _dog("hound")
		dog.frozen = true
		cat.put(dog.position + Vector3(0.9, 0, 0))
		await _wait(0.2)
		flow.paw("claw")
		_ok(flow.facts[dog].n == 8, "the Claw has not connected at the press")
		for wait: float in at[0]:
			await _wait(wait)
			flow.paw("claw")
		await _wait(0.3)
		_ok(flow.facts[dog].n == 8 - at[1], "a Claw %s takes %d: %d left" % [at[2], at[1], flow.facts[dog].n])
		if at[2] != "mashed":
			continue
		cat.put(dog.position + Vector3(0.9, 0, 0))
		await _wait(1.5)                               # it has bitten back at the Claw before
	flow.tux.paw = true
	flow.paw("claw")
	flow._end_turn()
	await _wait(0.1)
	_ok(flow._swing == "claw" and flow.fight.side == "cats", "a turn that is ended waits for the paw")
	flow._close()
	await _wait(0.3)
	_ok(flow._swing == "" and flow.fight == null, "a fight that closes under a swipe leaves nothing behind")


## The deeper fight in the street: teeth in front, a soft back, a leader's guard, its leap and its howl.
func _deeper(cat: CharacterBody3D, flow: Node) -> void:
	main.morning()
	await _wait(0.3)
	var boss := _dog("leader")
	if boss == null:
		boss = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "leader")[0]
	boss.frozen = true
	cat.put(boss.position + Vector3(1.0, 0, 0))
	await _wait(0.2)
	flow._sync()
	flow._open(boss, "faceoff")
	var d: Dictionary = flow.facts[boss]
	d.merge({"weak": "bat", "shrug": "yowl", "n": 40}, true)
	flow.fight.dogs = [d]
	flow.tux.hearts = 3
	await _wait(0.2)
	_ok(d.guard == flow.GUARDS[main.index] and flow.tags[boss].guard_full == d.guard, "the leader's guard shows its pieces: %d" % d.guard)
	_ok(flow._chips.claw[3], "the Claw's chip says that it bites back")
	flow.paw("claw")
	await _wait(0.3)
	_ok(flow.busy and flow._waits, "a Claw to its teeth is answered at once, and the jump is the dodge")
	await _wait(1.5)
	_ok(not flow.busy and flow.hand.control and flow.tux.hearts == 2 and flow.fight.side == "cats", "it cost a heart, and it is still his turn: %d" % flow.tux.hearts)
	_ok(d.guard == d.guard_full - 1, "and the Claw took a piece: %d of %d" % [d.guard, d.guard_full])
	# broken: it lies, and the chips, the tag and the tiles know it
	d.guard = 1
	flow.tux.paw = true
	cat.put(boss.position + Vector3(1.0, 0, 0))
	await _wait(0.2)
	flow.paw("claw")
	await _wait(0.4)
	_ok(d.state == "back" and boss.down == "back" and flow._bites.is_empty() and flow.fight.pile_offered(), "its last piece broken it lies there, bites nowhere, and the pile-on is offered: %s" % d.state)
	flow._end_turn()
	await _wait(2.0)
	_ok(d.state == "back" and flow.fight.round == 2, "it lies through the dogs' side")
	# a leap at a cat on a roof, and back
	d.merge({"state": "up", "guard": 5, "down": 0, "moves": ["leap"], "beat": -1}, true)
	boss.set_down("")
	flow._end_turn()
	await _wait(2.5)
	var stood := boss.position
	_ok(d.plan.word == "leap" and flow._bites[boss].size() >= 4, "it shows where it will come down: %d tiles" % flow._bites.get(boss, {}).size())
	flow.tux.hearts = 3
	flow.tux.jump = false
	flow._end_turn()
	await _wait(3.0)
	_ok(flow.tux.hearts == 2 and boss.position.distance_to(stood) < 0.1, "who stays there is bitten, and it is back at its place: %d hearts, %.1f away" % [flow.tux.hearts, boss.position.distance_to(stood)])
	# a howl
	d.merge({"moves": ["howl"], "beat": -1, "guard": 3}, true)
	flow._end_turn()
	await _wait(2.5)
	flow.tux.hearts = 3
	_ok(d.plan.word == "howl" and flow.tags[boss].next_move == "howl: break 2", "it says how to stop the howl: \"%s\"" % flow.tags[boss].next_move)
	var had: int = flow.fight.active().size()
	d.guard = 3
	flow._end_turn()
	await _wait(2.5)
	_ok(d.guard == 5 and flow.fight.active().size() == had + flow.HOWLS, "a howl mends two pieces and brings %d dogs: %d, %d" % [flow.HOWLS, d.guard, flow.fight.active().size() - had])
	flow._close("left")
	main.morning()
	await _wait(0.3)


## A new morning may start at any moment of the dogs' side: a dog's run, Tux's dodge, the pause after a move.
func _cut_short(cat: CharacterBody3D, flow: Node, home: Vector3) -> void:
	for moment: String in ["run", "dodge", "pause"]:
		main.morning()
		await _wait(0.3)
		var hound: Node3D = null
		for dog: Node3D in main.pack.dogs:            # one with level ground beside it: 2 tiles east of another lies the sea
			var y: float = Collide.height_at(main.town, dog.position.x + 2.0, dog.position.z)
			if hound == null and dog.kind == "hound" and dog.n == M.DOG.hound.n and not is_nan(y) and absf(y - dog.home_y) < 0.1:
				hound = dog
		hound.frozen = true
		cat.put(hound.position + Vector3(2, 0, 0))
		await _wait(0.2)
		flow._open(hound, "faceoff")
		var stood := cat.position
		var d: Dictionary = flow.facts[hound]
		var began := hound.position
		flow._end_turn()
		var there := false
		for i in 120:
			await process_frame
			if flow._waits and flow.hud.banner.word == "NOW":      # he jumps as it springs
				flow._leap_at = flow._clock
			var dodging := cat.position.distance_to(stood) > 0.3
			there = there or (hound.position.distance_to(began) > 0.5 if moment == "run" else (dodging if moment == "dodge" else dodging and cat.position.distance_to(flow.tux.pos) < 0.06))
			if there:
				break
		_ok(there and flow.busy and d.state != "flat", "the dogs' side is in its %s" % moment)
		main.morning()
		flow._open(_dog("hound"), "faceoff")       # and a new fight at once: the old side must not play on in it
		await _wait(0.6)
		_ok(cat.position.distance_to(home) < 0.5, "a morning in the %s: Tux wakes at home and stays there: %.1f away" % [moment, cat.position.distance_to(home)])
		_ok(flow.fight != null and flow.fight.round == 1 and not flow.busy, "and a new fight is in its own first round: %s" % [flow.fight.round if flow.fight != null else "none"])
		flow._close()


## The owner: "the grey cat is not involved in the fighting". Beside Tux she has a turn: her bell leads a dog away, and she lands on dogs as he does.
func _grey() -> void:
	main.morning()
	await _wait(0.3)
	var flow: Node = main.flow
	var hound := _dog("hound")
	hound.frozen = true
	var side := Vector3.ZERO
	for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var y: float = Collide.height_at(main.town, hound.position.x + dir.x * 2.5, hound.position.z + dir.z * 2.5)
		if not is_nan(y) and absf(y - hound.home_y) < 0.1:
			side = dir
			break
	main.cat.put(hound.position + side * 2.5)
	var grey: CharacterBody3D = CatBody.new()
	grey.kind = "grey"
	grey.town = main.town
	grey.control = false
	main.add_child(grey)
	main.beside = [grey]
	grey.put(hound.position + side * 1.5)
	await _wait(0.3)
	flow._sync()
	flow._open(hound, "faceoff")
	var d: Dictionary = flow.facts[hound]
	d.n = 30
	_ok(flow.fight.cats.size() == 2, "the grey cat beside Tux is in the fight")
	flow._end_turn()
	await _wait(0.3)
	_ok(flow.hand == grey and grey.control and not flow.busy, "after Tux's turn the player moves her")
	_ok(flow._chips.yowl[0] == "bell: the hound follows her", "her Yowl is the bell: \"%s\"" % flow._chips.yowl[0])
	await flow.paw("yowl")
	await _wait(0.1)
	_ok(d.plan.word == "follows" and not flow._bites.has(hound), "the hound that hears it bites nobody: %s" % d.plan.word)
	grey.put(hound.position + Vector3.UP * 3.0)
	await _wait(0.8)
	_ok(d.n < 30, "and she lands on it: %d of 30 left" % d.n)
	flow._close()
	main.beside = []
	grey.queue_free()


## The drawn tiles tell the truth: off the coral nobody is bitten, and on it nearly everybody is. Every kind of dog in the real
## town, the cat anywhere on the tiles of his turn.
func _tiles(flow: Node) -> void:
	main.morning()
	await _wait(0.5)
	seed(11)
	var lies: Array = []
	var on := 0
	var bit := 0
	var safe_ends := 0
	var turns := 0
	for n in 200:
		var body: Node3D = main.pack.dogs[randi() % main.pack.dogs.size()]
		var d: Dictionary = flow.facts[body]
		var from: Vector3 = body._loop[randi() % body._loop.size()]
		body.position = from
		d.merge({"kind": ["terrier", "hound", "whippet", "bulldog", "leader"][n % 5], "pos": from, "state": "up", "gone": false, "beat": n % 2, "misses": 0}, true)
		var graph: AStar3D = main.cats.steps("tux")
		var start: Vector3 = graph.get_point_position(graph.get_closest_point(from + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))))
		var tux: Dictionary = flow.tux
		tux.merge({"hearts": 9, "max_hearts": 9, "pos": start, "out": false}, true)
		var f := Rules.Fight.new([tux], [d], "faceoff")
		flow.fight = f
		f.begin_cats_side()
		flow._turn_ring()
		var field: Dictionary = main.cat.field
		var spots: Array = field.keys()
		turns += 1
		safe_ends += int(spots.any(func(t: Vector2i) -> bool: return not flow._bitten_here(flow.Grid.middle(t, field[t]))))
		var t: Vector2i = spots[randi() % spots.size()]
		tux.pos = flow.Grid.middle(t, field[t])
		tux.jump = false
		var coral: bool = flow._bitten_here(tux.pos)
		f.end_cats_side()
		var hurt := false
		for e: Dictionary in f.dogs_side(flow._geo()):
			hurt = hurt or not e.bit.is_empty() or not e.shaken.is_empty()
		on += int(coral)
		bit += int(coral and hurt)
		if hurt and not coral:
			lies.append("%s at %s, cat %s" % [d.kind, from, tux.pos])
	flow.fight = null
	main.morning()
	_ok(lies.is_empty(), "off the coral nobody is bitten: %d of %d, %s" % [lies.size(), turns - on, lies.slice(0, 3)])
	_ok(on > 30 and bit >= on * 0.9, "on the coral a dog bites: %d of %d" % [bit, on])
	_ok(safe_ends == turns, "every turn has a safe tile to end on: %d of %d" % [safe_ends, turns])


## Presses the bait button, as a player does.
func _press_bait() -> void:
	for down: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = "bait"
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame
		await process_frame
	await _wait(0.1)


## Rule 20: once on a cat's turn, a small fish for the nearest standing dog that sees it; each dog takes one in a fight.
func _bait(cat: CharacterBody3D, flow: Node) -> void:
	main.morning()
	await _wait(0.3)
	var hound: Node3D
	var spot := Vector3.INF
	for dog: Node3D in main.pack.dogs:
		if dog.kind != "hound":
			continue
		for turn: float in [0.0, 0.5 * PI, PI, 1.5 * PI]:
			var at: Vector3 = dog.position + Vector3(cos(turn), 0, -sin(turn)) * 3.0
			var y: float = Collide.height_at(main.town, at.x, at.z)
			dog.look.feel.heading = turn               # for this one look: the next frame has its own again
			if spot == Vector3.INF and not is_nan(y) and absf(y - dog.home_y) < 0.1 and dog._sees(at) and Rules.flat_dist(main.pack.ground.along(dog.position, at, INF, 0.0), at) < 1.0:
				hound = dog
				spot = Vector3(at.x, y, at.z)
				dog.set_meta("turn", turn)
	_ok(hound != null, "a hound of day 1 sees level ground 3 tiles off")
	if hound == null:
		return
	hound.frozen = true
	hound.look.feel.face_toward(hound.position - spot)
	cat.put(spot)
	await _wait(1.0)
	main.today.small_fish = 3
	var d: Dictionary = flow.facts[hound]
	var mind: String = hound.mind
	hound.mind = "eat"
	hound.look.feel.state = "eat"
	flow._sync()
	_ok(d.eating and Rules.preview(d, "claw", 2).result == "back", "in the street too, a hit on a dog that eats is one on its weak point")
	hound.mind = mind
	flow._sync()
	_ok(not d.eating, "and not once it has eaten")
	hound.look.feel.state = ""
	flow._open(hound, "faceoff")
	flow.fight.dogs = [d]                              # alone, so that nobody else bites or eats
	d.face = Rules._flat_dir(spot, hound.position)
	await _wait(0.3)
	await _press_bait()
	_ok(main.today.small_fish == 3 and not flow.hud.bait.visible and d.bait == null, "a dog that looks away takes no fish, none is spent and none is offered")
	flow.paw("yowl")
	flow.fight._heard = []                             # nobody else is to come
	await _wait(1.0)
	_ok(flow.hud.bait.visible and hound._sees(spot), "a Yowl turns it to Tux, and the prompt offers a fish")
	await _press_bait()
	_ok(main.today.small_fish == 2 and d.plan.get("word", "") == "eats" and not flow._bites.has(hound), "the fish is laid, and the dog shows that it eats and no bite: %d left, %s" % [main.today.small_fish, d.plan.get("word", "")])
	_ok(main.pack.baits.is_empty(), "the dogs outside the fight are not called to it")
	await _press_bait()
	_ok(main.today.small_fish == 2 and not flow.hud.bait.visible, "one fish a turn")
	flow.tux.jump = false
	flow._end_turn()
	await _wait(3.0)
	_ok(flow.fight != null and flow.fight.round == 2 and not flow.busy and flow.tux.hearts == 3, "it spends its whole turn on it and bites nobody")
	_ok(Rules.flat_dist(hound.position, spot) < 1.0 and hound.look.feel.state == "eat", "it stands at the fish and eats: %.1f away" % Rules.flat_dist(hound.position, spot))
	_ok(_baits() == 1, "the fish lies there while it eats")
	await _press_bait()
	_ok(main.today.small_fish == 2 and not flow.hud.bait.visible, "each dog takes one fish in a fight")
	cat.put(hound.position + Vector3(cos(hound.get_meta("turn")), 0, -sin(hound.get_meta("turn"))) * 0.8)
	await _wait(0.2)
	flow.paw("claw")
	await _wait(0.4)
	_ok(d.state == "back" and flow.learned.get("hound", {}).get("claw", "") != "weak", "a Claw of 2 on a hound that eats is a hit on its weak point, and nothing false is learned: %s %d" % [d.state, d.n])
	flow._end_turn()
	await _wait(3.0)
	_ok(flow.fight != null and flow.fight.round == 3 and _baits() == 0, "then the fish is gone")
	flow._close("left")

	# a fight that ends before the dog has eaten leaves the fish to the street
	d.merge({"state": "up", "n": 8}, true)
	hound.set_down("")
	hound.frozen = true
	hound.look.feel.face_toward(Vector3(cos(hound.get_meta("turn")), 0, -sin(hound.get_meta("turn"))))
	hound.position = spot - Vector3(cos(hound.get_meta("turn")), 0, -sin(hound.get_meta("turn"))) * 3.0
	cat.put(spot)
	await _wait(1.0)
	flow._open(hound, "faceoff")
	flow.fight.dogs = [d]
	await _press_bait()
	flow._close("left")
	_ok(main.today.small_fish == 1 and main.pack.baits.size() == 1 and _baits() == 1, "a fight that ends first leaves the fish to the street's dogs")
	main.morning()
	_ok(main.pack.baits.is_empty(), "and a new morning has none of it")


func _baits() -> int:
	return main.today._things.filter(func(t: Dictionary) -> bool: return t.bait).size()


## Rule 13: a move that has not hit that kind of dog yet shows "?", and the tag keeps what is known.
func _unknown(cat: CharacterBody3D, flow: Node) -> void:
	var leader: Dictionary = main.stage.leader
	var dealt := {"weak": leader.weak, "shrug": leader.shrug, "trait": leader["trait"]}
	leader.merge({"weak": "claw", "shrug": "yowl", "trait": "never alone"}, true)
	main.morning()
	await _wait(0.3)
	flow.learned.erase("leader")
	var boss: Node3D = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "leader")[0]
	boss.frozen = true
	cat.put(boss.position + Vector3(0.9, 0, 0))
	await _wait(0.2)
	flow._open(boss, "faceoff")
	var d: Dictionary = flow.facts[boss]
	flow.fight.dogs = [d]
	await _wait(0.1)
	_ok(flow._chips.claw[0] == "? · 1 on %d, breaks 1" % d.n, "a Claw never tried on the leader shows what it takes and a ?: \"%s\"" % flow._chips.claw[0])
	_ok(flow._chips.yowl[0] == "? · 0 on %d, breaks 1" % d.n, "so does a Yowl it would shrug: \"%s\"" % flow._chips.yowl[0])
	flow.tux.tag = 2
	await _wait(0.1)
	_ok(flow._chips.yowl[0] == "? · 1 on %d, breaks 1" % d.n, "a Yowl's chip counts the Tag bonus: \"%s\"" % flow._chips.yowl[0])
	flow.tux.tag = 0
	flow.learned.leader = {"claw": "weak"}
	await _wait(0.1)
	_ok(flow._chips.claw[0] == "2 on %d, breaks 3" % d.n, "once it has hit, the chip says so: \"%s\"" % flow._chips.claw[0])
	flow.learned.erase("leader")
	flow.killer = "leader"
	main._died("dog")
	await _wait(0.1)
	_ok(flow.learned.get("leader", {}).get("claw", "") == "weak" and Rules.preview(flow._seen(d, "claw"), "claw", 2).pieces == 3, "a death by the leader teaches it too")
	var Style := preload("res://look/ui/style.gd")
	var long := Style.width("never alone, not POUNCE, BAT, shrugs Claw, weak to ?", Style.SMALL, Style.text_font())
	_ok(long < 960.0, "the longest line of a tag stays under half the screen: %.0f pixels" % long)
	# the tag's line, with everything a leader can have on it
	for at: Array in [[{}, "never alone, weak to ?"], [{"pounce": "none", "bat": "none"}, "never alone, not POUNCE, BAT, weak to ?"],
			[{"pounce": "none", "yowl": "shrug"}, "never alone, not POUNCE, shrugs Yowl, weak to ?"], [{"claw": "weak", "yowl": "shrug", "bat": "none"}, "weak to CLAW, shrugs Yowl, never alone"]]:
		flow.learned.leader = at[0]
		_ok(flow._line_words(d) == at[1], "known %s: \"%s\"" % [at[0], flow._line_words(d)])
	flow.learned.erase("leader")
	leader.merge(dealt, true)
	main.morning()


func _dog(kind: String) -> Node3D:
	for dog: Node3D in main.pack.dogs:
		if dog.kind == kind and dog.n == M.DOG[kind].n:       # the kind's own number: the deal adds to a dog behind a shut gate
			return dog
	return null


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
