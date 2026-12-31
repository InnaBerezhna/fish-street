extends Control
## The goal of the day, always on screen: three words under the days, and a pointer to where it is. No distance in tiles stands
## by the pointer: in this game a number over a thing is how strong it is.
## [ASSUMPTION] The interface note keeps the street bare at rest. The second playtest could not tell what the goal was, so this stays up.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")

const EDGE := 70.0          # how far inside the screen's edge the pointer stays
const TOP := 130.0          # and under its top edge, where the suns, the fish and the hearts are
const LIFT := 2.6           # tiles above the target's feet, when it is in view
const LOUD := 1.8           # [ASSUMPTION] how much larger the first pointer is drawn: two playtests did not see it
const SHOUT_T := 2.6        # [ASSUMPTION] seconds the one centred line stays

var words := ""
var under := ""          # a second line under the goal: what the month asks, and this cat's chance
var cam: Camera3D
var target: Variant = null   # a Node3D, a Vector3, an Array of either (the first is drawn large), or null for no pointer
var label := ""          # the word on the first pointer: what is there
var also := {}           # a second thing worth going to: {"at": Vector3, "word"}, drawn small
var shout := ""          # one centred line, said once for SHOUT_T seconds
var _shout_left := 0.0
var _taken: Array[Rect2] = []      # where words are drawn in this frame: no pointer's word lies over them


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_goal(new_words: String, new_target: Variant = null, new_label := "") -> void:
	words = new_words
	target = new_target
	label = new_label
	queue_redraw()


func say(line: String) -> void:
	shout = line
	_shout_left = SHOUT_T


func _process(dt: float) -> void:
	_shout_left = maxf(0.0, _shout_left - dt)
	queue_redraw()


func _draw() -> void:
	_taken.clear()
	var town := get_parent()                        # the street display: its left column comes and goes, and a fight clears all but the hearts
	if town.get("_fight") == true:
		return
	if words != "" and _shout_left <= 0.0:          # the centred line says it first: two at once lay over each other
		var column: Control = town.fish.get_parent() if "fish" in town else null
		var y := 138.0 if column == null else maxf(138.0, column.position.y + column.size.y + 30.0)
		var wide := maxf(Style.width(words, Style.BODY), Style.width(under, Style.SMALL))
		if wide + 66.0 > size.x * 0.5 - 120.0:      # a long line goes under the plate of suns, not behind it
			y = maxf(y, 210.0)
		_taken.append(Rect2(30, y - 38, wide + 36, 54 + (40 if under != "" else 0)))
		draw_rect(_taken[0], Color(Look.INK, 0.82))      # the lines read over lit windows
		Style.draw_words(self, Vector2(48, y), words, Style.BODY, Look.MARIGOLD, 6)
		if under != "":
			Style.draw_words(self, Vector2(48, y + 40.0), under, Style.SMALL, Look.PAPER, 6)
	if _shout_left > 0.0 and shout != "":
		var w := Style.width(shout, Style.BIG)
		var at := Vector2((size.x - w) * 0.5, size.y * 0.3)
		Style.draw_plate(self, Rect2(at.x - 40, at.y - 58, w + 80, 84))
		Style.draw_words(self, at, shout, Style.BIG, Look.PAPER)
	if cam != null and not also.is_empty() and _shout_left <= 0.0:
		_pointer(also.at + Vector3.UP * 1.6, 1.0, also.word, Look.PAPER)
	if target == null or cam == null:
		return
	var all: Array = target if target is Array else [target]
	for k in range(all.size() - 1, -1, -1):         # the first last, so it lies on top
		if not (all[k] is Node3D and not is_instance_valid(all[k])):
			var at: Vector3 = all[k].global_position if all[k] is Node3D else all[k]
			_pointer(at + Vector3.UP * LIFT, LOUD if k == 0 else 0.65, label if k == 0 and label != "" and _shout_left <= 0.0 else "")


func _pointer(at: Vector3, big: float, word := "", ink := Look.MARIGOLD) -> void:
	var on := cam.unproject_position(at)
	var middle := size * 0.5
	var inside := Rect2(EDGE, TOP, size.x - EDGE * 2.0, size.y - EDGE - TOP)
	if cam.is_position_behind(at):
		on = middle - (on - middle)                 # a point behind the camera comes out mirrored
	var seen := inside.has_point(on) and not cam.is_position_behind(at)
	var dir := Vector2.DOWN if seen else (on - middle).normalized()
	if not seen:                                    # slide it along the ray to the edge of the screen
		var reach := minf((inside.size.x * 0.5) / maxf(absf(dir.x), 0.001), (middle.y - (TOP if dir.y < 0.0 else EDGE)) / maxf(absf(dir.y), 0.001))
		on = middle + dir * reach
	for other: Rect2 in _taken:                     # nor does an arrow stand on the goal's lines
		if other.grow(20.0).has_point(on):
			on.y = other.end.y + 34.0
	if seen:
		on.y -= 22.0 * big                          # the larger arrow stays clear of the dog's own number
	var side := dir.orthogonal() * 13.0 * big
	dir *= big
	var tip := on + dir * 16.0
	draw_colored_polygon(PackedVector2Array([tip + dir * 5.0, on - dir * 12.0 + side * 1.35, on - dir * 12.0 - side * 1.35]), Look.INK)
	draw_colored_polygon(PackedVector2Array([tip, on - dir * 8.0 + side, on - dir * 8.0 - side]), ink)
	if word != "":                                  # the word sits behind the arrow's tail, and stays whole on the screen
		var w := Style.width(word, Style.BODY)
		var c := on - dir.normalized() * (34.0 * big + (w * 0.5 if absf(dir.x) > absf(dir.y) else 26.0))
		var put := Vector2(clampf(c.x - w * 0.5, 16.0, size.x - w - 16.0), clampf(c.y + 11.0, 44.0, size.y - 16.0))
		for other: Rect2 in _taken:
			if other.intersects(Rect2(put.x, put.y - 32.0, w, 40.0)):
				put.y = other.end.y + 36.0
		_taken.append(Rect2(put.x, put.y - 32.0, w, 40.0))
		Style.draw_words(self, put, word, Style.BODY, ink, 8)
