extends SceneTree
## Every shut gate of day 1, tried with a paw in the real main scene.
##   godot --headless --fixed-fps 60 --path . --script res://game/gates/selftest.gd

const Collide := preload("res://levels/collide/collide.gd")
const TownScript := preload("res://levels/town.gd")

var failed := 0
var main: Node3D
var gates: Node3D
var solid: Array = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _wait(0.5)
	for dog: Node3D in main.pack.dogs:
		dog.frozen = true
	main.cat.dogs = []
	solid = main.get_node("Collide").get_children().filter(func(n: Node) -> bool: return n is AnimatableBody3D)
	gates = load("res://game/gates/gates.gd").new()   # not preload: the autoload Sound is not there yet when this file is read
	main.add_child(gates)
	var told: Array = []
	gates.opened.connect(func(g: Dictionary) -> void: told.append(g))
	_start()
	var shut: Array = main.stage.gates.filter(func(g: Dictionary) -> bool: return not g.open)
	var open: Array = main.stage.gates.filter(func(g: Dictionary) -> bool: return g.open)
	_ok(shut.size() > 0 and open.size() > 0, "day 1 has shut gates and open ones: %d and %d" % [shut.size(), open.size()])
	for g: Dictionary in open:
		var c := _centre(g)
		_ok(gates.near(Vector3(c.x, main.town.ground[g.tiles[0]], c.y)).is_empty(), "the open gate at %d,%d is not offered" % [g.x, g.z])
	_ok(gates.near(main.cat.position).is_empty() and gates.try(main.cat.position, 9).is_empty(), "at home there is no gate to try")

	for g: Dictionary in shut:
		var name := "the %d at %d,%d" % [g.weight, g.x, g.z]
		var sides := _sides(g)
		_ok(sides.size() == 2, "%s has ground on both sides" % name)
		if sides.size() < 2:
			continue
		_ok(sides.all(func(p: Vector3) -> bool: return is_same(gates.near(p), g)), "%s is found from both sides" % name)
		_ok(gates.near(sides[0] + Vector3.UP * 3.0).is_empty(), "and not from a roof over it")
		var no: Dictionary = gates.try(sides[0], g.weight - 1)
		_ok(no.get("opened") == false and no.get("needed") == g.weight and told.is_empty(), "%s refuses a push of %d" % [name, g.weight - 1])
		_ok(is_instance_valid(gates._chip) and gates._chip._line == "%d on %d" % [g.weight - 1, g.weight], "and says both numbers")
		_ok(not await _walks(sides[0], sides[1]), "and the cat does not walk through")
		var yes: Dictionary = gates.try(sides[0], g.weight)
		_ok(yes.get("opened") == true and is_same(yes.gate, g) and told.size() == 1, "%s opens to a push of %d" % [name, g.weight])
		_ok(gates.near(sides[0]).is_empty(), "and is not offered again")
		_ok(await _walks(sides[0], sides[1]), "the cat walks through")
		_ok(await _walks(sides[1], sides[0]) or await _walks(sides[1], sides[0], true), "and back")   # with a hop where the sill lies a tile low (the 5 at 135,25: a fault in the map, told to its owner)
		var leaves: Array = _leaves(g)
		_ok(leaves.size() > 0 and leaves.all(func(l: Node3D) -> bool: return absf(absf(l.rotation.y) - PI / 2.0) < 0.01), "its drawn leaf stands open")
		_start()
		_ok(is_same(gates.near(sides[0]), g) and leaves.all(func(l: Node3D) -> bool: return l.rotation.y == 0.0), "a new morning shuts it")
		_ok(g.tiles.all(func(i: int) -> bool: return main.town.cell[i] == TownScript.GATE), "in the town's data too")
		_ok(not await _walks(sides[0], sides[1]), "and the cat does not walk through")
		told.clear()

	print("RESULT failed=%d" % failed)
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)                                # real time: with a fixed frame rate a timer of the tree's would pass at once
	await process_frame
	quit(1 if failed > 0 else 0)


func _start() -> void:
	gates.start(main.town, main.stage, main.dressed, solid)


func _centre(g: Dictionary) -> Vector2:
	var sum := Vector2.ZERO
	for i: int in g.tiles:
		sum += Vector2(i % main.town.w + 0.5, i / main.town.w + 0.5)
	return sum / g.tiles.size()


func _leaves(g: Dictionary) -> Array:
	return gates._all.filter(func(one: Dictionary) -> bool: return is_same(one.gate, g))[0].leaves


## A place to stand 0.9 before the leaf and one 0.9 behind it.
func _sides(g: Dictionary) -> Array:
	var body: Node3D = gates._all.filter(func(one: Dictionary) -> bool: return is_same(one.gate, g))[0].solid[0]
	var size: Vector3 = body.get_child(0).shape.size
	var across := Vector3(0, 0, 0.9) if size.x > size.z else Vector3(0.9, 0, 0)
	var along := Vector3(1, 0, 0) if size.x > size.z else Vector3(0, 0, 1)
	for off: float in [0.5, -0.5, 0.0, 1.0, -1.0]:      # past a thing that stands in the way
		var out: Array = []
		for s: float in [1.0, -1.0]:
			var p: Vector3 = body.position + along * off + across * s
			p.y = Collide.height_at(main.town, p.x, p.z, body.position.y + 1.5)
			if not is_nan(p.y) and absf(p.y - body.position.y) < 1.5:
				out.append(p)
		if out.size() == 2:
			return out
	return []


## Tux runs from one side at the other for a second. Is he past the leaf?
func _walks(from: Vector3, to: Vector3, hop := false) -> bool:
	var cat: CharacterBody3D = main.cat
	var way := Vector2(to.x - from.x, to.z - from.z).normalized()
	cat.put(from)
	var passed := false
	cat.drive = {"move": way}
	for i in 120:
		await physics_frame
		if hop and i % 30 == 10:
			cat.drive["jump"] = true
		passed = passed or Vector2(cat.position.x - from.x, cat.position.z - from.z).dot(way) > 1.5
	cat.drive = {}
	return passed


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
