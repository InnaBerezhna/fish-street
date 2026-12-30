extends RefCounted
## Gallery pages for the ten loose things drawn as stacks of slices: close, in a street with Tux, and at dusk.

const Look := preload("res://look/look.gd")
const Stack := preload("res://look/stack/stack.gd")
const Town := preload("res://look/town/kit.gd")
const Animals := preload("res://look/gallery/pages_animals.gd")


static func pages() -> Array:
	return [
		{"name": "stack-close", "build": _close, "cam": [Vector3(0, -0.6, 0), 0.34], "wait": 0.8},
		{"name": "stack-street", "build": _street, "cam": [Vector3(0, 0, 0), 1.0], "wait": 0.8},
		{"name": "stack-dusk", "build": _street, "cam": [Vector3(0, 0, 0), 0.6], "grade": "dusk", "wait": 0.8},
	]


static func _put(root: Node3D, kind: String, at: Vector3, heading := 0.0) -> void:
	var s := Stack.make(kind)
	s.position = at
	s.heading = heading
	root.add_child(s)


## All ten in two rows, at their real sizes beside each other, each with its name.
static func _close(root: Node3D) -> void:
	Look.slab(root, -40, 40, -1, 0, -30, 30, Look.SAND, {"line": 0.0, "edges": 0})
	var rows := [
		[["lamp", -4.0, -0.5], ["washer", -2.1, 0.4], ["boat", 0.2, 1.1], ["barrel", 2.3, 0.0], ["crate", 4.0, 0.5]],
		[["pot", -3.6, 0.0], ["bell", -1.8, 0.0], ["big_fish", 0.2, 1.1], ["fish", 2.1, 0.9], ["tin", 3.6, 0.3]],
	]
	for r in rows.size():
		var z := -1.2 + r * 2.4
		for e: Array in rows[r]:
			_put(root, e[0], Vector3(e[1], 0, z), e[2])
			var tag := Label3D.new()
			tag.text = String(e[0]).replace("_", " ")
			tag.font_size = 48
			tag.pixel_size = 0.004
			tag.modulate = Look.INK
			tag.outline_size = 0
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.position = Vector3(e[1], 0.08, z + 1.0)
			root.add_child(tag)


## The ten where a street would have them, with a house behind and Tux among them, at the size they have in the game.
static func _street(root: Node3D) -> void:
	Look.slab(root, -60, 60, -1, 0, -40, 30, Look.SAND, {"line": 0.0, "edges": 0})
	Look.slab(root, -60, 60, 0, 0.02, -3.0, 4.0, Look.STONE, {"line": 0.0, "edges": 0, "pattern": "paving", "size": Vector2(1.6, 1.0), "pattern_ink": 0.25})
	var house: Node3D = Town.house(5, 4, 5, 7)
	house.position = Vector3(-8.5, 0, -8.5)
	root.add_child(house)
	for e: Array in [["lamp", -3.4, -2.2, 0.0], ["washer", -5.2, -1.6, 0.4], ["crate", -2.2, -0.9, 0.3], ["barrel", 3.0, -1.8, 0.0],
			["boat", 6.6, 0.4, 1.2], ["bell", 4.6, -1.0, 0.0], ["pot", -3.8, 1.2, 0.0], ["tin", 1.4, 1.4, 0.3],
			["fish", 2.6, 2.2, 0.9], ["big_fish", -1.6, 2.4, 1.9]]:
		_put(root, e[0], Vector3(e[1], 0.02, e[2]), e[3])
	Animals.place(root, "tux", Vector3(0, 0.02, 0.8), -0.4, "stand", "", "", 0.6, "calm")
