extends Node
## One picture of the five effects, each at three ages, with Tux beside each for size: five.png in --out.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")
const Animal := preload("res://look/animals/animal.gd")
const Fx := preload("res://look/fx/fx.gd")

const NAMES := ["land", "hit", "hit, strong", "hurt", "pick", "splash"]
const AGES := [0.12, 0.45, 0.75]


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[a.find("--out") + 1]
	var vp := SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	Look.setup(vp)
	Style.setup(vp)
	var world := Node3D.new()
	vp.add_child(world)
	Look.light(world, "noon")
	Look.slab(world, -40, 40, -1, 0, -30, 30, Look.SAND, {"line": 0.0, "edges": 0})
	var cam := Look.camera(world, Vector3.ZERO)
	cam.look_at_from_position(Vector3(0, 15, 13.5), Vector3(0, 0, 0.6))      # steeper than the game, so the rows part
	var names := CanvasLayer.new()
	vp.add_child(names)
	for col in NAMES.size():
		for row in AGES.size():
			var at := Vector3((col - 2.5) * 3.6, 0.0, (row - 1) * 4.2)
			var body := Node3D.new()
			body.position = at + Vector3(-0.9, 0, 0)
			world.add_child(body)
			var tux: Node3D = Animal.make("tux")
			body.add_child(tux)
			tux.feel.sits = false
			var here := at + Vector3(0.45, 0, 0)
			var fx: Node
			match col:
				0: fx = Fx.land(world, body.position, 2.0)
				1: fx = Fx.hit(world, here)
				2: fx = Fx.hit(world, here, true)
				3: fx = Fx.hurt(world, here)
				4: fx = Fx.pick(world, here)
				5: fx = Fx.splash(world, here)
			fx.seek(fx.life * AGES[row])
			var l := Style.label("%s  %.2f s" % [NAMES[col].trim_prefix("hit, "), fx.age], 28)
			names.add_child(l)
			l.position = cam.unproject_position(at + Vector3(-1.1, 0, 1.6))
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(out)
	vp.get_texture().get_image().save_png(out.path_join("five.png"))
	world.free()
	names.free()
	Look.clear()
	Style.clear()
	Fx.clear()
	get_tree().quit()
