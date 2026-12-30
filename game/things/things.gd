extends Node3D
## The day's loose things and the move Bat. Where a batted thing goes is worked out from the town's heights
## before it moves, so preview() and bat() cannot differ. See README.md in this folder.

const Stack := preload("res://look/stack/stack.gd")
const Kit := preload("res://look/town/kit.gd")
const Collide := preload("res://levels/collide/collide.gd")
const TownScript := preload("res://levels/town.gd")
const M := preload("res://levels/metrics.gd")

# --- the fight note, rule 6 and its numbers; the cats note, the Bat row ---
const PUSH := 2                   # Tux's Push at the start
const REACH := 1.2
const HIT_MIN := 2                # off a ledge: the height fallen, and at least this
const HIT_SLIDE := 2
const HIT_HEAVY := 4              # the big tomcat's roll, to every dog in the line
const NEAR_LANDING := 2.0
const SLIDE := 5.0

# --- how the ground is read ---
const LEDGE := 1.0                # a sudden drop this big is a ledge; stairs are a ramp and are rolled down
const LEDGE_WITHIN := 1.5
const LINE := 0.5                 # a dog this near the line is on it
const STEP := 0.1
const HALF := 0.3                 # half a thing: it stops this far from a wall
const OUT := 0.5                  # [ASSUMPTION] it comes down this far past the ledge: no note says how far it flies
const SPEED := 15.0               # tiles a second along the ground: 5 tiles in a third of a second
const DOG_BACK := 0.6             # how high on a dog a falling thing strikes

signal struck(thing: Node3D, dog: Node3D, amount: int, fell: bool)    # the moment it hits a dog: read the timed press here
signal crashed(where: Vector3)                                        # it came to rest and hit no dog: make the noise

var town: TownScript
var list: Array[Thing] = []


class Thing extends Node3D:
	var row := -1                 # the thing's id in the town
	var weight := 1
	var flying := false
	var look: Node3D


## Puts down the stage's loose things. Call it again for a new morning.
func start(t: TownScript, stage: Dictionary) -> void:
	town = t
	for old in list:
		old.free()
	list.clear()
	for e: Dictionary in stage.loose:
		var th: Dictionary = town.things.filter(func(a: Dictionary) -> bool: return a.id == e.row)[0]
		# only the noun: Kit.loose reads the whole note, and "a pot on the crate" would be drawn as a box
		var noun := "box" if "fish box" in String(th.note) else String(th.note).get_slice(" ", 1)
		var thing := Thing.new()
		thing.row = th.id
		thing.weight = weight_of(noun)
		thing.look = Kit.loose(noun, int(th.id))
		thing.look.position = Vector3(-0.5, 0, -0.5)       # the kit's piece starts at its tile's corner
		thing.add_child(thing.look)
		thing.position = Vector3(th.x + 0.5, th.y, th.z + 0.5)
		add_child(thing)
		list.append(thing)


## [ASSUMPTION] A tile, a float, a jar and a fish box have no weight in any note or kit: 1, the smallest.
static func weight_of(noun: String) -> int:
	var kind := Kit.stack_kind(noun)
	return int(Stack.KINDS[kind].weight) if kind != "" else 1


## The nearest thing at rest that a cat with this Push can bat, or null.
func near(pos: Vector3, push := PUSH, reach := REACH) -> Node3D:
	var best: Thing = null
	for thing in list:
		var far := thing.position.distance_to(pos)
		if not thing.flying and thing.weight <= push and far <= reach + 0.001 \
				and (best == null or far < best.position.distance_to(pos)):
			best = thing
	return best


## What bat() would do: {dog, amount, fell, lands, all}. dog is null when nobody is hit; all holds every dog hit.
func preview(thing: Node3D, dir: Vector3, dogs: Array, heavy := false) -> Dictionary:
	var out := _work_out(thing.position, dir, dogs, heavy)
	out.erase("path")
	out.erase("at")
	return out


## Sends the thing flying and returns the same answer as preview().
func bat(thing: Node3D, dir: Vector3, dogs: Array, heavy := false) -> Dictionary:
	var out := _work_out(thing.position, dir, dogs, heavy)
	var path: PackedVector3Array = out.path
	var at: Array = out.at
	out.erase("path")
	out.erase("at")
	thing.flying = true
	thing.look.nudge(1.0, thing.global_position - dir)
	var t: Tween = thing.create_tween()
	var done := 0                                        # the last point of the path already in the tween
	for k in out.all.size() if not out.fell else 0:
		_slide(t, thing, path, done, at[k])
		done = at[k]
		t.tween_callback(_strike.bind(thing, out.all[k], out.amount, false))
	_slide(t, thing, path, done, path.size() - 1)
	if out.fell:
		var a := path[path.size() - 1]
		var b: Vector3 = out.lands
		if out.dog != null:
			b = Vector3(out.dog.position.x, out.dog.home_y + DOG_BACK, out.dog.position.z)
		var drop := maxf(a.y - b.y, 0.0)
		t.tween_method(func(k: float) -> void:
			thing.position = Vector3(lerpf(a.x, b.x, k), a.y - drop * k * k, lerpf(a.z, b.z, k)),
			0.0, 1.0, sqrt(2.0 * drop / (M.G * M.FALL)))      # falls as a cat falls
		if out.dog != null:
			t.tween_callback(_strike.bind(thing, out.dog, out.amount, true))
			t.tween_property(thing, "position", out.lands, 0.12)
	t.tween_callback(_rest.bind(thing, out.dog == null))
	return out


func _slide(t: Tween, thing: Node3D, path: PackedVector3Array, from: int, to: int) -> void:
	if to > from:
		t.tween_method(func(k: float) -> void:
			thing.position = path[floori(k)].lerp(path[ceili(k)], k - floorf(k)),
			float(from), float(to), (to - from) * STEP / SPEED)


func _strike(thing: Node3D, dog: Variant, amount: int, fell: bool) -> void:
	if is_instance_valid(dog):
		struck.emit(thing, dog, amount, fell)


func _rest(thing: Thing, missed: bool) -> void:
	thing.flying = false
	thing.look.nudge(1.0)
	var where := thing.position
	if _is_sea(where) and where.y < 0.0:                                   # [ASSUMPTION] what falls into the sea is gone until the next morning
		list.erase(thing)
		thing.queue_free()
	if missed:
		crashed.emit(where)


## The whole move. path: the points along the ground, STEP apart. at: for each dog in "all", where on the path it is hit.
func _work_out(from: Vector3, dir: Vector3, dogs: Array, heavy: bool) -> Dictionary:
	var way := Vector3(dir.x, 0, dir.z).normalized()
	var path := PackedVector3Array([from])
	var all: Array = []
	var at: Array[int] = []
	var p := from
	for k in roundi(SLIDE / STEP) + 1:
		if k > 0:
			var q := from + way * k * STEP
			var y := _ground(q, p.y + 0.5)
			if is_nan(y) or is_nan(_ground(q + way * HALF, p.y + 0.5)):
				break                                    # a wall
			if p.y - y >= LEDGE:
				if k * STEP <= LEDGE_WITHIN + 0.001 and all.is_empty():
					return _fall(p, q, way, dogs, path)
				break                                    # [ASSUMPTION] a slide that comes to an edge later stops there
			p = Vector3(q.x, y, q.z)
			path.append(p)
		var here: Array = dogs.filter(func(dog: Node3D) -> bool:
			var to := dog.position - from
			var along := to.x * way.x + to.z * way.z
			return not dog in all and along >= 0.0 and along <= SLIDE + 0.001 and along - LINE <= k * STEP + 0.001 \
				and absf(to.x * way.z - to.z * way.x) <= LINE and absf(dog.home_y - p.y) < LEDGE)
		here.sort_custom(func(a: Node3D, b: Node3D) -> bool:
			return (a.position - from).dot(way) < (b.position - from).dot(way))
		for dog: Node3D in here:
			all.append(dog)
			at.append(path.size() - 1)
			if not heavy:
				break
		if not all.is_empty() and not heavy:
			break
	return {"dog": null if all.is_empty() else all[0], "amount": 0 if all.is_empty() else (HIT_HEAVY if heavy else HIT_SLIDE),
		"fell": false, "lands": p, "all": all, "path": path, "at": at}


## Off a ledge: q is the first point past it.
func _fall(edge: Vector3, q: Vector3, way: Vector3, dogs: Array, path: PackedVector3Array) -> Dictionary:
	var spot := Vector3(q.x, _ground(q, edge.y), q.z)
	for k in range(1, roundi(OUT / STEP) + 1):
		var r := q + way * k * STEP
		var y := _ground(r, edge.y)
		if is_nan(y) or y > spot.y + 0.001:
			break
		spot = Vector3(r.x, y, r.z)
	var best: Node3D = null
	var best_far := NEAR_LANDING + 0.001
	for dog: Node3D in dogs:
		var foot := Vector3(dog.position.x, dog.home_y, dog.position.z)
		var far := foot.distance_to(spot)
		if far < best_far and foot.y < edge.y - 0.5 and not _covered(foot, edge.y) and not _walled(spot, foot, edge.y):
			best = dog
			best_far = far
	return {"dog": best, "amount": 0 if best == null else maxi(HIT_MIN, roundi(edge.y - spot.y)), "fell": true, "lands": spot,
		"all": [] if best == null else [best], "path": path, "at": []}


## The ground under a point, no higher than `below`; NAN for a wall or rock. A wire or a rail holds nothing that falls.
func _ground(p: Vector3, below: float) -> float:
	var x := floori(p.x)
	var z := floori(p.z)
	if not town.inside(x, z):
		return NAN
	var i := town.idx(x, z)
	if town.cell[i] == TownScript.GATE:                  # shut: Deal.apply turns an open one into lane or stairs
		var top := town.ground[i] + Collide.GATE_UP
		return top if top <= below else NAN
	var y := Collide.height_at(town, p.x, p.z, below)
	while not is_nan(y) and town.thin.get(i, []).any(func(s: Dictionary) -> bool: return s.type in ["wire", "rail"] and s.y == y):
		y = Collide.height_at(town, p.x, p.z, y - 0.01)
	return float(town.top[i]) if is_nan(y) and _is_sea(p) else y


func _is_sea(p: Vector3) -> bool:
	return town.cell[town.idx(floori(p.x), floori(p.z))] == TownScript.SEA


## Rule 18: a roof over the dog and under the ledge. Cloth counts, a wire or a rail does not.
func _covered(foot: Vector3, from_y: float) -> bool:
	var i := town.idx(floori(foot.x), floori(foot.z))
	return town.thin.get(i, []).any(func(s: Dictionary) -> bool:
		return not s.type in ["wire", "rail"] and s.y > foot.y + 0.5 and s.y <= from_y)


## Something higher than the ledge stands between the landing and the dog.
func _walled(spot: Vector3, foot: Vector3, from_y: float) -> bool:
	for k in range(1, 20):
		if is_nan(_ground(spot.lerp(foot, k / 20.0), from_y)):
			return true
	return false
