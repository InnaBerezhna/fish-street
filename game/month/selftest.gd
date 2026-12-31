extends SceneTree
## The month's memory, and the first cut-scene in a real dressed town with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/month/selftest.gd

const Months := preload("res://cutscene/months.gd")
const Look := preload("res://look/look.gd")
const Dress := preload("res://look/town/dress.gd")
const TownScript := preload("res://levels/town.gd")
const Deal := preload("res://levels/deal.gd")
const Bonds := preload("res://game/bonds/bonds.gd")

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
	_ok(month.grey() == 1, "two blanks in a row grey no more than one")
	month.morning(knows)
	_is(month.died(_how(knows, "sea")), "", "the sea with nothing new is a blank")
	_ok(month.grey() == 1, "and a third neither")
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
	month.opening_death("road")
	_ok(month.receipts.size() == 1 and "ear" in month.receipts[0] and month.grey() == 0, "the opening's death is the first receipt, and names the ear: %s" % str(month.receipts))
	var film: Dictionary = month.told(load("res://cutscene/scenes/a_month_back.gd").DATA.duplicate(true), "Tux fell into the sea.")
	var says: Array = film.beats.filter(func(b: Dictionary) -> bool: return b.get("text", {}).has("caption")).map(func(b: Dictionary) -> String: return b.text.caption)
	_ok(says[0] == "Tux fell into the sea." and says.count(says[0]) == 1, "the film's first caption says what killed him, and no other caption changes: %s" % str(says.slice(0, 2)))
	_ok(month.told(load("res://cutscene/scenes/a_month_back.gd").DATA.duplicate(true), "").beats.any(func(b: Dictionary) -> bool: return str(b.get("text", {}).get("caption", "")).contains("The dogs caught Tux")), "and with no words handed in the script's own stand")
	month.morning({"learned": {}, "seen": [], "met": []})
	var both := {"learned": {"terrier": {"yowl": "weak"}, "leader": {"bat": "weak"}}, "seen": [], "met": []}
	_is(month.died({"by": "dog", "dog": "leader", "place": "", "day": 1, "knows": both}), "the leader is weak to BAT", "killed by the leader with two new weak points, the receipt is the leader's")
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
	_is(month.chance([hit, hit], false, 4), "less than 1%", "on the first try of the last day a cat one short reads the last band")
	_is(month.chance([hit, hit], false, 3), "50%", "and the day before it does not")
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
	await _nights(month, world)
	game.free()


# Each night in the real town, with the bonds that led to it and tomorrow as the seed deals it: played whole, then skipped.
func _nights(month: Node, world: Dictionary) -> void:
	var ways := {"road": 24, "wall": 11, "shutter": 9}
	var plan := TownScript.new()                       # the deal reads every row: the world's town holds one day's only
	plan.load_places()
	for seed_value: int in [1234, 1]:                  # between them the leader stands on the mole, the quay and the terrace
		var stages: Array = Deal.month(seed_value, plan).stages
		var bonds := Bonds.new()
		var tags: Array = ["old", "tomcat", "grey"] if seed_value == 1234 else ["grey", "kitten", "tomcat"]
		for day: int in [1, 2, 3]:
			var emptied := seed_value == 1 and day == 2
			bonds.dusk(day, tags[day - 1], emptied)
			var scene_name: String = ["first_ten_days", "second_ten_days", "last_ten_days"][day - 1]
			var told := world.duplicate()
			var story := bonds.story()
			story.marks = month.bed_marks(Vector3(140.5, 12, 12.5), Vector3(141.4, 12, 12.5), Vector3(138.9, 12, 12.5))      # tomorrow's bed is far from the hollow, as in play
			told.merge({"days_left": 30 - day * 10, "story": story, "wakes": story.marks.tux_roof, "next": stages[day + 1], "ways": ways, "place": {"tag": tags[day - 1]}})
			for skipped: bool in [false, true]:
				var over := [false]
				var play := func() -> void:
					await month.play(scene_name, told)
					over[0] = true
				play.call()
				var d: Node = month._director
				var script: Dictionary = d.scene           # the copy, kept when the director is gone
				var said: Array = Array(d.problems)
				d.problem.connect(func(text: String) -> void: said.append(text))
				var end := [{}]
				d.finished.connect(func(state: Dictionary) -> void: end[0] = state.duplicate(true))
				var hidden: Array = []
				var start := 0.0
				for beat: Dictionary in d.beats.duplicate():
					if skipped:
						break
					d.advance(start + beat.get("still", beat.seconds * 0.62) - d.clock)
					start += beat.seconds
					hidden.append_array(Array(d.frame_faults()).filter(func(f: String) -> bool: return f.ends_with("not in the picture")).map(func(f: String) -> String: return "%s: %s" % [beat.id, f]))
					if beat.id in ["tomorrows-leader", "tux-lies-down-alone"]:
						for box: AABB in d.world.solids():
							if box.grow(-0.02).intersects_segment(d._pose.at, d._now(beat.who) + Vector3(0, 0.5, 0)):
								hidden.append("%s behind %s" % [beat.who, box])
				if skipped:
					d.advance(5.0)
					d.skip()
				d.advance(0.0 if skipped else 100.0)
				var frames := 0
				while not over[0] and frames < 300:
					await process_frame
					frames += 1
				var facts: String = "%s, seed %d, %s%s" % [scene_name, seed_value, bonds.story().lay_against, ", skipped" if skipped else ""]
				_ok(over[0] and said.is_empty() and hidden.is_empty() and month.get_child_count() == 0, "%s: it plays to its end %s%s" % [facts, said, hidden])
				var last: String = "" if end[0].is_empty() else end[0].beats[-1]
				_ok(last.begins_with("noon" if day == 3 else "home"), "%s: it ends on %s" % [facts, last])
				if day < 3 and not end[0].is_empty():
					var dog: Dictionary = stages[day + 1].leader
					var at: Vector3 = end[0].actors.leader.at
					_ok(at == Vector3(dog.x + 0.5, world.town.ground[world.town.idx(dog.x, dog.z)], dog.z + 0.5) and _value(script, "tomorrows-leader") == [dog.n], "%s: tomorrow's leader is the %d at the %s" % [facts, dog.n, dog.post])
				elif day == 3:
					_ok(_value(script, "the-last-leader") == [24, 11, 9], "%s: the three ways wear the month's own numbers" % facts)
	_ok(load("res://cutscene/scenes/first_ten_days.gd").DATA.marks.next_leader == Vector3(210.5, 2, 27.5), "the script itself is not written over")


func _value(script: Dictionary, id: String) -> Array:
	for beat: Dictionary in script.beats:
		if beat.id == id:
			return beat.numbers.map(func(n: Dictionary) -> int: return n.value)
	return []


func _left(month: Node, cam: Camera3D, cat: Node3D, light: Dictionary, sky: Environment, before: int, when: String) -> void:
	_ok(month.get_child_count() == 0 and _nodes() == before, "%s no node is left behind" % when)
	_ok(cam.current and root.get_camera_3d() == cam, "%s the game's camera is current" % when)
	_ok(cat.visible and cat.process_mode == Node.PROCESS_MODE_INHERIT and light.sun.visible and light.world.environment == sky and Engine.time_scale == 1.0, "%s the cat, the light and the clock are back" % when)


func _nodes() -> int:
	return root.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get_parent() != root.get_node("Sound")).size()      # a sound rings out by itself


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
