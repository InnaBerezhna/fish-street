extends SceneTree
const M := preload("res://levels/metrics.gd")
const Rules := preload("res://game/rules/rules.gd")
const Budget := preload("res://game/rules/budget.gd")
const Grid := preload("res://game/fight/grid.gd")
const CatBody := preload("res://game/cat/cat.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Ui := preload("res://look/ui/fight.gd")
## The game's own test of a hit and a fight, played in the real main scene with no window. What a player presses, it presses.
##   godot --headless --fixed-fps 60 --path . --script res://game/fight/selftest.gd [-- parts of it, such as: legs bite]

var failed := 0
var main: Node3D
var flow: Node
var cat: CharacterBody3D
var home := Vector3.ZERO


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _wait(0.5)
	cat = main.cat
	home = cat.position
	flow = main.flow
	var only := OS.get_cmdline_user_args()             # -- legs bite: these parts alone, so that several runs share the time
	for part: String in ["street", "legs", "timed", "bite", "cut_short", "bait", "bat", "mates", "traits", "leader", "room", "pack_runs", "unknown", "tiles", "under"]:
		if only.is_empty() or part in only:
			await call("_" + part)

	print("RESULT failed=%d" % failed)
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)                                # real time: with a fixed frame rate a timer of the tree's would pass at once
	await process_frame
	quit(1 if failed > 0 else 0)


# ---------------------------------------------------------------- what a player does

## One press of a button, let go two frames later.
func _tap(action: String) -> void:
	await process_frame                               # a press made here is seen by this frame's _process
	Input.action_press(action)
	await process_frame
	await process_frame
	Input.action_release(action)
	await process_frame


## Waits until the player may press again, or the fight is over.
func _ready_again(limit := 10.0) -> void:
	var until: float = flow._clock + limit
	while flow.fight != null and flow.busy and flow._clock < until:
		await process_frame
	if flow._clock >= until:
		_ok(false, "the fight gives the buttons back")


## One press does a move at the lit dog, with the ring's second press or without.
func _do(move: String, in_time := false) -> void:
	await _tap(flow.BUTTON[move])
	while in_time and flow._swing != "" and flow._presses == 0:
		if flow.hud.ring.visible and flow.hud.ring._seconds - flow.hud.ring._t < 0.09:
			await _tap(flow.BUTTON[move])
		else:
			await process_frame
	await _ready_again()


## The cat in hand jumps from where it stands and comes down on the dog.
func _leap_on(dog: Node3D) -> void:
	var body: CharacterBody3D = flow.hand
	var had: int = flow.facts[dog].n
	for i in 150:
		var to := Vector2(dog.position.x - body.position.x, dog.position.z - body.position.z)
		body.drive = {"move": to.limit_length(1.0) if to.length() > 0.1 else Vector2.ZERO, "jump": i < 2, "held": true}      # two ticks: the first may be overwritten before the body reads it
		await physics_frame
		if flow.facts[dog].n < had or flow.fight == null:
			break
	body.drive = {}
	await _ready_again()


## Ends the turn and plays the dogs' side: the jump button is pressed "never", "early" while the dog still gathers itself, or "now" as the ring shuts.
func _side(when := "never") -> void:
	await _tap("end_turn")
	var pressed := false
	var until: float = flow._clock + 12.0
	while flow.fight != null and flow.busy and flow._clock < until:
		if not flow._waits and when == "now":
			pressed = false
		var ring: Control = flow.hud.ring
		if not pressed and ((when == "early" and flow.fight.side == "dogs" and not flow._waits) or (when == "now" and flow._waits and ring.visible and ring._seconds - ring._t < 0.12)):
			pressed = true
			await _tap("jump")
		await process_frame


## A fight with this dog alone, with Tux on a tile `far` from it. The leader stays the leader the day dealt.
func _fight(dog: Node3D, far := 2.0, start := "faceoff") -> Dictionary:
	dog.frozen = true
	cat.put(_spot(dog, far))
	await _wait(0.3)
	flow._sync()
	flow._open(dog, start)
	return await _alone(dog)


func _alone(dog: Node3D) -> Dictionary:
	var d: Dictionary = flow.facts[dog]
	for other: Dictionary in flow.fight.dogs:
		if not is_same(other, d):
			other.body.frozen = false
			other.body.look.set_kept(false)
	flow.fight.dogs = [d]
	await _wait(0.6)
	flow._turn_ring()
	return d


## Level ground that Tux can walk to, about that far from a dog.
func _spot(dog: Node3D, far: float) -> Vector3:
	var graph: AStar3D = main.cats.steps("tux")
	var best := Vector3.INF
	for a: int in Grid.nodes(graph, graph.get_closest_point(dog.position), far + 2.0):
		var p := graph.get_point_position(a)
		if absf(p.y - dog.position.y) < 0.2 and absf(Rules.flat_dist(p, dog.position) - far) < absf(Rules.flat_dist(best, dog.position) - far) - 0.01:
			best = p
	return best


## Sets the cat in hand on the place of its ground that is nearest.
func _stand(at: Vector3) -> void:
	var board: Node = flow.board
	var best := -1
	for a: int in board.nodes:
		if best < 0 or board.place(a).distance_to(at) < board.place(best).distance_to(at):
			best = a
	flow.hand.put(board.place(best))
	await _wait(0.15)


func _again() -> void:
	main.morning()
	await _wait(0.3)
	flow = main.flow
	cat = main.cat


func _leader_dog() -> Node3D:
	return main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "leader")[0]


# ---------------------------------------------------------------- the street

func _street() -> void:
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
	_ok(flow.fight != null and flow.fight.start == "ambush", "a hit that is not enough freezes the street, and unseen it is an ambush")
	_ok(flow.facts[hound].state == "back" and flow.facts[hound].n == 6, "the hound is on its back with 6 left: %s %d" % [flow.facts[hound].state, flow.facts[hound].n])
	_ok(flow.tux.jump and flow.tux.paw, "putting a dog on its back gives the go again")
	await _ready_again()
	_ok(cat.is_physics_processing() and cat.control and not flow.board.can.claw.is_empty(), "he runs on in the fight, and the Claw reaches the dog")
	await _do("claw")
	_ok(flow.facts[hound].n == 2, "a Claw of 2 on a dog on its back takes 4: %d left" % flow.facts[hound].n)
	await _side()
	_ok(flow.fight != null and flow.fight.round == 2 and not flow.busy, "after the dogs' side it is round 2: %s" % [[flow.fight.round, flow.busy] if flow.fight != null else "no fight"])
	_ok(flow.facts[hound].state == "up", "the hound spent its side getting up")

	# one landing is one hit (the owner saw ten "1"s on one dog)
	await _again()
	var once := _dog("hound")
	once.frozen = true
	var pops: Array = []
	var count := func(n: Node) -> void:
		if n is Ui.HitNumber:
			pops.append(n)
	main.labels.child_entered_tree.connect(count)
	cat.put(once.position + Vector3(0, 1.3, 0))
	await _wait(1.2)
	_ok(pops.size() == 1, "one landing on a dog gives one number: %d" % pops.size())
	main.labels.child_entered_tree.disconnect(count)

	# the owner: "my run just finished ... any reason I had to be stopped from playing?" A bite in the street had taken the last heart
	await _again()
	hound = _dog("hound")
	hound.frozen = true
	cat.put(_spot(hound, 1.0))
	await _wait(0.2)
	flow.tux.hearts = 2
	flow.bitten(hound)
	_ok(flow.tux.hearts == 1 and flow.fight != null and flow.fight.start == "caught", "a bite in the street costs a heart and starts a fight")
	flow._close("left")
	flow.bitten(hound)
	_ok(flow.tux.hearts == 1 and flow.fight != null, "but never the last one: %d" % flow.tux.hearts)
	flow.tux.hearts = 0                                # in the fight it can
	flow._close("lost")
	await _wait(1.0)
	_ok(main.flow.tux.hearts == 3 - main.memory.grey() and main.flow.fight == null and main.cat.position.distance_to(home) < 1.0, "at no hearts he wakes at home with his hearts: %d" % main.flow.tux.hearts)
	main.memory.calm()
	await _again()
	_ok(flow.facts.values().all(func(d: Dictionary) -> bool: return d.state == "up"), "and every dog stands again")

	# a Yowl beside two terriers opens a face-off with that move, and it is their weak point
	var pair: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "terrier" and d.n == 4).slice(0, 2)
	for d: Node3D in pair:
		d.frozen = true
	pair[1].position = pair[0].position + Vector3(1.5, 0, 0)
	cat.put(pair[0].position + Vector3(0.7, 0, 1.2))
	await _wait(0.3)
	flow.paw("yowl")
	_ok(flow.fight != null and flow.fight.start == "faceoff", "a Yowl opens a face-off, never an ambush")
	await _wait(0.4)
	for d: Node3D in pair:
		_ok(flow.facts[d].n == 3 and flow.facts[d].state == "back", "a Yowl takes 1 from a terrier and puts it on its back: %d %s" % [flow.facts[d].n, flow.facts[d].state])
	_ok(flow.fight != null and flow.fight.pile_offered(), "with both dogs down the pile-on is offered")
	await _tap("pile")
	await _ready_again()
	await _wait(0.4)
	_ok(flow.fight == null and pair.all(func(d: Node3D) -> bool: return d.down == "flat"), "and Enter ends it: both are flat")
	_ok(cat.control and cat.is_physics_processing() and cat.look.position.length() < 0.01, "Tux runs again")
	await _wait(0.2)
	flow.hud.card.visible = false
	await _wait(0.2)
	_ok(not flow.tags[pair[0]].visible, "a beaten dog wears no number and no word after the card has closed")


# ---------------------------------------------------------------- the cats' side

## The owner: "all lives hearts disappear in a fight because Tux barely moves". He has his legs all through his turn, before a hit and after it.
func _legs() -> void:
	await _again()
	var hound := _dog("hound")
	var d := await _fight(hound, 4.0)
	var board: Node = flow.board
	d.merge({"n": 60, "full": 60}, true)
	flow._turn_ring()
	var from := cat.position
	var ran := 0.0
	for way: String in ["left", "right", "up", "down"]:
		Input.action_press(way)
		await _wait(0.35)
		Input.action_release(way)
		ran = maxf(ran, Rules.flat_dist(cat.position, from))
	_ok(ran > 1.5, "the street's keys run him about: %.1f tiles in a third of a second" % ran)
	_ok(flow.tux.jump and flow.tux.paw and flow.fight.round == 1, "and it costs nothing")
	await _tap("jump")
	await _wait(0.1)
	_ok(not cat.is_on_floor() and flow.tux.jump, "nor does a jump that lands on no dog")
	await _wait(0.8)
	# his turn has an end: he runs no further than REACH from where it began
	var far := 0.0
	for turn: float in [0.0, 0.5, 1.0, 1.5]:
		cat.drive = {"move": Vector2.from_angle(turn * PI)}
		for i in 150:
			await physics_frame
			far = maxf(far, Rules.flat_dist(cat.position, flow.tux.start))
	cat.drive = {}
	_ok(far < board.REACH + 1.5, "he runs %.1f tiles from where his turn began and no further" % far)
	_ok(flow.fight != null and flow.fight.round == 1 and flow.tux.hearts == 3, "and no time runs for the dogs")
	# the owner: "I never was able to use claw". It is for every dog he can run to, with one press
	await _stand(from)
	_ok(Rules.flat_dist(cat.position, hound.position) > Rules.PAW and not board.can.claw.is_empty(), "the Claw is offered from %.1f tiles away" % Rules.flat_dist(cat.position, hound.position))
	_ok(flow.tags[hound].shows_marks(), "the lit dog says what is known of it")
	var before := cat.position
	await _do("claw")
	_ok(d.n < 60 and Rules.flat_dist(cat.position, before) > 0.9, "one press: he runs up to the dog and claws it: %d left" % d.n)
	_ok(not flow.tux.paw and board.why("claw") == "paw move used", "the paw move is spent, and the chip says so")
	before = cat.position
	cat.drive = {"move": Rules_dir(hound.position, before)}
	await _wait(0.3)
	cat.drive = {}
	_ok(Rules.flat_dist(cat.position, before) > 1.0, "and he runs on, away from it: %.1f tiles" % Rules.flat_dist(cat.position, before))
	# a real jump on its back is the Pounce, and it throws him up
	var n: int = d.n
	await _leap_on(hound)
	_ok(d.n < n and not flow.tux.jump and cat.position.y > hound.position.y + 0.5, "he lands on it: %d, and it throws him %.1f up" % [n - d.n, cat.position.y - hound.position.y])
	n = d.n
	await _wait(1.2)
	if flow.fight.round == 1:
		await _leap_on(hound)
	_ok(d.n == n, "a second landing in the same turn counts for nothing")
	# with both moves gone the turn ends by itself, but never on coral
	flow._close("left")
	await _again()
	hound = _dog("hound")
	d = await _fight(hound, 3.0)
	board = flow.board
	flow.tux.merge({"jump": false, "paw": false}, true)
	board.look()
	_ok(flow._bitten_here(cat.position), "as the round begins he stands where the dog will bite")
	await _wait(2.0)
	_ok(flow.fight.round == 1 and not flow.busy and flow.hud.end.danger, "there his turn does not end by itself, and the prompt is coral")
	var off := Vector3.INF
	for t: Vector2i in cat.field:
		var p := Grid.middle(t, cat.field[t])
		if not flow._bitten_here(p) and p.distance_to(cat.position) < off.distance_to(cat.position):
			off = p
	_ok(off.distance_to(cat.position) < 4.0, "safe ground is %.1f tiles away" % off.distance_to(cat.position))
	cat.put(off)
	await _wait(board.DONE + 0.4)
	await _ready_again()
	_ok(flow.fight != null and flow.fight.round == 2 and flow.tux.hearts == 3, "off it the turn ends, the hound runs past him, and every heart is there: round %d, %d" % [flow.fight.round if flow.fight != null else 0, flow.tux.hearts])
	_ok(d.open or d.state != "up" or d.gone, "and it stands open for it: %s" % d.state)
	# from a perch it is worth its height
	flow._close("left")
	await _again()
	hound = _dog("hound")
	await _fight(hound, 2.0)
	board = flow.board
	var street: int = board.can.pounce.amount
	var high := Vector3.INF
	for a: int in main.cats.steps("tux").get_point_ids():
		var p: Vector3 = main.cats.steps("tux").get_point_position(a)
		if p.y > hound.home_y + 1.9 and Rules.flat_dist(p, hound.position) <= 4.0 and p.y < hound.home_y + 5.0 and p.distance_to(hound.position) < high.distance_to(hound.position):
			high = p
	if high != Vector3.INF:
		cat.put(high)
		await _wait(0.2)
		board.look()
		_ok(not board.can.pounce.is_empty() and board.can.pounce.amount >= street + 3, "from %.0f up the same Pounce is worth more: %d and %d" % [high.y - hound.home_y, street, board.can.pounce.get("amount", 0)])
	# in a fight the sea takes nobody
	cat.position.y = -2.0
	await _wait(0.2)
	_ok(flow.fight != null and cat.position.distance_to(flow.tux.start) < 1.5 and flow.tux.hearts == 3, "a cat that falls in the sea climbs out where its turn began")
	flow._close("left")
	_ok(cat.leash == Vector3.INF and cat.field.is_empty(), "after the fight nothing holds him")


func Rules_dir(from: Vector3, to: Vector3) -> Vector2:
	var d: Vector3 = Rules._flat_dir(from, to)
	return Vector2(d.x, d.z)


## Rule 12: the move's button once more as the ring shuts adds 1. Pressed too early or twice it adds nothing.
func _timed() -> void:
	for at: Array in [["not pressed again", []], ["pressed as the ring shuts", [0.08]], ["pressed too early", [0.24]], ["mashed", [0.1, 0.04]]]:
		await _again()
		var hound := _dog("hound")
		var d := await _fight(hound, 1.0)
		d.merge({"n": 20, "full": 20, "weak": "", "shrug": ""}, true)
		d.face = Rules._flat_dir(hound.position, cat.position)
		flow._turn_ring()
		await _tap("claw")
		for left: float in at[1]:
			while flow._swing != "" and flow.hud.ring._seconds - flow.hud.ring._t > left:
				await process_frame
			Input.action_press("claw")
			await process_frame
			Input.action_release("claw")
		await _ready_again()
		var took: int = 2 + int(at[0] == "pressed as the ring shuts")
		_ok(d.n == 20 - took, "a Claw %s takes %d: %d" % [at[0], took, 20 - d.n])
		flow._close("left")
	# in the street the press in the air throws him higher
	var tops: Array = []
	for presses: int in [0, 1, 2]:
		await _again()
		var hound := _dog("terrier")
		hound.frozen = true
		cat.put(hound.position + Vector3(0, 4, 0))
		var top := 0.0
		var late := false
		for i in 200:
			await physics_frame
			var up := cat.position.y - hound.position.y
			if (presses == 2 and i == 14) or (presses > 0 and not late and up < 1.3):
				late = up < 1.3
				cat.drive = {"jump": true}                  # a press lasts one tick
			if hound.down == "flat":
				top = maxf(top, up)
		cat.drive = {}
		tops.append(top)
	_ok(tops[1] > tops[0] + 1.0 and tops[2] < tops[0] + 0.5, "a timed stomp throws Tux higher: %s" % [tops])


# ---------------------------------------------------------------- the dogs' side

## What keeps a heart when a dog springs: a move he kept takes the bite, or a press as the ring shuts takes him clear of it.
func _bite() -> void:
	for at: Array in [["never", false, 2], ["never", true, 3], ["early", false, 2], ["now", false, 3], ["now", true, 3]]:
		await _again()
		var hound := _dog("hound")
		var d := await _fight(hound, 1.0)
		d.merge({"n": 30, "full": 30}, true)
		flow.tux.jump = at[1]
		flow.tux.paw = false
		flow.board.look()
		var kept: Control = flow._kept[cat]
		_ok(kept.kept == int(at[1]), "a shield stands over him for each move he has not used: %d" % kept.kept)
		var stood := cat.position
		await _side(at[0])
		_ok(flow.tux.hearts == at[2], "a press %s, with his Pounce %s: %d hearts" % [at[0], "kept" if at[1] else "used", flow.tux.hearts])
		_ok((Rules.flat_dist(cat.position, stood) > 0.5) == (at[0] == "now"), "he %s" % ("springs clear" if at[0] == "now" else "is where he was"))
		_ok(flow.fight == null or cat.look.position.length() < 0.05, "and his picture is where he is")
		flow._close("left")
	_ok(flow._kept.is_empty(), "after the fight no shield is left over him")


## A new morning may start at any moment of the dogs' side, and nothing of the old one plays on.
func _cut_short() -> void:
	for moment: String in ["gathers", "springs", "after"]:
		await _again()
		var from := cat.position
		var hound := _dog("hound")
		await _fight(hound, 2.0)
		flow.tux.merge({"jump": false, "paw": false}, true)      # no shield: the bite lands
		await _tap("end_turn")
		var there := false
		for i in 240:
			await process_frame
			there = there or {"gathers": flow.fight.side == "dogs", "springs": flow.hud.ring.visible, "after": flow.tux.hearts < 3}[moment]
			if there:
				break
		_ok(there and flow.busy, "the dogs' side: a dog %s" % moment)
		main.morning()
		flow._open(_dog("hound"), "faceoff")          # and a new fight at once: the old side must not play on in it
		await _wait(0.9)
		_ok(flow.fight != null and flow.fight.round == 1 and not flow.busy and flow.tux.hearts == 3, "a new fight is in its own first round: %s" % [[flow.fight.round, flow.busy, flow.tux.hearts] if flow.fight != null else "none"])
		_ok(cat.position.distance_to(home) < 1.0, "and Tux woke at home: %.1f away" % cat.position.distance_to(home))
		flow._close()


# ---------------------------------------------------------------- the fish and the pots

## Rule 20: once on a cat's turn, a small fish for the nearest standing dog that sees it; each dog takes one in a fight. Hurt, he eats it.
func _bait() -> void:
	await _again()
	var hound := _dog("hound")
	hound.frozen = true
	cat.put(_spot(hound, 3.0))
	await _wait(0.3)
	flow._sync()
	var d: Dictionary = flow.facts[hound]
	var mind: String = hound.mind
	hound.mind = "eat"
	hound.look.feel.state = "eat"
	flow._sync()
	_ok(d.eating and Rules.preview(d, "claw", 2).result == "back", "in the street too, a hit on a dog that eats is one on its weak point")
	hound.mind = mind
	hound.look.feel.state = ""
	flow._sync()
	_ok(not d.eating, "and not once it has eaten")
	d = await _fight(hound, 3.0)
	main.today.small_fish = 3
	hound.look.feel.face_toward(hound.position - cat.position)
	hound.look.feel.heading = atan2(-(hound.position - cat.position).z, (hound.position - cat.position).x)
	d.face = Rules._flat_dir(cat.position, hound.position)
	_ok(flow._no_bait() == "No hungry dog sees it", "a dog that looks away takes no fish: %s" % flow._no_bait())
	d.face = Vector3.ZERO
	var to := cat.position - hound.position
	hound.look.feel.heading = atan2(-to.z, to.x)
	hound.look.feel.face_toward(to)
	await _wait(0.4)
	_ok(flow._no_bait() == "", "one that sees him does: \"%s\"" % flow._no_bait())
	await _tap("bait")
	_ok(main.today.small_fish == 2 and d.plan.get("word", "") == "eats" and not flow._bites.has(hound), "the fish is laid, and the dog shows that it eats and no bite: %d left, %s" % [main.today.small_fish, d.plan.get("word", "")])
	_ok(main.pack.baits.is_empty(), "the dogs outside the fight are not called to it")
	await _tap("bait")
	_ok(main.today.small_fish == 2, "one fish a turn")
	await _side()
	_ok(flow.fight != null and flow.fight.round == 2 and flow.tux.hearts == 3, "it spends its whole turn on it and bites nobody")
	_ok(hound.look.feel.state == "eat" and _baits() == 1, "the fish lies there while it eats")
	await _tap("bait")
	_ok(main.today.small_fish == 2, "each dog takes one fish in a fight")
	await _do("claw")
	_ok(d.state == "back" and flow.learned.get("hound", {}).get("claw", "") != "weak", "a Claw of 2 on a hound that eats is a hit on its weak point, and nothing false is learned: %s %d" % [d.state, d.n])
	await _side()
	_ok(flow.fight != null and flow.fight.round == 3 and _baits() == 0, "then the fish is gone")
	flow.tux.hearts = 1
	flow._turn_ring()
	await _tap("bait")
	_ok(flow.tux.hearts == 2 and main.today.small_fish == 1 and not flow.tux.paw, "hurt, he eats it himself: a heart, and his paw move")
	flow._close("left")

	# a fight that ends before the dog has eaten leaves the fish to the street
	d.merge({"state": "up", "n": 8, "fed": false}, true)
	hound.set_down("")
	d = await _fight(hound, 3.0)
	flow.tux.hearts = 3
	to = cat.position - hound.position
	d.face = Vector3.ZERO
	hound.look.feel.heading = atan2(-to.z, to.x)
	hound.look.feel.face_toward(to)
	await _wait(0.4)
	await _tap("bait")
	flow._close("left")
	_ok(main.today.small_fish == 0 and main.pack.baits.size() == 1 and _baits() == 1, "a fight that ends first leaves the fish to the street's dogs: %s" % [[main.today.small_fish, main.pack.baits.size(), _baits()]])
	main.morning()
	_ok(main.pack.baits.is_empty(), "and a new morning has none of it")


func _baits() -> int:
	return main.today._things.filter(func(t: Dictionary) -> bool: return t.bait).size()


## Bat: a loose thing slides along the ground into a hound, whose weak point it is. In the street it opens the fight, on the board it is aimed.
func _bat() -> void:
	for fights: bool in [false, true]:
		await _again()
		var big: Node3D = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "hound" and d.n == 8)[0]
		big.frozen = true
		var place := _thing_place(big)
		_ok(not place.is_empty(), "a loose thing of day 1 has a dog's place two tiles along the ground")
		if place.is_empty():
			return
		cat.put(place.back)
		await _wait(0.3)
		_ok(main.things.near(cat.position) == place.thing, "the thing beside Tux is the one Bat takes")
		if fights:
			flow._sync()
			flow._open(big, "faceoff")
			await _alone(big)
			await _stand(place.back)
			_ok(not flow.board.can.bat.is_empty(), "in the fight the pot beside him can be batted: \"%s\"" % flow.board.why("bat"))
			await _do("bat")
		else:
			flow.paw("bat")
			await _wait(1.5)
		_ok(flow.fight != null and flow.fight.start == "faceoff", "a batted thing opens a face-off")
		_ok(flow.facts[big].n <= 6 and flow.facts[big].state == "back", "Bat takes 2 and is the hound's weak point: %d %s" % [flow.facts[big].n, flow.facts[big].state])
		_ok(flow.learned.get("hound", {}).get("bat", "") == "weak", "and the hound's tag has learned it")
		flow._close("left")


func _thing_place(dog: Node3D) -> Dictionary:
	for thing: Node3D in main.things.list:
		for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
			var spot: Vector3 = thing.position + dir * 2.0
			var y: float = Collide.height_at(main.town, spot.x, spot.z, thing.position.y + 0.5)
			var back: Vector3 = thing.position - dir
			var by: float = Collide.height_at(main.town, back.x, back.z, thing.position.y + 0.5)
			if is_nan(y) or absf(y - thing.position.y) > 0.4 or is_nan(by) or absf(by - thing.position.y) > 0.4 or thing.weight > 2:
				continue
			dog.position = Vector3(spot.x, y, spot.z)
			dog.home_y = y
			if main.things.preview(thing, dir, [dog]).dog == dog:
				return {"thing": thing, "back": back}
	return {}


# ---------------------------------------------------------------- the cats beside him

func _friend(kind: String) -> CharacterBody3D:
	var body: CharacterBody3D = CatBody.new()
	body.kind = kind
	body.town = main.town
	body.control = false
	main.add_child(body)
	main.beside = [body]
	return body


## The big tomcat and the grey cat have their turns after Tux, each with its own four moves.
func _mates() -> void:
	await _again()
	var tom := _friend("tom")
	var hound := _dog("hound")
	tom.put(cat.position)                              # streets away: he leaps in
	var d := await _fight(hound, 2.0)
	d.merge({"n": 40, "full": 40, "weak": "", "shrug": ""}, true)
	_ok(flow.fight.cats.size() == 2 and Rules.flat_dist(tom.position, hound.position) <= flow.GATHER + 0.5 and tom.look.position.length() < 0.1, "a cat that was streets away has leapt in, %.1f from the dog" % Rules.flat_dist(tom.position, hound.position))
	_ok(flow.hud.order.visible and flow.hud.party.visible, "whose turn it is stands on the screen")
	await _tap("tag")
	_ok(flow.hand == tom, "Q takes the other cat, in the order the player likes")
	await _tap("tag")
	_ok(flow.hand == cat, "and back")
	await _tap("end_turn")
	_ok(flow.hand == tom and not flow.busy, "after Tux's turn the player moves the big tomcat")
	await _stand(_spot(hound, 1.0))
	_ok(not flow.board.can.pounce.is_empty(), "the hound is within his slam")
	var stood := tom.position
	await _do("pounce")
	_ok(d.n <= 38 and tom.position.distance_to(stood) < 0.1, "his body slam takes 2 or more, and he does not bounce: %d of 40" % d.n)
	var was := hound.position
	d.state = "up"
	await _do("claw")
	_ok(d.n <= 35, "and his Claw 3: %d" % d.n)
	_ok(Rules.flat_dist(hound.position, was) > 0.9 or d.state != "up", "which shoulders it away: %.1f tiles" % Rules.flat_dist(hound.position, was))
	flow._close("left")
	tom.queue_free()

	# the owner: "the grey cat is not involved in the fighting". Her bell leads a dog away, and she lands on dogs as he does
	await _again()
	var grey := _friend("grey")
	hound = _dog("hound")
	grey.put(_spot(hound, 2.0))
	d = await _fight(hound, 3.0)
	d.merge({"n": 30, "full": 30}, true)
	await _tap("end_turn")
	_ok(flow.hand == grey and not flow.busy, "after Tux's turn the player moves her")
	_ok(flow._chips.yowl[0] == "the hound follows her", "her Yowl is the bell: \"%s\"" % flow._chips.yowl[0])
	await _do("yowl")
	_ok(d.plan.word == "follows" and not flow._bites.has(hound), "the hound that hears it bites nobody: %s" % d.plan.word)
	await _leap_on(hound)
	_ok(d.n < 30, "and she lands on it: %d of 30 left" % d.n)
	flow._close("left")
	main.beside = []
	grey.queue_free()


# ---------------------------------------------------------------- the leader

func _traits() -> void:
	# dealt to the rules, a roof keeps a Pounce off, and a hit wakes the hound beside it
	var dealt: String = main.stage.leader["trait"]
	main.stage.leader["trait"] = "under cover"
	await _again()
	var boss := _leader_dog()
	boss.frozen = true
	_ok(flow.facts[boss]["trait"] == "under cover", "the rules know the leader's trait")
	var n: int = flow.facts[boss].n
	var y: float = Collide.height_at(main.town, boss.position.x, boss.position.z)
	cat.put(Vector3(boss.position.x, y + 1.5, boss.position.z))
	await _wait(0.8)
	_ok(cat.is_on_floor() and cat.position.y > boss.position.y + 1.5 and flow.fight == null, "a drop on a leader under cover ends on the roof")
	var out := Vector3.ZERO
	for dir: Vector3 in [Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]:
		var spot: Vector3 = boss.position + dir * 0.85
		if main.town.is_dog_ground(main.town.idx(floori(spot.x), floori(spot.z))) and absf(Collide.height_at(main.town, spot.x, spot.z) - boss.home_y) < 0.1:
			out = dir
			break
	cat.put(boss.position + out * 0.85 + Vector3.UP * 4.0)
	await _wait(1.0)
	_ok(out != Vector3.ZERO and flow.fight == null and flow.facts[boss].n == n, "nor does one that comes down past the roof's edge hit it")
	var d := await _fight(boss, 3.0)
	_ok(flow.board.can.pounce.is_empty() and flow.board.why("pounce") != "", "on the board nobody pounces on it there: \"%s\"" % flow.board.why("pounce"))
	flow._close("left")
	boss.position += out * 1.5
	d = await _fight(boss, 3.0)
	_ok(not flow.board.can.pounce.is_empty(), "drawn out, it can be pounced on")
	var tag: Control = flow.tags[boss]
	_ok(tag.shows_marks() and "under cover" in tag.marks, "the lit leader's line has its trait: \"%s\"" % tag.marks)
	flow._close("left")
	main.stage.leader["trait"] = "never alone"
	await _again()
	boss = _leader_dog()
	boss.frozen = true
	var mate: Node3D = main.pack._beside
	_ok(mate.mind == "sleep", "the hound beside the leader sleeps")
	cat.put(boss.position + (boss.position - mate.position))
	await _wait(0.2)
	flow.paw("claw")
	await _wait(0.6)
	_ok(flow.fight != null and mate.mind == "sit" and Rules._has(flow.fight.dogs, flow.facts[mate]), "a Claw on the leader wakes it, and it is in the fight")
	main.stage.leader["trait"] = dealt


## The leader: a number made for who comes, a guard to break, teeth in front, a howl to stop, and half its number makes it angry.
func _leader() -> void:
	await _again()
	var boss := _leader_dog()
	boss.frozen = true
	var fit: Dictionary = Budget.leader(main.index, [flow.tux], boss.n)
	_ok(flow.facts[boss].n == fit.n and flow.facts[boss].guard == fit.guard, "it wears in the street what the maths gives for a Tux alone: %d, %d shields" % [flow.facts[boss].n, flow.facts[boss].guard])
	var tom := _friend("tom")
	flow.size_up()
	var pair: Dictionary = Budget.leader(main.index, [flow.tux, Rules.new_cat("tom")], boss.n)
	_ok(flow.facts[boss].n == pair.n and pair.n > fit.n, "with the big tomcat beside him it is more of a match: %d" % pair.n)
	main.beside = []
	tom.queue_free()
	flow.size_up()
	_ok(flow.facts[boss].n == fit.n, "and alone again it is not")

	# day rule 8: a first-day Tux cannot fold the leader from the 2 he can stand on
	cat.put(boss.position + Vector3(0, 2, 0))
	await _wait(1.0)
	var d: Dictionary = flow.facts[boss]
	_ok(flow.fight != null and flow.fight.start == "faceoff" and d.state == "up" and d.n < fit.n and d.n > fit.n / 2, "an unseen drop of 2 on the leader is a face-off, and its guard takes half of it: %s %d" % [d.state, d.n])
	_ok(d.guard < d.guard_full, "and it broke a shield: %d of %d" % [d.guard, d.guard_full])
	_ok(flow.hud.boss.visible, "its number and its shields stand large on the screen")
	flow._close("left")

	d = await _fight(boss, 1.0)
	d.merge({"n": 60, "full": 60, "guard": 6, "guard_full": 6, "weak": "bat", "shrug": "yowl", "moves": ["charge"], "beat": 0}, true)
	d.face = Rules._flat_dir(boss.position, cat.position)
	flow._turn_ring()
	# the owner: "not all bosses react to voice?" Even one that shrugs it loses a shield
	await _do("yowl")
	_ok(d.guard == 5 and d.n == 60, "a voice it shrugs still breaks a shield: %d of 6" % d.guard)
	var beside: Vector3 = Rules._flat_dir(boss.position, cat.position)
	for side: Array in [["its teeth", 1.0, 1], ["its back", -1.0, 2]]:
		flow.tux.paw = true
		d.merge({"guard": 6, "n": 60}, true)
		d.face = beside * float(side[1])
		var hearts: int = flow.tux.hearts
		await _do("claw")
		_ok(d.guard == 6 - int(side[2]) and flow.tux.hearts == hearts and flow.fight.side == "cats", "a Claw at %s breaks %d, and costs no heart: %d, %d of 60" % [side[0], side[2], d.guard, d.n])
	# broken it lies there
	flow.tux.hearts = 3
	flow.tux.paw = true
	d.guard = 1
	flow._turn_ring()
	await _do("claw")
	_ok(d.state == "back" and boss.down == "back" and flow._bites.is_empty() and flow.fight.pile_offered(), "its last shield broken it lies there, bites nowhere, and the pile-on is offered: %s" % d.state)
	await _side()
	_ok(d.state == "back" and flow.fight.side == "cats", "it lies through the dogs' side")
	# half its number: angry
	d.merge({"n": 31, "angry_moves": ["leap"]}, true)
	await _do("claw")
	_ok(d.angry and d.state == "up" and d.guard == 6 and boss.down == "", "at half its number it is angry: on its feet, with a whole guard: %d, %s" % [d.n, d.state])
	await _side("now")
	_ok(d.plan.word == "leap" and flow._bites[boss].size() >= 4, "it shows where it will come down: %d tiles" % flow._bites.get(boss, {}).size())
	_ok(flow._bites[boss].has(Grid.tile(boss.position)), "and that whoever ends beside it is bitten too")
	var stood := boss.position
	flow.tux.hearts = 3
	flow.tux.merge({"jump": false, "paw": false}, true)
	await _side()
	_ok(flow.tux.hearts == 2 and Rules.flat_dist(boss.position, stood) < 0.1, "who stays there is bitten, and it is back at its place: %d hearts, %.1f away" % [flow.tux.hearts, Rules.flat_dist(boss.position, stood)])
	flow.tux.hearts = 3
	d.merge({"moves": ["howl"], "beat": -1, "guard": 3}, true)
	await _side("now")
	_ok(d.plan.word == "howl" and flow.tags[boss].next_move == "howl: break %d" % flow.fight.howl_needs(), "it says how to stop the howl: \"%s\"" % flow.tags[boss].next_move)
	var had: int = flow.fight.active().size()
	d.guard = 3
	flow.tux.hearts = 3
	await _side("now")
	_ok(d.guard == 3 + Rules.HOWL_MENDS and flow.fight.active().size() == had + flow.HOWLS, "a howl mends two shields and brings %d dogs: %d, %d" % [flow.HOWLS, d.guard, flow.fight.active().size() - had])
	flow._close("left")

	# story: a leader that kills him with a trick he did not know has that trick written down
	await _again()
	var trick: String = flow.facts[_leader_dog()].weak
	flow.learned.erase("leader")
	flow.killer = "leader"
	main._died("dog")
	_ok(main.memory.receipts[-1] == "the leader is weak to %s" % trick.to_upper() and main.flow.learned.leader[trick] == "weak", "killed by the leader, the receipt says its weak point: \"%s\"" % main.memory.receipts[-1])
	main.flow.killer = "terrier"
	main._died("dog")
	_ok(not "shrugs" in main.memory.receipts[-1] and not "weak" in main.memory.receipts[-1], "killed by another dog, nothing more of the leader's tricks is given: \"%s\"" % main.memory.receipts[-1])


## The owner: "this grid is too small and crowded for such a turn-based combat". The fight goes to open ground, nobody but its own dogs stands there,
## and a beaten dog does not lie on it.
func _room() -> void:
	var dealt: String = main.stage.leader["trait"]
	for day: int in [1, 2, 3, 4]:
		main.day(day)
		await _wait(0.3)
		main.stage.leader["trait"] = ""
		await _again()
		var boss := _leader_dog()
		boss.frozen = true
		var post := boss.position
		cat.put(_spot(boss, 2.0))
		await _wait(0.2)
		flow._sync()
		var from := Time.get_ticks_usec()
		flow._open(boss, "faceoff")
		var took := (Time.get_ticks_usec() - from) / 1000.0
		await _wait(0.8)
		var tiles: int = flow.board.tiles().size()
		_ok(tiles >= 45, "day %d: the board has %d tiles, the leader %.0f from its post, in %.0f ms" % [day, tiles, Rules.flat_dist(post, boss.position), took])
		var field: Dictionary = cat.field
		var free: Array = field.keys().map(func(t: Vector2i) -> Vector3: return Grid.middle(t, field[t])).filter(func(p: Vector3) -> bool: return not flow._bitten_here(p))
		var worst: float = field.keys().map(func(t: Vector2i) -> float: return free.reduce(func(least: float, p: Vector3) -> float: return minf(least, p.distance_to(Grid.middle(t, field[t]))), INF)).max()
		_ok(free.size() * 2 >= field.size() and worst < 5.0, "%d of them no dog will bite on, and from anywhere one is %.1f tiles away at the most" % [free.size(), worst])
		var strangers: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.down == "" and d.visible and not Rules._has(flow.fight.dogs, flow.facts[d]) and Rules.flat_dist(d.position, boss.position) < 7.0 and absf(d.position.y - boss.position.y) < 2.0)
		_ok(strangers.is_empty() and flow.fight.active().size() == 1 + int(flow.facts[boss].dogs), "with the leader's own %d dogs and no other: %d" % [flow.fight.active().size() - 1, strangers.size()])
		_ok(boss.look.scale.x < 0.8, "drawn as pieces")
		var out: Array = flow._outside.duplicate()
		if flow.fight.active().size() > 1:
			var d: Dictionary = flow.fight.active().filter(func(o: Dictionary) -> bool: return o.kind != "leader")[0]
			var lay: Vector3 = d.body.position
			d.merge({"n": 0, "state": "flat"}, true)
			flow._pose(d)
			await _wait(1.3)
			_ok(d.body.down == "flat" and (d.body.position.distance_to(lay) > 0.5 or d.body._loop[0].distance_to(lay) < 0.5) and d.body.look.position.length() < 0.01, "a beaten dog is knocked off the board: %.0f away" % d.body.position.distance_to(lay))
		flow._close("left")
		await _wait(0.5)
		_ok(boss.look.scale.x == 1.0 and out.all(func(b: Node3D) -> bool: return b.visible and not b.frozen), "after it they are their own size, and the %d sent away are back" % out.size())
	main.stage.leader["trait"] = dealt
	main.day(1)
	await _wait(0.3)
	cat = main.cat
	flow = main.flow


## The owner: "when I beat the boss but didn't touch the second dog, the boss resurrected and the second dog was there too". A flat leader is
## the end of the fight: it stays flat, its pack is seen running off, and every heart is back.
func _pack_runs() -> void:
	await _again()
	var boss := _leader_dog()
	boss.frozen = true
	cat.put(_spot(boss, 1.0))
	await _wait(0.3)
	flow._sync()
	flow._open(boss, "faceoff")
	var other: Node3D = null
	for d: Dictionary in flow._called([flow.facts[boss]], [flow.tux], 1):
		flow.fight.dogs.append(d)
		other = d.body
	if other == null:
		other = flow.fight.dogs.filter(func(d: Dictionary) -> bool: return d.kind != "leader")[0].body
	await _wait(0.6)
	var boss_d: Dictionary = flow.facts[boss]
	boss_d.merge({"n": 1, "angry": true, "guard": 1, "weak": "", "shrug": ""}, true)
	flow.tux.hearts = 1
	main.memory.calm()
	flow._turn_ring()
	var won: Array = []
	flow.ended.connect(func(how: String) -> void: won.append(how))
	var other_n: int = flow.facts[other].n
	flow.board._way = Rules._flat_dir(cat.position, boss.position)      # he faces the leader
	flow.board.look()
	await _tap("claw")
	var seen: Array = []
	for i in 200:
		await process_frame
		if flow.fight == null and other.look.position.length() > 0.1:
			seen.append(other.look.position.length())
	_ok(won == ["won"] and flow.fight == null, "one hit on the leader's last point ends the fight, whoever stands beside it: %s" % [won])
	_ok(boss.down == "flat" and boss_d.state == "flat", "it is flat and stays flat")
	_ok(flow.facts[other].state == "up" and flow.facts[other].n == other_n and seen.size() > 20 and seen.max() > 8.0, "the dog he never touched is seen running off, for %d frames, %.0f tiles" % [seen.size(), seen.max() if not seen.is_empty() else 0.0])
	_ok(other.visible and other.look.position.length() < 0.01 and not other.has_meta("post") and not other.frozen, "and is back on its own round")
	_ok(flow.tux.hearts == 3, "every heart is back: %d" % flow.tux.hearts)
	await _wait(2.0)
	_ok(boss.down == "flat" and flow.fight == null, "and nothing starts again")


## Rule 13: a move that has not hit that kind of dog yet shows "?", and the tag keeps what is known.
func _unknown() -> void:
	var leader: Dictionary = main.stage.leader
	var dealt := {"weak": leader.weak, "shrug": leader.shrug, "trait": leader["trait"]}
	leader.merge({"weak": "claw", "shrug": "yowl", "trait": "never alone"}, true)
	await _again()
	flow.learned.erase("leader")
	var boss := _leader_dog()
	var d := await _fight(boss, 1.0)
	d.face = Rules._flat_dir(boss.position, cat.position)
	flow.board.look()
	_ok(flow._chips.claw[0] == "? · 1 on %d, breaks 1" % d.n, "a Claw never tried on the leader shows what it takes and a ?: \"%s\"" % flow._chips.claw[0])
	_ok(flow._chips.yowl[0] == "? · 1 on %d, breaks 1" % d.n, "so does a Yowl it would shrug: \"%s\"" % flow._chips.yowl[0])
	flow.tux.tag = 3
	flow.board.look()
	_ok(flow._chips.yowl[0] == "? · 2 on %d, breaks 1" % d.n, "a Yowl's chip counts the Tag bonus: \"%s\"" % flow._chips.yowl[0])
	flow.tux.tag = 0
	flow.learned.leader = {"claw": "weak"}
	flow.board.look()
	_ok("breaks 3" in flow._chips.claw[0] and not "?" in flow._chips.claw[0], "once it has hit, the chip says so: \"%s\"" % flow._chips.claw[0])
	var Style := preload("res://look/ui/style.gd")
	var long := Style.width("never alone, not POUNCE, BAT, shrugs Claw, weak to ?", Style.SMALL, Style.text_font())
	_ok(long < 960.0, "the longest line of a tag stays under half the screen: %.0f pixels" % long)
	# the tag's line, with everything a leader can have on it
	for at: Array in [[{}, "never alone, weak to ?"], [{"pounce": "none", "bat": "none"}, "never alone, not POUNCE, BAT, weak to ?"],
			[{"pounce": "none", "yowl": "shrug"}, "never alone, not POUNCE, shrugs Yowl, weak to ?"], [{"claw": "weak", "yowl": "shrug", "bat": "none"}, "weak to CLAW, shrugs Yowl, never alone"]]:
		flow.learned.leader = at[0]
		_ok(flow._line_words(d) == at[1], "known %s: \"%s\"" % [at[0], flow._line_words(d)])
	flow.learned.erase("leader")
	flow._close("left")
	leader.merge(dealt, true)


# ---------------------------------------------------------------- the drawn tiles

## The drawn tiles tell the truth: off the coral nobody is bitten, and on it nearly everybody is. Every kind of dog in the real
## town, the cat anywhere on the tiles of his turn.
func _tiles() -> void:
	await _again()
	seed(11)
	var lies: Array = []
	var on := 0
	var bit := 0
	var safe_ends := 0
	var turns := 0
	var graph: AStar3D = main.cats.steps("tux")
	for n in 200:
		var body: Node3D = main.pack.dogs[randi() % main.pack.dogs.size()]
		var d: Dictionary = flow.facts[body]
		var from: Vector3 = body._loop[randi() % body._loop.size()]
		body.position = from
		body.home_y = from.y
		d.merge({"kind": ["terrier", "hound", "whippet", "bulldog", "leader"][n % 5], "pos": from, "state": "up", "gone": false, "beat": n % 2, "misses": 0}, true)
		var start: Vector3 = graph.get_point_position(graph.get_closest_point(from + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))))
		var tux: Dictionary = flow.tux
		cat.position = start
		tux.merge({"hearts": 9, "max_hearts": 9, "pos": start, "out": false}, true)
		var f := Rules.Fight.new([tux], [d], "faceoff")
		flow.fight = f
		f.begin_cats_side(flow._geo())
		flow._turn_ring()
		var field: Dictionary = flow.board.tiles()
		var spots: Array = field.keys()
		turns += 1
		safe_ends += int(spots.any(func(t: Vector2i) -> bool: return not flow._bitten_here(Grid.middle(t, field[t]))))
		var coral_spots: Array = spots.filter(func(at: Vector2i) -> bool: return flow._bitten_here(Grid.middle(at, field[at])))
		if n % 2 == 0 and not coral_spots.is_empty():      # little of the ground is coral: half the turns end there
			spots = coral_spots
		var t: Vector2i = spots[randi() % spots.size()]
		tux.pos = Grid.middle(t, field[t])
		cat.position = tux.pos
		tux.merge({"jump": false, "paw": false}, true)
		var coral: bool = flow._bitten_here(tux.pos)
		f.end_cats_side()
		var geo: Dictionary = flow._geo().merged({"dodges": func(_d: Dictionary, _c: Dictionary) -> bool: return false})
		var hurt := false
		for e: Dictionary in f.dogs_side(geo):
			hurt = hurt or not e.bit.is_empty() or not e.shaken.is_empty()
		on += int(coral)
		bit += int(coral and hurt)
		if hurt and not coral:
			lies.append("%s at %s, cat %s" % [d.kind, from, tux.pos])
	flow.fight = null
	await _again()
	_ok(lies.is_empty(), "off the coral nobody is bitten: %d of %d, %s" % [lies.size(), turns - on, lies.slice(0, 3)])
	_ok(on > 30 and bit >= on * 0.9, "on the coral a dog bites: %d of %d" % [bit, on])
	_ok(safe_ends == turns, "every turn has a safe tile to end on: %d of %d" % [safe_ends, turns])


func _under() -> void:
	# the owner's play: a dog ran into the ground under Tux, and nothing could hit it there. Every kind of dog, a cat anywhere near it, one dogs' side
	var town: Object = main.town
	seed(7)
	var under: Array = []
	var bitten := 0
	var geo: Dictionary = flow._geo()
	geo.erase("danger")                               # these dogs have no tiles drawn: their shapes decide
	var side := [0]
	geo.dodges = func(_d: Dictionary, _c: Dictionary) -> bool: return side[0] == 0      # the first bite is dodged, the next lands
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
		for k in 3:
			side[0] = k
			f.begin_cats_side(geo)
			tux.merge({"jump": false, "paw": false}, true)
			flow.fight = f
			f.end_cats_side()
			for e: Dictionary in f.dogs_side(geo):
				bitten += e.bit.size()
			for who: Dictionary in [d, tux]:
				var floor_y: float = Collide.height_at(town, who.pos.x, who.pos.z, who.pos.y + 0.5)
				if d.state != "flat" and (is_nan(floor_y) or absf(floor_y - who.pos.y) > 0.3):
					under.append("%s %s from %s, cat %s" % [kind, "dog" if is_same(who, d) else "cat", from, tux.pos])
			if d.state == "flat":
				break
	flow.fight = null
	_ok(under.is_empty(), "nobody ends a dogs' side in the ground: %d, %s" % [under.size(), under.slice(0, 4)])
	_ok(bitten > 60, "and the dogs still bite: %d" % bitten)



## The dog of that kind nearest to home, so that a new deal does not send the test to another part of the town.
func _dog(kind: String) -> Node3D:
	var best: Node3D = null
	for dog: Node3D in main.pack.dogs:
		if dog.kind == kind and dog.n == M.DOG[kind].n and (best == null or dog.position.distance_to(home) < best.position.distance_to(home)):       # the kind's own number: the deal adds to a dog behind a shut gate
			best = dog
	return best


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
