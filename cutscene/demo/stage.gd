extends Node3D
## The stage of the two demo cut-scenes: two valleys of the town from the level data (Road End and the
## Laundry), dressed with the look kit, with the animals, the fish tin and the marks a script can name.
## It is demo code. The game's own town replaces it; only cutscene/world.gd is the contract.

const Look := preload("res://look/look.gd")
const Animal := preload("res://look/animals/animal.gd")
const Cloth := preload("res://look/anim/cloth.gd")
const Flat := preload("res://look/marks/flat.gd")
const TownScript := preload("res://cutscene/demo/level_snapshot/town.gd")
const Loader := preload("res://cutscene/demo/level_snapshot/loader.gd")

# Which animal of the look kit plays each name. The kit has no old cat yet, so the calico plays him here.
const KIND_OF := {"tux": "tux", "kitten": "kitten", "old": "old", "tomcat": "tom", "grey": "grey", "leader": "whippet", "roadleader": "leader",
	"dog1": "terrier", "dog2": "hound", "dog3": "whippet", "shade": "tux", "memory": "leader", "dog4": "terrier", "dog5": "hound", "dog6": "whippet"}

# Named places, in town tiles: x east, y up, z toward the sea. Read off the level data of the two valleys.
const MARKS := {
	"roof": Vector3(87.6, 12, 10.9), "roof_side": Vector3(86.95, 12, 11.45), "roof_west": Vector3(84.7, 12, 10.4), "roof_edge": Vector3(88.4, 12, 12.5),
	"ledge": Vector3(85.5, 10, 12.5), "porch": Vector3(86.2, 8, 15.4), "porch_edge": Vector3(88.3, 8, 17.4),
	"tin": Vector3(86.3, 12, 10.6), "roof_beside": Vector3(83.7, 12, 10.9), "edge_look": Vector3(60.0, 12, 16.0), "hollow": Vector3(87.5, 6, 19.4), "barrel": Vector3(80.5, 8, 14.5),
	"lane": Vector3(89.6, 6, 20.2), "lane_west": Vector3(81.5, 6, 19.6), "barrel_foot": Vector3(80.5, 6, 16.3), "lane_east": Vector3(94.0, 6, 20.0),
	"bend_west": Vector3(82.0, 6, 16.2), "far_west": Vector3(70.5, 6, 16.2), "far_east": Vector3(104.0, 6, 16.0),
	"gutter": Vector3(90.4, 8, 15.2), "stairs": Vector3(97.5, 6, 20.6), "quay": Vector3(88.0, 2, 28.0),
	"leader_post": Vector3(84.5, 2, 28.0),
	"corner": Vector3(15.5, 8, 17.5), "corner_lane": Vector3(17.5, 6, 19.6), "lane_end": Vector3(23.5, 6, 20.0), "lane_end_b": Vector3(21.6, 6, 21.0), "lane_end_c": Vector3(25.2, 6, 19.0), "lane_end_d": Vector3(22.4, 6, 19.2),
	"road_out": Vector3(-6.0, 6, 16.2), "watch_a2": Vector3(30.5, 6, 14.8), "watch_b2": Vector3(42.5, 6, 18.5), "watch_c2": Vector3(54.5, 6, 14.8),
	"road": Vector3(9.0, 6, 16.0), "road_far": Vector3(1.0, 6, 15.6),
	# the three ways out, where the level data has them: the dog on the road, the sea wall above its last awning, the shutter
	"half_mid": Vector3(4.6, 6, 15.8), "half_a": Vector3(6.2, 6, 14.7), "half_b": Vector3(4.8, 6, 17.3), "half_c": Vector3(4.6, 6, 14.6), "look_left": Vector3(88.0, 12, 16.0), "look_right": Vector3(94.0, 12, 9.0), "fall": Vector3(9, 6, 16.4), "fall_side": Vector3(8.9, 6, 17.25), "fall_face": Vector3(9.0, 6, 20.0), "kitten_off": Vector3(7.0, 6, 19.4), "grey_from": Vector3(-3.0, 6, 14.7), "tux_roof": Vector3(87.6, 12, 10.9), "tux_roof_face": Vector3(87.6, 12, 14.9), "kitten_ear": Vector3(87.04, 12, 11.2), "kitten_by": Vector3(87.7, 12, 11.85), "kitten_from": Vector3(86.0, 12, 13.6), "tux_in": Vector3(90.6, 6, 20.3), "tux_stop": Vector3(89.3, 6, 19.0), "tux_old": Vector3(88.25, 6, 19.6), "tux_home": Vector3(89.7, 6, 18.9), "kitten_home": Vector3(89.0, 6, 20.6), "way_road": Vector3(1.0, 6, 15.5), "buried": Vector3(0, -2000, 0), "out_a": Vector3(-6.0, 6, 15.5), "out_b": Vector3(-6.0, 6, 16.8), "out_c": Vector3(-7.0, 6, 14.8), "way_wall": Vector3(236.4, 6.8, 28.5), "way_shutter": Vector3(134, 2.4, 26.3),
	"slip": Vector3(28.5, 0, 24.5), "slip_look": Vector3(36.0, 0, 27.0),
	"near_a": Vector3(5.6, 6, 17.3), "near_b": Vector3(3.8, 6, 17.4), "near_c": Vector3(2.6, 6, 14.7), "grey_stop": Vector3(5.5, 6, 14.9), "pack_a": Vector3(2.0, 6, 16.4), "pack_b": Vector3(-1.5, 6, 16.1), "pack_c": Vector3(-5.0, 6, 16.6),
	"hollow_side": Vector3(88.6, 6, 19.5), "hollow_west": Vector3(84.6, 6, 19.9), "bend_a": Vector3(13.6, 6, 19.8),
	"bend_b": Vector3(23.5, 6, 16.2), "bend_c": Vector3(34.5, 6, 16.2), "bend_d": Vector3(34.5, 6, 20.0), "bend_e": Vector3(46.5, 6, 20.0),
	"bend_f": Vector3(46.5, 6, 16.2), "bend_g": Vector3(58.5, 6, 16.2), "bend_h": Vector3(58.5, 6, 20.0), "bend_i": Vector3(70.5, 6, 19.6),
	"watch_a": Vector3(27.0, 6, 14.8), "watch_b": Vector3(39.0, 6, 18.5), "watch_c": Vector3(51.0, 6, 14.8),
	"away": Vector3(60.0, 6, 20.0), "gone": Vector3(-300.0, -40.0, 16.0),
	# "A month back": the kitten far back at the corner, the gutter above the lane, the three numbers past the town
	"kitten_corner": Vector3(8.3, 6, 17.85), "where_20": Vector3(4.6, 7.35, 15.8), "kitten_gone": Vector3(0.6, 6, 18.2), "mouth": Vector3(9.0, 6, 15.45), "gutter_up": Vector3(8.9, 6.5, 14.6),
	"gutter_on": Vector3(8.1, 6.5, 14.6), "trot_from": Vector3(8.6, 6, 17.8), "gutter_look": Vector3(10.2, 6.5, 14.8),
	"start_tux": Vector3(89.2, 6, 18.5), "start_kitten": Vector3(91.2, 6, 18.9),      # where "a month back" ends and the first day begins
	"by_20": Vector3(6.6, 6, 16.6), "by_9": Vector3(6.6, 6, 16.6), "by_7": Vector3(6.6, 6, 16.6),      # the game puts each at its own way out
	"under_20": Vector3(3.6, 6, 18.2), "num_20": Vector3(4.2, 8.7, 18.2), "num_9": Vector3(4.2, 8.7, 16.4), "num_7": Vector3(4.2, 8.7, 14.7),
	"old_from": Vector3(90.4, 6, 20.3), "kitten_edge": Vector3(87.1, 6, 20.4), "behind_hollow": Vector3(87.5, 9, 15.5),
}
const WALLS: Array[Color] = [Look.WALL, Look.PINK, Look.PAPER, Color("f6d9a8"), Color("cfe6d8")]
const ROCK := Color("b9ab92")

var town: TownScript
var solids: Array[AABB] = []
var actors := {}                   # name -> the look kit's animal
var sun: DirectionalLight3D
var sky: ShaderMaterial
var sea: MeshInstance3D
var game_cam: Camera3D
var dials := {"sun": 0.0, "tin": 0.0, "kitten": 1.0, "dogs": 3.0, "thin": 1.0, "back": 0.0, "shade": 0.0, "signs": 0.0}
var _fish: Array[Node3D] = []
var _fill: MeshInstance3D
var _mats: Array[ShaderMaterial] = []
var _numbers := {}
var _signs: Node3D
var _crate: MeshInstance3D
var _shade: Array[ShaderMaterial] = []
const Ghost := preload("res://look/town/ghost.gd")
const SHADE := preload("res://cutscene/demo/shade.gdshader")


func build() -> void:
	town = TownScript.new()
	town.load_places()
	var made := Look.light(self, "noon")
	sun = made["sun"]
	sun.directional_shadow_max_distance = 110.0
	sky = ((made["world"] as WorldEnvironment).environment.sky.sky_material) as ShaderMaterial
	sea = Look.sea(self, -300.0, 420.0, 14.0, 500.0)
	for b: Dictionary in Loader.boxes(town):
		_box(b)
	_things()
	# the gutter of beat 9. Demo dressing only: the level data has no ledge at this corner
	Look.slab(self, 7.9, 13.0, 6.34, 6.5, 14.0, 15.0, Look.TEAL, {"top": true})
	for n: String in KIND_OF:
		var a: Node3D = Animal.make(KIND_OF[n])
		a.name = n
		add_child(a)
		a.position = MARKS["away"]
		actors[n] = a
	# the kit draws a dog's head over the big fish in its mouth; here the fish is pulled out in front of the head
	var fish = actors["leader"].get("_fish")
	if fish is Node3D:
		fish.position = Vector3(0.08, -0.1, 0.7)
		fish.rotation = Vector3(0.0, 0.0, -0.35)
		fish.scale = Vector3.ONE * 2.0
	# a crate beside the kitten's spot, to measure it against as it shrinks
	_crate = Look.slab(self, 7.35, 7.95, 6.0, 6.68, 17.3, 17.9, Look.WOOD, {"top": true, "pattern": "planks", "size": Vector2(0.25, 0.25)})
	_signs = Node3D.new()                        # under the 9 a piece of sea wall (bricks), under the 7 a shutter (slats)
	add_child(_signs)
	for row in 4:
		var z := 15.75
		for w: float in ([0.5, 0.5, 0.25] if row % 2 == 0 else [0.25, 0.5, 0.5]):
			Look.slab(_signs, 4.0, 4.2, 6.0 + row * 0.33, 6.28 + row * 0.33, z, z + w, Look.WALL, {})
			z += w + 0.07
	for slat in 6:
		Look.slab(_signs, 4.0, 4.1, 6.0 + slat * 0.19, 6.12 + slat * 0.19, 14.25, 15.15, Look.TEAL, {})
	Look.slab(_signs, 4.0, 4.2, 7.15, 7.45, 14.1, 15.3, Look.TEAL, {})      # the box it rolls into
	_pale(_signs, [] as Array[ShaderMaterial])
	_signs.visible = false
	_pale(actors["shade"], _shade)
	_pale(actors["memory"], [] as Array[ShaderMaterial])      # the leader as Tux remembers it: stays pale
	actors["memory"].scale = Vector3.ONE * 0.65    # small enough that its 20 stands clear above it
	game_cam = Look.camera(self, MARKS["roof"])
	game_cam.name = "GameCamera"
	_collect(self)
	for d: String in dials:
		set_dial(d, dials[d])


# ---------- the town ----------

func _box(b: Dictionary) -> void:
	var what: String = b["what"]
	if what == "sea":
		return
	var x0 := float(b["x0"])
	var x1 := float(b["x1"])
	var y0 := float(b["y0"])
	var y1 := float(b["y1"])
	var z0 := float(b["z0"])
	var z1 := float(b["z1"])
	if not b["thin"]:
		solids.append(AABB(Vector3(x0, y0, z0), Vector3(x1 - x0, y1 - y0, z1 - z0)))
	var plain := {"line": 0.0, "edges": 0}
	match what:
		"cliff":
			Look.slab(self, x0, x1, y0, y1, z0, z1, ROCK, {"pattern": "blocks", "size": Vector2(5.0, 2.5), "pattern_ink": 0.1})
		"lane", "gate", "under", "yard", "opening":
			Look.slab(self, x0, x1, y0, y1 - 0.04, z0, z1, Look.BANK, {"pattern": "blocks", "size": Vector2(1.6, 0.8), "pattern_ink": 0.16})
			var top := {"pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.22, "line": 0.0, "edges": 0}
			var colour := Look.STONE
			if what == "yard":
				colour = Look.WOOD
				top = {"pattern": "planks", "size": Vector2(0.3, 2.0), "pattern_ink": 0.4, "line": 0.0, "edges": 0}
			elif what == "opening":
				colour = Look.GLASS
				top = plain
			if what != "under":
				Look.slab(self, x0, x1, y1 - 0.04, y1, z0, z1, colour, top)
		"stairs":
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.STEP)
		"leaf":
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.WOOD_DARK, {"pattern": "planks", "size": Vector2(0.3, 3.0)})
		"house", "tall", "shop":
			_houses(x0, x1, y0, y1, z0, z1)
		"laundry":
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.PAPER, {"top": true})
			Look.slab(self, x0 - 0.03, x1 + 0.03, y1 - 0.9, y1 - 0.3, z0 - 0.03, z1 + 0.03, Look.TEAL, plain)
		"terrace":
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.WALL, {"top": true, "pattern": "blocks", "size": Vector2(1.2, 0.5), "pattern_ink": 0.14})
		"ledge":
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.STONE, {"top": true})
		"shed", "cabin", "boat":
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.WOOD, {"top": true, "pattern": "planks", "size": Vector2(0.35, 4.0), "pattern_ink": 0.35})
		"crate", "fishbox":
			Look.slab(self, x0 + 0.08, x1 - 0.08, y0, y1, z0 + 0.08, z1 - 0.08, Look.WOOD if what == "crate" else Look.SEA_PALE,
				{"top": true, "pattern": "planks", "size": Vector2(0.25, 0.25), "pattern_ink": 0.4})
		"barrel", "bollard", "post", "lamp":
			var wide := 0.84 if what == "barrel" else 0.5
			Look.cyl(self, Vector3(wide, y1 - y0, wide), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Look.WOOD_DARK if what == "barrel" else Look.METAL, {"top": true})
		"chimney":
			Look.slab(self, x0 + 0.1, x1 - 0.1, y0, y1, z0 + 0.1, z1 - 0.1, Look.BRICK, {"top": true, "pattern": "blocks", "size": Vector2(0.5, 0.25), "pattern_ink": 0.3})
		"dryer":
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.STONE, {"top": true})
			for i in int(x1 - x0):                                 # the machines' round doors face the lane
				var at := Vector3(x0 + i + 0.5, y0 + 1.0, z1 + 0.02)
				Look.cyl(self, Vector3(0.78, 0.06, 0.78), at, Look.PAPER, {"rot": Vector3(PI * 0.5, 0, 0)})
				Look.cyl(self, Vector3(0.52, 0.08, 0.52), at + Vector3(0, 0, 0.02), Look.GLASS, {"rot": Vector3(PI * 0.5, 0, 0), "lamp": Look.TEAL})
		"awning":
			var cloth := Cloth.sheet(Vector2(x1 - x0, z1 - z0 + 0.7), Look.PAPER, {"colour2": [Look.TEAL, Look.MARIGOLD, Look.LEAF][int(x0) % 3], "stripes": 6, "sag": 0.1})
			cloth.position = Vector3((x0 + x1) * 0.5, y1 + 0.25, z0)
			cloth.rotation.x = 0.3
			add_child(cloth)
		"line":
			_washing(Vector3(x0, y1, (z0 + z1) * 0.5), Vector3(x1, y1, (z0 + z1) * 0.5))
		_:
			Look.slab(self, x0, x1, y0, y1, z0, z1, Look.WOOD_DARK if b["thin"] else Look.WALL, {"top": true})


# A row of houses: one front every six tiles, each its own colour, with windows on the side that faces the sea.
func _houses(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	var a := x0
	while a < x1:
		var b := minf(x1, floorf(a / 6.0) * 6.0 + 6.0)
		if x1 - b < 2.0:
			b = x1
		var colour: Color = WALLS[posmod(int(a / 6.0) * 3 + int(z0), WALLS.size())]
		Look.slab(self, a, b, y0, y1, z0, z1, colour, {"top": true})
		if b - a >= 2.0 and z1 - z0 >= 2.0:
			Look.slab(self, a + 0.4, b - 0.4, y1, y1 + 0.05, z0 + 0.4, z1 - 0.4, Look.BRICK, {"pattern": "tiles", "size": Vector2(0.7, 0.6), "pattern_ink": 0.3, "line": 0.0, "edges": 0})
		a = b
	var z := int(z1)
	for x in range(int(x0), int(x1)):
		if x % 3 != 1:
			continue
		var front := float(town.top[town.idx(x, z)]) if town.inside(x, z) else -1.0
		if front >= y1 - 1.5:
			continue                                               # something as tall stands in front of this wall
		var floor_y := maxf(y0, front)
		var wy := floor_y + 1.8
		var first := true
		while wy + 0.9 < y1:
			if first and x % 9 == 1 and front >= y0 - 0.01 and front <= y0 + 0.01:
				Look.box(self, Vector3(1.0, 2.0, 0.12), Vector3(x + 0.5, floor_y + 1.0, z1 + 0.02), [Look.TEAL, Look.WOOD_DARK, Look.LEAF_DARK][x % 3])
			else:
				Look.box(self, Vector3(0.95, 1.15, 0.12), Vector3(x + 0.5, wy, z1 + 0.02), Look.GLASS, {"lamp": true})
				Look.box(self, Vector3(1.15, 0.1, 0.24), Vector3(x + 0.5, wy - 0.65, z1 + 0.06), Look.PAPER, {"line": 0.0})
			first = false
			wy += 3.0


func _washing(a: Vector3, b: Vector3) -> void:
	Look.bar(self, a, b, 0.04, Look.INK, {"line": 0.0})
	var n := int(a.distance_to(b) / 1.4)
	for i in n:
		var wash := Cloth.sheet(Vector2(0.9, 0.9 + 0.25 * (i % 3)), [Look.PAPER, Look.TEAL, Look.MARIGOLD, Look.PINK][i % 4], {"hang": true, "wind": 0.08})
		wash.position = a.lerp(b, (i + 0.5) / n)
		add_child(wash)


# What the level data only names: the laundromat's front, the fish tin and the worn hollow.
func _things() -> void:
	# the road out of town goes on past the edge of the map, along the cliff
	Look.slab(self, -60.0, 0.0, -2.0, 5.96, 14.0, 18.0, Look.BANK, {"pattern": "blocks", "size": Vector2(1.6, 0.8), "pattern_ink": 0.16})
	Look.slab(self, -60.0, 0.0, 5.96, 6.0, 14.0, 18.0, Look.STONE, {"pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.22, "line": 0.0, "edges": 0})
	Look.slab(self, -60.0, 0.0, -2.0, 22.0, 4.0, 14.0, ROCK, {"pattern": "blocks", "size": Vector2(5.0, 2.5), "pattern_ink": 0.1})
	solids.append(AABB(Vector3(-60, -2, 4), Vector3(60, 24, 10)))
	solids.append(AABB(Vector3(-60, -2, 14), Vector3(60, 8, 4)))
	for i in 3:                                                    # three round windows over the porch
		var at := Vector3(87.9 + i * 1.1, 10.2, 13.03)
		Look.cyl(self, Vector3(0.9, 0.08, 0.9), at, Look.METAL, {"rot": Vector3(PI * 0.5, 0, 0)})
		Look.cyl(self, Vector3(0.64, 0.1, 0.64), at + Vector3(0, 0, 0.02), Look.GLASS, {"rot": Vector3(PI * 0.5, 0, 0), "lamp": true})
	Look.box(self, Vector3(1.1, 2.1, 0.12), Vector3(89.0, 9.05, 13.03) - Vector3(3.2, 0, 0), Look.TEAL)      # the door
	_washing(Vector3(84.3, 10.3, 16.6), Vector3(90.7, 10.3, 16.6))
	for x: float in [84.3, 90.7]:
		Look.bar(self, Vector3(x, 8.0, 16.6), Vector3(x, 10.4, 16.6), 0.09, Look.INK, {"line": 0.0})
	Look.bar(self, Vector3(236.85, 4.1, 28.5), Vector3(236.85, 6.6, 28.5), 0.09, Look.PAPER, {"line": 0.0})   # from the 9 down to the last awning
	# the hollow worn into the lane in front of the machines
	Look.cyl(self, Vector3(1.9, 0.02, 1.25), MARKS["hollow"] + Vector3(0, 0.005, 0), Look.STONE.darkened(0.1), {"line": 0.0, "edges": 0, "shadow": false})
	Look.cyl(self, Vector3(1.45, 0.02, 0.9), MARKS["hollow"] + Vector3(0, 0.012, 0.03), Look.STONE.darkened(0.2), {"line": 0.0, "edges": 0, "shadow": false})
	# the fish tin on the edge of the porch
	var tin := Node3D.new()
	tin.name = "Tin"
	tin.position = MARKS["tin"]
	add_child(tin)
	Look.cyl(tin, Vector3(0.78, 0.5, 0.78), Vector3(0, 0.25, 0), Look.METAL)
	Look.cyl(tin, Vector3(0.8, 0.22, 0.8), Vector3(0, 0.22, 0), Look.TEAL, {"line": 0.0})
	Look.cyl(tin, Vector3(0.66, 0.02, 0.66), Vector3(0, 0.505, 0), Look.INK, {"line": 0.0, "edges": 0})
	_fill = Look.cyl(tin, Vector3(0.64, 0.02, 0.64), Vector3(0, 0.51, 0), Look.FISH, {"line": 0.0, "edges": 0})
	for i in 5:
		var f: Node3D = Animal.fish(0.5, false)
		f.rotation = Vector3(0.0, i * 1.26, 1.25)
		tin.add_child(f)
		_fish.append(f)


# ---------- the dials ----------

func _collect(n: Node) -> void:
	if n is MeshInstance3D:
		var m := (n as MeshInstance3D).material_override as ShaderMaterial
		while m != null:
			if not _mats.has(m):
				_mats.append(m)
			m = m.next_pass as ShaderMaterial
	for c in n.get_children():
		_collect(c)


func set_dial(dial: String, value: float) -> void:
	dials[dial] = value
	match dial:
		"sun":
			_sun(value)
		"tin":
			_fill.visible = value > 0.02
			_fill.scale = Vector3(0.64, 0.02, 0.64) * Vector3(1, 1, 1)
			for i in _fish.size():
				var up := clampf(value * 1.4 - 0.08 * i, 0.0, 1.0)      # the fish come up one after another
				_fish[i].position = Vector3(cos(i * 1.26) * 0.14, lerpf(0.1, 0.5, up), sin(i * 1.26) * 0.14)
				_fish[i].visible = up > 0.01
		"shade":                                  # the pale shape where Tux lay: held, then gone
			actors["shade"].visible = value > 0.001 and value < 0.97       # parts the kit adds later are not painted
			for m: ShaderMaterial in _shade:
				var own: float = 0.55 if m.get_shader_parameter("grow") == null or m.get_shader_parameter("grow") == 0.0 else 0.4
				m.set_shader_parameter("alpha", own * (1.0 - smoothstep(0.75, 0.97, value)))
		"signs":
			_signs.visible = value > 0.005
			_crate.visible = value <= 0.005          # it would stand in front of the leader's shape
		"kitten":
			(actors["kitten"] as Node3D).scale = Vector3.ONE * lerpf(0.77, 1.4, value)        # half Tux's height a month back, almost his size on the last day
		"dogs":
			for i in 6:
				(actors["dog%d" % (i + 1)] as Node3D).visible = i < roundi(value)
		"thin":
			for i in 6:
				(actors["dog%d" % (i + 1)] as Node3D).scale = Vector3(1.0, 1.0, lerpf(1.3, 0.72, value))


# The sun's angle turns the shadows, and near sunset it warms the light. It never goes dark, so nothing flashes.
func _sun(angle: float) -> void:
	var a := wrapf(angle, -180.0, 180.0)
	var dusk := smoothstep(35.0, 80.0, a) * (1.0 - smoothstep(95.0, 150.0, a))
	var noon: Dictionary = Look.GRADES["noon"]
	var eve: Dictionary = Look.GRADES["dusk"]
	sun.rotation_degrees = Vector3(-lerpf(48.0, 27.0, smoothstep(25.0, 75.0, absf(a))), -34.0 - angle, 0.0)
	var lit := (noon["lit"] as Color).lerp(eve["lit"], dusk)
	var shade := (noon["shade"] as Color).lerp(eve["shade"], dusk)
	for m in _mats:
		m.set_shader_parameter("lit_tint", lit)
		m.set_shader_parameter("shade", shade)
		if m.has_meta("lamp") and not (m.get_meta("lamp") is bool and m.get_meta("lamp") == false):
			var lamp = m.get_meta("lamp")
			m.set_shader_parameter("glow", dusk)
			m.set_shader_parameter("base", (m.get_meta("day") as Color).lerp(lamp if lamp is Color else Look.MARIGOLD, dusk))
	sky.set_shader_parameter("top", (noon["sky_top"] as Color).lerp(eve["sky_top"], dusk))
	sky.set_shader_parameter("low", (noon["sky_low"] as Color).lerp(eve["sky_low"], dusk))
	sky.set_shader_parameter("cloud", Look.PAPER.lerp(Color("ffd9a0"), dusk))
	var water := sea.material_override as ShaderMaterial
	water.set_shader_parameter("colour", (noon["sea"] as Color).lerp(eve["sea"], dusk))
	water.set_shader_parameter("pale", (noon["sea_pale"] as Color).lerp(eve["sea_pale"], dusk))
	water.set_shader_parameter("dark", (noon["sea_dark"] as Color).lerp(eve["sea_dark"], dusk))


# Turns an animal into one pale shape of itself with an ink outline: the kit's see-through ghost, always drawn,
# and the animal's own surfaces drawn as nothing.
func _pale(a: Node3D, into: Array[ShaderMaterial]) -> void:
	var none := Shader.new()
	none.code = "shader_type spatial;\nrender_mode unshaded, depth_draw_never, shadows_disabled;\nvoid fragment() { discard; }\n"
	var nothing := ShaderMaterial.new()
	nothing.shader = none
	Ghost.on(a, Color(0.98, 0.93, 0.8), -1000.0)
	for m: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
		var own := m.material_override as ShaderMaterial
		if own != null and own.shader.resource_path.ends_with("shadow.gdshader"):
			m.layers = 0
			continue
		var ink := (m.material_overlay as ShaderMaterial).next_pass as ShaderMaterial      # past the kit's mark
		m.material_overlay = ink
		m.material_override = nothing
		ink.set_shader_parameter("grow", 4.0)
		ink.render_priority = 11                 # after every fill, so no ink lies under the see-through shape
		(ink.next_pass as ShaderMaterial).render_priority = 10
		(ink.next_pass as ShaderMaterial).set_shader_parameter("colour", Look.PAPER)
		for pass_: ShaderMaterial in [ink, ink.next_pass]:
			pass_.shader = SHADE
			into.append(pass_)
		ink.set_shader_parameter("alpha", 0.4)


func number(key: String, at: Vector3, value: int, pale: float, shown: float) -> void:
	var l: Label3D = _numbers.get(key)
	if l == null:
		l = Flat.text(self, str(value), 0.95, Color.WHITE)
		if l.get_parent() == null:
			add_child(l)
		_numbers[key] = l
		l.alpha_cut = Label3D.ALPHA_CUT_DISABLED
		l.render_priority = 21                   # over the pale leader it belongs to
		l.outline_render_priority = 20
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.text = str(value)
	l.position = at + Vector3(0, lerpf(-0.4, 0.05, shown), 0)
	var tint := Look.MARIGOLD.lerp(Look.PAPER, pale)
	l.modulate = Color(tint, shown * lerpf(1.0, 0.5, pale))
	l.outline_modulate = Color(Look.INK, shown * lerpf(1.0, 0.35, pale))
	l.visible = shown > 0.01
