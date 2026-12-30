extends SceneTree
## Proves the jump numbers of the metric sheet by stepping the controller's arithmetic.
## Run: godot --headless --path . --script res://levels/checks/measure_jump.gd
## Exits 1 when a number of the movement note is not met.

const M := preload("res://levels/metrics.gd")

var failed := 0


func _initialize() -> void:
	var full: Dictionary = M.sim_jump(M.JUMP_H, M.RUN, 0.0)
	var hop_v := sqrt(2.0 * M.G * M.JUMP_H) * M.CUT
	var hop := hop_v * hop_v / (2.0 * M.G)
	var fish: Dictionary = M.sim_jump(M.JUMP_CARRY, M.RUN * M.CARRY_RUN, 0.0)
	var cloth: Dictionary = M.sim_jump(M.BOUNCE, M.RUN, 0.0)
	print("JUMP full: apex=%.2f travel=%.2f air=%.3fs | tap: about %.2f | fish: apex=%.2f travel=%.2f | cloth: apex=%.2f" % [full.apex, full.travel, full.air, hop, fish.apex, fish.travel, cloth.apex])
	_near(full.apex, 2.94, 0.03, "a full jump rises 2.94")
	_near(full.travel, 5.9, 0.15, "a running jump on the flat covers 5.9")
	_ok(fish.apex >= 2.0, "a cat with the big fish still clears a 2")
	_ok(cloth.apex >= 4.0, "a bounce off cloth clears a 4")
	var t: Dictionary = M.table()
	var f: Dictionary = M.table(true)
	print("GAPS cat  (easy/normal/hard/claw): up3=%s up2=%s up1=%s flat=%s down2=%s down4=%s down6=%s" % [_row(t[3]), _row(t[2]), _row(t[1]), _row(t[0]), _row(t[-2]), _row(t[-4]), _row(t[-6])])
	print("GAPS fish (easy/normal/hard):      up2=%s up1=%s flat=%s down2=%s down4=%s down6=%s" % [_row(f[2]), _row(f[1]), _row(f[0]), _row(f[-2]), _row(f[-4]), _row(f[-6])])
	print("BOUNCE (normal gap, air): %s" % [M.bounce_table()])
	_ok(int(t[0][2]) == 5, "the envelope on the flat is a gap of 5")
	_ok(int(t[-2][2]) == 6, "the envelope down one step is a gap of 6")
	_ok(int(t[2][2]) >= 1, "a jump lands 2 higher")
	_ok(int(t[3][2]) < 0 and int(t[3][3]) >= 0, "3 higher needs the claw catch")
	_ok(int(f[2][1]) >= 1 and int(f[3][2]) < 0, "the fish cat climbs 2 and never 3")
	var stand: Dictionary = M.sim_jump(M.JUMP_H, 0.0, 2.0)
	_ok(stand.ok, "a standing jump lands 2 higher")
	print("CHECK jump: failed=%d %s" % [failed, "PASS" if failed == 0 else "FAIL"])
	quit(1 if failed > 0 else 0)


func _row(r: Array) -> String:
	return "%d/%d/%d/%d" % [r[0], r[1], r[2], r[3]]


func _near(a: float, b: float, tol: float, label: String) -> void:
	_ok(absf(a - b) <= tol, "%s (got %.3f)" % [label, a])


func _ok(cond: bool, label: String) -> void:
	if not cond:
		failed += 1
		print("  FAIL " + label)
