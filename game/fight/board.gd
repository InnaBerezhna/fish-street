extends Node
## The cats' side of a fight, played as on a board: the cat in hand stands on a tile, and a direction takes it one tile on. A move button aims
## first (at whom, how hard, where the cat lands), and pressed again it does it. Nothing moves and no time runs while the player thinks.
## This file knows where the cat stands, what each move could hit from there, and how it is played. flow.gd owns the fight, the hits and the dogs' side.
##     board.lay()               # after every change: where the cat may go, and what each move can do from here
##     board.go(Vector2i.LEFT)   # one tile
##     board.press("claw")       # aim; the same again does it; another move aims that one
##     board.back()              # no move after all

const Rules := preload("res://game/rules/rules.gd")
const M := preload("res://levels/metrics.gd")
const Grid := preload("res://game/fight/grid.gd")
const Marks := preload("res://look/marks/marks.gd")
const Collide := preload("res://levels/collide/collide.gd")

const REACH := 8.0               # [ASSUMPTION] tiles a cat walks on its turn: it was 6, and the owner called the board too small
const FAR := 6.0                 # [ASSUMPTION] a Pounce flies this many tiles: on the fish quay the nearest crates stand that far from the leader
const SLAM := 2.0                # the big tomcat's is a body slam at a dog this near
const FALLS_TO := 3.0            # no cat pounces on a dog that stands higher over it than a full jump
const PUSH := {"tux": 2, "tom": 6, "grey": 1}    # the heaviest thing each can bat (cats note)
const HOLD := [0.22, 0.1]        # seconds a held direction waits: before the second tile, and before each one after it
const HOP := 0.1                 # from tile to tile
const WIND := 0.4                # [ASSUMPTION] seconds from the press to the hit: the ring closes on the dog, and a press as it shuts is the timed one
const SWIPE := 0.55 * 0.32       # a Claw connects when the kit's paw is right out: 0.55 of its 0.32 seconds (look/animals/animal.gd)
const DIRS := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var flow: Node
var nodes := {}                  # the floors he may stand on now: a point of the graph -> its steps
var here := -1                   # the one he stands on
var can := {}                    # a move -> what it could hit from here, a list of aims
var move := ""                   # the move the player is aiming, or "" while he walks
var at := 0                      # the aim that shows, of can[move]
var _graph: AStar3D
var _held := Vector2i.ZERO
var _wait := 0.0
var _land: MeshInstance3D        # where the cat comes down
var _way: MeshInstance3D         # and the way it flies


func aim() -> Dictionary:
	return can[move][at] if move != "" else {}


# ---------------------------------------------------------------- where he stands

## The board for the cat in hand: every floor it can get to. One that has acted stands where it is.
func lay() -> void:
	move = ""
	var me: Dictionary = flow.me
	_graph = flow.game.cats.steps(me.kind)
	here = _graph.get_closest_point(me.body.position)
	nodes = {here: 0.0} if me.planted else Grid.nodes(_graph, _graph.get_closest_point(me.start), REACH)
	look()


func place(node: int) -> Vector3:
	var p := _graph.get_point_position(node)
	var y: float = Collide.height_at(flow.game.town, p.x, p.z, p.y + 0.5)
	return Vector3(p.x, p.y if is_nan(y) or absf(y - p.y) > 1.0 else y, p.z)


## {tile: height} of the board, for the drawn tiles. Where two floors lie over each other, the one nearer his own.
func tiles() -> Dictionary:
	var out := {}
	var y: float = _graph.get_point_position(here).y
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


## One tile that way, over whoever stands on it. Of two floors the one nearest his own: an awning is reached from a crate, and not from under it.
func go(dir: Vector2i) -> bool:
	var from := here
	var first := Grid.tile(_graph.get_point_position(here))
	var y: float = _graph.get_point_position(here).y
	for k in range(1, 5):
		var next := -1
		for b: int in nodes:
			var p := _graph.get_point_position(b)
			if Grid.tile(p) == first + dir * k and _graph.are_points_connected(from, b) \
					and (next < 0 or absf(p.y - y) < absf(_graph.get_point_position(next).y - y)):
				next = b
		if next < 0:
			continue
		if taken(place(next), flow.me):
			from = next
			continue
		_stand_on(next)
		look()
		return true
	return false


func _stand_on(node: int, seconds := HOP) -> void:
	var to := place(node)
	var rise := absf(to.y - flow.me.body.position.y)
	var far := Rules.flat_dist(to, flow.me.body.position)
	here = node
	flow.fly(flow.me.body, to, seconds * maxf(1.0, far * 0.6), 0.12 + rise * 0.35 if rise > 0.3 or far > 1.5 else 0.0)
	flow.me.pos = to
	if rise > 0.3:
		Sound.play("jump", to)


# ---------------------------------------------------------------- what he could do

## What each move could hit from here. An aim: {dogs, dog, out: the rules' preview, words, amount, opts, from: where he acts, to: where he ends}.
func look() -> void:
	can = {"pounce": _pounces(), "claw": _claws(), "bat": _bats(), "yowl": _yowls()}
	flow.show_board()


func why(which: String) -> String:
	var me: Dictionary = flow.me
	var fight: Rules.Fight = flow.fight
	if not can[which].is_empty():
		return ""
	if not fight.can(me, "jump" if which == "pounce" else "paw"):
		return "Pounce used" if which == "pounce" else "paw move used"
	match which:
		"pounce": return "come within 2 tiles" if me.kind == "tom" else "no dog in reach"
		"claw": return "too far to walk" if not me.planted else "no dog beside"
		"bat": return "no pot or can beside" if _thing() == null else "no dog that way"
	return "no dog hears it"


func _aim(which: String, d: Dictionary, amount: int, opts := {}, from := Vector3.INF, to := Vector3.INF) -> Dictionary:
	var who: Dictionary = flow.me if from == Vector3.INF else flow.me.merged({"pos": from}, true)
	var out: Dictionary = flow.forecast(d, which, amount, opts.merged({"tag": who.tag}), who)
	return {"dogs": [d], "dog": d, "out": out, "words": flow.would(d, which, out), "amount": amount, "opts": opts, "from": who.pos, "to": who.pos if to == Vector3.INF else to,
		"teeth": flow.fight.answers(who, d, which, out)}


## A Pounce is a leap at any dog in reach with nothing over it. From a perch it is worth the height and a full jump, from the street its least.
func _pounces() -> Array:
	var me: Dictionary = flow.me
	if not flow.fight.can(me, "jump"):
		return []
	var out: Array = []
	var from: Vector3 = place(here)
	for d: Dictionary in _foes(from, SLAM if me.kind == "tom" else FAR):
		var ground: float = d.body.home_y
		if me.kind == "tom":
			out.append(_aim("pounce", d, Rules.move_amount(me, "pounce", {"ground": ground})))
			continue
		var top := maxf(from.y, d.pos.y) + 2.2
		if d.pos.y - from.y > FALLS_TO or flow.game.cat.roofed(d.body, top) or not _clear(from, d.pos, top):
			continue
		var street: bool = from.y - ground < M.STOMP_MIN
		var to: Vector3 = from if me.kind == "grey" else free_near(d.pos + Rules._flat_dir(from, d.pos), me)
		out.append(_aim("pounce", d, Rules.move_amount(me, "pounce", {"ground": ground, "top": from.y + M.JUMP_H, "street": street}), {"street": street}, Vector3.INF, to))
	return out


func _clear(from: Vector3, to: Vector3, top: float) -> bool:
	var space: PhysicsDirectSpaceState3D = flow.game.cat.get_world_3d().direct_space_state
	var a := Vector3(from.x, top, from.z)
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(from + Vector3.UP * 0.4, a, 1)).is_empty() \
		and space.intersect_ray(PhysicsRayQueryParameters3D.create(a, Vector3(to.x, top, to.z), 1)).is_empty()


## A Claw is at every dog he can walk up to: he runs there by himself, by the shortest way. The player who wants its back walks him there first.
func _claws() -> Array:
	var me: Dictionary = flow.me
	if not flow.fight.can(me, "paw"):
		return []
	var out: Array = []
	for d: Dictionary in _foes(place(here), REACH * 2.0 + 2.0):
		var from := here if Rules.claw_reaches(me.merged({"pos": place(here)}, true), d) else -1
		if from < 0:
			for a: int in nodes:
				var p := _graph.get_point_position(a)
				if Rules.flat_dist(p, d.pos) <= Rules.PAW and Rules.claw_reaches(me.merged({"pos": p}, true), d) and not taken(p, me) \
						and (from < 0 or p.distance_to(me.body.position) < _graph.get_point_position(from).distance_to(me.body.position)):
					from = a
		if from >= 0:
			out.append(_aim("claw", d, Rules.move_amount(me, "claw"), {}, place(from)).merged({"node": from}))
	return out


func _thing() -> Node3D:
	return flow.game.things.near(place(here), PUSH[flow.me.kind] + (flow.push_more if flow.me.kind == "tux" else 0))


func _bats() -> Array:
	var me: Dictionary = flow.me
	var thing := _thing()
	if thing == null or not flow.fight.can(me, "paw"):
		return []
	var way: Vector3 = Rules._flat_dir(place(here), thing.position)
	var pre: Dictionary = flow.game.things.preview(thing, way, flow.game.cat.dogs, me.kind == "tom")
	if pre.dog == null or not Rules._has(flow.fight.active(), flow.know(pre.dog)):
		return []
	return [_aim("bat", flow.know(pre.dog), pre.amount + int(me.push)).merged({"thing": thing, "way": way})]


## A Yowl is at everyone who hears it, the grey cat's bell at the one nearest dog.
func _yowls() -> Array:
	var me: Dictionary = flow.me
	if not flow.fight.can(me, "paw"):
		return []
	var near := _foes(place(here), Rules.YOWL_FAR[me.kind])
	if me.kind == "grey":
		var one: Dictionary = flow.fight.bell_dog(me)
		near = [one] if not one.is_empty() else []
	if near.is_empty():
		return []
	var a := _aim("yowl", near[0], Rules.move_amount(me, "yowl"))
	a.dogs = near
	if me.kind == "grey":
		a.words = "the %s follows her" % near[0].kind
	elif near.size() > 1:
		a.words = "%d dogs: %s" % [near.size(), a.words]
	return [a]


## The dogs of the fight within `far`, the nearest first.
func _foes(from: Vector3, far: float) -> Array:
	var out: Array = flow.fight.active().filter(func(d: Dictionary) -> bool: return Rules.flat_dist(from, d.pos) <= far)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Rules.flat_dist(from, a.pos) < Rules.flat_dist(from, b.pos))
	return out


# ---------------------------------------------------------------- the buttons

func _process(dt: float) -> void:
	if flow.fight == null or flow.busy or get_tree().paused:
		_held = Vector2i.ZERO
		return
	var stick := Input.get_vector("left", "right", "up", "down")
	var dir := Vector2i.ZERO
	if stick.length() > 0.45:
		var flat: bool = absf(stick.x) > absf(stick.y) + 0.1 or (absf(absf(stick.x) - absf(stick.y)) <= 0.1 and _held.y == 0)      # between two ways it keeps the one it had
		dir = Vector2i(signi(roundi(stick.x * 2.0)), 0) if flat else Vector2i(0, signi(roundi(stick.y * 2.0)))
	if dir == Vector2i.ZERO or dir != _held:
		_wait = HOLD[0]
	else:
		_wait -= dt
	if dir != Vector2i.ZERO and (dir != _held or _wait <= 0.0):
		if dir == _held:
			_wait = HOLD[1]
		if move == "":
			go(dir)
		elif dir != _held:
			turn(dir.x + dir.y)
	_held = dir


## The next dog this move can hit.
func turn(by: int) -> void:
	at = posmod(at + by, can[move].size())
	flow.show_aim()


func press(which: String) -> void:
	if flow.fight == null or flow.busy:
		return
	if which == move:
		_do(which, aim())
		return
	if can[which].is_empty():
		flow.hud.chips.refuse(which)
		return
	move = which
	at = 0
	for i in can[which].size():                        # it opens on the dog the move does most to
		if flow.worth(can[which][i].out) > flow.worth(can[which][at].out):
			at = i
	flow.show_aim()


func back() -> void:
	move = ""
	flow.show_board()


# ---------------------------------------------------------------- the moves

## The hit that opens a fight: he came from the street with it, so it is aimed already and he may still walk after it.
func first(which: String, dog: Dictionary) -> void:
	for a: Dictionary in can[which]:
		if is_same(a.dog, dog) or which == "yowl":       # a voice is for all of them: on his tile another one may be the nearest
			await _do(which, a, true)
			return


func _do(which: String, a: Dictionary, opening := false) -> void:
	var fight: Rules.Fight = flow.fight
	var me: Dictionary = flow.me
	if a.has("node") and a.node != here:               # the run up to the dog
		flow.busy = true
		var far := Rules.flat_dist(place(here), a.from)
		_stand_on(a.node, HOP * 1.2)
		await flow.wait(HOP * 1.2 * maxf(1.0, far * 0.6))
		if flow.fight != fight:
			return
	if not fight.spend(me, "jump" if which == "pounce" else "paw"):
		flow.busy = false
		return
	flow.busy = true
	move = ""
	flow.act(which, a)                                 # the camera goes in, and the ring closes on the dog
	match which:
		"pounce": await _pounce(a, fight)
		"claw": await _claw(a, fight)
		"yowl": await _yowl(fight)
		"bat": await _bat(a, fight)
	if flow.fight != fight:                            # it was closed meanwhile: a new morning, or the hit that ended it
		return
	if opening:
		me.planted = false
	flow.after()


func _pounce(a: Dictionary, fight: Rules.Fight) -> void:
	var me: Dictionary = flow.me
	var body: CharacterBody3D = me.body
	var d: Dictionary = a.dog
	var home := body.position
	var slam: bool = me.kind == "tom"
	body.look.feel.act("claw" if slam else "pounce", WIND)
	Sound.play("jump", home)
	flow.fly(body, d.body.position + (Rules._flat_dir(d.pos, home) * 0.7 if slam else Vector3.UP * 0.9), WIND, 0.3 if slam else maxf(1.2, 2.4 - absf(home.y - d.pos.y) * 0.3))
	await flow.wait(WIND)
	if flow.fight != fight:
		return
	var out := fight.strike(me, d, "pounce", a.amount, {"timed": flow.timed(), "street": a.opts.get("street", false)})
	flow.show_hit(d.body, out, "pounce")
	var to: Vector3 = home if slam else (home if me.kind == "grey" else free_near(a.to, me))      # the grey cat springs back to where she stood
	flow.fly(body, to, 0.34, 0.3 if slam else (2.4 if out.again else 1.3))
	me.pos = to
	if out.again:
		me.start = to
	await flow.wait(0.34)


func _claw(a: Dictionary, fight: Rules.Fight) -> void:
	var me: Dictionary = flow.me
	var body: CharacterBody3D = me.body
	var d: Dictionary = a.dog
	var dir: Vector3 = Rules._flat_dir(body.position, d.pos)
	body.look.feel.face_toward(dir)
	await flow.wait(WIND - SWIPE)
	if flow.fight != fight:
		return
	body.look.feel.act("claw")
	await flow.wait(SWIPE)
	if flow.fight != fight:
		return
	var out := fight.strike(me, d, "claw", a.amount, {"timed": flow.timed()})
	flow.push(d, dir)
	flow.show_hit(d.body, out, "claw")
	if out.answer:
		await flow.answered(d, out)


func _yowl(fight: Rules.Fight) -> void:
	var me: Dictionary = flow.me
	me.body.look.feel.act("yowl")
	Sound.play("yowl", me.body.position)
	flow.game.pack.noise(me.body.position, M.HEAR_YOWL)
	await flow.wait(0.3)
	if flow.fight != fight:
		return
	for hit: Dictionary in fight.yowl(me):
		flow.show_hit(hit.dog.body, hit, "yowl")
		hit.dog.body.look.feel.bump(-0.25)             # every dog that hears it starts, a leader too


func _bat(a: Dictionary, fight: Rules.Fight) -> void:
	flow.me.body.look.feel.act("bat")
	Sound.play("bat", flow.me.body.position)
	await flow.bat(a.thing, a.way, fight)
