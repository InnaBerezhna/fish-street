extends RefCounted
## The shared style of everything flat on the screen: two faces, slanted ink plates with a hard teal block
## behind them, the names of the buttons and the small drawn signs (heart, fish, sun, paw, claw marks).
##     const Style := preload("res://look/ui/style.gd")
##     Style.setup(get_viewport())          # once: smooth edges on the drawn shapes
## The design size is 1920 by 1080. The project scales it with the "canvas_items" mode and the "expand" aspect.
## Nothing here uses a picture or a font file, and nothing is filled with dots or a fine pattern.

const Look := preload("res://look/look.gd")

const SKEW := 0.28            # every panel leans the same way
const SMALL := 28             # the smallest text that carries play: 18 pixels and more on a 720p screen
const BODY := 32
const BIG := 48
const HUGE := 128
const DROP := Vector2(7, 7)   # how far the teal block sits behind a plate
const GREY := Color("a3a9c6") # fear, blanks, what cannot be used: always with a shape or a word as well
const DIM := Color("31365a")  # the plate of a chip that cannot be used (grey words on it still read at 5 to 1)

# The name of every action's button: [controller, keyboard]. The table is the one in the interface note.
const NAMES := {
	"pounce": ["A", "Space"], "claw": ["X", "J"], "bat": ["Y", "K"], "yowl": ["B", "L"],
	"sneak": ["LB", "Shift"], "tag": ["LB", "Q"], "end": ["RB", "E"], "pile": ["LB+RB", "Enter"],
	"bait": ["RT", "F"], "tap": ["RS", "T"], "pause": ["Start", "Esc"], "again": ["Back", "R"],
	"accept": ["A", "Enter"], "back": ["B", "Esc"], "look": ["LT", "Tab"],
}

static var pad := false       # true while the last input came from a controller (see device.gd)
static var _font: Font
static var _text: Font


## Smooth edges for everything the interface draws. Call it once on the game's viewport.
static func setup(vp: Viewport) -> void:
	vp.msaa_2d = Viewport.MSAA_8X


## The name of an action's button on the device that was used last: "A" or "Space".
static func button(action: String) -> String:
	return NAMES[action][0 if pad else 1]


## The display face: heavy and leaning, for numbers, moves and titles. It is a face from the machine, slanted
## here, so no font file is needed. A machine that has none of these falls back to Godot's own font.
static func font() -> Font:
	if _font == null:
		var sys := SystemFont.new()
		sys.font_names = PackedStringArray(["Arial Black", "Avenir Next Heavy", "Impact", "Verdana", "DejaVu Sans"])
		sys.font_weight = 900
		var f := FontVariation.new()
		f.base_font = sys
		f.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(0.2, 1.0), Vector2.ZERO)
		f.spacing_glyph = -1
		_font = f
	return _font


## The reading face: bold and upright, for whole sentences (a receipt, a cat's words, a hint).
static func text_font() -> Font:
	if _text == null:
		var sys := SystemFont.new()
		sys.font_names = PackedStringArray(["Avenir Next", "Helvetica Neue", "Arial", "Verdana", "DejaVu Sans"])
		sys.font_weight = 700
		_text = sys
	return _text


## A line of text in the display face with an ink outline, so it reads on any ground.
static func label(words: String, size := BODY, colour := Look.PAPER, outline := Look.INK) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", outline)
	l.add_theme_constant_override("outline_size", maxi(4, size / 6))
	return l


## A line or a paragraph in the reading face, with no outline: for text that sits on a plate.
static func text(words: String, size := SMALL, colour := Look.PAPER) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_font_override("font", text_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	return l


## A slanted flat plate with its hard block behind it, as a style box for any panel or button.
## `drop` is the colour of the block: teal for the game's own panels, clear for none.
static func plate(colour := Look.INK, border := Look.MARIGOLD, border_px := 4, drop := Look.TEAL, skew := SKEW, offset := DROP) -> StyleBox:
	var p := Plate.new()
	p.offset = offset
	for sb: StyleBoxFlat in [p.face, p.block]:
		sb.skew = Vector2(skew, 0.0)
		sb.set_corner_radius_all(5)
		sb.anti_aliasing = true
	p.face.bg_color = colour
	p.face.border_color = border
	p.face.set_border_width_all(border_px)
	p.block.bg_color = drop
	p.set_content_margin_all(16)
	p.content_margin_left = 34
	p.content_margin_right = 34
	return p


## Draws a plate straight onto a control, inside `rect`.
static func draw_plate(ci: CanvasItem, rect: Rect2, colour := Look.INK, border := Look.MARIGOLD, border_px := 4, drop := Look.TEAL, skew := SKEW, offset := DROP) -> void:
	plate(colour, border, border_px, drop, skew, offset).draw(ci.get_canvas_item(), rect)


## Draws words with an ink outline and, with `drop`, the teal block behind them. `at` is the left end of the baseline.
static func draw_words(ci: CanvasItem, at: Vector2, words: String, size: int, colour: Color, outline := 0, drop := Vector2.ZERO, f: Font = null, ink := Look.INK) -> void:
	if f == null:
		f = font()
	if outline > 0:
		if drop != Vector2.ZERO:
			ci.draw_string_outline(f, at + drop, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Look.TEAL)
			ci.draw_string(f, at + drop, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Look.TEAL)
		ci.draw_string_outline(f, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, ink)
	ci.draw_string(f, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


## How wide words are in a face at a size.
static func width(words: String, size: int, f: Font = null) -> float:
	return (font() if f == null else f).get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


# On a controller no button wears a letter or a maker's sign: the four face buttons are a diamond of four dots with
# the one to press filled, shoulders and triggers a pair of bars with one filled, a stick a ring with a dot.
const FACE_DOTS := {"A": Vector2(0, 1), "B": Vector2(1, 0), "X": Vector2(-1, 0), "Y": Vector2(0, -1)}
const PAD_KINDS := {"A": "diamond", "B": "diamond", "X": "diamond", "Y": "diamond", "LB": "bar", "RB": "bar", "LB+RB": "bar",
	"LT": "trigger", "RT": "trigger", "stick": "stick", "RS": "stick", "Start": "menu", "Back": "view"}

static var drawn: Variant = null      # a test sets an Array here to collect the kind of every badge drawn


## What a button is drawn as now: "cap" for a keycap, or one of the pad's shapes.
static func glyph(button_name: String) -> String:
	return PAD_KINDS.get(button_name, "cap") if pad else "cap"


## How wide the badge of a button is.
static func badge_width(button_name: String, high := 44.0) -> float:
	match glyph(button_name):
		"cap":
			return high if button_name.length() == 1 else width(button_name, maxi(27, int(high * 0.5))) + high * 0.6
		"diamond", "stick":
			return high
	return high * 1.4


## Draws the badge of a button: a cream keycap for a key, an ink chip with a cream shape for a pad button.
## `at` is the middle of its left edge. Returns its width.
static func draw_badge(ci: CanvasItem, at: Vector2, button_name: String, high := 44.0, alpha := 1.0) -> float:
	var kind := glyph(button_name)
	var w := badge_width(button_name, high)
	var ink := Color(Look.INK, alpha)
	var cream := Color(Look.PAPER, alpha)
	var lit := Color(Look.MARIGOLD, alpha)
	if drawn != null:
		(drawn as Array).append(kind)
	var box := StyleBoxFlat.new()
	box.anti_aliasing = true
	box.set_corner_radius_all(9)
	if kind == "cap":
		box.bg_color = cream
		box.border_color = ink
		box.set_border_width_all(3)
		box.border_width_bottom = 7                       # the lip of a key
		box.draw(ci.get_canvas_item(), Rect2(at - Vector2(0, high * 0.5), Vector2(w, high)))
		var size := maxi(27, int(high * (0.58 if button_name.length() == 1 else 0.5)))
		var f := font()
		ci.draw_string(f, at + Vector2((w - width(button_name, size)) * 0.5 - 1.0, f.get_ascent(size) * 0.36 - 2.0), button_name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)
		return w
	box.bg_color = ink
	box.border_color = cream
	box.set_border_width_all(2)
	box.set_corner_radius_all(int(high * 0.5))
	box.draw(ci.get_canvas_item(), Rect2(at - Vector2(0, high * 0.5), Vector2(w, high)))
	var c := at + Vector2(w * 0.5, 0)
	match kind:
		"diamond":
			for key: String in FACE_DOTS:
				var p := c + (FACE_DOTS[key] as Vector2) * high * 0.26
				if key == button_name:
					ci.draw_circle(p, high * 0.15, lit)
				else:
					ci.draw_circle(p, high * 0.07, cream)
		"bar", "trigger":                                  # left and right; a trigger's bars are taller
			var bar := Vector2(high * 0.42, high * (0.2 if kind == "bar" else 0.52))
			for side in [-1.0, 1.0]:
				var r := Rect2(c + Vector2(side * high * 0.3, 0) - bar * 0.5, bar)
				if button_name == "LB+RB" or button_name.begins_with("L") == (side < 0.0):
					ci.draw_rect(r, lit)
				else:
					ci.draw_rect(r, cream, false, 2.0)
		"stick":
			ci.draw_arc(c, high * 0.3, 0.0, TAU, 24, cream, 2.5, true)
			ci.draw_circle(c, high * 0.13, lit)
			if button_name == "RS":                       # pressed in: a second ring
				ci.draw_arc(c, high * 0.2, 0.0, TAU, 24, lit, 2.0, true)
		"menu":
			for i in 3:
				ci.draw_rect(Rect2(c + Vector2(-high * 0.28, (i - 1) * high * 0.2 - 2.0), Vector2(high * 0.56, 4)), cream)
		"view":
			for o in [-0.1, 0.1]:
				ci.draw_rect(Rect2(c + Vector2(-high * 0.24, -high * 0.2) + Vector2(high, high) * o, Vector2(high * 0.44, high * 0.34)), cream, false, 2.0)
	return w


# ---------- the small drawn signs ----------

static func _heart_points(c: Vector2, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 40:
		var t := TAU * i / 40.0
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		out.append(c + Vector2(x, y - 2.0) * s / 32.0)
	return out


## A heart `s` pixels wide. `state`: "full" marigold, "lost" hollow ink, "fear" grey, smaller and struck through.
static func draw_heart(ci: CanvasItem, c: Vector2, s: float, state := "full") -> void:
	var line := s * 0.11
	if state == "fear":
		s *= 0.86
	var pts := _heart_points(c, s)
	var closed := pts.duplicate()
	closed.append(pts[0])
	var edge: Color = Look.MARIGOLD if state == "lost" else Look.INK
	var fill: Color = {"full": Look.MARIGOLD, "lost": Look.INK, "fear": GREY}[state]
	ci.draw_colored_polygon(pts, fill)
	ci.draw_polyline(closed, edge, line, true)
	if state == "full":
		ci.draw_arc(c + Vector2(-s * 0.2, -s * 0.12), s * 0.13, PI * 1.05, PI * 1.6, 8, Look.PAPER, s * 0.07, true)
	elif state == "fear":
		ci.draw_line(c + Vector2(-s * 0.36, s * 0.3), c + Vector2(s * 0.36, -s * 0.34), Look.INK, line * 1.2, true)


## A fish `long` pixels from nose to tail, its nose to the right. Filled when `on`; a hollow grey outline when
## not (the big fish that is not carried yet). It is drawn to sit on an ink plate.
static func draw_fish(ci: CanvasItem, c: Vector2, long: float, on := true, fill := Look.FISH) -> void:
	var nose := c + Vector2(long * 0.5, 0)
	var joint := c + Vector2(-long * 0.24, 0)
	var high := long * 0.21
	var body := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		body.append(nose.lerp(joint, t) + Vector2(0, -sin(PI * pow(t, 0.8)) * high))
	for i in 17:
		var t := 1.0 - i / 16.0
		body.append(nose.lerp(joint, t) + Vector2(0, sin(PI * pow(t, 0.8)) * high * 0.9))
	var tail := PackedVector2Array([joint + Vector2(long * 0.06, 0), c + Vector2(-long * 0.5, -long * 0.2), c + Vector2(-long * 0.4, 0), c + Vector2(-long * 0.5, long * 0.2)])
	var line := maxf(2.5, long * 0.045)
	if on:
		ci.draw_colored_polygon(tail, fill)
		ci.draw_colored_polygon(body, fill)
		ci.draw_circle(c + Vector2(long * 0.3, -long * 0.045), long * 0.04, Look.INK)
		ci.draw_arc(c + Vector2(long * 0.04, 0), long * 0.17, -0.85, 0.85, 10, Look.INK, line, true)
	else:
		for shape: PackedVector2Array in [tail, body]:
			var closed := shape.duplicate()
			closed.append(shape[0])
			ci.draw_polyline(closed, GREY, line, true)
		ci.draw_circle(c + Vector2(long * 0.3, -long * 0.045), long * 0.035, GREY)


## A step of the day's light: a sun with rays while it is left, a plain hollow ring once it is spent.
static func draw_sun(ci: CanvasItem, c: Vector2, r: float, left := true) -> void:
	if left:
		for i in 8:
			var d := Vector2.from_angle(TAU * i / 8.0)
			ci.draw_line(c + d * r * 0.72, c + d * r, Look.MARIGOLD, r * 0.2, true)
		ci.draw_circle(c, r * 0.56, Look.INK)
		ci.draw_circle(c, r * 0.47, Look.MARIGOLD)
	else:
		ci.draw_arc(c, r * 0.5, 0.0, TAU, 32, GREY, r * 0.13, true)


## The moon of dusk: every step of light is spent.
static func draw_moon(ci: CanvasItem, c: Vector2, r: float) -> void:
	ci.draw_circle(c, r, Look.PAPER)
	ci.draw_circle(c + Vector2(r * 0.42, -r * 0.2), r * 0.86, Look.INK)


## A paw print `s` pixels wide.
static func draw_paw(ci: CanvasItem, c: Vector2, s: float, colour := Look.MARIGOLD) -> void:
	var pad_points := PackedVector2Array()
	for i in 20:
		var t := TAU * i / 20.0
		pad_points.append(c + Vector2(cos(t) * s * 0.3, s * 0.16 + sin(t) * s * 0.22))
	ci.draw_colored_polygon(pad_points, colour)
	for i in 4:
		var a := -PI * 0.5 + (i - 1.5) * 0.52
		ci.draw_circle(c + Vector2(cos(a), sin(a)) * s * 0.4 + Vector2(0, s * 0.12), s * 0.115, colour)


## Three claw slashes inside `rect`, leaning with the plates: the game's own motif.
static func draw_slashes(ci: CanvasItem, rect: Rect2, colour := Look.MARIGOLD) -> void:
	for i in 3:
		var x := rect.position.x + rect.size.x * (0.2 + 0.3 * i)
		var lean := rect.size.y * 0.42
		var w := rect.size.x * 0.085
		var top := Vector2(x + lean * 0.5, rect.position.y)
		var low := Vector2(x - lean * 0.5, rect.end.y)
		var mid := (top + low) * 0.5
		ci.draw_colored_polygon(PackedVector2Array([top, mid + Vector2(w, 0), low, mid - Vector2(w, 0)]), colour)


## The small picture of a fight move, `s` pixels wide: a drop onto the ground for Pounce, the three slashes for
## Claw, a thing sent flying for Bat, a cry spreading for Yowl.
static func draw_move(ci: CanvasItem, c: Vector2, s: float, move: String, colour := Look.MARIGOLD) -> void:
	match move:
		"pounce":
			ci.draw_rect(Rect2(c + Vector2(-s * 0.11, -s * 0.5), Vector2(s * 0.22, s * 0.5)), colour)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.36, -s * 0.06), c + Vector2(s * 0.36, -s * 0.06), c + Vector2(0, s * 0.32)]), colour)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.44, s * 0.38), Vector2(s * 0.88, s * 0.12)), colour)
		"claw":
			draw_slashes(ci, Rect2(c - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), colour)
		"bat":
			ci.draw_circle(c + Vector2(s * 0.22, 0), s * 0.27, colour)
			for i in 3:
				var y := (i - 1) * s * 0.24
				ci.draw_rect(Rect2(c + Vector2(-s * 0.5 + absf(i - 1) * s * 0.1, y - s * 0.05), Vector2(s * 0.34, s * 0.1)), colour)
		"yowl":
			ci.draw_circle(c + Vector2(-s * 0.38, 0), s * 0.12, colour)
			for i in 3:
				ci.draw_arc(c + Vector2(-s * 0.38, 0), s * (0.34 + i * 0.24), -0.7, 0.7, 12, colour, s * 0.1, true)


## A five-pointed star `r` pixels from middle to tip: a weak point.
static func draw_star(ci: CanvasItem, c: Vector2, r: float, colour := Look.MARIGOLD) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + PI * i / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.46))
	ci.draw_colored_polygon(pts, colour)


# ---------- layout and focus ----------

## Pins a control to a corner or an edge of its parent, `edge` pixels in. It then grows inward when its size
## changes, and on a wider screen the corners move outward with the screen.
static func anchor(c: Control, preset: int, edge := Vector2(48, 36)) -> void:
	c.set_anchors_preset(preset)
	var left := preset in [Control.PRESET_TOP_LEFT, Control.PRESET_BOTTOM_LEFT, Control.PRESET_CENTER_LEFT]
	var right := preset in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_CENTER_RIGHT]
	var top := preset in [Control.PRESET_TOP_LEFT, Control.PRESET_TOP_RIGHT, Control.PRESET_CENTER_TOP]
	var low := preset in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_CENTER_BOTTOM]
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if right else (Control.GROW_DIRECTION_END if left else Control.GROW_DIRECTION_BOTH)
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN if low else (Control.GROW_DIRECTION_END if top else Control.GROW_DIRECTION_BOTH)
	var x := edge.x if left else (-edge.x if right else 0.0)
	var y := edge.y if top else (-edge.y if low else 0.0)
	c.offset_left = x
	c.offset_right = x
	c.offset_top = y
	c.offset_bottom = y


## Keeps the focus inside a list of controls: up and down (or left and right, with `across`) step through the
## list and wrap at its ends, and no direction leads out of it.
static func trap(list: Array, across := false) -> void:
	for i in list.size():
		var c: Control = list[i]
		var before: Control = list[posmod(i - 1, list.size())]
		var after: Control = list[(i + 1) % list.size()]
		var here := c.get_path_to(c)
		c.focus_neighbor_top = here if across else c.get_path_to(before)
		c.focus_neighbor_bottom = here if across else c.get_path_to(after)
		if across:
			c.focus_neighbor_left = c.get_path_to(before)
			c.focus_neighbor_right = c.get_path_to(after)
		elif c.focus_neighbor_left.is_empty():
			c.focus_neighbor_left = here
			c.focus_neighbor_right = here
		c.focus_previous = c.get_path_to(before)
		c.focus_next = c.get_path_to(after)


## Forgets the shared fonts. Call it before quitting a test.
static func clear() -> void:
	_font = null
	_text = null


## A slanted plate and its block, drawn as one style box.
class Plate extends StyleBox:
	var face := StyleBoxFlat.new()
	var block := StyleBoxFlat.new()
	var offset := DROP

	func _draw(to_canvas_item: RID, rect: Rect2) -> void:
		if block.bg_color.a > 0.0:
			block.draw(to_canvas_item, Rect2(rect.position + offset, rect.size))
		face.draw(to_canvas_item, rect)
