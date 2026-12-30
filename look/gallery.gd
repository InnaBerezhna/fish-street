extends Node3D
## The gallery: one page per group of pieces, so the whole look can be paged through and photographed.
##   Godot --path . res://look/gallery.tscn                          page with Left and Right, N noon or dusk, F freeze, Esc quit
##   Godot --path . res://look/gallery.tscn -- --shot <folder>       saves every page as <folder>/<page>.png and quits
##   ... -- --shot <folder> --page cats,dogs --dusk                   only pages whose name contains "cats" or "dogs", at dusk
##   ... -- --only town,props                                        loads only those page files (look/gallery/pages_town.gd ...)
## A page comes from a file in look/gallery/. Each file has `static func pages() -> Array`, a list of
## { "name": String, "build": Callable(root: Node3D), "cam": [target, zoom, yaw] or { "from": Vector3, "to": Vector3 },
##   "wait": seconds before the picture, "grade": "noon" or "dusk", "freeze": 1.0 for the fight freeze,
##   "paper": true for a plain cream page with no sky, "fov": the camera's field of view (40 is the game's) }.

const Look := preload("res://look/look.gd")
const FILES := ["base", "animals", "anim", "stack", "town", "props", "marks", "fx", "ui"]

var pages: Array = []
var at := 0
var root: Node3D
var cam: Camera3D
var sun: DirectionalLight3D
var shot_dir := ""
var dusk := false
var label: Label
var paper: Environment
var stage: SubViewport            # every page is drawn here at 1920 by 1080, whatever size the window is


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var i := a.find("--shot")
	if i >= 0 and i + 1 < a.size():
		shot_dir = a[i + 1]
	dusk = a.has("--dusk")
	var only := ""
	i = a.find("--page")
	if i >= 0 and i + 1 < a.size():
		only = a[i + 1]
	var files := PackedStringArray()
	i = a.find("--only")
	if i >= 0 and i + 1 < a.size():
		files = a[i + 1].split(",")
	for f: String in FILES:
		if not files.is_empty() and not files.has(f):
			continue
		var path := "res://look/gallery/pages_%s.gd" % f
		if ResourceLoader.exists(path):
			for p: Dictionary in load(path).pages():
				var wanted := only == ""
				for part in only.split(",", false):
					wanted = wanted or String(p["name"]).contains(part)
				if wanted:
					pages.append(p)
	stage = SubViewport.new()
	stage.size = Vector2i(1920, 1080)
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stage)
	var window := CanvasLayer.new()                     # the window shows the stage, fitted to its size
	add_child(window)
	var view := TextureRect.new()
	view.texture = stage.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	window.add_child(view)
	Look.setup(stage)
	var made := Look.light(stage, "dusk" if dusk else "noon")
	paper = Environment.new()                           # a plain cream page, for studio pictures of one thing
	paper.background_mode = Environment.BG_COLOR
	paper.background_color = Look.PAPER
	paper.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	paper.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	sun = made["sun"]
	cam = Look.camera(stage, Vector3.ZERO)
	var layer := CanvasLayer.new()
	layer.layer = 100
	stage.add_child(layer)
	label = Label.new()
	label.position = Vector2(24, 16)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Look.INK)
	label.add_theme_color_override("font_outline_color", Look.PAPER)
	label.add_theme_constant_override("outline_size", 8)
	layer.add_child(label)
	if pages.is_empty():
		push_error("gallery: no page matches")
		get_tree().quit(1)
		return
	if shot_dir != "":
		_shoot_all()
	else:
		_show(0)


func _show(n: int) -> void:
	at = posmod(n, pages.size())
	if root != null:
		root.queue_free()
	root = Node3D.new()
	stage.add_child(root)
	var p: Dictionary = pages[at]
	Look.set_freeze(float(p.get("freeze", 0.0)))
	Look.set_grade(p.get("grade", "dusk" if dusk else "noon"), sun)
	cam.environment = paper if p.get("paper", false) else null
	cam.fov = float(p.get("fov", 40.0))
	label.visible = not p.get("paper", false)
	var c = p.get("cam", [Vector3.ZERO, 1.0, 0.0])
	if c is Dictionary:
		cam.look_at_from_position(c["from"], c["to"], Vector3.UP)
	else:
		Look.aim(cam, c[0], c[1], c[2] if c.size() > 2 else 0.0)
	(p["build"] as Callable).call(root)                 # after the camera is aimed: an animal posed by hand already looks at it
	label.text = "%s   (%d of %d)" % [p["name"], at + 1, pages.size()]


func _shoot_all() -> void:
	DirAccess.make_dir_recursive_absolute(shot_dir)
	for n in pages.size():
		_show(n)
		var p: Dictionary = pages[n]
		await get_tree().create_timer(float(p.get("wait", 0.5))).timeout
		await RenderingServer.frame_post_draw
		var suffix := "-dusk" if dusk else ""
		stage.get_texture().get_image().save_png(shot_dir.path_join("%s%s.png" % [p["name"], suffix]))
	if root != null:
		root.free()
	Look.clear()
	get_tree().quit()


func _unhandled_input(e: InputEvent) -> void:
	if shot_dir != "":
		return                                          # while taking pictures, a stray key must not turn the page
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_RIGHT, KEY_D:
				_show(at + 1)
			KEY_LEFT, KEY_A:
				_show(at - 1)
			KEY_N:
				dusk = not dusk
				_show(at)
			KEY_F:
				Look.set_freeze(0.0 if Look.freeze() > 0.5 else 1.0)
			KEY_ESCAPE:
				get_tree().quit()
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_RIGHT_SHOULDER or e.button_index == JOY_BUTTON_DPAD_RIGHT:
			_show(at + 1)
		elif e.button_index == JOY_BUTTON_LEFT_SHOULDER or e.button_index == JOY_BUTTON_DPAD_LEFT:
			_show(at - 1)
		elif e.button_index == JOY_BUTTON_Y:
			dusk = not dusk
			_show(at)
