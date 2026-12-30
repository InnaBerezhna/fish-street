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

const THROWN := {"terrier": 6.0, "hound": 9.0, "leader": 11.0}     # movement rule 15
const THROWN_TIMED := 2.0
const CLAW_PUSH := 1.5
const PUSH := 2                  # Tux's Push at the start (cats note)
const TIMED_PRESS := 0.12        # fight rule 12
const UP_AGAIN := 3.0            # a dog left on its back when a fight ends gets up after this long
const STARTS := {"ambush": "Ambush", "faceoff": "Face-off", "caught": "Caught"}

signal ended(how: String)        # "won" | "lost" | "left"
signal hearts_changed
signal dog_flat(dog: Node3D)     # a dog went flat, in the street or in a fight

var game: Node3D                 # the main scene: cam, cat, pack, town, street, labels
var hud: Ui.Hud
var fight: Rules.Fight           # null in the street
var tux := {}                    # the rules' Tux; his hearts last the whole morning
var facts := {}                  # a dog's body -> the rules' dog
var tags := {}                   # a dog's body -> its number tag
var learned := {}                # kind -> {move: "weak" | "shrug" | "none"}; kept through every death
var busy := false                # the dogs' side is playing: no button is read

var _marks := {}                 # a dog's body -> its shown move on the ground
var _ring: MeshInstance3D
var _pounce: Ui.PounceChip
var _air_spent := false          # this time in the air already cost the jump
var _kept_round := 0             # hole 2: a fight left and begun again keeps its count of rounds
var _stats := {"turns": 0, "biggest": 0, "chain": 0, "run": 0, "lost": 0}
var _chips := {}                 # what each chip last showed, so it is redrawn only on a change
var _aimed: Node3D
var _bat_spent := false          # the thing in the air was batted in a fight and has cost the paw move
var _bat_press := -1000          # when Bat was last pressed with a thing in the air, for the timed press
var _flying := 0                 # batted things still on their way


func _ready() -> void:
	hud = Ui.Hud.new()
	hud.visible = false
	hud.turn.loud_steps = true
	game.labels.add_child(hud)
	_pounce = Ui.PounceChip.new()
	_pounce.visible = false
	game.labels.add_child(_pounce)
	game.cat.landed_on.connect(landed)
	game.cat.jumped.connect(_on_jumped)
	game.cat.touched.connect(func(_fallen: float) -> void: _air_spent = false)


## A new morning: every dog stands again and Tux has his hearts.
func morning() -> void:
	_close()
	tux = Rules.new_cat("tux")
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
			o.merge({"weak": game.stage.leader.get("weak", ""), "shrug": game.stage.leader.get("shrug", "")})
		facts[dog] = Rules.new_dog(dog.kind, o)
		var tag := Ui.DogTag.new()
		game.labels.add_child(tag)
		tag.set_dog(dog.n)
		tag.pin(game.cam, dog, Vector3(0, 1.7, 0))
		tags[dog] = tag
	return facts[dog]


func _sync() -> void:
	tux.pos = game.cat.position
	for dog: Node3D in facts:
		facts[dog].pos = dog.position
		# [ASSUMPTION] A dog still in its "!" has not noticed yet: a falling cat is smelled in its last tenth of a second, and that would end every ambush.
		facts[dog].noticed = dog.has_noticed and dog.mind != "alert"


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
	var amount := Rules.move_amount(tux, "pounce", {"ground": dog.home_y, "top": top, "street": street})
	var opts := {"timed": timed, "street": street}
	if fight == null:
		var start := Rules.start_of(d, _near(dog.position, M.JOIN_R), "pounce")
		opts["ambush"] = start == "ambush"
		if Rules.preview(d, "pounce", amount, opts).result == "flat":
			_show(dog, Rules.apply(d, "pounce", amount, opts), "pounce", timed)      # the stomp: nothing stops
			return
		_open(dog, start)
	if not _air_spent and not fight.spend(tux, "jump"):
		hud.chips.refuse("pounce")
		return
	_air_spent = false
	_show(dog, fight.strike(tux, d, "pounce", amount, opts), "pounce", timed)
	_after()


## Claw, Bat or Yowl, in the street or in a fight.
func paw(move: String) -> void:
	if busy or game.cat.carry or not game.cat.control:
		return
	_sync()
	var cat: CharacterBody3D = game.cat
	if move == "claw":
		var near := _near(cat.position, M.CLAW_REACH).filter(func(d: Dictionary) -> bool: return absf(d.pos.y - cat.position.y) < 1.0)
		cat.look.feel.act("claw")
		if near.is_empty():
			if fight != null:
				hud.chips.refuse("claw")
			return
		var d: Dictionary = near[0]
		if fight == null:
			_open(d.body, "faceoff")             # rule 3: a Claw never makes an ambush
		if not fight.spend(tux, "paw"):
			hud.chips.refuse("claw")
			return
		var out := fight.strike(tux, d, "claw", Rules.move_amount(tux, "claw"), {"timed": false})
		_push(d, Rules._flat_dir(cat.position, d.pos), CLAW_PUSH)
		_show(d.body, out, "claw")
		_after()
	elif move == "yowl":
		cat.look.feel.act("yowl")
		Sound.play("yowl", cat.position)
		game.pack.noise(cat.position, M.HEAR_YOWL)
		var near := _near(cat.position, M.YOWL_R)
		if near.is_empty():
			return                               # a meow in the street: dogs come to it
		if fight == null:
			_open(near[0].body, "faceoff")       # rule 3: a Yowl never makes an ambush
		if not fight.spend(tux, "paw"):
			hud.chips.refuse("yowl")
			return
		for hit: Dictionary in fight.yowl(tux):
			var body: Node3D = hit.dog.body
			body.look.feel.heading = atan2(-(cat.position.z - body.position.z), cat.position.x - body.position.x)
			_show(body, hit, "yowl")
		_after()
	elif move == "bat":
		if _flying > 0:
			_bat_press = Time.get_ticks_msec()   # rule 12: pressed again as the thing strikes
			return
		var thing: Node3D = game.things.near(cat.position, PUSH)
		if thing == null or (fight != null and not fight.spend(tux, "paw")):
			if fight != null:
				hud.chips.refuse("bat")
			return
		_bat_spent = fight != null
		_flying += 1
		cat.look.feel.act("bat")
		Sound.play("bat", cat.position)
		game.things.bat(thing, _bat_dir(thing), cat.dogs)


## A thing is batted away from the cat.
func _bat_dir(thing: Node3D) -> Vector3:
	return Rules._flat_dir(game.cat.position, thing.position)


## A batted thing struck a dog (the things' signal). It never makes an ambush (rule 3).
func struck(_thing: Node3D, dog: Node3D, amount: int, _fell: bool) -> void:
	_flying = maxi(0, _flying - 1)
	if busy or not facts.has(dog):
		return
	_sync()
	var d := know(dog)
	var opts := {"timed": Time.get_ticks_msec() - _bat_press <= int(TIMED_PRESS * 1000.0)}
	if fight == null:
		if Rules.preview(d, "bat", amount, opts).result == "flat":
			_show(dog, Rules.apply(d, "bat", amount, opts), "bat")
			return
		_open(dog, "faceoff")
	if not _bat_spent:
		fight.spend(tux, "paw")
	_bat_spent = false
	_show(dog, fight.strike(tux, d, "bat", amount, opts), "bat")
	_after()


## A batted thing came to rest and hit nobody: a crash the dogs come to.
func crashed(where: Vector3) -> void:
	_flying = maxi(0, _flying - 1)
	_bat_spent = false
	Sound.play("thing_lands_crate", where)
	game.pack.noise(where, M.HEAR_CRASH)


## A dog bit Tux in the street (the pack's signal). It starts a fight as Caught.
func bitten(dog: Node3D) -> void:
	if fight != null or tux.is_empty():
		return
	tux.hearts -= 1
	_hurt()
	if tux.hearts <= 0:
		ended.emit("lost")
		return
	_sync()
	_open(dog, "caught")


func _hurt() -> void:
	_stats.lost += 1
	Fx.hurt(game, game.cat.position)
	game.cat.look.feel.act("hurt")
	game.cat.look.flash(0.15)
	Sound.play("bite", game.cat.position)
	hearts_changed.emit()
	_stop(0.12)


## What a hit looks like, and what it leaves the dog as.
func _show(dog: Node3D, out: Dictionary, move: String, timed := false) -> void:
	var d: Dictionary = facts[dog]
	var h := Ui.HitNumber.new()
	game.labels.add_child(h)
	h.set_hit(out.dealt)
	h.pin(game.cam, dog, Vector3(0, 2.4, 0))
	Fx.hit(game, dog.position, out.result != "hit")
	dog.look.flash(0.12)
	Sound.play("land_dog" if move == "pounce" else move, dog.position, out.dealt)
	_stats.biggest = maxi(_stats.biggest, out.dealt)
	_stats.run = _stats.run + 1 if out.again else 0
	_stats.chain = maxi(_stats.chain, _stats.run)
	if out.dealt > 0:
		learned.get_or_add(d.kind, {})[move] = "weak" if out.weak else ("shrug" if out.shrugged else "none")
	_pose(d)
	if move == "pounce" and out.result in ["flat", "back"]:
		game.cat.throw(THROWN.get(d.kind, M.THROWN) + (THROWN_TIMED if timed else 0.0), dog)
	if out.result in ["flat", "back"]:
		Sound.play("dog_flat" if out.result == "flat" else "dog_on_back", dog.position)
	if fight != null and out.again:
		hud.banner.set_banner("Again", "", "", 0.6)
		Sound.play("again", null, mini(_stats.run - 1, 2))
		Music.again(_stats.run)
	_stop(0.06 if out.result == "hit" else 0.12)


## Makes a dog's body and tag show what the rules say of it.
func _pose(d: Dictionary) -> void:
	var dog: Node3D = d.body
	if _marks.has(dog):
		_marks[dog].visible = d.state == "up"         # a dog that is down does not do its shown move
	if d.state == "flat":
		if dog.down != "flat":
			dog_flat.emit(dog)
		dog.set_down("flat")
		dog.collision_layer = 0
		game.cat.dogs.erase(dog)
		tags[dog].set_shown(false)
		return
	if dog.down != ("back" if d.state == "back" else ""):
		dog.set_down("back" if d.state == "back" else "")
	var plan: Dictionary = d.plan if fight != null and d.state == "up" else {}
	tags[dog].set_dog(d.n, plan.get("word", "gets up" if fight != null and d.state == "back" else ""), _marks_words(d) if fight != null else "")


func _marks_words(d: Dictionary) -> String:
	var known: Dictionary = learned.get(d.kind, {})
	for move: String in known:
		if known[move] == "weak":
			return "weak to " + move.to_upper()
	for move: String in known:
		if known[move] == "shrug":
			return "shrugs " + move.capitalize()
	return "weak to ?"


## A Claw pushes a dog. A fall of 2 tiles or more puts it on its back, the sea flattens it, a leader stops at the edge.
func _push(d: Dictionary, dir: Vector3, far: float) -> void:
	var dog: CharacterBody3D = d.body
	var from := dog.position
	dog.move_and_collide(dir * far)
	var y: float = Collide.height_at(game.town, dog.position.x, dog.position.z, from.y + 0.5)
	if (is_nan(y) or from.y - y >= 2.0) and d.kind == "leader":
		dog.position = from
		return
	if is_nan(y):
		Fx.splash(game, dog.position)
		fight.knock(tux, d, true)
		dog.visible = false
	else:
		dog.position.y = y
		if from.y - y >= 2.0:
			fight.knock(tux, d)
	dog.home_y = dog.position.y
	d.pos = dog.position


# ---------------------------------------------------------------- the fight

func _open(dog: Node3D, start: String) -> void:
	var dogs := _near(dog.position, M.JOIN_R)
	if not dogs.has(facts[dog]):
		dogs.push_front(facts[dog])
	fight = Rules.Fight.new([tux], dogs, start)
	fight.round = _kept_round
	_stats = {"turns": 0, "biggest": 0, "chain": 0, "run": 0, "lost": 0}
	_air_spent = false
	Look.set_freeze(1.0)
	game.cat.look.set_kept(true)
	game.street.set_fight(true)
	hud.visible = true
	hud.card.visible = false
	hud.banner.set_banner(STARTS[start])
	hud.cut_in("tux")
	Music.set_state("fight")
	_stop(0.12)
	_cats_side()


func _cats_side() -> void:
	_sync()
	var shown: Array = fight.begin_cats_side()
	_stats.turns += 1
	_clear_marks()
	for d: Dictionary in fight.dogs:
		d.body.frozen = true                      # a dog that joined is the fight's from now on
		d.body.look.set_kept(true)
		_pose(d)
	for p: Dictionary in shown:
		var mark: MeshInstance3D
		if p.shape == "line":
			mark = Marks.charge(game, M.CHARGE_LEN)
			mark.rotation.y = atan2(-p.dir.z, p.dir.x)        # a mark points along +x
		else:
			mark = Marks.bite(game, p.reach)
		mark.position = p.from + Vector3.UP * 0.06
		_marks[p.dog.body] = mark
	if fight.loud and fight.round == Rules.LOUD_ROUND:
		hud.banner.set_banner("Loud")
	hud.turn.set_turn("Tux", true, fight.round)
	hud.set_end_turn("")
	busy = false
	game.cat.control = true
	_turn_ring()


## The ring Tux may walk in: 6 tiles from where his go began, and it moves with an Again.
func _turn_ring() -> void:
	var at: Vector3 = tux.start
	var y: float = Collide.height_at(game.town, at.x, at.z, at.y + 0.5)
	game.cat.leash = at
	game.cat.leash_r = M.TURN_RANGE
	_ring = Marks.reach(game, M.TURN_RANGE, _ring)
	_ring.visible = true
	_ring.position = Vector3(at.x, (at.y if is_nan(y) else y) + 0.05, at.z)


## After every hit in a fight: the ring follows an Again, and the fight may be over.
func _after() -> void:
	if fight == null:
		return
	_turn_ring()
	for d: Dictionary in fight.dogs:                  # what was learned shows on every dog of that kind
		_pose(d)
	if fight.over() != "":
		_close(fight.over())
	elif fight.pile_offered():
		hud.banner.set_banner("Pile-on", "", "pile")


## Where the camera looks in a fight: every animal in it comes first, and 15 percent closer when they still fit.
func frame() -> Dictionary:
	if fight == null:
		return {}
	var lo: Vector3 = game.cat.position
	var hi := lo
	for d: Dictionary in fight.active():
		lo = lo.min(d.body.position)
		hi = hi.max(d.body.position)
	var wide := maxf(hi.x - lo.x, (hi.z - lo.z) * 1.8) + 6.0
	return {"at": (lo + hi) * 0.5, "zoom": clampf(wide / M.SCREEN_W, 1.0 / 1.15, 1.4)}      # Look.aim's zoom is the camera's distance


func _on_jumped() -> void:
	if fight != null and fight.spend(tux, "jump"):
		_air_spent = true


func _process(_dt: float) -> void:
	_aim_label()
	for move: String in ["claw", "bat", "yowl"]:
		if Input.is_action_just_pressed(move):
			paw(move)
	hud.chips.visible = fight != null and not busy          # the dogs' side offers the cat nothing
	if fight == null or busy:
		_pounce.visible = false
		return
	_sync()
	var cat: CharacterBody3D = game.cat
	cat.can_jump = fight.can(tux, "jump")
	var near := _near(cat.position, 30.0).filter(func(d: Dictionary) -> bool: return fight.dogs.has(d))
	var aim: Dictionary = facts[cat.aim()] if cat.aim() != null and facts.has(cat.aim()) else (near[0] if not near.is_empty() else {})
	var paw_ok: bool = fight.can(tux, "paw")
	var up := not cat.is_on_floor()
	var claw: Dictionary = {}
	if not aim.is_empty() and Rules.flat_dist(cat.position, aim.pos) <= M.CLAW_REACH and absf(aim.pos.y - cat.position.y) < 1.0:
		claw = aim
	_chip("pounce", _pounce_words(aim), (cat.can_jump or up) and not aim.is_empty(), up or claw.is_empty())
	_chip("claw", Rules.preview(claw, "claw", Rules.move_amount(tux, "claw"), {"tag": tux.tag}).words if not claw.is_empty() else "", paw_ok and not claw.is_empty(), not up and not claw.is_empty())
	var in_yowl: bool = not aim.is_empty() and Rules.flat_dist(cat.position, aim.pos) <= M.YOWL_R
	_chip("yowl", Rules.preview(aim, "yowl", Rules.move_amount(tux, "yowl")).words if in_yowl else "", paw_ok and in_yowl, false)
	var thing: Node3D = game.things.near(cat.position, PUSH) if _flying == 0 else null
	var words := ""
	if thing != null:
		var pre: Dictionary = game.things.preview(thing, _bat_dir(thing), cat.dogs)
		words = Rules.preview(facts[pre.dog], "bat", pre.amount).words if pre.dog != null and facts.has(pre.dog) else "no dog that way"
	_chip("bat", words, paw_ok and thing != null, false)
	var aim_body: Node3D = aim.get("body")
	if aim_body != _aimed:
		if is_instance_valid(_aimed) and tags.has(_aimed):
			tags[_aimed].set_aimed(false)
		_aimed = aim_body
		if aim_body != null:
			tags[aim_body].set_aimed(true)
	if Input.is_action_just_pressed("pile") or (Input.is_action_pressed("tag") and Input.is_action_pressed("end_turn")):
		_pile()
	elif Input.is_action_just_pressed("end_turn"):
		_end_turn()


## What a Pounce on this dog would do from where Tux is now: a full jump adds 3 to where he stands.
func _pounce_words(d: Dictionary) -> String:
	if d.is_empty():
		return ""
	var cat: CharacterBody3D = game.cat
	var floored := cat.is_on_floor()
	var street: bool = floored and cat.position.y - d.body.home_y < M.STOMP_MIN
	var top: float = cat.position.y + M.JUMP_H if floored else cat.top
	return Rules.preview(d, "pounce", Rules.move_amount(tux, "pounce", {"ground": d.body.home_y, "top": top, "street": street}), {"street": street, "tag": tux.get("tag", 0)}).words


func _chip(move: String, words: String, usable: bool, hot: bool) -> void:
	var now := [words, usable, hot]
	if _chips.get(move) != now:
		_chips[move] = now
		hud.chips.set_chip(move, words, usable, hot)


## In the air over a dog, in the street or in a fight: what this fall will do to it.
func _aim_label() -> void:
	var cat: CharacterBody3D = game.cat
	var dog: Node3D = cat.aim()
	if dog == null or not facts.has(dog) or cat.is_on_floor() or busy:
		_pounce.visible = false
		return
	var d: Dictionary = facts[dog]
	var street: bool = cat._launch - dog.home_y < M.STOMP_MIN
	var out := Rules.preview(d, "pounce", Rules.move_amount(tux, "pounce", {"ground": dog.home_y, "top": cat.top, "street": street}), {"street": street})
	_pounce.set_pounce(out.dealt, d.n, {"flat": "flat", "back": "on its back"}.get(out.result, "not enough"))
	_pounce.pin(game.cam, dog, Vector3(0, 0.4, 0))
	_pounce.visible = true


func _pile() -> void:
	if busy or not fight.pile_offered():
		return
	_sync()
	hud.banner.clear()
	hud.banner.set_banner("Pile-on", "", "", 0.8)
	hud.cut_in("tux")
	for e: Dictionary in fight.pile_on():
		if e.word == "pile-on":
			_show(e.dog.body, {"dealt": e.dealt, "result": e.result, "again": false, "weak": false, "shrugged": false}, "pounce")
	_dogs_side([])


func _end_turn() -> void:
	if busy:
		return
	busy = true
	game.cat.control = false
	while not game.cat.is_on_floor():             # a cat in the air finishes its fall first
		await get_tree().physics_frame
	if fight == null:
		return
	_sync()
	fight.end_turn(tux)
	_dogs_side(fight.end_cats_side(_geo()))


func _dogs_side(events: Array) -> void:
	busy = true
	game.cat.control = false
	hud.banner.clear()
	_ring.visible = false
	hud.turn.set_turn("Dogs", false, fight.round)
	Music.chain_ended()
	var was: int = tux.hearts
	events.append_array(fight.dogs_side(_geo()))
	for e: Dictionary in events:
		await _play(e)
		if fight == null:
			return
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
	var to: Vector3 = e.get("to", dog.position)
	var y: float = Collide.height_at(game.town, to.x, to.z, dog.position.y + 0.5)
	to.y = dog.position.y if is_nan(y) else y
	if e.get("got_up", false):
		dog.set_down("")
	if Rules.flat_dist(to, dog.position) > 0.05:
		dog.look.feel.heading = atan2(-(to.z - dog.position.z), to.x - dog.position.x)
		dog.look.feel.state = "charge" if e.word == "charge" else "chase"
		var t := create_tween()
		t.tween_property(dog, "position", to, clampf(Rules.flat_dist(to, dog.position) / 14.0, 0.12, 0.45))
		await t.finished
		dog.home_y = dog.position.y
		dog.look.feel.state = ""
	for c: Dictionary in e.get("bit", []):
		dog.look.feel.act("bite")
		_hurt()
	for c: Dictionary in e.get("dodged", []) + e.get("shaken", []):
		var t := create_tween()
		t.tween_property(game.cat, "position", c.pos, 0.18)
		await t.finished
		game.cat.put(c.pos)
	for k: Dictionary in e.get("knocked", []):
		Fx.hit(game, k.body.position, true)
	if d.state == "flat" and e.word == "falls in the sea":
		Fx.splash(game, dog.position)
		dog.visible = false
	_pose(d)
	for k: Dictionary in e.get("knocked", []):
		_pose(k)
	if e.get("gave_up", false):
		_let_go(d)
	await get_tree().create_timer(0.3).timeout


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
			return {} if hit.is_empty() else {"at": Rules.flat_dist(from, hit.position), "what": "wall"},
		"reach": func(d: Dictionary, c: Dictionary) -> bool: return wall.call(d.pos, c.pos).is_empty(),
		"others": func(pos: Vector3, radius: float) -> Array:
			return _near(pos, radius).filter(func(d: Dictionary) -> bool: return not fight.dogs.has(d)),
		"kitten": func(_d: Dictionary) -> bool: return false,       # no kitten in the game yet
	}


## A dog leaves the fight standing: it is the street's again.
func _let_go(d: Dictionary) -> void:
	var dog: Node3D = d.body
	dog.look.set_kept(false)
	dog.frozen = false
	if d.state == "back":
		get_tree().create_timer(UP_AGAIN).timeout.connect(func() -> void:
			if is_instance_valid(dog) and d.state == "back" and fight == null:
				d.state = "up"
				dog.set_down(""))
	elif d.get("gone", false):
		dog.go_home()
	tags[dog].set_dog(d.n)
	tags[dog].set_aimed(false)


func _clear_marks() -> void:
	for m: Node in _marks.values():
		m.queue_free()
	_marks.clear()


func _close(how := "") -> void:
	if fight == null:
		return
	var old := fight
	fight = null
	busy = false
	_kept_round = old.round if how == "left" else 0
	for d: Dictionary in old.dogs:
		if d.state != "flat" and is_instance_valid(d.body):
			_let_go(d)
	_clear_marks()
	_chips.clear()
	_aimed = null
	if _ring != null:
		_ring.visible = false
	Look.set_freeze(0.0)
	game.cat.look.set_kept(false)
	game.cat.leash = Vector3.INF
	game.cat.can_jump = true
	game.cat.control = true
	game.street.set_fight(false)
	hud.banner.clear()
	Music.set_state("morning")
	if how == "won":
		hud.card.set_result(_stats.turns, _stats.biggest, _stats.chain, _stats.lost)
		get_tree().create_timer(2.6).timeout.connect(func() -> void:
			if fight == null:
				hud.visible = false)
	else:
		hud.visible = false
	if how != "":
		ended.emit(how)


## The hit-stop: the world holds for a blink. It never blocks input.
func _stop(seconds: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = 1.0
