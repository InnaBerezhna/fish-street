extends SceneTree
## The pass or fail table for one rule set, with numbers changed from the command line.
##   godot --headless --path . --script res://balance/tune.gd -- --rules notes --seeds 200 --set '{"leaders":[14,20,26]}'

const Rules := preload("res://balance/rules.gd")
const Questions := preload("res://balance/questions.gd")


func _initialize() -> void:
	var a := {"rules": "story", "seeds": "200", "set": "{}"}
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i].begins_with("--") and a.has(args[i].substr(2)):
			a[args[i].substr(2)] = args[i + 1]
	var changes: Variant = JSON.parse_string(a["set"])
	if not changes is Dictionary:
		printerr("ERROR --set is not a dictionary: " + a["set"])
		quit(1)
		return
	var q := Questions.new()
	var R: Dictionary = Rules.with(Rules.named(a["rules"]), changes)
	var passed := 0
	var miss := 0.0
	for r: Array in q.targets(R, int(a["seeds"])):
		passed += 1 if r[3] else 0
		miss += minf(30.0, r[4])
		print("%s %-60s %-18s %s" % ["pass" if r[3] else "FAIL", r[0], r[1], r[2]])
	print("RESULT passed=%d miss=%.0f months=%d set=%s" % [passed, miss, q.months, a["set"]])
	quit(0)
