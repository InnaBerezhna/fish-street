extends SceneTree
## Checks the stack without a window.
##   Godot --headless --path . --script res://look/stack/selftest.gd
## It counts failures and exits 1 on any, because Godot's own exit code ignores script errors.
## A run is good only if it also prints "Results: N passed, 0 failed": a parse error in this file exits 0 with no such line.
## The loose-things check runs on the project's physics engine and prints its name. The jam repository runs Jolt;
## this work copy does not say, so run it on Jolt through the small project beside the pictures:
##   Godot --headless --path shots/stack/jolt-check --script res://look/stack/selftest.gd

const Stack := preload("res://look/stack/stack.gd")

var passed := 0
var failed := 0


func _initialize() -> void:
	await process_frame
	for t: String in ["test_kinds", "test_slices", "test_shader", "test_nudge", "test_squash", "test_lean",
			"test_twist", "test_hung", "test_no_write_back", "test_limits", "test_cost"]:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)
	if await test_loose() != true:
		failed += 1
		push_error("FAIL test_loose: did not finish (runtime error?)")
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL " + label)


## A pile under a parent, stepped by hand.
func pile(kind: String) -> Stack:
	var parent := Node3D.new()
	root.add_child(parent)
	var s := Stack.make(kind) as Stack
	parent.add_child(s)
	s.set_process(false)
	s.advance(1.0 / 60.0)
	return s


func run(s: Stack, seconds: float) -> void:
	for i in roundi(seconds * 60.0):
		s.advance(1.0 / 60.0)


func done(s: Stack) -> void:
	s.get_parent().free()


# ---------- what a thing is ----------

func test_kinds() -> bool:
	check(Stack.KINDS.size() >= 9, "at least nine kinds of thing")
	for kind: String in Stack.KINDS:
		var def: Dictionary = Stack.KINDS[kind]
		check(Stack.use(kind).length() > 20, "%s says what the player does with it" % kind)
		check((def["pal"] as Array).size() >= 1 and (def["pal"] as Array).size() <= 8, "%s has 1 to 8 colours" % kind)
		for s: Dictionary in def["solids"]:
			check(int(s["col"]) < (def["pal"] as Array).size(), "%s: a solid's colour is in its palette" % kind)
			check(int(s.get("line", 0)) < (def["pal"] as Array).size(), "%s: a line's colour is in its palette" % kind)
	return true


func test_slices() -> bool:
	for kind: String in Stack.KINDS:
		var made := Stack.bake(kind, true)
		var size: Vector3i = made["size"]
		check(size.y >= 16 and size.y <= 160, "%s has 16 to 160 slices (%d)" % [kind, size.y])
		check(size.x * size.y * size.z <= 400000, "%s keeps under 400 thousand texels (%d)" % [kind, size.x * size.y * size.z])
		check(made["mesh"] is ArrayMesh and made["mat"] is ShaderMaterial, "%s has a mesh and a material" % kind)
		# the edge of every slice is empty, so the line and the blend have room
		var data: Array = made["data"]
		var least := 1.0
		for iy in size.y:
			var f: PackedFloat32Array = data[iy]
			for ix in size.x:
				least = minf(least, minf(f[ix * 4], f[((size.z - 1) * size.x + ix) * 4]))
			for iz in size.z:
				least = minf(least, minf(f[iz * size.x * 4], f[(iz * size.x + size.x - 1) * 4]))
		check(least > 0.04, "%s: nothing solid within 4 cm of a slice's edge (%.3f)" % [kind, least])
	# the crate: solid at its heart, empty above it, and its surface where the solids say
	var crate := Stack.bake("crate", true)
	check(at(crate, Vector3(0, 0.45, 0)) < -0.1, "the crate is solid at its heart")
	check(at(crate, Vector3(0, 1.06, 0)) > 0.03, "the crate is empty above its top")
	check(absf(at(crate, Vector3(0.45, 0.45, 0))) < 0.012, "the crate's side is at 0.45 m")
	check(absf(at(crate, Vector3(0, 1.0, 0))) < 0.012, "the crate's top is at 1.0 m, the town's step")
	# a ball: the pot's leaves are round, so neighbouring slices differ and the blend has work to do
	var pot := Stack.bake("pot", true)
	check(at(pot, Vector3(0, 0.2, 0)) < 0.0 and at(pot, Vector3(0.4, 0.2, 0)) > 0.0, "the pot is solid inside and empty outside")
	return true


## The distance to the solid at a point, read from the kept slices (nearest texel).
func at(made: Dictionary, p: Vector3) -> float:
	var lo: Vector3 = made["lo"]
	var size: Vector3i = made["size"]
	var vox: float = made["vox"]
	var i := Vector3i(((p - lo) / vox).floor()).clamp(Vector3i.ZERO, size - Vector3i.ONE)
	return (made["data"][i.y] as PackedFloat32Array)[(i.z * size.x + i.x) * 4]


func test_shader() -> bool:
	var names := []
	for u: Dictionary in Stack.SHADER.get_shader_uniform_list():
		names.append(u["name"])
	check(names.has("field_a") and names.has("pal") and names.has("line_px"), "the shader compiles and has its uniforms")
	return true


# ---------- life ----------

func test_nudge() -> bool:
	var s := pile("crate")
	s.nudge(1.0, s.global_position + Vector3(-3, 0, 0))      # hit from the left
	var peak := 0.0
	var first := 0.0
	var lowest := 0.0
	for i in 60:
		s.advance(1.0 / 60.0)
		var x: float = s.slice_pose(1.0)["offset"].x
		if i == 1:
			first = x
		peak = maxf(peak, x)
		lowest = minf(lowest, x)
	check(first > 0.0, "a nudge from the left rocks the top to the right")
	check(absf(peak - 0.14 * s.tall) < 0.03 * s.tall, "a nudge of 1 swings the top a seventh of the height (%.3f of %.3f)" % [peak, s.tall])
	check(absf(s.slice_pose(0.0)["offset"].x) < 0.0001, "the foot stays where it is")
	check(lowest < -0.002, "the top swings back past the middle: it wobbles (%.3f)" % lowest)
	run(s, 3.0)
	check((s.slice_pose(1.0)["offset"] as Vector2).length() < 0.002, "the wobble dies away in 3 seconds")
	done(s)
	return true


func test_squash() -> bool:
	var s := pile("pot")
	s.squash(0.3)
	var lowest := s.tall
	var worst := 0.0
	for i in 60:
		s.advance(1.0 / 60.0)
		var top: Dictionary = s.slice_pose(1.0)
		lowest = minf(lowest, top["y"])
		worst = maxf(worst, absf(float(top["wide"]) * float(top["wide"]) * float(top["y"]) / s.tall - 1.0))
	check(absf(lowest - 0.7 * s.tall) < 0.02 * s.tall, "a squash of 0.3 takes 30 percent off the height (%.3f of %.3f)" % [lowest, s.tall])
	check(worst < 0.0001, "the volume stays the same while it squashes (%.6f)" % worst)
	run(s, 3.0)
	check(absf(float(s.slice_pose(1.0)["y"]) - s.tall) < 0.002, "it comes back to its height")
	done(s)
	return true


func test_lean() -> bool:
	var s := pile("barrel")
	var body: Node3D = s.get_parent()
	var speed := 0.0
	var behind := 0.0
	for i in 30:                                 # half a second of speeding up to the right
		speed += 8.0 / 60.0
		body.position.x += speed / 60.0
		s.advance(1.0 / 60.0)
		behind = minf(behind, s.slice_pose(1.0)["offset"].x)
	check(behind < -0.02, "the top lags behind while the body speeds up (%.3f)" % behind)
	var ahead := 0.0
	for i in 40:                                 # a dead stop
		s.advance(1.0 / 60.0)
		ahead = maxf(ahead, s.slice_pose(1.0)["offset"].x)
	check(ahead > 0.02, "the top swings on ahead when the body stops (%.3f)" % ahead)
	run(s, 3.0)
	check((s.slice_pose(1.0)["offset"] as Vector2).length() < 0.002, "and it settles")
	done(s)
	return true


func test_twist() -> bool:
	var s := pile("crate")
	s.heading = 1.2
	run(s, 0.05)
	check(s.rotation.y > 0.6, "the foot turns almost at once (%.2f of 1.2)" % s.rotation.y)
	check(float(s.slice_pose(1.0)["turn"]) < -0.15, "the top lags behind the foot (%.2f)" % float(s.slice_pose(1.0)["turn"]))
	var past := false
	for i in 60:
		s.advance(1.0 / 60.0)
		past = past or float(s.slice_pose(1.0)["turn"]) > 0.01
	check(past, "the top swings past the foot before it settles")
	run(s, 3.0)
	check(absf(s.rotation.y - 1.2) < 0.01 and absf(float(s.slice_pose(1.0)["turn"])) < 0.01, "and both end at the heading")
	s.heading = 3.0
	run(s, 3.0)
	s.heading = -3.0                             # 0.28 radians further on, not 6 back
	var most := 0.0
	for i in 120:
		s.advance(1.0 / 60.0)
		most = maxf(most, absf(float(s.slice_pose(1.0)["turn"])))
	check(most < 0.4, "a heading that wraps round turns the short way (%.2f)" % most)
	done(s)
	return true


func test_hung() -> bool:
	var s := pile("bell")
	s.nudge(1.0, s.global_position + Vector3(0, 0, 3))
	run(s, 0.1)
	check((s.slice_pose(1.0)["offset"] as Vector2).length() < 0.0001, "a hung thing's top is held")
	check((s.slice_pose(0.0)["offset"] as Vector2).length() > 0.01, "and its foot swings")
	done(s)
	return true


func test_no_write_back() -> bool:
	var s := pile("washer")
	var body: Node3D = s.get_parent()
	body.position = Vector3(3, 1, -2)
	body.rotation = Vector3(0.1, 0.7, 0.0)
	s.advance(1.0 / 60.0)
	var before := body.transform
	var mine := s.position
	s.heading = 2.0
	s.nudge(2.0, Vector3.ZERO)
	s.squash(0.4)
	run(s, 2.0)
	check(body.transform == before, "the body it hangs under is never moved or turned")
	check(s.position == mine and s.scale == Vector3.ONE, "the pile does not move or scale its own node")
	done(s)
	return true


func test_limits() -> bool:
	var s := pile("lamp")
	s.nudge(80.0, s.global_position + Vector3(1, 0, 1))
	s.squash(5.0)
	s.advance(1.0)                               # one very slow frame
	var worst := 0.0
	var lowest := 1.0
	for i in 120:
		s.advance(1.0 / 60.0)
		worst = maxf(worst, (s.slice_pose(1.0)["offset"] as Vector2).length())
		lowest = minf(lowest, float(s.slice_pose(1.0)["y"]) / s.tall)
	check(is_finite(worst) and worst <= minf(0.3 * s.tall, 0.4), "a huge nudge keeps the pile inside its drawn box (%.3f)" % worst)
	check(lowest >= 0.5, "a huge squash stops at half the height (%.2f)" % lowest)
	done(s)
	return true


func test_cost() -> bool:
	var s := pile("crate")
	s.nudge(1.0, Vector3(5, 0, 0))
	var t := Time.get_ticks_usec()
	for i in 2000:
		s.advance(1.0 / 60.0)
	var each := (Time.get_ticks_usec() - t) / 2000.0
	print("one pile's springs cost %.1f microseconds a frame" % each)
	check(each < 150.0, "a pile's springs cost under 150 microseconds a frame (%.1f)" % each)
	done(s)
	return true


# ---------- loose things as rigid bodies ----------

## Every loose kind is thrown spinning onto a floor. It has three seconds to come to rest, it may not sink into the
## floor, and its look may not come away from its body.
func test_loose() -> bool:
	print("physics engine: ", ProjectSettings.get_setting("physics/3d/physics_engine", "DEFAULT"))
	var floor := StaticBody3D.new()
	floor.collision_layer = 1
	var ground := BoxShape3D.new()
	ground.size = Vector3(80, 1, 30)
	var col := CollisionShape3D.new()
	col.shape = ground
	col.position.y = -0.5
	floor.add_child(col)
	root.add_child(floor)
	Stack.ground_mask = 1
	var bodies: Array[RigidBody3D] = []
	var kinds: Array[String] = ["tin", "pot", "crate", "barrel", "fish", "big_fish"]
	for i in kinds.size():
		var b := Stack.body(kinds[i])
		b.position = Vector3(i * 5.0 - 12.0, 1.5, 0)
		b.rotation = Vector3(0.4, 0.0, 0.3)
		b.linear_velocity = Vector3(1.5, 0, 0.5)
		b.angular_velocity = Vector3(2, 1, -3)
		root.add_child(b)
		(b.get_node("look") as Stack).set_process(false)
		check(b.collision_layer == 8, "%s is on layer 4, loose things" % kinds[i])
		check(b.get_child_count() >= 2, "%s has a collider and a look" % kinds[i])
		bodies.append(b)
	var low: Array[float] = []
	var apart: Array[float] = []
	var give: Array[float] = []
	var rest: Array[float] = []
	low.resize(kinds.size()); low.fill(9.0)
	var middle: Array[float] = []
	middle.resize(kinds.size()); middle.fill(9.0)
	apart.resize(kinds.size()); apart.fill(0.0)
	give.resize(kinds.size()); give.fill(0.0)
	rest.resize(kinds.size()); rest.fill(-1.0)
	for step in 180:
		await physics_frame
		for i in kinds.size():
			var b := bodies[i]
			var look := b.get_node("look") as Stack
			look.advance(1.0 / 60.0)
			var top := Vector3(0, look.tall, 0)
			low[i] = minf(low[i], lowest_point(b))
			middle[i] = minf(middle[i], (b.global_transform * look._mid).y)
			# where the body puts the foot and the top of the pile, against where the look draws its frame
			apart[i] = maxf(apart[i], maxf(look.global_position.distance_to(b.global_position),
				(look.global_transform * top).distance_to(b.global_transform * top)))
			# and how far the springs then move the free end inside that frame
			var pose: Dictionary = look.slice_pose(1.0)
			give[i] = maxf(give[i], maxf((pose["offset"] as Vector2).length(), absf(float(pose["y"]) - look.tall)))
			var still := b.sleeping or (b.linear_velocity.length() < 0.05 and b.angular_velocity.length() < 0.3)
			if not still:
				rest[i] = -1.0
			elif rest[i] < 0.0:
				rest[i] = (step + 1) / 60.0
	for i in kinds.size():
		var look := bodies[i].get_node("look") as Stack
		var slice: float = Stack.bake(kinds[i])["vox"]
		check(rest[i] > 0.0, "%s comes to rest within 3 seconds (%.2f s)" % [kinds[i], rest[i]])
		var lies := lowest_point(bodies[i])
		check(middle[i] > 0.0, "%s never goes through the floor (its middle stays %.3f m above it)" % [kinds[i], middle[i]])
		check(lies > -0.02 and lies < 0.03, "%s lies on the floor at rest, neither sunk nor floating (%.3f m)" % [kinds[i], lies])
		check(low[i] > -0.12, "%s digs in less than 12 cm on its hardest hit (%.3f m)" % [kinds[i], low[i]])
		check(apart[i] <= slice, "%s: the look stays within a slice (%.3f m) of its body (%.4f m)" % [kinds[i], slice, apart[i]])
		check(give[i] <= 0.07 * look.tall + slice, "%s: the springs give the free end at most 7%% of its height (%.3f m of %.2f)" % [kinds[i], give[i], look.tall])
		print("  %-9s rest %.2f s   at rest %.3f m from the floor   deepest in a hit %.3f m   look to body %.4f m   spring give %.3f m (%.1f slices)" % [kinds[i], rest[i], lies, low[i], apart[i], give[i], give[i] / slice])
		bodies[i].free()
	var post := Stack.body("lamp")
	root.add_child(post)
	post.apply_impulse(Vector3(50, 0, 0), Vector3(0, 2, 0))
	for step in 30:
		await physics_frame
	check(post.position.is_zero_approx() and post.basis.y.is_equal_approx(Vector3.UP), "a lamp that is hit stays where it is, upright")
	post.free()
	var rung := Stack.body("bell")
	check(rung.freeze, "a bell stays on its hook")
	rung.free()
	floor.free()
	Stack.ground_mask = 0
	return true


## The lowest point of a body's colliders, in the world.
func lowest_point(b: RigidBody3D) -> float:
	var lowest := 1e9
	for child in b.get_children():
		var col := child as CollisionShape3D
		if col == null:
			continue
		var t := col.global_transform
		var up := t.basis.y.normalized()
		var shape := col.shape
		if shape is BoxShape3D:
			var half: Vector3 = (shape as BoxShape3D).size * 0.5
			lowest = minf(lowest, t.origin.y - absf(t.basis.x.y) * half.x - absf(t.basis.y.y) * half.y - absf(t.basis.z.y) * half.z)
		elif shape is SphereShape3D:
			lowest = minf(lowest, t.origin.y - (shape as SphereShape3D).radius)
		elif shape is CylinderShape3D:
			var cyl := shape as CylinderShape3D
			lowest = minf(lowest, t.origin.y - absf(up.y) * cyl.height * 0.5 - cyl.radius * sqrt(maxf(1.0 - up.y * up.y, 0.0)))
		elif shape is CapsuleShape3D:
			var cap := shape as CapsuleShape3D
			lowest = minf(lowest, t.origin.y - absf(up.y) * (cap.height * 0.5 - cap.radius) - cap.radius)
		elif shape is ConvexPolygonShape3D:
			for p: Vector3 in (shape as ConvexPolygonShape3D).points:
				lowest = minf(lowest, (t * p).y)
	return lowest
