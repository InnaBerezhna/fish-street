extends SceneTree
## Checks the loose things and Bat in the real town, day 1 of seed 1234. Exits 1 on failure; scan the log too.
##   godot --headless --fixed-fps 60 --path . --script res://game/things/selftest.gd

const Things := preload("res://game/things/things.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Deal := preload("res://levels/deal.gd")
const TownScript := preload("res://levels/town.gd")

const E := Vector3.RIGHT
const W := Vector3.LEFT
const S := Vector3.BACK
const N := Vector3.FORWARD

var town: TownScript
var stage: Dictionary
var things: Things
var hits: Array = []              # every struck signal: [thing, dog, amount, fell, where the thing was]
var crashes: Array = []
var failed := 0


class Dog extends Node3D:
	var home_y := 0.0


func _initialize() -> void:
	create_timer(60.0).timeout.connect(func() -> void:      # a script error stops the checks: end all the same
		print("RESULT failed=%d, and it did not finish" % (failed + 1))
		quit(1))
	town = TownScript.new()
	town.load_places()
	stage = Deal.month(1234, town).stages[1]
	Deal.apply(town, stage)
	things = Things.new()
	root.add_child(things)
	things.struck.connect(func(t: Node3D, d: Node3D, n: int, f: bool) -> void: hits.append([t, d, n, f, t.position]))
	things.crashed.connect(func(at: Vector3) -> void: crashes.append(at))
	await process_frame
	things.start(town, stage)
	placed()
	reach()
	await ledge()
	cover()
	await ground()
	await heavy()
	await sea()
	things.start(town, stage)
	ok(things.list.size() == stage.loose.size(), "a new morning puts every thing back once")
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)


func ok(good: bool, what: String) -> void:
	print(("ok    " if good else "FAIL  ") + what)
	failed += int(not good)


func dog(at: Vector3) -> Dog:
	var d := Dog.new()
	d.position = at
	d.home_y = at.y
	root.add_child(d)
	return d


## A fresh morning, and the dealt thing whose note starts like this.
func fresh(note: String) -> Node3D:
	things.start(town, stage)
	for t in things.list:
		if String(town.things.filter(func(a: Dictionary) -> bool: return a.id == t.row)[0].note).begins_with(note):
			return t
	return null


## Bats, waits until the thing rests, and says whether preview told the same.
func bat(t: Node3D, dir: Vector3, dogs: Array, heavy := false) -> Dictionary:
	hits.clear()
	crashes.clear()
	var from := t.position
	var before: Dictionary = things.preview(t, dir, dogs, heavy)
	var still := t.position == from
	var out: Dictionary = things.bat(t, dir, dogs, heavy)
	ok(still and before == out, "  preview moved nothing and gave the same answer as bat")
	for k in 180:
		await process_frame
		if not is_instance_valid(t) or not t.flying:
			break
	ok(not is_instance_valid(t) or (not t.flying and t.position.distance_to(out.lands) < 0.01), "  it rests where the answer said")
	return out


func placed() -> void:
	var good: bool = things.list.size() == stage.loose.size() and not things.list.is_empty()
	for e: Dictionary in stage.loose:
		good = good and things.list.any(func(t: Node3D) -> bool: return t.row == e.row)
	ok(good, "each of the %d dealt loose things is there" % stage.loose.size())
	ok(things.list.all(func(t: Node3D) -> bool:
		return is_equal_approx(t.position.y, Collide.height_at(town, t.position.x, t.position.z, t.position.y + 0.5))),
		"each stands on its ground")
	ok(things.list.all(func(t: Node3D) -> bool: return not t.find_children("*", "MeshInstance3D", true, false).is_empty()), "each has a look")


func reach() -> void:
	var pot := fresh("a pot on the sill beside the kitten's")
	ok(pot.weight == 2, "a pot weighs 2")
	ok(things.near(pot.position + E * 1.2) == pot, "near finds a thing at 1.2")
	ok(things.near(pot.position + E * 1.5) == null, "near finds none at 1.5")
	ok(things.near(pot.position + Vector3.DOWN * 1.5) == null, "near finds none 1.5 above the cat")
	ok(things.near(pot.position, 1) == null, "a Push of 1 does not bat a pot")
	pot.weight = 4
	ok(things.near(pot.position) == null and things.near(pot.position, 6) == pot, "a 4 asks for the big tomcat's Push")


func ledge() -> void:
	var note := "a pot on the sill beside the kitten's"          # 4 over the lane to the east
	var pot := fresh(note)
	var spot: Vector3 = things.preview(pot, E, []).lands
	ok(is_equal_approx(pot.position.y - spot.y, 4.0) and spot.y == Collide.height_at(town, spot.x, spot.z, pot.position.y), "the ledge is 4 high")
	var near_dog := dog(spot + S * 1.0)
	var far_dog := dog(spot + S * 1.9)
	var r := await bat(pot, E, [far_dog, near_dog])
	ok(r.dog == near_dog and r.amount == 4 and r.fell, "off a ledge of 4 it hits the nearest dog for 4")
	ok(hits.size() == 1 and hits[0].slice(0, 4) == [pot, near_dog, 4, true] and crashes.is_empty(), "struck is sent once, crashed is not")
	ok(hits[0][4].distance_to(near_dog.position) < 1.0, "struck is sent when the thing is at the dog")
	r = await bat(fresh(note), E, [far_dog])
	ok(r.dog == far_dog and r.amount == 4, "a dog 1.9 from the landing is hit")
	r = await bat(fresh(note), E, [dog(spot + S * 3.0)])
	ok(r.dog == null and r.amount == 0 and hits.is_empty() and crashes.size() == 1, "a dog 3 from the landing is not hit, and it crashes")
	pot = fresh(note)
	ok(things.preview(pot, E, [dog(Vector3(spot.x, pot.position.y, spot.z))]).dog == null, "a dog as high as the ledge is not hit by a fall")
	pot = fresh("a pot on the step over the lane")                # 1 over the ground to the north
	spot = things.preview(pot, N, []).lands
	ok(is_equal_approx(pot.position.y - spot.y, 1.0), "the ledge is 1 high")
	r = await bat(pot, N, [dog(spot)])
	ok(r.fell and r.amount == 2 and hits.size() == 1 and hits[0][2] == 2, "off a ledge of 1 it hits for 2")


func cover() -> void:
	var pot := fresh("a pot on the sill beside the kitten's")
	var spot: Vector3 = things.preview(pot, E, []).lands
	var d := dog(spot + S * 1.5)
	var i := town.idx(floori(d.position.x), floori(d.position.z))
	ok(things.preview(pot, E, [d]).dog == d, "with no roof the dog is hit")
	var was: Array = town.thin.get(i, [])
	for row: Array in [["awning", spot.y + 2, false], ["arcade", spot.y + 3, false], ["awning", pot.position.y + 2, true], ["wire", spot.y + 2, true]]:
		town.thin[i] = [{"y": int(row[1]), "type": row[0], "id": -1}]
		ok((things.preview(pot, E, [d]).dog == d) == row[2], "under the %s at %d the dog is %s" % [row[0], row[1], "hit" if row[2] else "safe"])
	town.thin[i] = [{"y": int(spot.y) + 2, "type": "awning", "id": -1}]
	pot.position = spot
	ok(things.preview(pot, S, [d]).dog == d, "a slid thing reaches a dog under an awning")
	town.thin[i] = was


func ground() -> void:
	var note := "a float on the quay: roll it at"                 # open quay for 5 tiles to the west
	var t := fresh(note)
	var from := t.position
	var a := dog(from + W * 2.0 + S * 0.3)
	var b := dog(from + W * 4.0)
	var r := await bat(t, W, [b, a])
	ok(r.dog == a and r.amount == 2 and not r.fell and hits.size() == 1 and hits[0].slice(1, 4) == [a, 2, false], "along the ground it hits the first of two dogs for 2")
	ok(things.near(t.position) == t, "it can be batted again from there")
	r = await bat(fresh(note), W, [dog(from + W * 6.0)])
	ok(r.dog == null and crashes.size() == 1 and is_equal_approx(r.lands.distance_to(from), 5.0), "a dog 6 away is not hit: it stops after 5 and crashes")
	t = fresh(note)
	ok(things.preview(t, W, [dog(from + W * 2.0 + S * 0.8)]).dog == null, "a dog 0.8 beside the line is not hit")
	ok(things.preview(t, W, [dog(from + E * 1.0)]).dog == null, "a dog behind is not hit")
	ok(things.preview(t, W, [dog(from + W * 2.0 + Vector3.UP * 4.0)]).dog == null, "a dog on a ledge over the line is not hit")
	t = fresh("a can by the top door")
	t.position += E * 1.0                                         # to the gate: shut on this day
	ok(things.preview(t, E, [dog(t.position + E * 2.0)]).dog == null, "a shut gate stops it before the dog behind")
	t = fresh("a float at the head of the alley stairs")
	r = things.preview(t, S, [])
	ok(not r.fell and r.lands.y < t.position.y - 3.0, "it rolls down stairs")


func heavy() -> void:
	var t := fresh("a float on the quay: roll it at")
	var a := dog(t.position + W * 2.0)
	var b := dog(t.position + W * 4.0)
	var r := await bat(t, W, [b, a, dog(t.position + W * 6.0)], true)
	ok(r.all == [a, b] and r.dog == a and r.amount == 4, "the heavy roll hits both dogs in line for 4")
	ok(hits.map(func(h: Array) -> Array: return [h[1], h[2]]) == [[a, 4], [b, 4]] and crashes.is_empty(), "struck is sent for each, in order")


func sea() -> void:
	var t := fresh("a float on the quay before the shut door")
	var n := things.list.size()
	await bat(t, S, [])
	ok(crashes.size() == 1 and crashes[0].y < 0.0 and things.list.size() == n - 1, "what falls into the sea is gone")
