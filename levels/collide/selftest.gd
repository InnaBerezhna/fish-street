extends SceneTree
## Proves collide.gd with a plain capsule under Jolt. Exits 1 on failure. Run as in README.md.

const Collide := preload("res://levels/collide/collide.gd")
const TownScript := preload("res://levels/town.gd")
const Nav := preload("res://levels/nav.gd")
const M := preload("res://levels/metrics.gd")

const DT := 1.0 / 60.0

var town: TownScript
var made: Dictionary
var world: Node3D
var nav: Nav
var failed := 0
var wet := {}


func _initialize() -> void:
	if str(ProjectSettings.get_setting("physics/3d/physics_engine")) != "Jolt Physics":
		_under_jolt()
		return
	town = TownScript.new()
	town.load_places()
	ok(town.errors.is_empty(), "the town loads: %s" % str(town.errors))
	world = Node3D.new()
	root.add_child(world)
	made = Collide.build(town, world)
	made.sea.body_entered.connect(func(b: Node3D) -> void: wet[b] = true)
	nav = Nav.new()
	nav.build(town)
	physics_frame.connect(OS.delay_msec.bind(2))       # a breath for Jolt's workers, or --fixed-fps outruns them and it warns
	await physics_frame
	print("engine: %s, town %d x %d" % [ProjectSettings.get_setting("physics/3d/physics_engine"), town.w, town.d])
	print("5. bodies %d, shapes %d (%d gates, %d stair flights), build %.1f ms" % [made.bodies, made.shapes, made.gates.size(), Collide.flights(town).size(), made.ms])
	await drops()
	await routes()
	await railings()
	await sea()
	await stairs()
	await gates()
	print("RESULT: %s (%d failed)" % ["FAIL" if failed > 0 else "PASS", failed])
	quit(1 if failed > 0 else 0)


## In a project that does not set Jolt (the setting is read before any script runs), run again in a
## throwaway project that sets it and links levels/.
func _under_jolt() -> void:
	var dir := OS.get_cache_dir().path_join("collide-jolt-%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(dir.path_join("project.godot"), FileAccess.WRITE)
	f.store_string("config_version=5\n\n[physics]\n\n3d/physics_engine=\"Jolt Physics\"\n")
	f.close()
	var link := dir.path_join("levels")
	DirAccess.open(dir).create_link(ProjectSettings.globalize_path("res://levels"), link)
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--fixed-fps", "60", "--path", dir, "--script", "res://levels/collide/selftest.gd"], out, true)
	var text: String = out[0]
	print(text)
	DirAccess.remove_absolute(link)
	DirAccess.remove_absolute(dir.path_join("project.godot"))
	DirAccess.remove_absolute(dir)
	var errs := RegEx.create_from_string("SCRIPT ERROR|(^|\\n)ERROR|Parse Error")
	quit(1 if code != 0 or errs.search(text) != null or not text.contains("RESULT: PASS") else 0)


func ok(good: bool, what: String) -> void:
	if not good:
		failed += 1
		push_error("FAIL " + what)


func cat(at: Vector3) -> CharacterBody3D:
	var c := CharacterBody3D.new()
	c.collision_layer = 2
	c.collision_mask = 1
	c.floor_max_angle = deg_to_rad(50)
	c.floor_snap_length = 0.2
	var cs := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = M.R
	s.height = 0.7
	cs.shape = s
	cs.position.y = 0.35                   # the body's origin is its feet
	c.add_child(cs)
	c.position = at
	world.add_child(c)
	return c


func move(c: CharacterBody3D, vx: float, vz: float) -> void:
	var vy := c.velocity.y
	if not c.is_on_floor() or vy > 0.0:
		vy -= M.G * (M.FALL if vy < 0.0 else 1.0) * DT
	else:
		vy = -1.0
	c.velocity = Vector3(vx, vy, vz)
	c.move_and_slide()


func centre(i: int, y: float) -> Vector3:
	return Vector3(i % town.w + 0.5, y, i / town.w + 0.5)


func stair(i: int) -> bool:
	return town.cell[i] == TownScript.STAIRS


## Where a cat stands on the middle of a node's tile, by the level data.
func floor_of(a: int) -> float:
	return float(nav.n_y[a])


func drops() -> void:
	var spots: Array = []                  # [node, label]
	for th: Dictionary in town.things_of(["sleep"]):
		var a := nav.node_at(th.x, th.z, th.y)
		ok(a >= 0, "no floor under %s's sleeping place" % th.tag)
		if a >= 0:
			spots.append([a, "%s's sleep at %d,%d" % [th.tag, th.x, th.z]])
	var sleeps := spots.size()
	ok(sleeps >= 4, "four sleeping places, found %d" % sleeps)
	var pool: Array = []
	for a in nav.n:
		if town.cell[nav.n_cell[a]] != TownScript.GATE:
			pool.append(a)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 300:
		var a: int = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		spots.append([a, "tile %d,%d y %d" % [nav.n_cell[a] % town.w, nav.n_cell[a] / town.w, nav.n_y[a]]])
	var cats: Array = []
	for s: Array in spots:
		var p := centre(nav.n_cell[s[0]], floor_of(s[0]))
		var ramp := p.y - 0.5 + Collide.LEAD if stair(nav.n_cell[s[0]]) and nav.n_class[s[0]] != 3 else p.y
		var h := Collide.height_at(town, p.x, p.z, p.y + 0.01)
		ok(absf(h - ramp) < 0.001, "height_at says %.3f, the data says %.3f: %s" % [h, ramp, s[1]])
		var roofed := false
		for t: Dictionary in town.thin.get(nav.n_cell[s[0]], []):
			roofed = roofed or (t.y > nav.n_y[s[0]] and t.y - nav.n_y[s[0]] < 2)
		cats.append(p + Vector3(0, 0.05 if roofed else 0.25, 0))
	for from in range(0, cats.size(), 40):      # in batches: hundreds at once overruns Jolt's job pool
		var batch: Array = []
		for k in range(from, mini(from + 40, cats.size())):
			cats[k] = cat(cats[k])
			batch.append(cats[k])
		for tick in 90:
			await physics_frame
			for c: CharacterBody3D in batch:
				move(c, 0, 0)
		for c: CharacterBody3D in batch:
			c.process_mode = Node.PROCESS_MODE_DISABLED
	var worst := 0.0
	var good := 0
	var on_stairs := 0
	for k in cats.size():
		var c: CharacterBody3D = cats[k]
		var a: int = spots[k][0]
		var want := floor_of(a)
		if stair(nav.n_cell[a]) and nav.n_class[a] != 3:
			on_stairs += 1
		var off := absf(c.position.y - want)
		worst = maxf(worst, off)
		ok(off <= 0.05 and c.is_on_floor(), "%s rests at %.3f, not %.3f" % [spots[k][1], c.position.y, want])
		if off <= 0.05 and c.is_on_floor():
			good += 1
		c.queue_free()
	print("1. drops: %d of %d at rest within 0.05 (%d sleeping places, 300 random tiles, %d of them on stairs), worst %.4f" % [good, cats.size(), sleeps, on_stairs, worst])


## The longest of the quickest ways that stays on one layer (0 ground, 1 ledges, 2 roofs).
func long_way(layer: int) -> PackedInt32Array:
	var allowed := PackedByteArray()
	allowed.resize(nav.n)
	var pool: Array = []
	for a in nav.n:
		if nav.layer(a) == layer and (layer > 0 or nav.n_class[a] <= 1):
			allowed[a] = 1
			pool.append(a)
	var forbid := Nav.CLAW | Nav.BOUNCE | Nav.HARD          # a capsule has no claws
	if layer == 0:
		forbid |= Nav.JUMP
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var best := PackedInt32Array()
	var best_score := -1
	for k in 60:
		var r := nav.search([pool[rng.randi_range(0, pool.size() - 1)]], {"ok": allowed, "forbid": forbid})
		var far := -1
		for a: int in pool:
			if r.dist[a] >= 0 and (far < 0 or r.dist[a] > r.dist[far]):
				far = a
		var p := nav.path(r.prev, far)
		var score := p.size() + 10 * mini(jumps(p), 12)
		if score > best_score:
			best_score = score
			best = p
	return best


func jumps(p: PackedInt32Array) -> int:
	var n := 0
	for k in range(1, p.size()):
		if nav.edge_flags(p[k - 1], p[k]) & Nav.JUMP:
			n += 1
	return n


## One move of a way. Walks at 4 tiles a second; jumps with the controller's gravity and at most its run and its rise.
func go(c: CharacterBody3D, to: Vector3, jump: bool) -> bool:
	var flat := Vector2(to.x - c.position.x, to.z - c.position.z)
	var air := 0.0
	if jump:
		var dh := to.y - c.position.y
		var rise := maxf(dh, 0.0) + 0.5
		while true:
			air = sqrt(2.0 * rise / M.G) + sqrt(2.0 * maxf(rise - dh, 0.0) / (M.G * M.FALL))
			if flat.length() / air <= M.RUN or rise >= M.JUMP_H:
				break
			rise = minf(rise + 0.25, M.JUMP_H)
		c.velocity.y = sqrt(2.0 * M.G * rise)
	var floor_y := minf(c.position.y, to.y) - 3.0
	var limit := int((air if jump else flat.length() / 1.5) / DT) + 60     # a slope slows a walk
	for tick in limit:
		await physics_frame
		var d := Vector2(to.x - c.position.x, to.z - c.position.z)
		var v := d / maxf(air - tick * DT, DT) if jump else d / DT
		v = v.limit_length(M.RUN if jump else 4.0)
		move(c, v.x, v.y)
		d = Vector2(to.x - c.position.x, to.z - c.position.z)
		if c.position.y < floor_y:
			return false                   # fell
		if c.is_on_floor() and absf(c.position.y - to.y) < 0.35 and d.length() < (0.35 if jump else 0.1) and (not jump or tick > 3):
			return true
	return false


func routes() -> void:
	for layer in 3:
		var p := long_way(layer)
		var name: String = ["on the ground", "along ledges", "over roofs"][layer]
		ok(p.size() > 5 and (layer == 0 or jumps(p) > 0), "no way %s worth walking" % name)
		var c := cat(centre(nav.n_cell[p[0]], floor_of(p[0]) + 0.05))
		var done := 0
		for k in range(1, p.size()):
			var to := centre(nav.n_cell[p[k]], floor_of(p[k]))
			var good: bool = await go(c, to, nav.edge_flags(p[k - 1], p[k]) & Nav.JUMP != 0)
			if not good:
				ok(false, "way %s stuck at move %d, toward %s, the capsule is at %s" % [name, k, to, c.position])
				break
			done += 1
		var a := p[0]
		var b := p[p.size() - 1]
		print("2. way %s: %d of %d moves (%d jumps), from %d,%d y %d to %d,%d y %d" % [name, done, p.size() - 1, jumps(p),
			nav.n_cell[a] % town.w, nav.n_cell[a] / town.w, nav.n_y[a], nav.n_cell[b] % town.w, nav.n_cell[b] / town.w, nav.n_y[b]])
		c.queue_free()


## A flat tile of ground beside (x, z) in one of four directions, lower than `under`.
func beside(x: int, z: int, under: float) -> Array:
	var out: Array = []
	for dir: Vector2i in Collide.UP:
		var n := Vector2i(x, z) - dir
		if town.inside(n.x, n.y):
			var j := town.idx(n.x, n.y)
			if town.is_ground(j) and not stair(j) and town.cell[j] != TownScript.GATE and town.top[j] <= under and not town.thin.has(j):
				out.append([j, Vector3(dir.x, 0, dir.y)])
	return out


## Walks a capsule from tile j toward dir for `ticks` and returns how far it got, in tiles.
func push_at(j: int, dir: Vector3, ticks: int) -> Array:
	var from := centre(j, town.top[j] + 0.02)
	var c := cat(from)
	for tick in ticks:
		await physics_frame
		move(c, dir.x * 4.0, dir.z * 4.0)
	return [(c.position - from).dot(dir), c]


func railings() -> void:
	var sides := 0
	var held := 0
	var tops := 0
	var stood := 0
	for i in town.w * town.d:
		if town.block_name(i) != "railing":
			continue
		var p := centre(i, town.top[i])
		var c := cat(p + Vector3(0, 0.25, 0))
		for tick in 40:
			await physics_frame
			move(c, 0, 0)
		tops += 1
		if absf(c.position.y - p.y) <= 0.05 and c.is_on_floor():
			stood += 1
		c.queue_free()
		for s: Array in beside(i % town.w, i / town.w, town.top[i] - 1):
			var r: Array = await push_at(s[0], s[1], 45)
			sides += 1
			if r[0] <= 0.5 - M.R + 0.03:          # its front never passes the railing's face
				held += 1
			r[1].queue_free()
	ok(tops > 0 and stood == tops, "%d of %d railing tops hold a capsule" % [stood, tops])
	ok(sides > 0 and held == sides, "%d of %d walks into a railing stopped" % [held, sides])
	print("3. railing: %d of %d walks stopped, %d of %d tops stood on" % [held, sides, stood, tops])


func sea() -> void:
	var kerbed := {}
	for th: Dictionary in town.things_of(["kerb"]):
		for x in range(th.x, th.x + th.w):
			for z in range(th.z, th.z + th.d):
				kerbed[town.idx(x, z)] = true
	var open := -1
	var lip := -1
	for i in town.w * town.d:
		var south := i + town.w
		if south >= town.w * town.d or town.cell[south] != TownScript.SEA or not town.is_ground(i) or stair(i) or town.thin.has(i):
			continue
		if kerbed.has(i):
			lip = i if lip < 0 else lip
		elif open < 0 and town.cell[i] == TownScript.LANE:
			open = i
	ok(open >= 0 and lip >= 0, "a quay edge with and without a kerb")
	if open < 0 or lip < 0:
		return
	var r: Array = await push_at(open, Vector3(0, 0, 1), 60)
	ok(wet.has(r[1]), "walking off the quay at %d,%d did not set off the sea" % [open % town.w, open / town.w])
	print("4. sea: walking off %d,%d set off the trigger: %s (capsule at y %.2f)" % [open % town.w, open / town.w, wet.has(r[1]), r[1].position.y])
	r[1].queue_free()
	r = await push_at(lip, Vector3(0, 0, 1), 60)
	ok(not wet.has(r[1]) and r[0] < 0.5, "a kerb did not stop a walk at %d,%d" % [lip % town.w, lip / town.w])
	print("4. kerb: a walk at %d,%d stopped %.2f on, dry: %s" % [lip % town.w, lip / town.w, r[0], not wet.has(r[1])])
	r[1].queue_free()


func stairs() -> void:
	var all: Array = Collide.flights(town)
	var climbed := 0
	for f: Dictionary in all:
		var up: Vector2i = Collide.UP[f.dir - 1]
		var first := Vector2i(f.x, f.z)
		var y0 := float(f.low)
		var from := Vector3(first.x - up.x * 0.3 + 0.5, y0 + 0.2, first.y - up.y * 0.3 + 0.5)
		var last: Vector2i = first + up * (int(f.len) - 1)
		var to := Vector3(last.x + 0.5, y0 + f.len, last.y + 0.5)
		var c := cat(from)
		var gate := false
		for k in f.len:
			var t: Vector2i = first + up * k
			gate = gate or town.cell[town.idx(t.x, t.y)] == TownScript.GATE
		if gate:                                   # shut gates are tried by gates()
			for g: PhysicsBody3D in made.gates:
				c.add_collision_exception_with(g)
		var good: bool = await go(c, to, false)
		ok(good, "stairs at %d,%d (%d tiles, dir %d): the capsule stops at %s, not %s" % [f.x, f.z, f.len, f.dir, c.position, to])
		if good:
			climbed += 1
		c.queue_free()
	print("stairs: %d of %d flights walked up with no jump" % [climbed, all.size()])
	var space := world.get_world_3d().direct_space_state
	var agree := 0
	var asked := 0
	for f: Dictionary in all:                   # height_at against a ray, away from the tile middles
		var up: Vector2i = Collide.UP[f.dir - 1]
		for k in int(f.len) * 5:
			var p := Vector2(f.x + 0.5, f.z + 0.5) + Vector2(up) * (k * 0.2 - 0.4)
			var want: float = f.low + minf(k * 0.2 + 0.1 + Collide.LEAD, f.len)
			var h := Collide.height_at(town, p.x, p.y, want + 0.01)
			var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, want + 0.5, p.y), Vector3(p.x, want - 1.0, p.y), 1)
			var hit := space.intersect_ray(q)
			asked += 1
			if not hit.is_empty() and absf(hit.position.y - h) < 0.02:
				agree += 1
	ok(agree == asked, "height_at agrees with the solid ground on %d of %d stair points" % [agree, asked])
	print("height_at: %d of %d stair points agree with a ray within 0.02" % [agree, asked])


func gates() -> void:
	var shut := 0
	for g: AnimatableBody3D in made.gates:
		var cs: CollisionShape3D = g.get_child(0)
		var size: Vector3 = cs.shape.size
		var dir := Vector3(0, 0, -1) if size.x >= size.z else Vector3(1, 0, 0)
		var at := Vector3(g.position.x, 0, g.position.z) - dir * 1.0
		if size.x >= size.z:
			at.x = floorf(g.position.x - size.x / 2.0) + 0.5
		else:
			at.z = floorf(g.position.z - size.z / 2.0) + 0.5
		var h := Collide.height_at(town, at.x, at.z, g.position.y + 1.5)
		if is_nan(h):
			dir = -dir
			at -= dir * 2.0
			h = Collide.height_at(town, at.x, at.z, g.position.y + 1.5)
		var c := cat(Vector3(at.x, h + 0.15, at.z))
		for tick in 50:
			await physics_frame
			move(c, dir.x * 4.0, dir.z * 4.0)
		var got := Vector3(c.position.x - at.x, 0, c.position.z - at.z).dot(dir)
		var good := got < 1.0
		ok(good, "%s did not stop a walk (%.2f)" % [g.name, got])
		if good:
			shut += 1
		c.queue_free()
	print("gates: %d of %d stop a walk while shut" % [shut, made.gates.size()])
