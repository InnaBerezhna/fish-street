extends SceneTree
## Saves the stack's pictures into shots/stack.
##   Godot --path . --resolution 320x180 --script res://look/stack/shots.gd              every picture
##   Godot --path . --resolution 320x180 --script res://look/stack/shots.gd -- first     only those whose name contains "first"
## The knock pictures need a project that runs Jolt (physics/3d/physics_engine), as the jam repository does.
## Each picture is drawn in its own off-screen view of 1920 by 1080, so the window can stay small.

const Stack := preload("res://look/stack/stack.gd")
const SIZE := Vector2i(1920, 1080)

var out := ""
var only := PackedStringArray()


func _initialize() -> void:
	out = ProjectSettings.globalize_path("res://shots/stack")
	DirAccess.make_dir_recursive_absolute(out)
	only = OS.get_cmdline_user_args()
	await process_frame
	for shot: String in ["first_close", "first_game", "turn_strip", "wobble_strip", "things", "washer_sides", "game_size", "sort_proof", "sort_rail", "sort_veil", "with_tux", "tux_stack_vs_mesh", "knock_tin", "knock_crate", "knock_pot"]:
		var wanted := only.is_empty()
		for part in only:
			wanted = wanted or shot.contains(part)
		if wanted:
			await call(shot)
	quit(0)


# ---------- the stage ----------

## An off-screen view with the game camera's lens. `ground` null leaves plain cream paper.
func stage(ground: Variant = null, size := SIZE) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = size
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Stack.CREAM
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	var cam := Camera3D.new()
	cam.name = "cam"
	cam.fov = 40.0
	cam.near = 0.05
	cam.far = 400.0
	cam.environment = env
	vp.add_child(cam)
	if ground != null:
		var g := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(200, 200)
		g.mesh = plane
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = ground
		g.material_override = m
		vp.add_child(g)
	return vp


## Points the view's camera the way the game does: 27.6 degrees down, one screen 31 metres wide at zoom 1.
## A zoom of 0.33 is the three-times zoom.
func aim(vp: SubViewport, target: Vector3, zoom := 1.0, swing_degrees := 0.0) -> void:
	var cam: Camera3D = vp.get_node("cam")
	cam.look_at_from_position(target + Vector3(0, 11.24, 21.54).rotated(Vector3.UP, deg_to_rad(swing_degrees)) * zoom, target, Vector3.UP)


func put(vp: SubViewport, kind: String, at: Vector3, heading := 0.0) -> MeshInstance3D:
	var t := Time.get_ticks_msec()
	var fresh := not Stack._made.has(kind)
	var s := Stack.make(kind)
	if fresh:
		print("baked %s in %d ms, %s" % [kind, Time.get_ticks_msec() - t, Stack._made[kind]["size"]])
	s.position = at
	s.heading = heading
	vp.add_child(s)
	return s


func grab(vp: SubViewport) -> Image:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	return vp.get_texture().get_image()


func save(img: Image, name: String) -> void:
	img.save_png(out.path_join(name + ".png"))
	print("saved ", name)


# ---------- the pictures ----------

func first_close() -> void:
	var vp := stage()
	put(vp, "crate", Vector3(-1.1, 0, 0), 0.5)
	put(vp, "pot", Vector3(1.0, 0, 0), 0.0)
	aim(vp, Vector3(0, 0.45, 0), 0.2)
	save(await grab(vp), "first-close")
	vp.queue_free()


func first_game() -> void:
	var vp := stage(Stack.SAND)
	put(vp, "crate", Vector3(-1.1, 0, 0), 0.5)
	put(vp, "pot", Vector3(1.0, 0, 0), 0.0)
	put(vp, "crate", Vector3(-4.0, 0, -1.0), 0.0)
	put(vp, "pot", Vector3(4.0, 0, 1.0), 0.0)
	aim(vp, Vector3(0, 1.5, 0), 1.0)
	save(await grab(vp), "first-game")
	vp.queue_free()


## Runs a pile's springs by hand for `seconds`, in steps of a 60th.
func run(s: MeshInstance3D, seconds: float) -> void:
	s.set_process(false)
	for i in roundi(seconds * 60.0):
		s.advance(1.0 / 60.0)


## A grid of cells drawn one after another in one small view. `draw` is called with the cell's number before each.
func strip(vp: SubViewport, cells: int, cols: int, draw: Callable) -> Image:
	var rows := ceili(cells / float(cols))
	var sheet := Image.create_empty(vp.size.x * cols, vp.size.y * rows, false, Image.FORMAT_RGBA8)
	for i in cells:
		draw.call(i)
		var img: Image = await grab(vp)
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, vp.size), Vector2i((i % cols) * vp.size.x, (i / cols) * vp.size.y))
	return sheet


## The crate turned through eight headings at the three-times zoom, to look for stripes, steps and broken lines.
func turn_strip() -> void:
	var vp := stage(null, Vector2i(480, 540))
	var s := put(vp, "crate", Vector3.ZERO)
	var p := put(vp, "pot", Vector3(1.0, 0, 0.3))
	aim(vp, Vector3(0.35, 0.45, 0), 0.5 / 3.0)
	save(await strip(vp, 8, 4, func(i: int) -> void:
		s.heading = i * TAU / 8.0
		p.heading = i * TAU / 8.0
		run(s, 3.0)
		run(p, 3.0)), "turn-strip")
	vp.queue_free()


## Six moments after a landing: the squash, the rebound and the wobble dying away.
func wobble_strip() -> void:
	var vp := stage(null, Vector2i(640, 540))
	var s := put(vp, "crate", Vector3(-0.6, 0, 0), 0.5)
	var p := put(vp, "pot", Vector3(0.7, 0, 0), 0.0)
	aim(vp, Vector3(0, 0.5, 0), 0.5 / 2.4)
	run(s, 0.1)
	run(p, 0.1)
	var times := [0.0, 0.05, 0.1, 0.17, 0.27, 0.6]
	var now := [0.0]
	s.squash(0.3)
	p.squash(0.3)
	s.nudge(1.0, Vector3(-3, 0, 0))
	p.nudge(1.0, Vector3(-3, 0, 0))
	save(await strip(vp, 6, 3, func(i: int) -> void:
		run(s, times[i] - now[0])
		run(p, times[i] - now[0])
		now[0] = times[i]), "wobble-strip")
	vp.queue_free()


## Every thing on plain cream, each in its own cell and filling it, so the finish can be judged.
## The small ones stop at four and a half times their size in the game.
func things() -> void:
	var vp := stage(null, Vector2i(384, 540))
	var kinds := ["crate", "barrel", "washer", "pot", "lamp", "boat", "bell", "tin", "fish", "big_fish"]
	var turns := [0.5, 0.0, 0.4, 0.0, -0.5, 0.9, 0.0, 0.3, 0.9, 1.1]
	var shown: Array[MeshInstance3D] = []
	save(await strip(vp, kinds.size(), 5, func(i: int) -> void:
		for old in shown:
			old.queue_free()
		shown.clear()
		var s := put(vp, kinds[i], Vector3.ZERO, turns[i])
		shown.append(s)
		var body: AABB = Stack._made[kinds[i]]["body"]
		aim(vp, s.global_transform * body.get_center(), maxf(body.size.length() * 0.5 * 4.2 / 24.3, 0.5 / 4.5))), "things")
	vp.queue_free()


## The washing machine from the front, each side and behind.
func washer_sides() -> void:
	var vp := stage(null, Vector2i(480, 540))
	var s := put(vp, "washer", Vector3.ZERO)
	aim(vp, Vector3(0, 0.5, 0), 0.5 / 3.0)
	save(await strip(vp, 4, 4, func(i: int) -> void:
		s.heading = [PI, PI + 0.6, PI * 0.5 + 0.3, 0.3][i]
		run(s, 3.0)), "washer-sides")
	vp.queue_free()


## Sixty things at game size on the town's sand, and what they cost to draw: the same view is timed with the
## things hidden, shown, and shown at the three-times zoom.
func game_size() -> void:
	var vp := stage(Stack.SAND)
	var kinds: Array = Stack.KINDS.keys()
	kinds.erase("tux")
	var holder := Node3D.new()
	vp.add_child(holder)
	for i in 60:
		var s := Stack.make(kinds[(i + i / 10 * 3) % kinds.size()])
		s.position = Vector3((i % 10 - 4.5) * 2.9, 0, (i / 10 - 2.5) * 2.5)
		s.heading = i * 0.7
		holder.add_child(s)
	aim(vp, Vector3(0, 0.6, 0), 1.0)
	save(await grab(vp), "game-size")
	var rid := vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	for view: Array in [["no things", false, 1.0], ["60 things at game size", true, 1.0], ["the same at the three-times zoom", true, 0.33]]:
		holder.visible = view[1]
		for shade in vp.find_children("shade", "MeshInstance3D", true, false):
			shade.visible = view[1]
		aim(vp, Vector3(0, 0.6, 0), view[2])
		for i in 20:
			await process_frame
		var gpu := 0.0
		var cpu := 0.0
		for i in 60:
			await process_frame
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid)
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
		print("cost, %s: gpu %.2f ms, render cpu %.2f ms a frame, %d draw calls, 1920x1080, MSAA 8x" % [view[0], gpu / 60.0,
			cpu / 60.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	for kind: String in kinds:
		var made: Dictionary = Stack._made[kind]
		var size: Vector3i = made["size"]
		print("cost, %s: %d slices of %d x %d, %.1f MB of slices shared by every %s" % [kind, size.y, size.x, size.z,
			size.x * size.y * size.z * 16 / 1048576.0, kind])
	vp.queue_free()


# ---------- beside the rest of the look kit ----------

## A stage lit and paved by the look kit itself (look.gd), so a stack is seen in the world it has to live in:
## the kit's sun and sky, its shadows, and its paving on the ground.
func town_stage(size := SIZE) -> SubViewport:
	var kit: GDScript = load("res://look/look.gd")
	var vp := stage(null, size)
	(vp.get_node("cam") as Camera3D).environment = null      # the kit's own sky and tone take over
	kit.call("setup", vp)
	kit.call("light", vp, "noon")
	var ground := Node3D.new()
	ground.name = "ground"
	vp.add_child(ground)
	kit.call("slab", ground, -40.0, 40.0, -1.0, 0.0, -30.0, 30.0, kit.get("STONE"), {"pattern": "paving", "size": Vector2(1.0, 1.0), "pattern_ink": 0.25})
	return vp


## Does a stack sort right among the town and the animals? One view from the game's camera, drawn by day and in
## the fight freeze: a crate half behind a house corner, Tux in front of a barrel and behind a lamp post, a dog's
## sight fan and a bite ring on the ground under a boat, and the kit's own lamp beside the stack lamp at the edge
## of the screen, where every upright leans the same.
func sort_proof() -> void:
	var kit: GDScript = load("res://look/look.gd")
	var town: GDScript = load("res://look/town/kit.gd")
	var marks: GDScript = load("res://look/marks/marks.gd")
	var animal: GDScript = load("res://look/animals/animal.gd")
	var vp := town_stage()
	var house: Node3D = town.call("house", 5, 4, 5, 7)
	house.position = Vector3(-9, 0, -3)
	vp.add_child(house)
	put(vp, "crate", Vector3(-4.35, 0, -5.8), 0.3)             # half of it is behind the house's corner
	put(vp, "barrel", Vector3(1.7, 0, -0.5))
	put(vp, "lamp", Vector3(1.25, 0, 1.5), -0.6)
	var cat := Node3D.new()
	cat.position = Vector3(1.5, 0, 0.45)
	vp.add_child(cat)
	var tux: Node3D = animal.call("make", "tux")
	cat.add_child(tux)
	put(vp, "boat", Vector3(7.2, 0, 1.4), 1.2)
	var dog := Node3D.new()
	dog.position = Vector3(4.0, 0, 2.6)
	dog.rotation.y = 0.3
	vp.add_child(dog)
	dog.add_child(animal.call("make", "terrier") as Node3D)
	marks.call("sight", dog, marks.call("arc", 6.5, 1.0))
	var ring := Node3D.new()
	ring.position = Vector3(7.0, 0, 1.6)
	vp.add_child(ring)
	marks.call("bite", ring, 1.7)
	put(vp, "pot", Vector3(-1.6, 0, 2.2))
	put(vp, "washer", Vector3(-2.2, 0, -1.0), 2.6)            # seen from behind
	put(vp, "big_fish", Vector3(3.2, 0, 4.6), 1.9)
	put(vp, "tin", Vector3(-0.2, 0, 3.6))
	var theirs: Node3D = town.call("lamp", 2.6)
	theirs.position = Vector3(-14.2, 0, 2.5)
	vp.add_child(theirs)
	put(vp, "lamp", Vector3(-12.4, 0, 3.0), 0.0)
	aim(vp, Vector3(0, 1.5, 0), 1.0)
	for i in 40:
		await process_frame
	save(await grab(vp), "sort-proof-day")
	kit.call("set_freeze", 1.0)
	for i in 5:
		await process_frame
	save(await grab(vp), "sort-proof")
	kit.call("set_freeze", 0.0)
	vp.queue_free()


## Two more sorting cases. Both are picture-only: a headless run draws nothing, so there is no depth to read.
## A pot on a balcony, behind its rail.
func sort_rail() -> void:
	var kit: GDScript = load("res://look/look.gd")
	var town: GDScript = load("res://look/town/kit.gd")
	var vp := town_stage()
	kit.call("box", vp.get_node("ground"), Vector3(4, 3.6, 0.4), Vector3(0, 1.8, -0.2), kit.get("WALL"))
	var balcony: Node3D = town.call("balcony", 2.6, 1.0, 3)
	balcony.position = Vector3(-1.3, 1.5, 0)
	vp.add_child(balcony)
	put(vp, "pot", Vector3(-0.6, 1.5, 0.6))
	put(vp, "pot", Vector3(0.6, 1.5, 0.6), 1.0)
	aim(vp, Vector3(0, 1.8, 0.4), 0.17)
	for i in 30:
		await process_frame
	save(await grab(vp), "sort-rail")
	vp.queue_free()


## Things behind a house, with the kit's see-through veil off (left) and on (right). First a wall made of the
## look kit's own solids (sort-veil), then a house from the town kit (sort-veil-town).
func sort_veil() -> void:
	var kit: GDScript = load("res://look/look.gd")
	var town: GDScript = load("res://look/town/kit.gd")
	for name: String in ["sort-veil", "sort-veil-town"]:
		var vp := town_stage(Vector2i(SIZE.x / 2, SIZE.y))
		var house := Node3D.new()
		if name == "sort-veil":
			kit.call("box", house, Vector3(4.6, 2.6, 0.6), Vector3(0, 1.3, -1), kit.get("WALL"))
		else:
			house = town.call("house", 5, 4, 5, 7)
			house.position = Vector3(-2.5, 0, -2)
		vp.add_child(house)
		put(vp, "crate", Vector3(-1.2, 0, -3.2), 0.4)
		var cat: Node3D = load("res://look/animals/animal.gd").call("make", "tux")     # the cat the house hides
		cat.position = Vector3(0.4, 0, -3.0)
		cat.rotation.y = 0.9
		vp.add_child(cat)
		put(vp, "pot", Vector3(1.7, 0, -2.8))
		aim(vp, Vector3(0, 1.4, -1), 0.6)
		for i in 30:
			await process_frame
		save(await strip(vp, 2, 2, func(i: int) -> void:
			kit.call("set_all", house, &"veil", float(i))), name)
		if name == "sort-veil-town":            # the veil beside the town's Ghost, to choose between
			save(await strip(vp, 2, 2, func(i: int) -> void:
				kit.call("set_all", house, &"veil", float(1 - i))
				if i == 1:
					load("res://look/town/ghost.gd").call("on", cat)), "sort-veil-or-ghost")
		vp.queue_free()


## Tux, the flat animal from look/animals, beside a crate, a pot and the big fish on the town's paving: close on
## the left, at game size on the right. The line round a thing has to be the line round the animal, and the shade
## under a thing the shade under the animal.
func with_tux() -> void:
	var animal: GDScript = load("res://look/animals/animal.gd")
	var sheet := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for half in 2:
		var vp := town_stage(Vector2i(SIZE.x / 2, SIZE.y))
		var body := Node3D.new()
		body.position = Vector3(-0.2, 0, 0.5)
		body.rotation.y = -0.5
		vp.add_child(body)
		var tux: Node3D = animal.call("make", "tux")
		body.add_child(tux)
		put(vp, "crate", Vector3(-1.5, 0, -0.2), 0.4)
		put(vp, "pot", Vector3(1.1, 0, -0.3), 0.0)
		put(vp, "big_fish", Vector3(0.9, 0, 1.0), 1.9)
		aim(vp, Vector3(0, 0.45, 0.3), 0.3 if half == 0 else 1.0)
		for i in 30:
			await process_frame
		var img: Image = await grab(vp)
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, vp.size), Vector2i(half * SIZE.x / 2, 0))
		if half == 0:
			print("Tux is %.2f m tall to his line; the things take theirs from an animal %.2f m tall" % [float(tux.get("_base")["tall"]), 0.9])
		vp.queue_free()
	save(sheet, "with-tux")


## Tux twice, for the owner to choose between. Top row: Tux as a stack, from three sides, in the middle of a turn,
## squashed by a landing and stretched on the way back up. Bottom row: the animal from look/animals from the same
## three sides, sneaking, landing and clawing.
func tux_stack_vs_mesh() -> void:
	var cell := Vector2i(320, 540)
	var sheet := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	var turns := [0.45, 1.75, 3.7]

	var vp := stage(Stack.SAND, cell)
	var s := put(vp, "tux", Vector3.ZERO, turns[0])
	aim(vp, Vector3(0, 0.42, 0), 0.17)
	run(s, 0.5)
	for i in 6:
		match i:
			1, 2:
				s.heading = turns[i]
				run(s, 1.5)
			3:
				s.heading = turns[2] + 2.0      # a quick turn: the head is still coming round
				run(s, 0.07)
			4:
				s.heading = turns[0]
				run(s, 1.5)
				s.squash(0.32)
				run(s, 0.06)
			5:
				run(s, 0.12)
		var img: Image = await grab(vp)
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i(i * cell.x, 0))
	vp.queue_free()

	vp = stage(Stack.SAND, cell)
	var animal: GDScript = load("res://look/animals/animal.gd")
	var body := Node3D.new()
	vp.add_child(body)
	var tux: Node3D = animal.call("make", "tux")
	body.add_child(tux)
	var feel: Node = tux.get("feel")
	feel.set("sits", false)
	feel.set("auto_heading", false)
	aim(vp, Vector3(0, 0.42, 0), 0.17)
	for i in 6:
		match i:
			0, 1, 2:
				feel.call("snap_heading", turns[i] - PI * 0.5)      # the animal's 0 looks along +X, the stack's along +Z
			3:
				feel.call("snap_heading", turns[0] - PI * 0.5)
				feel.set("state", "sneak")
			4:
				feel.set("state", "")
				feel.call("feed", Vector3(0, -14, 0), false)
				for n in 4:
					await process_frame
				feel.call("feed", Vector3.ZERO, true)
			5:
				feel.call("act", "claw")
		for n in (6 if i >= 4 else 40):
			await process_frame
		var img: Image = await grab(vp)
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i(i * cell.x, cell.y))
	vp.queue_free()

	# the two rows named, so the picture can be read without this file
	var words := SubViewport.new()
	words.size = SIZE
	words.transparent_bg = true
	words.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(words)
	var lines := ["Tux as a stack: one piece, one draw. From three sides, in a quick turn, squashed by a landing, stretching back up.",
		"Tux as the soft-body animal (look/animals): from three sides, sneaking, landing, clawing. Its legs, tail and face move."]
	for i in 2:
		var label := Label.new()
		label.text = lines[i]
		label.add_theme_font_size_override("font_size", 26)
		label.add_theme_color_override("font_color", Stack.INK)
		label.position = Vector2(28, 18 + i * cell.y)
		words.add_child(label)
	var text: Image = await grab(words)
	text.convert(Image.FORMAT_RGBA8)
	sheet.blend_rect(text, Rect2i(Vector2i.ZERO, SIZE), Vector2i.ZERO)
	words.queue_free()
	save(sheet, "tux-stack-vs-mesh")


# ---------- loose things on Jolt ----------

## A piece of the town to knock things about on: a static box on layer 1, flat colour, lighter on top.
func block(vp: SubViewport, size: Vector3, at: Vector3, colour: Color) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.position = at
	var shape := BoxShape3D.new()
	shape.size = size
	var col := CollisionShape3D.new()
	col.shape = shape
	b.add_child(col)
	for top in [false, true]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = colour if top else colour.darkened(0.13)
		var mi := MeshInstance3D.new()
		if top:
			var plane := PlaneMesh.new()
			plane.size = Vector2(size.x, size.z)
			mi.mesh = plane
			mi.position.y = size.y * 0.5 + 0.002
		else:
			var box := BoxMesh.new()
			box.size = size
			mi.mesh = box
		mi.material_override = m
		b.add_child(mi)
	vp.add_child(b)


func loose(vp: SubViewport, kind: String, at: Vector3, turn := 0.0) -> RigidBody3D:
	var b := Stack.body(kind)
	b.position = at
	b.rotation.y = turn
	vp.add_child(b)
	(b.get_node("look") as Node).set_process(false)
	return b


## Runs the physics for `seconds`, moving every look's springs once a step. `each` is called before every step.
func tick(vp: SubViewport, seconds: float, each := Callable()) -> void:
	for n in roundi(seconds * 60.0):
		if each.is_valid():
			each.call()
		await physics_frame
		for look in vp.find_children("look", "MeshInstance3D", true, false):
			look.advance(1.0 / 60.0)


## Six moments of something being knocked about, in one picture. `go` starts it, `each` runs before every step.
func knock(vp: SubViewport, name: String, times: Array, go: Callable, each := Callable()) -> void:
	await tick(vp, 0.4)
	go.call()
	var sheet := Image.create_empty(vp.size.x * 3, vp.size.y * 2, false, Image.FORMAT_RGBA8)
	var now := 0.0
	for i in times.size():
		await tick(vp, times[i] - now, each)
		now = times[i]
		PhysicsServer3D.set_active(false)
		var img: Image = await grab(vp)
		PhysicsServer3D.set_active(true)
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, vp.size), Vector2i((i % 3) * vp.size.x, (i / 3) * vp.size.y))
	save(sheet, name)
	vp.queue_free()
	Stack.ground_mask = 0


## The first thing the player does: the fish tin batted off a ledge, bouncing and rolling to a stop in the lane.
func knock_tin() -> void:
	Stack.ground_mask = 1
	var vp := stage(null, Vector2i(640, 540))
	block(vp, Vector3(14, 1, 9), Vector3(0, -0.5, 0), Stack.SAND)
	block(vp, Vector3(3, 2, 2.4), Vector3(-2.3, 1, -0.4), Stack.STONE)
	var tin := loose(vp, "tin", Vector3(-1.0, 2.0, 0.2))
	aim(vp, Vector3(0.3, 1.0, 0), 0.19)
	await knock(vp, "knock-tin", [0.0, 0.3, 0.62, 0.9, 1.3, 3.0], func() -> void:
		tin.apply_impulse(Vector3(2.6, 1.2, 0.3) * tin.mass, Vector3(0, 0.2, 0)))


## A crate shoved by a cat-sized body that leaps into its top: it tips over and settles.
func knock_crate() -> void:
	Stack.ground_mask = 1
	Stack.KINDS["stand_in"] = {
		"use": "A stand-in for a running cat, for these pictures only.",
		"pal": [Stack.COAT], "feel": [3.5, 0.3],
		"solids": [
			Stack.pill(0, Vector3(0, 0.3, -0.28), Vector3(0, 0.33, 0.12), 0.2, 0.2),
			Stack.ball(0, Vector3(0, 0.47, 0.3), Vector3(0.25, 0.23, 0.23)),
		],
	}
	var vp := stage(null, Vector2i(640, 540))
	block(vp, Vector3(14, 1, 9), Vector3(0, -0.5, 0), Stack.SAND)
	var crate := loose(vp, "crate", Vector3(-0.2, 0.0, 0), 0.0)
	var cat := AnimatableBody3D.new()
	cat.collision_layer = 2
	cat.position = Vector3(-2.9, 0.35, 0.0)
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.9, 0.3, 0.4)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 0.4
	cat.add_child(col)
	var look := Stack.make("stand_in")
	look.name = "look"
	look.heading = PI * 0.5
	look.set_process(false)
	cat.add_child(look)
	vp.add_child(cat)
	aim(vp, Vector3(0.3, 0.6, 0), 0.22)
	await knock(vp, "knock-crate", [0.0, 0.38, 0.55, 0.8, 1.15, 3.0], func() -> void: pass, func() -> void:
		# one assignment a step: an animatable body takes its new place from the physics step, not at once
		var x := minf(cat.position.x + 4.5 / 60.0, -0.75)
		cat.position = Vector3(x, maxf(cat.position.y - (0.6 / 60.0 if x >= -0.75 else 0.0), 0.0), 0.0))


## A pot knocked off a balcony: it falls, lands and rolls.
func knock_pot() -> void:
	Stack.ground_mask = 1
	var vp := stage(null, Vector2i(640, 540))
	block(vp, Vector3(14, 1, 9), Vector3(0, -0.5, 0), Stack.SAND)
	block(vp, Vector3(3.4, 5, 1), Vector3(-1.4, 2.5, -1.6), Color("f2e6cc"))
	block(vp, Vector3(2.2, 0.25, 1.3), Vector3(-1.4, 2.0, -0.6), Stack.STONE)
	var pot := loose(vp, "pot", Vector3(-0.55, 2.125, -0.3))
	aim(vp, Vector3(0.4, 1.35, 0), 0.25)
	await knock(vp, "knock-pot", [0.0, 0.3, 0.62, 0.9, 1.4, 3.0], func() -> void:
		pot.apply_impulse(Vector3(1.6, 0.6, 0.5) * pot.mass, Vector3(0, 0.6, 0)))
