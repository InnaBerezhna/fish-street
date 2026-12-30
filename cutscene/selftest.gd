extends SceneTree
## Headless checks of the cut-scenes. Exits 1 on any failure.
##   Godot --headless --path . -s cutscene/selftest.gd

const Director := preload("res://cutscene/director.gd")
const Stage := preload("res://cutscene/demo/stage.gd")
const DemoWorld := preload("res://cutscene/demo/demo_world.gd")
const Months := preload("res://cutscene/months.gd")
const SCENES := ["a_month_back", "first_ten_days", "second_ten_days", "last_ten_days"]      # the place in the list is the dusk it follows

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
	for dusk in SCENES.size():
		await _scene(load("res://cutscene/scenes/%s.gd" % SCENES[dusk]).DATA, dusk)
	_button_named()
	_told()
	print("selftest: %d failures" % fails)
	quit(1 if fails > 0 else 0)


# The film names the button that skips it and the one that goes on, on the device in hand.
func _button_named() -> void:
	var d: Node = Director.new()
	vp.add_child(d)
	d.set_process(false)
	var had: bool = Director.Style.pad
	for pad: bool in [false, true]:
		Director.Style.pad = pad
		var button: String = Director.Style.NAMES["pause"][0 if pad else 1]
		var hold := "hold %s to skip" % button
		d.play(load("res://cutscene/scenes/a_month_back.gd").DATA, Months.at(1, 0), world)
		d.advance(1.0)
		check(d._note.visible and d._note.text == hold, "the first seconds say \"%s\", not \"%s\"" % [hold, d._note.text])
		d.advance(2.5)
		check(not d._note.visible, "after 3 seconds the hint is gone, not \"%s\"" % d._note.text)
		d.press(true)
		d.advance(0.1)
		check(d._note.text == hold, "a held button says \"%s\", not \"%s\"" % [hold, d._note.text])
		d.press(false)
		d.advance(0.1)
		check(d.paused and d._note.visible and d._note.text == button + ": go on", "a paused film says \"%s: go on\", not \"%s\"" % [button, d._note.text])
	Director.Style.pad = had
	d.free()


# "A month back" tells a first-time player what happened: seven captions, three of them the ways out, and a title that stays 2.5 seconds.
func _told() -> void:
	var d: Node = Director.new()
	vp.add_child(d)
	d.set_process(false)
	d.play(load("res://cutscene/scenes/a_month_back.gd").DATA, Months.at(1, 0), world)
	var seen := {}
	var view := Rect2(Vector2.ZERO, d.get_viewport().get_visible_rect().size)
	while d.playing:
		for l: Label in [d._caption, d._title]:
			if l.visible and l.modulate.a > 0.95:
				seen[l.text] = seen.get(l.text, 0.0) + 0.05
				check(view.encloses(l.get_rect()), "\"%s\" runs out of the picture" % l.text)
				check(not l.get_rect().intersects(d._line.get_rect()) or not d._line.visible, "\"%s\" lies over what a cat says" % l.text)
		d.advance(0.05)
	check(seen.size() == 8, "a month back tells %s" % str(seen))
	for line: String in seen:
		check(line.split(" ").size() <= 9 and seen[line] >= 2.45, "\"%s\" stays %.1f seconds" % [line, seen[line]])
	d.free()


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
		# the cut-scenes note, rule 4: one month may have less of rank 1
		var least := 25.0 if dusk == 2 and month["lay_against"] == "nobody" and (month["kitten_finished"] as Array).is_empty() else 30.0
		check(total >= 30.0 and total <= 60.0 and core >= least, "%s month %d: %.0f s, rank 1 %.0f s" % [id, n, total, core])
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
