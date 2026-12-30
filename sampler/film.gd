extends "res://cutscene/demo/demo.gd"
## The demo's own player on the dressed town: same options, same sheet.
##   godot --path . res://sampler/film.tscn -- --scene a_month_back --shots <folder>     NN.png a beat, and sheet.png

const FilmStage := preload("res://sampler/film_stage.gd")


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var file := _arg(a, "--scene", "a_month_back")
	shots = _arg(a, "--shots", "")
	quit_after = a.has("--quit") or shots != ""
	skip_at = float(_arg(a, "--skip-at", "-1"))
	for t: String in _arg(a, "--also", "").split(",", false):
		_also.append(float(t))
	vp = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var window := CanvasLayer.new()
	add_child(window)
	var view := TextureRect.new()
	view.texture = vp.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	window.add_child(view)
	Look.setup(vp)
	stage = FilmStage.new()
	vp.add_child(stage)
	stage.build()
	world = FilmStage.Live.new()
	world.stage = stage
	scene = load("res://cutscene/scenes/%s.gd" % file).DATA
	Director.set_stage(scene, world)
	var opening: Array = OPENINGS.get(scene["id"], OPENINGS["a-month-back"])
	Look.aim(stage.game_cam, opening[0], opening[1])
	world.day_target = opening[2]
	stage.game_cam.current = true
	director = Director.new()
	director.max_rank = int(_arg(a, "--rank", "3"))
	director.narrator_on = a.has("--narrator")
	director.pause_when_unfocused = false
	vp.add_child(director)
	var link := preload("res://sound/cutscene_link.gd").new()
	add_child(link)
	link.connect_to(director)
	director.problem.connect(func(text: String) -> void: print("PROBLEM ", text))
	director.cue.connect(func(n: String) -> void: print("%6.2f cue   %s" % [director.clock, n]))
	director.music.connect(func(n: String) -> void: print("%6.2f music %s" % [director.clock, n]))
	director.beat_began.connect(func(i: int, id: String) -> void: print("%6.2f beat %d %s" % [director.clock, i + 1, id]))
	director.finished.connect(_finished)
	for i in 36:                                     # the game's own frame for a moment, so the hand-over can be seen
		await get_tree().process_frame
	var month := Months.at(int(_arg(a, "--month", "1")), int(opening[3]))
	director.play(scene, month, world)
	var from := float(_arg(a, "--from", "0"))
	if from > 0.0:
		director.advance(from)
	print("playing %s: %d beats, %.1f seconds, month \"%s\"" % [scene["id"], director.beats.size(), director.total, month["name"]])


func _finished(state: Dictionary) -> void:
	print("spots not in the level data: ", (stage as FilmStage).fallbacks.keys())
	await super(state)


# Quitting while the music plays leaves its streams in use: the sound kit stops them, then quits.
func _sheet() -> void:
	await super()
	await Music.quit_game()
