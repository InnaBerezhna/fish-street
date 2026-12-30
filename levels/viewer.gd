extends Node
## Shows any map in grey boxes, from the game camera or from above.
##   godot --path . res://levels/viewer.tscn -- --place the_yard --view cam --at 27,13
##   godot --path . res://levels/viewer.tscn -- --place all --view top --shot /full/path/town-top.png --size 3000x800
## Options (after "--"):
##   --place <id|all>     which place (default all)
##   --view <cam|top>     the game camera, or straight down (default cam)
##   --at <x,z>           the tile the cat stands on for the game camera, in the tiles of what is loaded
##   --labels <none|things|all>
##   --size <WxH>         the size of the picture (default 1600x900)
##   --shot <file.png>    save the picture and quit
## In the window: arrows or WASD move the cat, Tab changes the view, Q and E zoom the view from above.

const TownScript := preload("res://levels/town.gd")
const NavScript := preload("res://levels/nav.gd")
const Loader := preload("res://levels/loader.gd")
const M := preload("res://levels/metrics.gd")

var town: TownScript
var vp: SubViewport
var cam: Camera3D
var cat: MeshInstance3D
var view := "cam"
var at := Vector2(-1, -1)
var shot := ""
var zoom := 1.0
var tab_was := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var place := "all"
	var labels := "things"
	var size := Vector2i(1600, 900)
	for k in args.size() - 1:
		match args[k]:
			"--place": place = args[k + 1]
			"--view": view = args[k + 1]
			"--labels": labels = args[k + 1]
			"--shot": shot = args[k + 1]
			"--at":
				var p := args[k + 1].split(",")
				at = Vector2(float(p[0]), float(p[1]))
			"--size":
				var p := args[k + 1].split("x")
				size = Vector2i(int(p[0]), int(p[1]))
	town = TownScript.new()
	town.load_places(TownScript.PLACES if place == "all" else Array(place.split(",")))
	for e in town.errors:
		push_warning(e)
	vp = SubViewport.new()
	vp.size = size
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var show := TextureRect.new()
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(show)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.80, 0.90, 0.95)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.55
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 260.0
	vp.add_child(sun)
	vp.add_child(Loader.build(town, {"labels": labels}))
	cam = Camera3D.new()
	vp.add_child(cam)
	cam.current = true
	cat = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.9, 0.5, 0.4)
	cat.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.1, 0.1, 0.12)
	cat.material_override = m
	vp.add_child(cat)
	if at.x < 0:
		at = Vector2(town.w / 2.0, town.d / 2.0)
		var hs := town.things_of(["home"])
		if not hs.is_empty():
			at = Vector2(hs[0].x, hs[0].z)
	_place_camera()
	if shot != "":
		for i in 4:
			await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		var err := img.save_png(shot)
		print("SHOT %s %dx%d %s" % [shot, img.get_width(), img.get_height(), "saved" if err == OK else "FAILED"])
		get_tree().quit(0 if err == OK else 1)


func _ground_at(p: Vector2) -> float:
	var x := clampi(int(p.x), 0, town.w - 1)
	var z := clampi(int(p.y), 0, town.d - 1)
	return float(maxi(town.top[town.idx(x, z)], 0))


func _place_camera() -> void:
	var y := _ground_at(at)
	cat.position = Vector3(at.x + 0.5, y + 0.25, at.y + 0.5)
	cat.visible = view == "cam"
	if view == "top":
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		var aspect := float(vp.size.x) / vp.size.y
		cam.size = maxf(town.d, town.w / aspect) * 1.04 * zoom
		cam.position = Vector3(town.w / 2.0, 150.0, town.d / 2.0) if zoom == 1.0 else Vector3(at.x, 150.0, at.y)
		cam.rotation_degrees = Vector3(-90, 0, 0)
		cam.far = 400.0
	else:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = M.CAM_FOV
		cam.far = 400.0
		var aim := Vector3(at.x + 0.5, y + M.CAM_AIM, at.y + 0.5)
		cam.look_at_from_position(aim + Vector3(0, M.CAM_UP, M.CAM_BACK), aim, Vector3.UP)


func _process(delta: float) -> void:
	if shot != "":
		return
	var move := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A): move.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): move.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W): move.y -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S): move.y += 1
	if Input.is_key_pressed(KEY_Q): zoom = maxf(0.15, zoom - delta)
	if Input.is_key_pressed(KEY_E): zoom = minf(1.0, zoom + delta)
	var tab := Input.is_key_pressed(KEY_TAB)
	if tab and not tab_was:
		view = "top" if view == "cam" else "cam"
	tab_was = tab
	at = (at + move * M.RUN * 2.0 * delta).clamp(Vector2.ZERO, Vector2(town.w - 1, town.d - 1))
	_place_camera()
