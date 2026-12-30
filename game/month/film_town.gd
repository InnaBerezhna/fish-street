extends "res://sampler/film_stage.gd"
## The film's own animals, light and small props, set up in the town the game already stands in.
## The sampler's stage draws a second town; this one is handed `live` and `drawn` before build().

var drawn: Node3D                  # dressed.node: its materials follow the film's sun


func build() -> void:
	super()
	_collect(drawn)
	set_dial("sun", dials.sun)


## As in film_stage.gd, without the town: the hollow and the fish tin, which the level data only names.
func _things() -> void:
	for b: Dictionary in Levels.boxes(live):
		if not b.thin and b.what != "sea":
			solids.append(AABB(Vector3(b.x0, b.y0, b.z0), Vector3(b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0)))
	var plain := {"line": 0.0, "edges": 0, "shadow": false}
	var hollow: Vector3 = spot("hollow")
	Look.cyl(self, Vector3(1.9, 0.02, 1.25), hollow + Vector3(0, 0.005, 0), Look.STONE.darkened(0.1), plain)
	Look.cyl(self, Vector3(1.45, 0.02, 0.9), hollow + Vector3(0, 0.012, 0.03), Look.STONE.darkened(0.2), plain)
	var tin := Node3D.new()
	tin.position = spot("tin")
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
