extends Node
## The kits in one scene: a place from the level data, dressed; animals; loose things; the two screens; music.
## A showroom, not the game. Left stick or WASD walks Tux, 1 to 4 pick the place, N noon or dusk, G the fight
## screen, Esc quits.   -- --shots <folder> saves a picture of every place (and fight and dusk) and quits.
## -- --check walks through every place with no window and quits.

const Look := preload("res://look/look.gd")
const Dress := preload("res://look/town/dress.gd")
const Loader := preload("res://levels/loader.gd")
const TownScript := preload("res://levels/town.gd")
const Animal := preload("res://look/animals/animal.gd")
const Probe := preload("res://look/anim/probe.gd")
const Stack := preload("res://look/stack/stack.gd")
const Style := preload("res://look/ui/style.gd")
const Hud := preload("res://look/ui/hud.gd")
const Fight := preload("res://look/ui/fight.gd")
const Device := preload("res://look/ui/device.gd")
const Ghost := preload("res://look/town/ghost.gd")
const Ground := preload("res://sampler/ground.gd")

const DOG_LETTERS := {"t": "terrier", "h": "hound", "w": "whippet", "b": "bulldog"}
const WALK := 4.0
const PLACES: Array[String] = ["road_end", "laundry", "fish_market", "harbour_square"]   # hill_wall is backdrop only

var stage: Node                  # what everything is drawn in: this node, or an off-screen view for pictures
var cam: Camera3D
var sun: DirectionalLight3D
var town: TownScript
var ground := Ground.new()
var at_call: Callable
var world: Node3D
var tux: Node3D
var tux_body: Node3D
var paw: AnimatableBody3D        # what lets Tux shove a loose thing
var dogs: Array[Node3D] = []
var street: Control
var fight: Control
var place := 1                   # an index into PLACES
var dusk := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var shots := args[args.find("--shots") + 1] if args.has("--shots") else ""
	stage = self
	if shots != "":
		var vp := SubViewport.new()
		vp.size = Vector2i(1920, 1080)
		vp.own_world_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)
		stage = vp
	var vp_of := stage as Viewport if stage is Viewport else get_viewport()
	Look.setup(vp_of)
	Style.setup(vp_of)
	sun = Look.light(stage, "noon")["sun"]
	cam = Look.camera(stage, Vector3.ZERO)
	cam.make_current()
	add_child(Device.new())
	Stack.ground_mask = 1
	_screens()
	show_place(place)
	Music.morning()
	if shots != "":
		_shoot(shots)
	elif args.has("--check"):
		_check()


func _screens() -> void:
	var layer := CanvasLayer.new()
	stage.add_child(layer)
	street = Hud.Town.new()
	layer.add_child(street)
	street.hearts.set_hearts(3, 3)
	street.light.set_light(3)
	street.days.set_days(30)
	street.fish.set_fish(2, false)
	street.build.set_build(2, 1, 1)
	street.rest()                    # as in the game: quiet at rest, held Tab or LT shows the rest
	fight = Fight.Hud.new()
	layer.add_child(fight)
	fight.visible = false
	fight.chips.set_chip("pounce", "5 on 4", true, true)
	for move: String in ["claw", "bat", "yowl"]:
		fight.chips.set_chip(move, "2")


func show_place(n: int) -> void:
	place = n
	if world != null:
		world.free()
		get_tree().call_group("pinned_labels", "queue_free")
	dogs.clear()
	world = Node3D.new()
	stage.add_child(world)
	var made := Dress.place(PLACES[n], 1)
	world.add_child(made["node"])
	town = made["town"]
	ground.town = town
	at_call = made["at"]
	_solid()
	var reach := ground.reach(ground.start())
	var clear := reach.filter(func(q: Vector2i) -> bool: return not ground.hidden(q))
	if clear.size() >= 12:
		reach = clear
	var walls := reach.filter(func(t: Vector2i) -> bool: return ground.tall(t + Vector2i(0, -1)))       # a house or wall right behind
	var start: Vector2i = reach[0]
	tux_body = Node3D.new()
	tux_body.position = ground.stand(start.x + 0.5, start.y + 0.5)
	world.add_child(tux_body)
	tux = Animal.make("tux")
	tux_body.add_child(tux)
	tux.feel.settle()
	Ghost.on(tux)                     # shows him through a house that stands in front of him
	paw = AnimatableBody3D.new()
	paw.collision_layer = 2
	paw.collision_mask = 0
	paw.sync_to_physics = false
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 0.8
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 0.45
	paw.add_child(col)
	paw.position = tux_body.position
	world.add_child(paw)
	var used: Array[Vector2i] = [start]
	_animal("kitten", ground.take(reach, used, 1.4), -0.6)
	for kind: String in ["crate", "barrel", "pot"]:       # against a wall: the crate is a step up, the others drop or roll from there
		var free := walls.filter(func(q: Vector2i) -> bool: return used.all(func(u: Vector2i) -> bool: return Vector2(q).distance_to(u) >= 2.0))
		var t := ground.take(free if not free.is_empty() else reach, used, 2.0)
		_loose(kind, ground.stand(t.x + 0.5, t.y + 0.6))
	var f := ground.take(reach, used, 2.0)
	_loose("fish", ground.stand(f.x + 0.5, f.y + 0.5))
	var listed := town.things.filter(func(th: Dictionary) -> bool: return th["type"] == "dog")
	listed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x, a.z).distance_to(start) < Vector2(b.x, b.z).distance_to(start))
	for i in mini(3, listed.size()):
		# the dog the data names, of its first kind, but brought near Tux so the showroom shows it
		var kind: String = DOG_LETTERS.get(String(listed[i].get("kinds", "t")).left(1), "terrier")
		dogs.append(_animal(kind, ground.take(reach, used, 4.0), PI))
		Ghost.on(dogs[i], Look.CORAL)
	for i in dogs.size():
		var tag := Fight.DogTag.new()
		fight.add_child(tag)
		tag.set_dog([4, 6, 8][i], "bite", "weak to ?")
		tag.set_aimed(i == 0)            # the kit says a dog's weak point only on the one aimed at
		tag.pin(cam, dogs[i].get_parent(), Vector3(0, 1.6, 0))
	fight.keep_off(cam, [tux_body] + dogs.map(func(d: Node3D) -> Node3D: return d.get_parent()))
	_set_fight(fight.visible)
	Look.set_grade("dusk" if dusk else "noon", sun)
	Look.aim(cam, tux_body.position)


func _animal(kind: String, t: Vector2i, heading: float) -> Node3D:
	var body := Node3D.new()
	body.position = ground.stand(t.x + 0.5, t.y + 0.5)
	world.add_child(body)
	var a := Animal.make(kind)
	body.add_child(a)
	a.feel.ray = Probe.flat(body.position.y)
	a.feel.settle()
	a.feel.snap_heading(heading)
	return a


func _loose(kind: String, at: Vector3) -> void:
	var b := Stack.body(kind)
	b.position = at + Vector3.UP * 0.02
	world.add_child(b)


## The town kit draws and does not collide, so the loose things get their floor from the level data's own boxes.
func _solid() -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	world.add_child(body)
	for b: Dictionary in Loader.boxes(town):
		if b.what == "sea":
			continue
		var shape := BoxShape3D.new()
		shape.size = Vector3(b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0)
		var col := CollisionShape3D.new()
		col.shape = shape
		col.position = Vector3(b.x0 + b.x1, b.y0 + b.y1, b.z0 + b.z1) * 0.5
		body.add_child(col)


# ---------- playing with it ----------

func _physics_process(delta: float) -> void:
	var move := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if move.length() < 0.25:
		move = Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	move = move.limit_length(1.0) * WALK * float(not fight.visible)
	var was := tux_body.position
	var now := was
	for axis in 2:                                    # one axis at a time, so he slides along a wall
		var to := now
		to[axis * 2] += move[axis] * delta
		var lead := to
		lead[axis * 2] += signf(move[axis]) * 0.3
		var t := Vector2i(int(lead.x), int(lead.z))
		if ground.walkable(t) and absf(ground.stand(lead.x, lead.z).y - now.y) < 0.7:
			now = ground.stand(to.x, to.z)
	tux_body.position = now
	paw.position = now
	tux.feel.feed((now - was) / delta, true)
	Look.aim(cam, now)


func _set_fight(on: bool) -> void:
	fight.visible = on
	street.set_fight(on)
	Look.set_freeze(1.0 if on else 0.0)
	for a: Node3D in [tux] + dogs:
		a.set_kept(on)


func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode >= KEY_1 and e.keycode < KEY_1 + PLACES.size():
		show_place(e.keycode - KEY_1)
	elif e.keycode == KEY_N:
		dusk = not dusk
		Look.set_grade("dusk" if dusk else "noon", sun)
		Music.set_state("dusk_light" if dusk else "morning")
	elif e.keycode == KEY_G:
		_set_fight(not fight.visible)
		Music.set_state("fight" if fight.visible else "morning")
	elif e.keycode == KEY_ESCAPE:
		_leave()


## Stops the music and lets the audio thread drop it before quitting; else Godot reports its streams as left in use.
func _leave() -> void:
	for c: Node in Music.get_children():
		if c is AudioStreamPlayer:
			(c as AudioStreamPlayer).stop()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()


## Every place, then dusk and the fight, with no window needed.
func _check() -> void:
	for n in PLACES.size():
		show_place(n)
		for i in 60:
			await get_tree().physics_frame
		print("ok ", PLACES[n], "  dogs ", dogs.size(), "  tux ", tux_body.position)
	dusk = true
	_set_fight(true)
	show_place(1)
	for i in 30:
		await get_tree().physics_frame
	_leave()


func _shoot(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var list: Array = []
	for n in PLACES.size():
		list.append([PLACES[n], n, false, false])
	list.append(["fight", 1, true, false])
	list.append(["dusk", 1, false, true])
	for shot: Array in list:
		dusk = shot[3]
		fight.visible = shot[2]
		show_place(shot[1])
		for i in 60:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		(stage as SubViewport).get_texture().get_image().save_png(folder.path_join(shot[0] + ".png"))
		print("saved ", shot[0])
	_leave()
