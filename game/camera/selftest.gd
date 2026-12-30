extends SceneTree
## The see-through house, in the real main scene with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/camera/selftest.gd

const Veil := preload("res://game/camera/veil.gd")
const Look := preload("res://look/look.gd")
const Dress := preload("res://look/town/dress.gd")

var failed := 0
var main: Node3D
var veil: Veil


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _wait(0.5)
	main.pack.process_mode = Node.PROCESS_MODE_DISABLED
	var cat: CharacterBody3D = main.cat
	cat.set_physics_process(false)
	veil = main.veil
	var fresh: Dictionary = Dress.dress(main.town, main.seed_value)
	main.add_child(fresh.node)
	var quads := _quads(fresh)
	var own := Veil.new()                             # never added to the tree, so it veils nothing: only the cutting is checked
	var started := Time.get_ticks_usec()
	own.watch(main.cam, cat, fresh)
	print("watch took %.1f ms" % ((Time.get_ticks_usec() - started) / 1000.0))
	_ok(_quads(fresh) == quads, "cutting the houses out loses no wall or roof: %d quads, %d after" % [quads, _quads(fresh)])
	own.free()
	fresh.node.free()

	var spot := _spot(cat)
	_ok(not spot.is_empty(), "there is a street spot behind a house")
	if not spot.is_empty():
		var house: Dictionary = spot.house
		var far: Dictionary = veil.items[0]
		for it in veil.items:
			if (it.box as AABB).get_center().distance_to(spot.at) > (far.box as AABB).get_center().distance_to(spot.at):
				far = it
		_put(cat, spot.at)
		await _wait(0.5)
		_ok((house.box as AABB).intersects_segment(main.cam.global_position, cat.position + Vector3(0, 0.3, 0)) != null, "the house's box blocks the camera's view of Tux")
		_ok(house.amount > 0.95, "after half a second that house is see-through: %.2f" % house.amount)
		var mesh: GeometryInstance3D = house.nodes[0]
		_ok(mesh.has_meta("unveiled") and mesh.get_instance_shader_parameter(&"veil") > 0.95, "and it is drawn so")
		_ok(far.amount == 0.0, "a house far away stays solid")
		_put(cat, spot.open)
		await _wait(1.0)
		_ok(house.amount == 0.0 and not mesh.has_meta("unveiled"), "in the open it is solid again: %.2f" % house.amount)

		var other := Node3D.new()
		main.add_child(other)
		other.position = spot.at
		veil.also = [other]
		await _wait(0.5)
		_ok(house.amount > 0.95, "a second cat in `also` behind it turns it see-through too")
		other.free()
		await _wait(1.0)
		_ok(house.amount == 0.0, "and it is solid once that cat is gone")
		var dog: Node3D = main.pack.dogs[0]
		dog.position = spot.at
		main.eye = spot.at
		await _wait(1.0)
		_ok(dog.look.has_node("Ghost"), "a dog behind that house shows as a coral shape")

	var passes := 200
	started = Time.get_ticks_usec()
	for i in passes:
		veil._process(0.0)
	print("%d things tested each frame, one pass %.3f ms" % [veil.items.size(), (Time.get_ticks_usec() - started) / 1000.0 / passes])
	if not spot.is_empty():
		_put(cat, spot.at)
		await _wait(0.5)
	main.day(1)                                   # a new town while a house is see-through
	main.pack.process_mode = Node.PROCESS_MODE_DISABLED
	await _wait(0.5)
	_ok(veil.items.size() > 20 and veil.items.all(func(it: Dictionary) -> bool: return it.nodes.all(func(n: Variant) -> bool: return is_instance_valid(n))),
		"watching a new town forgets the old pieces")

	print("RESULT failed=%d" % failed)
	main.free()
	preload("res://look/fx/fx.gd").clear()
	Look.clear()
	root.get_node("Music").death()
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


# A standing place on the ground north of a house whose box hides it, and an open place nearby that nothing hides.
func _spot(cat: Node3D) -> Dictionary:
	var town: Variant = main.town
	var houses := veil.items.filter(func(it: Dictionary) -> bool: return it.nodes[0].get_parent().name == "Body")
	print("%d houses, %d other pieces" % [houses.size(), veil.items.size() - houses.size()])
	for house: Dictionary in houses:
		var box: AABB = house.box
		var x := floori(box.get_center().x)
		var z := floori(box.position.z) - 1
		if z < 0 or not town.standable(town.idx(x, z)):
			continue
		var at := Vector3(x + 0.5, town.top[town.idx(x, z)], z + 0.5)
		if at.y + 1.5 > box.end.y or not _hidden_by(at, house):
			continue
		for dz in range(1, 30):
			for dx: int in [0, 4, -4, 8, -8]:
				var p := Vector2i(x + dx, z - dz)
				if not town.inside(p.x, p.y) or not town.standable(town.idx(p.x, p.y)):
					continue
				var open := Vector3(p.x + 0.5, town.top[town.idx(p.x, p.y)], p.y + 0.5)
				if not _hidden_by(open, house):
					return {"house": house, "at": at, "open": open}
	return {}


func _hidden_by(at: Vector3, house: Dictionary) -> bool:
	Look.aim(main.cam, at)
	return (house.box as AABB).intersects_segment(main.cam.global_position, at + Vector3(0, 0.3, 0)) != null


func _put(cat: Node3D, at: Vector3) -> void:
	cat.position = at
	main.eye = at


func _quads(dressed: Dictionary) -> int:
	var n := 0
	for m: MeshInstance3D in dressed.node.get_node("Body").get_children():
		if m.mesh.get_surface_count() > 0:
			n += (m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 4
	return n


func _wait(seconds: float) -> void:
	for i in int(seconds * 60):
		await process_frame


func _ok(good: bool, what: String) -> void:
	print(("ok   " if good else "FAIL ") + what)
	if not good:
		failed += 1
