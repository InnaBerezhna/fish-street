extends Node
## The check and the picture for walk.gd: -- --check, -- --shot <file.png>. A child of the walk scene.

const Nav := preload("res://levels/nav.gd")
const M := preload("res://levels/metrics.gd")

var walk: Node3D
var cat: CharacterBody3D
var town: RefCounted
var failed := 0


func _ready() -> void:
	walk = get_parent()
	cat = walk.cat
	town = walk.town
	var args := OS.get_cmdline_user_args()
	if args.has("--shot"):
		_shot(args[args.find("--shot") + 1])
	else:
		_check()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _ok(good: bool, what: String) -> void:
	if not good:
		failed += 1
		push_error(what)


## Drives one move of a nav route with scripted input. False when the cat falls, sinks or does not arrive.
func _drive(to: Vector3, jump: bool) -> bool:
	var d := Vector2(to.x - cat.position.x, to.z - cat.position.z)
	var air := 0.0
	if jump:
		var dh := to.y - cat.position.y
		air = sqrt(2.0 * M.JUMP_H / M.G) + sqrt(2.0 * maxf(M.JUMP_H - dh, 0.0) / (M.G * M.FALL))
	var dt := 1.0 / Engine.physics_ticks_per_second
	for tick in int((air + d.length() / 1.5 + 1.0) / dt):
		d = Vector2(to.x - cat.position.x, to.z - cat.position.z)
		var move := (d / maxf(air - tick * dt, 0.1) / M.RUN) if jump else d * 2.0
		walk.script_input = {"move": move.limit_length(1.0), "held": jump, "jump": jump and tick == 0}
		await get_tree().physics_frame
		if cat.position.y < -0.6:
			return false
		d = Vector2(to.x - cat.position.x, to.z - cat.position.z)
		if cat.is_on_floor() and absf(cat.position.y - to.y) < 0.3 and d.length() < (0.4 if jump else 0.2) and (not jump or tick > 12):
			return true
	return false


## The way the check walks: from home down to a dog's lane, then on to the nearest jump across a gap of 2 or more.
func _route(nav: Nav) -> PackedInt32Array:
	var th: Dictionary = town.things_of(["home"])[0]
	var forbid := {"forbid": Nav.CLAW | Nav.BOUNCE | Nav.HARD}
	var down := nav.search([nav.node_at(th.x, th.z, th.y)], forbid)
	var lane := -1
	for a in nav.n:
		if nav.n_class[a] == 0 and down.dist[a] >= 0 and (lane < 0 or down.dist[a] < down.dist[lane]):
			lane = a
	var on := nav.search([lane], forbid)
	var best := -1
	var gap_to := -1
	for a in nav.n:
		if on.dist[a] < 0 or (best >= 0 and on.dist[a] >= on.dist[best]) or nav.number(a) < 2:
			continue
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			var b := e[k]
			var from := Vector2(nav.n_cell[a] % town.w, nav.n_cell[a] / town.w)
			var over := Vector2(nav.n_cell[b] % town.w, nav.n_cell[b] / town.w)
			var mid := Vector2i((from + over) / 2.0)
			if e[k + 2] & Nav.JUMP and not e[k + 2] & forbid.forbid and from.distance_to(over) >= 3.0 and nav.number(b) >= 2 \
					and town.top[town.idx(mid.x, mid.y)] < mini(nav.n_y[a], nav.n_y[b]):
				best = a
				gap_to = b
				break
	var path := nav.path(down.prev, lane)
	path.append_array(nav.path(on.prev, best).slice(1))
	path.append(gap_to)
	return path


func _check() -> void:
	var nav := Nav.new()
	nav.build(town)
	var path := _route(nav)
	await _frames(30)
	var done := 0
	var lowest := cat.position.y
	for k in range(1, path.size()):
		var i := nav.n_cell[path[k]]
		var to := Vector3(i % town.w + 0.5, nav.n_y[path[k]], i / town.w + 0.5)
		if not await _drive(to, nav.edge_flags(path[k - 1], path[k]) & Nav.JUMP != 0):
			_ok(false, "stuck or fell at move %d, toward %s, the cat is at %s" % [k, to, cat.position])
			break
		lowest = minf(lowest, cat.position.y)
		done += 1
	var b := path[path.size() - 1]
	print("walk: %d of %d moves, height %d to %d, across a gap to %d,%d, lowest %.2f" % [done, path.size() - 1,
		nav.n_y[path[0]], nav.n_y[b], nav.n_cell[b] % town.w, nav.n_cell[b] / town.w, lowest])
	walk.script_input = {}
	await _keys()
	await _claw_and_bounce(nav)
	for id: String in walk.PLACES:
		walk.go_to(id)
		await _frames(60)
		_ok(cat.is_on_floor() and absf(cat.position.y - walk.start.y) < 0.1, "no floor at the start in %s: %s" % [id, cat.position])
	walk.home()
	await _frames(60)
	_ok(cat.is_on_floor(), "no floor at home")
	print("walk check: %s (%d failed)" % ["FAIL" if failed > 0 else "PASS", failed])
	get_tree().quit(1 if failed > 0 else 0)


## Catches a ledge on moves that nav says need a claw, and bounces higher off the first awning.
func _claw_and_bounce(nav: Nav) -> void:
	var tried := 0
	var made := 0
	for a in range(0, nav.n):
		if tried == 10:
			break
		var e: PackedInt32Array = nav.adj[a]
		for k in range(0, e.size(), 3):
			var i := nav.n_cell[a]
			var j := nav.n_cell[e[k]]
			if e[k + 2] & Nav.CLAW and nav.n_y[e[k]] - nav.n_y[a] == 3 and absi(i - j) == 1 and not town.thin.has(j):
				walk.put(Vector3(i % town.w + 0.5, nav.n_y[a], i / town.w + 0.5))
				await _frames(30)
				tried += 1
				if await _drive(Vector3(j % town.w + 0.5, nav.n_y[e[k]], j / town.w + 0.5), true):
					made += 1
				break
	_ok(made > 0, "no claw catch worked in %d tries" % tried)
	var th: Dictionary = town.things_of(["awning"])[0]
	walk.put(Vector3(th.x + th.w / 2.0, th.y + 1.5, th.z + th.d / 2.0))
	walk.script_input = {"move": Vector2.ZERO, "held": true, "jump": false}
	var top := 0.0
	var pressed := false
	for tick in 240:
		if not pressed and cat.velocity.y < -6.0 and cat.position.y - th.y < 0.4:
			walk.script_input.jump = true
			pressed = true
		await get_tree().physics_frame
		if pressed:
			top = maxf(top, cat.position.y - th.y)
	_ok(top > M.JUMP_H + 0.8, "the awning at %d,%d threw the cat %.2f" % [th.x, th.z, top])
	print("claw: %d of %d three-high ledges caught; awning bounce %.2f (metrics: %.1f)" % [made, tried, top, M.BOUNCE])
	walk.script_input = {}


func _press(key: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = key
	e.physical_keycode = key
	e.pressed = down
	Input.parse_input_event(e)


## The real keys: D walks east, a tap of Space jumps lower than a held one.
func _keys() -> void:
	walk.home()
	await _frames(60)
	var x := cat.position.x
	_press(KEY_D, true)
	await _frames(20)
	_press(KEY_D, false)
	_ok(cat.position.x > x + 0.5, "D did not walk the cat east")
	var rises: Array[float] = []
	for hold: int in [2, 90]:
		walk.home()
		await _frames(60)
		var y := cat.position.y
		var top := y
		_press(KEY_SPACE, true)
		for tick in 90:
			if tick == hold:
				_press(KEY_SPACE, false)
			await get_tree().physics_frame
			top = maxf(top, cat.position.y)
		_press(KEY_SPACE, false)
		rises.append(top - y)
	_ok(absf(rises[1] - M.JUMP_H) < 0.15 and rises[0] < rises[1] - 0.5, "jump heights: tap %.2f, held %.2f" % [rises[0], rises[1]])
	print("keys: D walks; a tap jumps %.2f, a held Space %.2f (metrics: %.1f)" % [rises[0], rises[1], M.JUMP_H])


func _shot(file: String) -> void:
	walk.go_to("laundry")
	await _frames(60)
	walk.script_input = {"move": Vector2(1, 0), "held": true, "jump": true}
	await _frames(45)
	walk.eye = cat.position
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(file)
	print("saved ", file, " cat at ", cat.position, " on floor ", cat.is_on_floor())
	await _frames(360)
	print("frames a second: ", Engine.get_frames_per_second())
	get_tree().quit()
