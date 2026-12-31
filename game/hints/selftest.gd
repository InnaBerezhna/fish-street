extends SceneTree
## Every hint at its moment and not before, in the real main scene with no window.
##   godot --headless --fixed-fps 60 --path . --script res://game/hints/selftest.gd

const Hints := preload("res://game/hints/hints.gd")
const Style := preload("res://look/ui/style.gd")
const Collide := preload("res://levels/collide/collide.gd")
const CatBody := preload("res://game/cat/cat.gd")
const SIDES: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]
const LIMIT_MS := 110000

var failed := 0
var main: Node3D
var hints: Node
var cat: CharacterBody3D
var home: Vector3
var count := {}                    # id: how often it came on screen since the last _only
var two := false                   # the street's own line and this one were up together
var wrong := false                 # a line was up when nobody could act on it
var _was := ""
var _hooked := false               # main.gd makes the node and calls start() itself
var _stopped := false


func _init() -> void:
	_run.call_deferred()


func _process(_dt: float) -> bool:
	if hints != null and is_instance_valid(hints) and is_instance_valid(main):
		if hints.now != _was and hints.now != "":
			count[hints.now] = count.get(hints.now, 0) + 1
		_was = hints.now
		two = two or (hints._prompt.visible and main.street.hint.is_visible_in_tree())
		wrong = wrong or hints._prompt.visible != (hints.now != "")
	if Time.get_ticks_msec() > LIMIT_MS and not _stopped:      # a script error stops _run without a word
		_stopped = true
		print("FAIL  the test did not reach its end")
		print("RESULT failed=%d" % (failed + 1))
		quit(1)
	return false


func _run() -> void:
	seed(1)
	main = load("res://game/main.tscn").instantiate()
	main.with_title = false
	root.add_child(main)
	hints = main.get("hints")
	_hooked = hints != null
	if not _hooked:                                    # before the lead's hook is in: start() keeps his own lines quiet
		hints = Hints.new()
		main.add_child(hints)
		hints.start(main)
	main.street.set_hint("", "")
	cat = main.cat
	await _wait(0.3)
	home = cat.position

	var words := 0
	for id: String in Hints.LINES:
		var line: Array = Hints.LINES[id]
		var n: int = hints._words(id).split(" ").size()
		words += n
		_ok(n < 12, "%s has %d words" % [id, n]) if n >= 12 else null
		_ok(false, "%s names a button the display does not know: %s" % [id, line[0]]) if line[0] != "" and not Style.NAMES.has(line[0]) else null
	_ok(words <= 150, "the whole month has about 150 words of hints: %d" % words)

	# the first minute: where to go, move, then jump, and nothing else
	_ok(hints.now == "leader", "the first morning says at once where to go: %s" % hints.now)
	hints._left = 0.0
	await _wait(Hints.REST + 4.0)
	_ok(hints.now == "", "then nothing for four seconds")
	await _wait(1.5)
	_ok(hints.now == "move", "a player who has not moved is told how after five: %s" % hints.now)
	Input.action_press("left")
	await _wait(0.1)
	Input.action_release("left")
	_ok(hints.now == "", "moving takes the line away")
	await _wait(6.5)
	_ok(hints.now == "jump", "then the jump: %s" % hints.now)
	await _press("jump")
	await _wait(0.2)
	_ok(hints.now == "", "jumping takes it away")
	_ok(count.keys() == ["leader", "move", "jump"], "no other line in the first minute: %s" % [count.keys()])

	main.morning()
	await _until("leader", 1.0)
	_ok(hints.now == "leader", "a new morning says it again to a cat who has not been near the leader")
	cat.put(_beside(_dog("leader").position, 6.0))
	await _wait(0.2)
	_ok(hints.now == "" and hints.over.has("leader"), "near the leader it goes")
	main.morning()
	await _wait(0.5)
	_ok(hints.now != "leader", "and stays away the next morning")
	await _street()
	await _fights()
	await _shut()

	_ok(not two, "never two lines at once")
	_ok(not wrong, "and the line is on screen exactly while a hint is due")
	print("RESULT failed=%d" % failed)
	_stopped = true
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/marks/flat.gd").clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


# ---------------------------------------------------------------- the street

func _street() -> void:
	await _moment("drop", func() -> void: _over_a_dog())
	await _moment("sneak", func() -> void:
		var dog := _dog("terrier")
		cat.put(_beside(dog.position, 4.0)))
	await _moment("hide", func() -> void: _by_a_hide())
	main.morning()
	_only("hide")
	_by_a_hide()
	cat.put(_hide_tile())
	await _wait(0.3)
	_ok(hints.now == "" and hints.over.has("hide"), "hide: a cat that is in one needs no line")
	await _moment("gate", func() -> void:
		var g: Dictionary = main.gates._shut[0]
		cat.put(_beside(g.solid[0].position + Vector3.DOWN * (g.solid[0].position.y - Collide.height_at(main.town, g.solid[0].position.x, g.solid[0].position.z)), 2.0)))

	main.morning()
	_only("push")
	hints.played = 0.0                                 # also in the first minute: he asked
	var shut: Dictionary = main.gates._shut[0]
	var at: Vector3 = shut.solid[0].position
	cat.put(_beside(at + Vector3.DOWN * (at.y - Collide.height_at(main.town, at.x, at.z)), 1.0))
	await _wait(0.3)
	_ok(hints.now == "", "push: not before a gate refuses")
	main.gates.try(cat.position, 0)
	main.street.set_hint("", "")
	await _wait(0.3)
	_ok(hints.now == "", "nor on the first day, when no ham hangs in the town")
	main.today._lay("ham", main.wakes(), {"which": "1"})
	await _until("push", 1.0)
	_ok(hints.now == "push", "push: a refused gate says what raises Push: %s" % hints.now)
	hints.played = Hints.QUIET
	await _moment("old", func() -> void: cat.put(_beside(main.cats.old.position, 2.5)))

	await _moment("bait", func() -> void:
		main.today.small_fish = 1
		cat.put(_beside(_dog("terrier").position, 6.0)))
	await _moment("put", func() -> void:
		_carry()
		cat.put(_beside(_dog("hound").position, 7.0)))
	main.morning()
	_only("put")
	_carry()
	cat.put(_beside(_dog("hound").position, 7.0))
	await _until("put", 1.0)
	await _press("bat")
	await _wait(0.1)
	_ok(not main.today.has_big and hints.now == "", "laying it down takes the line away")
	main.morning()
	await _moment("bed", func() -> void:
		_carry()
		cat.put(main.today._middle(main.today._beds[0]) + Vector3(1.2, 0, 0)), 5.5)
	main.morning()
	await _wait(0.3)


# ---------------------------------------------------------------- the fight

func _fights() -> void:
	var flow: Node = main.flow
	_only("again")
	var hound: Node3D = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "hound" and d.mind == "sleep")[0]      # one that lies still under the drop
	cat.put(hound.position + Vector3(0, 2, 0))
	await _until("again", 1.5)
	_ok(hints.now == "again" and flow.fight != null, "again: the first time one is given: %s" % hints.now)
	await _wait(1.5)

	_only("step")
	await _until("step", 1.0)
	_ok(hints.now == "step", "step: a turn begins with his legs: %s" % hints.now)
	_ok(not hints._prompt.get_global_rect().intersection(flow.hud.clear_rect()).has_area(), "and the line lies beside the fight's chips: %s, %s" % [hints._prompt.get_global_rect(), flow.hud.clear_rect()])
	await _press("right")
	_ok(hints.now == "", "one run takes it away")
	_only("land", ["step"])
	await _until("land", 1.0)
	_ok(hints.now == "land", "land: then how he hits: %s" % hints.now)
	flow._bites = {hound: flow.Grid.patch(main.town, cat.position)}
	_only("coral")
	await _until("coral", 1.0)
	_ok(hints.now == "coral", "coral: on ground a dog will bite: %s" % hints.now)
	flow._bites.clear()
	await _wait(0.3)
	_ok(hints.now == "", "and off it the line goes: %s" % hints.now)
	flow.me.merge({"jump": true, "paw": true}, true)
	_only("ring")
	await _wait(0.3)
	_ok(hints.now == "", "ring: not before he has hit once")
	flow.me.paw = false
	await _until("ring", 1.0)
	_ok(hints.now == "ring", "ring: after his first hit: %s" % hints.now)
	_only("keep", ["ring"])
	await _until("keep", 1.0)
	_ok(hints.now == "keep", "keep: with one move left: %s" % hints.now)

	_only("end")
	await _wait(0.5)
	_ok(hints.now == "", "end: not while a move is left")
	flow.me.jump = false
	flow.me.paw = false
	flow.board.look()
	await _until("end", 1.0)
	_ok(hints.now == "end", "end: said when nothing is left: %s" % hints.now)
	await _press("end_turn")
	_ok(hints.now == "", "ending the turn takes it away")
	hints.over.clear()                                 # every line would be due now
	count.clear()
	while flow.fight != null and flow.busy:
		if hints.now != "":
			wrong = true
		await process_frame
	_ok(not wrong, "no line while the dogs move")

	main.morning()
	await _wait(0.3)


# ---------------------------------------------------------------- when nothing may be said

func _shut() -> void:
	_only("jump", ["move"])
	paused = true
	for i in 400:                                      # longer than the wait
		await process_frame
	_ok(hints.now == "", "none under a card")
	paused = false
	await _wait(5.5)
	_ok(hints.now == "jump", "it comes when the card is gone")
	paused = true
	await process_frame
	await process_frame
	_ok(not hints._prompt.visible, "and a card takes a line away")
	paused = false

	_only("")
	hints.over.clear()                                 # the real dusk frame, with every line still unsaid
	main.today.won.emit(main.today._beds[0])
	var said := false
	for i in 200:
		await process_frame
		said = said or hints.now != ""
	_ok(main.index == 1 and not said, "none in the dusk frame")
	while main.index == 1:
		await process_frame
	cat = main.cat
	if not _hooked:
		hints.start(main)
	_only("jump", ["move"])
	hints._met.clear()
	await _wait(5.5)
	_ok(hints.now == "jump", "on day 2 the node reads the new cat: %s" % hints.now)
	await _press("jump")
	await _wait(0.2)
	_ok(hints.now == "", "and hears him jump")

	main.films = true
	hints.over.clear()
	main._won(main.today._beds[0])
	said = false
	for i in 300:
		await process_frame
		said = said or hints.now != ""
	_ok(main.memory._director != null and main.memory._director.playing, "a film plays")
	_ok(not said, "none in a film: %s" % [count])


# ---------------------------------------------------------------- the test's own hands

## Everything else counts as known, so one hint is looked at alone.
func _only(id: String, known := []) -> void:
	hints._hide()
	hints.over.clear()
	for other: String in Hints.LINES:
		if other != id:
			hints.over[other] = true
	for k: String in known:
		hints.over[k] = true
	hints._met.clear()
	hints._rest = 0.0
	hints._had_big = false
	hints.played = maxf(hints.played, Hints.QUIET)
	count.clear()
	_was = ""


## The hint is not there at home, comes when its moment is staged, and does not come twice.
func _moment(id: String, stage: Callable, wait := 0.5) -> void:
	main.morning()
	var roof: Dictionary = main.town.things_of(["home"])[0]      # the first morning begins beside the old cat, among his dogs: nothing is near up here
	main.cat.put(Vector3(roof.x + 0.5, roof.y, roof.z + 0.5))
	_only(id)
	await _wait(0.3)
	_ok(hints.now == "", "%s: not before its moment" % id)
	stage.call()
	await _until(id, wait)
	_ok(hints.now == id, "%s: said at its moment: %s" % [id, hints.now])
	hints._left = 0.0
	await _wait(Hints.REST + 0.3)
	_ok(count == {id: 1}, "%s: once: %s" % [id, count])


func _until(id: String, seconds: float) -> void:
	for i in int(seconds * 60.0):
		if hints.now == id:
			return
		await process_frame


func _carry() -> void:
	main.today._holder = "tux"
	cat.carry = true


func _dog(kind: String) -> Node3D:
	return main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == kind)[0]


## Level ground this far from a place, or the place itself.
func _beside(at: Vector3, far: float) -> Vector3:
	for dir in SIDES:
		var p := at + dir * far
		var y := Collide.height_at(main.town, p.x, p.z, at.y + 0.5)
		if not is_nan(y) and absf(y - at.y) < 0.4:
			return Vector3(p.x, y, p.z)
	return at


## A tile he can hide in, with level ground two tiles off.
func _hide_tile() -> Vector3:
	for i: int in main.pack.hides:
		var x: int = i % main.town.w
		var z: int = i / main.town.w
		var at := Vector3(x + 0.5, main.town.ground[i], z + 0.5)
		if _beside(at, 2.0) != at and not main.town.thin.has(i):
			return at
	return Vector3.INF


## Beside a hide, and a dog that sees stands across it.
func _by_a_hide() -> void:
	var at := _hide_tile()
	var dog := _dog("terrier")
	dog.frozen = false
	dog.set_physics_process(false)
	dog.position = at + (at - _beside(at, 2.0)) * 3.0
	cat.put(_beside(at, 2.0))


## On something at least a jump over a dog, within a few tiles of it.
func _over_a_dog() -> void:
	for dog: Node3D in main.pack.dogs:
		for z in range(floori(dog.position.z) - 2, floori(dog.position.z) + 3):
			for x in range(floori(dog.position.x) - 2, floori(dog.position.x) + 3):
				if not main.town.inside(x, z):
					continue
				var i: int = main.town.idx(x, z)
				if main.town.standable(i) and main.town.top[i] - dog.home_y >= 2.0:
					dog.frozen = true
					cat.put(Vector3(x + 0.5, main.town.top[i], z + 0.5))
					return


func _press(action: String) -> void:
	for down: bool in [true, false]:                   # a real event, so that main.gd hears it too
		var e := InputEventAction.new()
		e.action = action
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
