extends Node
## Plays one cut-scene in the game's own town. A cut-scene is data: a list of beats (see FORMAT.md).
##     var director := preload("res://cutscene/director.gd").new()
##     add_child(director)                              # in the same viewport as the town
##     director.finished.connect(_on_cutscene_finished) # put the bodies where the report says, then play on
##     director.play(preload("res://cutscene/scenes/a_month_back.gd").DATA, month, world)
##
## What the player does with it: reads what the night bought and what it cost, sees tomorrow before it
## starts, rests after the hardest minute of the day, and holds the pause button for a second to skip it.
##
## The director keeps its own clock. advance(seconds) moves it, so a test can run a whole cut-scene in a
## moment. It moves puppets (cutscene/actor.gd), never a physics body, and it plays no sound: it only
## emits cue() and music().

signal started(id: String)
signal beat_began(index: int, id: String)
signal cue(name: String)                 # a sound to play once
signal music(state: String)              # the music changes to this state
signal finished(state: Dictionary)       # where everything stands now: see state()
signal problem(text: String)             # something in the script could not be done; the cut-scene goes on

const World := preload("res://cutscene/world.gd")
const Actor := preload("res://cutscene/actor.gd")
const Style := preload("res://look/ui/style.gd")
const Look := preload("res://look/look.gd")

## How far the camera stands from its subject, in metres, for each size of shot.
const SIZES := {"close": 3.4, "mid": 8.0, "wide": 24.3, "town": 60.0}
## Where the camera stands: [degrees swung round the subject (minus is to the left), degrees looking down].
## "stay" leaves the camera where the last shot or the game left it; "day" takes it to the day's first frame.
const STANDS := {"game": [0.0, 27.5], "low": [0.0, 7.0], "left": [-32.0, 15.0], "right": [32.0, 15.0], "high": [0.0, 52.0], "day": [0.0, 27.5], "stay": [0.0, 27.5]}
const MOVES: Array[String] = ["hold", "push_in", "pull_back", "pan", "follow", "tour", "travel"]
const EASES: Array[String] = ["in_out", "out", "in"]
const FOV := 40.0
const BAR := 0.115                       # each black bar's share of the picture's height
const BAR_SECONDS := 0.7
const HOLD_TO_SKIP := 1.0
const TAP := 0.3
const SKIP_HINT := 3.0                   # [ASSUMPTION] the first seconds of a film say that it can be skipped
const PAN_LEAD := 0.5      # a pan waits this long on its subject before it goes
const PAN_REST := 0.9      # and rests this long on what it went to
const TOUR_REST := 1.0     # a tour rests this long on each of its stops
const COUNT_SIZE := 56
const CAPTION_SIZE := 60
const TITLE_SIZE := 130
const OVER_HEAD := 0.8                  # metres between a head and the middle of its number's foot: the owner saw a 12 on the dog's face

var max_rank := 3                        # beats above this rank are left out (3 plays everything)
var narrator_on := false                 # the narrator's lines are shown and spoken
var pause_when_unfocused := true

var world: World
var scene := {}
var month := {}
var beats: Array = []                    # the beats that play this month
var clock := 0.0
var total := 0.0
var playing := false
var paused := false
var problems := PackedStringArray()
var camera: Camera3D

var _actors := {}                        # name -> Actor
var _missing := {}                       # names the script uses that are not in town
var _bases := {}                         # name -> where it stood when the current beat began
var _spots := {}                         # name -> Vector3 when the current beat began
var _at := -1
var _beat_start := 0.0
var _last := -1.0                        # how far into the beat the last advance got
var _dials := {}
var _dial_from := {}
var _pose := {}                          # the camera now: {"at", "look", "fov"}
var _from := {}                          # the camera when the beat began
var _a := {}
var _b := {}
var _room := 0.0
var _blend := 0.0
var _lift := 0.0
var _arc_lift := 0.0                     # the same for the travel inside a beat
var _arc_back := 0.0                     # how far that travel draws back in its middle
var _chord: Array = []                   # a follow shot's rail: where its subject starts and ends
var _stops: Array = []                   # a tour: one pose for each stop
var _legs: Array = []                    # and [lift, draw back] for the travel to the next
var _numbers := {}                       # the place it stands over -> {"value", "from": clock, "pale_from": clock}
var _skip := 0                           # 0 playing, 1 the bars are closing, 2 they are opening on the last frame
var _skip_t := 0.0
var _skip_from := 0.0
var _quiet := false                      # running through beats for a skip: nothing is animated or announced
var _held := 0.0
var _forced := -1
var _bars := 0.0
var _layer: CanvasLayer
var _bar_top: ColorRect
var _bar_low: ColorRect
var _line: Label
var _tail: Polygon2D        # from the words down to who says them
var _count: Label
var _caption: Label      # what the player must be told, large, in the middle of the picture's top
var _title: Label        # one line at title size in the middle of the picture; a caption then stands under it
var _narrator: Label
var _ring: Control
var _note: Label
var _voice: AudioStreamPlayer


# ---------- what plays ----------

## True if the condition holds in this month. "" always holds. See FORMAT.md for the words.
static func holds(condition: String, m: Dictionary) -> bool:
	for part: String in condition.split(" and ", false):
		var words := part.strip_edges().split(" ", false)
		var flip := false
		if words.size() > 0 and words[0] == "not":
			flip = true
			words.remove_at(0)
		if words.size() != 3:
			return false
		var left = fact(words[0], m)
		var right := words[2]
		var ok := false
		match words[1]:
			"has":
				ok = left is Array and ((left as Array).has(right) or (right.is_valid_int() and (left as Array).has(int(right))))
			"==", "!=":
				var same := str(left) == right
				if (left is int or left is float) and right.is_valid_float():
					same = is_equal_approx(float(left), float(right))
				ok = same == (words[1] == "==")
			_:
				var l := float(left) if (left is int or left is float) else 0.0
				var r := float(right)
				ok = (words[1] == ">=" and l >= r) or (words[1] == "<=" and l <= r) or (words[1] == ">" and l > r) or (words[1] == "<" and l < r)
		if ok == flip:
			return false
	return true


## One fact of the month: "scar", or "nights.grey" for a number kept for each cat.
static func fact(path: String, m: Dictionary) -> Variant:
	var keys := path.split(".")
	var v = m.get(keys[0], "")
	if keys.size() > 1:
		return (v as Dictionary).get(keys[1], 0) if v is Dictionary else 0
	return v


## The beats of a cut-scene that play in this month, in order.
static func pick(scene_: Dictionary, m: Dictionary, rank_limit := 3) -> Array:
	var out: Array = []
	for b: Dictionary in scene_.get("beats", []):
		if int(b.get("rank", 1)) <= rank_limit and holds(b.get("when", ""), m):
			out.append(b)
	return out


## Puts the town as the script expects to find it: each animal of the cast at its mark, and the dials where
## the cut-scene starts. The game has no need of it when its own month has already left the town so. Use it
## for a demo, for a test, or for a cut-scene that opens the game.
static func set_stage(scene_: Dictionary, w: World) -> void:
	var cast: Dictionary = scene_.get("cast", {})
	for who: String in cast:
		var a := w.actor(who)
		if a == null:
			continue
		var entry: Array = cast[who] if cast[who] is Array else [cast[who]]
		var where = mark_of(scene_, w, entry[0])
		if where == null:
			continue
		a.global_position = where
		a.visible = true
		var feel: Node = a.get("feel")
		if feel != null:
			feel.set("state", Actor.POSES.get(entry[1], "") if entry.size() > 1 else "")
			var toward = mark_of(scene_, w, entry[2]) if entry.size() > 2 else null
			if toward != null:
				feel.call("snap_heading", atan2(-(toward.z - where.z), toward.x - where.x))
			feel.call("settle")
	w.set_dial("sun", {"noon": 0.0, "dusk": 75.0, "morning": -50.0}.get(scene_.get("light", "noon"), 0.0))
	var start: Dictionary = scene_.get("start", {})
	for d: String in start:
		w.set_dial(d, start[d])


## Every act in the script that the actor does not have, with the beat's number in the script (from 1).
static func unknown_acts(scene_: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	var all: Array = scene_.get("beats", [])
	for i in all.size():
		for act: Dictionary in all[i].get("acts", []):
			var what := str(act.get("do", ""))
			if not (Actor.POSES.has(what) or Actor.SHOTS.has(what) or Actor.MOVES.has(what) or what in Actor.SETS):
				out.append("beat %d \"%s\": the actor has no act \"%s\"" % [i + 1, all[i].get("id", "?"), what])
	return out


# ---------- playing ----------

## Starts a cut-scene. `month_` is the Dictionary the conditions are read against.
func play(scene_: Dictionary, month_: Dictionary, world_: World) -> void:
	if playing:
		_end()
	scene = scene_
	month = month_
	world = world_
	if month.has("marks"):                           # the game says where it happened: its marks come before the scene's and the town's
		scene = scene.duplicate()
		scene["marks"] = scene.get("marks", {}).merged(month["marks"], true)
		set_stage(scene, world)
	problems = PackedStringArray()
	playing = false
	beats = pick(scene, month, max_rank)
	var unknown := unknown_acts(scene)
	if not unknown.is_empty():                       # an act nobody knows never plays as nothing
		for text: String in unknown:
			_problem(text)
		push_error("\n".join(unknown))
		return
	total = 0.0
	for b: Dictionary in beats:
		total += float(b["seconds"])
	clock = 0.0
	_at = -1
	_last = -1.0
	_skip = 0
	_held = 0.0
	_numbers = {}
	paused = false
	playing = true
	_actors = {}
	for who: String in scene.get("cast", {}):
		_take(who)
	for b: Dictionary in beats:                      # anyone a beat names who is not in the cast
		for act: Dictionary in b.get("acts", []):
			if act.get("who", "") != "" and not _actors.has(act["who"]) and not _missing.has(act["who"]):
				_take(act.get("who", ""))
	_dials = {}
	for d in World.DIALS:
		_dials[d] = world.dial(d)
	camera = Camera3D.new()
	camera.name = "CutsceneCamera"
	camera.fov = FOV
	camera.near = 0.3
	camera.far = 600.0
	add_child(camera)
	var game := world.game_camera()
	if game != null and game.is_inside_tree():
		_pose = {"at": game.global_position, "look": game.global_position - game.global_basis.z * SIZES["wide"], "fov": game.fov}
	else:
		_pose = {"at": Vector3(0, 12, 24), "look": Vector3.ZERO, "fov": FOV}
	_show_camera()
	camera.current = true
	_overlay()
	started.emit(str(scene.get("id", "")))
	if beats.is_empty():
		_problem("no beat of this cut-scene plays in this month")
		_end()
		return
	advance(0.0)


func _take(who: String) -> void:
	var a := world.actor(who)
	if a == null or not is_instance_valid(a):
		_missing[who] = true
		_problem("no animal named \"%s\" is in town: what it does in this cut-scene is left out" % who)
		return
	var puppet: Node = Actor.new()
	puppet.name = "Puppet_" + who
	add_child(puppet)
	puppet.call("take", who, a)
	if who == "tux" and a.has_method("set_scar"):
		var scar := str(month.get("scar", "none"))
		a.call("set_scar", "" if scar == "none" else scar)
	_actors[who] = puppet


func _problem(text: String) -> void:
	var line := "cut-scene \"%s\": %s" % [scene.get("id", "?"), text]
	problems.append(line)
	push_warning(line)
	problem.emit(line)


## Moves the cut-scene's clock on by `seconds`. The director calls it every frame; a test calls it itself.
func advance(seconds: float) -> void:
	if not playing:
		return
	_button(seconds)
	if _skip == 1:                                   # the two bars close over the picture, then the rest is run through
		_skip_t += seconds
		_bars = lerpf(_skip_from, 0.5 / BAR, _ease(_skip_t / 0.3, "in_out"))
		if _skip_t >= 0.3:
			_quiet = true
			_run(total, 0.0)
			_quiet = false
			_skip = 2
			_skip_t = 0.0
		_paint()
		return
	if _skip == 2:                                   # they open on the frame the day starts from
		_skip_t += seconds
		_bars = lerpf(0.5 / BAR, 0.0, _ease(_skip_t / 0.6, "in_out"))
		_paint()
		if _skip_t >= 0.6:
			_end()
		return
	if paused:
		for who: String in _actors:
			(_actors[who] as Node).call("show_now", 0.0)
		_paint()
		return
	_run(clock + seconds, seconds)


## Skips to the end at once. The state is the same as after a full play.
func skip() -> void:
	if playing and _skip == 0:
		_skip = 1
		_skip_t = 0.0
		_skip_from = _bars
		paused = false
		if _voice != null:
			_voice.stop()


## The pause button, for a test or for a game that reads its own input: true while it is held down.
## Left alone, the director reads the "pause" action if the project has one, else Escape and the pad's Start.
func press(down: bool) -> void:
	_forced = 1 if down else 0


func _down() -> bool:
	if _forced >= 0:
		return _forced == 1
	if DisplayServer.get_name() == "headless":
		return false
	if InputMap.has_action("pause"):
		return Input.is_action_pressed("pause")
	return Input.is_key_pressed(KEY_ESCAPE) or Input.is_joy_button_pressed(0, JOY_BUTTON_START)


func _button(dt: float) -> void:
	if _down():
		_held += dt
		if _held >= HOLD_TO_SKIP:
			skip()
	else:
		if _held > 0.0 and _held < TAP and _skip == 0:
			paused = not paused                      # a tap
		_held = 0.0


func _process(delta: float) -> void:
	if playing:
		advance(delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and playing and pause_when_unfocused and _skip == 0:
		paused = true


func _run(to: float, dt: float) -> void:
	to = minf(to, total)
	while playing:
		if _at < 0:
			_enter(0)
		var b: Dictionary = beats[_at]
		var end := _beat_start + float(b["seconds"])
		var over := to >= end - 0.00001
		_play_beat(b, float(b["seconds"]) if over else to - _beat_start, dt)
		clock = end if over else to
		if not over:
			break
		if _at == beats.size() - 1:
			if _skip == 0:
				_end()
			break
		_enter(_at + 1)
	if playing and not _quiet:
		_paint()


func _enter(i: int) -> void:
	_at = i
	_beat_start = 0.0
	for k in i:
		_beat_start += float(beats[k]["seconds"])
	_last = -1.0
	var b: Dictionary = beats[i]
	_bases = {}
	_spots = {}
	for who: String in _actors:
		var puppet: Node = _actors[who]
		_bases[who] = puppet.call("base")
		_spots[who] = puppet.get("at")
	_dial_from = _dials.duplicate()
	_set_dial("back", 1.0 if b.get("back", false) else 0.0)
	for n: Dictionary in b.get("numbers", []):       # a number named again keeps standing; it can only turn pale
		var on: String = n.get("on", "")
		var when := _beat_start + float(n.get("at", 0.0))
		if n.get("gone", false):                     # it is taken down
			var was = _now(str(n.get("on", "")))
			if was != null:
				world.number(str(n.get("on", "")), was, 0, 0.0, 0.0)
			_numbers.erase(str(n.get("on", "")))
			continue
		var entry: Dictionary = _numbers.get(on, {"value": int(n.get("value", 0)), "from": when, "pale_from": INF})
		if n.get("faded", false) and entry["pale_from"] == INF:
			entry["pale_from"] = when if _numbers.has(on) else -INF
		_numbers[on] = entry
	_resolve(b, 0.0, 0.0, true)                      # where everyone is as the beat begins, for the camera to frame
	_shot(b)
	if not _quiet:
		_words(b)
		beat_began.emit(i, str(b.get("id", "")))


func _spot(n: String) -> Variant:
	if _spots.has(n):
		return _spots[n]
	return mark_of(scene, world, n)


## Where a mark is: a scene's own `marks` come before the town's.
static func mark_of(scene_: Dictionary, w: World, n: String) -> Variant:
	return scene_.get("marks", {}).get(n, w.mark(n))


# Where a thing is right now (an animal that has moved in this beat is where it has got to).
func _now(n: String) -> Variant:
	if _actors.has(n):
		return (_actors[n] as Node).get("at")
	return mark_of(scene, world, n)


func _resolve(b: Dictionary, t: float, dt: float, silent := false) -> void:
	var acts: Array = b.get("acts", [])
	for who: String in _actors:
		var puppet: Node = _actors[who]
		var mine: Array = acts.filter(func(a: Dictionary) -> bool: return a.get("who", "") == who)
		var fire: Array = puppet.call("resolve", _bases[who], mine, t, _last, b.get("back", false), _spot, float(b["seconds"]))
		if silent:
			continue
		puppet.call("show_now", dt, _quiet)
		if not _quiet:
			for act: Dictionary in fire:
				puppet.call("fire", act)


func _play_beat(b: Dictionary, local: float, dt: float) -> void:
	var seconds := float(b["seconds"])
	_resolve(b, local, dt)
	var dials: Dictionary = b.get("dials", {})
	for d: String in dials:
		_set_dial(d, lerpf(_dial_from.get(d, 0.0), float(dials[d]), _ease(local / float(b.get("dials_in", seconds)), "in_out")  ))
	for c: Dictionary in b.get("cues", []):
		var when := float(c.get("at", 0.0))
		if when > _last and when <= local:
			if c.has("music"):
				music.emit(str(c["music"]))
			elif not _quiet and c.has("cue"):
				cue.emit(str(c["cue"]))
	_pose = _camera_at(b, local)
	_show_camera()
	for on: String in _numbers:
		var n: Dictionary = _numbers[on]
		var where = _now(on)
		if where != null:
			if _actors.has(on):
				where += Vector3(0, (_actors[on] as Node).call("tall") + OVER_HEAD, 0)
			var now := _beat_start + local
			world.number(on, where, n["value"], _ease((now - float(n["pale_from"])) / 1.2, "in_out"), _ease((now - float(n["from"])) / 0.9, "out"))
	_last = local


func _set_dial(d: String, v: float) -> void:
	_dials[d] = v
	world.set_dial(d, v)


func _end() -> void:
	if not playing:
		return
	playing = false
	paused = false
	_set_dial("back", 0.0)
	var report := state()
	var game := world.game_camera()
	if game != null and is_instance_valid(game):
		game.current = true
	finished.emit(report)                            # the game puts its bodies where the report says...
	for who: String in _actors:                      # ...and then the look nodes go back onto them
		var puppet: Node = _actors[who]
		puppet.call("release")
		puppet.queue_free()
	_actors = {}
	_missing = {}
	if _layer != null:
		_layer.queue_free()
		_layer = null
	if _voice != null:
		_voice.queue_free()
		_voice = null
	if camera != null:
		camera.queue_free()
		camera = null


## Where everything stands: {"actors": {name: {"at", "heading", "state", "face", "carry", "shown"}},
## "dials": {name: value}, "camera": {"at", "look", "fov"}, "beats": [ids that play], "clock": seconds}.
func state() -> Dictionary:
	var out := {"actors": {}, "dials": _dials.duplicate(), "camera": _pose.duplicate(), "beats": [], "clock": clock}
	for who: String in _actors:
		out["actors"][who] = (_actors[who] as Node).call("report")
	for b: Dictionary in beats:
		(out["beats"] as Array).append(b.get("id", ""))
	return out


# ---------- the camera ----------

static func _ease(u: float, how: String) -> float:
	var x := clampf(u, 0.0, 1.0)
	match how:
		"out":
			return 1.0 - pow(1.0 - x, 3.0)
		"in":
			return x * x * x
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)     # in and out: no speed at either end


# The frame of a shot: where the camera stands and the point it looks at, for a subject whose feet are at `s`
# and which is `tall` metres high (0 for a place), and the other things that must be in the picture.
# `room` is -1, 0 or 1: the side left open for the subject. `closer` is the share a push in will take away.
func _frame(shot: Dictionary, s: Vector3, others: Array, room: float, tall := 0.0, closer := 0.0) -> Dictionary:
	var stand := _stand(shot)
	var yaw := deg_to_rad(float(stand[0]))
	var tilt := deg_to_rad(float(stand[1]))
	var size = shot.get("size", "mid")               # a name from SIZES, or its own number of metres
	var dist: float = SIZES.get(size, 8.0) if size is String else float(size)
	var near := dist < 12.0
	if tall > 0.0:                                   # a big animal, or one with a number over it, is never cut by the bars
		dist = maxf(dist, tall * 2.6 / (1.0 - closer))
	var centre := s
	if not others.is_empty():
		var box := AABB(s, Vector3.ZERO)
		for p: Vector3 in others:
			box = box.expand(p)
		centre = box.get_center()
		dist = maxf(dist, maxf(Vector2(box.size.x, box.size.z).length() * 0.5 / 0.4, box.size.y * 0.5 / 0.17))
		room *= 0.35
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var up := 1.5                                    # a wide shot aims as the game's camera does
	if near:
		up = tall * 0.5 if tall > 0.0 else (0.38 if dist < 5.0 else 0.6)
	up = float(shot.get("lift", up))                  # the point aimed at, above the feet: more sets the subject lower
	var look := centre + Vector3(0, up, 0) + right * room * dist * 0.2
	var at := look
	for more in 8:                                   # a camera that would stand inside a wall climbs until it is clear
		at = look + Vector3(0, sin(tilt), cos(tilt)).rotated(Vector3.UP, yaw) * dist
		if not _inside(at):
			break
		tilt = minf(tilt + deg_to_rad(7.0), deg_to_rad(75.0))
	return {"at": at, "look": look, "fov": FOV}


# A stand is a name from STANDS, or its own pair [turn, tilt] in degrees: turn 0 looks north from the sea side
# as the game does, a turn to the right puts the camera to the east; tilt 0 is level and 90 looks straight down.
static func _stand(shot: Dictionary) -> Array:
	var stand = shot.get("stand", "game")
	if stand is Array and (stand as Array).size() == 2:
		return stand
	return STANDS.get(stand, STANDS["game"])


# How tall the thing named `n` is, with the number over its head if it has one. A place is 0.
func _tall(n: String) -> float:
	if not _actors.has(n):
		return 0.0
	var high: float = (_actors[n] as Node).call("tall")
	return high + (2.0 if _numbers.has(n) else 0.0)


func _inside(p: Vector3) -> bool:
	for box: AABB in world.solids():
		if box.grow(0.45).has_point(p):
			return true
	return false


# Does a wall fill the picture from here? On a long travel the town has to be seen going by.
func _faces_wall(pose: Dictionary) -> bool:
	var at: Vector3 = pose["at"]
	var ahead := at + at.direction_to(pose["look"]) * 10.0
	return world.solids().any(func(box: AABB) -> bool: return box.intersects_segment(at, ahead) != null)


# The camera on its way from pose `a` to pose `b`. On the way it arcs up by `lift` and draws back by `back`,
# so a long travel shows the town going by instead of streaking past.
static func _mix(a: Dictionary, b: Dictionary, k: float, lift := 0.0, back := 0.0) -> Dictionary:
	var at: Vector3 = (a["at"] as Vector3).lerp(b["at"], k)
	var look: Vector3 = (a["look"] as Vector3).lerp(b["look"], k)
	var arc := sin(k * PI)
	at += Vector3.UP * lift * arc
	if back > 0.0:
		at += (at - look).normalized() * back * arc
	return {"at": at, "look": look, "fov": lerpf(a["fov"], b["fov"], k)}


# How far the camera draws back in the middle of a travel between two points.
static func _long(a: Vector3, b: Vector3) -> float:
	return clampf((a.distance_to(b) - 12.0) * 0.5, 0.0, 34.0)


# How high the camera must arc on its way from `a` to `b` so that it never passes through a wall.
func _clear(a: Dictionary, b: Dictionary, back: float) -> float:
	for lift: float in [0.0, 2.0, 4.0, 7.0, 11.0, 16.0, 22.0, 30.0]:
		var free := true
		for i in range(1, 24):
			var pose := _mix(a, b, i / 24.0, lift, back)
			if _inside(pose["at"]) or (back > 0.0 and _faces_wall(pose)):
				free = false
				break
		if free:
			return lift
	return 30.0


# Sets up the camera's two ends for a beat, and the way in from the last shot.
func _shot(b: Dictionary) -> void:
	var shot: Dictionary = b.get("shot", {})
	_from = _pose.duplicate()
	_blend = 0.0
	_lift = 0.0
	_arc_lift = 0.0
	_arc_back = 0.0
	_chord = []
	_room = 0.0
	_stops = []
	_legs = []
	var seconds := float(b["seconds"])
	if shot.get("stand", "") is String and shot.get("stand", "") == "stay":
		_a = _from
		_b = _from
		return
	if shot.get("stand", "") is String and shot.get("stand", "") == "day":
		var day := world.day_pose()
		_b = day if not day.is_empty() else _from
		_a = _b if shot.get("enter", "") == "cut" else _from      # "cut": the game's own frame at once, with no move
		_arc_back = _long(_a["look"], _b["look"])
		_arc_lift = _clear(_a, _b, _arc_back)
		return
	if shot.get("move", "") == "travel":             # from one framing to another, each with its own subject and stand
		_a = _aim(shot["a"])
		_b = _aim(shot["b"])
		if shot.get("enter", "blend") == "cut" and _at > 0:
			return
		_blend = 0.9
		_lift = _clear(_from, _a, 0.0)
		return
	if shot.get("move", "") == "tour":
		for stop: Dictionary in shot["stops"]:
			var name := str(stop.get("on", ""))
			var room: float = {"left": -1.0, "right": 1.0}.get(stop.get("room", ""), 0.0)
			_stops.append(_frame(stop, _now(name), [], room, _tall(name)))
		for i in _stops.size() - 1:
			var back := _long(_stops[i]["look"], _stops[i + 1]["look"])
			_legs.append([_clear(_stops[i], _stops[i + 1], back), back])
		_a = _stops[0]
		_b = _stops[-1]
		if shot.get("enter", "blend") == "cut" and _at > 0:
			return
		_blend = 0.9
		_lift = _clear(_from, _a, 0.0)
		return
	var on: String = shot.get("on", "")
	var s = _now(on)
	if s == null:
		_problem("beat \"%s\": the camera's subject \"%s\" is not in town, so the camera stays where it is" % [b.get("id", "?"), on])
		_a = _from
		_b = _from
		return
	var others: Array = _others(shot.get("with", []))
	_room = 0.0
	match shot.get("room", ""):
		"left":
			_room = -1.0
		"right":
			_room = 1.0
		"none":
			_room = 0.0
		_:                                           # the room goes to the side the subject faces
			if _actors.has(on):
				var facing: Vector3 = (_actors[on] as Node).get("facing")
				var yaw := deg_to_rad(float(_stand(shot)[0]))
				var across := facing.dot(Vector3(cos(yaw), 0.0, -sin(yaw)))
				_room = 1.0 if across >= -0.2 else -1.0
	var move: String = shot.get("move", "hold")
	_a = _frame(shot, s, others, _room, _tall(on), float(shot.get("amount", 0.16)) if move == "push_in" else 0.0)
	_b = _a
	match move:
		"push_in":
			_b = _a.duplicate()
			_b["at"] = (_a["look"] as Vector3).lerp(_a["at"], 1.0 - float(shot.get("amount", 0.16)))
		"pull_back":
			_b = _a.duplicate()
			_b["at"] = (_a["look"] as Vector3).lerp(_a["at"], 1.0 + float(shot.get("amount", 0.22)))
		"pan":
			var to = _now(shot.get("to", ""))
			if to != null:
				var end := shot.duplicate()              # the pan's end may have its own size; it is framed with no room
				end["size"] = shot.get("to_size", shot.get("size", "mid"))
				_b = _frame(end, to, _others(shot.get("to_with", [])), 0.0, _tall(shot.get("to", "")))
				_arc_back = _long(_a["look"], _b["look"])
				_arc_lift = _clear(_a, _b, _arc_back)
			else:
				_problem("beat \"%s\": the pan's end \"%s\" is not in town" % [b.get("id", "?"), shot.get("to", "")])
		"follow":                                        # the camera rides a straight rail from where the subject starts to where it ends
			_chord = [s, _spot_at_end(b, on)]
			_arc_back = 0.0                              # no drawing back: the subject must stay readable
	if shot.get("enter", "blend") == "cut" and _at > 0:
		return
	var far := (_from["at"] as Vector3).distance_to(_a["at"])
	_blend = clampf(0.6 + far / 14.0, 0.9, seconds * 0.7)
	_lift = _clear(_from, _a, 0.0)


func _others(names: Array) -> Array:
	var out: Array = []
	for n: String in names:
		var p = _now(n)
		if p != null:
			out.append(p)
	return out


# The pose of one framing. "head": metres ahead of the animal's feet to its head, for a picture the head fills.
func _aim(shot: Dictionary) -> Dictionary:
	var who := str(shot.get("on", ""))
	var s: Vector3 = _now(who)
	var room: float = {"left": -1.0, "right": 1.0}.get(shot.get("room", ""), 0.0)
	if shot.has("head"):
		s += (_actors[who] as Node).get("facing") * float(shot["head"])
		return _frame(shot, s, [], 0.0)
	return _frame(shot, s, [], room, _tall(who))


# Where an animal will stand when the beat is over.
func _spot_at_end(b: Dictionary, who: String) -> Vector3:
	if not _actors.has(who):
		return _now(who)
	var puppet: Node = _actors[who]
	var mine: Array = (b.get("acts", []) as Array).filter(func(a: Dictionary) -> bool: return a.get("who", "") == who)
	var seconds := float(b["seconds"])
	puppet.call("resolve", _bases[who], mine, seconds, INF, b.get("back", false), _spot, seconds)
	var end: Vector3 = puppet.get("at")
	puppet.call("resolve", _bases[who], mine, 0.0, INF, b.get("back", false), _spot, seconds)
	return end


func _camera_at(b: Dictionary, local: float) -> Dictionary:
	var shot: Dictionary = b.get("shot", {})
	var seconds := float(b["seconds"])
	if shot.get("stand", "") is String and shot.get("stand", "") == "day":      # travel to the day's first frame, then rest on it
		return _mix(_a, _b, _ease(local / clampf(seconds - 1.3, 1.0, 3.2), "in_out"), _arc_lift, _arc_back)
	var pose := _a
	match shot.get("move", "hold"):
		"hold":
			pass
		"tour":
			var n := _stops.size()
			var go := (seconds - TOUR_REST * n) / (n - 1)
			var i := mini(int(local / (TOUR_REST + go)), n - 2)
			var u := _ease((local - i * (TOUR_REST + go) - TOUR_REST) / go, "in_out")
			pose = _mix(_stops[i], _stops[i + 1], u, _legs[i][0], _legs[i][1])
		"pan":                                       # the look is read first, then the camera goes, then it rests on what was looked at
			pose = _mix(_a, _b, _ease((local - PAN_LEAD) / maxf(seconds - PAN_LEAD - PAN_REST, 0.5), shot.get("ease", "in_out")), _arc_lift, _arc_back)
		"follow":
			var s = _now(shot.get("on", ""))
			if s != null and _chord.size() == 2:
				var rail: Vector3 = _chord[1] - _chord[0]
				var u := clampf(((s as Vector3) - _chord[0]).dot(rail) / rail.length_squared(), 0.0, 1.0) if rail.length() > 0.5 else 0.0
				pose = _frame(shot, (_chord[0] as Vector3).lerp(_chord[1], u), [], _room, _tall(shot.get("on", "")))
				pose["at"] += ((pose["at"] as Vector3) - (pose["look"] as Vector3)).normalized() * _arc_back * sin(u * PI)
		_:                                           # "wait": seconds it rests on the first framing before it goes
			var wait: float = shot.get("wait", 0.0)
			pose = _mix(_a, _b, _ease((local - wait) / (seconds - wait), shot.get("ease", "in_out")))
	if _blend > 0.0 and local < _blend:
		pose = _mix(_from, pose, _ease(local / _blend, "in_out"), _lift)
	return pose


func _show_camera() -> void:
	if camera == null:
		return
	camera.fov = _pose["fov"]
	var at: Vector3 = _pose["at"]
	var look: Vector3 = _pose["look"]
	if at.distance_to(look) > 0.01:
		camera.look_at_from_position(at, look, Vector3.UP)   # the horizon is always level


# ---------- the framing rule ----------

## Where the count of days stands.
func count_rect() -> Rect2:
	var view := camera.get_viewport().get_visible_rect().size
	var high := COUNT_SIZE * 1.4
	return Rect2(110.0, view.y * (1.0 - BAR) - high - 24.0, COUNT_SIZE * 11.0, high)


## The box round an animal on the screen, in pixels.
func screen_rect(who: String) -> Rect2:
	var out := Rect2()
	var first := true
	var animal: Node3D = (_actors[who] as Node).get("animal")
	for m: MeshInstance3D in animal.find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree() or m.mesh == null:
			continue
		var box := m.global_transform * m.mesh.get_aabb()
		for i in 8:
			var p := camera.unproject_position(box.get_endpoint(i))
			out = Rect2(p, Vector2.ZERO) if first else out.expand(p)
			first = false
	return out


## What the beat on screen now does wrong by the framing rule: the animal that acts (the beat's "who") is
## big enough for the size of its shot, sits near a third line, nothing that matters is at an edge, and
## the count of days covers no animal. A shot with "wide": true is one the script asks to be wide.
func frame_faults() -> PackedStringArray:
	var out := PackedStringArray()
	if _at < 0 or camera == null:
		return out
	var b: Dictionary = beats[_at]
	var who := str(b.get("who", ""))
	var shot: Dictionary = b.get("shot", {})
	if not _actors.has(who):
		out.append("no acting animal \"%s\"" % who)
		return out
	var view := camera.get_viewport().get_visible_rect().size
	var picture := Rect2(0, view.y * BAR, view.x, view.y * (1.0 - 2.0 * BAR))
	var rect := screen_rect(who)
	if camera.is_position_behind((_actors[who] as Node).get("at")) or not picture.intersects(rect):
		out.append("%s is not in the picture" % who)
		return out
	if b.get("tux", "") == "over_old" and _actors.has("tux") and _actors.has("old"):
		if screen_rect("tux").size.y <= screen_rect("old").size.y:
			out.append("tux is not larger than the old cat (%.0f against %.0f)" % [screen_rect("tux").size.y, screen_rect("old").size.y])
	if shot.get("fills", false):                     # a head that fills the picture runs past its edges on purpose
		return out
	if b.get("text", {}).has("count") and count_rect().intersects(rect):
		out.append("the count of days covers %s" % who)
	if _caption.visible and _title.text == "" and _caption.get_rect().intersects(rect):
		out.append("the caption covers %s" % who)
	if b.get("tux", "") == "in":
		var tux := screen_rect("tux")
		if not picture.encloses(tux) or tux.size.y < picture.size.y * 0.1:
			out.append("tux is not inside the picture at a tenth of its height %s" % str(Rect2i(tux)))
	if shot.get("wide", false):
		return out
	var size = shot.get("size", "mid")
	var metres: float = SIZES.get(size, 8.0) if size is String else float(size)
	var least := 1.0 / 3.0 if metres <= 4.0 else 1.0 / 6.0
	var share := rect.size.y / picture.size.y
	if share < least - 0.005:                  # the message rounds to two places
		out.append("%s is %.2f of the picture's height, needs %.2f" % [who, share, least])
	var x := rect.get_center().x / view.x
	if minf(absf(x - 1.0 / 3.0), absf(x - 2.0 / 3.0)) > 0.13:
		out.append("%s is at %.2f across, not near a third line" % [who, x])
	if not picture.grow_individual(-view.x * 0.05, -picture.size.y * 0.05, -view.x * 0.05, -picture.size.y * 0.05).encloses(rect):
		out.append("%s is within 5 percent of an edge %s" % [who, str(Rect2i(rect))])
	return out


# ---------- the bars, the words and the ring ----------

func _overlay() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 60
	add_child(_layer)
	_bar_top = ColorRect.new()
	_bar_low = ColorRect.new()
	for bar: ColorRect in [_bar_top, _bar_low]:
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(bar)
	_tail = Polygon2D.new()
	_tail.color = Look.INK
	_layer.add_child(_tail)
	_line = Style.label("", 40)
	_line.add_theme_stylebox_override("normal", Style.plate(Look.INK))
	_count = Style.label("", COUNT_SIZE)
	_caption = Style.label("", CAPTION_SIZE)
	_caption.add_theme_stylebox_override("normal", Style.plate(Look.INK))
	_title = Style.label("", TITLE_SIZE, Look.MARIGOLD)
	_narrator = Style.label("", Style.BODY)
	_note = Style.label("", Style.SMALL)
	for l: Label in [_line, _count, _caption, _title, _narrator, _note]:
		l.visible = false
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(l)
	_ring = Control.new()
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.draw.connect(_draw_ring)
	_layer.add_child(_ring)
	_voice = AudioStreamPlayer.new()
	add_child(_voice)


func _words(b: Dictionary) -> void:
	var text: Dictionary = b.get("text", {})
	_line.text = str(text.get("say", ""))
	_count.text = str(text.get("count", ""))
	_caption.text = str(text.get("caption", ""))
	_title.text = str(text.get("title", ""))
	var said: Dictionary = b.get("narrator", {})
	_narrator.text = str(said.get("say", "")) if narrator_on else ""
	if narrator_on and said.has("voice") and ResourceLoader.exists(str(said["voice"])):
		_voice.stream = load(str(said["voice"]))
		_voice.play()


func _paint() -> void:
	if _layer == null:
		return
	var view := get_viewport().get_visible_rect().size
	if _skip == 0:
		_bars = minf(_ease(clock / BAR_SECONDS, "out"), 1.0 - _ease((clock - (total - BAR_SECONDS)) / BAR_SECONDS, "in_out"))
	var h := view.y * BAR * _bars
	_bar_top.position = Vector2.ZERO
	_bar_top.size = Vector2(view.x, h)
	_bar_low.position = Vector2(0, view.y - h)
	_bar_low.size = Vector2(view.x, h)
	var bar := view.y * BAR
	var b: Dictionary = beats[_at] if _at >= 0 else {}
	var seconds := float(b.get("seconds", 1.0))
	var local := clock - _beat_start
	var fade := smoothstep(0.0, 0.35, local) * (1.0 - smoothstep(seconds - 0.5, seconds - 0.1, local)) if _skip == 0 else 0.0
	var rise := (1.0 - smoothstep(0.0, 0.35, local)) * 14.0
	var text: Dictionary = b.get("text", {})
	var said := fade * (1.0 - smoothstep(float(text.get("until", 0.0)) - 0.4, float(text.get("until", 0.0)), local)) if text.has("until") else fade
	said *= smoothstep(0.0, 0.35, local - float(text.get("say_from", 0.0)))
	_line.visible = _line.text != "" and said > 0.01
	if _line.visible:
		_line.modulate.a = said
		_line.reset_size()
		var spot := Vector2(view.x * 0.5, view.y * 0.7)
		var who = _now(text.get("who", ""))
		if who != null and camera != null and not camera.is_position_behind(who):
			var high: float = (_actors[text["who"]] as Node).call("tall") if _actors.has(text.get("who", "")) else 0.8
			spot = camera.unproject_position(who + Vector3(0, high + 0.15, 0)) - Vector2(0, _line.size.y + 70.0)
		_line.position = Vector2(clampf(spot.x - _line.size.x * 0.5, 60.0, view.x - _line.size.x - 60.0),
			clampf(spot.y, bar + 24.0, view.y - bar - _line.size.y - 24.0) + rise)
	_tail.visible = false
	if _line.visible and _now(text.get("who", "")) != null:
		var mouth := camera.unproject_position(_now(text["who"]) + Vector3(0, 0.6, 0))
		var from := Vector2(clampf(mouth.x, _line.position.x + 30.0, _line.position.x + _line.size.x - 30.0), _line.position.y + _line.size.y - 4.0)
		_tail.visible = mouth.y > from.y
		_tail.modulate.a = said
		_tail.polygon = PackedVector2Array([from - Vector2(16, 0), from + Vector2(16, 0), mouth])
	_count.visible = _count.text != "" and fade > 0.01
	if _count.visible:
		_count.modulate.a = fade
		_count.reset_size()
		_count.position = count_rect().position          # always the same place, and it does not move
	var told := fade * smoothstep(0.0, 0.35, local - float(text.get("from", 0.0)))
	_title.visible = _title.text != "" and told > 0.01
	if _title.visible:
		_title.modulate.a = told
		_title.reset_size()
		_title.position = Vector2((view.x - _title.size.x) * 0.5, bar + 12.0)      # under the bar, where the caption stands in every other beat: the cats are in the middle
	_caption.visible = _caption.text != "" and told > 0.01
	if _caption.visible:
		_caption.modulate.a = told
		_caption.reset_size()
		_caption.position = Vector2((view.x - _caption.size.x) * 0.5, _title.position.y + _title.size.y - 8.0 if _title.text != "" else bar + 28.0)
	_narrator.visible = _narrator.text != "" and fade > 0.01
	if _narrator.visible:
		_narrator.modulate.a = fade
		_narrator.reset_size()
		_narrator.position = Vector2((view.x - _narrator.size.x) * 0.5, view.y - bar * 0.5 - _narrator.size.y * 0.5)
	_note.text = ""                                  # named every frame: the player may change from the keys to a pad
	if paused:
		_note.text = Style.button("pause") + ": go on"
	elif _held > 0.0 or _skip == 1 or (_skip == 0 and clock < SKIP_HINT):
		_note.text = "hold " + Style.button("pause") + " to skip"
	_note.visible = _note.text != ""
	_note.reset_size()
	_note.position = Vector2(view.x - 130.0 - _note.size.x, view.y - bar * 0.5 - _note.size.y * 0.5)
	_ring.position = Vector2(view.x - 78.0, view.y - bar * 0.5)
	_ring.queue_redraw()


func _draw_ring() -> void:
	var share := 1.0 if _skip == 1 else clampf(_held / HOLD_TO_SKIP, 0.0, 1.0)
	if share <= 0.0 or _skip == 2:
		return
	_ring.draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 48, Color(Look.PAPER, 0.3), 6.0, true)
	_ring.draw_arc(Vector2.ZERO, 22.0, -PI * 0.5, -PI * 0.5 + TAU * share, 48, Look.MARIGOLD, 6.0, true)
