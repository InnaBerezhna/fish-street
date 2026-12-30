extends MeshInstance3D
## A sheet of cloth: an awning, washing on a line, a pennant, a sail, a mat. It is a grid of 7 by 5 points
## that sags, moves in the wind and dips when something lands on it.
##     const Cloth := preload("res://look/anim/cloth.gd")
##     var awning := Cloth.sheet(Vector2(3, 1.6), Look.PAPER, {"colour2": Look.LEAF, "stripes": 6, "sag": 0.12})
##     awning.bounce()            # a cat landed on it: it dips and springs back
## The sheet's origin is the middle of its fixed edge. It lies flat, `size.x` wide along x and `size.y` deep along +z.
## Turn the node to slope it. With {"hang": true} it hangs straight down from its origin instead.
## Options: "pin" is what is held still: "top" (the edge at the origin), "ends" (both ends in x), "corners",
## "edges" (all four, like a trampoline) or "pole" (the edge at -x, a flag); "sag" and "wind" are in metres;
## "stripes" is a number of bands painted in "colour2".

const Look := preload("res://look/look.gd")
const Spring := preload("res://look/anim/spring.gd")

var _dip := Spring.new(2.4, 0.22)


static func sheet(size: Vector2, colour: Color, o: Dictionary = {}) -> MeshInstance3D:
	var s: MeshInstance3D = new()
	var oo := {"cloth": true, "line": 0.0, "edges": 3}
	oo.merge(o, true)
	if oo.has("stripes"):
		oo["pattern"] = "stripes"
		oo["size"] = Vector2(float(oo["stripes"]), 1.0)
		oo.erase("stripes")
	oo.erase("hang")
	s.mesh = Look._unit("sheet")
	s.material_override = Look.mat(colour, oo)
	s.scale = Vector3(size.x, 1.0, size.y)
	if o.get("hang", false):
		s.rotation.x = PI * 0.5
	s.extra_cull_margin = 1.0
	s.set_process(false)
	return s


## Something landed on the sheet. `strength` 1 is a cat; `at` is where, across and along the sheet, from 0 to 1.
func bounce(strength := 1.0, at := Vector2(0.5, 0.5)) -> void:
	_dip.kick(0.35 * strength)
	set_instance_shader_parameter("dip_at", at)
	set_process(true)


func _process(delta: float) -> void:
	set_instance_shader_parameter("dip", _dip.advance(delta))
	if absf(_dip.value) < 0.002 and absf(_dip.velocity) < 0.02:      # at rest again: stop working
		set_instance_shader_parameter("dip", 0.0)
		set_process(false)
