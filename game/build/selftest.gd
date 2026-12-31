extends SceneTree
## godot --headless --fixed-fps 60 --path . --script res://game/build/selftest.gd
const Build := preload("res://game/build/build.gd")
const Deal := preload("res://levels/deal.gd")

var failed := 0


func _init() -> void:
	_sets()
	_fourth()
	_conditions()
	_catnip()
	_death()
	_marked()
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)


func _sets() -> void:
	for mark: String in ["hit", "leap", "push"]:
		var first: String = mark[0].to_upper()
		var got := []
		for n in 4:
			got.append(_with(range(1, n + 1).map(func(i: int) -> String: return first + str(i))).number(mark))
		# L3 counts only on a wet day, so a dry row of three Leap finds is a pair
		_eq(got, [0, 1, 4, 4] if mark == "leap" else [0, 1, 4, 7], "none, one, two and three finds of %s" % mark)
	_eq(_with(["L1", "L2", "L3"]).number("leap", {"wet": true}), 7, "three Leap finds on a wet day")
	_eq(_all(_with(["H1", "L1", "H2"])), [4, 1, 0], "two Hit and one Leap: Hit 4, Leap 1")
	_eq(_all(_with(["H1", "L1", "P1"])), [1, 1, 1], "one of each: 1, 1, 1")


func _fourth() -> void:
	var build := Build.new()
	_eq(build.take(_find("H1")), {"kept": true, "dropped": {}}, "a free slot: nothing is dropped")
	build.take(_find("L1"))
	build.take(_find("H2"))
	_eq(build.take(_find("P1")), {"kept": true, "dropped": _find("H1")}, "the fourth find drops the oldest")
	_eq(_ids(build), ["L1", "H2", "P1"], "three are kept, in order")
	_eq(build.take(_find("P2"), 1).dropped, _find("H2"), "or the slot that was named")
	_eq(_all(build), [0, 1, 4], "and the numbers follow")


func _conditions() -> void:
	var beside := {"beside": true}
	var wet := {"wet": true}
	_eq([_with(["H4"]).number("hit"), _with(["H4"]).number("hit", beside)], [1, 0], "alone: counts until a cat is beside him")
	_eq([_with(["P4"]).number("push"), _with(["P4"]).number("push", beside)], [0, 1], "pack: counts while a cat is beside him")
	_eq([_with(["L3"]).number("leap"), _with(["L3"]).number("leap", wet)], [0, 1], "wet: counts on a wet day")
	_eq([_with(["L4"]).number("leap"), _with(["L4"]).number("leap", wet)], [1, 0], "dry: counts on a dry day")
	_eq(_with(["H1", "H2", "H4"]).number("hit", beside), 4, "a find that does not count is not in the set")
	var known := Deal.FINDS.all(func(f: Dictionary) -> bool: return f.cond in ["", "alone", "pack", "wet", "dry"] and f.mark in ["hit", "leap", "push"])
	_ok(known, "the deal has no mark or condition that the build does not know")


func _catnip() -> void:
	var build := _with(["H1", "L1"])
	build.catnip(Build.SECONDS)
	_eq(_all(build), [4, 1, 0], "catnip adds 3 to Hit alone")
	build.tick(11.9)
	_eq(build.nip(), 3, "it lasts 11.9 seconds")
	build.tick(0.2)
	_eq([build.nip(), build.number("hit")], [0, 1], "and is over after 12")
	build.catnip(Build.TURNS)
	_eq(_turns(build), [3, 3, 0], "in a fight it lasts two turns")
	build.catnip(Build.SECONDS)
	build.tick(11.0)
	_eq(_turns(build), [3, 3, 0], "one second left when the street freezes is two turns")
	build.catnip(Build.TURNS)
	build.turn()
	build.tick(0.1)
	_eq(build.nip(), 0, "a turn left over ends with the fight")


func _death() -> void:
	var build := _with(["H1", "H2"])
	build.hams = 1
	build.died()
	_eq(_ids(build), [], "a death on day 1 takes that day's finds")
	_eq([build.number("push"), build.batted()], [Build.HAM, 1], "and leaves the ham he ate: 10 on a gate, 1 in a hit")
	_eq([build.number("push", {"last": true}), build.batted({"last": true})], [0, 0], "which counts for nothing on the last day")
	_eq([Deal.STRENGTH[1] - Deal.STRENGTH[0], Deal.STRENGTH[2] - Deal.STRENGTH[1]], [Build.HAM, Build.HAM], "and is just what the next wall takes")
	_ok(Deal.STRENGTH[0] + Build.WORTH[-1] + 1 < Deal.STRENGTH[1], "which no finds and scar of the day before can give")
	for id: String in ["H1", "L1", "P1"]:
		build.take(_find(id))
	build.finds[0] = build.finds[0].merged({"cond": "wet"}, true)
	build.day_won()
	_ok(build.counts(build.finds[0], {}), "a find he won a day with needs no wet day any more")
	build.take(_find("H2"))
	build.catnip(Build.SECONDS)
	build.died()
	_eq(_ids(build), ["H1", "L1", "P1"], "a death keeps the finds of days won, and gives back the dropped one")
	_eq(build.nip(), 0, "and ends the catnip")
	build.take(_find("H2"))
	build.died()
	_eq(_ids(build), ["H1", "L1", "P1"], "a second death does the same")


func _marked() -> void:
	_eq([_with(["H1", "L1", "P1"]).marked("road"), _with(["H1", "H2"]).marked("road")], [false, true], "marked from two finds of the mark")
	_eq([_with(["L1", "L2"]).marked("wall"), _with(["L1", "L2"]).marked("shutter")], [true, false], "the wall is Leap")
	_eq([_with(["P1", "P2"]).marked("shutter"), _with(["P1", "P2"]).marked("road")], [true, false], "the shutter is Push")
	_ok(_with(["L3", "L4"]).marked("wall"), "a find he holds is held in any weather")


func _find(id: String) -> Dictionary:
	return Deal.FINDS.filter(func(f: Dictionary) -> bool: return f.id == id)[0]


func _with(ids: Array) -> Build:
	var build := Build.new()
	for id: String in ids:
		build.take(_find(id))
	return build


func _all(build: Build) -> Array:
	return ["hit", "leap", "push"].map(func(mark: String) -> int: return build.number(mark))


func _ids(build: Build) -> Array:
	return build.finds.map(func(f: Dictionary) -> String: return f.id)


## What catnip adds in this turn and in the two after it.
func _turns(build: Build) -> Array:
	var out := []
	for i in 3:
		out.append(build.nip())
		build.turn()
	return out


func _eq(got: Variant, want: Variant, what: String) -> void:
	_ok(got == want, what if got == want else "%s: got %s, want %s" % [what, got, want])


func _ok(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failed += 1
