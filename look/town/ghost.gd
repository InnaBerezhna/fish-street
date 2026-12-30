extends Node
## Shows an animal through any house or wall that hides it from the camera: a flat shape of itself in one colour
## with an ink outline. The house stays solid. Call it once for each animal, after the animal is in the tree:
##     const Ghost := preload("res://look/town/ghost.gd")
##     Ghost.on(tux)                          # teal, the cats' side
##     Ghost.on(dog, Look.CORAL)              # coral, danger

const Look := preload("res://look/look.gd")
const SHADER := preload("res://look/town/ghost.gdshader")
const MARK := preload("res://look/town/ghost_mark.gdshader")

var _soft: Array = []                        # [the torso's own material, a ghost material that copies its bend]


static func on(animal: Node3D, colour := Look.TEAL, margin := 0.6) -> void:
	var sync: Node = new()
	sync.name = "Ghost"
	for m: MeshInstance3D in animal.find_children("*", "MeshInstance3D", true, false):
		var own := m.material_override as ShaderMaterial
		if own != null and own.shader.resource_path.ends_with("shadow.gdshader"):
			continue
		var bend := own != null and own.get_shader_parameter("lat_rest") != null
		var lift: Variant = own.get_shader_parameter("lift") if own != null else null
		var mark := ShaderMaterial.new()            # first the mark, then the ink, then the colour
		mark.shader = MARK
		mark.render_priority = 9
		mark.set_shader_parameter("lift", 0.0 if lift == null else float(lift))
		mark.set_shader_parameter("bend", bend)
		mark.next_pass = _pair(colour, margin, bend)
		for s: ShaderMaterial in [mark.next_pass, mark.next_pass.next_pass]:
			s.set_shader_parameter("lift", 0.0 if lift == null else float(lift))
		m.material_overlay = mark
		if bend:
			for s: ShaderMaterial in [mark, mark.next_pass, mark.next_pass.next_pass]:
				s.set_shader_parameter("lat_rest", own.get_shader_parameter("lat_rest"))
				sync._soft.append([own, s])
	animal.add_child(sync)


# The ink first (all of it, for every part, by its lower priority), then the colour over it: an outline is left.
static func _pair(colour: Color, margin: float, bend: bool) -> ShaderMaterial:
	var ink := ShaderMaterial.new()
	var fill := ShaderMaterial.new()
	for m: ShaderMaterial in [ink, fill]:
		m.shader = SHADER
		m.set_shader_parameter("margin", margin)
		m.set_shader_parameter("bend", bend)
	ink.set_shader_parameter("colour", Look.INK)
	ink.set_shader_parameter("grow", 2.5)
	ink.render_priority = 10
	fill.set_shader_parameter("colour", colour)
	fill.render_priority = 11
	ink.next_pass = fill
	return ink


func _process(_delta: float) -> void:
	for pair: Array in _soft:
		(pair[1] as ShaderMaterial).set_shader_parameter("lat", (pair[0] as ShaderMaterial).get_shader_parameter("lat"))
