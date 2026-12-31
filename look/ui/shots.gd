extends Node
## Takes the proof pictures of the interface kit, each over a real scene built from the look's own pieces.
##   Godot --path . res://look/ui/shots.tscn                                     shows the screens: Left and Right page
##   Godot --path . res://look/ui/shots.tscn -- --out <folder>                 every picture at 1920 by 1080
##   ... -- --out <folder> --only fight,town --size 1280x720                   those two pictures at another size
##   ... -- --pad                                                        every page with the controller's signs
## A picture is drawn in a stage of the asked size that scales the 1920 by 1080 design the way the project
## does ("canvas_items" with the "expand" aspect), so a wide or a small screen is tested without a window of that size.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")
const Fight := preload("res://look/ui/fight.gd")
const Hud := preload("res://look/ui/hud.gd")
const Cards := preload("res://look/ui/cards.gd")
const Cutscene := preload("res://look/ui/cutscene.gd")
const Marks := preload("res://look/marks/marks.gd")
const Flat := preload("res://look/marks/flat.gd")
const Animal := preload("res://look/animals/animal.gd")
const Cloth := preload("res://look/anim/cloth.gd")

var stage: SubViewport
var cam: Camera3D
var sun: DirectionalLight3D
var world: Node3D
var ui: Control
var design := Vector2(1920, 1080)
var _pad := false             # --pad: every page as a controller shows it
var _each_frame: Array[Callable] = []


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out := _arg(a, "--out", "")
	var only := _arg(a, "--only", "")
	_pad = a.has("--pad")
	var px := _arg(a, "--size", "1920x1080").split("x")
	var pixels := Vector2i(int(px[0]), int(px[1]))
	var k := minf(pixels.x / 1920.0, pixels.y / 1080.0)
	design = (Vector2(pixels) / k).round()
	stage = SubViewport.new()
	stage.size = pixels
	stage.size_2d_override = Vector2i(design)
	stage.size_2d_override_stretch = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stage)
	Look.setup(stage)
	Style.setup(stage)
	sun = Look.light(stage, "noon")["sun"]
	cam = Look.camera(stage, Vector3.ZERO)
	var view := TextureRect.new()                        # the window shows the stage, fitted to its size
	view.texture = stage.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	var pages := {"first": _first, "fight": _fight, "fight-edges": _fight_edges, "banner-again": _banner.bind("again"), "banner-weak": _banner.bind("weak point"),
		"banner-pile": _banner.bind("pile-on"), "fight-card": _banner.bind("card"), "town": _town, "town-pad": _town.bind("rest", true), "town-look": _town.bind("look"), "town-air": _town.bind("air"), "fight-pad": _fight.bind(true), "marks": _marks,
		"morning": _morning.bind(false), "morning-last": _morning.bind(true), "title": _title, "pause": _pause.bind(false),
		"pause-pad": _pause.bind(true), "end": _end, "cutscene": _cutscene, "fight-start": _banner.bind("start"), "fight-crowd": _crowd, "fight-three-dogs": _three_dogs, "pause-receipts": _pause_receipts}
	if out == "":
		_pages = pages
		_names = pages.keys()
		_names.erase("first")
		_label = Style.label("", 24, Look.PAPER)
		add_child(_label)
		_label.position = Vector2(12, 4)
		_show(maxi(0, _names.find(only)))
		return
	for page_name: String in pages:
		var wanted := only == ""
		for part in only.split(",", false):
			wanted = wanted or page_name == part
		if not wanted:
			continue
		_fresh()
		await (pages[page_name] as Callable).call()
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(out)
		var suffix := "" if pixels == Vector2i(1920, 1080) else "-%dx%d" % [pixels.x, pixels.y]
		stage.get_texture().get_image().save_png(out.path_join(page_name + suffix + ".png"))
	_each_frame.clear()
	world.free()
	ui.free()
	Look.clear()
	Flat.clear()
	Style.clear()
	get_tree().quit()


var _pages := {}
var _names: Array = []
var _at := 0
var _busy := false
var _label: Label


func _show(at: int) -> void:
	_busy = true
	_at = posmod(at, _names.size())
	_label.text = "%d / %d  %s      Left and Right to page, Esc to close" % [_at + 1, _names.size(), _names[_at]]
	_fresh()
	await (_pages[_names[_at]] as Callable).call()
	_busy = false


func _unhandled_input(e: InputEvent) -> void:
	if _names.is_empty():
		return
	if e.is_action_pressed("ui_cancel"):
		get_tree().quit()
	elif not _busy and e.is_action_pressed("ui_left"):
		_show(_at - 1)
	elif not _busy and e.is_action_pressed("ui_right"):
		_show(_at + 1)


func _process(_delta: float) -> void:
	for c in _each_frame:
		c.call()


func _arg(a: PackedStringArray, flag: String, otherwise: String) -> String:
	var i := a.find(flag)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else otherwise


func _fresh() -> void:
	if world != null:
		world.free()
		ui.get_parent().free()
	world = Node3D.new()
	stage.add_child(world)
	var layer := CanvasLayer.new()
	stage.add_child(layer)
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	_each_frame.clear()
	Style.pad = _pad
	Look.set_freeze(0.0)
	Look.set_grade("noon", sun)


## Puts a widget in a corner or on an edge of the screen, `margin` pixels in. The preset is one of Control's.
func _place(c: Control, preset: int, margin := Vector2(48, 40)) -> void:
	ui.add_child(c)
	c.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	var p := c.position
	if preset in [Control.PRESET_TOP_LEFT, Control.PRESET_BOTTOM_LEFT, Control.PRESET_CENTER_LEFT]:
		p.x += margin.x
	if preset in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_CENTER_RIGHT]:
		p.x -= margin.x
	if preset in [Control.PRESET_TOP_LEFT, Control.PRESET_TOP_RIGHT, Control.PRESET_CENTER_TOP]:
		p.y += margin.y
	if preset in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_CENTER_BOTTOM]:
		p.y -= margin.y
	c.position = p


func _animal(kind: String, at: Vector3, faces_left := false, state := "") -> Node3D:
	var body := Node3D.new()
	body.position = at
	world.add_child(body)
	var a: Node3D = Animal.make(kind)
	body.add_child(a)
	if faces_left:
		a.feel.snap_heading(PI)
	a.feel.state = state
	a.feel.sits = false
	return body


## A small square of the town, built from the look's plain solids: houses, a ledge, steps and pots, and,
## unless `loose` is false, the crates, the barrel and the fountain.
func _square(loose := true) -> void:
	Look.slab(world, -60, 60, -1, 0, -40, 14, Look.SAND, {"line": 0.0, "edges": 0})
	Look.sea(world, -200, 200, 14, 200)
	Look.slab(world, -15, 15, 0, 0.02, -6, 8, Look.STONE, {"line": 0.0, "edges": 0, "pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.25})
	var walls := [Look.WALL, Look.PINK, Look.WALL, Look.PINK]
	var x := -15.0
	var sizes := [Vector2(7, 5), Vector2(6, 7), Vector2(8, 4.5), Vector2(6, 6)]
	for i in sizes.size():
		var w: float = sizes[i].x
		var h: float = sizes[i].y
		Look.slab(world, x, x + w, 0, h, -11, -6, walls[i])
		Look.slab(world, x - 0.2, x + w + 0.2, h, h + 0.3, -11.2, -5.8, Look.BRICK if i % 2 == 0 else Look.STONE, {"top": true})
		Look.box(world, Vector3(1.1, 2.0, 0.12), Vector3(x + 1.6, 1.0, -5.95), Look.TEAL if i % 2 == 0 else Look.WOOD_DARK)
		for j in int(w / 2.6):
			Look.box(world, Vector3(0.9, 1.1, 0.1), Vector3(x + 3.4 + j * 2.0, h - 1.5, -5.95), Look.GLASS, {"lamp": true})
		x += w + 0.4
	var awning := Cloth.sheet(Vector2(3.4, 1.6), Look.PAPER, {"colour2": Look.MARIGOLD, "stripes": 6, "pin": "top", "sag": 0.12})
	awning.position = Vector3(4.6, 2.5, -5.2)
	awning.rotation.x = 0.4
	world.add_child(awning)
	Look.slab(world, -14, -8.5, 0, 1.6, -3.2, -2.0, Look.BANK, {"top": true, "pattern": "blocks", "size": Vector2(0.9, 0.45), "pattern_ink": 0.3})
	for i in 4:                                              # the steps on the right
		Look.slab(world, 10.0 + i, 15.0, 0, 0.5 * (i + 1), -5.9, -2.0, Look.STEP, {"top": true})
	for at: Vector3 in [Vector3(-9.2, 1.6, -2.6), Vector3(1.4, 0, -4.9), Vector3(13.6, 2.0, -3.0)]:
		Look.cyl(world, Vector3(0.5, 0.45, 0.5), at + Vector3(0, 0.22, 0), Look.BRICK)
		Look.ball(world, Vector3(0.7, 0.5, 0.7), at + Vector3(0, 0.65, 0), Look.LEAF)
		Look.ball(world, Vector3(0.3, 0.25, 0.3), at + Vector3(0.1, 0.9, 0.1), Look.MARIGOLD)
	if not loose:
		return
	Look.box(world, Vector3(1, 1, 1), Vector3(-4.2, 0.5, -2.4), Look.WOOD, {"top": true, "pattern": "planks", "size": Vector2(0.25, 0.25), "pattern_ink": 0.5})
	Look.box(world, Vector3(1, 1, 1), Vector3(-4.0, 1.5, -2.5), Look.WOOD, {"top": true, "pattern": "planks", "size": Vector2(0.25, 0.25), "pattern_ink": 0.5})
	Look.cyl(world, Vector3(0.9, 1.1, 0.9), Vector3(-5.6, 0.55, -1.8), Look.WOOD_DARK, {"top": true})
	Look.cyl(world, Vector3(3.2, 0.6, 3.2), Vector3(5.5, 0.3, 1.6), Look.STONE, {"top": true})
	Look.cyl(world, Vector3(2.5, 0.64, 2.5), Vector3(5.5, 0.32, 1.6), Look.TEAL, {"line": 0.0, "edges": 0})
	Look.cyl(world, Vector3(0.6, 1.7, 0.6), Vector3(5.5, 0.85, 1.6), Look.STONE)
	Look.ball(world, Vector3(0.7, 0.7, 0.7), Vector3(5.5, 2.0, 1.6), Look.STONE)


## The first picture: the number over a dog, what a pounce would do, and the four move chips.
func _first() -> void:
	_square()
	Look.aim(cam, Vector3(0, 0, 0), 0.85)
	Look.set_freeze(1.0)
	var hound := _animal("hound", Vector3(1.2, 0, 1.6), true, "alert")
	var terrier := _animal("terrier", Vector3(11.5, 1.0, -3.6), true, "alert")
	var tux := _animal("tux", Vector3(-4.0, 2.0, -2.5))
	for b: Node3D in [hound, terrier, tux]:
		b.get_child(0).set_kept(true)
	var tag := Fight.DogTag.new()
	ui.add_child(tag)
	tag.set_dog(4, "bite", "weak to ?")
	tag.pin(cam, hound, Vector3(0, 2.1, 0))
	var tag2 := Fight.DogTag.new()
	ui.add_child(tag2)
	tag2.set_dog(3, "chase", "weak to YOWL")
	tag2.pin(cam, terrier, Vector3(0, 1.2, 0))
	var chip := Fight.PounceChip.new()
	ui.add_child(chip)
	chip.set_pounce(5, 4, "flat")
	chip.pin(cam, hound, Vector3(0, 0, 0))
	chip.nudge = Vector2(0, 74)
	var chips := Fight.FightChips.new()
	chips.set_chip("pounce", "5 on 4: flat", true, true)
	chips.set_chip("claw", "2 on 4: stands")
	chips.set_chip("bat", "nothing loose", false)
	chips.set_chip("yowl", "1 each, 2 hear")
	_place(chips, Control.PRESET_BOTTOM_RIGHT)


func _tag(body: Node3D, number: int, next := "", marks := "", lift := 1.5, strong := false, aimed := false) -> void:
	var tag := Fight.DogTag.new()
	ui.add_child(tag)
	tag.set_dog(number, next, marks, strong)
	tag.set_aimed(aimed)
	tag.pin(cam, body, Vector3(0, lift, 0))


## A mark holder that lies on the ground at a body's feet and turns with `heading`.
func _under(body: Node3D, heading := 0.0) -> Node3D:
	var n := Node3D.new()
	n.rotation.y = heading
	body.add_child(n)
	return n


## The frozen fight, to stand beside 04-fight-freeze.png: the street stops, the fighters keep their colours,
## every dog shows its number and its next move, and the four moves are on screen.
func _fight_scene() -> Dictionary:
	_square()
	Look.aim(cam, Vector3(0, 0, 0), 0.85)
	Look.set_freeze(1.0)
	var hound := _animal("hound", Vector3(1.6, 0, 1.8), true, "alert")
	var terrier := _animal("terrier", Vector3(9.0, 0, -3.4), true, "chase")
	var whippet := _animal("whippet", Vector3(-7.5, 0, 3.4), false, "back")
	var tux := _animal("tux", Vector3(-1.3, 2.7, 1.2))
	var grey := _animal("grey", Vector3(-11.0, 1.6, -2.6), false, "alert")
	for b: Node3D in [hound, terrier, whippet, tux, grey]:
		b.get_child(0).set_kept(true)
	tux.get_child(0).feel.hold("pounce", 0.55)
	_each_frame.append(func() -> void: tux.get_child(0).feel.feed(Vector3(5, -7, 0), false))
	Marks.sight(_under(terrier, PI), Marks.arc(7.0, 1.0))
	Marks.bite(_under(hound), 2.2)
	Marks.charge(_under(terrier, PI), 5.0, 0.9)
	Marks.landing(_under(hound), 1.0)
	var feet := Node3D.new()
	feet.position = Vector3(-4.0, 0, -0.6)
	world.add_child(feet)
	Marks.reach(feet, 6.0)
	_tag(hound, 4, "bite", "weak to ?", 2.1, false, true)
	_tag(terrier, 3, "charge", "weak to YOWL", 1.6)
	_tag(whippet, 6, "gets up", "shrugs Claw", 1.5)
	_tag(tux, 5, "", "", 1.1)
	_tag(grey, 3, "", "", 1.3)
	var hud := Fight.Hud.new()
	ui.add_child(hud)
	_chips(hud)
	hud.keep_off(cam, [hound, terrier, whippet, tux, grey])
	var hearts := Hud.Hearts.new()
	ui.add_child(hearts)
	Style.anchor(hearts, Control.PRESET_TOP_RIGHT)
	hearts.set_hearts(2, 3)
	return {"hud": hud, "tux": tux, "hound": hound}


func _fight(pad := false) -> void:
	Style.pad = pad or _pad
	_fight_scene()


func _banner(what: String) -> void:
	var made := _fight_scene()
	var hud: Fight.Hud = made["hud"]
	match what:
		"again":
			hud.banner.set_banner("again", "", "", 60.0)
			hud.set_board({"risk": "", "tag": "Grey"})
		"weak point":
			hud.banner.set_banner("weak point", "", "", 60.0)
		"pile-on":
			hud.banner.set_banner("pile-on", "every dog is on its back", "pile")
		"start":
			hud.banner.set_banner("face-off", "", "", 60.0)
			hud.cut_in("tux", 60.0)
		"card":
			hud.card.set_result(3, 11, 4, 1, 60.0)


func _chips(hud: Fight.Hud) -> void:
	hud.chips.set_chip("pounce", "5 on 4: flat", true, true)
	hud.chips.set_chip("claw", "2 on 4: stands")
	hud.chips.set_chip("bat", "nothing loose", false)
	hud.chips.set_chip("yowl", "1 each, 2 hear")
	hud.order.set_order([{"name": "Tux", "cat": true, "now": true, "done": false}, {"name": "hound", "cat": false, "now": false, "done": false}], 2)
	hud.set_board({"risk": ""})


## The point of the ground under a point of the screen.
func _ground_at(screen: Vector2) -> Vector3:
	var from := cam.project_ray_origin(screen)
	var dir := cam.project_ray_normal(screen)
	return from - dir * (from.y / dir.y)


## Three dogs, one at each edge of the screen: every label stays whole inside the screen, and the chips leave
## the corner a dog stands in.
func _fight_edges() -> void:
	_square()
	Look.aim(cam, Vector3(0, 0, 0), 0.85)
	Look.set_freeze(1.0)
	await get_tree().process_frame
	var hound := _animal("hound", _ground_at(design * Vector2(0.955, 0.80)), true, "alert")
	var terrier := _animal("terrier", _ground_at(design * Vector2(0.03, 0.50)), false, "chase")
	var whippet := _animal("whippet", _ground_at(design * Vector2(0.52, 0.985)), true, "alert")
	var tux := _animal("tux", Vector3(-4.0, 2.0, -2.5))
	for b: Node3D in [hound, terrier, whippet, tux]:
		b.get_child(0).set_kept(true)
	_tag(hound, 4, "bite", "weak to ?", 2.1, false, true)
	_tag(terrier, 3, "charge", "weak to YOWL", 1.6)
	_tag(whippet, 6, "bite", "shrugs Claw", 1.5)
	_tag(tux, 5, "", "", 1.1)
	var hud := Fight.Hud.new()
	ui.add_child(hud)
	_chips(hud)
	hud.keep_off(cam, [hound, terrier, whippet, tux])
	var hearts := Hud.Hearts.new()
	ui.add_child(hearts)
	Style.anchor(hearts, Control.PRESET_TOP_RIGHT)
	hearts.set_hearts(2, 3)


## A day in the town. "rest": what is on screen when nothing is happening. "look": the look button held, with the
## pack's way and the dogs' rounds. "air": Tux over a dog, with the landing preview and a first hint.
func _town(mode := "rest", pad := false) -> void:
	_square()
	Style.pad = pad or _pad
	Look.aim(cam, Vector3(0, 0, 0), 1.0)
	var hound := _animal("hound", Vector3(3.2, 0, 3.0), true)
	var terrier := _animal("terrier", Vector3(-8.0, 0, 4.4), false)
	var leader := _animal("leader", Vector3(12.4, 2.0, -3.8), true, "sit")
	var tux := _animal("tux", Vector3(3.6, 2.8, 3.0) if mode == "air" else Vector3(-4.0, 2.0, -2.5))
	if mode == "air":
		tux.get_child(0).feel.hold("pounce", 0.55)
		_each_frame.append(func() -> void: tux.get_child(0).feel.feed(Vector3(0, -7, 0), false))
	Marks.sight(_under(hound, PI), Marks.arc(7.5, 1.0))        # the dog near enough to matter
	_tag(hound, 4, "", "", 2.1)
	_tag(terrier, 3, "", "", 1.6)
	_tag(leader, 12, "", "", 2.6, true)
	var hud := Hud.Town.new()
	ui.add_child(hud)
	hud.hearts.set_hearts(2, 3, 1)
	hud.light.set_light(2)
	hud.days.set_days(20)
	hud.fish.set_fish(3)
	hud.build.set_build(1, 1, 2, ["hit", "leap?"], "leap", "leap")
	hud.receipts.set_receipts(["the terrier by the steps hates a yowl", "", "the hound at the well turns left", "the crow dives after its caw", "the pack comes down the stair lane"])
	hud.rest()                                                  # a while later: nothing has changed
	if mode == "look":
		hud.set_look(true)
		Marks.sight(_under(terrier), Marks.arc(5.0, 1.3))
		Marks.round_marks(world, PackedVector3Array([Vector3(3.2, 0, 3.0), Vector3(-6, 0, 3.0), Vector3(-6, 0, 6.4), Vector3(8.6, 0, 6.4), Vector3(8.6, 0, 3.0), Vector3(3.2, 0, 3.0)]))
		Marks.round_marks(world, PackedVector3Array([Vector3(13.0, 2.0, -2.6), Vector3(9.6, 0, -1.4), Vector3(9.6, 0, 1.0), Vector3(-13, 0, 1.0)]), true)
		Marks.death(world, 0.9).position = Vector3(8.6, 0.05, 4.6)
	elif mode == "air":
		Marks.landing(_under(hound), 1.0)
		var chip := Fight.PounceChip.new()
		ui.add_child(chip)
		chip.set_pounce(5, 4, "flat")
		chip.pin(cam, hound, Vector3.ZERO)
		chip.nudge = Vector2(0, 70)
		hud.set_hint("pounce", "land on a dog to hit it")


## Every mark on the ground and at the edge of town, each with its name.
func _marks() -> void:
	_square(false)
	Look.aim(cam, Vector3(0, 0, 0.5), 0.8)
	var dog := _animal("terrier", Vector3(-11.5, 0, -1.6), false)
	Marks.sight(_under(dog), Marks.arc(5.0, 1.1))
	var cat := _animal("tux", Vector3(-1.0, 0, -1.4))
	Marks.stand(_under(cat), true)
	Marks.reach(_under(cat), 3.0)
	var cat2 := _animal("tux", Vector3(5.2, 0, -1.0))
	Marks.stand(_under(cat2), false)
	var biter := _animal("hound", Vector3(7.4, 0, -1.2), true)
	Marks.bite(_under(biter), 2.4)
	var runner := _animal("whippet", Vector3(-9.6, 0, 4.4), false, "charge")
	Marks.charge(_under(runner), 3.8, 0.9)
	var target := _animal("bulldog", Vector3(-2.8, 0, 4.6), true)
	Marks.landing(_under(target), 1.1)
	Marks.round_marks(world, PackedVector3Array([Vector3(0.8, 0, 3.4), Vector3(6.4, 0, 3.4), Vector3(6.4, 0, 5.8), Vector3(0.8, 0, 5.8), Vector3(0.8, 0, 3.4)]))
	Marks.round_marks(world, PackedVector3Array([Vector3(12.4, 2.0, -3.0), Vector3(10.6, 0, -1.4), Vector3(10.6, 0, 1.6), Vector3(9.2, 0, 7.2)]), true)
	Marks.death(world, 0.9).position = Vector3(8.4, 0.05, 3.0)
	var places := [Vector3(-13.7, 3.5, -5.9), Vector3(-4.6, 3.5, -5.9), Vector3(8.7, 3.9, -5.9)]
	var values := [20, 9, 7]
	for i in 3:
		Marks.way_number(world, values[i], i == 1, 1.5).position = places[i]
	for pair: Array in [["what a dog sees", Vector3(-8.6, 0, 1.3)], ["safe here", Vector3(-1.0, 0, -0.3)], ["how far one turn reaches", Vector3(-1.0, 0, 2.2)],
			["not safe here", Vector3(3.6, 0, 0.4)], ["a bite would land here", Vector3(7.2, 0, 1.9)],
			["the line of a charge", Vector3(-8.0, 0, 6.0)], ["the dog he would land on", Vector3(-2.8, 0, 6.5)], ["a dog's learned round", Vector3(3.6, 0, 4.6)],
			["the pack's way, fish out", Vector3(9.0, 0, 8.2)], ["where Tux died", Vector3(8.3, 0, 4.0)], ["the three ways out, faded; the month's is lit", Vector3(2.8, 4.8, -8.4)]]:
		var l := Style.text(pair[0], Style.SMALL, Look.PAPER)
		l.add_theme_color_override("font_outline_color", Look.INK)
		l.add_theme_constant_override("outline_size", 5)
		ui.add_child(l)
		var half := l.get_minimum_size() * 0.5
		l.position = (cam.unproject_position(pair[1]) - half).clamp(Vector2(24, 24), design - half * 2.0 - Vector2(24, 24))


func _day_behind() -> void:
	_square()
	Look.aim(cam, Vector3(0, 0, 0), 1.0)
	_animal("hound", Vector3(3.2, 0, 3.0), true)
	_animal("tux", Vector3(-4.0, 2.0, -2.5))


func _morning(last_day: bool) -> void:
	_day_behind()
	var screens := Cards.Stack.new()
	ui.add_child(screens)
	var card := Cards.MorningCard.new()
	if last_day:
		card.set_morning("", "less than 1%", 0, true, 11)
	else:
		card.set_morning("The hound at the well turns left.", "50%", 20, false, 7)
	card.set_receipts(["the terrier by the steps hates a yowl", "", "the crow dives after its caw", "the hound at the well turns left"])
	screens.push(card)
	if last_day:
		card.stay_button.grab_focus()
		card.stay_button.hold_start()
		card.stay_button.advance(card.stay_button.seconds * 0.6)
		card.stay_button.set_process(false)


func _title() -> void:
	_day_behind()
	Look.set_grade("dusk", sun)
	var screens := Cards.Stack.new()
	ui.add_child(screens)
	screens.push(Cards.Title.new())


func _pause(pad: bool) -> void:
	_day_behind()
	Style.pad = pad or _pad
	var screens := Cards.Stack.new()
	ui.add_child(screens)
	var card := Cards.Pause.new()
	card.set_pause({"Music": 0.6, "Effects": 0.8, "Interface": 0.5}, {"shake": 0.7, "flashing": 1.0})
	screens.push(card)
	(card.sliders["Music"] as Control).grab_focus()


func _end() -> void:
	_day_behind()
	Look.set_grade("dusk", sun)
	var screens := Cards.Stack.new()
	ui.add_child(screens)
	var card := Cards.EndCard.new()
	card.set_month("Tux and the kitten walked out", ["the terrier by the steps hates a yowl", "", "the hound at the well turns left", "the crow dives after its caw", "the pack comes down the stair lane", "the leader shrugs a claw"],
		10, 14, [["of the time on roofs", "41%"], ["fights, the longest chain 4", "9"], ["times seen", "6"], ["times knocked off a roof", "3"], ["small fish dropped as bait", "5"]], "7QF2-MARL", false, ["The big tomcat would not leave the quay.", "The grey cat stayed outside the shutter."])
	screens.push(card)


func _cutscene() -> void:
	_square(false)
	Look.set_grade("dusk", sun)
	Look.aim(cam, Vector3(8.0, 0, -4.8), 0.68)
	_animal("leader", Vector3(12.4, 2.0, -3.8), true, "alert")
	_animal("kitten", Vector3(4.6, 0, -1.8), false, "sit")
	var film := Cutscene.Layer.new()
	ui.add_child(film)
	film.bars.set_bars(true, 0.0)
	film.line.set_line("the kitten", "Which way?")
	film.days.set_days(20, 60.0)
	film.ring.set_held(true)
	film.ring.advance(0.6)
	film.ring.set_process(false)


## Three dogs shoulder to shoulder with a hit landing on each: every label and number stays readable.
func _crowd() -> void:
	_square()
	Look.aim(cam, Vector3(0, 0, 0), 0.85)
	Look.set_freeze(1.0)
	var bodies: Array = []
	var kinds := ["hound", "terrier", "whippet"]
	for i in 3:
		var dog := _animal(kinds[i], Vector3(0.2 + i * 1.7, 0, 2.0), true, "alert")
		dog.get_child(0).set_kept(true)
		bodies.append(dog)
		_tag(dog, [4, 3, 6][i], "bite", ["weak to ?", "weak to YOWL", "shrugs Claw"][i], 1.7)
	for i in 3:
		var hit := Fight.HitNumber.new()
		ui.add_child(hit)
		hit.set_hit([5, 2, 3][i], 60.0)
		hit.pin(cam, bodies[i], Vector3(0, 1.7, 0))
	var hud := Fight.Hud.new()
	ui.add_child(hud)
	_chips(hud)
	hud.keep_off(cam, bodies)


func _three_dogs() -> void:
	_square()
	Look.aim(cam, Vector3(0, 0, 0), 0.85)
	Look.set_freeze(1.0)
	var bodies: Array = []
	for i in 3:
		var dog := _animal(["hound", "terrier", "whippet"][i], Vector3(0.6 + i * 1.1, 0, 2.0), true, "alert")
		dog.get_child(0).set_kept(true)
		bodies.append(dog)
		_tag(dog, [4, 3, 6][i], "bite", ["weak to ?", "weak to YOWL", "shrugs Claw"][i], 1.7, false, i == 1)
	var hud := Fight.Hud.new()
	ui.add_child(hud)
	_chips(hud)
	hud.set_board({"risk": "a dog bites here"})
	var hearts := Hud.Hearts.new()
	ui.add_child(hearts)
	Style.anchor(hearts, Control.PRESET_TOP_RIGHT)
	hearts.set_hearts(2, 3)
	var mate := Hud.Hearts.new()
	ui.add_child(mate)
	Style.anchor(mate, Control.PRESET_TOP_RIGHT, Vector2(48, 112))
	mate.set_caption("Grey")
	mate.set_hearts(2, 2)


func _pause_receipts() -> void:
	_day_behind()
	var screens := Cards.Stack.new()
	ui.add_child(screens)
	var card := Cards.Pause.new()
	card.set_receipts(["the terrier by the steps hates a yowl", "", "the hound at the well turns left", "the crow dives after its caw", "the pack comes down the stair lane"])
	screens.push(card)
	card.list_button.pressed.emit()
	card.list_button.grab_focus()
