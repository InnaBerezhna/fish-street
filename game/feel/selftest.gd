extends SceneTree
## godot --headless --fixed-fps 60 --path . --script res://game/feel/selftest.gd

const Feel := preload("res://game/feel/feel.gd")
const Animal := preload("res://look/animals/animal.gd")
const Fx := preload("res://look/fx/fx.gd")

var failed := 0
var feel: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	feel = Feel.new()
	root.add_child(feel)
	await process_frame

	var calls := {
		"hit": [func() -> void: feel.hit(Vector3.ZERO, 2, "hit"), 0.3, 0.04],
		"back": [func() -> void: feel.hit(Vector3.ZERO, 2, "back"), 0.4, 0.05],
		"flat": [func() -> void: feel.hit(Vector3.ZERO, 4, "flat"), 0.5, 0.06],
		"stomp": [func() -> void: feel.stomp(Vector3.ZERO, 4), 0.5, 0.06],
		"land": [func() -> void: feel.land(Vector3.ZERO, 3.0), 0.3, 0.04],
		"hurt": [func() -> void: feel.hurt(Vector3.ZERO), 0.3, 0.04],
		"again": [func() -> void: feel.again(1), 0.5, 0.06],
		"small": [func() -> void: feel.small(), 0.1, 0.0],
	}
	for name: String in calls:
		var c: Array = calls[name]
		feel.calm()
		c[0].call()
		_ok(is_equal_approx(feel.trauma, c[1]) and absf(feel.stop_left() - c[2]) < 0.005 and (Engine.time_scale < 1.0) == (c[2] > 0.0),
			"%s: shake %.2f, stop %.3f" % [name, feel.trauma, feel.stop_left()])
	feel.calm()
	feel.land(Vector3.ZERO, 0.3)
	_ok(feel.trauma == 0.0 and Engine.time_scale == 1.0, "a step down is nothing")

	# length: a stop of 0.06 and a shake of 0.5 gone after 0.5 / 1.2 s
	var from := Time.get_ticks_msec()
	feel.hit(Vector3.ZERO, 4, "flat")
	await _until(func() -> bool: return Engine.time_scale == 1.0)
	var took := Time.get_ticks_msec() - from
	_ok(took >= 60 and took < 110, "the stop lasted %d ms of 60" % took)
	await _until(func() -> bool: return feel.trauma == 0.0)
	took = Time.get_ticks_msec() - from
	_ok(took >= 400 and took < 480 and feel.offset == Vector3.ZERO, "the shake lasted %d ms of 417" % took)

	# two stops that overlap: the later deadline, then full speed
	from = Time.get_ticks_msec()
	feel.hit(Vector3.ZERO, 2, "hit")
	await _real(0.03)
	feel.hit(Vector3.ZERO, 4, "flat")
	await _real(0.03)
	_ok(Engine.time_scale < 1.0, "a second hit extends the stop")
	await _until(func() -> bool: return Engine.time_scale == 1.0)
	_ok(Time.get_ticks_msec() - from < 150, "two overlapping stops end at 1")
	from = Time.get_ticks_msec()
	while Time.get_ticks_msec() - from < 250 and (Time.get_ticks_msec() - from < 20 or Engine.time_scale < 1.0):
		feel.again(1)
		await process_frame
	_ok(Time.get_ticks_msec() - from < 200, "hit after hit, no stop passes 0.15 s")
	feel.calm()

	# a pause holds the stop, and it ends after the pause
	feel.hit(Vector3.ZERO, 4, "flat")
	paused = true
	await _real(0.2)
	_ok(Engine.time_scale < 1.0, "the stop waits through a pause")
	paused = false
	await _until(func() -> bool: return Engine.time_scale == 1.0)
	_ok(Engine.time_scale == 1.0, "and ends after it")

	feel.hit(Vector3.ZERO, 4, "flat")
	feel.calm()
	_ok(Engine.time_scale == 1.0 and feel.offset == Vector3.ZERO and feel.trauma == 0.0, "calm() restores at once")
	feel.hurt(Vector3.ZERO)
	feel.death()
	_ok(Engine.time_scale == 1.0, "death() leaves the clock at full speed")

	_ok(_widest() > 0.01, "the camera shakes")
	feel.set_option("shake", 0.0)
	_ok(_widest() == 0.0, "shake 0 gives no offset")
	feel.set_option("shake", 0.7)
	feel.set_option("motion", 1.0)
	_ok(_widest() == 0.0 and feel.kick == 0.0, "reduce camera motion gives none")
	feel.set_option("motion", 0.0)

	var tux := Animal.make("tux")
	root.add_child(tux)
	feel.flash(tux)
	_ok(tux._flash_until > 0, "a flash flashes")
	tux._flash_until = 0
	feel.set_option("flashing", 1.0)
	feel.calm()
	feel.flash(tux)
	feel.hit(Vector3.ZERO, 2, "hit")
	_ok(tux._flash_until == 0 and feel.trauma > 0.0 and Engine.time_scale < 1.0, "reduce flashing drops the flash and keeps the rest")

	var label := Label.new()
	root.add_child(label)
	feel.pop(label)
	await _real(0.3)
	_ok(label.scale.is_equal_approx(Vector2.ONE), "a number pops and settles")

	feel.hit(Vector3.ZERO, 2, "hit")
	root.remove_child(feel)
	_ok(Engine.time_scale == 1.0, "leaving the tree restores the clock")
	feel.free()

	Fx.clear()
	preload("res://look/look.gd").clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)


## The furthest the camera moves over a quarter second of a shaking stomp.
func _widest() -> float:
	feel.calm()
	feel.stomp(Vector3.ZERO, 4)
	var most := 0.0
	for i in 10:
		most = maxf(most, feel.offset.length())
		OS.delay_msec(7)
		feel._process(0.0)
	feel.calm()
	return most


func _real(seconds: float) -> void:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	await _until(func() -> bool: return Time.get_ticks_msec() >= end)


func _until(done: Callable) -> void:
	var limit := Time.get_ticks_msec() + 3000      # so a broken rule fails instead of hanging
	while not done.call() and Time.get_ticks_msec() < limit:
		await process_frame


func _ok(yes: bool, what: String) -> void:
	if not yes:
		failed += 1
	print("%s  %s" % ["ok" if yes else "FAIL", what])
