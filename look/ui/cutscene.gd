extends RefCounted
## What a cut-scene puts over the town: the two bars, the ring that fills while skip is held, the line of a
## cat's words, and the card with the count of days left.
##     const Cutscene := preload("res://look/ui/cutscene.gd")
##     var film := Cutscene.Layer.new()
##     layer.add_child(film)
##     film.skipped.connect(end_cutscene)
##     film.tapped.connect(pause_cutscene)
##     film.bars.set_bars(true)                # the controls are not the player's while the bars are in
## The layer reads the pause button itself (Esc, or Start on a controller): a tap pauses, a hold of one second skips.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")

const DAYS := {30: "Thirty days left", 20: "Twenty days left", 10: "Ten days left", 0: "The last day"}


## The two bars at the top and the bottom. While they are in, the player watches; when they slide out, the
## controls are the player's again.
class Bars extends Control:
	const HIGH := 112.0
	var amount := 0.0

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	## Slides the bars in (true) or out (false).
	func set_bars(on: bool, seconds := 0.45) -> void:
		var to := 1.0 if on else 0.0
		if not is_inside_tree() or seconds <= 0.0:
			_slide(to)
			return
		create_tween().tween_method(_slide, amount, to, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	func _slide(value: float) -> void:
		amount = value
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(0, 0, size.x, HIGH * amount), Look.INK)
		draw_rect(Rect2(0, size.y - HIGH * amount, size.x, HIGH * amount), Look.INK)


## The ring that fills while skip is held. The player holds the pause button for a second to skip the cut-scene.
class SkipRing extends Control:
	signal skipped
	var seconds := 1.0
	var progress := 0.0
	var _down := false

	func _init() -> void:
		add_to_group("button_names")
		custom_minimum_size = Vector2(Style.width("hold to skip", Style.SMALL, Style.text_font()) + 190.0, 64.0)
		size = custom_minimum_size
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func set_pad(_on: bool) -> void:
		queue_redraw()

	## True while the pause button is down. Letting go empties the ring.
	func set_held(on: bool) -> void:
		_down = on
		visible = on
		if not on:
			progress = 0.0
		queue_redraw()

	func _process(delta: float) -> void:
		advance(delta)

	## Moves the hold on by `delta` seconds. _process calls it; a test can call it too.
	func advance(delta: float) -> void:
		if not _down:
			return
		progress = minf(1.0, progress + delta / seconds)
		queue_redraw()
		if progress >= 1.0:
			_down = false
			skipped.emit()

	func _draw() -> void:
		var c := Vector2(32, 32)
		draw_arc(c, 22.0, 0.0, TAU, 48, Look.INK, 12.0, true)
		draw_arc(c, 22.0, 0.0, TAU, 48, Style.GREY, 6.0, true)
		if progress > 0.0:
			draw_arc(c, 22.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 48, Look.MARIGOLD, 6.0, true)
		var w := Style.draw_badge(self, Vector2(70, 32), Style.button("pause"), 38.0)
		Style.draw_words(self, Vector2(84 + w, 41), "hold to skip", Style.SMALL, Look.PAPER, 6, Vector2.ZERO, Style.text_font())


## One line of a cat's words, low on the screen. The player reads the few lines the cats say.
class CatLine extends VBoxContainer:
	var _who: Label
	var _words: Label

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_theme_constant_override("separation", -4)
		_who = Style.label("", 28, Look.MARIGOLD)
		_who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(_who)
		_words = Style.text("", 38, Look.PAPER)
		_words.add_theme_stylebox_override("normal", Style.plate(Look.INK))      # as the director draws a line: paper letters alone were lost on the pale street
		_words.size_flags_horizontal = Control.SIZE_SHRINK_CENTER                # shortcut: one row, give it a width to wrap at when a cat says more than a few words
		add_child(_words)
		visible = false

	## `who` is the cat that speaks, `words` what it says. "" hides the line.
	func set_line(who: String, words: String) -> void:
		visible = words != ""
		_who.text = who.to_upper()
		_who.visible = who != ""
		_words.text = words


## The count of days left, shown at the end of a cut-scene with tomorrow's leader: small, still and low, the
## quietest words in the game. The player learns how much of the month is gone.
class DaysCard extends Label:
	var _tween: Tween

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_theme_font_override("font", Style.text_font())
		add_theme_font_size_override("font_size", 30)
		add_theme_color_override("font_color", Look.PAPER)
		add_theme_color_override("font_outline_color", Look.INK)
		add_theme_constant_override("outline_size", 6)
		visible = false

	## 30, 20, 10, or 0 for the last day.
	func set_days(days: int, seconds := 3.0) -> void:
		text = DAYS.get(days, "%d days left" % days)
		visible = true
		if is_inside_tree():
			if _tween != null:
				_tween.kill()
			_tween = create_tween()
			_tween.tween_interval(seconds)
			_tween.tween_callback(hide)


## Everything a cut-scene shows, laid out, with the one input a cut-scene takes.
class Layer extends Control:
	signal skipped
	signal tapped
	signal last_frame_done
	var bars := Bars.new()
	var ring := SkipRing.new()
	var line := CatLine.new()
	var days := DaysCard.new()

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bars)
		for pair: Array in [[line, Control.PRESET_CENTER_BOTTOM, 132.0], [days, Control.PRESET_CENTER_BOTTOM, 250.0]]:
			var box := CenterContainer.new()
			box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(box)
			Style.anchor(box, pair[1], Vector2(0, pair[2]))
			box.add_child(pair[0])
		add_child(ring)
		Style.anchor(ring, Control.PRESET_BOTTOM_RIGHT, Vector2(48, 24))
		ring.skipped.connect(func() -> void: skipped.emit())

	## The story's last frame: no words, no ring, no input. The end card pushed while it is up waits, and shows
	## when the frame has had its `seconds`.
	func hold_last_frame(seconds := 6.0) -> void:
		line.set_line("", "")
		days.hide()
		ring.set_held(false)
		add_to_group("last_frame")
		await get_tree().create_timer(seconds).timeout
		remove_from_group("last_frame")
		last_frame_done.emit()

	func _unhandled_input(e: InputEvent) -> void:
		if not is_visible_in_tree() or bars.amount <= 0.0 or is_in_group("last_frame"):
			return
		var is_pause: bool = (e is InputEventKey and e.keycode == KEY_ESCAPE and not e.echo) or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_START)
		if not is_pause:
			return
		get_viewport().set_input_as_handled()
		if e.is_pressed():
			ring.set_held(true)
		else:
			var was_tap := ring.visible and ring.progress < 0.3
			ring.set_held(false)
			if was_tap:
				tapped.emit()
