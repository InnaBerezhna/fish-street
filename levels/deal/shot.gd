extends Node
## One picture, four panels: the same spot on day 1 and day 3 (left, right), under two seeds (top, bottom),
## from the game's camera pulled back. It needs the look kit, so it runs from a project that links both look/ and levels/.
##   godot --path . res://levels/deal/shot.tscn -- --at 87,13 --seeds 7,8 --zoom 1.5 --out /full/path.png
## --at is a town tile. Over each dog stands its number, cream dots mark its round, and coral names mark roof trouble.

const TownScript := preload("res://levels/town.gd")
const Deal := preload("res://levels/deal.gd")
const PANEL := Vector2i(960, 540)

var look: GDScript = load("res://look/look.gd")
var stage := SubViewport.new()
var words := Label.new()


func _ready() -> void:
	var o := {"--at": "87,13", "--seeds": "7,8", "--zoom": "1.5", "--out": ""}
	var args := OS.get_cmdline_user_args()
	for k in args.size() - 1:
		if o.has(args[k]):
			o[args[k]] = args[k + 1]
	var at: PackedStringArray = o["--at"].split(",")
	stage.size = PANEL
	stage.msaa_3d = Viewport.MSAA_4X
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stage)
	look.setup(stage)
	var sun: DirectionalLight3D = look.light(stage, "noon")["sun"]
	sun.directional_shadow_max_distance = 110.0
	words.position = Vector2(16, 8)
	words.add_theme_font_size_override("font_size", 30)
	words.add_theme_color_override("font_color", Color("fff3d9"))
	words.add_theme_color_override("font_outline_color", Color("1b1430"))
	words.add_theme_constant_override("outline_size", 12)
	stage.add_child(words)
	var sheet := Image.create(PANEL.x * 2, PANEL.y * 2, false, Image.FORMAT_RGBA8)
	var row := 0
	var cam: Camera3D = null
	for seed_text: String in o["--seeds"].split(","):
		for col in 2:
			var town := TownScript.new()
			town.load_places()
			var s: Dictionary = Deal.month(int(seed_text), town).stages[1 + col * 2]
			Deal.apply(town, s)
			var made: Dictionary = load("res://look/town/dress.gd").dress(town, 1)
			stage.add_child(made.node)
			_stand(made.node, town, s)
			var target: Vector3 = made.at.call(float(at[0]), float(at[1]))
			if cam == null:
				cam = look.camera(stage, target, float(o["--zoom"]))
			words.text = "Seed %s, %s" % [seed_text, s.name]
			await get_tree().create_timer(0.6).timeout
			await RenderingServer.frame_post_draw
			var img := stage.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, PANEL), Vector2i(col, row) * PANEL)
			made.node.free()
		row += 1
	var err := sheet.save_png(o["--out"])
	print("SHOT %s %s" % [o["--out"], "saved" if err == OK else "FAILED"])
	look.clear()
	get_tree().quit(0 if err == OK else 1)


func _stand(root: Node3D, town: TownScript, s: Dictionary) -> void:
	for g: Dictionary in s.dogs + [s.leader]:
		var y := float(town.ground[town.idx(g.x, g.z)])
		var body := Node3D.new()
		body.position = Vector3(g.x + 0.5, y, g.z + 0.5)
		root.add_child(body)
		body.add_child(load("res://look/animals/animal.gd").make(g.kind))
		_word(root, str(g.n), body.position + Vector3(0, 3.0, 0), Color("fff3d9"), 120)
		var walk: Array = g.get("round", [])
		for i in walk.size() - 1:
			var a := Vector2(walk[i])
			var b := Vector2(walk[i + 1])
			for k in int(a.distance_to(b)):
				var p := a.move_toward(b, k + 0.5)
				look.box(root, Vector3(0.3, 0.06, 0.3), Vector3(p.x + 0.5, town.ground[town.idx(int(p.x), int(p.y))] + 0.05, p.y + 0.5), Color("fff3d9"))
	for t: Dictionary in s.troubles:
		_word(root, {"tiles": "loose tiles", "wire": "live wire"}.get(t.type, t.type), Vector3(t.x + t.w / 2.0, t.y + 1.6, t.z + t.d / 2.0), Color("ff5a5f"), 80)


func _word(root: Node3D, text: String, at: Vector3, colour: Color, size: int) -> void:
	var l := Label3D.new()
	l.text = text
	l.position = at
	l.font_size = size
	l.pixel_size = 0.012
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.modulate = colour
	l.outline_size = 30
	l.outline_modulate = Color("1b1430")
	root.add_child(l)
