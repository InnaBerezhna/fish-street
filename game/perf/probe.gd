extends SceneTree
## Measures the frame time of the real game, moment by moment. It needs a window: see README.md beside it.
##   -- moments            five moments, 300 frames each
##   -- parts <moment> <n>  one moment, with one part switched off at a time, from part n (all of them do not fit in one run)
##   -- fixes <moment>      the three proposed fixes alone and together, three times; SHOTS=<folder> also saves a picture of each
##   -- scripts <moment>   one moment, the time of every _process and _physics_process by script file

const Collide := preload("res://levels/collide/collide.gd")
const MOMENTS := ["home", "lane", "last", "fight", "roofs"]
const LONGEST := 32000        # ms: a run gives up its window by itself

var main: Node3D
var _end := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_end = Time.get_ticks_msec() + LONGEST
	create_timer(LONGEST / 1000.0 + 3.0, true, false, true).timeout.connect(func() -> void: quit(1))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	# only a strip of the window shows at the right edge, on top: a covered window is not drawn, and one in the middle is in the way
	var screen := DisplayServer.screen_get_size()
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	DisplayServer.window_set_position(DisplayServer.screen_get_position() + Vector2i(screen.x - 40, 200))
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var args := OS.get_cmdline_user_args()
	var what: String = args[0] if args.size() > 0 else "moments"
	print("MACHINE %s | %s | %s" % [OS.get_processor_name(), RenderingServer.get_video_adapter_name(), Engine.get_version_info().string])
	for moment: String in (MOMENTS if what == "moments" else [args[1] if args.size() > 1 else "last"]):
		if _late():
			break
		await _make(57 if moment == "roofs" else 1234)
		await call("_" + moment)
		await _frames(60)                                  # shaders are made and the camera has arrived
		print("MOMENT %s: %d dogs, %d in the fight, window draws: %s, window %s at %s" % [moment, main.pack.dogs.size(),
			main.flow.fight.dogs.size() if main.flow.fight != null else 0, DisplayServer.window_can_draw(), root.size, root.position])
		match what:
			"parts": await _parts(_switches().slice(int(args[2]) if args.size() > 2 else 0))
			"fixes":
				for i in 3:
					await _parts(_switches().filter(func(p: Array) -> bool: return p[0].begins_with("fix")), i == 0)
			"scripts": await _scripts()
			_: _say(moment, await _measure(300))
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit()


func _late() -> bool:
	return Time.get_ticks_msec() > _end


func _frames(n: int) -> void:
	for i in n:
		await process_frame


# ---------- the moments ----------

func _make(seed_value: int) -> void:
	if main != null:
		if main.seed_value == seed_value:
			return
		main.free()
	load("res://game/main.gd").next_seed = seed_value
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	await _frames(10)


func _home() -> void:
	pass


## Tux three tiles from the dog with the most company. The dogs chase him; a bite does nothing, so the chase never ends.
func _lane() -> void:
	main.pack.bit.disconnect(main.flow.bitten)
	main.pack.bit.connect(func(dog: Node3D) -> void: dog.set_deferred("frozen", false))
	var best := Vector3.INF
	var most := -1
	for dog: Node3D in main.pack.dogs:
		var near: int = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.position.distance_to(dog.position) < 15.0).size()
		var spot := _beside(dog.position, 3.0)
		if near > most and spot != Vector3.INF:
			most = near
			best = spot
	main.cat.put(best)
	print("lane: %d dogs within 15 tiles" % most)


func _last() -> void:
	main.day(4)


func _fight() -> void:
	main.day(1)
	await _frames(10)
	var three: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return _beside(d.position, 1.5) != Vector3.INF).slice(0, 3)
	for i in 3:
		three[i].frozen = true
		three[i].position = three[0].position + Vector3(0.8 * i, 0, 0)
	main.cat.put(_beside(three[0].position, 1.5))
	await create_timer(0.3).timeout
	main.flow.paw("yowl")
	await create_timer(1.0).timeout


func _roofs() -> void:
	main.opening = true
	main.day(0)
	var h: Node3D = main.hazards
	print("roofs: %d flocks, %d crows, %d strips, %d wires" % [h.flocks.size(), h.crows.size(), h.strips.size(), h.wires.size()])
	if not h.flocks.is_empty():
		main.cat.put(h.flocks[0].at)


func _beside(at: Vector3, far: float) -> Vector3:
	for k in 8:
		var p := at + Vector3.RIGHT.rotated(Vector3.UP, k * PI / 4.0) * far
		var y: float = Collide.height_at(main.town, p.x, p.z, at.y + 0.5)
		if not is_nan(y) and absf(y - at.y) < 0.3:
			return Vector3(p.x, y, p.z)
	return Vector3.INF


# ---------- measuring ----------

func _measure(n: int) -> Dictionary:
	var ms: Array[float] = []
	var gpu := 0.0
	var cpu := 0.0
	var view := root.get_viewport_rid()
	await process_frame
	var last := Time.get_ticks_usec()
	var hidden := 0
	while ms.size() < n and not _late():
		await process_frame
		var now := Time.get_ticks_usec()
		if not DisplayServer.window_can_draw() and DisplayServer.get_name() != "headless":            # another window covers this one: the frame was not drawn
			hidden += 1
			last = now
			continue
		ms.append((now - last) / 1000.0)
		last = now
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(view)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu()
	if hidden > 0:
		print("(%d frames not drawn, left out)" % hidden)
	if ms.is_empty():
		ms.append(NAN)
	n = ms.size()
	var sum := 0.0
	for m in ms:
		sum += m
	ms.sort()
	return {"mean": sum / n, "mid": ms[n / 2], "p95": ms[int(n * 0.95)], "worst": ms[-1], "gpu": gpu / n, "cpu": cpu / n}


func _say(name: String, r: Dictionary) -> void:
	print("FRAME %-22s mean %.2f  median %.2f  p95 %.2f  worst %.2f | GPU %.2f  render CPU %.2f ms" % [name, r.mean, r.mid, r.p95, r.worst, r.gpu, r.cpu])
	print("      worst of the last second: process %.2f ms, physics %.2f ms | %d draw calls, %.2f M primitives, %d objects, %.0f MB video memory" % [
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6,
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])


## Each part off, between two measurements with everything on.
func _parts(switches: Array, shoot := false) -> void:
	var before := await _measure(120)
	if shoot:
		_shot("on")
	_say("everything on", before)
	for part: Array in switches:
		if _late():
			print("out of time before: " + part[0])
			return
		part[1].call()
		await _frames(15)
		var off := await _measure(80)
		if shoot:
			_shot(part[0])
		var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		part[2].call()
		await _frames(15)
		var after := await _measure(80)
		print("OFF %-26s frame %.2f -> %.2f (%+.2f) | GPU %.2f -> %.2f (%+.2f) | render CPU %+.2f | %d draw calls" % [part[0],
			(before.mid + after.mid) / 2.0, off.mid, off.mid - (before.mid + after.mid) / 2.0,
			(before.gpu + after.gpu) / 2.0, off.gpu, off.gpu - (before.gpu + after.gpu) / 2.0, off.cpu - (before.cpu + after.cpu) / 2.0, draws])
		before = after


func _shot(name: String) -> void:
	if OS.get_environment("SHOTS") != "":
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS").path_join(name.validate_filename().replace(" ", "_") + ".png"))


func _switches() -> Array:
	var out := []
	var sun: DirectionalLight3D = main.sun
	var far := sun.directional_shadow_max_distance
	var set_msaa := func(to: int) -> void: root.msaa_3d = to as Viewport.MSAA
	out.append(["msaa 8x to 4x", set_msaa.bind(Viewport.MSAA_4X), set_msaa.bind(Viewport.MSAA_8X)])
	out.append(["msaa 8x to 2x", set_msaa.bind(Viewport.MSAA_2X), set_msaa.bind(Viewport.MSAA_8X)])
	out.append(["shadows off", func() -> void: sun.shadow_enabled = false, func() -> void: sun.shadow_enabled = true])
	out.append(["shadow map 8192 to 4096", func() -> void: RenderingServer.directional_shadow_atlas_set_size(4096, true),
		func() -> void: RenderingServer.directional_shadow_atlas_set_size(8192, true)])
	out.append(["shadow 4 splits to 2", func() -> void: sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS,
		func() -> void: sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS])
	out.append(["shadow distance to 50", func() -> void: sun.directional_shadow_max_distance = 50.0, func() -> void: sun.directional_shadow_max_distance = far])
	out.append(["half the 3D resolution", func() -> void: root.scaling_3d_scale = 0.5, func() -> void: root.scaling_3d_scale = 1.0])
	var animals: Array = main.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool:
		return n.get_script() == preload("res://look/animals/animal.gd"))
	var away := animals.filter(func(a: Node3D) -> bool: return a.is_inside_tree() and not main.cam.is_position_in_frustum(a.global_position))
	print("%d animals, %d of them off the screen" % [animals.size(), away.size()])
	var move := func(list: Array, on: bool) -> void:
		for a: Node in list: a.set_process(on)
	out.append(["posing off-screen animals", move.bind(away, false), move.bind(away, true)])
	out.append(["posing every animal", move.bind(animals, false), move.bind(animals, true)])
	var tags: Array = away.filter(func(a: Node3D) -> bool: return main.flow.tags.has(a.get_parent())).map(func(a: Node3D) -> Node: return main.flow.tags[a.get_parent()])
	var small := func(on: bool) -> void: RenderingServer.directional_shadow_atlas_set_size(4096 if on else 8192, true)
	out.append(["fix 1 off-screen animals", move.bind(away, false), move.bind(away, true)])
	out.append(["fix 2 off-screen numbers", move.bind(tags, false), move.bind(tags, true)])
	out.append(["fix 3 shadow map 4096", small.bind(true), small.bind(false)])
	out.append(["fix all three", func() -> void:
		move.call(away + tags, false)
		small.call(true),
		func() -> void:
			move.call(away + tags, true)
			small.call(false)])
	for name: String in ["pack", "labels", "hazards", "things", "cats", "today"]:
		out.append(_node_switch(name, main.get(name)))
	out.append(_node_switch("the dressed town", main.dressed.node))
	out.append(["veil", main.veil.set_process.bind(false), main.veil.set_process.bind(true)])
	out.append(["street display", func() -> void: main.street.visible = false, func() -> void: main.street.visible = true])
	var lines := {}                                        # material -> its ink line
	var ghosts := {}
	for g: GeometryInstance3D in main.find_children("*", "GeometryInstance3D", true, false):
		if g.material_override != null and g.material_override.next_pass != null:
			lines[g.material_override] = g.material_override.next_pass
		if g.material_overlay != null:
			ghosts[g] = g.material_overlay
	out.append(["ink lines", func() -> void:
		for m: Material in lines: m.next_pass = null,
		func() -> void:
			for m: Material in lines: m.next_pass = lines[m]])
	out.append(["ghost silhouettes", func() -> void:
		for g: GeometryInstance3D in ghosts: g.material_overlay = null,
		func() -> void:
			for g: GeometryInstance3D in ghosts: g.material_overlay = ghosts[g]])
	out.append(_node_switch("all scripts, still drawn", main, false))
	return out


func _node_switch(name: String, node: Node, hide := true) -> Array:
	var mode := node.process_mode
	return [name, func() -> void:
		node.process_mode = Node.PROCESS_MODE_DISABLED
		if hide: node.set("visible", false),
		func() -> void:
			node.process_mode = mode
			if hide: node.set("visible", true)]


## The time of one call of every running _process and _physics_process, added up by script file, the mean of 20 rounds.
## The calls are extra ones with a very small step, so the game hardly moves on.
func _scripts() -> void:
	for kind: String in ["_process", "_physics_process"]:
		var spent := {}
		var count := {}
		for i in 20:
			if kind == "_process":
				await process_frame
			else:
				await physics_frame
			for node: Node in main.find_children("*", "", true, false) + [main]:
				var s := node.get_script() as Script
				if s == null or not node.has_method(kind) or not node.can_process() or not (node.is_processing() if kind == "_process" else node.is_physics_processing()):
					continue
				var file := s.resource_path if s.resource_path != "" else "a part of " + String(node.get_parent().name)
				var t := Time.get_ticks_usec()
				node.call(kind, 0.0005)
				spent[file] = spent.get(file, 0) + Time.get_ticks_usec() - t
				if i == 0:
					count[file] = count.get(file, 0) + 1
		var files := spent.keys()
		files.sort_custom(func(a: String, b: String) -> bool: return spent[a] > spent[b])
		var sum := 0.0
		for f: String in files:
			sum += spent[f] / 20000.0
		print("%s: %.2f ms in all" % [kind, sum])
		for f: String in files.slice(0, 9):
			print("   %.3f ms  %s x%d" % [spent[f] / 20000.0, f, count.get(f, 0)])
