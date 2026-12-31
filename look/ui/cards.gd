extends RefCounted
## The cards and screens: the title, the pause screen, the morning-again card and the end card, with the
## buttons, the hold button and the slider they are made of.
##     const Cards := preload("res://look/ui/cards.gd")
##     var screens := Cards.Stack.new()
##     add_child(screens)
##     var card := Cards.MorningCard.new()
##     card.set_morning("the hound at the well turns left", "50%", 20)
##     card.again.connect(start_morning)
##     screens.push(card)                      # one control has the focus, and the focus cannot leave the card
## Every screen works with a controller alone: up, down, left and right move, A or Enter presses, and a hold
## button must be held down for its whole time.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")
const Hud := preload("res://look/ui/hud.gd")

const CLEAR := Color(0, 0, 0, 0)
const BUSES: Array[String] = ["Music", "Effects", "Interface"]
const CONTROLS := [["move", "Move"], ["pounce", "Jump, and pounce by landing"], ["claw", "Claw"], ["bat", "Bat, push, put the fish down"],
	["yowl", "Yowl"], ["sneak", "Sneak, in the street"], ["tag", "Tag, in a fight"], ["end", "End the turn"], ["pile", "Pile-on, in a fight"], ["bait", "Drop a small fish"],
	["look", "Look at everything (hold)"]]       # the tap and "morning again" come back to this list when the game reads them


## A button of the kit. The one with the focus is the marigold plate with its teal block; the others are ink.
class PlateButton extends Button:
	func _init(words := "") -> void:
		text = words
		custom_minimum_size = Vector2(300, 78)
		add_theme_font_override("font", Style.font())
		add_theme_font_size_override("font_size", 34)
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		focus_entered.connect(_paint.bind(true))
		focus_exited.connect(_paint.bind(false))
		mouse_entered.connect(grab_focus)                     # the mouse moves the selection and never clears it
		_paint(false)

	func _paint(on: bool) -> void:
		var box := Style.plate(Look.MARIGOLD if on else Look.INK, Look.INK if on else Look.MARIGOLD, 4, Look.TEAL if on else CLEAR)
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(state, box)
		for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			add_theme_color_override(state, Look.INK if on else Look.PAPER)


## A button that acts only after it has been held down for its whole time. Letting go starts it again.
## The player uses it for what cannot be undone.
class HoldButton extends PlateButton:
	signal held
	var seconds := 1.5
	var progress := 0.0
	var _down := false

	func _init(words := "") -> void:
		super(words)
		button_down.connect(hold_start)
		button_up.connect(hold_stop)
		focus_exited.connect(hold_stop)

	func hold_start() -> void:
		_down = true

	func hold_stop() -> void:
		_down = false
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
			held.emit()

	func _draw() -> void:
		var track := Rect2(26, size.y - 17, size.x - 52, 7)
		draw_rect(track, Style.DIM)
		draw_rect(Rect2(track.position, Vector2(track.size.x * progress, track.size.y)), Look.CORAL)


## A switch: a button that says ON or OFF in words.
class Switch extends PlateButton:
	signal switched(on: bool)
	var title := ""
	var on := false

	func _init(words := "", start := false) -> void:
		super(words)
		title = words
		custom_minimum_size = Vector2(560, 64)
		add_theme_font_size_override("font_size", 28)
		alignment = HORIZONTAL_ALIGNMENT_LEFT
		pressed.connect(func() -> void:
			set_on(not on)
			switched.emit(on))
		set_on(start)

	func set_on(value: bool) -> void:
		on = value
		text = "%s:  %s" % [title, "ON" if on else "OFF"]


## A slider of ten slanted notches. Left and right move it by one notch. The player sets a volume with it.
class Notches extends Control:
	signal changed(value: float)
	var title := ""
	var notch := 7

	func _init(words := "", start := 0.7) -> void:
		title = words
		notch = roundi(start * 10.0)
		focus_mode = Control.FOCUS_ALL
		custom_minimum_size = Vector2(560, 56)
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
		mouse_entered.connect(grab_focus)

	## From 0 to 1.
	func set_value(value: float) -> void:
		notch = clampi(roundi(value * 10.0), 0, 10)
		queue_redraw()

	func _step(by: int) -> void:
		var was := notch
		notch = clampi(notch + by, 0, 10)
		queue_redraw()
		if notch != was:
			changed.emit(notch / 10.0)

	func _gui_input(e: InputEvent) -> void:
		# A stick sends an event for every small move: only the push itself is a step, or one push empties the slider.
		var stick := e is InputEventJoypadMotion
		if e.is_action_pressed("ui_left", true) and (not stick or Input.is_action_just_pressed("ui_left")):
			_step(-1)
			accept_event()
		elif e.is_action_pressed("ui_right", true) and (not stick or Input.is_action_just_pressed("ui_right")):
			_step(1)
			accept_event()
		elif stick and (e.is_action("ui_left") or e.is_action("ui_right")):
			accept_event()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_step(clampi(ceili((e.position.x - 236.0) / 31.0), 0, 10) - notch)

	func _draw() -> void:
		var lit := has_focus()
		if lit:                                              # the focus has a shape of its own: a paw beside the name
			Style.draw_paw(self, Vector2(14, 24), 26.0)
		Style.draw_words(self, Vector2(36, 39), title.to_upper(), 28, Look.MARIGOLD if lit else Look.PAPER)
		for i in 10:
			var r := Rect2(240.0 + i * 31.0, 10, 24, 36)
			var full := i < notch
			Style.draw_plate(self, r, Look.MARIGOLD if full else Style.DIM, Look.INK, 0, Look.TEAL if full and lit else CLEAR, Style.SKEW, Vector2(3, 3))


## The list of controls, with the names of the buttons of the device in use.
class Controls extends Control:
	func _init() -> void:
		add_to_group("button_names")
		custom_minimum_size = Vector2(560, CONTROLS.size() * 46.0)

	func set_pad(_on: bool) -> void:
		queue_redraw()

	func _draw() -> void:
		for i in CONTROLS.size():
			var action := String(CONTROLS[i][0])
			var key := ("stick" if Style.pad else "arrows") if action == "move" else Style.button(action)
			var y := i * 46.0 + 23.0
			var w := Style.draw_badge(self, Vector2(4, y), key, 38.0)
			Style.draw_words(self, Vector2(maxf(w, 112.0) + 22.0, y + 9.0), String(CONTROLS[i][1]), Style.SMALL, Look.PAPER, 0, Vector2.ZERO, Style.text_font())


## What every card is: a veil over the game, one leaning panel in the middle, one control with the focus when
## it opens, and a focus that stays inside.
class Card extends Control:
	var panel := PanelContainer.new()
	var body := VBoxContainer.new()
	var first: Control
	var _traps: Array = []

	func _init(veil := true, lean := 0.07) -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		var shade := ColorRect.new()                         # the town behind goes into the look's own shade colour
		shade.color = Color(0.34, 0.36, 0.6)
		shade.material = CanvasItemMaterial.new()
		(shade.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
		shade.visible = veil
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)
		var middle := CenterContainer.new()
		middle.set_anchors_preset(Control.PRESET_FULL_RECT)
		middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(middle)
		var box := Style.plate(Look.INK, Look.MARIGOLD, 6, Look.TEAL, lean, Vector2(14, 14))
		box.content_margin_left = 84
		box.content_margin_right = 84
		box.content_margin_top = 44
		box.content_margin_bottom = 52
		panel.add_theme_stylebox_override("panel", box)
		middle.add_child(panel)
		body.add_theme_constant_override("separation", 18)
		panel.add_child(body)

	func _ready() -> void:
		for t: Array in _traps:
			Style.trap(t[0], t[1])
		open()

	## Gives the focus to the card's first control. Stack.push() calls it.
	func open() -> void:
		visible = true
		if first != null and is_inside_tree():
			first.grab_focus()

	func _row(gap := 28) -> HBoxContainer:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", gap)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		return row

	func _title(words: String, size := 84) -> Label:
		var l := Style.label(words, size, Look.MARIGOLD)
		l.add_theme_color_override("font_shadow_color", Look.TEAL)
		l.add_theme_constant_override("shadow_offset_x", 6)
		l.add_theme_constant_override("shadow_offset_y", 6)
		l.add_theme_constant_override("shadow_outline_size", maxi(4, size / 6))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return l


## The screens as a stack: the top one takes the input, and the one below gets its focus back.
class Stack extends CanvasLayer:
	var _cards: Array[Control] = []
	var _focus: Array = []

	func push(card: Control) -> void:
		var frame: Node = get_tree().get_first_node_in_group("last_frame") if is_inside_tree() else null
		if card is EndCard and frame != null:      # the end card comes after the last frame, never over it
			frame.last_frame_done.connect(push.bind(card), CONNECT_ONE_SHOT)
			return
		_focus.append(get_viewport().gui_get_focus_owner() if is_inside_tree() else null)
		_cards.append(card)
		add_child(card)
		if card.has_method("open"):
			card.open()

	func pop() -> void:
		if _cards.is_empty():
			return
		var card: Control = _cards.pop_back()
		var back: Variant = _focus.pop_back()
		remove_child(card)
		card.queue_free()
		if back != null and is_instance_valid(back) and (back as Control).is_inside_tree():
			(back as Control).grab_focus()

	func top() -> Control:
		return null if _cards.is_empty() else _cards.back()


## The morning-again card: the new receipt, the chance of getting out, and "again". On the last day it also
## offers "stay", which must be held. The player reads what the death bought and decides to go again.
class MorningCard extends Card:
	signal again
	signal stay
	var again_button := PlateButton.new("AGAIN")
	var stay_button := HoldButton.new("STAY")
	var _top: Label
	var _receipt: Label
	var _receipt_box := PanelContainer.new()
	var _chance: Label
	var _warning: Label
	var _before := Hud.Receipts.new()
	var _why := Style.text("", 30, Look.PAPER)

	## Every receipt of the month, oldest first, this morning's last: the card lists the ones before it.
	func set_receipts(lines: Array) -> void:
		_before.set_receipts(lines.slice(0, -1))
		_before.visible = lines.size() > 1

	## What took the last heart, and what stops it the next time. Empty: the line is not there.
	func set_why(words: String) -> void:
		_why.text = words
		_why.visible = words != ""

	func _init() -> void:
		super()
		_top = Style.label("", 28, Look.PAPER)
		_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(_top)
		body.add_child(_title("MORNING AGAIN"))
		_why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_why.visible = false
		body.add_child(_why)
		_receipt = Style.text("", 34, Look.INK)
		_receipt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_receipt.custom_minimum_size.x = 760
		_receipt_box.add_child(_receipt)
		body.add_child(_receipt_box)
		_before.shown = 3
		_before.mark_newest = false
		_before.visible = false
		_before.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		body.add_child(_before)
		var row := _row(26)
		var name_words := Style.label("CHANCE OF\nGETTING OUT", 30, Look.PAPER)
		name_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		name_words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(name_words)
		_chance = _title("", 104)
		row.add_child(_chance)
		body.add_child(row)
		var buttons := _row()
		buttons.add_child(again_button)
		buttons.add_child(stay_button)
		body.add_child(buttons)
		_warning = Style.text("Hold to stay. Staying ends the month and cannot be undone.", Style.SMALL, Look.PAPER)
		_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(_warning)
		again_button.pressed.connect(func() -> void: again.emit())
		stay_button.held.connect(func() -> void: stay.emit())
		first = again_button
		_traps = [[[again_button, stay_button], true]]
		set_morning("", "50%", 30)

	## `receipt` is the line this death bought, or "" for a blank. `chance` is "90%", "50%", "25%",
	## "less than 5%" or "less than 1%". `last_day` adds "stay".
	func set_morning(receipt: String, chance: String, days_left: int, last_day := false, morning := 2) -> void:
		var blank := receipt == ""
		_top.text = "MORNING %d   /   %s" % [morning, "THE LAST DAY" if days_left <= 0 else "%d DAYS LEFT" % days_left]
		_receipt.text = "Nothing new. One heart is afraid this morning." if blank else receipt
		_receipt.add_theme_color_override("font_color", Look.PAPER if blank else Look.INK)
		_receipt_box.add_theme_stylebox_override("panel", Style.plate(Style.DIM if blank else Look.PAPER, Style.GREY if blank else Look.INK, 4, CLEAR if blank else Look.TEAL))
		_chance.text = chance.to_upper()
		_chance.add_theme_font_size_override("font_size", 104 if chance.length() <= 4 else 64)
		stay_button.visible = last_day
		_warning.visible = last_day
		_traps = [[[again_button, stay_button] if last_day else [again_button], true]]
		if is_inside_tree():
			Style.trap(_traps[0][0], true)


## The title. The player starts a month, or types a seed to play a month again.
class Title extends Card:
	signal play(seed_words: String)
	signal quit
	var play_button := PlateButton.new("PLAY")
	var seed_field := LineEdit.new()
	var quit_button := PlateButton.new("QUIT")
	var _name := "FISH STREET"

	func _init(game_name := "FISH STREET") -> void:
		super(false)
		_name = game_name
		get_child(1).free()                                   # the title has no middle panel: the town is the picture
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 16)
		add_child(col)
		Style.anchor(col, Control.PRESET_BOTTOM_LEFT, Vector2(150, 120))
		seed_field.placeholder_text = "a seed"
		seed_field.max_length = 12
		seed_field.gui_input.connect(func(e: InputEvent) -> void:       # a field reached with the arrows takes letters at once
			if e is InputEventKey and e.pressed and e.unicode >= 32 and not seed_field.is_editing():
				seed_field.edit()
				seed_field.insert_text_at_caret(char(e.unicode))
				seed_field.accept_event())
		seed_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
		seed_field.add_theme_font_override("font", Style.font())
		seed_field.add_theme_font_size_override("font_size", 30)
		seed_field.add_theme_color_override("font_color", Look.INK)
		seed_field.add_theme_color_override("font_placeholder_color", Style.DIM)
		seed_field.add_theme_color_override("caret_color", Look.INK)
		seed_field.add_theme_stylebox_override("normal", Style.plate(Look.PAPER, Look.INK, 4, CLEAR))
		seed_field.add_theme_stylebox_override("focus", Style.plate(Look.PAPER, Look.MARIGOLD, 6, Look.TEAL))
		for c: Control in [play_button, seed_field, quit_button]:
			c.custom_minimum_size = Vector2(380, 78)
			col.add_child(c)
		play_button.pressed.connect(func() -> void: play.emit(seed_field.text))
		seed_field.text_submitted.connect(func(words: String) -> void: play.emit(words))
		quit_button.pressed.connect(func() -> void: quit.emit())
		first = play_button
		_traps = [[[play_button, seed_field, quit_button], false]]

	func _draw() -> void:
		var words := _name.split(" ")
		var wide := 0.0
		for w in words:
			wide = maxf(wide, Style.width(w, 170))
		var band := Rect2(120, 110, wide + 330.0, words.size() * 168.0 + 44.0)
		Style.draw_plate(self, band, Look.INK, Look.MARIGOLD, 8, Look.TEAL, 0.16, Vector2(16, 16))
		Style.draw_slashes(self, Rect2(band.end.x - 230, band.position.y + 30, 190, band.size.y - 60))
		for i in words.size():
			Style.draw_words(self, Vector2(band.position.x + 80.0 - i * 26.0, band.position.y + 172.0 + i * 168.0), words[i], 170, Look.MARIGOLD, 18, Vector2(8, 8))


## The pause screen: three volumes, the three feel switches, the controls, and the way back.
## The player sets the game to their ears and eyes, and looks up a button.
class Pause extends Card:
	signal resumed
	signal quit
	signal volume_changed(bus: String, value: float)
	signal feel_changed(what: String, value: float)
	var resume_button := PlateButton.new("RESUME")
	var quit_button := PlateButton.new("TITLE")
	var sliders := {}
	var shake := Notches.new("Shake", 0.7)
	var flashing := Switch.new("Reduce flashing")
	var motion := Switch.new("Reduce camera motion")
	var list_button := PlateButton.new("RECEIPTS")
	var _controls := Controls.new()
	var _receipts := Hud.Receipts.new()

	## Every receipt of the month, oldest first. The button swaps the list of controls for them.
	func set_receipts(lines: Array) -> void:
		_receipts.set_receipts(lines)

	func _swap() -> void:
		_receipts.visible = not _receipts.visible
		_controls.visible = not _receipts.visible
		list_button.text = "CONTROLS" if _receipts.visible else "RECEIPTS"

	func _init() -> void:
		super()
		body.add_child(_title("PAUSED", 72))
		var cols := _row(70)
		body.add_child(cols)
		var left := VBoxContainer.new()
		left.add_theme_constant_override("separation", 10)
		cols.add_child(left)
		var list: Array = [resume_button]
		left.add_child(resume_button)
		for bus: String in BUSES:
			var s := Notches.new(bus, 0.7)
			s.changed.connect(func(v: float) -> void: volume_changed.emit(bus, v))
			sliders[bus] = s
			left.add_child(s)
			list.append(s)
		shake.changed.connect(func(v: float) -> void: feel_changed.emit("shake", v))
		flashing.switched.connect(func(on: bool) -> void: feel_changed.emit("flashing", 1.0 if on else 0.0))
		motion.switched.connect(func(on: bool) -> void: feel_changed.emit("motion", 1.0 if on else 0.0))
		for c: Control in [shake, flashing, motion, list_button, quit_button]:
			left.add_child(c)
			list.append(c)
		list_button.custom_minimum_size.y = 64
		quit_button.custom_minimum_size.y = 64
		cols.add_child(_controls)
		_receipts.shown = 12
		_receipts.visible = false
		cols.add_child(_receipts)
		list_button.pressed.connect(_swap)
		resume_button.pressed.connect(func() -> void: resumed.emit())
		quit_button.pressed.connect(func() -> void: quit.emit())
		first = resume_button
		_traps = [[list, false]]

	## The volumes by bus name, from 0 to 1, and the feel settings: {"shake": 0.7, "flashing": 0, "motion": 0}.
	func set_pause(volumes: Dictionary, feel: Dictionary) -> void:
		for bus: String in volumes:
			if sliders.has(bus):
				(sliders[bus] as Notches).set_value(float(volumes[bus]))
		shake.set_value(float(feel.get("shake", 0.7)))
		flashing.set_on(float(feel.get("flashing", 0.0)) > 0.5)
		motion.set_on(float(feel.get("motion", 0.0)) > 0.5)

	func _unhandled_input(e: InputEvent) -> void:
		if visible and e.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			resumed.emit()


## The end card: who walked out, the receipts, the mornings, the fish, how the month was played, and the seed.
## The player sees the month whole, and takes the seed to play it again or to give it to someone.
class EndCard extends Card:
	signal done
	var done_button := PlateButton.new("TITLE")
	var copy_button := PlateButton.new("COPY THE SEED")
	var _who: Label
	var _stayed: Label
	var _facts := VBoxContainer.new()
	var _receipts := Hud.Receipts.new()
	var _seed: Label
	var _seed_words := ""

	func _init() -> void:
		super()
		_who = _title("", 60)
		_who.autowrap_mode = TextServer.AUTOWRAP_WORD         # three names and a way out are wider than the screen
		_who.custom_minimum_size.x = 1300
		body.add_child(_who)
		_stayed = Style.text("", Style.SMALL, Look.PAPER)
		_stayed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(_stayed)
		var cols := _row(60)
		body.add_child(cols)
		_facts.add_theme_constant_override("separation", 4)
		cols.add_child(_facts)
		var right := VBoxContainer.new()
		right.add_theme_constant_override("separation", 10)
		right.add_child(Style.label("WHAT EACH MORNING BOUGHT", Style.SMALL, Look.PAPER))
		_receipts.shown = 6
		right.add_child(_receipts)
		cols.add_child(right)
		var row := _row(24)
		_seed = Style.label("", 44, Look.INK, CLEAR)
		var plate_box := PanelContainer.new()
		plate_box.add_theme_stylebox_override("panel", Style.plate(Look.PAPER, Look.INK, 4, Look.TEAL))
		plate_box.add_child(_seed)
		row.add_child(plate_box)
		row.add_child(copy_button)
		row.add_child(done_button)
		body.add_child(row)
		copy_button.custom_minimum_size.x = 380
		copy_button.pressed.connect(func() -> void: DisplayServer.clipboard_set(_seed_words))
		done_button.pressed.connect(func() -> void: done.emit())
		first = done_button
		_traps = [[[copy_button, done_button], true]]

	## `who` names who walked out. `played` is a list of [words, value] rows: time on roofs, fights, and so on.
	## `chosen` marks a seed the player typed in. `stayed` is one line for each cat who did not walk out.
	func set_month(who: String, receipts: Array, mornings: int, fish: int, played: Array, seed_words: String, chosen := false, stayed: Array = []) -> void:
		_stayed.text = "\n".join(PackedStringArray(stayed))
		_stayed.visible = not stayed.is_empty()
		_who.text = who.to_upper()
		_seed_words = seed_words
		_seed.text = "SEED  %s%s" % [seed_words, "  (chosen)" if chosen else ""]
		_receipts.set_receipts(receipts)
		for c in _facts.get_children():
			c.queue_free()
		var rows: Array = [["mornings", str(mornings)], ["small fish brought home", str(fish)]]
		rows.append_array(played)
		for r: Array in rows:
			var line := HBoxContainer.new()
			line.add_theme_constant_override("separation", 16)
			var value := Style.label(String(r[1]), 40, Look.MARIGOLD, CLEAR)
			value.custom_minimum_size.x = 130
			value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			line.add_child(value)
			var words := Style.text(String(r[0]), Style.SMALL, Look.PAPER)
			words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			line.add_child(words)
			_facts.add_child(line)
