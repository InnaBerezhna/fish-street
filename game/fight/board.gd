extends Node
## The cats' side of a fight. The cat in hand runs and jumps with the street's own legs, up to REACH tiles from where its go began, and no time runs
## for the dogs. It lands on a dog, or a button claws, bats or yowls: one press does it at once, at the dog that is lit.
## This file knows where the cat may go, what each move would do from here, and how it is played. flow.gd owns the fight, the hits and the dogs' side.
##     board.lay()               # after every change: the ground of this go, and what each move can do
##     board.press("claw")       # does it
##     board.can["claw"]         # what it would do now, or {}

const Rules := preload("res://game/rules/rules.gd")
const M := preload("res://levels/metrics.gd")
const Grid := preload("res://game/fight/grid.gd")
const Collide := preload("res://levels/collide/collide.gd")

const REACH := 8.0               # [ASSUMPTION] tiles a cat runs on its turn: it was 6, and the owner called the board too small
const FAR := 6.0                 # [ASSUMPTION] the chip counts a Pounce on a dog this near: on the fish quay the nearest crates stand that far from the leader
const SLAM := 2.0                # the big tomcat's is a body slam at a dog this near
const PUSH := {"tux": 2, "tom": 6, "grey": 1}    # the heaviest thing each can bat (cats note)
const DASH := 22.0               # [ASSUMPTION] tiles a second: a Claw runs up to its dog by itself (the owner: "I never was able to use claw")
const WIND := 0.14               # the least time of that run, so that a second press can be meant
const SWIPE := 0.55 * 0.32       # a Claw connects when the kit's paw is right out: 0.55 of its 0.32 seconds (look/animals/animal.gd)
const FACING := 3.0              # tiles by which a dog that the cat faces counts as nearer: so the player picks the lit one
const DONE := 0.7                # [ASSUMPTION] seconds a cat with nothing left stands still on safe ground before its turn ends by itself

var flow: Node
var nodes := {}                  # the floors he may stand on now: a point of the graph -> its steps
var can := {}                    # a move -> {dog, dogs, out: the rules' preview, words, amount, opts} and for a Claw where it is struck from, or {}
var lit := {}                    # the dog the moves go to
var _graph: AStar3D
var _way := Vector3.ZERO         # the way he last ran
var _saw := []                   # what the chips were last counted for
var _rest := 0.0


# ---------------------------------------------------------------- where he stands

## The ground of the cat in hand: every floor it can get to from where its go began. It walks on no other tile, and a tile it gets to by a jump is its own too.
func lay() -> void:
	var me: Dictionary = flow.me
	_graph = flow.game.cats.steps(me.kind)
	nodes = Grid.nodes(_graph, _graph.get_closest_point(me.start), REACH)
	me.body.leash = me.start
	me.body.leash_r = REACH
	me.body.field = tiles()
	_rest = 0.0
	look()


func place(node: int) -> Vector3:
	var p := _graph.get_point_position(node)
	var y: float = Collide.height_at(flow.game.town, p.x, p.z, p.y + 0.5)
	return Vector3(p.x, p.y if is_nan(y) or absf(y - p.y) > 1.0 else y, p.z)


## {tile: height} of that ground. Where two floors lie over each other, the one nearer to where he began.
func tiles() -> Dictionary:
	var out := {}
	var y: float = flow.me.start.y
	for a: int in nodes:
		var p := place(a)
		var t := Grid.tile(p)
		if not out.has(t) or absf(p.y - y) < absf(float(out[t]) - y):
			out[t] = p.y
	return out


## Another animal of the fight stands there.
func taken(p: Vector3, but := {}) -> bool:
	return (flow.fight.standing_cats() + flow.fight.active()).any(func(a: Dictionary) -> bool:
		return not is_same(a, but) and Rules.flat_dist(a.body.position, p) < 0.7 and absf(a.body.position.y - p.y) < 1.2)


## The nearest free floor to a place, for a cat that comes down there.
func free_near(p: Vector3, who: Dictionary) -> Vector3:
	var graph: AStar3D = flow.game.cats.steps(who.kind)
	var best := Vector3.INF
	for a: int in Grid.nodes(graph, graph.get_closest_point(p), 3.0):
		var q := graph.get_point_position(a)
		if q.distance_to(p) < best.distance_to(p) and not taken(q, who):
			best = q
	if best == Vector3.INF:
		return p
	var y: float = Collide.height_at(flow.game.town, best.x, best.z, best.y + 0.5)
	return Vector3(best.x, best.y if is_nan(y) or absf(y - best.y) > 1.0 else y, best.z)


# ---------------------------------------------------------------- what he could do

## The lit dog, and what each move would do from here.
func look() -> void:
	var me: Dictionary = flow.me
	var body: CharacterBody3D = me.body
	me.pos = body.position
	var near := _foes(INF)
	lit = near[0] if not near.is_empty() else {}
	if body.aim() != null and flow.facts.has(body.aim()):      # in the air: the dog this fall is going to
		lit = flow.know(body.aim())
	can = {"pounce": _pounce(), "claw": _claw(), "bat": _bat(), "yowl": _yowl()}
	flow.show_board()


func why(which: String) -> String:
	var me: Dictionary = flow.me
	if not can[which].is_empty():
		return ""
	if not flow.fight.can(me, "jump" if which == "pounce" else "paw"):
		return "Pounce used" if which == "pounce" else "paw move used"
	if lit.is_empty():
		return "no dog in the fight"
	match which:
		"pounce":
			if me.kind == "tom":
				return "come within 2 tiles"
			return "under a roof" if me.body.roofed(lit.body, _top()) else "come nearer"
		"claw": return "too far"
		"bat": return "no pot or can beside" if _thing() == null else "no dog that way"
	return "no dog hears it"


func _aim(which: String, d: Dictionary, amount: int, opts := {}, from := Vector3.INF) -> Dictionary:
	var who: Dictionary = flow.me if from == Vector3.INF else flow.me.merged({"pos": from}, true)
	var out: Dictionary = flow.forecast(d, which, amount, opts.merged({"tag": who.tag}), who)
	return {"dogs": [d], "dog": d, "out": out, "words": flow.would(d, which, out), "amount": amount, "opts": opts, "from": who.pos}


## The top of a full jump from where he stands, or of the fall he is in.
func _top() -> float:
	var body: CharacterBody3D = flow.me.body
	return body.position.y + body.jump_h if body.is_on_floor() else body.top


## A Pounce is a fall on a dog: he jumps himself, and landed() in flow.gd counts it. The big tomcat does not jump, he slams.
func _pounce() -> Dictionary:
	var me: Dictionary = flow.me
	if not flow.fight.can(me, "jump") or lit.is_empty() or Rules.flat_dist(me.pos, lit.pos) > (SLAM if me.kind == "tom" else FAR):
		return {}
	var ground: float = lit.body.home_y
	if me.kind == "tom":
		return _aim("pounce", lit, Rules.move_amount(me, "pounce", {"ground": ground}))
	if me.body.roofed(lit.body, _top()) or _top() - ground < M.STOMP_MIN:
		return {}
	var street: bool = (me.pos.y if me.body.is_on_floor() else me.body._launch) - ground < M.STOMP_MIN
	return _aim("pounce", lit, Rules.move_amount(me, "pounce", {"ground": ground, "top": _top(), "street": street}), {"street": street})


## A Claw is at the lit dog, however far off on his ground: he runs up to it by himself, to the free place beside it that is nearest to him. So a cat that
## stands behind the dog hits it from behind.
func _claw() -> Dictionary:
	var me: Dictionary = flow.me
	if not flow.fight.can(me, "paw"):
		return {}
	for d: Dictionary in ([lit] if not lit.is_empty() else []) + _foes(REACH * 2.0):
		if me.body.is_on_floor() and Rules.claw_reaches(me, d):
			return _aim("claw", d, Rules.move_amount(me, "claw"))
		var from := -1
		for a: int in nodes:
			var p := _graph.get_point_position(a)
			if Rules.flat_dist(p, d.pos) <= Rules.PAW and Rules.claw_reaches(me.merged({"pos": p}, true), d) \
					and (from < 0 or p.distance_to(me.pos) < _graph.get_point_position(from).distance_to(me.pos)) and not taken(p, me):
				from = a
		if from >= 0:
			return _aim("claw", d, Rules.move_amount(me, "claw"), {}, place(from)).merged({"run": place(from)})
	return {}


func _thing() -> Node3D:
	return flow.game.things.near(flow.me.body.position, PUSH[flow.me.kind] + (flow.push_more if flow.me.kind == "tux" else 0))


func _bat() -> Dictionary:
	var me: Dictionary = flow.me
	var thing := _thing()
	if thing == null or not flow.fight.can(me, "paw"):
		return {}
	var way: Vector3 = Rules._flat_dir(me.pos, thing.position)
	var pre: Dictionary = flow.game.things.preview(thing, way, flow.game.cat.dogs, me.kind == "tom")
	if pre.dog == null or not Rules._has(flow.fight.active(), flow.know(pre.dog)):
		return {}
	return _aim("bat", flow.know(pre.dog), pre.amount + int(me.push)).merged({"thing": thing, "way": way})


## A Yowl is at everyone who hears it, the grey cat's bell at the one nearest dog.
func _yowl() -> Dictionary:
	var me: Dictionary = flow.me
	if not flow.fight.can(me, "paw"):
		return {}
	var near := _foes(Rules.YOWL_FAR[me.kind])
	if me.kind == "grey":
		var one: Dictionary = flow.fight.bell_dog(me)
		near = [one] if not one.is_empty() else []
	if near.is_empty():
		return {}
	var a := _aim("yowl", near[0], Rules.move_amount(me, "yowl"))
	a.dogs = near
	if me.kind == "grey":
		a.words = "the %s follows her" % near[0].kind
	elif near.size() > 1:
		a.words = "%d dogs: %s" % [near.size(), a.words]
	return a


## The dogs of the fight within `far`, the nearest first. One he faces counts as nearer.
func _foes(far: float) -> Array:
	var at: Vector3 = flow.me.body.position
	var off := func(d: Dictionary) -> float: return Rules.flat_dist(at, d.pos) - FACING * Rules._flat_dir(at, d.pos).dot(_way)
	var out: Array = flow.fight.active().filter(func(d: Dictionary) -> bool: return Rules.flat_dist(at, d.pos) <= far)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return off.call(a) < off.call(b))
	return out


# ---------------------------------------------------------------- the player's go

func _process(dt: float) -> void:
	if flow.fight == null or flow.busy or get_tree().paused:
		_rest = 0.0
		_saw = []
		return
	var body: CharacterBody3D = flow.me.body
	if body.wish() != Vector3.ZERO:
		_way = body.wish()
	body.can_jump = flow.me.kind != "tom" or can.pounce.is_empty()      # his Pounce is on the jump button, and a hop up a step when no dog is near
	var sees := [Grid.tile(body.position), roundi(body.position.y * 2.0), body.is_on_floor(), _way.round(), body.aim()]
	if sees != _saw:
		_saw = sees
		look()
	var spent: bool = not flow.fight.can(flow.me, "jump") and not flow.fight.can(flow.me, "paw")
	var still: bool = body.is_on_floor() and Vector2(body.velocity.x, body.velocity.z).length() < 0.3
	_rest = _rest + dt if spent and still and not flow._bitten_here(body.position) and not flow.fight.pile_offered() else 0.0
	if _rest >= DONE:
		flow._end_turn()


## A move's button. The jump is the cat's own: only the big tomcat's slam comes through here.
func press(which: String) -> void:
	if flow.fight == null or flow.busy or (which == "pounce" and flow.me.kind != "tom"):
		return
	look()
	if can[which].is_empty():
		if which != "pounce":
			flow.hud.chips.refuse(which)
		return
	_do(which, can[which])


## The hit that opens a fight: he came from the street with it.
func first(which: String, dog: Dictionary) -> void:
	lit = dog
	can.claw = _claw()
	can.yowl = _yowl()
	if not can[which].is_empty():
		await _do(which, can[which])


func _do(which: String, a: Dictionary) -> void:
	var fight: Rules.Fight = flow.fight
	var me: Dictionary = flow.me
	if not fight.spend(me, "jump" if which == "pounce" else "paw"):
		return
	flow.busy = true
	flow.still(me.body, true)
	match which:
		"claw", "pounce": await _strike(which, a, fight)
		"yowl": await _voice(fight)
		"bat": await _throw(a, fight)
	if flow.fight != fight:                            # it was closed meanwhile: a new morning, or the hit that ended it
		return
	flow.after()


## He runs up and strikes. The same button again as it lands is worth 1 more.
func _strike(which: String, a: Dictionary, fight: Rules.Fight) -> void:
	var me: Dictionary = flow.me
	var body: CharacterBody3D = me.body
	var d: Dictionary = a.dog
	var run := WIND
	if a.has("run"):
		run = maxf(WIND, Rules.flat_dist(body.position, a.run) / DASH)
		flow.fly(body, a.run, run, 0.05 + maxf(0.0, a.run.y - body.position.y) * 0.4)
		me.pos = a.run
	flow.wind(which, d.body, run + SWIPE)
	var dir: Vector3 = Rules._flat_dir(body.position, d.pos)
	await flow.wait(run)
	if flow.fight != fight:
		return
	body.look.feel.face_toward(dir)
	body.look.feel.act("claw")
	await flow.wait(SWIPE)
	if flow.fight != fight:
		return
	var out := fight.strike(me, d, which, a.amount, {"timed": flow.timed()})
	if which == "claw":
		flow.push(d, dir)
	flow.show_hit(d.body, out, which)


func _voice(fight: Rules.Fight) -> void:
	var me: Dictionary = flow.me
	me.body.look.feel.act("yowl")
	Sound.play("yowl", me.body.position)
	flow.game.pack.noise(me.body.position, M.HEAR_YOWL)
	await flow.wait(0.25)
	if flow.fight != fight:
		return
	for hit: Dictionary in fight.yowl(me):
		flow.show_hit(hit.dog.body, hit, "yowl")
		hit.dog.body.look.feel.bump(-0.25)             # every dog that hears it starts, a leader too


func _throw(a: Dictionary, fight: Rules.Fight) -> void:
	flow.me.body.look.feel.act("bat")
	Sound.play("bat", flow.me.body.position)
	flow.wind("bat", null, 0.0)
	await flow.bat(a.thing, a.way, fight)
