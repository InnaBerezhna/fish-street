extends SceneTree
## Looks for numbers that pass more targets: change one or two at a time from the best set so far,
## keep the change if the score does not get worse. Repeatable from its --salt.
##   godot --headless --path . --script res://balance/search.gd -- --salt 1 --minutes 10 --seeds 120 --from '{}'

const Rules := preload("res://balance/rules.gd")
const Questions := preload("res://balance/questions.gd")

## Every number the search may move, with the values it may take. The first is the notes' value.
const SPACE := {
	"leaders": [[12, 15, 18], [12, 18, 24], [14, 20, 26], [12, 22, 30], [16, 24, 32], [18, 26, 34], [12, 24, 36], [20, 30, 40]],
	"last_leader": [20, 24, 30, 36, 44, 52, 60, 72, 90, 120],
	"day_scale": [[1, 1, 1, 1], [1, 1.25, 1.5, 1.5], [1, 1.5, 1.75, 2], [1, 1.5, 2, 2.5], [0.75, 1.25, 1.5, 2], [0.75, 1.5, 2, 2], [1, 2, 2, 2.5]],
	"hearts": [3, 2],
	"pile": [3, 1, 5, 6],
	"thrown_k": [1.0, 0.75, 0.5],
	"set_worth": [[0, 1, 4, 7], [0, 1, 3, 6], [0, 1, 2, 5], [0, 1, 3, 5], [0, 2, 5, 9]],
	"wall": [9, 10, 11],
	"shutter": [7, 8, 9],
	"marked_add": [[4, 2, 2], [8, 3, 3], [16, 3, 3], [24, 4, 4]],
	"pack": [[3, 4, 5], [2, 4, 6], [3, 5, 7], [4, 6, 8]],
	"last_pack": [5, 3, 7, 9],
	"street_dogs": [[2, 3, 4], [1, 3, 4], [1, 4, 5], [2, 4, 6]],
	"near_leader": [[1, 1, 2], [0, 1, 2], [1, 2, 3], [0, 2, 3]],
	"perch_cap": [[2, 4, 5], [2, 2, 4], [1, 2, 2]],
	"bite_k": [1.0, 0.8, 1.2, 1.4],
	"catnip": [3, 2, 1],
	"tag": [[2, 3, 4], [1, 2, 3], [0, 1, 2]],
	"jump": [3, 2],
	"gap_p": [0.45, 0.35, 0.55],
	# the fight note's and dogs note's own open answers, and the lab's: off is the notes as written
	"leader_up_acts": [false, true],
	"up_is_turn": [true, false],
	"pile_min_dogs": [1, 2],
	"bait_once": [false, true],
	"ram_reach": [2, 4],
}


## Turns a choice of indexes into changes on the notes' set.
static func changes(pick: Dictionary) -> Dictionary:
	var c := {}
	var base: Dictionary = Rules.notes()
	for k: String in pick:
		if int(pick[k]) == 0:
			continue
		var v: Variant = SPACE[k][int(pick[k])]
		match k:
			"pile":
				c["pile_tux"] = v
				c["pile_tom"] = v
				c["pile_grey"] = v
			"thrown_k":
				var t := {}
				for kind: String in base["thrown"]:
					t[kind] = int(round(float(base["thrown"][kind]) * float(v)))
				c["thrown"] = t
			"bite_k":
				var b := {}
				for kind: String in base["bite"]:
					b[kind] = minf(1.0, float(base["bite"][kind]) * float(v))
				c["bite"] = b
			"gap_p":
				c["jump_p"] = [v, 0.5]
			"marked_add":
				pass
			_:
				c[k] = v
	var add: Array = SPACE["marked_add"][int(pick.get("marked_add", 0))]
	c["last_leader_marked"] = int(c.get("last_leader", base["last_leader"])) + int(add[0])
	c["wall_marked"] = int(c.get("wall", base["wall"])) + int(add[1])
	c["shutter_marked"] = int(c.get("shutter", base["shutter"])) + int(add[2])
	return c


static func score(pick: Dictionary, seeds: int) -> Array:
	var q := Questions.new()
	var rows: Array = q.targets(Rules.with(Rules.notes(), changes(pick)), seeds)
	var s := 0.0
	var passed := 0
	for r: Array in rows:
		if r[3]:
			passed += 1
		else:
			s -= 6.0 + minf(30.0, r[4])
	for k: String in pick:
		if int(pick[k]) != 0:
			s -= 1.5                                  # fewer changes are better
	return [s, passed]


func _initialize() -> void:
	var a := {"salt": "1", "minutes": "5", "seeds": "120", "from": "{}"}
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i].begins_with("--") and a.has(args[i].substr(2)):
			a[args[i].substr(2)] = args[i + 1]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(a["salt"])
	var best := {}
	var from: Dictionary = JSON.parse_string(a["from"])
	for k: String in SPACE:
		best[k] = int(from.get(k, 0))
	var seeds: int = int(a["seeds"])
	var top: Array = score(best, seeds)
	var keys: Array = SPACE.keys()
	var end_at: int = Time.get_ticks_msec() + int(float(a["minutes"]) * 60000.0)
	var tried := 0
	while Time.get_ticks_msec() < end_at:
		var p: Dictionary = best.duplicate()
		for i in rng.randi_range(1, 3):
			var k: String = keys[rng.randi_range(0, keys.size() - 1)]
			p[k] = 0 if rng.randf() < 0.25 else rng.randi_range(0, SPACE[k].size() - 1)
		var v: Array = score(p, seeds)
		tried += 1
		if v[0] >= top[0]:
			if v[0] > top[0]:
				print("tried %d score %.0f passed %d %s" % [tried, v[0], v[1], JSON.stringify(_set_only(p))])
			best = p
			top = v
	print("RESULT tried=%d score=%.0f passed=%d pick=%s" % [tried, top[0], top[1], JSON.stringify(_set_only(best))])
	print("CHANGES %s" % JSON.stringify(changes(best)))
	quit(0)


static func _set_only(p: Dictionary) -> Dictionary:
	var o := {}
	for k: String in p:
		if int(p[k]) != 0:
			o[k] = p[k]
	return o
