extends SceneTree
## Checks the effects: each builder returns one that holds still at three ages, and is gone after its life.
##   From the repository root: godot --headless --fixed-fps 60 --path . --script res://look/fx/selftest.gd

const Fx := preload("res://look/fx/fx.gd")

var _checks := 0
var _fails := 0


func _init() -> void:
	_run()


func _ok(good: bool, what: String) -> void:
	_checks += 1
	if not good:
		_fails += 1
		printerr("ERROR selftest: ", what)


func _run() -> void:
	await process_frame
	var calls := {"land": Fx.land, "hit": Fx.hit, "hit strong": Fx.hit.bind(true), "hurt": Fx.hurt,
		"pick": Fx.pick, "splash": Fx.splash}
	for n: String in calls:
		var fx: Node = (calls[n] as Callable).call(root, Vector3(1, 0, 2))
		_ok(fx != null and fx.is_inside_tree() and fx.multimesh.instance_count > 0, n + " did not build")
		_ok(fx.life >= 0.25 and fx.life <= 0.5, "%s lasts %.2f s, not a quarter to half a second" % [n, fx.life])
		for share: float in [0.1, 0.5, 0.9]:
			fx.seek(fx.life * share)
			await process_frame
			_ok(is_instance_valid(fx) and is_equal_approx(fx.age, fx.life * share), "%s did not hold at %.1f of its life" % [n, share])
		fx.queue_free()
		await process_frame
		var live: Node = (calls[n] as Callable).call(root, Vector3.ZERO)
		var until := Time.get_ticks_msec() + int((live.life + 0.25) * 1000.0)
		while is_instance_valid(live) and Time.get_ticks_msec() < until:
			await process_frame
		_ok(not is_instance_valid(live), n + " is still there after its life")
	Fx.clear()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
