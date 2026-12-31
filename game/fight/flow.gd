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
const Grid := preload("res://game/fight/grid.gd")

const THROWN := {"terrier": 6.0, "hound": 9.0, "leader": 11.0}     # movement rule 15
const THROWN_TIMED := 2.0
const CLAW_PUSH := {"tux": 1.5, "tom": 3.0, "grey": 1.5}      # the big tomcat's shoulder slides a dog 3 tiles (cats note)
const PUSH := {"tux": 2, "tom": 6, "grey": 1}    # the heaviest thing each can bat (cats note)
const SLAM_REACH := 2.0          # the big tomcat's Pounce is a body slam at a dog this near
const NAMES := {"tux": "Tux", "tom": "The big tomcat", "grey": "The grey cat"}
const TIMED_PRESS := 0.12        # fight rule 12
const SWIPE := 0.55 * 0.32       # [ASSUMPTION] a Claw connects when the kit's paw is right out: 0.55 of its 0.32 seconds (look/animals/animal.gd)
const BEAT := 0.12               # the pause after each dog's move on the dogs' side: 0.3 felt too slow in the first playtest
const CROUCH := {"terrier": [0.35, 0.35], "whippet": [0.25, 0.25], "hound": [0.15, 0.15], "bulldog": [0.5, 0.5], "leader": [0.25, 0.6]}      # [ASSUMPTION] seconds a dog gathers itself before it springs: a leader never twice the same
const SPRINGS := 0.45            # [ASSUMPTION] seconds from its spring to its teeth: a jump in that time is the dodge
const FIGHT_NEAR := 0.62         # [ASSUMPTION] the camera's nearest in a fight, as a share of the note's distance: it was 15 percent closer, and the animals were specks
const CALLS := [0, 0, 1, 2, 0]   # [ASSUMPTION] how many dogs a leader has at its side as the fight begins, by the day, and one more for each cat beside Tux; it calls who is missing
const GUARDS := [5, 5, 6, 7, 7]   # [ASSUMPTION] the pieces of a leader's guard by the day (game/rules/players.gd played them on paper), and
const GUARD_MATE := 3            # so many more for each cat beside Tux
const WIND_MATE := 8             # [ASSUMPTION] and so much more in its second go
const MOVES := [["lunge", "ram"], ["lunge", "ram"], ["lunge", "leap", "ram"], ["leap", "howl", "lunge", "ram"], ["leap", "howl", "lunge", "ram"]]      # what a leader does, one after the other, by the day
const HOWLS := 2                 # [ASSUMPTION] dogs that a howl brings
const SECOND_WIND := [2, 3]      # [ASSUMPTION] the days whose leader bites into the big fish when it is first beaten down, and has half its number again (the owner: "add to the second boss more HP")
const FALLS := 1.5               # [ASSUMPTION] seconds a turn waits for its cat to come down
const GATHER := 4.0              # [ASSUMPTION] a cat beside Tux further than this from the dog leaps in as the fight begins
const CALL_FAR := 60.0           # [ASSUMPTION] from how far they come: about a place
const UP_AGAIN := 3.0            # a dog left on its back when a fight ends gets up after this long
const LEADER_AMBUSH := false     # [ASSUMPTION] a leader is never ambushed: with it a 12 folds to a drop of 2 and an Again (fight note, history)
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
var busy := false                # the dogs' side is playing: no button is read
var killer := ""                 # the kind of the dog that bit last, for the receipt
var was_loud := false            # the fight that just ended had got loud
var push_more := 0               # what Tux's finds add to his Push

var _marks := {}                 # a dog's body -> the arrow of its shown charge on the ground
var _backs := {}                 # a dog's body -> the teal mark behind it
var _bites := {}                 # a dog's body -> the tiles it bites on its side
var _safe: MeshInstance3D        # the tiles drawn: where the cat in hand may go, and
var _coral: MeshInstance3D       # where a dog will bite
var _stand: MeshInstance3D       # the ring under the cat in hand: teal, or coral with teeth on a coral tile
var _blue: Tween                 # the street on its way into the fight's blue, or out of it
var _mouthful := false           # he had the big fish as the fight began, and takes it up again after it
var _waits := false              # a dog is at a cat with its jump kept: the jump button is the dodge now
var _leap_at := -1.0             # when it was pressed, or -1
var _pounce: Ui.PounceChip
var _kept_round := 0             # hole 2: a fight left and begun again keeps its count of rounds
var _stats := {"turns": 0, "biggest": 0, "chain": 0, "run": 0, "lost": 0}
var _chips := {}                 # what each chip last showed, so it is redrawn only on a change
var _aimed: Node3D
var _bat_spent := false          # the thing in the air was batted in a fight and has cost the paw move
var _swing := ""                 # the move whose paw is on its way to the dog: "claw", or "pounce" for the slam
var _clock := 0.0                # game time, so that a hit-stop or a pause does not eat the timed press
var _press_at := 0.0             # when the move's button was pressed again, and
var _presses := 0                # how often: more than once is mashing, and earns nothing
var _move: Tween                 # the dogs' side is moving an animal: a fight that closes stops it there
var _flying := 0                 # batted things still on their way
var _tag_down := false           # Tag was pressed in this fight: the same button is Sneak in the street, and its release must not hand the go over
var _fish: Array = []            # the small fish laid in this fight: {at, dog}
var _fish_offered := []          # what the bait prompt shows now: the count, whether a dog would come, whether he can eat
var _offered := ""               # the cat the Tag prompt names now


func _ready() -> void:
	hud = Ui.Hud.new()
	hud.visible = false
	hud.turn.loud_steps = true
	game.labels.add_child(hud)
	_pounce = Ui.PounceChip.new()
	_pounce.visible = false
	game.labels.add_child(_pounce)
	hand = game.cat
	game.cat.landed_on.connect(landed)


## A new morning: every dog stands again and Tux has his hearts.
func morning() -> void:
	_close()
	_flying = 0                                        # a death frees a thing in the air, and Bat must not wait for it
	_bat_spent = false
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
			o.merge({"weak": game.stage.leader.get("weak", ""), "shrug": game.stage.leader.get("shrug", ""), "wary": not LEADER_AMBUSH, "trait": game.stage.leader.get("trait", ""),
				"wind": ceili(dog.n / 2.0) if game.index in SECOND_WIND else 0,
				"guard": GUARDS[game.index], "moves": MOVES[game.index]})
		facts[dog] = Rules.new_dog(dog.kind, o)
		var tag := Ui.DogTag.new()
		game.labels.add_child(tag)
		tag.set_dog(dog.n)
		tag.pin(game.cam, dog, Vector3(0, 1.7, 0))
		tags[dog] = tag
	return facts[dog]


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

## A fall came down on a dog (the cat's signal).
func landed(dog: Node3D, top: float, street: bool, timed: bool) -> void:
	if busy:
		return
	_sync()
	var d := know(dog)
	var amount := Rules.move_amount(me, "pounce", {"ground": dog.home_y, "top": top, "street": street})
	var opts := {"timed": timed, "street": street}
	if fight == null:
		var start := Rules.start_of(d, _near(dog.position, M.JOIN_R), "pounce")
		opts["ambush"] = start == "ambush"
		if Rules.preview(d, "pounce", amount, opts).result == "flat":
			_show(dog, Rules.apply(d, "pounce", amount, opts), "pounce", timed)      # the stomp: nothing stops
			return
		_open(dog, start)
	if not fight.spend(me, "jump"):                    # [ASSUMPTION] a jump is free, the Pounce it ends in is what a turn has one of: he may climb a crate and drop from it in one turn
		hud.chips.refuse("pounce")
		return
	_show(dog, fight.strike(me, d, "pounce", amount, opts), "pounce", timed)
	_after()


## Rule 12: the move's button was pressed again, before the hit.
func _again_pressed() -> void:
	_presses += 1
	_press_at = _clock


func _timed() -> bool:
	return _presses == 1 and _clock - _press_at <= TIMED_PRESS


## The paw is on its way. False when the fight it began in is over before it connects.
func _swipe(move: String) -> bool:
	var was := fight
	_swing = move
	_presses = 0
	await get_tree().create_timer(SWIPE, false).timeout
	if fight == null or fight != was:
		return false
	_swing = ""
	_sync()
	return true


## Claw, Bat or Yowl, in the street or in a fight.
func paw(move: String) -> void:
	if busy or not hand.control:
		return
	if hand.carry and (move == "bat" or _near(hand.position, M.CLAW_REACH if move == "claw" else Rules.YOWL_FAR[me.kind]).is_empty()):
		return                                   # his mouth is full, and there is no dog to drop it for
	if _swing != "":
		if move == _swing:
			_again_pressed()
		return
	_sync()
	var cat := hand
	if move == "claw":
		var near := _near(cat.position, M.CLAW_REACH).filter(func(d: Dictionary) -> bool: return Rules.claw_reaches(me, d))
		cat.look.feel.act("claw")
		if near.is_empty():
			if fight != null:
				hud.chips.refuse("claw")
			return
		var d: Dictionary = near[0]
		if fight == null:
			_open(d.body, "faceoff")             # rule 3: a Claw never makes an ambush
		if not fight.spend(me, "paw"):
			hud.chips.refuse("claw")
			return
		var dir := Rules._flat_dir(cat.position, d.pos)
		if not await _swipe("claw") or d.state == "flat":
			return
		var out := fight.strike(me, d, "claw", Rules.move_amount(me, "claw"), {"timed": _timed()})
		_push(d, dir, CLAW_PUSH[me.kind])
		_show(d.body, out, "claw")
		if out.answer and not await _answered(d, out):
			return
		_after()
	elif move == "yowl":
		cat.look.feel.act("yowl")
		Sound.play("yowl", cat.position)
		game.pack.noise(cat.position, M.HEAR_YOWL)
		var near := _near(cat.position, Rules.YOWL_FAR[me.kind])
		if near.is_empty():
			return                               # a meow in the street: dogs come to it
		if fight == null:
			_open(near[0].body, "faceoff")       # rule 3: a Yowl never makes an ambush
		if not fight.spend(me, "paw"):
			hud.chips.refuse("yowl")
			return
		for hit: Dictionary in fight.yowl(me):
			var body: Node3D = hit.dog.body
			_show(body, hit, "yowl")
		_after()
	elif move == "bat":
		if _flying > 0:
			_again_pressed()                     # rule 12: pressed again as the thing strikes
			return
		var thing: Node3D = game.things.near(cat.position, PUSH[me.kind] + (push_more if me.kind == "tux" else 0))
		if thing == null or (fight != null and not fight.spend(me, "paw")):
			if fight != null:
				hud.chips.refuse("bat")
			return
		_bat_spent = fight != null
		_flying += 1
		_presses = 0
		cat.look.feel.act("bat")
		Sound.play("bat", cat.position)
		game.things.bat(thing, _bat_dir(thing), game.cat.dogs, me.kind == "tom")


## Rule 20, on the bait button: Tux lays a small fish where he stands, for the nearest dog that sees it.
func bait() -> void:
	if fight == null or busy or _swing != "" or not hand.control:
		return
	_sync()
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
	if busy or _swing != "" or me != tux or not fight.spend(tux, "paw"):
		hud.banner.set_banner("Tux has the fish" if me != tux else "The paw is used", "", "", 0.8)
		return false
	hand.look.feel.act("bite")
	return true


## Why no small fish can be laid now, or "".
func _no_bait() -> String:
	if me.kind != "tux":                          # [ASSUMPTION] only Tux carries small fish
		return "Tux has the fish"
	if game.today.small_fish == 0:
		return "No small fish"
	if me.baited:
		return "One fish a turn"
	if not hand.is_on_floor():
		return "Land first"
	return "No hungry dog sees it" if fight.bait_dog(me, hand.position, _geo()).is_empty() else ""


func _offer_fish(count: int, lure := false, eat := false) -> void:
	var now := [count if lure or eat else 0, lure, eat]
	if now != _fish_offered:
		_fish_offered = now
		hud.set_bait(now[0], lure, eat)


## A thing is batted away from the cat.
func _bat_dir(thing: Node3D) -> Vector3:
	return Rules._flat_dir(hand.position, thing.position)


## A batted thing struck a dog (the things' signal). It never makes an ambush (rule 3).
func struck(_thing: Node3D, dog: Node3D, amount: int, _fell: bool) -> void:
	_flying = maxi(0, _flying - 1)
	if busy or not facts.has(dog):
		return
	_sync()
	var d := know(dog)
	var opts := {"timed": _timed()}
	if fight == null:
		if Rules.preview(d, "bat", amount, opts).result == "flat":
			_show(dog, Rules.apply(d, "bat", amount, opts), "bat")
			return
		_open(dog, "faceoff")
	if not _bat_spent:
		fight.spend(me, "paw")
	_bat_spent = false
	_show(dog, fight.strike(me, d, "bat", amount, opts), "bat")
	_after()


## A batted thing came to rest and hit nobody: a crash the dogs come to.
func crashed(where: Vector3) -> void:
	_flying = maxi(0, _flying - 1)
	_bat_spent = false
	Sound.play("thing_lands_crate", where)
	game.pack.noise(where, M.HEAR_CRASH)


## A dog bit Tux in the street (the pack's signal). It starts a fight as Caught.
func bitten(dog: Node3D) -> void:
	if fight != null and not (facts.has(dog) and Rules._has(fight.dogs, facts[dog])):   # a dog outside the fight bit: it goes home and does not stay frozen
		dog.frozen = false
		dog.go_home()
		return
	if fight != null or tux.is_empty() or tux.hearts <= 0:   # two bites in one tick are one death
		return
	tux.hearts -= 1
	killer = dog.kind
	_hurt()
	if tux.hearts <= 0:
		ended.emit("lost")
		return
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
func _show(dog: Node3D, out: Dictionary, move: String, timed := false) -> void:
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
	if move == "pounce" and out.result in ["flat", "back", "eats"] and me.kind != "tom":      # the big tomcat does not bounce
		hand.throw(THROWN.get(d.kind, M.THROWN) + (THROWN_TIMED if timed else 0.0), dog)
	if out.result == "eats":
		hud.banner.set_banner("It eats the fish: %d again" % d.n, "", "", 1.2)
		dog.look.feel.act("bite")
		Sound.play("tongue_on_tin", dog.position)
	if out.result in ["flat", "back"]:
		Sound.play("dog_flat" if out.result == "flat" else "dog_on_back", dog.position)
	if fight != null and out.again:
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
		dog.collision_layer = 0
		game.cat.dogs.erase(dog)
		tags[dog].set_shown(false)
		return
	if dog.down != ("back" if d.state == "back" else ""):
		dog.set_down("back" if d.state == "back" else "")
	var plan: Dictionary = d.plan if fight != null and d.state == "up" else {}
	if plan.get("word", "") == "howl":                # two pieces broken before its move and it cannot
		plan = {"word": "howl: break %d" % (Rules.HOWL_BREAK - d.broke) if d.broke < Rules.HOWL_BREAK else "chokes"}
	if fight != null and d.kind == "leader" and d.state == "back" and not fight.stays_down(d):
		plan = {"word": "gets up: " + d.plan.get("word", "")}
	tags[dog].set_guard(d.guard if fight != null else 0, d.guard_full if fight != null else 0)
	tags[dog].set_dog(d.n, plan.get("word", ("stays down" if fight.stays_down(d) else "gets up") if fight != null and d.state == "back" else ""), _line_words(d) if fight != null else "")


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
func _would(d: Dictionary, move: String, amount: int, opts := {}) -> String:
	var out := _forecast(d, move, amount, opts)
	return ("? · " if (out.dealt > 0 or out.guarded or out.pieces > 0) and not learned.get(d.kind, {}).has(move) else "") + out.words


func _forecast(d: Dictionary, move: String, amount: int, opts := {}) -> Dictionary:
	return Rules.preview(_seen(d, move), move, amount, opts.merged({"behind": fight != null and fight.from_behind(me, d, move)}))


## The dog he clawed snaps back at him. With his jump kept he has the moment to spring clear, as on the dogs' side. False when his go is over with it.
func _answered(d: Dictionary, out: Dictionary) -> bool:
	var e := fight.answer(me, d, out, _geo())
	if e.is_empty():
		return true
	var on := fight
	var who := me
	busy = true
	hand.control = false
	await _play(e)
	if fight != on:
		return false
	busy = false
	hand.control = true
	if e.get("broke", false):
		_after_break()
	if not who.out or fight.over() != "":
		return true
	_end_turn()                                       # the bite took his last heart: the next cat goes
	return false


func _after_break() -> void:
	hud.banner.set_banner("Guard broken", "", "", 0.9)
	Sound.play("dog_on_back")


## A Claw pushes a dog. A fall of 2 tiles or more puts it on its back, the sea flattens it, a leader stops at the edge.
func _push(d: Dictionary, dir: Vector3, far: float) -> void:
	var dog: CharacterBody3D = d.body
	var from := dog.position
	if me.kind == "tom":
		dog.collision_mask = 1 | 4                    # his shoulder sends it into other dogs too; dogs walk through each other
	var met := dog.move_and_collide(dir * far)
	dog.collision_mask = 1
	var y: float = Collide.height_at(game.town, dog.position.x, dog.position.z, from.y + 0.5)
	if (is_nan(y) and not _sea(dog.position)) or ((is_nan(y) or from.y - y >= 2.0) and d.kind == "leader"):      # into a wall's own tile: that is no floor and no water
		dog.position = from
		return
	if is_nan(y):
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
	dog.home_y = dog.position.y
	d.pos = dog.position


# ---------------------------------------------------------------- the fight

func _open(dog: Node3D, start: String) -> void:
	_tag_down = false
	var dogs := _near(dog.position, M.JOIN_R)
	if not dogs.has(facts[dog]):
		dogs.push_front(facts[dog])
	var side: Array = [tux]
	var fresh := not dogs.any(func(d: Dictionary) -> bool: return d.has("met"))      # a fight he left and came back to goes on with what he had broken
	for body: CharacterBody3D in game.beside:         # cats note, rule 3: the cats beside him are drawn in
		if not mates.has(body):
			mates[body] = Rules.new_cat(body.kind, {"body": body})
		if not mates[body].out:
			mates[body].pos = body.position
			side.append(mates[body])
			body.look.set_kept(true)
			body.dogs = game.cat.dogs
			if body.kind == "grey" and not body.landed_on.is_connected(landed):      # her Pounce is a fall too; the big tomcat's is a slam
				body.landed_on.connect(landed)
	_gather(side, facts[dog])
	for d: Dictionary in dogs:
		if d.kind == "leader" and fresh:
			d.met = true
			d.guard_full = GUARDS[game.index] + GUARD_MATE * (side.size() - 1)
			d.guard = d.guard_full
			d.wind += WIND_MATE * (side.size() - 1) if d.wind > 0 else 0
	dogs.append_array(_called(dogs, side, CALLS[game.index] + side.size() - dogs.size()))
	fight = Rules.Fight.new(side, dogs, start)
	_mouthful = game.today.has_big
	if _mouthful:                                     # a hunted cat hits with the big fish in his mouth: it drops by itself
		var y: float = Collide.height_at(game.town, game.cat.position.x, game.cat.position.z, game.cat.position.y + 0.5)
		game.today.lay_down(Vector3(game.cat.position.x, y, game.cat.position.z) if not is_nan(y) else dog.position)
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
	var shown: Array = fight.begin_cats_side()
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
	hud.set_end_turn("")
	busy = false
	_take(tux)


## Every dog in the fight is the fight's: it stands still and keeps its colour. One that walked off is the street's again.
func _hold() -> void:
	for d: Dictionary in fight.active():
		d.body.frozen = true
		d.body.look.set_kept(true)
	for d: Dictionary in fight.dogs:                  # what was learned shows on every dog of that kind
		if not d.gone:
			_pose(d)


## Gives the player this cat of the fight.
func _take(c: Dictionary) -> void:
	hand.control = false
	hand = c.body
	me = c
	hand.drive = {}
	hand.control = true
	_chips.clear()
	hud.turn.set_turn(NAMES[me.kind], true, _loud_step())
	hud.cut_in(me.kind)
	if fight.round > 1 or me.kind != "tux":            # the first turn's banner is how the fight began
		hud.banner.set_banner(NAMES[me.kind] + "'s turn", "", "", 0.5)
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


## The tiles of this turn: 6 steps from where the cat's go began, and they move with an Again. What a dog will bite is coral, the rest is safe.
func _turn_ring() -> void:
	var at: Vector3 = me.start
	var y: float = Collide.height_at(game.town, at.x, at.z, at.y + 0.5)
	hand.leash = at
	hand.leash_r = M.TURN_RANGE
	hand.field = Grid.reach(game.cats.steps(me.kind), Vector3(at.x, at.y if is_nan(y) else y, at.z), M.TURN_RANGE)
	_bites.clear()
	var coral := {}
	for d: Dictionary in fight.active():
		if d.plan.get("shape", "none") == "none" or (d.state != "up" and d.kind != "leader") or fight.stays_down(d):
			continue
		_bites[d.body] = _teeth_of(d)
		coral.merge(_bites[d.body])
	var safe: Dictionary = hand.field.duplicate()
	for t: Vector2i in coral:
		if safe.has(t) and absf(float(safe[t]) - float(coral[t])) < Grid.SAME:
			safe.erase(t)
	_safe = Marks.tiles(game, safe, true, _safe)
	_coral = Marks.tiles(game, coral, false, _coral)
	_safe.visible = true
	_coral.visible = true


## The tiles this dog bites on its side, for the move it shows.
func _teeth_of(d: Dictionary) -> Dictionary:
	var up: float = M.DOG[d.kind].bite_up
	if d.plan.shape == "patch":
		return Grid.patch(game.town, d.plan.to)
	if d.plan.shape != "line":
		return Grid.ring(game.pack.ground, game.town, d.pos, M.DOG[d.kind].move, Rules.RAM_UP if d.kind == "leader" else up)
	var stop: Dictionary = _geo().line.call(d.pos, d.pos + d.plan.dir * M.CHARGE_LEN)
	var far: float = minf(M.CHARGE_LEN, stop.get("at", INF))
	for other: Dictionary in fight.active():
		var on: float = fight._along(d.pos, d.plan.dir, other.pos, M.DOG.hound.bite)
		if not is_same(other, d) and on > 0.0:
			far = minf(far, on)
	return Grid.line(game.town, d.pos, d.plan.dir, far + (1.0 if stop.get("what", "") == "wall" and far < M.CHARGE_LEN else 0.0), up)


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
		body.set_meta("post", body.position)
		body.frozen = true
		body.position = spots[0]
		body.home_y = spots[0].y
		d.pos = spots[0]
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


## The cats beside Tux are in it from the first turn, each in reach of the dog he hit (the owner: "they must stay relatively close,
## so that when the fight starts they are all positioned in the area of a hit").
func _gather(side: Array, d: Dictionary) -> void:
	var lanes := Grid.ring(game.pack.ground, game.town, d.pos, GATHER, 0.0)
	for c: Dictionary in side:
		if is_same(c, tux) or (Rules.flat_dist(c.pos, d.pos) <= GATHER and absf(c.pos.y - d.pos.y) <= 4.0 and (c.kind == "grey" or c.body.is_on_floor())):
			continue
		var spots: Array = lanes.keys().map(func(t: Vector2i) -> Vector3: return Grid.middle(t, lanes[t])).filter(func(at: Vector3) -> bool:
			return Rules.flat_dist(d.pos, at) >= 1.5 and side.all(func(o: Dictionary) -> bool: return is_same(o, c) or Rules.flat_dist(o.pos, at) >= 1.2))
		if spots.is_empty():
			continue
		spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return Rules.flat_dist(a, c.pos) < Rules.flat_dist(b, c.pos))
		c.pos = spots[0]
		c.body.put(spots[0])
		_leap_in(c.body, Rules._flat_dir(d.pos, spots[0]))


## After every hit in a fight: the ring follows an Again, and the fight may be over.
func _after() -> void:
	if fight == null:
		return
	_turn_ring()
	_hold()
	if fight.over() != "":
		_close(fight.over())
	elif fight.pile_offered():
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


## Where the camera looks in a fight: every animal in it comes first, and 15 percent closer when they still fit.
func frame() -> Dictionary:
	if fight == null:
		return {}
	var lo: Vector3 = game.cat.position
	var hi := lo
	for c: Dictionary in fight.standing_cats():
		lo = lo.min(c.body.position)
		hi = hi.max(c.body.position)
	for d: Dictionary in fight.active():
		lo = lo.min(d.body.position)
		hi = hi.max(d.body.position)
	var wide := maxf(hi.x - lo.x, (hi.z - lo.z) * 1.8 + (hi.y - lo.y) * 1.6) + 6.0      # a roof over the street needs height too
	return {"at": (lo + hi) * 0.5, "zoom": clampf(wide / M.SCREEN_W, FIGHT_NEAR, 1.4)}      # Look.aim's zoom is the camera's distance


func _process(dt: float) -> void:
	_clock += dt
	if fight != null:
		for c: Dictionary in fight.cats:              # the sea takes only Tux (movement note): a cat beside him climbs out where its turn began
			if c.body != game.cat and c.body.position.y < -2.0:
				c.body.put(c.start)
	if _waits and _leap_at < 0.0 and Input.is_action_just_pressed("jump"):
		_leap_at = _clock
	_aim_label()
	if _swing == "pounce" and Input.is_action_just_pressed("jump"):
		_again_pressed()
	for move: String in ["claw", "bat", "yowl"]:
		if Input.is_action_just_pressed(move):
			paw(move)
	hud.chips.visible = fight != null and not busy          # the dogs' side offers the cat nothing
	if fight == null or busy:
		_offer_fish(0)
		_pounce.visible = false
		if _stand != null:
			_stand.visible = false
		return
	_sync()
	var cat := hand
	var bitten := _bitten_here(cat.position)
	if _stand == null or _stand.get_meta("bitten") != bitten:
		_stand = Marks.stand(game, not bitten, 0.62, _stand)
		_stand.set_meta("bitten", bitten)
	_show_backs()
	_stand.visible = cat.is_on_floor()
	_stand.position = cat.position + Vector3.UP * 0.07
	var slam: bool = me.kind == "tom"                # he does not jump: his Pounce is a body slam on the jump button
	cat.can_jump = not slam
	var near := _near(cat.position, 30.0).filter(func(d: Dictionary) -> bool: return Rules._has(fight.active(), d))
	var aim: Dictionary = facts[cat.aim()] if cat.aim() != null and facts.has(cat.aim()) else (near[0] if not near.is_empty() else {})
	var paw_ok: bool = fight.can(me, "paw")
	var up := not cat.is_on_floor()
	var claw: Dictionary = {}
	if not aim.is_empty() and Rules.claw_reaches(me, aim):
		claw = aim
	var in_slam: bool = slam and not aim.is_empty() and Rules.flat_dist(cat.position, aim.pos) <= SLAM_REACH and fight.can(me, "jump")
	var spent := "paw move used"
	var no_dog := "no dog in the fight"
	var jump_ok: bool = in_slam if slam else fight.can(me, "jump") and not aim.is_empty()
	var jump_why: String = no_dog if aim.is_empty() else ("Pounce used" if not fight.can(me, "jump") else ("come within 2 tiles" if slam else ""))
	_chip("pounce", _pounce_words(aim) if jump_ok else jump_why, jump_ok, jump_ok and (up or claw.is_empty()))
	if in_slam and Input.is_action_just_pressed("jump"):
		_slam(aim)
		return
	var claw_ok: bool = paw_ok and not claw.is_empty()
	var teeth: bool = claw_ok and fight.answers(me, claw, "claw", _forecast(claw, "claw", Rules.move_amount(me, "claw"), {"tag": me.tag}))
	_chip("claw", _would(claw, "claw", Rules.move_amount(me, "claw"), {"tag": me.tag}) if claw_ok else (spent if not paw_ok else "stand beside a dog"), claw_ok, claw_ok and not up and not teeth, teeth)
	var in_yowl: bool = not aim.is_empty() and Rules.flat_dist(cat.position, aim.pos) <= Rules.YOWL_FAR[me.kind]
	var bell: Dictionary = fight.bell_dog(me) if me.kind == "grey" else {}
	if me.kind == "grey":
		_chip("yowl", spent if not paw_ok else ("no dog hears the bell" if bell.is_empty() else "bell: the %s follows her" % bell.kind), paw_ok and not bell.is_empty(), false)
	else:
		_chip("yowl", _would(aim, "yowl", Rules.move_amount(me, "yowl"), {"tag": me.tag}) if paw_ok and in_yowl else (spent if not paw_ok else "no dog within 4 tiles"), paw_ok and in_yowl, false)
	var thing: Node3D = game.things.near(cat.position, PUSH[me.kind] + (push_more if me.kind == "tux" else 0)) if _flying == 0 else null
	var words := spent if not paw_ok else "stand beside a pot or a can"
	if thing != null and paw_ok:
		var pre: Dictionary = game.things.preview(thing, _bat_dir(thing), game.cat.dogs, slam)
		words = _would(facts[pre.dog], "bat", pre.amount, {"tag": me.tag}) if pre.dog != null and facts.has(pre.dog) else "no dog that way"
	_chip("bat", words, paw_ok and thing != null, false)
	var aim_body: Node3D = aim.get("body")
	if aim_body != _aimed:
		if is_instance_valid(_aimed) and tags.has(_aimed):
			tags[_aimed].set_aimed(false)
		_aimed = aim_body
		if aim_body != null:
			tags[aim_body].set_aimed(true)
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
	_party()
	_offer_fish(game.today.small_fish if fight != null and not busy else 0, _no_bait() == "", me == tux and tux.paw and game.can_eat())
	var other := _next() if fight != null and not busy else {}
	var offer: String = NAMES[other.kind] if not other.is_empty() else ""
	if offer != _offered:
		_offered = offer
		hud.set_tag(offer)


func _party() -> void:
	hud.party.set_party([] if fight == null else fight.cats.map(func(c: Dictionary) -> Dictionary:
		return {"name": NAMES[c.kind].trim_prefix("The "), "hearts": c.hearts, "whole": c.max_hearts, "now": is_same(c, me) and not busy, "jump": c.jump and not c.done, "paw": c.paw and not c.done}))


## Every dog's body looks where its teeth are, and the soft side behind it is marked on the ground.
func _show_backs() -> void:
	fight.watch()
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


## The big tomcat's Pounce: the height he stands at, plus 2, and no bounce.
func _slam(d: Dictionary) -> void:
	if not fight.spend(me, "jump"):
		return
	hand.look.feel.act("claw")
	if not await _swipe("pounce") or d.state == "flat":
		return
	_show(d.body, fight.strike(me, d, "pounce", Rules.move_amount(me, "pounce", {"ground": d.body.home_y}), {"timed": _timed()}), "pounce")
	_after()


## Tag hands an Again to another cat. [ASSUMPTION] With no Again to hand on, the same button only changes which cat the player moves (rule 4 names no button for it).
func _tag() -> void:
	var other := _next()
	if other.is_empty() or _swing != "":
		return
	if fight.tag(me, other):
		hud.banner.set_banner("Tag", "", "", 0.6)
		Sound.play("tag", hand.position)
	_take(other)


## What a Pounce on this dog would do from where the cat is now: a full jump adds 3 to where he stands.
func _pounce_words(d: Dictionary) -> String:
	if d.is_empty():
		return ""
	if me.kind == "tom":
		return _would(d, "pounce", Rules.move_amount(me, "pounce", {"ground": d.body.home_y}), {"tag": me.get("tag", 0)})
	var cat := hand
	var floored := cat.is_on_floor()
	var street: bool = floored and cat.position.y - d.body.home_y < M.STOMP_MIN
	var top: float = cat.position.y + M.JUMP_H if floored else cat.top
	if cat.roofed(d.body, top):
		return "under a roof"
	return _would(d, "pounce", Rules.move_amount(me, "pounce", {"ground": d.body.home_y, "top": top, "street": street}), {"street": street, "tag": me.get("tag", 0)})


func _chip(move: String, words: String, usable: bool, hot: bool, teeth := false) -> void:
	var now := [words, usable, hot, teeth]
	if _chips.get(move) != now:
		_chips[move] = now
		hud.chips.set_chip(move, words, usable, hot, teeth)


## In the air over a dog, in the street or in a fight: what this fall will do to it.
func _aim_label() -> void:
	var cat := hand
	var dog: Node3D = cat.aim()
	if dog == null or not facts.has(dog) or cat.is_on_floor() or busy:
		_pounce.visible = false
		return
	var d: Dictionary = facts[dog]
	var street: bool = cat._launch - dog.home_y < M.STOMP_MIN
	var opts := {"street": street, "tag": me.get("tag", 0)}
	if fight == null:
		_sync()
		opts["ambush"] = Rules.start_of(d, _near(dog.position, M.JOIN_R), "pounce") == "ambush"
	var out := Rules.preview(_seen(d, "pounce"), "pounce", Rules.move_amount(me, "pounce", {"ground": dog.home_y, "top": cat.top, "street": street}), opts)
	var untried: bool = not learned.get(d.kind, {}).has("pounce")
	_pounce.set_pounce(out.dealt, d.n, {"flat": "flat", "back": "on its back"}.get(out.result, "?" if untried else "not enough"))
	_pounce.pin(game.cam, dog, Vector3(0, 0.4, 0))
	_pounce.visible = true


func _pile() -> void:
	if busy or _swing != "" or not fight.pile_offered():
		return
	_sync()
	hud.banner.clear()
	hud.banner.set_banner("Pile-on", "", "", 0.8)
	Sound.play("pile_on")
	hud.cut_in("tux")
	for e: Dictionary in fight.pile_on():
		if e.word == "pile-on":
			_show(e.dog.body, {"dealt": e.dealt, "result": e.result, "again": false, "weak": false, "shrugged": false}, "pounce")
	if fight == null:                                  # the pile-on flattened the last leader and the fight is closed
		return
	_dogs_side([])


func _end_turn() -> void:
	if busy:
		return
	busy = true
	hand.control = false
	var by := _clock + FALLS
	while (not hand.is_on_floor() and _clock < by) or _swing != "":      # a cat in the air finishes its fall first, and a paw its swipe
		await get_tree().physics_frame
	if fight == null:
		return
	if not hand.is_on_floor():                        # it fell off the quay or hangs somewhere: no turn may wait for that for ever (owner's play)
		hand.put(me.start)
	_sync()
	_square(hand)
	fight.end_turn(me)
	var next := me if not me.done else _next()        # a cat that was handed a go still has its own turn
	if not next.is_empty():
		busy = false
		_take(next)
		return
	_dogs_side(fight.end_cats_side(_geo()))


func _dogs_side(events: Array) -> void:
	busy = true
	hand.control = false
	hud.banner.clear()
	_safe.visible = false
	for m: Node3D in _backs.values():
		m.visible = false
	hud.turn.set_turn("Dogs", false, _loud_step())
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
	while true:                                    # one dog at a time: what the player does as it springs decides where the next one finds him
		var e := fight.next_dog(geo)
		if e.is_empty():
			break
		await _play(e)
		if fight != on:
			return
	for e: Dictionary in fight.callers(geo):
		await _play(e)
		if fight != on:
			return
	_coral.visible = false
	if tux.hearts < was:
		hearts_changed.emit()
	if fight.over() != "":
		_close(fight.over())
	else:
		_cats_side()


## One dog does its shown move: the rules have already decided it, this shows it.
func _play(e: Dictionary) -> void:
	var d: Dictionary = e.dog
	var dog: Node3D = d.body
	for other: Dictionary in e.get("joined", []):
		other.body.frozen = true
		other.body.look.set_kept(true)
	if e.word == "kitten" or e.word == "joins":
		return
	tags[dog].set_dog(d.n, e.word, "")
	tags[dog].set_guard(d.guard, d.guard_full)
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
	if Rules.flat_dist(to, dog.position) > 0.05:
		dog.look.feel.face_toward(to - dog.position)
		dog.look.feel.state = "charge" if e.word == "charge" else "chase"
		_move = create_tween()
		_move.tween_property(dog, "position", to, clampf(Rules.flat_dist(to, dog.position) / 20.0, 0.08, 0.3))
		await _move.finished
		dog.home_y = dog.position.y
		dog.look.feel.state = ""
	var stood := dog.position
	if e.has("leap"):
		await _hop(dog, e.leap, 0.32)
	if not e.get("chances", []).is_empty():
		var on := fight
		var in_time: bool = await _dodge(dog, d.kind, e.chances[0].cat)
		if fight != on:
			return
		fight.settle(e, in_time)
		if e.get("broke", false) and fight.side == "dogs":
			_after_break()
	for c: Dictionary in e.get("bit", []):
		dog.look.feel.act("bite")
		killer = d.kind
		_hurt(c)
	for c: Dictionary in e.get("dodged", []) + e.get("shaken", []):
		_move = create_tween()
		_move.tween_property(c.body, "position", c.pos, 0.18)
		await _move.finished
		c.body.put(c.pos)
	if e.has("leap"):
		await _hop(dog, stood, 0.25)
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
		_let_go(d)
	await get_tree().create_timer(BEAT, false).timeout   # false: the pause card stops the dogs' side too


## A leader through the air: on a roof, or back from it.
func _hop(dog: Node3D, to: Vector3, seconds: float) -> void:
	var from := dog.position
	var top := maxf(from.y, to.y) + 2.0
	dog.look.feel.face_toward(to - from)
	dog.look.feel.state = "chase"
	_move = create_tween()
	_move.tween_method(func(u: float) -> void:
		dog.position = from.lerp(to, u) + Vector3.UP * (4.0 * u * (1.0 - u) * (top - (from.y + to.y) * 0.5)), 0.0, 1.0, seconds)
	await _move.finished
	dog.look.feel.state = ""
	Sound.play("land_dog", dog.position)


## A dog is at a cat that kept its jump. It gathers itself, then it springs: a jump between its spring and its teeth is clear of it,
## one before that is wasted. True when he jumped in time.
func _dodge(dog: Node3D, kind: String, c: Dictionary) -> bool:
	var gather: float = randf_range(CROUCH[kind][0], CROUCH[kind][1])
	_waits = true
	_leap_at = -1.0
	dog.look.feel.face_toward(c.pos - dog.position)
	dog.look.crouch(gather)
	hud.banner.set_banner("Wait", "", "", gather)
	await get_tree().create_timer(gather, false).timeout
	if not is_instance_valid(dog):                    # a new day began meanwhile
		_waits = false
		return false
	var sprang := _clock
	var early := _leap_at >= 0.0
	hud.banner.clear()
	if not early:
		hud.banner.set_banner("Now", "", "pounce")
		game.feel.flash(dog.look, SPRINGS)
		Sound.play("dog_notices", dog.position)
	dog.look.feel.act("bite")
	while _clock - sprang < SPRINGS and _leap_at < 0.0:
		await get_tree().process_frame
		if fight == null:
			break
	_waits = false
	hud.banner.clear()
	var ok := not early and _leap_at >= 0.0
	hud.banner.set_banner(("Clear! It is open" if fight == null or fight.side == "dogs" else "Clear!") if ok else ("Too early" if early else "Too late"), "", "", 0.6)
	if ok:
		c.body.look.feel.bump(0.22)
		Sound.play("again", null, 0)
	return ok


## A turn ends in the middle of a tile.
func _square(body: CharacterBody3D) -> void:
	var t := Grid.tile(body.position)
	var y: float = Collide.height_at(game.town, t.x + 0.5, t.y + 0.5, body.position.y + 0.5)
	if not is_nan(y) and absf(y - body.position.y) < 0.4:
		body.put(Grid.middle(t, y))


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
	elif dog.has_meta("post"):                    # it was called in over the walls, and there may be no lane back
		dog.position = dog.get_meta("post")
		dog.home_y = dog.position.y
		dog.go_home()
	elif d.get("gone", false):
		dog.go_home()
	dog.remove_meta("post")
	tags[dog].set_dog(d.n)
	tags[dog].set_aimed(false)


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
	if _move != null:
		_move.kill()                              # it never finishes, so the move that waits for it goes no further
	was_loud = old.loud
	busy = false
	_kept_round = old.round if how == "left" else 0
	for d: Dictionary in old.dogs:
		if d.state != "flat" and is_instance_valid(d.body):
			_let_go(d)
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
	for mark: MeshInstance3D in [_safe, _coral, _stand]:
		if mark != null:
			mark.visible = false
	_freeze_to(0.0, 0.35 if how != "" else 0.0)
	for c: Dictionary in old.cats:
		var body: CharacterBody3D = c.body
		body.look.set_kept(false)
		body.leash = Vector3.INF
		body.field = {}
		body.can_jump = true
		body.control = body == game.cat
	hand = game.cat
	me = tux
	_offered = ""
	hud.set_tag("")
	game.street.set_fight(false)
	hud.banner.clear()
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
