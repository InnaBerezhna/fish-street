extends Node
## One animal as a puppet in a cut-scene. The director owns one of these for each animal in the cast.
## It moves the look kit's animal (the look node), never the body the game moves, and it gives the look
## node back where it found it. The animal's own life goes on: blinks, ears, tail and springs keep running.
##
## What the player gets from it: the cats they played with act out the days nobody plays.
##
## Everything here is worked out from the beat's own clock, never added up frame by frame, so a beat that is
## played, a beat that is skipped and a beat that is stepped by a test all end in the same place.

## Poses that last until another one: the script's word -> the look kit's state.
## "lie" is the kit's sleeping pose with the eyes open.
const POSES := {"sit": "sit", "stand": "", "sleep": "asleep", "lie": "asleep", "eat": "eat", "crouch": "sneak", "alert": "alert", "give_up": "giveup", "still": "still"}
## One-shot acts the look kit plays itself: the script's word -> [the kit's action, seconds].
const SHOTS := {"tap": ["bat", 0.3], "claw": ["claw", 0.32], "pounce": ["pounce", 0.45], "meow": ["yowl", 0.7], "flinch": ["hurt", 0.45], "shake": ["hurt", 0.3], "groom": ["bat", 0.7]}
## Acts that move the animal, with the seconds each takes when the script gives none (0: to the end of the beat).
const MOVES := {"walk": 0.0, "run": 0.0, "hop": 0.55, "step": 0.7, "circle": 0.0, "sniff": 1.1, "nose": 0.9, "wiggle": 0.9, "push": 0.0, "press_head": 0.0, "step_short": 1.2}
## Acts that change something at once.
const SETS: Array[String] = ["turn", "face", "carry", "place", "hide", "show", "wake", "open_eyes"]
const FACES: Array[String] = ["", "calm", "alert", "squint", "focus", "angry", "hurt", "fright", "sleep"]

var who := ""
var animal: Node3D                 # the look kit's animal
var feel: Node                     # its look layer
var at := Vector3.ZERO             # where its feet are
var facing := Vector3.RIGHT        # the way its nose points, flat
var state := ""                    # the look kit's lasting state
var face := ""
var carry := false
var shown := true
var airborne := false
var backwards := false             # it is moving tail first
var _lean := Vector3.ZERO          # a small offset on top of `at` (a sniff, a wiggle) that always ends at zero
var _travel := 0.0                 # the step cycle, counted by this puppet so that it can run backwards
var _was := Vector3.ZERO
var _old := {}                     # what the animal was before it was taken


## Takes the animal over. It keeps standing exactly where it is.
func take(name_: String, a: Node3D) -> void:
	who = name_
	animal = a
	feel = a.get("feel")
	process_priority = -2          # before the animal draws itself
	_old = {"top": a.top_level, "local": a.transform, "body": feel.get("body") if feel != null else null,
		"face": feel.get("face_override") if feel != null else "", "sits": feel.get("sits") if feel != null else false}
	var here := a.global_transform
	a.top_level = true
	a.global_transform = Transform3D(Basis.from_scale(here.basis.get_scale()), here.origin)
	at = here.origin
	_was = at
	shown = a.visible
	if feel != null:
		feel.set("body", a)
		feel.set("sits", false)    # it sits when the script says so, not after six idle seconds
		state = feel.get("state")
		carry = feel.get("carry")
		var h: float = feel.get("heading")
		facing = Vector3(cos(h), 0.0, -sin(h))


## Gives the animal back. Put the game's body at report()["at"] first: the look node then lands on it.
func release() -> void:
	if animal == null or not is_instance_valid(animal):
		return
	animal.top_level = _old["top"]
	animal.transform = _old["local"]
	if feel != null:
		feel.set("body", _old["body"])
		feel.set("sits", _old["sits"])
		feel.set("face_override", _old["face"])
		feel.call("clear_facing")
		feel.call("feed", Vector3.ZERO, true)
		feel.call("snap_heading", atan2(-facing.z, facing.x))
		feel.call("settle")


## Where this animal stands now, for the game to put its body there.
func report() -> Dictionary:
	return {"at": at, "heading": atan2(-facing.z, facing.x), "state": state, "face": face, "carry": carry, "shown": shown}


## What resolve() starts a beat from: everything about the puppet that lasts.
func base() -> Dictionary:
	return {"at": at, "facing": facing, "state": state, "face": face, "carry": carry, "shown": shown}


## Puts it somewhere at once, with no walk. Only for an animal the camera cannot see.
func put(where: Vector3, toward := Vector3.ZERO) -> void:
	at = where
	if toward != Vector3.ZERO:
		facing = _flat(toward - where, facing)
	_lean = Vector3.ZERO
	backwards = false
	airborne = false
	show_now(0.0, true)


## How high the animal stands, in metres: for the camera, and for a number or a line over its head.
func tall() -> float:
	if animal == null or not is_instance_valid(animal):
		return 0.8
	var spec = animal.get("spec")
	var size = animal.get("size")
	var high := 0.8
	if spec is Dictionary and size != null and spec.has("neck") and spec.has("head"):
		high = ((spec["neck"] as Vector2).y + (spec["head"] as Vector3).y * 0.5 + 0.15) * float(size)
	return high * animal.scale.y


## Works out where the animal is `t` seconds into a beat. `base` is report-like: where it stood when the beat
## began (see base()). `acts` are this animal's acts in the beat, in order. `spots` answers a mark's or an
## animal's name with a Vector3 or null. `back` plays walks tail first. `seconds` is the length of the beat.
## Returns the one-shot acts that start after `from` and by `t`.
func resolve(base: Dictionary, acts: Array, t: float, from: float, back: bool, spots: Callable, seconds: float) -> Array:
	at = base["at"]
	facing = base["facing"]
	state = base["state"]
	face = base["face"]
	carry = base["carry"]
	shown = base["shown"]
	_lean = Vector3.ZERO
	airborne = false
	backwards = false
	var fire: Array = []
	for act: Dictionary in acts:
		var start: float = act.get("at", 0.0)
		if t < start:
			continue
		var what: String = act["do"]
		var target = spots.call(act["to"]) if act.has("to") else (spots.call(act["around"]) if act.has("around") else null)
		if what == "still":                             # dead: eyes shut flat. The kit's own state when it has one
			var kit := "still" in (animal.get_script().get_script_constant_map().get("STATES", []) as Array)
			state = "still" if kit else "asleep"
			face = "" if kit else "squint"                # "blink" and "sleep" draw smiling arcs
		elif POSES.has(what):
			state = POSES[what]
			face = "calm" if what == "lie" else ("" if face == "calm" else face)
		elif SHOTS.has(what):
			if start > from:
				fire.append(act)
		elif what == "turn":
			if target != null:
				facing = _flat(target - at, facing)
		elif what == "open_eyes":
			if state == "still":
				state = "asleep"                             # lying, and no longer dead
			face = "calm"
		elif what == "face":
			face = act.get("as", "")
		elif what == "carry":
			carry = act.get("on", true)
		elif what == "place":
			if target != null:
				at = target + Vector3(0, float(act.get("up", 0.0)), 0)
				if act.has("toward") and spots.call(act["toward"]) != null:
					facing = _flat(spots.call(act["toward"]) - at, facing)
		elif what == "hide":
			shown = false
		elif what == "show":
			shown = true
		elif what == "wake":
			state = ""
			if start > from:
				fire.append(act)
		elif MOVES.has(what):
			var long: float = act.get("for", MOVES[what])
			if long <= 0.0:
				long = maxf(seconds - start, 0.1)
			_move(act, what, target, clampf((t - start) / long, 0.0, 1.0), long, back, spots)
	return fire


func _move(act: Dictionary, what: String, target, u: float, long: float, back: bool, spots: Callable) -> void:
	var side := Vector3(-facing.z, 0.0, facing.x)
	match what:
		"walk", "run":
			if target == null:
				return
			var points: Array[Vector3] = [at]
			for v: String in act.get("via", []):
				if spots.call(v) != null:
					points.append(spots.call(v))
			var last: Vector3 = target
			var gap: float = act.get("gap", 0.0)
			if gap > 0.0 and last.distance_to(points[-1]) > gap:
				last = last.move_toward(points[-1], gap)
			points.append(last)
			var total := 0.0
			for i in points.size() - 1:
				total += points[i].distance_to(points[i + 1])
			var want := total * _soft(u, clampf(0.4 / long, 0.04, 0.5))
			for i in points.size() - 1:
				var seg := points[i].distance_to(points[i + 1])
				if want <= seg or i == points.size() - 2:
					at = points[i].lerp(points[i + 1], clampf(want / maxf(seg, 0.001), 0.0, 1.0))
					facing = _flat((points[i + 1] - points[i]) * (-1.0 if back else 1.0), facing)
					break
				want -= seg
			backwards = back and u < 1.0
		"hop":
			if target == null:
				return
			var a := at
			var b: Vector3 = target
			var peak := maxf(a.y, b.y) + float(act.get("height", 0.6))
			var up_a := sqrt(maxf(peak - a.y, 0.01))
			var up_b := sqrt(maxf(peak - b.y, 0.01))
			var mid := up_a / (up_a + up_b)                # the share of the time spent rising
			at = a.lerp(b, u)
			at.y = peak - (peak - a.y) * pow(1.0 - u / mid, 2.0) if u < mid else peak - (peak - b.y) * pow((u - mid) / (1.0 - mid), 2.0)
			if Vector3(b.x - a.x, 0, b.z - a.z).length() > 0.05:
				facing = _flat((b - a) * (-1.0 if back else 1.0), facing)
			airborne = u > 0.0 and u < 1.0
			backwards = back and airborne
		"step":
			var by: float = act.get("by", 0.4)
			at += facing * by * _soft(u, 0.35)
			backwards = by < 0.0 and u < 1.0
		"circle":
			if target == null:
				return
			var centre: Vector3 = target
			var out := at - centre
			out.y = 0.0
			var r0 := maxf(out.length(), 0.05)
			var turns: float = act.get("turns", 1.0)
			var r := lerpf(r0, float(act.get("radius", r0)), smoothstep(0.0, 0.22, u))
			var angle := atan2(out.z, out.x) + TAU * turns * _soft(u, clampf(0.5 / long, 0.04, 0.4)) * (-1.0 if back else 1.0)
			at = Vector3(centre.x + cos(angle) * r, at.y, centre.z + sin(angle) * r)
			facing = Vector3(-sin(angle), 0.0, cos(angle)) * signf(turns)
			backwards = back and u < 1.0
		"sniff", "nose":
			if target != null:
				facing = _flat(target - at, facing)
			var reach := 0.13 if what == "sniff" else 0.17
			var beat := pow(sin(u * TAU), 2.0) if what == "sniff" else sin(u * PI)      # twice in and out, or once and held
			_lean = facing * reach * beat
		"press_head":                                 # leans its head against the other and stays
			if target != null:
				facing = _flat(target - at, facing)
			_lean = facing * 0.14 * smoothstep(0.0, 0.4, u)
			state = "sneak"
		"push":                                       # held against a thing, then eased off
			_lean = facing * 0.16 * sin(minf(u * 2.0, 1.0) * PI * 0.5) * (1.0 - smoothstep(0.8, 1.0, u))
			if u < 1.0:
				state = "sneak"
		"step_short":                                 # two uneven steps: the lame leg takes the short one
			var by_short: float = act.get("by", 0.45)
			at += facing * by_short * (0.7 * _soft(clampf(u / 0.55, 0.0, 1.0), 0.35) + 0.3 * _soft(clampf((u - 0.7) / 0.3, 0.0, 1.0), 0.35))
		"wiggle":
			_lean = side * 0.035 * sin(u * long * TAU * 5.0) * sin(u * PI)
			if u < 1.0:
				state = "sneak"


# A move that starts and stops softly: it speeds up over the share `ramp` of its time, cruises, and slows down.
static func _soft(u: float, ramp: float) -> float:
	if u <= 0.0:
		return 0.0
	if u >= 1.0:
		return 1.0
	var r := clampf(ramp, 0.001, 0.5)
	var full := 1.0 - r
	if u < r:
		return u * u / (2.0 * r) / full
	if u > 1.0 - r:
		return 1.0 - (1.0 - u) * (1.0 - u) / (2.0 * r) / full
	return (u - r * 0.5) / full


static func _flat(v: Vector3, fallback: Vector3) -> Vector3:
	var f := Vector3(v.x, 0.0, v.z)
	return f.normalized() if f.length() > 0.001 else fallback


## Shows the animal where resolve() left it. `dt` is the time since the last call; with `snap` it is put there
## with no motion at all (a skip, a cut, a placing).
func show_now(dt: float, snap := false) -> void:
	if animal == null or not is_instance_valid(animal):
		return
	var here := at + _lean
	animal.global_position = here
	animal.visible = shown
	if feel == null:
		return
	var moved := here - _was
	var v := Vector3.ZERO if snap or dt <= 0.0 or dt > 0.25 else moved / dt
	if v.length() > 80.0:              # it was placed, not walked: not even a town running backwards moves this fast
		snap = true
		v = Vector3.ZERO
	if not snap:
		var flat_speed := minf(Vector2(v.x, v.z).length(), 9.0)
		var stride: float = lerpf(feel.get("stride"), feel.get("run_stride"), smoothstep(feel.get("run_speed"), float(feel.get("run_speed")) * 2.0, flat_speed))
		# the legs never cycle faster than the eye can read, however fast time runs
		_travel += minf(Vector2(moved.x, moved.z).length() / maxf(stride, 0.01), 5.0 * dt) * (-1.0 if backwards else 1.0)
	_was = here
	feel.set("state", state)
	feel.set("face_override", face)
	feel.set("carry", carry)
	feel.call("face_toward", facing)
	feel.call("feed", v.limit_length(9.0), not airborne)
	if snap:
		feel.call("snap_heading", atan2(-facing.z, facing.x))
		feel.call("settle")


## Plays a one-shot act on the look kit's animal.
func fire(act: Dictionary) -> void:
	if feel == null:
		return
	var what: String = act["do"]
	if what == "wake":
		feel.call("bump", 0.16)        # a stretch
	elif SHOTS.has(what):
		feel.call("act", SHOTS[what][0], SHOTS[what][1])


func _process(_delta: float) -> void:
	if feel != null and is_instance_valid(feel):
		feel.set("phase", fposmod(_travel, 1.0))       # the step cycle follows the puppet, forwards or backwards
