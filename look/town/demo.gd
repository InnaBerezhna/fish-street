extends RefCounted
## A made-up strip of level data that holds every playable piece side by side, for pictures and for the self-test.
## It goes through the same dresser as a real place. No place in the game uses it.

const TownScript := preload("res://levels/town.gd")

const DATA := {"id": "demo", "name": "demo", "size": [26, 16], "open": [],
	"terrain": [
		["ground", 0, 0, 26, 12, 0], ["sea", 0, 12, 26, 4],
		["block", 1, 3, 4, 3, 4, "house"], ["block", 9, 3, 4, 3, 4, "tin"], ["block", 17, 3, 4, 3, 4, "house"],
		["block", 2, 3, 1, 1, 6, "chimney"], ["block", 17, 4, 1, 1, 6, "wall"], ["block", 19, 4, 2, 1, 6, "wall"], ["block", 15, 9, 1, 1, 2, "lamp"],
		["jetty", 4, 12, 2, 4, 0], ["jetty", 9, 13, 5, 2, 0], ["block", 9, 13, 5, 2, 2, "boat"],
	],
	"things": [
		["plank", 4, 4, 9, 4, "a plank between two roofs"],
		["wire", 12, 4, 17, 4, "a wire between two roofs"],
		["balcony", 13, 7, 3, 1, 2, "a balcony"], ["balcony", 17, 7, 3, 1, 2, "a lean-to of boards"], ["balcony", 21, 7, 3, 1, 2, "a balcony"],
		["tiles", 18, 3, 1, 3, "a cracked strip"],
	]}


static func town() -> TownScript:
	var t := TownScript.new()
	t.w = DATA["size"][0]
	t.d = DATA["size"][1]
	var n := t.w * t.d
	for a: String in ["cell", "ground", "top", "btype", "place_of", "stair_dir"]:
		var arr = t.get(a)
		arr.resize(n)
		if a == "place_of":
			arr.fill(-1)
		t.set(a, arr)
	t._paint(DATA, 0, 0)
	return t
