extends SceneTree
## What the kitten learns, against the notes and the sample months.
##   godot --headless --fixed-fps 60 --path . --script res://game/lessons/selftest.gd

const Lessons := preload("res://game/lessons/lessons.gd")
const Bonds := preload("res://game/bonds/bonds.gd")
const Months := preload("res://cutscene/months.gd")

var failed := 0
var log_: Array = []
var made: Array = []


class Feel:
	func act(_what: String) -> void: pass


class Look:
	var feel := Feel.new()
	var wiggled := 0.0
	func crouch(seconds: float) -> void: wiggled = seconds


class Body extends Node3D:
	var down := "back"
	var look := Look.new()


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var l := _new()
	for i in 20:
		l.saw("flat", "terrier", Vector3(3, 0, 0))
	l.night([])
	_eq([l.kinds, l.seen], [[], {"terrier": 20}], "watching twenty times finishes nothing")
	l.saw("back", "hound", Vector3(7.1, 0, 0))
	l.saw("back", "whippet", Vector3(7, 0, 0))
	_eq(l.seen, {"terrier": 20, "whippet": 1}, "a thing done more than 7 tiles away is not seen")

	l = _new()
	var dog := _body(Vector3(3, 0, 0))
	_eq([l.left(dog, "terrier", 3), l.left(_body(Vector3(8, 0, 0)), "terrier", 2), l.left(_body(Vector3(3, 4, 0)), "terrier", 2)],
		[false, false, false], "3 left, too far or too high: not the kitten's")
	dog.down = ""
	_eq(l.left(dog, "terrier", 2), false, "nor a dog that stands")
	dog.down = "back"
	_eq([l.left(dog, "terrier", 2), l.left(dog, "terrier", 2)], [true, true], "on its back with 2 left it is, once")
	await _wait(2.8)
	_eq([log_, l.today, l._kitten.look.wiggled], [["went"], [], 3.0], "early in the month it wiggles for 3 seconds first")
	await _wait(0.4)
	_eq([log_, l.today, l.kinds], [["went", "learned terrier 1/1", "done"], ["terrier"], []], "one dog finished is enough, and not yet written")
	log_.clear()
	l.night([])
	_eq([log_, l.kinds, l.caps], [["finished terrier"], ["terrier"], 0], "the dusk writes it; a night elsewhere gives no cap")
	log_.clear()
	l.left(_body(Vector3.ZERO), "terrier", 1)
	await _wait(3.2)
	l.night([])
	_eq([log_, l.kinds], [["went", "done"], ["terrier"]], "a kind it knows is finished again and written once")

	l = _new()
	l.left(_body(Vector3.ZERO), "terrier", 2)
	l.left(_body(Vector3.RIGHT), "hound", 2)
	await _wait(3.2)
	_eq([l.today, log_[-1]], [["terrier"], "went"], "two dogs are finished one after the other")
	await _wait(3.0)
	_eq(l.today, ["terrier", "hound"], "and the second comes too")

	l = _new()
	dog = _body(Vector3.ZERO)
	l.left(dog, "terrier", 2)
	await _wait(1.0)
	dog.down = ""
	await _wait(2.4)
	_eq([l.today, log_], [[], ["went"]], "a dog that got up in the meantime is not finished")
	dog = _body(Vector3.ZERO)
	l.left(dog, "terrier", 2)
	dog.free()
	await _wait(3.2)
	_eq(l.today, [], "nor one that is gone")

	l = _new()
	l.night(["cap"])
	_eq([l.caps, l.first], [1, false], "one night: a cap")
	l.night(["first"])
	_eq([l.caps, l.first], [2, true], "two nights: another cap, and it goes first")
	l.left(_body(Vector3.ZERO), "hound", 2)
	_eq([l.today, log_], [["hound"], ["went", "learned hound 1/1", "done"]], "then a dog left for it is finished at once")
	l.left(_body(Vector3.ZERO), "leader", 2)
	_eq([l.today, log_[-1]], [["hound"], "done"], "a leader is finished and is no lesson")
	l.night([])
	l.left(_body(Vector3.ZERO), "whippet", 2)
	l.saw("flat", "whippet", Vector3.ZERO)
	l.died()
	l.night([])
	_eq([l.kinds, l.caps, l.first, l.seen], [["hound"], 2, true, {}], "a death loses today's kind and keeps the kinds, caps and nights")

	l = _new()
	l.left(_body(Vector3.ZERO), "terrier", 2)
	await _wait(1.0)
	l.died()
	l.left(_body(Vector3.ZERO), "hound", 2)
	await _wait(2.4)
	_eq(l.today, [], "a wiggle begun before a death ends in nothing")
	await _wait(1.0)
	_eq(l.today, ["hound"], "and the new morning's own goes on")

	await _months()
	for n: Variant in made:
		if is_instance_valid(n):
			n.free()
	print("RESULT failed=%d" % failed)
	quit(1 if failed else 0)


# The dogs a sample month says were finished are left one on a day, as in Months.at; its nights come from the bonds.
func _months() -> void:
	for i in Months.MONTHS.size():
		var m: Dictionary = Months.MONTHS[i]
		var l := _new()
		var told: Array = []
		l.finished.connect(func(kind: String) -> void: told.append(kind))
		var bonds := Bonds.new()
		var days_ok := true
		for day in [1, 2, 3]:
			l.start(l._kitten, null)
			if day <= m.finished.size():
				l.left(_body(Vector3.ZERO), m.finished[day - 1], 2)
				await _wait(3.2)
			var cat: String = {"old_cat": "old", "nobody": ""}.get(m.dusks[day - 1], m.dusks[day - 1])
			var dusk := bonds.dusk(day, cat)
			l.night(dusk.gives if dusk.cat == "kitten" else [])
			days_ok = days_ok and l.kinds == Months.at(i + 1, day).kitten_finished
		_eq([days_ok, told, l.kinds, l.caps, l.first], [true, m.finished, m.finished, bonds.nights.kitten, bonds.nights.kitten == 2], m.name)


func _new() -> Lessons:
	var l := Lessons.new()
	root.add_child(l)
	made.append(l)
	log_ = []
	var into := log_
	l.went_for.connect(func(_dog: Node3D) -> void: into.append("went"))
	l.done.connect(func(_dog: Node3D) -> void: into.append("done"))
	l.learned.connect(func(kind: String, n: int, of: int) -> void: into.append("learned %s %d/%d" % [kind, n, of]))
	l.finished.connect(func(kind: String) -> void: into.append("finished " + kind))
	l.start(_body(Vector3.ZERO), null)
	return l


func _body(at: Vector3) -> Body:
	var b := Body.new()
	b.position = at
	made.append(b)
	return b


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _eq(got: Variant, want: Variant, what: String) -> void:
	var ok: bool = got == want
	print("%s  %s%s" % ["ok  " if ok else "FAIL", what, "" if ok else ": %s, not %s" % [got, want]])
	if not ok:
		failed += 1
