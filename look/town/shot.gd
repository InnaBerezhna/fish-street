extends Node3D
## Takes the town kit's pictures and measures its cost. Every picture is drawn on a stage of 1920 by 1080.
##   Godot --path . res://look/town/shot.tscn -- --what first --out /full/path.png [--zoom 0.5] [--target x,y,z]
##   ... -- --what place --place harbour_square --at 30,21 --out /full/path.png [--dusk] [--lens 3] [--seed 3] [--ms]
## --lens 3 is a three times zoom from the same place; --zoom below 1 moves the camera closer. --ms prints the frame time.
## Without --out it stays open: arrows move the camera, N changes the light, Q and E zoom.

const Look := preload("res://look/look.gd")
const Kit := preload("res://look/town/kit.gd")

var stage: SubViewport
var cam: Camera3D
var sun: DirectionalLight3D
var target := Vector3.ZERO
var zoom := 1.0
var dusk := false


func _arg(args: PackedStringArray, key: String, fallback: String) -> String:
	var i := args.find(key)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else fallback


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var what := _arg(args, "--what", "first")
	var out := _arg(args, "--out", "")
	dusk = args.has("--dusk")
	zoom = float(_arg(args, "--zoom", "1.0"))
	stage = SubViewport.new()
	stage.size = Vector2i(1920, 1080)
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stage)
	var layer := CanvasLayer.new()
	add_child(layer)
	var view := TextureRect.new()
	view.texture = stage.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(view)
	Look.setup(stage)
	sun = Look.light(stage, "dusk" if dusk else "noon")["sun"]
	var root := Node3D.new()
	stage.add_child(root)
	match what:
		"first":
			target = _first(root)
		"place":
			var at := _arg(args, "--at", "30,21").split(",")
			var made: Dictionary = load("res://look/town/dress.gd").place(_arg(args, "--place", "harbour_square"), int(_arg(args, "--seed", "1")))
			root.add_child(made["node"])
			target = (made["at"] as Callable).call(float(at[0]), float(at[1]))
			sun.directional_shadow_max_distance = 70.0
			if args.has("--tux"):
				_tux(root, made, _arg(args, "--tux", "awning"), Vector2(float(at[0]), float(at[1])))
			_stands(root, args)
		"playables":
			var made: Dictionary = load("res://look/town/dress.gd").dress(load("res://look/town/demo.gd").town())
			root.add_child(made["node"])
			target = Vector3(12.5, 1.0, 7.5)
			_stands(root, args)
	if args.has("--target"):
		var t := _arg(args, "--target", "0,0,0").split(",")
		target = Vector3(float(t[0]), float(t[1]), float(t[2]))
	cam = Look.camera(stage, target, zoom)
	if args.has("--lens"):                                 # a longer lens: 3 is a three times zoom from the same place
		cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(20.0)) / float(_arg(args, "--lens", "1"))))
	if out == "":
		return
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	var err := stage.get_texture().get_image().save_png(out)
	print("SHOT %s %s" % [out, "saved" if err == OK else "FAILED"])
	if args.has("--ms"):
		await _measure()
	root.free()
	Look.clear()
	get_tree().quit(0 if err == OK else 1)


## Stands Tux on the thing of this type nearest to --at, so a picture shows the size of a cat.
func _tux(root: Node3D, made: Dictionary, type: String, at: Vector2) -> void:
	var best := {}
	var near := INF
	for th: Dictionary in made["town"].things:
		var d := at.distance_squared_to(Vector2(float(th["x"]), float(th["z"])))
		if th["type"] == type and d < near:
			near = d
			best = th
	if best.is_empty():
		print("SHOT no %s for Tux" % type)
		return
	_cat(root, Vector3(float(best["x"]) + float(best["w"]) * 0.5, float(best["y"]), float(best["z"]) + float(best["d"]) * 0.5))


## --stand x,y,z (any number of times) puts a Tux at a point; --loose kind,x,y,z a loose body of the stack kit, held still.
func _stands(root: Node3D, args: PackedStringArray) -> void:
	for k in args.size() - 1:
		if args[k] == "--loose":
			var l := args[k + 1].split(",")
			var b: RigidBody3D = load("res://look/stack/stack.gd").body(l[0])
			b.freeze = true
			b.position = Vector3(float(l[1]), float(l[2]), float(l[3]))
			root.add_child(b)
		if args[k] == "--stand":
			var q := args[k + 1].split(",")
			var animal := _cat(root, Vector3(float(q[0]), float(q[1]), float(q[2])), q[3] if q.size() > 3 else "tux")
			if args.has("--ghost"):
				load("res://look/town/ghost.gd").on(animal, Look.TEAL if animal.spec["cat"] else Look.CORAL)


func _cat(root: Node3D, at: Vector3, kind := "tux") -> Node3D:
	var body := Node3D.new()
	body.position = at
	root.add_child(body)
	var animal: Node3D = load("res://look/animals/animal.gd").make(kind)
	body.add_child(animal)
	return animal


## The cost: the time the stage takes to draw, on the processor and on the graphics card, over 120 frames.
func _measure() -> void:
	var rid := stage.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	for i in 20:
		await RenderingServer.frame_post_draw
	var cpu := 0.0
	var gpu := 0.0
	var t0 := Time.get_ticks_usec()
	for i in 120:
		await RenderingServer.frame_post_draw
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid)
	var wall := (Time.get_ticks_usec() - t0) / 120000.0
	print("COST cpu %.2f ms  gpu %.2f ms  frame %.2f ms  draws %d  objects %d  primitives %d" % [cpu / 120.0, gpu / 120.0, wall,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])


## The first picture: one house and a few pieces on a street.
func _first(root: Node3D) -> Vector3:
	Look.slab(root, -40, 40, -1, 0, -30, 12, Look.SAND, {"line": 0.0, "edges": 0})
	var h := Kit.house(5, 4, 6, 3)
	h.position = Vector3(-6, 0, -4)
	root.add_child(h)
	var h2 := Kit.house(4, 4, 4, 8)
	h2.position = Vector3(-1, 0, -4)
	root.add_child(h2)
	var a := Kit.awning(3, 1.5, 2, 1)
	a.position = Vector3(-0.5, 2, 0)
	root.add_child(a)
	var b := Kit.balcony(2, 1, 2)
	b.position = Vector3(-5, 4, 0)
	root.add_child(b)
	var l := Kit.lamp()
	l.position = Vector3(3.5, 0, 0.5)
	root.add_child(l)
	var c := Kit.crates(2, 1, 1)
	c.position = Vector3(-8.5, 0, 0.5)
	root.add_child(c)
	var c2 := Kit.crates(1, 1, 2)
	c2.position = Vector3(-9.5, 0, 0.5)
	root.add_child(c2)
	var k := Kit.barrels(1, 1, 1)
	k.position = Vector3(5, 0, 0.5)
	root.add_child(k)
	return Vector3(-1.5, 1.5, 0)


func _process(delta: float) -> void:
	if cam == null or OS.get_cmdline_user_args().has("--out"):
		return
	var move := Vector3(Input.get_axis("ui_left", "ui_right"), 0, Input.get_axis("ui_up", "ui_down"))
	target += move * 12.0 * delta
	if Input.is_key_pressed(KEY_Q): zoom = maxf(0.2, zoom - delta)
	if Input.is_key_pressed(KEY_E): zoom = minf(1.5, zoom + delta)
	Look.aim(cam, target, zoom)


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_N:
		dusk = not dusk
		Look.set_grade("dusk" if dusk else "noon", sun)
