extends RefCounted
## Gallery pages for the foundations: the solids, the palette, the patterns and the sea.

const Look := preload("res://look/look.gd")
const Cloth := preload("res://look/anim/cloth.gd")


static func pages() -> Array:
	return [
		{"name": "base-sky", "build": func(root: Node3D) -> void: Look.slab(root, -60, 60, -1, 0, -40, 30, Look.SAND, {"line": 0.0, "edges": 0}), "cam": {"from": Vector3(0, 1.5, 12), "to": Vector3(0, 6.5, 0)}, "wait": 0.4},
		{"name": "base-solids", "build": _solids, "cam": [Vector3(0, 0, 0), 0.55]},
		{"name": "base-rules", "build": _rules, "cam": [Vector3(0, 0, 0), 0.55]},
		{"name": "base-freeze", "build": _rules, "cam": [Vector3(0, 0, 0), 0.55], "freeze": 1.0},
		{"name": "base-palette", "build": _palette, "cam": [Vector3(0, 0, -1), 0.6]},
	]


static func _ground(root: Node3D, colour := Look.SAND) -> void:
	Look.slab(root, -40, 40, -1, 0, -30, 6, colour, {"line": 0.0, "edges": 0})
	Look.sea(root, -200, 200, 6, 200)


static func _solids(root: Node3D) -> void:
	_ground(root)
	Look.slab(root, -9, 9, 0, 0.02, -2, 3, Look.STONE, {"line": 0.0, "edges": 0, "pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.25})
	Look.box(root, Vector3(2, 2, 2), Vector3(-6, 1, 0), Look.WALL)
	Look.box(root, Vector3(1, 1, 1), Vector3(-4, 0.5, 1), Look.WOOD, {"pattern": "planks", "size": Vector2(0.25, 0.25), "pattern_ink": 0.5})
	Look.box(root, Vector3(1.2, 0.6, 1.2), Vector3(-4, 1.3, 1), Look.WOOD)
	Look.ball(root, Vector3(1.2, 1.2, 1.2), Vector3(-2, 0.6, 0), Look.MARIGOLD)
	Look.ball(root, Vector3(1.6, 0.9, 1.0), Vector3(-0.2, 0.45, 0.5), Look.TUX, {"rim": 1.0})
	Look.cyl(root, Vector3(1.0, 1.4, 1.0), Vector3(2, 0.7, 0), Look.WOOD)
	Look.cone(root, Vector3(1.0, 1.6, 1.0), Vector3(3.6, 0.8, 0), Look.LEAF)
	Look.pill(root, 0.3, 1.6, Vector3(5, 0.8, 0), Look.TEAL)
	Look.prism(root, Vector3(2, 1, 2), Vector3(-6, 2.5, 0), Look.BRICK, {"pattern": "tiles", "size": Vector2(0.5, 0.4)})
	Look.box(root, Vector3(3, 3, 0.4), Vector3(7, 1.5, -1), Look.BANK, {"pattern": "blocks", "size": Vector2(0.9, 0.45), "pattern_ink": 0.35})
	Look.bar(root, Vector3(-8, 0, 2.5), Vector3(-8, 2.5, 2.5), 0.12, Look.INK, {"line": 0.0})
	Look.bar(root, Vector3(-8, 2.4, 2.5), Vector3(-3, 2.0, 2.5), 0.05, Look.INK, {"line": 0.0})
	Look.disc(root, 1.6, Vector3(1.5, 0.03, 2.0), Look.CORAL, 0.5)
	Look.disc(root, 1.0, Vector3(4.5, 0.03, 2.0), Look.MARIGOLD, 0.4, {"edge": 0.0})


static func _palette(root: Node3D) -> void:
	_ground(root, Look.PAPER)
	var names := ["INK", "PAPER", "MARIGOLD", "TEAL", "CORAL", "SAND", "STONE", "STEP", "WALL", "PINK", "BANK", "BRICK", "WOOD", "WOOD_DARK", "LEAF", "LEAF_DARK", "METAL", "GLASS",
		"TUX", "GREY", "KITTEN", "CALICO_ORANGE", "TERRIER", "HOUND", "HOUND_PATCH", "WHIPPET", "WHIPPET_PATCH", "BULLDOG", "BULLDOG_PATCH", "LEADER", "LEADER_DARK", "PIGEON", "CROW", "EAR", "FISH"]
	var consts: Dictionary = (Look as Script).get_script_constant_map()
	for i in names.size():
		var c: Color = consts[names[i]]
		var x := -8.0 + (i % 12) * 1.45
		var z := -4.0 + floorf(i / 12.0) * 2.4
		Look.box(root, Vector3(1.1, 1.1, 1.1), Vector3(x, 0.55, z), c)
		Look.ball(root, Vector3(0.8, 0.8, 0.8), Vector3(x, 1.5, z), c)


## The rules of the look in one picture: cream top edges on what can be stood on, cloth, a house turned see-through.
static func _rules(root: Node3D) -> void:
	_ground(root)
	Look.box(root, Vector3(4, 2, 3), Vector3(-6, 1, -1), Look.WALL, {"top": true})
	Look.box(root, Vector3(3, 4, 3), Vector3(-2.5, 2, -1), Look.PINK, {"top": true})
	Look.box(root, Vector3(1, 1, 1), Vector3(-5, 0.5, 1.5), Look.WOOD, {"top": true, "pattern": "planks", "size": Vector2(0.25, 0.25), "pattern_ink": 0.5})
	Look.cyl(root, Vector3(0.9, 1.1, 0.9), Vector3(-3.5, 0.55, 1.5), Look.WOOD_DARK, {"top": true})
	Look.box(root, Vector3(2, 2, 2), Vector3(0.5, 1, 1), Look.WALL)                                   # no cream edge: not for standing
	var awning := Cloth.sheet(Vector2(3, 1.6), Look.PAPER, {"colour2": Look.LEAF, "stripes": 6, "pin": "top", "sag": 0.12})
	awning.position = Vector3(-2.5, 2.6, 0.5)
	awning.rotation.x = 0.35
	root.add_child(awning)
	Look.bar(root, Vector3(2.5, 0, 2), Vector3(2.5, 2.6, 2), 0.1, Look.INK, {"line": 0.0})
	Look.bar(root, Vector3(6.5, 0, 2), Vector3(6.5, 2.6, 2), 0.1, Look.INK, {"line": 0.0})
	Look.bar(root, Vector3(2.5, 2.5, 2), Vector3(6.5, 2.5, 2), 0.04, Look.INK, {"line": 0.0})
	for i in 3:
		var wash := Cloth.sheet(Vector2(0.9, 1.0 + 0.2 * i), [Look.PAPER, Look.TEAL, Look.MARIGOLD][i], {"hang": true, "wind": 0.08})
		wash.position = Vector3(3.3 + i * 1.2, 2.5, 2)
		root.add_child(wash)
	var mat_ := Cloth.sheet(Vector2(1.6, 1.2), Look.TEAL, {"colour2": Look.PAPER, "stripes": 4, "pin": "edges", "wind": 0.0})
	mat_.position = Vector3(4, 0.04, -1.5)
	root.add_child(mat_)
	Look.box(root, Vector3(0.8, 1.0, 0.1), Vector3(0.5, 1.2, 2.0), Look.GLASS, {"lamp": true})         # a window: dark by day, lit at dusk
	var house := Look.box(root, Vector3(3, 3, 1), Vector3(6, 1.5, 0.5), Look.BRICK)
	Look.set_all(house, "veil", 1.0)
	var friend := Look.ball(root, Vector3(1, 1, 1), Vector3(6, 0.5, -1), Look.TUX, {"rim": 1.0})
	Look.set_all(friend, "keep", 1.0)
