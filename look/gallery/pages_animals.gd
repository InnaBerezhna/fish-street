extends RefCounted
## Gallery pages for the animals: Tux in full, one close page for every other animal and bird, the fish, and all
## of them in one line at the size they have in the game.

const Look := preload("res://look/look.gd")
const Animal := preload("res://look/animals/animal.gd")
const Bird := preload("res://look/animals/bird.gd")
const Probe := preload("res://look/anim/probe.gd")


static func pages() -> Array:
	return [
		{"name": "tux-studio", "build": _studio.bind("tux"), "cam": {"from": Vector3(0, 0.5, 10.4), "to": Vector3(0, 0.5, 0)}, "fov": 12.0, "paper": true, "wait": 0.6},
		{"name": "tux-faces", "build": _faces.bind("tux"), "cam": {"from": Vector3(0, 0.95, 11.5), "to": Vector3(0, 0.95, 0)}, "fov": 13.5, "paper": true, "wait": 0.7},
		{"name": "tux-poses", "build": _poses.bind("tux"), "cam": {"from": Vector3(0, 0.95, 14.0), "to": Vector3(0, 0.95, 0)}, "fov": 17.0, "paper": true, "wait": 0.8},
		{"name": "no-dots", "build": _street, "cam": [Vector3(-2.0, 0, -1.0), 0.62, 0.35], "wait": 0.8},
		{"name": "tux-living", "build": _living.bind("tux"), "cam": {"from": Vector3(0, 0.95, 14.0), "to": Vector3(0, 0.95, 0)}, "fov": 18.5, "paper": true, "wait": 0.5},
		{"name": "tux-scars", "build": _scars, "cam": {"from": Vector3(0, 0.5, 11.0), "to": Vector3(0, 0.5, 0)}, "fov": 16.0, "paper": true, "wait": 0.6},
		{"name": "tux-town", "build": _on_town.bind("tux"), "cam": [Vector3(0, 0, 0), 1.0], "wait": 0.6},
		{"name": "lineup", "build": _lineup, "cam": [Vector3(0, 0, 0), 1.0], "wait": 0.8},
		{"name": "lineup-freeze", "build": _lineup, "cam": [Vector3(0, 0, 0), 1.0], "wait": 0.8, "freeze": 1.0},
		{"name": "dogs-poses", "build": _dog_poses, "cam": {"from": Vector3(0, 1.3, 43.0), "to": Vector3(0, 1.3, 0)}, "fov": 17.0, "paper": true, "wait": 0.8},
		{"name": "kitten-sizes", "build": _kitten_sizes, "cam": {"from": Vector3(0, 0.5, 10.4), "to": Vector3(0, 0.5, 0)}, "fov": 12.0, "paper": true, "wait": 0.6},
		{"name": "fish-close", "build": _fish, "cam": {"from": Vector3(0, 0.0, 6.0), "to": Vector3(0, 0.0, 0)}, "fov": 12.0, "paper": true, "wait": 0.5},
		{"name": "birds-game", "build": _birds_game, "cam": [Vector3(0, 0, 0), 1.0], "wait": 0.6},
		{"name": "still", "build": _still, "cam": {"from": Vector3(0, 4.2, 9.5), "to": Vector3(0, 0.2, 0)}, "fov": 21.0, "paper": true, "wait": 0.8},
		{"name": "five-cats", "build": _five_cats, "cam": {"from": Vector3(0, 0.55, 12.0), "to": Vector3(0, 0.55, 0)}, "fov": 17.0, "paper": true, "wait": 0.8},
		{"name": "five-cats-game", "build": _five_cats_game, "cam": [Vector3(0, 0, 0), 1.0], "wait": 0.8},
		{"name": "five-dogs", "build": _five_dogs, "cam": {"from": Vector3(0, 0.9, 30.0), "to": Vector3(0, 0.9, 0)}, "fov": 17.0, "paper": true, "wait": 0.8},
		{"name": "five-dogs-game", "build": _five_dogs_game, "cam": [Vector3(0, 0, 0), 1.0], "wait": 0.8},
	] + _close_pages() + _state_pages()


# Every state a dog can show, four to a row, named: the pictures the player's one-glance reading is checked on.
# [label, pose held, lasting state, action held, how far into the action]
const DOG_STATES := [["stand", "", "", "", 0.0], ["walk", "walk", "", "", 0.0], ["sniff", "", "eat", "", 0.0], ["noticed", "", "alert", "", 0.0],
	["chase", "run", "chase", "", 0.0], ["wind-up", "", "", "bite", 0.25], ["bite", "", "", "bite", 0.52], ["bark", "", "", "yowl", 0.5],
	["hurt", "", "", "hurt", 0.4], ["on its back", "", "back", "", 0.0], ["flat", "", "flat", "", 0.0], ["asleep", "", "asleep", "", 0.0]]


# The width and height of one cell of a dog's state page, and how far back the camera stands.
static func _cell(kind: String) -> Vector3:
	var l := _close_layout(kind)
	var w: float = float(Animal.spec_of(kind)["long"]) * 1.5
	var h: float = float(l["tall"]) * 1.3
	return Vector3(w, h, maxf(3.0 * h, 4.0 * w * 9.0 / 16.0) * 1.03 / (2.0 * tan(deg_to_rad(6.0))))


# The cats the player meets, the same way, five to a row.
const CAT_STATES := [["stand", "", "", "", 0.0], ["walk", "walk", "", "", 0.0], ["run", "run", "", "", 0.0], ["sit", "sit", "", "", 0.0], ["sneak", "crouch", "sneak", "", 0.0],
	["jump", "jump", "", "", 0.0], ["pounce", "", "", "pounce", 0.5], ["claw", "", "", "claw", 0.5], ["bat", "", "", "bat", 0.5], ["yowl", "", "", "yowl", 0.5],
	["hurt", "", "", "hurt", 0.4], ["carry", "walk", "", "", 0.0], ["eat", "", "eat", "", 0.0], ["noticed", "", "alert", "", 0.0], ["catnip", "", "catnip", "", 0.0],
	["asleep", "", "asleep", "", 0.0], ["still", "", "still", "", 0.0], ["on its back", "", "back", "", 0.0], ["flat", "", "flat", "", 0.0], ["gives up", "", "giveup", "", 0.0], ["bite", "", "", "bite", 0.5]]
const STATE_CATS := ["tux", "kitten", "tom", "grey", "old"]


static func _state_pages() -> Array:
	var list := []
	for k: String in Animal.DOGS + STATE_CATS:
		var c := _cell(k)
		var cat := STATE_CATS.has(k)
		if cat:                                          # seven to a row, three rows
			c.z = maxf(3.9 * c.y, 8.9 * c.x * 9.0 / 16.0) / (2.0 * tan(deg_to_rad(6.0)))
		else:
			c.z *= 1.28
		list.append({"name": k + "-states", "build": _states.bind(k), "cam": {"from": Vector3(0, c.y * 1.62, c.z), "to": Vector3(0, c.y * 1.62, 0)}, "fov": 12.0, "paper": true, "wait": 0.9})
	return list


static func _states(root: Node3D, kind: String) -> void:
	var c := _cell(kind)
	var cat := STATE_CATS.has(kind)
	var states: Array = CAT_STATES if cat else DOG_STATES
	var cols := 7 if cat else 4
	for i in states.size():
		var e: Array = states[i]
		var at := Vector3((i % cols - (cols - 1) * 0.5) * c.x * 1.25, (2 - i / cols) * c.y * 1.3, 0)
		var a := place(root, kind, at, 0.0, e[1], e[2], e[3], e[4])
		a.shadow_on_ground = 0.0
		if cat and e[2] == "back":                       # rolled over, the head hangs below the feet line
			a.position.y += c.y * 0.22
		if cat and (e[1] == "jump" or e[3] == "pounce"):
			a.position.y += c.y * 0.15
			a.feel.airborne = true
			a.feel.ground_gap = 0.3
		a.feel._physics_process(1.0 / 60.0)
		a.feel.carry = e[0] == "carry"
		a.feel.set_physics_process(false)
		if e[1] != "":
			a.feel.phase = 0.3
			a.feel.speed = 6.0 if e[1] == "run" else 1.5
		var tag := Label3D.new()
		tag.text = e[0]
		tag.font_size = 48
		tag.pixel_size = c.y * 0.0017
		tag.modulate = Look.INK
		tag.outline_size = 0
		tag.position = at + Vector3(0, -c.y * 0.22, 0.5)
		tag.no_depth_test = true                        # a head hanging low (on its back) must not hide the label
		tag.render_priority = 10
		root.add_child(tag)


# One close page for every other animal and bird: side, front and three quarters on, each about 500 pixels tall.
static func _close_pages() -> Array:
	var list := []
	for k: String in Animal.KINDS:
		if k != "tux" and k != "kitten_half" and k != "kitten_grown":      # the kitten's three sizes are one page of their own
			var l := _close_layout(k)
			list.append({"name": k + "-close", "build": _close.bind(k), "cam": {"from": Vector3(0, l["tall"] * 0.5, 10.4 * l["k"]), "to": Vector3(0, l["tall"] * 0.5, 0)}, "fov": 12.0, "paper": true, "wait": 0.6})
	for k: String in Bird.KINDS:
		var size: float = Bird.LOOKS[k]["size"]
		list.append({"name": k + "-close", "build": _bird_close.bind(k), "cam": {"from": Vector3(0, 0.17 * size, 3.6 * size), "to": Vector3(0, 0.17 * size, 0)}, "fov": 12.0, "paper": true, "wait": 0.5})
	return list


# Where the three views of one animal stand so they fill the picture, and how far back the camera goes for them.
static func _close_layout(kind: String) -> Dictionary:
	var sp: Dictionary = Animal.spec_of(kind)
	var mid: Vector2 = sp["mid"]
	var body: Vector3 = sp["body"]
	var neck: Vector2 = sp["neck"]
	var hs: Vector3 = sp["head"]
	var nose := neck.x + hs.x * 0.5 + (float((sp["snout"] as Vector3).x) * 0.8 if sp.has("snout") else 0.0) + float(sp.get("box", 0.0))
	var back := mid.x - body.x * 0.5
	var size := float(sp["long"]) / (nose - back)
	var tall := (neck.y + hs.y * 0.5 + (0.2 if sp["cat"] else 0.1)) * size
	var cx := ((nose + back) * 0.5 - 0.12) * size        # the middle of the side view, tail included
	var w_side := float(sp["long"]) + 0.3 * size
	var w_front := maxf(body.z, hs.z) * size * 1.25
	var w_34 := 0.71 * (w_side + w_front)
	var gap := 0.12 * tall
	var total := w_side + w_front + w_34 + 2.0 * gap
	var x0 := -total * 0.5
	return {"xs": [x0 + w_side * 0.5 - cx, x0 + w_side + gap + w_front * 0.5, x0 + w_side + w_front + 2.0 * gap + w_34 * 0.5 - cx * 0.71],
		"tall": tall, "k": maxf(total / 3.75, tall / 1.02)}


static func _close(root: Node3D, kind: String) -> void:
	var l := _close_layout(kind)
	for i in 3:
		var a := place(root, kind, Vector3(l["xs"][i], 0, 0), [0.0, -PI * 0.5, -PI * 0.25][i], "stand", "", "", 0.6, "calm")
		a.shadow_on_ground = 0.0
		for h: Node3D in a._whiskers:                    # whiskers hide with distance; a close picture of a big animal still shows them
			(h as GeometryInstance3D).visibility_range_end = 0.0


## The kitten at its three sizes beside Tux: the same animal a week, a fortnight and three weeks into the month.
static func _kitten_sizes(root: Node3D) -> void:
	var x := -1.75
	for k: String in ["kitten", "kitten_half", "kitten_grown", "tux"]:
		var long: float = Animal.spec_of(k)["long"]
		var a := place(root, k, Vector3(x + long * 0.55, 0, 0), 0.0, "stand", "", "", 0.6, "calm")
		a.shadow_on_ground = 0.0
		x += long + 0.25


## Each bird at game size on the town ground: perched, taking off, diving (columns), the pigeon, crow and gull (rows).
static func _birds_game(root: Node3D) -> void:
	Look.slab(root, -60, 60, -1, 0, -40, 30, Look.SAND, {"line": 0.0, "edges": 0})
	for i in Bird.KINDS.size():
		Look.box(root, Vector3(9, 0.3, 0.5), Vector3(0, 0.15, -2.0 + i * 1.7), Look.WALL, {"top": true})
		for n in 3:
			var b := Bird.make(Bird.KINDS[i])
			b.position = Vector3(-2.8 + n * 2.8, 0.3 + [0.0, 0.0, 0.5][n], -2.0 + i * 1.7)
			root.add_child(b)
			b.hold(["perch", "startle", "dive"][n], [0.3, 0.1, 0.3][n])


static func _bird_close(root: Node3D, kind: String) -> void:
	var size: float = Bird.LOOKS[kind]["size"]
	for i in 3:
		var b := Bird.make(kind)
		b.position = Vector3((-0.42 + i * 0.4) * size, 0.0, 0)
		b.rotation.y = [0.0, -PI * 0.5, 0.0][i]
		root.add_child(b)
		b._seed = 0.0                                    # the same beat of the wings in every picture
		b.hold("fly" if i == 2 else "perch", 0.231)


static func _fish(root: Node3D) -> void:
	var big := Animal.fish(1.0)
	big.position = Vector3(-0.28, 0.02, 0)
	root.add_child(big)
	var small := Animal.fish(0.4, false)
	small.position = Vector3(0.42, 0.25, 0)
	root.add_child(small)
	var top := Animal.fish(0.4)
	top.position = Vector3(0.42, -0.2, 0)
	top.rotation = Vector3(0.6, 0.5, 0)
	root.add_child(top)


## Every animal at the size it has in the game, on the town's ground: the cats, the birds and the fish in front, the dogs behind.
static func _lineup(root: Node3D) -> void:
	Look.slab(root, -60, 60, -1, 0, -40, 30, Look.SAND, {"line": 0.0, "edges": 0})
	Look.slab(root, -60, 60, 0, 0.02, -3.2, 2.2, Look.STONE, {"line": 0.0, "edges": 0, "pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.25})
	Look.box(root, Vector3(6, 4, 4), Vector3(-9, 2, -7), Look.WALL, {"top": true})
	var x := -7.6
	for k: String in Animal.CATS:
		var long: float = Animal.spec_of(k)["long"]
		place(root, k, Vector3(x + long * 0.5, 0, 1.0), 0.0, "stand", "", "", 0.6, "calm")
		x += long + 0.6
	for k: String in Bird.KINDS:
		var b := Bird.make(k)
		b.position = Vector3(x + 0.2, 0, 1.0)
		root.add_child(b)
		x += 0.75
	var f := Animal.fish(0.62)
	f.position = Vector3(x + 0.5, 0.1, 1.0)
	root.add_child(f)
	x = -7.7
	for k: String in Animal.DOGS:
		var long: float = Animal.spec_of(k)["long"]
		place(root, k, Vector3(x + long * 0.4, 0, -1.6), 0.0, "stand", "", "", 0.6, "calm")
		x += long + 0.95


## The dogs doing what the player reads them by: a run, a walk, a bark, a bite, and one flat on its back.
static func _dog_poses(root: Node3D) -> void:
	var list := [["terrier", "run", "chase", ""], ["hound", "walk", "", ""], ["whippet", "run", "chase", ""], ["bulldog", "", "", "bite"], ["leader", "", "", "yowl"], ["terrier", "", "back", ""], ["hound", "", "asleep", ""]]
	var x := -11.0
	for e: Array in list:
		var long: float = Animal.spec_of(e[0])["long"]
		var a := place(root, e[0], Vector3(x + long * 0.4, 0, 0), 0.0, e[1], e[2], e[3], 0.5)
		a.shadow_on_ground = 0.0
		a.feel._physics_process(1.0 / 60.0)
		a.feel.set_physics_process(false)
		if e[1] == "walk" or e[1] == "run":
			a.feel.phase = 0.3
			a.feel.speed = 6.0 if e[1] == "run" else 1.5
		x += long + 1.0


static func floor_slab(root: Node3D, colour := Look.SAND) -> void:
	Look.slab(root, -60, 60, -1, 0, -40, 30, colour, {"line": 0.0, "edges": 0})


## Puts one animal on the floor, standing still, with a pose, a state, an action or a face held for the picture.
static func place(root: Node3D, kind: String, at: Vector3, heading := 0.0, pose := "", state := "", action := "", t := 0.6, face := "") -> Node3D:
	var body := Node3D.new()
	body.position = at
	root.add_child(body)
	var a := Animal.make(kind)
	body.add_child(a)
	a.feel.ray = Probe.flat(at.y)
	a.feel.settle()
	a.feel.snap_heading(heading)
	a.feel.state = state
	a.feel.pose_override = pose
	a.feel.face_override = face
	if action != "":
		a.feel.hold(action, t)
	return a


## The studio picture of one animal on plain cream: from the side, from the front and three quarters on.
static func _studio(root: Node3D, kind: String) -> void:
	for i in 3:
		var a := place(root, kind, Vector3(-1.25 + i * 1.25, 0, 0), [0.0, -PI * 0.5, -PI * 0.25][i], "stand", "", "", 0.6, "calm")
		a.shadow_on_ground = 0.0


## One animal at the size it has in the game, on the town's ground, standing, walking and running both ways.
static func _on_town(root: Node3D, kind: String) -> void:
	Look.slab(root, -60, 60, -1, 0, -40, 30, Look.SAND, {"line": 0.0, "edges": 0})
	Look.slab(root, -60, 60, 0, 0.02, -3, 1.5, Look.STONE, {"line": 0.0, "edges": 0, "pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.25})
	Look.box(root, Vector3(6, 4, 4), Vector3(-9, 2, -6), Look.WALL, {"top": true})
	Look.box(root, Vector3(1, 1, 1), Vector3(-4.5, 0.5, -1.5), Look.WOOD, {"top": true, "pattern": "planks", "size": Vector2(0.25, 0.25), "pattern_ink": 0.5})
	var poses := ["stand", "walk", "run", "sit", "stand", "run"]
	for i in poses.size():
		var a := place(root, kind, Vector3(-7.5 + i * 3.0, 0, -1.0 + 1.6 * (i % 2)), 0.0 if i < 4 else PI, poses[i], "", "", 0.6, "calm")
		if poses[i] == "walk" or poses[i] == "run":
			a.feel.phase = 0.3
			a.feel.speed = 6.0 if poses[i] == "run" else 1.5


## The eight faces of the sheet's bottom row, on one animal, seen from the front.
static func _faces(root: Node3D, kind: String) -> void:
	var faces := ["calm", "fright", "focus", "blink", "hiss", "hurt", "catnip", "angry"]
	for i in faces.size():
		var a := place(root, kind, Vector3(-1.95 + (i % 4) * 1.3, 1.25 - (i / 4) * 1.25, 0), -PI * 0.5, "stand", "", "", 0.6, faces[i])
		a.shadow_on_ground = 0.0


## The ten poses of the sheet's second row, seen from the side: sit, walk, run, crouch, jump, pounce, lie, bat, carry, yowl.
static func _poses(root: Node3D, kind: String) -> void:
	var list := [["sit"], ["walk"], ["run"], ["crouch", "sneak"], ["jump"], ["", "", "pounce"], ["", "asleep"], ["", "", "bat"], ["walk", "", "", "carry"], ["", "", "yowl"]]
	for i in list.size():
		var e: Array = list[i]
		e.resize(4)
		var pose: String = e[0] if e[0] != null else ""
		var action: String = e[2] if e[2] != null else ""
		var airy: bool = pose == "jump" or action == "pounce"
		var at := Vector3(-2.8 + (i % 5) * 1.4, 1.3 - (i / 5) * 1.3 + (0.3 if airy else 0.0), 0)
		var a := place(root, kind, at, 0.0, pose, e[1] if e[1] != null else "", action, 0.5)
		a.shadow_on_ground = 0.0
		if airy:
			a.feel.airborne = true
			a.feel.ground_gap = 0.3
		a.feel._physics_process(1.0 / 60.0)          # one step picks the pose; then the layer is held still for the picture
		a.feel.set_physics_process(false)
		if pose in ["walk", "run"]:
			a.feel.phase = 0.3
			a.feel.speed = 7.0 if pose == "run" else 1.5
		a.feel.carry = e[3] == "carry"


## A house, a crate and a cat on the street with their shadows: the two flat tones and the clean shadow edge.
static func _street(root: Node3D) -> void:
	Look.slab(root, -60, 60, -1, 0, -40, 30, Look.SAND, {"line": 0.0, "edges": 0})
	Look.slab(root, -60, 60, 0, 0.02, -2.5, 3.0, Look.STONE, {"line": 0.0, "edges": 0, "pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.25})
	Look.box(root, Vector3(6, 3.4, 4), Vector3(-5.5, 1.7, -4.6), Look.WALL, {"pattern": "blocks", "size": Vector2(1.0, 0.5), "pattern_ink": 0.12})
	Look.prism(root, Vector3(4.6, 1.6, 6.6), Vector3(-5.5, 4.2, -4.6), Look.CORAL, {"pattern": "tiles", "size": Vector2(0.5, 0.4), "colour2": Look.BRICK, "rot": Vector3(0, PI * 0.5, 0)})
	Look.box(root, Vector3(1.1, 2.0, 0.12), Vector3(-6.6, 1.0, -2.56), Look.TEAL)
	Look.box(root, Vector3(1.4, 1.1, 0.1), Vector3(-4.2, 1.9, -2.56), Look.GLASS)
	Look.box(root, Vector3(1, 1, 1), Vector3(-1.2, 0.5, -1.2), Look.WOOD, {"top": true, "pattern": "planks", "size": Vector2(0.25, 0.25), "pattern_ink": 0.5})
	Look.cyl(root, Vector3(0.7, 0.9, 0.7), Vector3(0.6, 0.45, -1.6), Look.METAL, {"top": true})
	place(root, "tux", Vector3(-2.6, 0, 0.6), -0.5, "", "", "", 0.6, "calm")
	place(root, "tux", Vector3(-1.2, 1.0, -1.2), 0.4, "sit", "", "", 0.6, "calm")


## The living body in six frames: one animal dropped from a jump's height, stopped at six moments of the same fall.
## Each frame is the real thing: the body is moved step by step, and the feel layer and the animal run on every step.
static func _living(root: Node3D, kind: String) -> void:
	var frames := [["falling", 7], ["brace", 16], ["landing", 21], ["rebound", 31], ["settled", 110], ["blink", 110]]      # steps of 1/60 s into the fall
	Look.box(root, Vector3(8.2, 0.012, 0.02), Vector3(0, -0.006, 0), Look.INK, {"flat": true, "line": 0.0})      # the ground line
	for i in frames.size():
		var x := -3.25 + i * 1.3
		var a := place(root, kind, Vector3(x, 2.2, 0), 0.0)
		a.shadow_on_ground = 0.0
		a.feel.ray = Probe.flat(0.0)
		var body: Node3D = a.get_parent()
		var v := 0.0
		for n: int in frames[i][1]:
			v -= a.feel.gravity / 60.0
			body.position.y = maxf(body.position.y + v / 60.0, 0.0)
			if body.position.y <= 0.0:
				v = 0.0
			a.feel._physics_process(1.0 / 60.0)
			a.feel._process(1.0 / 60.0)
			a._process(1.0 / 60.0)
		if frames[i][0] == "blink":
			a.feel.face_override = "blink"
			for n in 40:
				a.feel._physics_process(1.0 / 60.0)
				a._process(1.0 / 60.0)
		print("living ", frames[i][0], ": squash ", snappedf(a.feel.squash, 0.01), "  pose ", a.feel.pose, "  height ", snappedf(body.position.y, 0.01))
		a.feel.set_physics_process(false)             # hold the moment for the picture
		a.feel.set_process(false)
		a.set_process(false)
		var tag := Label3D.new()
		tag.text = frames[i][0]
		tag.font_size = 48
		tag.pixel_size = 0.004
		tag.modulate = Look.INK
		tag.outline_size = 0
		tag.position = Vector3(x, -0.22, 0)
		root.add_child(tag)


## The four states of Tux's scar: none, a torn ear, a limp, a split claw.
static func _scars(root: Node3D) -> void:
	for i in Animal.SCARS.size():
		var a := place(root, "tux", Vector3(-2.1 + i * 1.4, 0, 0), -PI * 0.42, "", "", "", 0.6, "calm")
		a.shadow_on_ground = 0.0
		a.set_scar(Animal.SCARS[i])


const FIVE_CATS := ["tux", "kitten", "old", "grey", "tom"]


## The five cats side by side: the player must never take one for another.
static func _five_cats(root: Node3D) -> void:
	var x := -3.2
	for k: String in FIVE_CATS:
		var long: float = Animal.spec_of(k)["long"]
		place(root, k, Vector3(x + long * 0.55, 0, 0), -PI * 0.2, "stand", "", "", 0.6, "calm").shadow_on_ground = 0.0
		x += long + 0.4


## The same five at game size, on the sand ground (near row) and on a lavender roof (far row).
static func _five_cats_game(root: Node3D) -> void:
	floor_slab(root)
	Look.slab(root, -7, 7, 0, 0.02, -3.6, -0.8, Color("8a8fbc"), {"line": 0.0, "edges": 0})
	for z: float in [1.2, -2.0]:
		var x := -4.4
		for k: String in FIVE_CATS:
			var long: float = Animal.spec_of(k)["long"]
			place(root, k, Vector3(x + long * 0.5, 0.02 if z < 0.0 else 0.0, z), -PI * 0.2, "stand", "", "", 0.6, "calm")
			x += long + 1.0


## Tux dead (back row) against Tux asleep (front row), side on, three quarters and nearly front: the film must never confuse the two.
static func _still(root: Node3D) -> void:
	for row in 2:
		for i in 3:
			var a := place(root, "tux", Vector3((i - 1) * 2.0, 0, -1.3 + row * 2.3), [0.0, -PI * 0.22, -PI * 0.4][i], "", ["still", "asleep"][row])
			a.shadow_on_ground = 0.0


static func _five_dogs(root: Node3D) -> void:
	var x := -7.5
	for k: String in Animal.DOGS:
		var long: float = Animal.spec_of(k)["long"]
		place(root, k, Vector3(x + long * 0.5, 0, 0), -PI * 0.2, "stand", "", "", 0.6, "calm").shadow_on_ground = 0.0
		x += long + 0.8


static func _five_dogs_game(root: Node3D) -> void:
	floor_slab(root)
	Look.slab(root, -60, 60, 0, 0.02, -1.6, 1.6, Look.STONE, {"line": 0.0, "edges": 0, "pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.25})
	var x := -7.5
	for k: String in Animal.DOGS:
		var long: float = Animal.spec_of(k)["long"]
		place(root, k, Vector3(x + long * 0.5, 0.02, 0.0), -PI * 0.2, "stand", "", "", 0.6, "calm")
		x += long + 0.8
