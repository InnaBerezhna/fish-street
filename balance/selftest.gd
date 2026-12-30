extends SceneTree
## Checks that the model still does what the tables rely on. Ends with RESULT failed=0.
##   godot --headless --path . --script res://balance/selftest.gd

const Rules := preload("res://balance/rules.gd")
const Month := preload("res://balance/month.gd")
const Bots := preload("res://balance/bots.gd")

var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("ERROR selftest: " + what)


func _initialize() -> void:
	for name: String in ["notes", "story", "lab", "tuned"]:
		var R: Dictionary = Rules.named(name)
		check(R["set"] == name, "named() gives the set " + name)
		for taste: String in ["first", "roofs", "fighter", "sneak", "learner"]:
			for s in range(1, 21):
				var a: Dictionary = Month.play(s, Bots.make(taste, 0.6), R)
				check(a["ending"] != "", "%s %s seed %d has an ending" % [name, taste, s])
				check(str(a) == str(Month.play(s, Bots.make(taste, 0.6), R)), "%s %s seed %d is the same twice" % [name, taste, s])
	var T: Dictionary = Rules.tuned()
	for way: Array in [["wall", float(T["bounce"]), int(T["wall"]), int(T["wall_marked"])], ["shutter", float(T["push0"]), int(T["shutter"]), int(T["shutter_marked"])]]:
		var row: float = way[1] + int(T["set_worth"][3])
		check(row >= way[2], "a whole row opens the " + way[0])
		check(way[1] + int(T["set_worth"][2]) + int(T["scar"]) < way[2], "two finds and a scar do not open the " + way[0])
		check(row + int(T["scar"]) >= way[3], "a whole row and the scar opens the marked " + way[0])
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)
