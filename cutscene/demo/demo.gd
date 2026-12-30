extends Node
## Plays one cut-scene on the demo stage, in a window, and can save a picture of every beat.
##   Godot --path . -- --scene a_month_back                         watch it (Escape: tap to pause, hold to skip)
##   Godot --path . -- --scene a_month_back --shots <folder>        save <folder>/NN.png for every beat, and sheet.png
##   Godot --path . --write-movie <file.avi> --fixed-fps 60 -- --scene a_month_back --quit      record a film
## Other options: --month <1..12> (a sample month, see cutscene/months.gd), --rank <1..3>, --narrator,
## --skip-at <seconds> (hold the pause button from then on), --from <seconds> (start that far in),
## --also <seconds,seconds,...> (with --shots: more pictures, at those moments, saved as at-<seconds>.png).
## The stage is always drawn at 1920 by 1080 and fitted to the window.

const Look := preload("res://look/look.gd")
const Stage := preload("res://cutscene/demo/stage.gd")
const DemoWorld := preload("res://cutscene/demo/demo_world.gd")
const Director := preload("res://cutscene/director.gd")
const Months := preload("res://cutscene/months.gd")
const Style := preload("res://look/ui/style.gd")

## What the game would hand each cut-scene: [what its camera aims at when the cut-scene starts, its zoom,
## the frame the next day starts from, how many dusks of the month have gone by].
const OPENINGS := {
	"a-month-back": [Vector3(13.4, 6.0, 16.6), 0.6, Vector3(89.0, 6.0, 20.0), 0],
	"the-first-ten-days": [Vector3(87.6, 6.0, 19.0), 0.5, Vector3(87.6, 8.0, 15.5), 1],
}

var vp: SubViewport
var stage: Stage
var world: DemoWorld
var director: Director
var scene := {}
var shots := ""
var quit_after := false
var skip_at := -1.0
var _taken := {}
var _also: PackedFloat32Array = []
var _done := false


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
	stage = Stage.new()
	vp.add_child(stage)
	stage.build()
	world = DemoWorld.new()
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


func _arg(a: PackedStringArray, key: String, fallback: String) -> String:
	var i := a.find(key)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else fallback


func _process(_delta: float) -> void:
	if OS.has_feature("movie"):
		RenderingServer.force_draw(false)       # or a covered window repeats its last picture into the film
	if director == null or not director.playing:
		return
	if skip_at >= 0.0 and director.clock >= skip_at:
		director.press(true)
	if shots == "":
		return
	for t: float in _also:
		if director.clock >= t and not _taken.has(t):
			_taken[t] = true
			_snap("%s/at-%05.1f.png" % [shots, t])
	var start := 0.0
	for i in director.beats.size():
		var b: Dictionary = director.beats[i]
		var when := start + float(b.get("still", float(b["seconds"]) * 0.62))
		start += float(b["seconds"])
		if director.clock >= when and not _taken.has(i):
			_taken[i] = true
			_snap("%s/%02d.png" % [shots, i + 1])


func _snap(path: String) -> void:
	RenderingServer.force_draw(false)           # a covered window draws nothing by itself
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err := vp.get_texture().get_image().save_png(path)
	print("SHOT %s %s" % [path, "saved" if err == OK else "FAILED"])


func _finished(state: Dictionary) -> void:
	print("finished at %.2f. Where everyone stands:" % director.clock)
	for who: String in state["actors"]:
		var r: Dictionary = state["actors"][who]
		print("  %-7s at %s  state \"%s\"" % [who, str((r["at"] as Vector3).snapped(Vector3.ONE * 0.01)), r["state"]])
	print("  dials ", state["dials"])
	_done = true
	if not quit_after:
		return
	for i in 45:                                     # the game's frame again, with no cut
		await get_tree().process_frame
	if shots != "":
		await _sheet()
	get_tree().quit(0)


# One page with every beat's picture, its number, its name and its seconds.
func _sheet() -> void:
	var n := director.beats.size()
	var cols := 4
	var rows := ceili(n / float(cols))
	var cell := Vector2i(640, 360)
	var gap := 24
	var head := 110
	var page := SubViewport.new()
	page.size = Vector2i(cols * (cell.x + gap) + gap, head + rows * (cell.y + 64 + gap) + gap)
	page.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	page.disable_3d = true
	add_child(page)
	var back := ColorRect.new()
	back.color = Look.INK
	back.size = page.size
	page.add_child(back)
	var title := Style.label("%s   %d beats, %.0f seconds" % [scene["name"], n, director.total], 48)
	title.position = Vector2(gap, 24)
	page.add_child(title)
	for i in n:
		var b: Dictionary = director.beats[i]
		var at := Vector2(gap + (i % cols) * (cell.x + gap), head + (i / cols) * (cell.y + 64 + gap))
		var img := Image.load_from_file("%s/%02d.png" % [shots, i + 1])
		if img != null:
			var pic := TextureRect.new()
			pic.texture = ImageTexture.create_from_image(img)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.position = at
			pic.size = cell
			page.add_child(pic)
		var words := Style.label("%02d  %s  (%s s, rank %d)" % [i + 1, b["id"], str(b["seconds"]), int(b["rank"])], 22)
		words.position = at + Vector2(0, cell.y + 10)
		page.add_child(words)
	for i in 3:
		await get_tree().process_frame
	RenderingServer.force_draw(false)
	var err := page.get_texture().get_image().save_png(shots + "/sheet.png")
	print("SHEET %s/sheet.png %s" % [shots, "saved" if err == OK else "FAILED"])
