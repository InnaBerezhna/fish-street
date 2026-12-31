extends RefCounted
## The town as data. Reads the place files, paints them onto one grid and answers questions
## about any tile. Nothing here draws. See docs/README.md for the file format.
##
## Axes: x runs east along the shore, z runs south toward the sea and the camera, y is up.
## One tile is one metre. Tile (x, z) covers x..x+1 and z..z+1.

const M := preload("res://levels/metrics.gd")
const PLACES := ["road_end", "laundry", "fish_market", "harbour_square", "hill_wall"]

# what a tile is
const VOID := 0      # outside every place
const SEA := 1
const LANE := 2      # ground a dog can walk on
const STAIRS := 3    # ground that climbs one tile a tile
const YARD := 4      # ground only a cat reaches (yards, beds, the home yard)
const OPENING := 5   # a hole only a cat fits through (the kind "opening")
const BLOCK := 6     # something solid with a top to stand on
const CLIFF := 7     # sheer rock: nobody stands on it
const GATE := 8      # a gate, door or shutter that wears a weight: a cat passes with enough Push, a dog never

const KINDS := ["cloth", "loose", "hollow", "narrow", "machine", "smell", "wet", "opening"]

## Every type of solid block: [kind, what the player does with it]. "surface" means a plain top.
const BLOCKS := {
	"house": ["surface", "its roof is a road, a perch to drop from and a way onto the lane behind"],
	"tall": ["surface", "a high roof: a lookout floor that only a ladder of ledges reaches"],
	"shed": ["surface", "a low roof: the first step of a ladder"],
	"terrace": ["surface", "a floor two tiles above the lane: a dog cannot climb it, and a cat on it is a 2"],
	"ledge": ["surface", "a step of a ladder: a porch, an outside stair or a window sill"],
	"crate": ["surface", "a way up from the ground, and a perch that makes the cat a 2"],
	"barrel": ["surface", "a way up from the ground"],
	"counter": ["surface", "a stall counter: a perch under cloth and a wall for a charging hound"],
	"chimney": ["surface", "cover from a crow, and one more step up"],
	"tower": ["surface", "the highest tops in town: a lookout"],
	"wall": ["narrow", "a wall top: a tightrope that holds a walking cat and shakes off a running one"],
	"railing": ["narrow", "iron posts and a top rail: a cat jumps onto it and walks it, and the lane behind stays in view"],
	"boat": ["surface", "a deck over the water that catches a bad jump"],
	"cabin": ["surface", "a step up from a deck"],
	"fountain": ["surface", "a rim to stand on in open ground, out of a terrier's reach"],
	"post": ["narrow", "a lamp or a pole: a single high tile, and an end for a wire"],
	"tree": ["surface", "a trunk and a crown: a ladder of branches"],
	"cart": ["surface", "a low top in open ground"],
	"bollard": ["surface", "a stump on the quay: one jump from the ground"],
	"tin": ["wet", "a tin roof: dry it is a roof, after rain the cat slides and can hardly turn"],
	"vending": ["machine", "bat it: it rattles for six seconds and dogs within 12 tiles come to look"],
	"dryer": ["machine", "bat it: it rumbles for six seconds and dogs within 12 tiles come to look"],
	"winch": ["machine", "bat it: the chain runs and dogs within 12 tiles come to look"],
	"bell": ["machine", "bat the rope: every dog within 12 tiles turns to it, and sleepers wake"],
	"fan": ["machine", "bat it: it runs for six seconds, and a jump from its top rises 2 more"],
	"bin": ["smell", "dogs nose at it, and a cat beside it is not smelled"],
	"fishbox": ["smell", "dogs nose at it, and a cat beside it is not smelled"],
	"smoker": ["smell", "the smokehouse: its smell hides a cat in the whole yard around it"],
	"seawall": ["surface", "the sea wall: its top is the way out over the wall, 9 tiles above the last awning"],
	"shop": ["surface", "the fish shop: a roof like any other, with the shutter in its front"],
	"hall": ["surface", "the fish market hall: a roof like any other, with the arcade along its front"],
	"laundry": ["surface", "the laundromat: its roof is home, where every day starts"],
	"lamp": ["surface", "a street lamp with a hood: a single perch two tiles up, in reach of a hound"],
	"mast": ["surface", "a step of the harbour crane: a ladder of twos over the water"],
}

## Every type of thing that is not a solid block: [kind, what the player does with it].
const THINGS := {
	"awning": ["cloth", "a jump timed on landing rises 4.5; dogs under it cannot be landed on"],
	"line": ["cloth", "washing on a line: a bounce across a lane"],
	"balcony": ["surface", "a ledge with room under it"],
	"arcade": ["surface", "the arcade of the fish market: a roof on posts. Cats walk on it, dogs stand under it, and nothing drops through it"],
	"plank": ["surface", "a bridge between two tops"],
	"branch": ["surface", "a step of the tree"],
	"hull": ["hollow", "a boat on trestles: stand on it, or hide under it"],
	"wire": ["narrow", "a tightrope between two tops; one a day is live"],
	"rail": ["narrow", "a rail or a pipe: a tightrope"],
	"hide": ["hollow", "a low cat in here is not seen; a dog within smell still finds it"],
	"loose": ["loose", "bat it off its ledge onto a dog, or along the ground"],
	"tiles": ["wet", "cracked tiles: they give way a third of a second after a step"],
	"puddle": ["wet", "wet ground: the cat keeps its speed and can hardly turn"],
	"pigeons": ["hazard", "a running cat within 2 tiles flushes them and is thrown 2.5; a sneaking cat passes"],
	"crow": ["hazard", "it dives at a cat in the open on this roof; move as it dives or stand by a chimney"],
	"fish": ["pickup", "a small fish: score, and bait"],
	"milk": ["pickup", "gives one heart back"],
	"catnip": ["pickup", "adds 3 to the number for 12 seconds"],
	"lookout": ["view", "stand still for a second: every round within 25 tiles is shown"],
	"dog": ["dog", "a post and a round that a dog may be dealt to"],
	"pack": ["dog", "where one of the pack comes out when the big fish is taken"],
	"leader": ["dog", "where the pack leader can stand"],
	"home": ["goal", "the roof of the laundromat: the day starts here, beside the kitten"],
	"tin": ["goal", "the fish tin: it shows the month, full on the first morning and empty on the last; batted off the ledge it rings in the lane"],
	"sleep": ["bond", "a sleeping place: lie down here with the big fish and the night is this cat's"],
	"cat": ["bond", "where a cat is by day: do its act here and it walks with Tux until dusk"],
	"old": ["bond", "a stop of the old cat's round on the first day: walk it beside him, at his pace"],
	"find": ["build", "where a find can lie: taking it costs a step of light and is loud"],
	"ham": ["build", "where the ham of a section can hang (tag: which one). Eaten, it makes Tux strong enough for the next gate"],
	"way_out": ["goal", "a way out of town on the last day, wearing its number from the first morning"],
	"last": ["dog", "where a dog stands on a way out on the last day"],
	"corner": ["bond", "the corner where the kitten waits on the last day"],
	"cover": ["dog", "where a leader with the trait Under cover stands"],
	"bowl": ["bond", "one of the five places laid on the big tomcat's wall"],
	"kerb": ["guard", "a low lip on the quay: it stops a run into the sea and does not stop a jump"],
	"secret": ["reward", "a prize for a second visit"],
	"beat": ["lesson", "a step of what this place teaches"],
	"mark": ["stage", "a named spot for a cut-scene: an animal stands here, or the camera looks here"],
}
const THIN := ["awning", "line", "balcony", "arcade", "plank", "branch", "hull", "wire", "rail"]   # things with a top to stand on and room below
const ROUNDS := ["dog", "pack", "old", "last"]                                                    # given by a name and a walk
const SPAN := ["line", "plank", "wire", "rail"]                                          # given by their two ends

var w := 0
var d := 0
var cell: PackedByteArray          # what each tile is
var ground: PackedInt32Array       # the height of its ground
var top: PackedInt32Array          # the height of what a cat stands on there
var btype: PackedInt32Array        # for a block: index into bnames
var bnames: PackedStringArray
var place_of: PackedInt32Array     # which place the tile belongs to, -1 for none
var stair_dir: PackedByteArray     # for stairs: 1 n, 2 s, 3 e, 4 w (the way it climbs)
var arch := {}                     # tile of a gate that stands in an arch -> how high the stone over it goes, in tiles above its ground
var thin := {}                     # tile index -> Array of {y, type, id}
var things: Array = []             # every thing: {type, kind, place, x, z, w, d, y, note, ...} in town tiles
var places: Array = []             # {id, name, idea, ox, oz, w, d, open, data}
var errors := PackedStringArray()


func idx(x: int, z: int) -> int:
	return z * w + x


func inside(x: int, z: int) -> bool:
	return x >= 0 and z >= 0 and x < w and z < d


## Loads the whole town, or only the places named.
func load_places(ids: Array = PLACES) -> void:
	var datas: Array = []
	var x1 := 0
	var z1 := 0
	for id: String in ids:
		var s = load("res://levels/places/%s.gd" % id)
		if s == null:
			errors.append("no file for place %s" % id)
			continue
		var data: Dictionary = s.DATA
		datas.append(data)
		x1 = maxi(x1, int(data.origin[0]) + int(data.size[0]))
		z1 = maxi(z1, int(data.origin[1]) + int(data.size[1]))
	var ox := 0
	var oz := 0
	if ids.size() == 1 and not datas.is_empty():   # one place alone sits at 0, 0
		ox = int(datas[0].origin[0])
		oz = int(datas[0].origin[1])
	w = x1 - ox
	d = z1 - oz
	var n := w * d
	cell.resize(n)
	ground.resize(n)
	top.resize(n)
	btype.resize(n)
	place_of.resize(n)
	stair_dir.resize(n)
	place_of.fill(-1)
	for data: Dictionary in datas:
		_paint(data, int(data.origin[0]) - ox, int(data.origin[1]) - oz)


func _paint(data: Dictionary, ox: int, oz: int) -> void:
	var pi := places.size()
	var pw := int(data.size[0])
	var pd := int(data.size[1])
	places.append({"id": data.id, "name": data.name, "idea": data.get("idea", ""), "ox": ox, "oz": oz, "w": pw, "d": pd,
		"open": data.get("open", []), "data": data})
	for z in pd:
		for x in pw:
			var i := idx(ox + x, oz + z)
			if place_of[i] != -1:
				errors.append("%s overlaps another place at %d,%d" % [data.id, ox + x, oz + z])
			place_of[i] = pi
	for row: Array in data.terrain:
		var op: String = row[0]
		var rx := int(row[1])
		var rz := int(row[2])
		var rw := int(row[3])
		var rd := int(row[4])
		if rx < 0 or rz < 0 or rx + rw > pw or rz + rd > pd or rw < 1 or rd < 1:
			errors.append("%s: %s leaves the place" % [data.id, str(row)])
			continue
		for z in range(rz, rz + rd):
			for x in range(rx, rx + rw):
				var i := idx(ox + x, oz + z)
				match op:
					"ground", "yard", "jetty", "opening":
						cell[i] = LANE if op == "ground" else (OPENING if op == "opening" else YARD)
						ground[i] = int(row[5])
						top[i] = ground[i]
					"gate":
						if not is_dog_ground(i):
							errors.append("%s: gate %s must stand on a lane or on stairs at %d,%d" % [data.id, str(row), x, z])
						cell[i] = GATE
						btype[i] = M.GATE.get(int(row[5]), int(row[5]))
						if row.size() > 6:                     # ["gate", x, z, w, d, weight, high]: the stone starts over the leaf, so nobody goes over it
							arch[i] = int(row[6])
					"sea":
						cell[i] = SEA
						ground[i] = -1
						top[i] = -1
					"cliff":
						cell[i] = CLIFF
						ground[i] = int(row[5])
						top[i] = ground[i]
					"stairs":
						var dir: String = row[5]
						var low := int(row[6])
						var k := 0
						match dir:
							"n": k = rz + rd - z
							"s": k = z - rz + 1
							"e": k = x - rx + 1
							"w": k = rx + rw - x
						cell[i] = STAIRS
						ground[i] = low + k
						top[i] = ground[i]
						stair_dir[i] = "nsew".find(dir) + 1
					"block":
						if cell[i] == SEA or cell[i] == VOID or cell[i] == CLIFF:
							errors.append("%s: block %s stands on no ground at %d,%d" % [data.id, str(row), x, z])
						cell[i] = BLOCK
						top[i] = ground[i] + int(row[5])
						btype[i] = _bname(row[6], data.id)
					_:
						errors.append("%s: unknown terrain %s" % [data.id, op])
	for row: Array in data.things:
		_thing(row, data.id, pi, ox, oz)


func _bname(t: String, pid: String) -> int:
	if not BLOCKS.has(t):
		errors.append("%s: unknown block type %s" % [pid, t])
	var k := bnames.find(t)
	if k < 0:
		bnames.append(t)
		k = bnames.size() - 1
	return k


func _thing(row: Array, pid: String, pi: int, ox: int, oz: int) -> void:
	var t: String = row[0]
	if not THINGS.has(t):
		errors.append("%s: unknown thing %s" % [pid, t])
		return
	var th := {"type": t, "kind": THINGS[t][0], "place": pi, "note": "", "id": things.size()}
	if t in ROUNDS:                           # [type, name, how, kinds, [[x, z], ...], note]
		th.name = row[1]
		th.how = row[2]
		th.kinds = row[3]
		var pts: Array = []
		for p: Array in row[4]:
			pts.append(Vector2i(int(p[0]) + ox, int(p[1]) + oz))
		th.round = pts
		th.x = pts[0].x
		th.z = pts[0].y
		th.w = 1
		th.d = 1
		th.note = row[5] if row.size() > 5 else ""
	elif t in SPAN:                           # [type, x0, z0, x1, z1, note]
		var a := Vector2i(int(row[1]) + ox, int(row[2]) + oz)
		var b := Vector2i(int(row[3]) + ox, int(row[4]) + oz)
		if a.x != b.x and a.y != b.y:
			errors.append("%s: %s must run along a row or a column" % [pid, str(row)])
			return
		th.x = mini(a.x, b.x)
		th.z = mini(a.y, b.y)
		th.w = absi(a.x - b.x) + 1
		th.d = absi(a.y - b.y) + 1
		th.y = top[idx(a.x, a.y)]
		if top[idx(b.x, b.y)] != th.y:
			errors.append("%s: %s joins tops of different heights (%d and %d)" % [pid, str(row), th.y, top[idx(b.x, b.y)]])
		th.note = row[5] if row.size() > 5 else ""
		var step := Vector2i(signi(b.x - a.x), signi(b.y - a.y))
		var c := a + step
		while c != b:
			_add_thin(c.x, c.y, th.y, t, th.id)
			c += step
	else:                                     # [type, x, z, w, d, h, note] ; w, d, h and note may be left out
		th.x = int(row[1]) + ox
		th.z = int(row[2]) + oz
		th.w = int(row[3]) if row.size() > 3 and typeof(row[3]) == TYPE_INT else 1
		th.d = int(row[4]) if row.size() > 4 and typeof(row[4]) == TYPE_INT else 1
		var h := int(row[5]) if row.size() > 5 and typeof(row[5]) == TYPE_INT else 0
		th.note = row[row.size() - 1] if typeof(row[row.size() - 1]) == TYPE_STRING else ""
		th.tag = row[row.size() - 2] if row.size() > 4 and typeof(row[row.size() - 2]) == TYPE_STRING else ""   # [type, x, z, ..., tag, note]
		if not inside(th.x, th.z) or not inside(th.x + th.w - 1, th.z + th.d - 1):
			errors.append("%s: %s leaves the town" % [pid, str(row)])
			return
		if t in THIN:
			th.y = ground[idx(th.x, th.z)] + h
			for z in range(th.z, th.z + th.d):
				for x in range(th.x, th.x + th.w):
					_add_thin(x, z, th.y, t, th.id)
		else:
			th.y = top[idx(th.x, th.z)] + h
	things.append(th)


func _add_thin(x: int, z: int, y: int, t: String, id: int) -> void:
	var i := idx(x, z)
	if cell[i] != SEA and y <= top[i]:
		errors.append("%s at %d,%d is inside what stands there (top %d, thing at %d)" % [t, x, z, top[i], y])
	if not thin.has(i):
		thin[i] = []
	thin[i].append({"y": y, "type": t, "id": id})


func block_name(i: int) -> String:
	return bnames[btype[i]] if cell[i] == BLOCK else ""


func is_ground(i: int) -> bool:        # any ground a cat walks on
	return (cell[i] >= LANE and cell[i] <= OPENING) or cell[i] == GATE


func is_dog_ground(i: int) -> bool:
	return cell[i] == LANE or cell[i] == STAIRS


func standable(i: int) -> bool:
	return (cell[i] >= LANE and cell[i] <= BLOCK) or cell[i] == GATE


func gate_weight(i: int) -> int:       # the weight a gate wears, or 0
	return btype[i] if cell[i] == GATE else 0


## How many tiles above its own ground a top is: the cat's number when it stands there.
func number(i: int) -> int:
	return top[i] - ground[i]


func place_at(x: int, z: int) -> int:
	return place_of[idx(x, z)] if inside(x, z) else -1


func things_of(types: Array, pi := -1) -> Array:
	var out: Array = []
	for th: Dictionary in things:
		if th.type in types and (pi < 0 or th.place == pi):
			out.append(th)
	return out


## A text picture of a rectangle of the town, north at the top.
## mode "tops": what stands on each tile as its number above its own ground.
## mode "ground": the height of the ground. mode "things": one letter for each thing.
func ascii(x0: int, z0: int, x1: int, z1: int, mode := "tops") -> PackedStringArray:
	var out := PackedStringArray()
	var marks := {}
	if mode == "things":
		for th: Dictionary in things:
			var ch: String = {"awning": "a", "line": "l", "balcony": "b", "plank": "p", "branch": "r", "hull": "u", "wire": "w", "rail": "i",
				"hide": "h", "loose": "o", "tiles": "t", "puddle": "~", "pigeons": "g", "crow": "c", "fish": "f", "milk": "m", "catnip": "n",
				"lookout": "L", "dog": "D", "pack": "P", "leader": "X", "home": "H", "tin": "T", "sleep": "Z", "cat": "C", "old": "O",
				"mark": "M", "find": "F", "way_out": "W", "last": "E", "corner": "K", "cover": "x", "bowl": "b", "kerb": "_", "secret": "S", "beat": "*"}.get(th.type, "?")
			for z in range(int(th.z), int(th.z) + int(th.d)):
				for x in range(int(th.x), int(th.x) + int(th.w)):
					if th.type != "kerb" or not marks.has(idx(x, z)):
						marks[idx(x, z)] = ch
	var ruler := "    "
	for x in range(x0, x1):
		ruler += str((x - x0) % 10) if (x - x0) % 10 != 0 else str(((x - x0) / 10) % 10)
	out.append(ruler)
	for z in range(z0, z1):
		var line := "%3d " % (z - z0)
		for x in range(x0, x1):
			var i := idx(x, z)
			var ch := " "
			match cell[i]:
				SEA: ch = "~"
				CLIFF: ch = "#"
				VOID: ch = " "
				_:
					if mode == "ground":
						ch = _digit(ground[i])
					elif mode == "things" and marks.has(i):
						ch = marks[i]
					elif cell[i] == LANE: ch = "."
					elif cell[i] == STAIRS: ch = "="
					elif cell[i] == YARD: ch = ","
					elif cell[i] == OPENING: ch = "o"
					elif cell[i] == GATE: ch = "|"
					else: ch = _digit(top[i] - ground[i]) if mode == "tops" else "+"
			line += ch
		out.append(line)
	return out


func _digit(v: int) -> String:
	if v < 0:
		return "-"
	return "0123456789abcdefghijklmnopqrstuvwxyz"[mini(v, 35)]
