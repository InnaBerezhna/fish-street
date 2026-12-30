extends SceneTree
## The month's memory, and the first cut-scene in a real dressed town with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/month/selftest.gd

const Months := preload("res://cutscene/months.gd")
const Look := preload("res://look/look.gd")
const Dress := preload("res://look/town/dress.gd")
const TownScript := preload("res://levels/town.gd")
const Deal := preload("res://levels/deal.gd")

var failed := 0
var heard: Array = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var month: Node = load("res://game/month/month.gd").new()     # not preload: the autoloads it plays through do not exist yet when this file is read
	root.add_child(month)
	month.receipt.connect(func(line: String) -> void: heard.append(line))
	month.start(1234)
	_receipts(month)
	_rounds(month)
	_chance(month)
	await _film(month)
	print("RESULT failed=%d" % failed)
	month.free()
	preload("res://look/fx/fx.gd").clear()
	Look.clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


func _receipts(month: Node) -> void:
	var learned := {}                                  # the fight's own, which goes on changing
	var knows := {"learned": learned, "seen": [], "met": []}
	month.morning(knows)
	_ok(month.grey() == 0 and month.mornings == 1, "a month starts with no fear, on its first morning")
	learned["hound"] = {"claw": "none", "bat": "weak"}
	_is(month.died(_how(knows)), "the hound is weak to BAT", "a weak point is written with the dog and the move")
	month.morning(knows)
	_is(month.died(_how(knows)), "", "a death with nothing new is a blank")
	_ok(month.grey() == 1, "one blank greys one heart")
	month.morning(knows)
	learned["hound"]["claw"] = "shrug"
	_is(month.died(_how(knows, "chosen")), "", "a chosen return is a blank, whatever was learned")
	_ok(month.grey() == 2, "two blanks in a row grey two")
	month.morning(knows)
	_is(month.died(_how(knows, "sea")), "", "the sea with nothing new is a blank")
	_ok(month.grey() == 2 and month.grey(5) == 3, "a third blank still leaves one heart")
	month.morning(knows)
	learned["whippet"] = {"claw": "shrug"}
	_is(month.died(_how(knows)), "the whippet shrugs Claw", "a shrug is written")
	_ok(month.grey() == 0, "a death that buys something clears the row")
	month.morning(knows)
	learned["leader"] = {"pounce": "weak"}
	_is(month.died(_how(knows, "dog", 4)), "", "a death on the last day is a blank, whatever was learned")
	_ok(month.grey() == 1, "and it greys a heart")
	month.calm()
	_ok(month.grey() == 0, "catnip or a won day clears fear")
	_ok(month.mornings == 6, "six mornings: %d" % month.mornings)
	var all := ["the hound is weak to BAT", "", "", "", "the whippet shrugs Claw", ""]
	_ok(month.receipts == all and heard == all, "every line is kept and sent, in order: %s" % str(month.receipts))
	month.opening_death("wall")
	_is(month.scar, "limp", "the wall leaves a limp")
	month.start(1234)
	_ok(month.receipts.is_empty() and month.mornings == 0 and month.scar == "" and month.grey() == 0, "a new game forgets it all")


func _rounds(month: Node) -> void:
	var town := TownScript.new()
	town.load_places()
	var day: Dictionary = Deal.month(1234, town).stages[1]
	var hounds: Array = day.dogs.filter(func(d: Dictionary) -> bool: return d.kind == "hound")
	var terrier: Dictionary = day.dogs.filter(func(d: Dictionary) -> bool: return d.kind == "terrier")[0]
	month.morning({})
	var knows := {"learned": {}, "seen": [terrier.row, hounds[0].row], "met": ["hound"]}
	var line: String = month.died(_how(knows))
	_ok(line.begins_with("the hound "), "the round of the dog that killed him comes first: %s" % line)
	month.morning({"learned": {}, "seen": knows.seen, "met": []})
	_is(month.died(_how(knows)), "the hound charges in a line", "a kind met for the first time")
	for stage: int in [1, 2, 3]:                       # every dog the month deals has a line that reads
		var s: Dictionary = Deal.month(1234, town).stages[stage]
		for d: Dictionary in s.dogs + s.pack + [s.leader]:
			month.morning({})
			line = month.died({"by": "dog", "dog": d.kind, "place": "", "day": stage, "knows": {"seen": [d.row]}})
			var verb := line.trim_prefix("the %s " % d.kind).get_slice(" ", 0)
			if not verb in ["walks", "sits", "is", "stands", "comes", "turns"] or ":" in line or (d.has("name") and d.name in line):
				_ok(false, "a line for %s: %s" % [d.get("name", d.kind), line])
	_ok(true, "the rounds of three days were read")


func _chance(month: Node) -> void:
	month.start(1234)
	month.morning({})
	var hit := {"mark": "hit"}
	var leap := {"mark": "leap"}
	_is(month.chance(), "less than 5%", "with nothing, the road is three pieces away")
	_is(month.chance([hit]), "25%", "two short")
	_is(month.chance([hit, hit]), "50%", "one short")
	_is(month.chance([hit, hit], true), "90%", "two Hit finds and the big tomcat")
	_is(month.chance([leap, leap]), "50%", "two Leap finds bounce 8.5, one short of the wall")
	month.opening_death("wall")
	_is(month.chance([leap, leap]), "90%", "and the limp makes it")
	month.died(_how({}, "dog", 4))
	_is(month.chance([hit, hit]), "less than 1%", "on the last day anything short is the last band")


func _film(month: Node) -> void:
	month.opening_death("road")
	var story: Dictionary = month.story(30)
	_ok(story.keys() == Months.at(1, 0).keys() and story.scar == "ear" and story.days_left == 30, "the story's month: %s" % str(story))
	var game := Node3D.new()
	root.add_child(game)
	Look.setup(root)
	var town := TownScript.new()
	town.load_places()
	Deal.apply(town, Deal.month(1234, town).stages[1])
	var dressed := Dress.dress(town, 1234)
	game.add_child(dressed.node)
	var light := Look.light(game, "noon")
	var sky: Environment = light.world.environment
	var cam := Look.camera(game, Vector3(87.5, 12, 10.5))
	cam.make_current()
	var cat := Node3D.new()
	game.add_child(cat)
	var world := {"town": town, "dressed": dressed, "cam": cam, "hide": [cat]}
	await process_frame                                # the dresser drops a node of its own a frame late
	var before := _nodes()

	var over := [false]
	var play := func() -> void:
		await month.play("a_month_back", world)
		over[0] = true
	play.call()
	await process_frame
	_ok(not cat.visible and not cam.current and month.get_child_count() == 2, "the film has the picture and Tux is put away")
	var said: Array = []
	month._director.problem.connect(func(text: String) -> void: said.append(text))
	var beats: Array = []
	month._director.beat_began.connect(func(_i: int, id: String) -> void: beats.append(id))
	var total: float = month._director.total
	var frames := 0
	while not over[0] and frames < 60 * 90:
		await process_frame
		frames += 1
	_ok(over[0] and absf(frames / 60.0 - total) < 1.0, "it ends by itself after %.1f of %.1f seconds" % [frames / 60.0, total])
	_ok(said.is_empty() and beats.has("the-kitten-sniffs-the-ear") and not beats.has("the-kitten-sniffs-the-leg"), "with this month's scar, and no problem: %s" % str(said))
	_left(month, cam, cat, light, sky, before, "after a full play")

	over[0] = false
	play.call()
	for i in 60:
		await process_frame
	_key(true)
	frames = 0
	while not over[0] and frames < 60 * 10:
		await process_frame
		frames += 1
	_key(false)
	_ok(over[0] and frames > 55 and frames < 60 * 4, "holding pause skips it: over %.1f seconds after the press" % (frames / 60.0))
	_left(month, cam, cat, light, sky, before, "after a skip")
	game.free()


func _left(month: Node, cam: Camera3D, cat: Node3D, light: Dictionary, sky: Environment, before: int, when: String) -> void:
	_ok(month.get_child_count() == 0 and _nodes() == before, "%s no node is left behind" % when)
	_ok(cam.current and root.get_camera_3d() == cam, "%s the game's camera is current" % when)
	_ok(cat.visible and cat.process_mode == Node.PROCESS_MODE_INHERIT and light.sun.visible and light.world.environment == sky and Engine.time_scale == 1.0, "%s the cat, the light and the clock are back" % when)


func _nodes() -> int:
	return root.find_children("*", "", true, false).size()


func _key(down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_ESCAPE
	e.physical_keycode = KEY_ESCAPE
	e.pressed = down
	Input.parse_input_event(e)


func _how(knows: Dictionary, by := "dog", day := 1) -> Dictionary:
	return {"by": by, "dog": "hound" if by == "dog" else "", "place": "", "day": day, "knows": knows}


func _is(got: String, want: String, what: String) -> void:
	_ok(got == want, "%s: \"%s\"" % [what, got])


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
