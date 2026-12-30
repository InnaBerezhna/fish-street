extends Node3D
## Town walk: Tux on foot in the dressed town, for trying the maps. Not the game's movement. No dogs, no fight.
## WASD or arrows / left stick, Space / A jump (hold for higher), Shift sneaks, R / Back to the laundromat roof,
## 1 to 4 start in a place, Esc quits.   -- --check drives a scripted walk and exits 1 on failure.
## -- --shot <file.png> saves a picture of Tux mid-jump in the Laundry.

const Look := preload("res://look/look.gd")
const Dress := preload("res://look/town/dress.gd")
const Ghost := preload("res://look/town/ghost.gd")
const Animal := preload("res://look/animals/animal.gd")
const Probe := preload("res://look/anim/probe.gd")
const Device := preload("res://look/ui/device.gd")
const Collide := preload("res://levels/collide/collide.gd")
const TownScript := preload("res://levels/town.gd")
const M := preload("res://levels/metrics.gd")

const PLACES: Array[String] = ["road_end", "laundry", "fish_market", "harbour_square"]
const KEYS := "WASD / arrows walk    Space jumps    Shift sneaks    R home    1-4 places    Esc quits"
const PAD := "Left stick walks    A jumps    B sneaks    Back home"
const WINDUP := 0.05           # the crouch between the press and the take-off

var town: TownScript
var cam: Camera3D
var cat: CharacterBody3D
var tux: Node3D
var eye := Vector3.ZERO           # where the camera looks, trailing the cat
var start := Vector3.ZERO
var coyote := 0.0
var buffer := 0.0
var landed := 1.0                 # seconds since the last landing
var fall_v := 0.0
var jumping := false
var windup := 0.0                 # above 0 while he crouches to jump
var rise := 0.0
var script_input := {}            # set by --check and --shot: {move, jump, held}; empty means keys and pad


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Engine.physics_ticks_per_second = 120          # the step metrics.gd measures the jumps with
	get_window().title = "Town walk: a tool for trying the maps. Not the game's movement."
	Look.setup(get_viewport())
	var made := Dress.place(TownScript.PLACES, 1)
	add_child(made.node)
	town = made.town
	Collide.build(town, self)
	var sun: DirectionalLight3D = Look.light(self, "noon").sun
	Look.set_grade("noon", sun)
	cam = Look.camera(self, Vector3.ZERO)
	cam.make_current()
	_make_cat()
	home()
	_keys_line()
	if args.has("--check") or args.has("--shot"):
		add_child(load("res://sampler/walk_check.gd").new())


func _make_cat() -> void:
	cat = CharacterBody3D.new()
	cat.collision_layer = 2
	cat.collision_mask = 1
	cat.floor_max_angle = deg_to_rad(50)           # stairs are 45 degree ramps
	cat.floor_constant_speed = true
	cat.floor_snap_length = 0.2
	var shape := CapsuleShape3D.new()
	shape.radius = M.R
	shape.height = 0.7
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 0.35
	cat.add_child(col)
	add_child(cat)
	tux = Animal.make("tux")
	cat.add_child(tux)
	tux.feel.ray = Probe.physics(cat, 1)
	Ghost.on(tux)                                   # shows him through a house that stands in front of him


func home() -> void:
	var th: Dictionary = town.things_of(["home"])[0]
	put(Vector3(th.x + 0.5, th.y, th.z + 0.5))


## The lane tile nearest the middle of a place.
func go_to(id: String) -> void:
	for p: Dictionary in town.places:
		if p.id != id:
			continue
		var mid := Vector2(p.ox + p.w / 2.0, p.oz + p.d * 0.6)
		var best := Vector2(-1, -1)
		for z in range(p.oz, p.oz + p.d):
			for x in range(p.ox, p.ox + p.w):
				var i := town.idx(x, z)
				if town.cell[i] == TownScript.LANE and not town.thin.has(i) and Vector2(x, z).distance_to(mid) < best.distance_to(mid):
					best = Vector2(x, z)
		put(Vector3(best.x + 0.5, town.top[town.idx(int(best.x), int(best.y))], best.y + 0.5))


func put(at: Vector3) -> void:
	start = at
	cat.position = at + Vector3.UP * 0.05
	cat.velocity = Vector3.ZERO
	jumping = false
	windup = 0.0
	eye = at
	tux.feel.settle()
	Look.aim(cam, eye)


func _input_now() -> Dictionary:
	if not script_input.is_empty():
		var out := script_input.duplicate()
		script_input.jump = false                    # a press lasts one tick
		return out
	var move := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if move.length() < 0.25:
		move = Vector2(float(_key(KEY_D, KEY_RIGHT)) - float(_key(KEY_A, KEY_LEFT)), float(_key(KEY_S, KEY_DOWN)) - float(_key(KEY_W, KEY_UP)))
	return {"move": move.limit_length(1.0), "held": Input.is_physical_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0, JOY_BUTTON_A),
		"sneak": Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_B), "jump": false}


func _key(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)


func _physics_process(dt: float) -> void:
	var inp := _input_now()
	var floored := cat.is_on_floor()
	var v := cat.velocity
	var flat := Vector2(v.x, v.z)
	var want: Vector2 = inp.move
	var sneak: bool = inp.get("sneak", false)
	if want.length() > 0.05:
		flat = flat.move_toward(want * M.RUN * (M.SNEAK if sneak else 1.0), (M.ACCEL if floored else M.AIR) * dt)
	else:
		flat = flat.move_toward(Vector2.ZERO, (M.ACCEL if floored else M.AIR * 0.35) * dt)
	coyote = M.COYOTE if floored else coyote - dt
	buffer = M.BUFFER if inp.jump else buffer - dt
	landed += dt
	var vy := v.y
	if buffer > 0.0 and coyote > 0.0:
		rise = M.BOUNCE if landed <= 0.05 and fall_v >= 6.0 and _on_cloth() else M.JUMP_H
		coyote = 0.0
		buffer = 0.0
		windup = WINDUP
		tux.crouch(WINDUP)
	if windup > 0.0:
		windup -= dt
		if windup <= 0.0:
			vy = sqrt(2.0 * M.G * rise)
			jumping = true
			floored = false
	if jumping and not inp.held and vy > 0.0:
		vy *= M.CUT
		jumping = false
	if floored and vy <= 0.0:
		vy = -1.0
		jumping = false
	else:
		vy -= M.G * (M.FALL if vy < 0.0 else 1.0) * dt
		if vy < 0.0 and want.length() > 0.3:
			vy = _claw(want.normalized(), vy)
	cat.velocity = Vector3(flat.x, vy, flat.y)
	var was_up := not cat.is_on_floor()
	cat.move_and_slide()
	if was_up and cat.is_on_floor():
		landed = 0.0
		fall_v = -vy
	tux.feel.state = "sneak" if sneak else ""
	tux.feel.feed(cat.get_real_velocity(), cat.is_on_floor())
	if cat.position.y < -3.0:                        # in the sea
		put(start)


## A cat a little short of a ledge catches its edge and is up.
func _claw(dir: Vector2, vy: float) -> float:
	var at := cat.position + Vector3(dir.x, 0, dir.y) * (M.R + M.CLAW_IN)
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * M.CLAW, at + Vector3.UP * 0.05, 1)
	var hit := cat.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit.normal.y < 0.7 or not cat.test_move(cat.transform, Vector3(dir.x, 0, dir.y) * M.CLAW_IN):
		return vy
	return sqrt(2.0 * M.G * (hit.position.y - cat.position.y + 0.15))


func _on_cloth() -> bool:
	for s: Dictionary in town.thin.get(town.idx(int(cat.position.x), int(cat.position.z)), []):
		if s.type in ["awning", "line"] and absf(s.y - cat.position.y) < 0.15:
			return true
	return false


func _process(dt: float) -> void:
	var to := cat.position
	eye.x = lerpf(eye.x, to.x, 1.0 - exp(-8.0 * dt))
	eye.z = lerpf(eye.z, to.z, 1.0 - exp(-8.0 * dt))
	eye.y = lerpf(eye.y, to.y, 1.0 - exp(-4.0 * dt))    # slower, so a jump does not pump the screen
	Look.aim(cam, eye)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_SPACE:
			buffer = M.BUFFER
		elif e.physical_keycode == KEY_R:
			home()
		elif e.keycode >= KEY_1 and e.keycode < KEY_1 + PLACES.size():
			go_to(PLACES[e.keycode - KEY_1])
		elif e.keycode == KEY_ESCAPE:
			get_tree().quit()
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_A:
			buffer = M.BUFFER
		elif e.button_index == JOY_BUTTON_BACK:
			home()


func _keys_line() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var line := Label.new()
	line.text = KEYS
	var device := Device.new()          # the hint names whatever was touched last
	device.changed.connect(func(pad: bool) -> void: line.text = PAD if pad else KEYS)
	add_child(device)
	line.add_theme_font_size_override("font_size", 30)
	line.add_theme_color_override("font_color", Look.PAPER)
	line.add_theme_color_override("font_outline_color", Look.INK)
	line.add_theme_constant_override("outline_size", 10)
	line.position = Vector2(40, 1020)
	layer.add_child(line)
	create_tween().tween_property(line, "modulate:a", 0.0, 1.0).set_delay(5.0)
