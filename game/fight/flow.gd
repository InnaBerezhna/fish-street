extends Node
## Hits and fights: what a landing, a paw move or a bite does in the street, and the fight's flow once the
## street freezes. The rules are game/rules/rules.gd; this file shows them and reads the buttons.

const Rules := preload("res://game/rules/rules.gd")
const M := preload("res://levels/metrics.gd")
const Look := preload("res://look/look.gd")
const Ui := preload("res://look/ui/fight.gd")
const Marks := preload("res://look/marks/marks.gd")
const Fx := preload("res://look/fx/fx.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Budget := preload("res://game/rules/budget.gd")
const Board := preload("res://game/fight/board.gd")
const Grid := preload("res://game/fight/grid.gd")
const Style := preload("res://look/ui/style.gd")

const THROWN := {"terrier": 6.0, "hound": 9.0, "leader": 11.0}     # movement rule 15
const THROWN_TIMED := 2.0
const CLAW_PUSH := {"tux": 1.0, "tom": 3.0, "grey": 1.0}      # tiles a Claw slides a dog; the big tomcat's shoulder 3 (cats note)
const NAMES := {"tux": "Tux", "tom": "The big tomcat", "grey": "The grey cat"}
const TIMED_PRESS := 0.13        # fight rule 12: the last part of the ring's way
const BEAT := 0.1                # the pause after a dog's move on the dogs' side: 0.3 felt too slow in the first playtest
const NEXT := 0.12               # [ASSUMPTION] a dog that will bite nobody does not keep the next one waiting: they go this soon after each other
const CROUCH := 0.35             # [ASSUMPTION] seconds a dog gathers itself before it springs at a cat, always the same: the player can learn it
const SPRINGS := 0.5             # [ASSUMPTION] seconds from its spring to its teeth, while the ring closes on the cat
const BLOCK := 0.3               # [ASSUMPTION] a press in the last part of that springs clear. It was 0.24 after a wait of any length, and nobody could learn it
const LANDS := 1.5               # [ASSUMPTION] a turn that ends in the air waits this long at the most for the ground
const FIGHT_NEAR := 0.62         # [ASSUMPTION] the camera's nearest in a fight, as a share of the note's distance: it was 15 percent closer, and the animals were specks
const TILT := 14.0               # [ASSUMPTION] degrees a fight is looked down on more than the street: the rows of tiles lay on each other, and at 22 a jump could not be judged
const PIECE := 0.75              # [ASSUMPTION] a dog is drawn this large on the board: at its full size a leader covers eight tiles
const OPEN_FAR := 12.0           # [ASSUMPTION] a leader that is hit flies to the widest ground this near, and all of them after it
const HOWLS := 2                 # [ASSUMPTION] dogs that a howl brings
const RUNS := 0.8                # [ASSUMPTION] seconds a dog that gives up is seen running off over the walls
const GATHER := 4.0              # [ASSUMPTION] a cat beside Tux further than this from the dog leaps in as the fight begins
const CALL_FAR := 60.0           # [ASSUMPTION] from how far they come: about a place
const WET := -1.5                # so far under the quay a cat of the fight is in the water
const UP_AGAIN := 3.0            # a dog left on its back when a fight ends gets up after this long
const LEADER_AMBUSH := false     # [ASSUMPTION] a leader is never ambushed: with it a 12 folds to a drop of 2 and an Again (fight note, history)
const BUTTON := {"pounce": "jump", "claw": "claw", "bat": "bat", "yowl": "yowl"}      # the action of each move
const STARTS := {"ambush": "Ambush", "faceoff": "Face-off", "caught": "Caught"}

signal opened                    # the street froze: the cats beside Tux are the fight's now
signal ended(how: String)        # "won" | "lost" | "left"
signal hearts_changed
signal dog_flat(dog: Node3D)     # a dog went flat, in the street or in a fight

var game: Node3D                 # the main scene: cam, cat, pack, town, street, labels
var hud: Ui.Hud
var fight: Rules.Fight           # null in the street
var tux := {}                    # the rules' Tux; his hearts last the whole morning
var hand: CharacterBody3D        # the body the player moves: Tux in the street, any cat of the fight in a fight
var me := {}                     # the rules' cat for that body
var mates := {}                  # the body of a cat that fights beside Tux -> its rules' cat, for this morning
var facts := {}                  # a dog's body -> the rules' dog
var tags := {}                   # a dog's body -> its number tag
var learned := {}                # kind -> {move: "weak" | "shrug" | "none"}; kept through every death
var busy := false                # something is playing, a move or the dogs' side: no button is read
var board: Board                 # the cats' side: where the cat in hand may go and what its moves would do
var killer := ""                 # the kind of the dog that bit last, for the receipt
var fell := ""                   # what took his last heart, in words for the morning card
var was_loud := false            # the fight that just ended had got loud
var push_more := 0               # what his finds, his scar and his hams add to his Push, and
var batted := 0                  # what of it is in a batted thing's hit

var _marks := {}                 # a dog's body -> the arrow of its shown charge on the ground
var _backs := {}                 # a dog's body -> the teal mark behind it
var _bites := {}                 # a dog's body -> the tiles it bites on its side
var _safe: MeshInstance3D        # the tiles drawn: where the cat in hand may go, and
var _coral: MeshInstance3D       # where a dog will bite
var _stand: MeshInstance3D       # the ring under the cat in hand: teal, or coral with teeth on a coral tile
var _blue: Tween                 # the street on its way into the fight's blue, or out of it
var _mouthful := false           # he had the big fish as the fight began, and takes it up again after it
var _waits := false              # a dog springs at a cat: the jump button is the dodge now
var _leap_at := -1.0             # when it was pressed, or -1
var _pounce: Ui.PounceChip
var _kept_round := 0             # hole 2: a fight left and begun again keeps its count of rounds
var _stats := {"turns": 0, "biggest": 0, "chain": 0, "run": 0, "lost": 0}
var _chips := {}                 # what each chip last showed, so it is redrawn only on a change
var _aimed: Node3D
var _swing := ""                 # the move that is on its way to a dog: its button pressed again is the timed press
var _hit_at := 0.0               # when it gets there
var _flights := {}               # an animal's body -> the tween that brings its look to where the body already stands
var _acts := {}                  # the dog that moves now
var _moving: Array = []          # the bodies of the dogs that are on their way at the same time
var _kept := {}                  # a cat's body -> the shields over it: the moves it has not used
var _outside: Array = []         # the bodies of dogs that stood near a leader and are not needed: out of the picture until the fight is over
var _wide := AABB()              # the board that the camera holds
var _framed := []                # for whose go that was worked out: the camera stands still while a cat acts
var _focus: Array = []           # the bodies the camera goes in on, or none
var _sized := []                 # what the leaders were last sized for: Tux's three numbers and the cats beside him
var _clock := 0.0                # game time, so that a hit-stop or a pause does not eat the timed press
var _press_at := 0.0             # when the move's button was pressed again, and
var _presses := 0                # how often: more than once is mashing, and earns nothing
var _moves: Array[Tween] = []    # the dogs' side is moving animals: a fight that closes stops them there
var _flying := 0                 # batted things still on their way
var _struck: Array = []          # what the thing batted in this fight has hit: [dog, amount]
var _tag_down := false           # Tag was pressed in this fight: the same button is Sneak in the street, and its release must not hand the go over
var _fish: Array = []            # the small fish laid in this fight: {at, dog}


func _ready() -> void:
	hud = Ui.Hud.new()
	hud.visible = false
	game.labels.add_child(hud)
	_pounce = Ui.PounceChip.new()
	_pounce.set_shown(false)
	game.labels.add_child(_pounce)
	board = Board.new()
	board.flow = self
	add_child(board)
	hand = game.cat
	game.cat.landed_on.connect(landed)


## A new morning: every dog stands again and Tux has his hearts.
func morning() -> void:
	_close()
	_flying = 0                                        # a death frees a thing in the air, and Bat must not wait for it
	_struck.clear()
	_sized = []
	tux = Rules.new_cat("tux", {"body": game.cat})
	me = tux
	mates.clear()
	_kept_round = 0
	for tag: Control in tags.values():
		tag.queue_free()
	tags.clear()
	facts.clear()
	for dog: Node3D in game.pack.dogs:
		know(dog)


## The rules' dog for a body, made the first time it is asked for.
func know(dog: Node3D) -> Dictionary:
	if not facts.has(dog):
		var o := {"n": dog.n, "body": dog}
		if dog.kind == "leader":
			var does: Dictionary = Rules.LEADER[game.index]
			o.merge({"weak": game.stage.leader.get("weak", ""), "shrug": game.stage.leader.get("shrug", ""), "wary": not LEADER_AMBUSH, "trait": game.stage.leader.get("trait", ""),
				"moves": does.moves, "angry_moves": does.angry})
		facts[dog] = Rules.new_dog(dog.kind, o)
		var tag := Ui.DogTag.new()
		game.labels.add_child(tag)
		tag.set_dog(dog.n)
		tag.pin(game.cam, dog, Vector3(0, 1.7, 0))
		tags[dog] = tag
	return facts[dog]


## A leader is a match for who comes: its number and its guard are worked out from what Tux and the cats beside him can do in a round
## (game/rules/budget.gd). It wears that number in the street already, so the player reads it before he jumps. One he has fought keeps what it had.
func size_up() -> void:
	tux.merge({"leap": int(game.cat.leap), "push": batted}, true)
	var now := [game.index, tux.hit, tux.leap, tux.push, game.beside.size()]
	if now == _sized:
		return
	_sized = now
	var side: Array = [tux] + game.beside.map(func(b: Node3D) -> Dictionary: return Rules.new_cat(b.kind))
	for d: Dictionary in facts.values():
		if d.kind == "leader" and not d.has("met") and d.state == "up" and is_instance_valid(d.body):
			var fit := Budget.leader(game.index, side, d.body.n)
			d.merge({"n": fit.n, "full": fit.n, "guard": fit.guard, "guard_full": fit.guard, "side": fit.side, "dogs": fit.dogs}, true)
			tags[d.body].set_dog(d.n)


func _sync() -> void:
	tux.pos = game.cat.position
	for body: Node3D in mates:
		mates[body].pos = body.position
	for dog: Node3D in facts:
		facts[dog].pos = dog.position
		# [ASSUMPTION] A dog still in its "!" has not noticed yet: a falling cat is smelled in its last tenth of a second, and that would end every ambush.
		facts[dog].noticed = dog.has_noticed and dog.mind != "alert"
		if fight == null:                         # [ASSUMPTION] rule 20 holds in the street too: a hit on a dog at a fish is one on its weak point
			facts[dog].eating = dog.mind == "eat" and dog.look.feel.state == "eat"


## The rules' dogs within `far` of a place that are not flat.
func _near(at: Vector3, far: float) -> Array:
	var out: Array = []
	for dog: Node3D in facts:
		if facts[dog].state != "flat" and Rules.flat_dist(at, dog.position) <= far and absf(at.y - dog.position.y) < 8.0:
			out.append(facts[dog])
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Rules.flat_dist(at, a.pos) < Rules.flat_dist(at, b.pos))
	return out


# ---------------------------------------------------------------- hits

## A fall came down on a dog (the cat's signal), in the street or in a fight.
func landed(dog: Node3D, top: float, street: bool, timed_press: bool) -> void:
	if busy or (fight == null and hand != game.cat):
		return
	_sync()
	var d := know(dog)
	var up: float = THROWN.get(d.kind, M.THROWN) + (THROWN_TIMED if timed_press else 0.0)
	if fight != null:
		if not Rules._has(fight.active(), d) or not fight.spend(me, "jump"):      # he bounces off it, and it counts for nothing
			hud.chips.refuse("pounce")
			hand.throw(M.JUMP_H, dog)
			return
		var hit := fight.strike(me, d, "pounce", Rules.move_amount(me, "pounce", {"ground": dog.home_y, "top": top, "street": street}), {"timed": timed_press, "street": street})
		show_hit(dog, hit, "pounce")
		hand.throw(up if hit.again else minf(up, M.THROWN), dog)
		if hit.again:
			me.start = Vector3(dog.position.x, dog.home_y, dog.position.z)      # his go begins anew from here, and not from the air
		after()
		return
	var amount := Rules.move_amount(tux.merged({"leap": 0}, true), "pounce", {"ground": dog.home_y, "top": top, "street": street})      # the street's cloth has thrown him by his Leap already
	var opts := {"timed": timed_press, "street": street}
	var start := Rules.start_of(d, _near(dog.position, M.JOIN_R), "pounce")
	opts["ambush"] = start == "ambush"
	if Rules.preview(d, "pounce", amount, opts).result == "flat" or (game.opening and game.hunted):
		show_hit(dog, Rules.apply(d, "pounce", amount, opts), "pounce")      # the stomp: nothing stops, and the hunt of the opening does not either
		hand.throw(up, dog)
		return
	_open(dog, start)
	var on := fight
	busy = true
	still(hand, true)
	fight.spend(me, "jump")                            # the fall was his Pounce of this turn. He may still run, and has his paw
	var out := fight.strike(me, d, "pounce", amount, opts)
	show_hit(dog, out, "pounce")
	await wait(0.4)
	if fight == on:
		after()


## Rule 12: the move's button was pressed again, before the hit.
func _again_pressed() -> void:
	_presses += 1
	_press_at = _clock


## A move is on its way: a ring closes on the dog, and the same button as it shuts is worth 1 more.
func wind(move: String, dog: Node3D, seconds: float) -> void:
	_swing = move
	_presses = 0
	_pounce.set_shown(false)
	if dog != null:
		hud.ring.close_on(game.cam, dog, seconds, TIMED_PRESS)


## A cat that is not in the player's hands stands where it is: no running, no falling.
func still(body: CharacterBody3D, on: bool) -> void:
	body.halt()
	body.set_physics_process(not on)
	body.control = not on


func timed() -> bool:
	_swing = ""
	return _presses == 1 and _clock - _press_at <= TIMED_PRESS


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout      # false: a pause stops the fight too


## The body stands where it will be at once, and its look comes there from where it was, over `lift` tiles in the middle. So the rules, the tiles
## and the camera never wait for a picture, and a fight that closes in between leaves nobody in the air.
func fly(body: Node3D, to: Vector3, seconds := 0.12, lift := 0.0) -> void:
	if _flights.has(body):
		_flights[body].kill()
	var off: Vector3 = body.position + body.look.position - to
	body.position = to
	body.look.position = off
	var is_cat: bool = body == game.cat or mates.has(body)
	if is_cat and Vector2(off.x, off.z).length() > 0.05:
		body.look.feel.face_toward(-off)
	var t := body.create_tween()
	_flights[body] = t
	t.tween_method(func(u: float) -> void:
		body.look.position = off * (1.0 - u) + Vector3.UP * lift * 4.0 * u * (1.0 - u)
		if is_cat:
			body.look.feel.feed(-off / seconds, lift <= 0.0), 0.0, 1.0, seconds)
	t.tween_callback(func() -> void: _flights.erase(body))


## Claw, Bat or Yowl in the street. Next to a dog it opens a fight with that move; in a fight the buttons are the board's.
func paw(move: String) -> void:
	if fight != null:
		board.press(move)
		return
	if busy or not hand.control or (_flying > 0 and move == "bat"):
		return
	_sync()
	var cat := hand
	if hand.carry and (move == "bat" or _near(hand.position, Rules.PAW if move == "claw" else Rules.YOWL_FAR[me.kind]).is_empty()):
		return                                   # his mouth is full, and there is no dog to drop it for
	if move == "bat":
		var thing: Node3D = game.things.near(cat.position, Board.PUSH[me.kind] + push_more)
		if thing != null:
			cat.look.feel.act("bat")
			Sound.play("bat", cat.position)
			_flying += 1
			game.things.bat(thing, Rules._flat_dir(cat.position, thing.position), game.cat.dogs, me.kind == "tom")
		return
	var near := _near(cat.position, Rules.PAW if move == "claw" else Rules.YOWL_FAR[me.kind])
	if move == "claw":
		near = near.filter(func(d: Dictionary) -> bool: return Rules.claw_reaches(me, d))
	if near.is_empty() or (game.opening and game.hunted):
		cat.look.feel.act(move)
		if move == "yowl":                       # a meow in the street: dogs come to it
			Sound.play("yowl", cat.position)
			game.pack.noise(cat.position, M.HEAR_YOWL)
		return
	_open(near[0].body, "faceoff")               # rule 3: neither makes an ambush
	board.first(move, near[0])


## Rule 20, on the bait button: Tux lays a small fish where he stands, for the nearest dog that sees it.
func bait() -> void:
	if fight == null or busy or not hand.is_on_floor():
		return
	var why := _no_bait()
	if why != "":
		hud.banner.set_banner(why, "", "", 0.8)
		return
	var at: Vector3 = game.cat.position
	game.today.drop_bait()
	game.pack.baits.erase(at)                     # the dogs outside the fight are not called to it
	var d := fight.bait(me, at, _geo())
	_fish.append({"at": at, "dog": d})
	_pose(d)
	_turn_ring()                                  # it bites nobody now: its tiles are safe


## Tux eats a small fish on his turn: it is his paw move, and a heart. False when he can't.
func eats() -> bool:
	if busy or me != tux or not fight.spend(tux, "paw"):
		hud.banner.set_banner("Tux has the fish" if me != tux else "The paw is used", "", "", 0.8)
		return false
	hand.look.feel.act("bite")
	board.lay()
	return true


## Why no small fish can be laid now, or "".
func _no_bait() -> String:
	if me.kind != "tux":                          # [ASSUMPTION] only Tux carries small fish
		return "Tux has the fish"
	if game.today.small_fish == 0:
		return "No small fish"
	if me.baited:
		return "One fish a turn"
	return "No hungry dog sees it" if fight.bait_dog(me, hand.position, _geo()).is_empty() else ""


## A batted thing struck a dog (the things' signal). It never makes an ambush (rule 3).
func struck(_thing: Node3D, dog: Node3D, amount: int, _fell: bool) -> void:
	_flying = maxi(0, _flying - 1)
	if not facts.has(dog) or facts[dog].state == "flat":
		return
	if fight != null:
		_struck.append([facts[dog], amount])           # bat() waits for it
		return
	_sync()
	var d := know(dog)
	if Rules.preview(d, "bat", amount).result == "flat" or (game.opening and game.hunted):
		show_hit(dog, Rules.apply(d, "bat", amount), "bat")
		return
	_open(dog, "faceoff")
	fight.spend(me, "paw")
	var out := fight.strike(me, d, "bat", amount)
	show_hit(dog, out, "bat")
	after()


## A thing batted on the board: it flies, and what it strikes is hit. A press as it strikes is the timed one.
func bat(thing: Node3D, way: Vector3, on: Rules.Fight) -> void:
	_struck.clear()
	_flying += 1
	var by := _clock + 2.0
	game.things.bat(thing, way, game.cat.dogs, me.kind == "tom")
	while _struck.is_empty() and _flying > 0 and _clock < by:
		await get_tree().process_frame
	await wait(0.1)                                    # the big tomcat's thing goes on through the next dog
	if fight != on:
		return
	var in_time := timed()
	for one: Array in _struck:
		if one[0].state != "flat" and Rules._has(fight.dogs, one[0]):
			show_hit(one[0].body, fight.strike(me, one[0], "bat", one[1] + int(me.push), {"timed": in_time}), "bat")
	_struck.clear()


## A batted thing came to rest and hit nobody: a crash the dogs come to.
func crashed(where: Vector3) -> void:
	_flying = maxi(0, _flying - 1)
	Sound.play("thing_lands_crate", where)
	game.pack.noise(where, M.HEAR_CRASH)


## A dog bit Tux in the street (the pack's signal). It starts a fight as Caught. [ASSUMPTION] It never takes his last heart: the owner's run ended on
## a bite on the way home that nobody could have answered, so a month is lost only in a fight.
func bitten(dog: Node3D) -> void:
	if fight != null and not (facts.has(dog) and Rules._has(fight.dogs, facts[dog])):   # a dog outside the fight bit: it goes home and does not stay frozen
		dog.frozen = false
		dog.go_home()
		return
	if fight != null or tux.is_empty() or tux.hearts <= 0:
		return
	if tux.hearts > 1:
		tux.hearts -= 1
		_hurt()
	else:
		game.feel.hurt(game.cat.position)
		Sound.play("bite", game.cat.position)
	killer = dog.kind
	_sync()
	_open(dog, "caught")


func _hurt(c := tux) -> void:
	var body: CharacterBody3D = c.body
	_stats.lost += 1
	game.feel.hurt(body.position)
	body.look.feel.act("hurt")
	game.feel.flash(body.look, 0.15)
	Sound.play("bite", body.position)
	if c.out and body != game.cat:
		body.visible = false                      # shortcut: a cat at no hearts is gone at once, give it a walk off when the day has an evening
	hearts_changed.emit()
	_party()


## What a hit looks like, and what it leaves the dog as.
func show_hit(dog: Node3D, out: Dictionary, move: String) -> void:
	var d: Dictionary = facts[dog]
	var h := Ui.HitNumber.new()
	game.labels.add_child(h)
	h.set_hit(out.dealt)
	h.pin(game.cam, dog, Vector3(0, 2.4, 0))
	game.feel.pop(h)
	game.feel.hit(dog.position, out.dealt, out.result, _stats.run)
	game.feel.flash(dog.look)
	Sound.play("land_dog" if move == "pounce" else move, dog.position, out.dealt)
	_stats.biggest = maxi(_stats.biggest, out.dealt)
	_stats.run = _stats.run + 1 if out.again else 0
	_stats.chain = maxi(_stats.chain, _stats.run)
	if d.kind == "leader" and move != "yowl":
		game.pack.wake()
	if out.dealt > 0 or out.get("guarded", false) or out.get("pieces", 0) > 0:
		learned.get_or_add(d.kind, {})[move] = "weak" if out.weak else ("shrug" if out.shrugged else "none")
	_pose(d)
	if out.result in ["flat", "back"]:
		Sound.play("dog_flat" if out.result == "flat" else "dog_on_back", dog.position)
	if out.get("angry", false):                        # half its number is gone: it is on its feet again, with a whole guard and other moves
		hud.banner.set_banner("It is angry", "a whole guard, and new moves", "", 1.3)
		dog.look.feel.act("yowl")
		dog.look.feel.bump(0.4)
		Sound.play("dog_notices", dog.position)
		Fx.hit(game, dog.position, true)
	elif fight != null and out.again:
		if d.kind == "leader" and out.result == "back":
			hud.banner.set_banner("Guard broken", "", "", 0.9)
		hud.banner.set_banner("Again", "", "", 0.6)
		Sound.play("again", null, mini(_stats.run - 1, 2))
		Music.again(_stats.run)
		game.feel.again(_stats.run)


## Makes a dog's body and tag show what the rules say of it.
func _pose(d: Dictionary) -> void:
	var dog: Node3D = d.body
	if _marks.has(dog):
		_marks[dog].visible = d.state == "up" and d.plan.get("shape", "") != "none"         # a dog that is down does not do its shown move, and one that eats bites nobody
	if d.state == "flat":
		if dog.down != "flat":
			dog_flat.emit(dog)
			tags[dog].remove_from_group("pinned_labels")      # the card that closes a won fight shows every label of the group again: a beaten dog wore its last words, "4, GETS UP"
		dog.set_down("flat")
		if fight != null and d.kind != "leader":
			_off_the_board(dog)
		dog.collision_layer = 0
		game.cat.dogs.erase(dog)
		tags[dog].set_shown(false)
		return
	if dog.down != ("back" if d.state == "back" else ""):
		dog.set_down("back" if d.state == "back" else "")
	var plan: Dictionary = d.plan if fight != null and d.state == "up" else {}
	if plan.get("word", "") == "howl":                # two pieces broken before its move and it cannot
		plan = {"word": "howl: break %d" % (fight.howl_needs() - d.broke) if d.broke < fight.howl_needs() else "chokes"}
	if fight != null and d.kind == "leader" and d.state == "back" and not fight.stays_down(d):
		plan = {"word": "gets up: " + d.plan.get("word", "")}
	tags[dog].set_dog(d.n, plan.get("word", ("stays down" if fight.stays_down(d) else "gets up") if fight != null and d.state == "back" else ""), _line_words(d) if fight != null else "")


## A beaten dog does not lie on the board: it is knocked out of the picture, and lies where its round began.
func _off_the_board(dog: Node3D) -> void:
	await wait(0.45)
	if not is_instance_valid(dog) or fight == null:
		return
	var out := Vector3(1 if dog.position.x >= me.body.position.x else -1, 0, -0.35)
	var t := dog.create_tween()
	t.tween_method(func(u: float) -> void: dog.look.position = out * 18.0 * u + Vector3.UP * (9.0 * u - 4.0 * u * u), 0.0, 1.0, 0.6)
	await t.finished
	dog.position = dog.get_meta("post") if dog.has_meta("post") else dog._loop[0]
	dog.home_y = dog.position.y
	dog.look.position = Vector3.ZERO


## What stands beside the aimed dog's number: its weak point or shrug, and a leader's trait (dogs note, rule 12).
func _line_words(d: Dictionary) -> String:
	var words := _marks_words(d)
	if d["trait"] == "":
		return words
	return "%s, %s" % ([d["trait"], words] if words.ends_with("?") else [words, d["trait"]])      # the tag draws its star or its bar by how the line begins and ends


func _marks_words(d: Dictionary) -> String:
	if d.open:
		return "weak to all: OPEN"
	if d.eating and (d.kind != "leader" or d["trait"] == "hungry"):
		return "weak to all: it eats"
	var known: Dictionary = learned.get(d.kind, {})
	var weak: Variant = known.find_key("weak")
	var shrug: Variant = known.find_key("shrug")
	var none := known.keys().filter(func(move: String) -> bool: return known[move] == "none").map(func(move: String) -> String: return move.to_upper())
	var words: Array = [] if shrug == null else ["shrugs " + shrug.capitalize()]
	if weak != null:                              # the tag draws its star or its bar by how the line begins and ends
		words.push_front("weak to " + weak.to_upper())
	else:
		if not none.is_empty():
			words.push_front("not " + ", ".join(none))
		words.append("weak to ?")
	return ", ".join(words)


## Rule 13: the dog as the player knows it. A weak point or a shrug he has not found is left out.
func _seen(d: Dictionary, move: String) -> Dictionary:
	if learned.get(d.kind, {}).has(move):
		return d
	return d.merged({"weak": "" if d.weak == move else d.weak, "shrug": "" if d.shrug == move else d.shrug}, true)


## What a chip says a move would do: a "?" stands first, where a long line is not cut, until that move has hit that kind of dog once.
func would(d: Dictionary, move: String, out: Dictionary) -> String:
	return ("? · " if (out.dealt > 0 or out.guarded or out.pieces > 0) and not learned.get(d.kind, {}).has(move) else "") + out.words


func forecast(d: Dictionary, move: String, amount: int, opts: Dictionary, who: Dictionary) -> Dictionary:
	return Rules.preview(_seen(d, move), move, amount, opts.merged({"behind": fight != null and fight.from_behind(who, d, move)}))


## Which of two hits does more: flat, on its back, pieces of a guard, damage.
func worth(out: Dictionary) -> int:
	return int(out.result == "flat") * 100 + int(out.result == "back") * 50 + int(out.pieces) * 3 + int(out.dealt)


## A Claw pushes a dog. A fall of 2 tiles or more puts it on its back, the sea flattens it, a leader stops at the edge.
func push(d: Dictionary, dir: Vector3) -> void:
	var dog: CharacterBody3D = d.body
	var from := dog.position
	if me.kind == "tom":
		dog.collision_mask = 1 | 4                    # his shoulder sends it into other dogs too; dogs walk through each other
	var met := dog.move_and_collide(dir * CLAW_PUSH[me.kind])
	dog.collision_mask = 1
	var y: float = Collide.height_at(game.town, dog.position.x, dog.position.z, from.y + 0.5)
	var sea := is_nan(y) and _sea(dog.position)
	if (is_nan(y) and not sea) or ((sea or from.y - y >= 2.0) and d.kind == "leader"):      # into a wall's own tile: that is no floor and no water
		dog.position = from
		return
	if sea:
		Fx.splash(game, dog.position)
		fight.knock(me, d, true)
		dog.visible = false
	else:
		dog.position.y = y
		if from.y - y >= 2.0:
			fight.knock(me, d)
	if met != null and me.kind == "tom" and d.state == "up":        # his shoulder: into a wall or another dog, and both go over
		fight.knock(me, d)
		if facts.has(met.get_collider()) and fight.dogs.has(facts[met.get_collider()]):
			fight.knock(me, facts[met.get_collider()])
	if not sea:
		_seat(d)
		var to := dog.position
		dog.position = from
		fly(dog, to, 0.14)
	dog.home_y = dog.position.y
	d.pos = dog.position


## A dog stands in the middle of a free tile, the nearest one on its own floor.
func _seat(d: Dictionary) -> void:
	var dog: Node3D = d.body
	var best := Vector3.INF
	for x in range(-2, 3):
		for z in range(-2, 3):
			var t := Grid.tile(dog.position) + Vector2i(x, z)
			var y: float = Collide.height_at(game.town, t.x + 0.5, t.y + 0.5, dog.position.y + 0.5)
			var p := Grid.middle(t, y)
			if not is_nan(y) and absf(y - dog.position.y) < 0.6 and p.distance_to(dog.position) < best.distance_to(dog.position) and not board.taken(p, d):
				best = p
	if best != Vector3.INF:
		dog.position = best
		dog.home_y = best.y
	d.pos = dog.position


# ---------------------------------------------------------------- the fight

func _open(dog: Node3D, start: String) -> void:
	_tag_down = false
	_sync()
	size_up()
	var boss: Dictionary = facts[dog]
	var dogs := _near(dog.position, M.JOIN_R)
	if not dogs.has(boss):
		dogs.push_front(boss)
	var side: Array = [tux]
	for body: CharacterBody3D in game.beside:         # cats note, rule 3: the cats beside him are drawn in
		if not mates.has(body):
			mates[body] = Rules.new_cat(body.kind, {"body": body})
		if not mates[body].out:
			mates[body].pos = body.position
			side.append(mates[body])
			body.look.set_kept(true)
	var leaders := dogs.filter(func(d: Dictionary) -> bool: return d.kind == "leader")
	if not leaders.is_empty():
		leaders[0].met = true                         # a fight he left and came back to goes on with what he had broken
		dogs = _pick(leaders[0], dogs, boss)
		_to_open_ground(leaders[0], dogs, side)
		dogs.append_array(_called(dogs, side, int(leaders[0].get("dogs", 0)) + 1 - dogs.size()))
		_clear_board(dogs, leaders[0].pos)
	fight = Rules.Fight.new(side, dogs, start)
	_moving.clear()
	for c: Dictionary in side:                        # from here only the cat in hand runs, and the others stand
		still(c.body, true)
		c.body.sneak = false
		c.body.dogs = game.cat.dogs
		if not c.body.landed_on.is_connected(landed):
			c.body.landed_on.connect(landed)
	for d: Dictionary in dogs:
		if not d.body.has_meta("post"):               # the ones it called stand on their tiles already
			var was: Vector3 = d.body.position
			_seat(d)
			var to: Vector3 = d.body.position
			d.body.position = was
			fly(d.body, to, 0.15)
	_mouthful = game.today.has_big
	if _mouthful:                                     # a hunted cat hits with the big fish in his mouth: it drops by itself
		var y: float = Collide.height_at(game.town, game.cat.position.x, game.cat.position.z, game.cat.position.y + 0.5)
		game.today.lay_down(Vector3(game.cat.position.x, y, game.cat.position.z) if not is_nan(y) else dog.position)
	_gather(side, boss)
	opened.emit()
	fight.round = _kept_round
	_stats = {"turns": 0, "biggest": 0, "chain": 0, "run": 0, "lost": 0}
	_freeze_to(1.0, 0.2)
	game.cat.look.set_kept(true)
	game.street.set_fight(true)
	hud.visible = true
	hud.card.visible = false
	hud.banner.set_banner(STARTS[start])
	hud.cut_in("tux")
	Music.set_state("fight")
	game.feel.again(0)                            # the street freezes with the same blink as an Again
	_cats_side()


func _cats_side() -> void:
	_sync()
	var shown: Array = fight.begin_cats_side(_geo())
	_stats.turns += 1
	_clear_marks()
	_hold()
	for p: Dictionary in shown:
		if p.shape == "line":
			var mark := Marks.charge(game, 2.5)               # only which way: the tiles say how far
			mark.rotation.y = atan2(-p.dir.z, p.dir.x)        # a mark points along +x
			mark.position = p.from + Vector3.UP * 0.06
			_marks[p.dog.body] = mark
	if fight.loud and fight.round == fight.loud_round:
		hud.banner.set_banner("Loud")
	busy = false
	_take(tux)


## Every dog in the fight is the fight's: it stands still and keeps its colour. One that walked off is the street's again.
func _hold() -> void:
	for d: Dictionary in fight.active():
		_inside(d.body)
		d.body.frozen = true
		d.body.look.set_kept(true)
		if d.body.look.scale.x > PIECE:
			create_tween().tween_property(d.body.look, "scale", Vector3.ONE * PIECE, 0.25)
	for d: Dictionary in fight.dogs:                  # what was learned shows on every dog of that kind
		if not d.gone:
			_pose(d)


## Gives the player this cat of the fight. The one before it stands.
func _take(c: Dictionary) -> void:
	if hand != c.body:
		still(hand, true)
	hand = c.body
	me = c
	hand.drive = {}
	still(hand, false)
	_chips.clear()
	hud.order.pop()                                    # the strip says whose turn it is: a banner every turn hid the board
	_turn_ring()


## How near the fight is to getting loud, in the plate's three steps: a leader's starts to count at its fourth round.
func _loud_step() -> int:
	return maxi(0, fight.round - fight.loud_round + Rules.LOUD_ROUND)


## Another cat of the fight that still has its turn, or {}.
func _next() -> Dictionary:
	for c: Dictionary in fight.standing_cats():
		if not is_same(c, me) and not c.done:
			return c
	return {}


## The ground of the cat in hand: teal where it may go, coral where a dog bites on its side.
func _turn_ring() -> void:
	_bites.clear()
	var coral := {}
	for d: Dictionary in fight.active():
		if d.plan.get("shape", "none") == "none" or (d.state != "up" and d.kind != "leader") or fight.stays_down(d):
			continue
		_bites[d.body] = _teeth_of(d)
		coral.merge(_bites[d.body])
	_coral = Marks.tiles(game, coral, false, _coral)
	_coral.visible = true
	board.lay()
	var safe: Dictionary = hand.field.duplicate()
	for t: Vector2i in coral:
		if safe.has(t) and absf(float(safe[t]) - float(coral[t])) < Grid.SAME:
			safe.erase(t)
	_safe = Marks.tiles(game, safe, true, _safe)
	_safe.visible = true
	var go := [hand, me.start, fight.round]
	if go == _framed:
		return
	_framed = go
	_wide = AABB(me.start, Vector3.ZERO)
	for a: Dictionary in fight.standing_cats() + fight.active():
		_wide = _wide.expand(a.body.position)
	for t: Vector2i in safe.merged(coral):
		var p := Grid.middle(t, safe.get(t, coral.get(t, 0.0)))
		if absf(p.y - me.start.y) < 3.0:                # a stair or a roof he could climb to does not push the camera away
			_wide = _wide.expand(p)


## The tiles this dog bites on its side, for the move it shows. An angry leader's own place is one of them.
func _teeth_of(d: Dictionary) -> Dictionary:
	var out := {}
	if d.plan.shape == "patch":
		if not fight.falls_short(d):
			out = Grid.patch(game.town, d.plan.to, int(fight.round_of(d)))
	else:
		var ram: bool = d.plan.word == "ram"
		var stop: Dictionary = _geo().line.call(d.pos, d.pos + d.plan.dir * M.CHARGE_LEN)
		var far: float = minf(M.CHARGE_LEN, stop.get("at", INF))
		for other: Dictionary in fight.active():
			var on: float = fight._along(d.pos, d.plan.dir, other.pos, d.plan.wide)
			if not is_same(other, d) and on > 0.0:
				far = minf(far, on)
		out = Grid.line(game.town, d.pos, d.plan.dir, far + (1.0 if stop.get("what", "") == "wall" and far < M.CHARGE_LEN else 0.0),
			Rules.RAM_UP if ram else float(M.DOG[d.kind].bite_up), Grid.LANE * (1.75 if d.plan.wide > 1.5 else 1.0))
	if d.angry:
		out.merge(Grid.patch(game.town, d.pos))
	return out


## Would ending the turn where the cat in hand stands cost a heart?
func _bitten_here(at: Vector3) -> bool:
	return _bites.values().any(func(tiles: Dictionary) -> bool: return Grid.on(tiles, at))


## A leader does not fight alone: with too few dogs at its side it calls the day's weakest to it, and they leap in over the walls.
func _called(dogs: Array, side: Array, count: int) -> Array:
	var leaders := dogs.filter(func(d: Dictionary) -> bool: return d.kind == "leader")
	if leaders.is_empty():
		return []
	var boss: Dictionary = leaders[0]
	var lanes := Grid.ring(game.pack.ground, game.town, boss.pos, 5.0, 0.0)
	var rest: Array = facts.values().filter(func(d: Dictionary) -> bool:
		return d.state == "up" and d.kind != "leader" and not d.body.follows and Rules.flat_dist(d.pos, boss.pos) < CALL_FAR and not dogs.any(func(o: Dictionary) -> bool: return is_same(o, d)))
	rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.n < b.n or (a.n == b.n and Rules.flat_dist(a.pos, boss.pos) < Rules.flat_dist(b.pos, boss.pos)))
	var out: Array = []
	for d: Dictionary in rest.slice(0, maxi(0, count)):
		var spots: Array = lanes.keys().map(func(t: Vector2i) -> Vector3: return Grid.middle(t, lanes[t])).filter(func(at: Vector3) -> bool:
			return side.all(func(c: Dictionary) -> bool: return Rules.flat_dist(c.pos, at) >= 3.0) and (dogs + out).all(func(o: Dictionary) -> bool: return Rules.flat_dist(o.pos, at) >= 2.0))
		if spots.is_empty():
			break
		spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return Rules.flat_dist(a, d.pos) < Rules.flat_dist(b, d.pos))
		var body: Node3D = d.body
		_inside(body)
		body.set_meta("post", body.position)
		body.frozen = true
		body.position = spots[0]
		body.home_y = spots[0].y
		d.pos = spots[0]
		d.n = maxi(d.n, int(boss.get("side", 0)))      # it does not fall to one Claw of the Tux who came (budget.gd)
		d.full = d.n
		out.append(d)
		_leap_in(body, Rules._flat_dir(boss.pos, d.pos))
	if not out.is_empty():
		Sound.play("dog_notices", boss.pos)
	return out


## The body stands where it will be, and its animal comes down to it from outside the picture.
func _leap_in(body: Node3D, from: Vector3) -> void:
	body.look.position = from * 6.0 + Vector3.UP * 5.0
	var leap := create_tween().set_parallel()
	leap.tween_property(body.look, "position:x", 0.0, 0.45)
	leap.tween_property(body.look, "position:z", 0.0, 0.45)
	leap.tween_property(body.look, "position:y", 0.0, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


## The fight is made for so many dogs beside the leader (budget.gd), however many happen to stand there: the weakest of them, and the one he hit.
func _pick(leader: Dictionary, dogs: Array, hit: Dictionary) -> Array:
	var others := dogs.filter(func(d: Dictionary) -> bool: return not is_same(d, leader))
	var mate: Node3D = game.pack._beside if leader["trait"] == "never alone" else null      # that one is there whatever the maths says
	var rank := func(d: Dictionary) -> int: return 0 if is_same(d, hit) else (1 if d.body == mate else 1 + int(d.n))
	others.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank.call(a) < rank.call(b))
	return [leader] + others.slice(0, maxi(int(leader.get("dogs", others.size())), int(mate != null)))


## No dog of the street stands about on the board: it leaves the picture until the fight is over.
func _clear_board(dogs: Array, at: Vector3) -> void:
	for d: Dictionary in _near(at, Board.REACH + 3.0):
		var body: Node3D = d.body
		if Rules._has(dogs, d) or body in _outside:
			continue
		body.frozen = true
		tags[body].set_shown(false)
		_outside.append(body)
		var away := Rules._flat_dir(at, d.pos)
		var t := body.create_tween()
		t.tween_method(func(u: float) -> void: body.look.position = away * 16.0 * u + Vector3.UP * 6.0 * u, 0.0, 1.0, 0.4)
		t.tween_callback(func() -> void: body.visible = not body in _outside)


## And back in: a howl or a loud fight calls it, or the fight is over.
func _inside(body: Node3D) -> void:
	if body in _outside:
		_outside.erase(body)
		body.visible = true
		body.look.position = Vector3.ZERO
		tags[body].set_shown(true)


## A turn-based fight needs a board: the ground round some leaders' posts is narrow, so the hit sends the leader to the widest place near it, with a perch
## to drop from if there is one, and everyone goes the same way. A leader under cover stays under it: to draw it out is what beats it.
func _to_open_ground(boss: Dictionary, dogs: Array, side: Array) -> void:
	if boss["trait"] == "under cover":
		return
	var at: Vector3 = boss.pos
	var ground := Grid.ring(game.pack.ground, game.town, at, OPEN_FAR, 0.0)
	var graph: AStar3D = game.cats.steps("tux")
	var perches: Array = []
	for a: int in graph.get_point_ids():
		var p := graph.get_point_position(a)
		if p.y > at.y + 1.5 and p.y < at.y + 5.0 and Rules.flat_dist(p, at) < OPEN_FAR + Board.FAR:
			perches.append(p)
	var best := at
	var most := _room(ground, perches, at) * 1.15         # not for a few tiles
	for t: Vector2i in ground:
		var p := Grid.middle(t, ground[t])
		if absf(p.y - at.y) < 0.3 and _room(ground, perches, p) > most:
			most = _room(ground, perches, p)
			best = p
	if best == at:
		return
	var by := best - at
	for a: Dictionary in dogs + side:
		var was: Vector3 = a.body.position
		var to := was + by
		var tile := Grid.tile(to)
		var y: float = ground.get(tile, NAN)
		if a.kind in Rules.HEARTS:
			a.pos = to if not is_nan(y) or was.y > at.y + 0.9 else best + Vector3(2, 0, 0)      # _gather finds the free tile near it
		else:
			a.body.set_meta("home", was)
			a.pos = Grid.middle(tile, y) if not is_nan(y) else best
			a.body.position = a.pos
			a.body.home_y = a.pos.y
			a.body.position = was
			fly(a.body, a.pos, 0.45, 2.5)


## How good a place is for a fight: the free tiles of 13 by 7 round it, and a few perches near enough to pounce from.
func _room(ground: Dictionary, perches: Array, at: Vector3) -> float:
	var free := 0
	var t := Grid.tile(at)
	for x in range(-6, 7):
		for z in range(-3, 4):
			free += int(ground.has(t + Vector2i(x, z)))
	return free + 2.0 * mini(6, perches.reduce(func(n: int, p: Vector3) -> int: return n + int(Rules.flat_dist(p, at) <= Board.FAR - 1.0), 0))


## Every cat is on a tile of its own from the first turn, each in reach of the dog he hit (the owner: "they must stay relatively close,
## so that when the fight starts they are all positioned in the area of a hit").
func _gather(side: Array, d: Dictionary) -> void:
	var lanes := Grid.ring(game.pack.ground, game.town, d.pos, GATHER, 0.0)
	for c: Dictionary in side:
		var to: Vector3 = c.pos
		if not is_same(c, tux) and (Rules.flat_dist(c.pos, d.pos) > GATHER or absf(c.pos.y - d.pos.y) > 4.0):
			var spots: Array = lanes.keys().map(func(t: Vector2i) -> Vector3: return Grid.middle(t, lanes[t])).filter(func(at: Vector3) -> bool:
				return Rules.flat_dist(d.pos, at) >= 1.5 and not board.taken(at, c))
			spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return Rules.flat_dist(a, c.pos) < Rules.flat_dist(b, c.pos))
			if not spots.is_empty():
				c.body.position = c.body.position.lerp(spots[0], 0.5) if Rules.flat_dist(c.pos, spots[0]) > 14.0 else c.body.position      # from far off only the last of its way is seen
				to = spots[0]
		to = board.free_near(to, c)
		fly(c.body, to, 0.35, 1.6)
		c.pos = to
		c.start = to


## After every move of a cat: the ground follows an Again, and the fight may be over.
func after() -> void:
	if fight == null:
		return
	_sync()
	if fight.over() != "":
		busy = true
		still(hand, true)
		var on := fight
		await wait(0.5)                                # the last hit is seen before the street comes back
		if fight == on:
			_close(fight.over())
		return
	_hold()
	busy = false
	if not hand.is_physics_processing():               # his paw move is done. A cat that a dog threw up is in the air, and in the player's hands
		still(hand, false)
	_turn_ring()
	if fight.pile_offered():
		var under: Dictionary = fight.pile_dogs()[0]
		hud.banner.set_banner("Pile-on", "%d on the leader, and the turn ends" % fight.pile_sum(under) if under.kind == "leader" else "", "pile")


## The street turns blue for the fight and gets its colours back after it.
func _freeze_to(amount: float, seconds: float) -> void:
	if _blue != null:
		_blue.kill()
	if seconds <= 0.0:
		Look.set_freeze(amount)
		return
	_blue = create_tween()
	_blue.tween_method(Look.set_freeze, 1.0 - amount, amount, seconds)


## Where the camera looks in a fight: the ground of this go and every animal on it. It stands still while a cat acts, and goes in only for a pile-on
## and for his last heart.
func frame() -> Dictionary:
	if fight == null:
		return {}
	var close: Array = _focus.filter(func(b: Variant) -> bool: return is_instance_valid(b))
	var box := _wide if close.is_empty() else AABB(close[0].position, Vector3.ZERO)
	for b: Node3D in close:
		box = box.expand(b.position)
	# the plates of the fight lie over the top and the bottom of the screen: the board has the middle of it
	var wide := maxf(box.size.x, box.size.z * 2.4 + box.size.y * 1.6) + (4.0 if close.is_empty() else 6.0)
	return {"at": box.get_center(), "zoom": clampf(wide / M.SCREEN_W, FIGHT_NEAR, 1.2), "tilt": TILT}      # Look.aim's zoom is the camera's distance


func _process(dt: float) -> void:
	_clock += dt
	if fight == null:
		if not tux.is_empty():
			size_up()
		_aim_label()
		for move: String in ["claw", "bat", "yowl"]:
			if Input.is_action_just_pressed(move):
				paw(move)
		return
	for c: Dictionary in fight.cats:
		if not is_instance_valid(c.body):
			continue
		if c.body.position.y < WET:                    # [ASSUMPTION] in a fight the sea takes nobody: he climbs out where his go began
			Fx.splash(game, c.body.position)
			c.body.put(c.start)
		if not c.body.is_physics_processing() and not _flights.has(c.body):
			c.body.look.feel.feed(Vector3.ZERO, true)      # the look is told that it stands, or it would think it falls
	if _waits and _leap_at < 0.0 and Input.is_action_just_pressed("jump"):
		_leap_at = _clock
	if _swing != "" and Input.is_action_just_pressed(BUTTON[_swing]):
		_again_pressed()
		return                                         # the same press is no new move
	var ours := fight.side == "cats"
	hud.chips.visible = ours                           # the dogs' side offers the cat nothing
	if not ours:
		hud.set_board({})
	if busy:
		if _stand != null:
			_stand.visible = false
		return
	hud.ring.visible = hud.ring.visible and not hand.is_on_floor()
	_aim_label()
	_under_him()
	for move: String in BUTTON:
		if Input.is_action_just_pressed(BUTTON[move]):
			board.press(move)
			if busy:
				return
	if Input.is_action_just_pressed("bait"):
		_bait_button()
	if Input.is_action_just_pressed("tag"):
		_tag_down = true
	var tagged: bool = _tag_down and Input.is_action_just_released("tag")
	if not Input.is_action_pressed("tag"):
		_tag_down = false
	if Input.is_action_just_pressed("pile") or (Input.is_action_pressed("tag") and Input.is_action_pressed("end_turn")):
		_pile()
	elif fight.pile_offered():                         # the pile-on's two buttons rarely land in one frame: while it is offered, one button alone acts when it is let go
		if Input.is_action_just_released("end_turn") and not Input.is_action_pressed("tag"):
			_end_turn()
		elif tagged and not Input.is_action_pressed("end_turn"):
			_tag()
	elif Input.is_action_just_pressed("end_turn"):
		_end_turn()
	elif Input.is_action_just_pressed("tag"):
		_tag()


## The bait button on the board: hurt he eats the fish, else it is laid for a dog.
func _bait_button() -> void:
	if me == tux and tux.paw and not tux.done and game.can_eat():
		game._eat()
		show_board()
	else:
		bait()


## What the four moves would do now, at the dog that is lit, and the words over the chips.
func show_board() -> void:
	if fight == null:
		return
	_show_backs()
	var best := ""
	for move: String in board.can:
		if not board.can[move].is_empty() and worth(board.can[move].out) > (worth(board.can[best].out) if best != "" else 0):
			best = move
	for move: String in board.can:
		var a: Dictionary = board.can[move]
		_chip(move, a.words if not a.is_empty() else board.why(move), not a.is_empty(), move == best)
	_aim_at(board.lit.get("body"))
	_party()
	hud.boss.set_hit(board.can[best].out if best != "" and board.can[best].dog.kind == "leader" else {})
	_offers()


## The prompts over the chips: the end of the turn and what waits for him there, another cat, a small fish.
func _offers() -> void:
	var other := _next()
	var guards := int(me.jump) + int(me.paw)
	hud.set_board({"risk": "" if not _bitten_here(hand.position) else ("a dog bites here" if guards == 0 else "a shield goes"), "tag": NAMES[other.kind] if not other.is_empty() else "",
		"fish": game.today.small_fish, "eat": me == tux and tux.paw and not tux.done and game.can_eat(), "lure": _no_bait() == ""})


## The ring under the cat in hand: teal, or coral with teeth where a dog will bite.
func _under_him() -> void:
	var bitten_here := _bitten_here(hand.position)
	if _stand == null or _stand.get_meta("bitten") != bitten_here:
		_stand = Marks.stand(game, not bitten_here, 0.62, _stand)
		_stand.set_meta("bitten", bitten_here)
		_offers()
	_stand.visible = hand.is_on_floor()
	_stand.position = hand.position + Vector3.UP * 0.07


func _aim_at(body: Node3D) -> void:
	if is_instance_valid(_aimed) and tags.has(_aimed) and _aimed != body:
		tags[_aimed].set_aimed(false)
	_aimed = body
	if body != null:
		tags[body].set_aimed(true)


func _party() -> void:
	hud.party.set_party([] if fight == null else fight.cats.map(func(c: Dictionary) -> Dictionary:
		return {"name": NAMES[c.kind].trim_prefix("The "), "hearts": c.hearts, "whole": c.max_hearts, "now": is_same(c, me) and not busy, "jump": c.jump and not c.done, "paw": c.paw and not c.done}))
	_shields()
	if fight == null:
		return
	var rows: Array = fight.standing_cats().map(func(c: Dictionary) -> Dictionary:
		return {"name": NAMES[c.kind].trim_prefix("The "), "cat": true, "now": is_same(c, me) and fight.side == "cats", "done": c.done})
	for d: Dictionary in fight.dogs:
		if d.state != "flat" and not d.gone:
			rows.append({"name": d.kind, "cat": false, "now": fight.side == "dogs" and is_same(d, _acts), "done": d.state == "back"})
	hud.order.set_order(rows, _loud_step())
	var boss: Array = fight.dogs.filter(func(d: Dictionary) -> bool: return d.kind == "leader")
	hud.boss.visible = not boss.is_empty()
	if not boss.is_empty():
		hud.boss.set_boss(boss[0].n, boss[0].full, boss[0].guard if boss[0].state == "up" else 0, boss[0].guard_full, boss[0].angry)


## The moves a cat has not used stand over it as shields: each takes one bite on the dogs' side.
func _shields() -> void:
	for body: Variant in _kept.keys():
		if fight == null or not is_instance_valid(body) or not fight.standing_cats().any(func(c: Dictionary) -> bool: return c.body == body):
			_kept[body].queue_free()
			_kept.erase(body)
	for c: Dictionary in fight.standing_cats() if fight != null else []:
		if not _kept.has(c.body):
			_kept[c.body] = Ui.KeptTag.new()
			game.labels.add_child(_kept[c.body])
			_kept[c.body].pin(game.cam, c.body, Vector3(0, 1.25, 0))
		_kept[c.body].set_kept(int(c.kept) if fight.side == "dogs" else int(c.jump) + int(c.paw))


## Every dog's body looks where its teeth are, and the soft side behind it is marked on the ground.
func _show_backs() -> void:
	for d: Dictionary in fight.active():
		var dog: Node3D = d.body
		if not _backs.has(dog):
			_backs[dog] = Marks.back(game, 2.6 if d.kind == "leader" else 1.7)
		var mark: Node3D = _backs[dog]
		mark.visible = d.state == "up" and not d.open and d.face != Vector3.ZERO
		if mark.visible:
			dog.look.feel.face_toward(d.face)
			mark.position = dog.position + Vector3.UP * 0.06
			mark.rotation.y = atan2(-d.face.z, d.face.x)


## Tag hands an Again to another cat. [ASSUMPTION] With no Again to hand on, the same button only changes which cat the player moves (rule 4 names no button for it).
func _tag() -> void:
	var other := _next()
	if other.is_empty() or busy or not await _lands():
		return
	if fight.tag(me, other):
		hud.banner.set_banner("Tag", "", "", 0.6)
		Sound.play("tag", hand.position)
	busy = false
	_take(other)


## The cat in hand comes to the ground and stands. False when the fight closed meanwhile.
func _lands() -> bool:
	var on := fight
	busy = true
	hand.control = false
	var by := _clock + LANDS
	while fight == on and hand.is_physics_processing() and not hand.is_on_floor() and _clock < by:
		await get_tree().physics_frame
	if fight != on:
		return false
	if hand.is_physics_processing() and not hand.is_on_floor():
		hand.put(me.start)
	still(hand, true)
	_sync()
	return true


func _chip(move: String, words: String, usable: bool, hot: bool) -> void:
	var now := [words, usable, hot]
	if _chips.get(move) != now:
		_chips[move] = now
		hud.chips.set_chip(move, words, usable, hot)


## In the air over a dog: what this fall will do to it.
func _aim_label() -> void:
	var cat := hand
	var dog: Node3D = cat.aim()
	if dog == null or not facts.has(dog) or cat.is_on_floor() or busy:
		_pounce.set_shown(false)
		return
	var d: Dictionary = facts[dog]
	var street: bool = cat._launch - dog.home_y < M.STOMP_MIN
	_sync()
	var opts := {"street": street, "ambush": fight == null and Rules.start_of(d, _near(dog.position, M.JOIN_R), "pounce") == "ambush"}
	var who: Dictionary = me if fight != null else tux.merged({"leap": 0}, true)
	if fight != null:
		if not fight.can(me, "jump"):
			_pounce.set_shown(false)
			return
		opts.tag = me.tag
		if cat.velocity.y < 0.0 and not hud.ring.visible:      # the ring shuts as he lands
			var left: float = maxf(0.0, cat.position.y - dog.position.y - cat.BACK)
			var g: float = M.G * M.FALL
			hud.ring.close_on(game.cam, dog, maxf(0.05, (cat.velocity.y + sqrt(cat.velocity.y * cat.velocity.y + 2.0 * g * left)) / g), M.BUFFER)
	var out := Rules.preview(_seen(d, "pounce"), "pounce", Rules.move_amount(who, "pounce", {"ground": dog.home_y, "top": cat.top, "street": street}), opts)
	var untried: bool = not learned.get(d.kind, {}).has("pounce")
	_pounce.set_pounce(out.dealt, d.n, {"flat": "flat", "back": "on its back"}.get(out.result, "?" if untried else "not enough"))
	_pounce.pin(game.cam, dog, Vector3(0, 0.4, 0))
	_pounce.set_shown(true)


## Every cat leaps on what lies there at once.
func _pile() -> void:
	if busy or not fight.pile_offered() or not await _lands():
		return
	hud.banner.clear()
	hud.banner.set_banner("Pile-on", "", "", 0.8)
	Sound.play("pile_on")
	hud.cut_in("tux")
	var on := fight
	var under: Array = fight.pile_dogs()
	var home := {}
	_focus = under.map(func(d: Dictionary) -> Node3D: return d.body)
	for c: Dictionary in fight.standing_cats():
		if c.jump or under[0].kind != "leader":
			home[c.body] = c.body.position
			var at: Vector3 = under[home.size() % under.size()].body.position
			fly(c.body, at + Vector3(randf_range(-0.4, 0.4), 0.7 + 0.35 * home.size(), 0.1 * home.size()), 0.4 + 0.08 * home.size(), 2.6)
	await wait(0.4 + 0.08 * home.size())
	if fight != on:
		return
	for body: Node3D in home:                          # what each is worth is the height it stood at
		body.position = home[body]
	for e: Dictionary in fight.pile_on():
		if e.word == "pile-on":
			show_hit(e.dog.body, {"dealt": e.dealt, "result": e.result, "again": false, "weak": false, "shrugged": false, "angry": e.angry}, "pounce")
	for body: Node3D in home:
		body.look.position = Vector3.UP * 1.2
		fly(body, home[body], 0.4, 1.8)
	await wait(0.5)
	if fight != on:
		return
	_focus.clear()
	if fight.over() != "":
		_close(fight.over())
	else:
		_dogs_side([])


func _end_turn() -> void:
	if fight == null or busy or not await _lands():
		return
	_focus.clear()
	fight.end_turn(me)
	var next := me if not me.done else _next()         # a cat that was handed a go still has its own turn
	if not next.is_empty():
		busy = false
		_take(next)
		return
	_dogs_side(fight.end_cats_side(_geo()))


func _dogs_side(events: Array) -> void:
	busy = true
	hud.banner.clear()
	_safe.visible = false
	for m: Node3D in _backs.values():
		m.visible = false
	_party()
	hud.banner.set_banner("The dogs' turn", "", "", 0.5)
	Music.chain_ended()
	var was: int = tux.hearts
	var on := fight
	for f: Dictionary in _fish.duplicate():
		if f.dog.eating:                          # it ate through the cats' side, and now the fish is gone
			_fish.erase(f)
			game.pack.bait(f.at)
			game.pack.eaten(f.at)
			_leave_fish(f.dog)
	var geo := _geo()
	for e: Dictionary in events:
		await _play(e)
		if fight != on:                           # a new morning closed it, and another may have begun
			return
	while true:
		var e := fight.next_dog(geo)
		if e.is_empty():
			break
		if e.chances.is_empty() and e.shaken.is_empty() and not e.word in ["howl", "chokes"]:
			_alone(e)                             # it bites nobody, so nobody waits for it
			await wait(NEXT)
		else:                                      # one bite at a time: what the player does as it springs decides where the next one finds him
			await _all_there()
			if fight == on:
				await _play(e)
		if fight != on:
			return
	await _all_there()
	if fight != on:
		return
	for e: Dictionary in fight.callers(geo):
		await _play(e)
		if fight != on:
			return
	for d: Dictionary in fight.active():           # they moved at the same time: no two on one tile
		_seat(d)
	_coral.visible = false
	_acts = {}
	_focus.clear()
	if tux.hearts < was:
		hearts_changed.emit()
	if fight.over() == "lost":
		await _falls()
		if fight != on:
			return
	if fight.over() != "":
		_close(fight.over())
	else:
		_cats_side()


## A dog that moves while others do.
func _alone(e: Dictionary) -> void:
	_moving.append(e.dog.body)
	await _play(e)
	_moving.erase(e.dog.body)


func _all_there() -> void:
	var on := fight
	while fight == on and not _moving.is_empty():
		await get_tree().process_frame


## The last heart. The street holds on him and on the dog that did it, before the morning: the owner's run ended and nothing said why.
func _falls() -> void:
	_focus = [tux.body] + facts.keys().filter(func(dog: Node3D) -> bool: return is_same(facts[dog], _acts))
	tux.body.look.feel.pose_override = "still"
	Music.set_state("morning")
	hud.banner.set_banner("The %s got Tux" % killer, "", "", 1.5)
	await wait(1.6)


## One dog does its shown move: the rules have already decided it, this shows it.
func _play(e: Dictionary) -> void:
	var d: Dictionary = e.dog
	var dog: Node3D = d.body
	for other: Dictionary in e.get("joined", []):
		_inside(other.body)
		other.body.frozen = true
		other.body.look.set_kept(true)
	if e.word == "kitten" or e.word == "joins":
		return
	_acts = d
	_party()
	tags[dog].set_dog(d.n, e.word, "")
	if e.word == "howl" or e.word == "chokes":
		hud.banner.set_banner("It howls" if e.word == "howl" else "No howl: it is open", "", "", 0.8)
		dog.look.feel.act("yowl")
		if e.word == "howl":
			Sound.play("dog_notices", dog.position)
	var to: Vector3 = e.get("to", dog.position)
	var y: float = Collide.height_at(game.town, to.x, to.z, dog.position.y + 0.5)
	to.y = dog.position.y if is_nan(y) else y
	d.pos = to
	if e.get("got_up", false):
		dog.set_down("")
	if e.word == "snap":                               # it jumps at the place it showed
		await _hop(dog, to, 0.26, 1.1)
		dog.home_y = dog.position.y
	elif Rules.flat_dist(to, dog.position) > 0.05:
		dog.look.feel.face_toward(to - dog.position)
		dog.look.feel.state = "charge" if e.get("missed", false) or not e.get("chances", []).is_empty() else "chase"
		var run := create_tween()
		_moves.append(run)
		run.tween_property(dog, "position", to, clampf(Rules.flat_dist(to, dog.position) / 20.0, 0.08, 0.3))
		await run.finished
		dog.home_y = dog.position.y
		dog.look.feel.state = ""
	var stood := dog.position
	if e.has("leap"):
		await _hop(dog, e.leap, 0.32)
	if e.get("missed", false):                         # its teeth shut on nothing, where the player can see it
		dog.look.feel.act("bite")
		tags[dog].set_dog(d.n, "bites air")
		if d.kind == "leader" and not e.broke:
			hud.banner.set_banner("It bites air", "a shield gone", "", 0.7)
	if not e.get("chances", []).is_empty():
		var on := fight
		var in_time: bool = await _dodge(dog, e.chances[0])
		if fight != on:
			return
		var guards: int = e.chances[0].cat.kept
		fight.settle(e, in_time)
		var c: Dictionary = e.chances[0].cat
		if not e.blocked.is_empty():
			c.body.look.feel.act("claw")
			Fx.hit(game, c.body.position, false)
			Sound.play("again", null, 0)
		hud.banner.set_banner("Clear" if in_time else ("Shield" if c.kept < guards else "Bitten"), "", "", 0.5)
	if e.get("broke", false):
		hud.banner.set_banner("Guard broken", "", "", 0.9)
		Sound.play("dog_on_back")
	_shields()
	for c: Dictionary in e.get("bit", []):
		dog.look.feel.act("bite")
		killer = d.kind
		fell = "The %s's %s took the last heart. End your turn off the coral, or keep a move: it takes the bite." % [d.kind, "bite" if e.word == "snap" else e.word]
		_hurt(c)
	for c: Dictionary in e.get("dodged", []) + e.get("shaken", []):
		c.pos = board.free_near(c.pos, c)
		fly(c.body, c.pos, 0.22, 0.9)
		await wait(0.22)
	if e.has("leap"):
		await _hop(dog, stood, 0.25)
	elif d.state == "up" and fight != null:            # it stops beside the cat it was at, on a tile of its own
		var stops := dog.position
		_seat(d)
		var tile := dog.position
		dog.position = stops
		fly(dog, tile, 0.12)
	_focus.clear()
	for k: Dictionary in e.get("knocked", []):
		Fx.hit(game, k.body.position, true)
	if d.state == "flat" and e.word == "falls in the sea":
		Fx.splash(game, dog.position)
		dog.visible = false
	_pose(d)
	if e.word == "eats":
		dog.look.feel.state = "eat"
	for k: Dictionary in e.get("knocked", []):
		_pose(k)
	if e.get("gave_up", false):
		hud.banner.set_banner("The %s runs off" % d.kind, "", "", 0.8)
		_run_off(d)
	await get_tree().create_timer(BEAT if not e.get("missed", false) or d.kind != "leader" else 3.0 * BEAT, false).timeout   # false: the pause card stops the dogs' side too


## A dog through the air: at a cat's place, on a roof, or back from it.
func _hop(dog: Node3D, to: Vector3, seconds: float, high := 2.0) -> void:
	var from := dog.position
	var top := maxf(from.y, to.y) + high
	dog.look.feel.face_toward(to - from)
	dog.look.feel.state = "chase"
	var leap := create_tween()
	_moves.append(leap)
	leap.tween_method(func(u: float) -> void:
		dog.position = from.lerp(to, u) + Vector3.UP * (4.0 * u * (1.0 - u) * (top - (from.y + to.y) * 0.5)), 0.0, 1.0, seconds)
	await leap.finished
	dog.look.feel.state = ""
	Sound.play("land_dog", dog.position)


## A dog springs at a cat. It gathers itself, then the ring closes on the cat: a press as it shuts, and he springs clear. A press before the spring is
## wasted. True when it was in time. Without it a move he kept takes the bite.
func _dodge(dog: Node3D, one: Dictionary) -> bool:
	var c: Dictionary = one.cat
	_leap_at = -1.0
	dog.look.feel.face_toward(c.body.position - dog.position)
	c.body.look.feel.face_toward(dog.position - c.body.position)
	dog.look.crouch(CROUCH)
	await wait(CROUCH)
	if not is_instance_valid(dog) or fight == null:   # a new day began meanwhile
		return false
	_waits = true
	var sprang := _clock
	hud.ring.close_on(game.cam, c.body, SPRINGS, BLOCK, true)
	hud.banner.clear()
	hud.banner.set_banner("Spring clear" if c.kind != "tom" else "Block", "", "pounce")
	game.feel.flash(dog.look, SPRINGS)
	Sound.play("dog_notices", dog.position)
	dog.look.feel.act("bite", SPRINGS * 1.2)
	while _clock - sprang < SPRINGS and _leap_at < 0.0:
		await get_tree().process_frame
		if fight == null:
			break
	_waits = false
	hud.ring.visible = false
	hud.banner.clear()
	return _leap_at >= sprang + SPRINGS - BLOCK


func _sea(at: Vector3) -> bool:
	var tile := Vector2i(floori(at.x), floori(at.z))
	return game.town.inside(tile.x, tile.y) and game.town.cell[game.town.idx(tile.x, tile.y)] == game.town.SEA


## The last floor on the straight line between two places, half a body before a wall or the water. Down an edge it goes, up a wall it does not.
func _step(from: Vector3, to: Vector3) -> Vector3:
	var at := from
	var dir := Rules._flat_dir(from, to)
	for k in range(1, ceili(Rules.flat_dist(from, to) / 0.25) + 1):
		var p := from + dir * minf(k * 0.25, Rules.flat_dist(from, to))
		var y: float = Collide.height_at(game.town, p.x, p.z, at.y + 0.6)
		if is_nan(y) or is_nan(Collide.height_at(game.town, p.x + dir.x * 0.35, p.z + dir.z * 0.35, at.y + 0.6)):
			break
		at = Vector3(p.x, y, p.z)
	return at


## What the rules ask the town.
func _geo() -> Dictionary:
	var space: PhysicsDirectSpaceState3D = game.cat.get_world_3d().direct_space_state
	var wall := func(a: Vector3, b: Vector3) -> Dictionary:
		return space.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.5, b + Vector3.UP * 0.5, 1))
	return {
		"ground": func(pos: Vector3) -> float:
			var y: float = Collide.height_at(game.town, pos.x, pos.z, pos.y + 0.5)
			return pos.y if is_nan(y) else y,
		"line": func(from: Vector3, to: Vector3) -> Dictionary:
			var hit: Dictionary = wall.call(from, to)
			var far: float = Rules.flat_dist(from, to if hit.is_empty() else hit.position)
			for k in range(1, ceili(far / 0.5)):
				var p := from.move_toward(to, k * 0.5)
				if _sea(p):
					return {"at": k * 0.5, "what": "sea"}
			return {} if hit.is_empty() else {"at": far, "what": "wall"},
		"reach": func(d: Dictionary, c: Dictionary) -> bool: return wall.call(d.pos, c.pos).is_empty(),
		"others": func(pos: Vector3, radius: float) -> Array:
			return _near(pos, radius).filter(func(d: Dictionary) -> bool: return not fight.dogs.has(d)),
		"danger": func(d: Dictionary, c: Dictionary) -> bool: return Grid.on(_bites.get(d.body, {}), c.pos),
		"howl": func(d: Dictionary) -> Array: return _called([d] + fight.active().filter(func(o: Dictionary) -> bool: return not is_same(o, d)), fight.standing_cats(), HOWLS),
		"way": game.pack.ground.along,
		"step": _step,
		"sees": func(d: Dictionary, pos: Vector3) -> bool:              # as in the street, and it can walk there
			return d.body._low(pos) and d.body._sees(pos) and Rules.flat_dist(game.pack.ground.along(d.pos, pos, INF, 0.0), pos) <= 1.5,
		"kitten": func(_d: Dictionary) -> bool: return false,       # no kitten in the game yet
	}


func _leave_fish(d: Dictionary) -> void:
	if d.body.look.feel.state == "eat":
		d.body.look.feel.state = ""


## A dog leaves the fight standing: it is the street's again.
func _let_go(d: Dictionary) -> void:
	var dog: Node3D = d.body
	_leave_fish(d)
	d.eating = false
	dog.look.set_kept(false)
	dog.frozen = false
	if d.state == "back":
		get_tree().create_timer(UP_AGAIN, false).timeout.connect(func() -> void:       # it holds d and not the body: a new morning frees the dogs
			if is_instance_valid(d.body) and d.state == "back" and (fight == null or not Rules._has(fight.dogs, d)):      # another fight may be on by now, without it
				d.state = "up"
				d.body.set_down(""))
	elif d.get("gone", false) or dog.has_meta("home"):      # it flew to open ground with the hit: it walks back to its post
		dog.go_home()
	dog.remove_meta("home")
	tags[dog].set_dog(d.n)
	tags[dog].set_aimed(false)


## A dog that has had enough is seen running: a yelp, and over the walls it goes, away from Tux. Then it is back on its own round. No dog ever just is not there.
func _run_off(d: Dictionary) -> void:
	var dog: Node3D = d.body
	if dog.down == "back":
		dog.set_down("")
	d.merge({"state": "up", "eating": false}, true)
	_leave_fish(d)
	dog.frozen = true
	tags[dog].set_dog(d.n, "runs off")
	tags[dog].set_aimed(false)
	Sound.play("dog_on_back", dog.position)
	var home: Vector3 = dog.get_meta("post") if dog.has_meta("post") else dog._loop[0]
	dog.remove_meta("post")
	var away := Rules._flat_dir(game.cat.position, dog.position)
	dog.look.feel.face_toward(away)
	dog.look.feel.state = "chase"
	if _flights.has(dog):
		_flights[dog].kill()
	var t := dog.create_tween()
	_flights[dog] = t
	t.tween_method(func(u: float) -> void: dog.look.position = away * 16.0 * u * u + Vector3.UP * 6.0 * u * u, 0.0, 1.0, RUNS)
	t.tween_callback(func() -> void:
		_flights.erase(dog)
		dog.look.position = Vector3.ZERO
		dog.look.feel.state = ""
		dog.look.feel.clear_facing()
		dog.look.set_kept(false)
		dog.position = home
		dog.home_y = home.y
		dog.frozen = false
		dog.go_home()
		tags[dog].set_dog(d.n))


func _clear_marks() -> void:
	for m: Node in _marks.values():
		m.queue_free()
	for m: Node in _backs.values():
		m.queue_free()
	_backs.clear()
	_marks.clear()
	_bites.clear()


func _close(how := "") -> void:
	if fight == null:
		return
	var old := fight
	fight = null
	_swing = ""
	for t: Tween in _moves:
		t.kill()                                  # it never finishes, so the move that waits for it goes no further
	_moves.clear()
	_moving.clear()
	_framed = []
	was_loud = old.loud
	busy = false
	_kept_round = old.round if how == "left" else 0
	_acts = {}
	_focus.clear()
	for body: Variant in _outside.duplicate():
		if is_instance_valid(body):
			_inside(body)
			body.frozen = false
	_outside.clear()
	var beaten: bool = how == "won" and old.dogs.any(func(d: Dictionary) -> bool: return d.kind == "leader" and d.state == "flat")
	for d: Dictionary in old.dogs:
		if is_instance_valid(d.body):
			create_tween().tween_property(d.body.look, "scale", Vector3.ONE, 0.3)
		if d.state != "flat" and is_instance_valid(d.body) and not d.gone:
			if beaten or d.body.has_meta("post"):
				_run_off(d)                       # its leader is flat: the pack runs, and the player sees it run
			else:
				_let_go(d)
	if beaten:                                    # [ASSUMPTION] a beaten leader gives every heart back: the way home begins whole
		for c: Dictionary in old.cats:
			if not c.out:
				c.hearts = c.max_hearts if not is_same(c, tux) else maxi(c.hearts, game.bonds.hearts() - game.memory.grey())
		hearts_changed.emit()
	if _mouthful and how in ["won", "left"]:
		game.today.take_up()
	_mouthful = false
	if how != "":                                 # a new morning has already cleared the street
		for f: Dictionary in _fish:               # not eaten yet: it lies in the street like any other
			game.pack.bait(f.at)
	_fish.clear()
	_clear_marks()
	_chips.clear()
	if is_instance_valid(_aimed) and tags.has(_aimed):
		tags[_aimed].set_aimed(false)             # it may be a dog that was never in the fight
	_aimed = null
	_waits = false
	hud.ring.visible = false
	hud.boss.visible = false
	hud.set_board({})
	_pounce.set_shown(false)
	_shields()
	for mark: MeshInstance3D in [_safe, _coral, _stand]:
		if mark != null:
			mark.visible = false
	_freeze_to(0.0, 0.35 if how != "" else 0.0)
	for c: Dictionary in old.cats:
		var body: CharacterBody3D = c.body
		if _flights.has(body):
			_flights[body].kill()
			_flights.erase(body)
		body.look.position = Vector3.ZERO
		body.look.feel.clear_facing()
		body.look.feel.pose_override = ""
		body.look.set_kept(false)
		if how != "won" or body != game.cat:
			body.put(body.position)
		still(body, false)
		body.control = body == game.cat
		body.leash = Vector3.INF
		body.field = {}
		body.can_jump = true
		if body != game.cat:
			body.dogs = []
	hand = game.cat
	me = tux
	game.street.set_fight(false)
	hud.banner.clear()
	if beaten:
		hud.banner.set_banner("The pack runs", "every heart is back", "", 1.8)
	Music.set_state("last_day" if game.last() else ("dusk_light" if game.today.light == 0 else "morning"))
	if how == "won":
		hud.card.set_result(_stats.turns, _stats.biggest, _stats.chain, _stats.lost)
		get_tree().create_timer(2.6).timeout.connect(func() -> void:
			if fight == null:
				hud.visible = false)
	else:
		hud.visible = false
	if how != "":
		ended.emit(how)
