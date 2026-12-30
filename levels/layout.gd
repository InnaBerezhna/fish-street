extends SceneTree
## A second shape for the town: the coast. Still four places in a row, but Road End and the Market sit back behind a cove.
## This tool reads the place files, moves their rows, writes the coast as place files of its own in levels/coast/, and runs
## the level checks on them. It changes no other file. Run it again after any place file changes.
##   godot --headless --path . --script res://levels/layout.gd
## To play the coast, copy the PLACES line it prints over the one in levels/town.gd. See docs/levels/shape.md.

const PW := 60
const DIR := "res://levels/coast/"


func _initialize() -> void:
	var p: Array = []
	for id: String in ["road_end", "laundry", "fish_market", "harbour_square"]:
		p.append(load("res://levels/places/%s.gd" % id).DATA)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var ids: Array = []
	for d: Dictionary in coast(p):
		var f := FileAccess.open(DIR + d.id + ".gd", FileAccess.WRITE)
		if f == null:
			push_error("cannot write %s%s.gd" % [DIR, d.id])
			quit(1)
			return
		f.store_string("extends RefCounted\n## Written by levels/layout.gd. Do not edit: run that script again.\nconst DATA := %s\n" % var_to_str(d))
		f.close()
		ids.append("../coast/" + d.id)
	print("const PLACES := %s" % str(ids))
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://levels/checks/run_checks.gd", "--", "--places", ",".join(ids)], out, true)
	print(out[0])
	quit(code)


## Road End and the Fish Market sit back against the hill, each behind a cove. The Laundry and Harbour Square
## stand SHIFT tiles forward, with the hill bulging behind them. A street SW wide joins each pair of doors:
## in at one door, along the slope, out at the other, so nobody sees the next square before they are in it.
const SHIFT := 12
const SW := 7


static func coast(p: Array) -> Array:
	var w := PW * 4 + SW * 3
	p[3] = p[3].duplicate()
	p[3].things = p[3].things + [["loose", 1, 18, "a can on the step out of the Rail Street"], ["loose", 1, 23, "a can on the shed over the inlet"]]
	var out: Array = [_place(_cove(p[0]), 0, 0), _place(p[1], PW + SW, SHIFT), _place(_cove(p[2]), 2 * (PW + SW), 0), _place(p[3], 3 * (PW + SW), SHIFT)]
	out.append(_street("street_west", "The West Turn", PW, false))
	out.append(_street("street_east", "The East Turn", 2 * PW + SW, true))
	out.append(_rail_street(3 * PW + 2 * SW))
	out.append(_beach("cove_west", "The Slip Cove", 0, [[21, 3, 0, 8], [45, 3, 0, 8]]))
	out.append(_beach("cove_east", "The Market Cove", 2 * (PW + SW), [[18, 6, 0, 8], [39, 3, 0, 8]]))
	out.append({"id": "bulge_home", "name": "The Hill behind Home", "origin": [PW + SW, 2], "size": [PW, SHIFT], "open": [],
		"terrain": [["cliff", 0, 0, PW, SHIFT, 30], ["yard", 17, 9, 27, 3, 18], ["block", 25, 9, 2, 3, 2, "ledge"], ["block", 34, 9, 2, 3, 2, "ledge"], ["cliff", 29, 9, 2, 3, 22], ["opening", 29, 10, 2, 1, 18]],
		"things": [["hide", 20, 9, 2, 1, "weeds under the rock: the back lane joins the two high houses behind home"], ["loose", 26, 10, "a pot on the step, over the drying yard"],
			["loose", 34, 10, "a pot on the second step"], ["fish", 30, 10, "in the hole through the rock: the back lane squeezes past behind home"], ["pigeons", 38, 10, "on the back lane: sneak, or be thrown into the yard"], ["loose", 42, 11, "a tile at the end of the back lane"]]})
	out.append({"id": "bulge_square", "name": "The Hill behind the Square", "origin": [3 * (PW + SW), 2], "size": [PW, SHIFT], "open": [], "things": [],
		"terrain": [["cliff", 0, 0, PW, SHIFT, 30]]})
	out.append({"id": "hill_wall", "name": "The Hill Wall", "origin": [0, 0], "size": [w, 2], "things": [], "terrain": [["cliff", 0, 0, w, 2, 30]]})
	return out


static func _place(d: Dictionary, x: int, z: int) -> Dictionary:
	var out := d.duplicate()
	out.origin = [x, 2 + z]
	return out


## A place that sits back: its water is wet sand now, so a careless cat lands on its feet. The rock spurs run on into the cove,
## and where a boat led round a spur there is a gap at the same rows, so the quay's gates still have to be earned or gone round.
static func _cove(d: Dictionary) -> Dictionary:
	var out := d.duplicate()
	out.terrain = d.terrain.map(func(r: Array) -> Array: return ["yard", r[1], r[2], r[3], r[4], 0] if r[0] == "sea" else r)
	if d.id == "road_end":
		out.terrain = out.terrain + [["cliff", 21, 28, 3, 6, 3], ["cliff", 45, 28, 3, 3, 3], ["cliff", 45, 33, 3, 1, 3], ["yard", 50, 28, 1, 6, 1],
			["yard", 27, 27, 6, 1, 1], ["yard", 10, 28, 1, 6, 1], ["yard", 34, 28, 1, 6, 1], ["yard", 57, 28, 1, 6, 1], ["yard", 5, 16, 1, 8, 1]]
		out.things = d.things + _sand([2, 14, 26, 36, 51], 29) + [["hide", 2, 19, 2, 1, "a net heap on the sand under the road"], ["loose", 8, 18, "a float left on the sand"], ["fish", 8, 21, "left by the tide"], ["loose", 29, 25, "a float in the slip"], ["loose", 16, 21, "a tile on the shed by the corner"], ["loose", 5, 17, "a float on the sand bar"], ["fish", 28, 27, "in the mouth of the slip"], ["fish", 59, 30, "on the sand by the street"], ["loose", 34, 29, "a float on the sand bar"], ["loose", 10, 30, "a float on the sand bar"], ["fish", 47, 31, "in the gap between the rocks"]]
	else:
		out.terrain = out.terrain + [["cliff", 18, 28, 6, 2, 3], ["cliff", 18, 32, 6, 2, 3], ["cliff", 39, 28, 3, 6, 3],
			["yard", 45, 27, 6, 1, 1], ["yard", 54, 27, 6, 1, 1], ["yard", 8, 28, 1, 6, 1], ["yard", 30, 28, 1, 6, 1], ["yard", 52, 28, 1, 6, 1]]
		out.things = d.things + _sand([2, 11, 31, 45, 54], 29) + [["loose", 57, 25, "a float in the basin"], ["fish", 5, 28, "left by the tide"], ["loose", 2, 28, "a float by the steps"], ["loose", 1, 23, "a can on the sill at the west door"], ["fish", 28, 29, "left by the tide"], ["loose", 58, 29, "a float by the street"], ["fish", 46, 27, "in the mouth of the basin"], ["loose", 3, 25, "a pot on the step at the west door"], ["loose", 59, 27, "a float on the sand bar"], ["loose", 30, 30, "a float on the sand bar"]]
	return out


## Something every few steps on the sand under the quay: a float to bat up at a dog, a net heap to wait under.
static func _sand(xs: Array, z: int) -> Array:
	var th: Array = []
	for x: int in xs:
		th.append(["loose", x, z, "a float on the sand: bat it along the ground at whatever comes to the edge"])
		th.append(["hide", x + 3, z + 1, 2, 1, "a net heap on the sand"])
	return th


## Twelve rows of cove: sand with boats to stand on, shallows, and at the far edge a low lip before the deep water.
static func _beach(id: String, title: String, x: int, rocks: Array) -> Dictionary:
	var t: Array = [["yard", 0, 0, PW, 8, 0], ["sea", 0, 8, PW, 4]] + rocks.map(func(r: Array) -> Array: return ["yard", int(r[0]) - 11, 0, 1, 8, 1]) + [["yard", 57 if x == 0 else 52, 0, 1, 8, 1], ["yard", 32, 0, 1, 8, 1]]
	var th: Array = [["kerb", 0, 7, PW, 1], ["fish", 44, 6, "left by the tide in the shallows"]]
	for k in 6:
		var bx := k * 10 + 2
		t.append(["block", bx, 1 + k % 2, 4, 2, 2, "boat"])
		th.append(["loose", bx + 1, 1 + k % 2, "a float on the boat: bat it at whatever waits on the quay"])
		th.append(["hide", bx + 5, 3, 2, 1, "a net heap on the sand"])
		th.append(["puddle", bx, 5, 5, 2, "shallow water: the cat keeps its speed and can hardly turn"])
		if k % 2 == 0:
			th.append(["fish", bx + 6, 6, "left by the tide in the shallows"])
	var hit := func(r: Array, x0: int, x1: int) -> bool: return x0 < int(r[0]) + int(r[1]) and x1 > int(r[0])
	th = th.filter(func(a: Array) -> bool: return a[0] == "kerb" or not rocks.any(func(r: Array) -> bool: return hit.call(r, a[1], int(a[1]) + (int(a[3]) if typeof(a[3]) == TYPE_INT else 1))))
	t = t.filter(func(a: Array) -> bool: return a[0] != "block" or not rocks.any(func(r: Array) -> bool: return hit.call(r, a[1], int(a[1]) + int(a[3]))))
	for r: Array in rocks:
		t.append(["cliff", r[0], r[2], r[1], r[3], 3])
	return {"id": id, "name": title, "origin": [x, 36], "size": [PW, SHIFT], "open": [], "terrain": t, "things": th}


## The street between a place that sits back (west) and one that stands forward (east); flip turns it round.
## The top street runs from door to door at 12, the quay street at 0, and between them a house a cat climbs.
static func _street(id: String, title: String, x: int, flip: bool) -> Dictionary:
	var t: Array = [
		["ground", 0, 0, 7, 16, 12], ["yard", 3, 8, 4, 1, 13],
		["yard", 0, 4, 3, 5, 12], ["block", 2, 4, 1, 1, 2, "crate"], ["block", 0, 9, 3, 2, 2, "ledge"], ["block", 0, 11, 3, 5, 4, "house"],     # the corner stays open: a sill there hid the cat at the door
		["ground", 0, 16, 7, 4, 6], ["block", 0, 16, 7, 3, 6, "house"], ["block", 3, 16, 4, 1, 8, "railing"],
		["block", 0, 19, 2, 1, 2, "ledge"], ["block", 2, 19, 2, 1, 4, "ledge"], ["block", 4, 19, 3, 1, 6, "house"],
		["ground", 0, 20, 7, 4, 0], ["block", 0, 20, 7, 4, 6, "house"], ["block", 0, 23, 2, 1, 2, "ledge"], ["block", 2, 23, 1, 1, 4, "ledge"],
		["ground", 0, 24, 7, 16, 0], ["block", 4, 24, 3, 12, 4, "shed"], ["yard", 0, 24, 1, 4, 1], ["yard", 0, 32, 4, 1, 1],
		["block", 3, 28, 1, 1, 2, "crate"], ["block", 0, 35, 1, 1, 2, "crate"], ["block", 6, 1, 1, 1, 4, "post"], ["block", 0, 29, 1, 1, 6, "post"], ["block", 5, 36, 1, 1, 2, "crate"],
		["sea", 0, 40, 7, 6]]
	var th: Array = [
		["dog", id + "-1", "round", "thb", [[1, 1], [4, 1], [4, 6]], "walks the top street round its corner: go when it turns its back"],
		["dog", id + "-2", "round", "tw", [[1, 26], [1, 30]], "walks the foot of the street"],
		["dog", id + "-3", "guard", "hb", [[2, 37]], "sits at the lower corner"],
		["hide", 4, 11, 2, 1, "baskets halfway: wait for the dog to turn"], ["hide", 1, 34, 2, 1, "crab pots by the corner"],
		["loose", 2, 9, "a pot on the sill over the street"], ["hide", 0, 6, 2, 1, "weeds in the open corner, out of the lane"], ["loose", 2, 13, "a tile on the roof over the street"], ["loose", 4, 27, "a float on the shed over the quay street"], ["loose", 5, 34, "a can on the shed at the corner"],
		["awning", 3, 12, 1, 2, 2, "a cloth over the street: a timed jump reaches the high roof"], ["fish", 3, 17, "on the roof between the two streets"], ["fish", 6, 30, "on the shed"], ["loose", 5, 21, "a tile on the roof over the quay street"], ["loose", 6, 13, "a can by the lower door"], ["loose", 5, 16, "a pot on the rail under the street"], ["loose", 1, 19, "a pot on the sill of the climb"], ["fish", 6, 1, "on the lamp post over the corner"]]
	if flip:
		t = t.map(func(r: Array) -> Array: return _flip(r))
		th = th.map(func(r: Array) -> Array: return _flip(r))
	return {"id": id, "name": title, "origin": [x, 2], "size": [SW, 46], "open": [], "terrain": t, "things": th}


static func _flip(r0: Array) -> Array:
	var r := r0.duplicate(true)
	if typeof(r[1]) == TYPE_STRING and r[0] == "dog":
		for q: Array in r[4]:
			q[0] = SW - 1 - int(q[0])
	else:
		r[1] = SW - int(r[1]) - (int(r[3]) if typeof(r[3]) == TYPE_INT else 1)
	return r


## From the Market's middle lane to the Square's, 12 tiles forward: a lane at 6 with a rail along the cove, for cats.
static func _rail_street(x: int) -> Dictionary:
	return {"id": "street_rail", "name": "The Rail Street", "origin": [x, 2], "size": [SW, 46], "open": [], "terrain": [
			["cliff", 0, 0, 7, 16, 26],
			["ground", 0, 16, 7, 16, 6], ["yard", 0, 16, 1, 4, 7], ["ground", 0, 20, 3, 12, 0], ["block", 0, 20, 3, 12, 8, "railing"], ["yard", 3, 25, 4, 1, 7],
			["ground", 0, 32, 7, 4, 0], ["block", 0, 32, 7, 1, 8, "railing"], ["block", 0, 33, 7, 3, 4, "shed"],
			["yard", 0, 36, 7, 4, 0], ["block", 2, 37, 2, 2, 2, "boat"], ["sea", 0, 40, 7, 6], ["block", 6, 22, 1, 1, 2, "crate"], ["block", 6, 19, 1, 1, 4, "post"], ["block", 6, 28, 1, 1, 4, "post"]],
		"things": [["dog", "street_rail-1", "round", "thw", [[1, 17], [5, 17], [5, 22]], "walks round the corner of the lane"], ["dog", "street_rail-3", "round", "tw", [[4, 26], [4, 28]], "walks the lane below the step"], ["dog", "street_rail-2", "guard", "hb", [[4, 30]], "sits at the last corner before the Square"],
			["hide", 4, 27, 2, 1, "sacks halfway down the lane"], ["loose", 2, 23, "a pot on the rail over the lane"], ["loose", 2, 29, "a can on the rail over the lane"],
			["awning", 3, 21, 1, 2, 2, "a cloth by the rail"], ["fish", 1, 26, "on the rail over the cove"], ["loose", 2, 37, "a float on the boat"], ["hide", 5, 38, 2, 1, "a net heap on the sand"], ["loose", 5, 32, "a pot on the last rail"], ["loose", 6, 22, "a pot on the crate"], ["pigeons", 1, 21, "on the rail over the cove"], ["loose", 1, 32, "a tile where the rail turns"], ["loose", 6, 31, "a can by the last corner"], ["loose", 4, 34, "a can on the shed under the rail"], ["fish", 0, 35, "on the shed, over the sand"], ["loose", 0, 18, "a can on the step at the Market end"]]}
