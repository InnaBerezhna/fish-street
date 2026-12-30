extends Control
## The goal of the day, always on screen: three words under the days, and a pointer to where it is.
## [ASSUMPTION] The interface note keeps the street bare at rest. The second playtest could not tell what the goal was, so this stays up.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")

const EDGE := 70.0          # how far inside the screen's edge the pointer stays
const LIFT := 2.6           # tiles above the target's feet, when it is in view

var words := ""
var under := ""          # a second line under the goal: what the month asks, and this cat's chance
var cam: Camera3D
var target: Variant = null   # a Node3D, a Vector3, an Array of either (the first is drawn large), or null for no pointer


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_goal(new_words: String, new_target: Variant = null) -> void:
	words = new_words
	target = new_target
	queue_redraw()


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	var town := get_parent()                        # the street display: its left column comes and goes, and a fight clears all but the hearts
	if town.get("_fight") == true:
		return
	if words != "":
		var column: Control = town.fish.get_parent() if "fish" in town else null
		var y := 138.0 if column == null else maxf(138.0, column.position.y + column.size.y + 30.0)
		Style.draw_words(self, Vector2(48, y), words, Style.SMALL, Look.PAPER, 6)
		if under != "":
			Style.draw_words(self, Vector2(48, y + 40.0), under, Style.SMALL, Look.PAPER, 6)
	if target == null or cam == null:
		return
	var all: Array = target if target is Array else [target]
	for k in range(all.size() - 1, -1, -1):         # the first last, so it lies on top
		if not (all[k] is Node3D and not is_instance_valid(all[k])):
			_pointer((all[k].global_position if all[k] is Node3D else all[k]) + Vector3.UP * LIFT, 1.0 if k == 0 else 0.65)


func _pointer(at: Vector3, big: float) -> void:
	var on := cam.unproject_position(at)
	var middle := size * 0.5
	var inside := Rect2(Vector2(EDGE, EDGE), size - Vector2(EDGE, EDGE) * 2.0)
	if cam.is_position_behind(at):
		on = middle - (on - middle)                 # a point behind the camera comes out mirrored
	var seen := inside.has_point(on) and not cam.is_position_behind(at)
	var dir := Vector2.DOWN if seen else (on - middle).normalized()
	if not seen:                                    # slide it along the ray to the edge of the screen
		var reach := minf((inside.size.x * 0.5) / maxf(absf(dir.x), 0.001), (inside.size.y * 0.5) / maxf(absf(dir.y), 0.001))
		on = middle + dir * reach
	var side := dir.orthogonal() * 13.0 * big
	dir *= big
	var tip := on + dir * 16.0
	draw_colored_polygon(PackedVector2Array([tip + dir * 5.0, on - dir * 12.0 + side * 1.35, on - dir * 12.0 - side * 1.35]), Look.INK)
	draw_colored_polygon(PackedVector2Array([tip, on - dir * 8.0 + side, on - dir * 8.0 - side]), Look.MARIGOLD)
