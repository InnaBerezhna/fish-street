extends SceneTree
## Headless checks of the cut-scenes. Exits 1 on any failure.
##   Godot --headless --path . -s cutscene/selftest.gd

const Director := preload("res://cutscene/director.gd")
const Stage := preload("res://cutscene/demo/stage.gd")
const DemoWorld := preload("res://cutscene/demo/demo_world.gd")
const Months := preload("res://cutscene/months.gd")

var fails := 0
var vp: SubViewport
var world: DemoWorld


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)
	var stage := Stage.new()
	vp.add_child(stage)
	stage.build()
	world = DemoWorld.new()
	world.stage = stage
	for file: String in DirAccess.get_files_at("res://cutscene/scenes"):
		if file.ends_with(".gd"):
			await _scene(load("res://cutscene/scenes/" + file).DATA, int(file.begins_with("first")))
	print("selftest: %d failures" % fails)
	quit(1 if fails > 0 else 0)


func _scene(scene: Dictionary, dusk: int) -> void:
	var id: String = scene["id"]
	for n in range(1, 13):
		var month := Months.at(n, dusk)
		var beats := Director.pick(scene, month)
		var total := 0.0
		var core := 0.0
		for b: Dictionary in beats:
			var s := float(b["seconds"])
			check(s >= 3.0 and s <= 6.0, "%s %s: %.1f seconds" % [id, b["id"], s])
			total += s
			core += s if int(b["rank"]) == 1 else 0.0
		check(total >= 30.0 and total <= 60.0 and core >= 30.0, "%s month %d: %.0f s, rank 1 %.0f s" % [id, n, total, core])
	# the framing rule, at the moment each beat's picture is taken, for each scar
	for n: int in [1, 2, 3]:
		Director.set_stage(scene, world)
		var d: Node = Director.new()
		vp.add_child(d)
		d.set_process(false)
		d.play(scene, Months.at(n, dusk), world)
		var start := 0.0
		for b: Dictionary in d.beats.duplicate():
			var still := start + float(b.get("still", float(b["seconds"]) * 0.62))
			while d.clock < still - 0.001:
				d.advance(minf(0.1, still - d.clock))
				await process_frame
			for f: String in d.frame_faults():
				check(false, "%s month %d %s: %s" % [id, n, b["id"], f])
			start += float(b["seconds"])
		check(Director.unknown_acts(scene).is_empty(), "%s: %s" % [id, str(Director.unknown_acts(scene))])
		check(d.problems.is_empty(), "%s: %s" % [id, str(d.problems)])
		d.advance(1000.0)
		d.free()
