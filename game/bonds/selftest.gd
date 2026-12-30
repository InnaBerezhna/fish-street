extends SceneTree
## The nights and what they give, against the note's table and the story's sample months.
##   godot --headless --fixed-fps 60 --path . --script res://game/bonds/selftest.gd

const Bonds := preload("res://game/bonds/bonds.gd")
const Months := preload("res://cutscene/months.gd")
const TAGS := {"old_cat": "old", "kitten": "kitten", "tomcat": "tomcat", "grey": "grey", "nobody": ""}

var failed := 0


func _init() -> void:
	_run()
	print("RESULT failed=%d" % failed)
	quit(1 if failed else 0)


func _run() -> void:
	var b := Bonds.new()
	_eq([b.nights, b.gone(), b.hearts(), b.walks(1), b.kept()], [{"old": 0, "kitten": 0, "tom": 0, "grey": 0}, [], 3, [], ""], "a new month has no nights")
	_eq(b.story(), _facts(1, 0), "and its story is the month before any dusk")

	_eq(b.dusk(1, "old"), {"cat": "old", "nights": 1, "gives": ["marks", "left"]}, "the old cat's night gives the tap, and he is gone")
	_eq([b.gone(), b.walks(2)], [["old"], []], "he walks with nobody the next day")
	_eq(b.dusk(2, "old").cat, "", "the old cat has only the first dusk")
	_eq(Bonds.new().dusk(1, "kitten").cat, "", "the kitten's hole is no place on the first day")

	b = Bonds.new()
	_eq(b.dusk(1, "tomcat"), {"cat": "tom", "nights": 1, "gives": ["walks", "left"]}, "one night: the big tomcat walks with Tux")
	_eq([b.walks(1), b.walks(2), b.walks(4), b.hearts()], [[], ["tom"], ["tom"], 3], "from the next morning to the last day, with three hearts")
	_eq(b.follows_out("road"), ["kitten"], "one night does not leave town with him")
	_eq(b.dusk(2, "tomcat"), {"cat": "tom", "nights": 2, "gives": ["heart"]}, "two nights: a fourth heart")
	_eq([b.hearts(), b.kept()], [4, "tom"], "and he is the one who was kept")
	_eq(b.dusk(3, "tomcat"), {"cat": "tom", "nights": 2, "gives": ["left"]}, "a third night gives nothing, and the grey cat leaves")
	_eq([b.follows_out("road"), b.follows_out("wall"), b.follows_out("shutter")], [["kitten", "tom"], ["kitten"], ["kitten", "tom"]], "he follows, but not over the wall")
	_eq([b.stays_behind("road"), b.stays_behind("wall")], [[], ["tom"]], "over the wall he stays behind")
	_eq([b.follows_out(""), b.stays_behind("")], [[], ["kitten", "tom"]], "with no way out nobody goes")

	b = Bonds.new()
	_eq(b.dusk(1, "grey").gives, ["walks", "left"], "one night: the grey cat walks with Tux")
	_eq(b.dusk(2, "kitten"), {"cat": "kitten", "nights": 1, "gives": ["cap"]}, "one night: the kitten adds a cap")
	_eq(b.walks(3), ["grey"], "the grey cat still walks on the third day")
	_eq(b.dusk(3, "kitten"), {"cat": "kitten", "nights": 2, "gives": ["first", "left"]}, "two nights: the kitten goes first, and the grey cat leaves")
	_eq([b.gone(), b.walks(3), b.walks(4)], [["old", "grey"], ["grey"], []], "one night does not hold her: she is not there on the last day")
	_eq([b.stays_behind("road"), b.kept()], [["tom"], ""], "a cat with no night stays behind, and no grown cat was kept")

	b = Bonds.new()
	b.dusk(1, "grey")
	_eq(b.dusk(2, "grey"), {"cat": "grey", "nights": 2, "gives": ["stays"]}, "two nights: the grey cat stays")
	_eq(b.dusk(3, "kitten").gives, ["cap"], "and the third dusk elsewhere does not lose her")
	_eq([b.walks(4), b.follows_out("wall"), b.follows_out("road"), b.follows_out("shutter"), b.stays_behind("shutter")], [["grey"], ["kitten", "grey"], ["kitten", "grey"], ["kitten"], ["tom", "grey"]], "she follows, but not under the shutter")

	b = Bonds.new()
	b.dusk(1, "old")
	b.dusk(2, "tomcat")
	_eq([b.dusk(3, "grey").gives, b.gone(), b.walks(4)], [["walks"], ["old"], ["tom", "grey"]], "a first night at the third dusk keeps her in town")
	_eq(b.follows_out("road"), ["kitten"], "one dusk to each: nobody is close enough to follow")
	_eq(b.stays_behind("road"), ["tom", "grey"], "both stay behind")

	b = Bonds.new()
	_eq(b.dusk(1, "tomcat", true), {"cat": "", "nights": 0, "gives": ["left"]}, "a loud fight empties the place: nobody's night")
	_eq([b.nights.tom, b.walks(2), b.story().lay_against, b.gone()], [0, [], "nobody", ["old"]], "it counts for nobody, and the old cat is gone all the same")
	_eq(b.dusk(2, "kitten", true).cat, "", "at the kitten's hole too")
	_eq([b.dusk(3, "grey", true).gives, b.gone()], [["left"], ["old", "grey"]], "a loud third dusk at the grey cat's place loses her")

	for i in Months.MONTHS.size():
		var m: Dictionary = Months.MONTHS[i]
		b = Bonds.new()
		var same := true
		for day in [1, 2, 3]:
			b.dusk(day, TAGS[m.dusks[day - 1]])
			same = same and b.story(m.way_out if day == 3 else "") == _facts(i + 1, day)
		_ok(same, "%s: every dusk, and who walks out" % m.name)


func _facts(n: int, dusks: int) -> Dictionary:
	var m := Months.at(n, dusks)
	return {"lay_against": m.lay_against, "nights": m.nights, "left": m.left, "way_out": m.way_out, "walks_out": m.walks_out}


func _eq(got: Variant, want: Variant, what: String) -> void:
	_ok(got == want, what if got == want else "%s: got %s, want %s" % [what, got, want])


func _ok(good: bool, what: String) -> void:
	print(("ok   " if good else "FAIL ") + what)
	if not good:
		failed += 1
