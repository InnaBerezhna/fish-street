extends SceneTree
## The three nights, without a window, in every sample month. It plays them twice: on the kit's stand-in stage, and
## on the film's animals among the walls of the live town, where nothing may stand between the camera and its animal.
##   godot --headless --fixed-fps 60 --path . --script res://cutscene/scenes/selftest.gd

const Director := preload("res://cutscene/director.gd")
const Actor := preload("res://cutscene/actor.gd")
const Months := preload("res://cutscene/months.gd")
const Stage := preload("res://cutscene/demo/stage.gd")
const DemoWorld := preload("res://cutscene/demo/demo_world.gd")
const FilmTown := preload("res://game/month/film_town.gd")
const Look := preload("res://look/look.gd")
const SCENES := ["first_ten_days", "second_ten_days", "last_ten_days"]      # in the order of the dusks they follow
## Which cat a beat belongs to one night of: no beat of this kind plays for another cat.
const NIGHTS := {"tux-lies-against-the-old-cat": "old_cat", "the-kitten-climbs-on": "old_cat", "tux-taps-as-he-did": "old_cat",
	"the-kitten-adds-a-cap": "kitten", "the-kitten-goes-first-terrier": "kitten", "the-kitten-goes-first": "kitten",
	"the-tomcat-waits-to-eat": "tomcat", "the-tomcat-lays-five-places": "tomcat", "the-tomcat-opens-the-gate": "tomcat", "the-tomcat-brings-another-fish": "tomcat",
	"the-grey-cat-comes-down": "grey", "the-grey-cat-turns-from-the-road": "grey", "the-grey-cat-looks-at-tux-last": "grey", "tux-lies-down-alone": "nobody"}


var failed := 0
var link: GDScript          # it names the autoloads, which are not there yet when this file is read
var vp: SubViewport


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	link = load("res://sound/cutscene_link.gd")
	vp = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	root.add_child(vp)
	for i in SCENES.size():
		_script_holds(load("res://cutscene/scenes/%s.gd" % SCENES[i]).DATA, i + 1)
	var stage := Stage.new()
	vp.add_child(stage)
	stage.build()
	var demo := DemoWorld.new()
	demo.stage = stage
	for i in SCENES.size():
		_plays(load("res://cutscene/scenes/%s.gd" % SCENES[i]).DATA, i + 1, demo, "stand-in", false)
	stage.free()

	var town: Object = load("res://levels/town.gd").new()
	town.load_places()
	var film := FilmTown.new()
	film.live = town
	film.drawn = Node3D.new()
	film.add_child(film.drawn)
	vp.add_child(film)
	film.build()
	var live := FilmTown.Live.new()
	live.stage = film
	for i in SCENES.size():
		_plays(load("res://cutscene/scenes/%s.gd" % SCENES[i]).DATA, i + 1, live, "live town", true)
	film.free()

	print("RESULT failed=%d" % failed)
	vp.free()
	Look.clear()
	root.get_node("Music").death()                    # as in game/fight/selftest.gd: no music file is left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


# What can be read off the script without playing it.
func _script_holds(scene: Dictionary, dusk: int) -> void:
	var id: String = scene.id
	var bad: Array = Array(Director.unknown_acts(scene))
	var ids := {}
	var names: Array = scene.cast.keys()
	for who: String in scene.cast:
		bad.append_array(_unmarked(scene, names, (scene.cast[who] as Array).filter(func(w: String) -> bool: return not Actor.POSES.has(w)), "cast " + who))
	for b: Dictionary in scene.beats:
		if ids.has(b.id):
			bad.append("two beats are called " + b.id)
		ids[b.id] = true
		if b.rank > 2:
			bad.append("%s has rank 3" % b.id)
		if b.seconds < 3.0 or b.seconds > 6.0:
			bad.append("%s holds %.1f seconds" % [b.id, b.seconds])
		var spots: Array = []
		for act: Dictionary in b.get("acts", []):
			if not act.who in names:
				bad.append("%s: %s is not in the cast" % [b.id, act.who])
			for key: String in ["to", "toward", "around"]:
				if act.has(key):
					spots.append(act[key])
			if act.get("at", 0.0) + act.get("for", 0.0) > b.seconds + 0.001:
				bad.append("%s: %s %s runs past the end" % [b.id, act.who, act.do])
		for shot: Dictionary in [b.shot, b.shot.get("a", {}), b.shot.get("b", {})]:
			spots.append_array(shot.get("with", []))
			if shot.has("on"):
				spots.append(shot.on)
		for n: Dictionary in b.get("numbers", []):
			spots.append(n.on)
		bad.append_array(_unmarked(scene, names, spots, b.id))
		for c: Dictionary in b.get("cues", []):
			if (c.has("cue") and not link.CUES.has(c.cue.trim_suffix("_off"))) or (c.has("music") and not c.music in link.MUSIC):
				bad.append("%s: no sound for %s" % [b.id, c])
	_ok(bad.is_empty(), "%s: every act, animal, mark and sound exists %s" % [id, bad])

	var wrong: Array = []
	for n in range(1, 13):
		var month := Months.at(n, dusk)
		var total := 0.0
		var core := 0.0
		var ends := 0
		for b: Dictionary in Director.pick(scene, month):
			total += b.seconds
			core += b.seconds if b.rank == 1 else 0.0
			ends += int(b.id.begins_with("home") or b.id.begins_with("noon"))
			if NIGHTS.get(b.id, month.lay_against) != month.lay_against:
				wrong.append("month %d plays %s" % [n, b.id])
			if month.left.has("grey") and b.id in ["the-grey-cat-stays", "noon-with-the-grey-cat", "noon-with-both"]:
				wrong.append("month %d: the grey cat has left and plays %s" % [n, b.id])
		# the note's one exception: the second ten days, a night for nobody and nothing finished
		var least := 25.0 if dusk == 2 and month.lay_against == "nobody" and month.kitten_finished.is_empty() else 30.0
		if total < 30.0 or total > 60.0 or core < least or ends != 1:
			wrong.append("month %d: %.0f s, rank 1 %.0f s, %d last frames" % [n, total, core, ends])
	_ok(wrong.is_empty(), "%s: 30 to 60 seconds, one last frame, and only the beats of its own cat, in 12 months %s" % [id, wrong])


func _unmarked(scene: Dictionary, names: Array, spots: Array, where: String) -> Array:
	return spots.filter(func(n: String) -> bool: return not (n in names or scene.marks.has(n) or Stage.MARKS.has(n))) \
		.map(func(n: String) -> String: return "%s: no mark %s" % [where, n])


func _plays(scene: Dictionary, dusk: int, world: Object, where: String, sight: bool) -> void:
	var problems: Array = []
	var differs: Array = []
	var faults := {}
	for n in range(1, 13):
		var month := Months.at(n, dusk)
		var full := _play(scene, month, world, -1.0, problems, faults, sight)
		var half := _play(scene, month, world, full.get("clock", 0.0) * 0.5, problems, {}, false)
		if full.is_empty() or half.is_empty() or not _same(full, half):
			differs.append(n)
	_ok(problems.is_empty(), "%s, %s: 12 months play to the end with no problem %s" % [scene.id, where, problems.slice(0, 5)])
	_ok(differs.is_empty(), "%s, %s: a skip halfway ends as a full play does %s" % [scene.id, where, differs])
	_ok(faults.is_empty(), "%s, %s: the camera sees the animal of each beat%s" % [scene.id, where, "" if faults.is_empty() else "\n        " + "\n        ".join(faults.keys())])


# Returns the state `finished` gives, or {} when it never came. `skip` below 0 plays it whole.
func _play(scene: Dictionary, month: Dictionary, world: Object, skip: float, problems: Array, faults: Dictionary, sight: bool) -> Dictionary:
	Director.set_stage(scene, world)
	var d: Node = Director.new()
	d.pause_when_unfocused = false
	vp.add_child(d)
	d.set_process(false)
	var end := [{}]
	d.finished.connect(func(state: Dictionary) -> void: end[0] = state.duplicate(true))
	d.problem.connect(func(text: String) -> void: problems.append(text))
	d.play(scene, month, world)
	if skip >= 0.0:
		d.advance(skip)
		d.skip()
		for i in 12:
			d.advance(0.1)
	else:
		var start := 0.0
		for b: Dictionary in d.beats.duplicate():
			d.advance(start + b.get("still", b.seconds * 0.62) - d.clock)
			for f: String in d.frame_faults():
				faults["%s: %s" % [b.id, f]] = true
			if sight and str(b.shot.get("stand", "")) != "day":
				var chest: Vector3 = d._now(b.who) + Vector3(0, 0.5, 0)
				for box: AABB in world.solids():
					if box.grow(-0.02).intersects_segment(d._pose.at, chest):
						faults["%s: a wall hides %s: %s from %s" % [b.id, b.who, box, d._pose.at]] = true
			start += b.seconds
		d.advance(100.0)
	d.free()
	return end[0]


func _same(a: Dictionary, b: Dictionary) -> bool:
	for who: String in a.actors:
		var x: Dictionary = a.actors[who]
		var y: Dictionary = b.actors[who]
		if not x.at.is_equal_approx(y.at) or absf(angle_difference(x.heading, y.heading)) > 0.001 or x.state != y.state or x.carry != y.carry or x.shown != y.shown or x.face != y.face:
			return false
	for dial: String in a.dials:
		if not is_equal_approx(a.dials[dial], b.dials[dial]):
			return false
	return a.beats == b.beats and a.camera.at.is_equal_approx(b.camera.at)


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
