extends RefCounted
## What the player reads on dogs and in a fight: the number over a dog, what a pounce from here would do, the four
## move chips, the banner and whose turn it is.
##     const Fight := preload("res://look/ui/fight.gd")
##     var tag := Fight.DogTag.new()
##     hud.add_child(tag)
##     tag.set_dog(8, "bite", "weak to ?")
##     tag.pin(camera, dog_body)
## Every widget has one function that sets its data and draws itself again only then.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")

const MOVES: Array[String] = ["pounce", "claw", "bat", "yowl"]
const CLEAR := Color(0, 0, 0, 0)


## A widget that stays over a thing in the world. Its foot (the middle of its lower edge) sits on the point
## `lift` metres over the thing, moved by `nudge` pixels.
class Pinned extends Control:
	const SAFE := Vector4(48, 126, 48, 36)   # left, top, right, bottom: the label never leaves this area of the screen
	var nudge := Vector2.ZERO
	var foot := -1.0                # where the foot is along the widget, in pixels; below 0 means its middle
	var shown := true
	var _cam: Camera3D
	var _target: Node3D
	var _lift := Vector3.ZERO

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_to_group("pinned_labels")
		set_process(false)

	## Takes the label off the screen and brings it back. The card that closes a fight uses it on every label.
	func set_shown(on: bool) -> void:
		shown = on
		visible = on
		_process(0.0)

	func pin(cam: Camera3D, target: Node3D, lift := Vector3(0, 1.5, 0)) -> void:
		_cam = cam
		_target = target
		_lift = lift
		set_process(true)
		_process(0.0)

	func _process(_delta: float) -> void:
		if _cam == null or not is_instance_valid(_target) or not _target.is_inside_tree():
			return
		var p := _target.global_position + _lift
		var at := _cam.unproject_position(p)
		var area := Rect2(Vector2(SAFE.x, SAFE.y), get_viewport_rect().size - Vector2(SAFE.x + SAFE.z, SAFE.y + SAFE.w))
		# a label of a thing that is far off the screen is not drawn at all; one near an edge stays whole inside it
		visible = shown and not _cam.is_position_behind(p) and area.grow(260.0).has_point(at)
		position = (at - Vector2(size.x * 0.5 if foot < 0.0 else foot, size.y) + nudge).clamp(area.position, (area.end - size).max(area.position)).round()


## The number over a dog, the one word for its next move and what is known of its weak point.
## The player reads it to choose which dog to land on and from how high.
class DogTag extends Pinned:
	const NUM := 68
	var number := 0
	var next_move := ""
	var marks := ""
	var strong := false

	## `next` is one word ("bite", "charge", "gets up"). `marks_words` is "weak to ?", "weak to BAT" or
	## "shrugs Claw". `is_strong` turns the number coral: more than this cat can beat from where it stands.
	func set_dog(n: int, next := "", marks_words := "", is_strong := false) -> void:
		number = n
		next_move = next
		marks = marks_words
		strong = is_strong
		var side := 0.0
		if next_move != "":
			side = maxf(side, Style.width(next_move.to_upper(), Style.SMALL) + 76.0)
		if marks != "":
			side = maxf(side, Style.width(marks, Style.SMALL, Style.text_font()) + 78.0)
		size = Vector2(Style.width(str(n), NUM) + 26.0 + side, 96.0)
		custom_minimum_size = size
		foot = Style.width(str(n), NUM) * 0.5 + 6.0          # the number stands over the dog, the words beside it
		queue_redraw()

	func _draw() -> void:
		Style.draw_words(self, Vector2(6, 80), str(number), NUM, Look.CORAL if strong else Look.MARIGOLD, 14, Vector2(5, 5))
		var x := Style.width(str(number), NUM) + 30.0
		if next_move != "":
			var words := next_move.to_upper()
			var r := Rect2(x, 6, Style.width(words, Style.SMALL) + 62.0, 40)
			Style.draw_plate(self, r, Look.CORAL, Look.INK, 3, Look.INK, Style.SKEW, Vector2(4, 4))
			var c := Vector2(r.position.x + 28, r.get_center().y)       # danger has a shape as well as a colour
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -13), c + Vector2(13, 11), c + Vector2(-13, 11)]), Look.INK)
			draw_line(c + Vector2(0, -4), c + Vector2(0, 3), Look.CORAL, 3.5, true)
			draw_circle(c + Vector2(0, 7.5), 2.0, Look.CORAL)
			Style.draw_words(self, Vector2(r.position.x + 48, r.position.y + 30), words, Style.SMALL, Look.INK)
		if marks != "":
			var found := marks.begins_with("weak") and not marks.ends_with("?")
			var shrugs := marks.begins_with("shrugs")
			var r := Rect2(x - 12.0, 52, Style.width(marks, Style.SMALL, Style.text_font()) + 66.0, 40)
			Style.draw_plate(self, r, Look.INK, Look.MARIGOLD if found else Style.GREY, 3, CLEAR)
			var c := Vector2(r.position.x + 30, r.get_center().y)
			if found:
				Style.draw_star(self, c, 13.0)
			elif shrugs:
				draw_rect(Rect2(c - Vector2(11, 4), Vector2(22, 8)), Style.GREY)
			else:
				draw_arc(c, 9.0, 0.0, TAU, 20, Style.GREY, 3.0, true)
			Style.draw_words(self, Vector2(r.position.x + 50, r.position.y + 29), marks, Style.SMALL, Look.MARIGOLD if found else Look.PAPER, 0, Vector2.ZERO, Style.text_font())


## What a pounce from where the cat stands would do to the dog under it: "5 on 4  FLAT".
## The player reads it before jumping, to know whether to climb higher first.
class PounceChip extends Pinned:
	var _line := ""
	var _outcome := ""

	## `outcome` is "flat", "on its back", "weak point" or "not enough".
	func set_pounce(hit: int, on: int, outcome: String) -> void:
		_line = "%d on %d" % [hit, on]
		_outcome = outcome.to_upper()
		size = Vector2(Style.width(_line, 30) + Style.width(_outcome, 30) + 96.0, 56.0)
		custom_minimum_size = size
		queue_redraw()

	func _draw() -> void:
		var weak := _outcome == "NOT ENOUGH"
		Style.draw_plate(self, Rect2(10, 0, size.x - 26, size.y - 8), Look.INK, Look.TEAL, 4, Look.TEAL if not weak else CLEAR, Style.SKEW, Vector2(5, 5))
		Style.draw_words(self, Vector2(34, 36), _line, 30, Look.PAPER)
		Style.draw_words(self, Vector2(34 + Style.width(_line, 30) + 18, 36), _outcome, 30, Style.GREY if weak else Look.MARIGOLD)


## One of the four move chips: the button, the move and what it would do right now.
class MoveChip extends Control:
	signal pressed
	var move := "pounce"
	var result := ""
	var usable := true
	var hot := false
	var button_name := ""
	var _shake := 0.0

	func _init(which: String) -> void:
		move = which
		button_name = Style.button(move)
		custom_minimum_size = Vector2(290, 96)
		size = custom_minimum_size
		add_to_group("button_names")

	func _enter_tree() -> void:
		set_pad(Style.pad)

	func set_pad(_on: bool) -> void:
		button_name = Style.button(move)
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			pressed.emit()

	## Shakes the chip: the move was pressed and cannot be used.
	func shake() -> void:
		var t := create_tween()
		t.tween_method(func(v: float) -> void:
			_shake = sin(v * 30.0) * 9.0 * (1.0 - v)
			queue_redraw(), 0.0, 1.0, 0.3)

	## How wide the chip has to be for its two lines.
	func wanted() -> float:
		var top := 24.0 + Style.badge_width(button_name, 38.0) + 52.0 + Style.width(move.to_upper(), 28) + 24.0
		return maxf(top, Style.width(result, Style.SMALL, Style.text_font()) + 46.0) + 40.0

	func _draw() -> void:
		var r := Rect2(16.0 + _shake, 2.0, size.x - 40.0, size.y - 12.0)
		var bg: Color = Look.MARIGOLD if hot else (Look.INK if usable else Style.DIM)
		var border: Color = Look.INK if hot else (Look.MARIGOLD if usable else Style.GREY)
		Style.draw_plate(self, r, bg, border, 4, Look.TEAL if usable else CLEAR)
		var alpha := 1.0 if usable else 0.55
		var bw := Style.draw_badge(self, Vector2(r.position.x + 24, r.position.y + 27), button_name, 38.0, alpha)
		var title: Color = Look.INK if hot else (Look.PAPER if usable else Style.GREY)
		Style.draw_move(self, Vector2(r.position.x + 24 + bw + 27, r.position.y + 27), 30.0, move, Look.INK if hot else (Look.MARIGOLD if usable else Style.GREY))
		Style.draw_words(self, Vector2(r.position.x + 24 + bw + 52, r.position.y + 38), move.to_upper(), 28, title)
		var line: Color = Look.INK if hot else (Look.MARIGOLD if usable else Look.PAPER)
		Style.draw_words(self, Vector2(r.position.x + 18, r.position.y + 71), result, Style.SMALL, line, 0, Vector2.ZERO, Style.text_font())


## The four moves, laid out like the four face buttons of a controller. Each shows its button, its name and the
## live result. The player reads them to pick the move that puts a dog on its back.
class FightChips extends Control:
	signal pressed(move: String)
	var chips := {}

	func _init() -> void:
		for m: String in MOVES:
			var c := MoveChip.new(m)
			c.pressed.connect(func() -> void: pressed.emit(m))
			add_child(c)
			chips[m] = c
		add_to_group("button_names")
		_layout()

	func _enter_tree() -> void:
		set_pad(Style.pad)

	func set_pad(on: bool) -> void:
		for m: String in MOVES:
			(chips[m] as MoveChip).set_pad(on)
		_layout()

	# Every chip is as wide as the longest line needs, so no result is ever cut off. Short results keep the
	# four chips small: about 14 letters fit before the chips grow.
	func _layout() -> void:
		var w := 250.0
		for m: String in MOVES:
			w = maxf(w, (chips[m] as MoveChip).wanted())
		var h := 96.0
		var at := {"bat": Vector2(w * 0.5 - 8, 0), "claw": Vector2(0, h - 6), "yowl": Vector2(w - 16, h - 6), "pounce": Vector2(w * 0.5 - 8, h * 2 - 12)}
		for m: String in MOVES:
			var c: MoveChip = chips[m]
			c.position = at[m]
			c.custom_minimum_size.x = w
			c.size.x = w
			c.queue_redraw()
		custom_minimum_size = Vector2(w * 2 - 16, h * 3 - 12)
		size = custom_minimum_size

	## What one move would do now. A move that cannot be used is dim, and `result` then says why.
	func set_chip(move: String, result: String, usable := true, hot := false) -> void:
		var c: MoveChip = chips[move]
		c.result = result
		c.usable = usable
		c.hot = hot
		_layout()

	## The player pressed a move that cannot be used: the chip shakes and its line already says why.
	func refuse(move: String) -> void:
		(chips[move] as MoveChip).shake()


## A button and a few words: Tag, the end of the turn, or a hint near the bottom of the screen.
## The player reads which button does the thing named.
class Prompt extends Control:
	signal pressed
	var action := ""
	var words := ""

	func _init() -> void:
		add_to_group("button_names")

	## `which` is a key of Style.NAMES ("tag", "end", "bait") or "" for words alone.
	func set_prompt(which: String, what: String) -> void:
		action = which
		words = what
		_fit()

	func set_pad(_on: bool) -> void:
		_fit()

	func _fit() -> void:
		var bw := Style.badge_width(Style.button(action), 40.0) + 14.0 if action != "" else 0.0
		custom_minimum_size = Vector2(bw + Style.width(words, Style.SMALL, Style.text_font()) + 64.0, 60.0)
		size = custom_minimum_size
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			pressed.emit()

	func _draw() -> void:
		Style.draw_plate(self, Rect2(10, 0, size.x - 26, size.y - 8), Look.INK, Look.PAPER, 3, CLEAR)
		var x := 30.0
		if action != "":
			x += Style.draw_badge(self, Vector2(x, 26), Style.button(action), 40.0) + 14.0
		Style.draw_words(self, Vector2(x, 36), words, Style.SMALL, Look.PAPER, 0, Vector2.ZERO, Style.text_font())


## The slanted banner: how the fight started, AGAIN, WEAK POINT, and the pile-on on offer.
## The player learns at a glance that they go again, or that every cat can leap now.
class Banner extends Control:
	signal taken
	var word := ""
	var sub := ""
	var action := ""
	var big := Style.HUGE           # the size of the big word

	func _init() -> void:
		add_to_group("button_names")
		visible = false

	## `line` is a few words under the big one. `which` ("pile") shows that action's button and keeps the banner
	## up until hide() is called; without it the banner leaves after `seconds`.
	func set_banner(words: String, line := "", which := "", seconds := 1.1) -> void:
		word = words.to_upper()
		sub = line
		action = which
		_fit()
		visible = true
		if is_inside_tree():
			scale = Vector2(1.25, 1.25)
			var t := create_tween()
			t.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if action == "":
				t.tween_interval(seconds)
				t.tween_callback(hide)

	func _low_width() -> float:
		if sub == "" and action == "":
			return 0.0
		return Style.width(sub, Style.BODY, Style.text_font()) + 64.0 + (Style.badge_width(Style.button(action), 44.0) + 16.0 if action != "" else 0.0)

	func _fit() -> void:
		var slashes := big * 1.3
		custom_minimum_size = Vector2(maxf(Style.width(word, big) + big * 0.9 + slashes, _low_width() + 120.0) + 100.0, big * 1.24 + (68.0 if _low_width() > 0.0 else 0.0))
		size = custom_minimum_size
		pivot_offset = size * 0.5
		queue_redraw()

	func set_pad(_on: bool) -> void:
		if visible:
			_fit()

	func _gui_input(e: InputEvent) -> void:
		if action != "" and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			taken.emit()

	func _draw() -> void:
		var band := Rect2(44, big * 0.12, size.x - 100, big * 0.97)
		Style.draw_plate(self, band, Look.INK, Look.MARIGOLD, 6, Look.TEAL, Style.SKEW, Vector2(10, 10))
		Style.draw_slashes(self, Rect2(band.end.x - big * 1.35, band.position.y - big * 0.1, big * 1.1, band.size.y + big * 0.2))
		Style.draw_words(self, Vector2(band.position.x + big * 0.42, band.position.y + big * 0.845), word, big, Look.MARIGOLD, int(big * 0.11), Vector2(6, 6))
		var w := _low_width()
		if w <= 0.0:
			return
		var x := band.position.x + big * 0.5
		var y := band.end.y + 30.0
		Style.draw_plate(self, Rect2(x, y - 30, w, 60), Look.PAPER, Look.INK, 4, Look.TEAL, Style.SKEW, Vector2(5, 5))
		x += 30.0
		if action != "":
			x += Style.draw_badge(self, Vector2(x, y), Style.button(action), 44.0) + 16.0
		Style.draw_words(self, Vector2(x, y + 11), sub, Style.BODY, Look.INK, 0, Vector2.ZERO, Style.text_font())


## Whose turn it is and how close the fight is to getting loud.
## The player sees whether they can still act, and that a third round would spend a step of the day's light.
class TurnPlate extends Control:
	var who := ""
	var cats := true
	var round_now := 1

	## `name_words` is the cat that has the go, or "DOGS". The third round is the loud one.
	func set_turn(name_words: String, cats_side: bool, round_number: int) -> void:
		who = name_words.to_upper()
		cats = cats_side
		round_now = round_number
		custom_minimum_size = Vector2(Style.width(who, 40) + 330.0, 76.0)
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		var side: Color = Look.TEAL if cats else Look.CORAL
		var r := Rect2(14, 0, size.x - 36, size.y - 10)
		Style.draw_plate(self, r, Look.INK, side, 5, side, Style.SKEW, Vector2(6, 6))
		var c := Vector2(r.position.x + 44, r.get_center().y)
		if cats:
			Style.draw_paw(self, c + Vector2(0, -4), 40.0, Look.TEAL)
		else:                                               # two fangs: the dogs' side has its own shape
			for s in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([c + Vector2(s * 9 - 8, -14), c + Vector2(s * 9 + 8, -14), c + Vector2(s * 9, 15)]), Look.CORAL)
		Style.draw_words(self, Vector2(r.position.x + 78, r.position.y + 48), who, 40, Look.PAPER)
		var x := r.position.x + 100.0 + Style.width(who, 40)
		for i in 3:
			var p := Vector2(x + i * 34.0, r.get_center().y)
			var loud := i == 2
			if i < round_now:
				draw_circle(p, 11.0, Look.CORAL if loud else Look.MARIGOLD)
			else:
				draw_arc(p, 9.5, 0.0, TAU, 24, Look.CORAL if loud else Style.GREY, 3.5, true)
		Style.draw_words(self, Vector2(x + 96.0, r.position.y + 43), "LOUD", Style.SMALL, Look.CORAL if round_now >= 3 else Style.GREY)


## The short card that closes a fight: the turns taken, the biggest hit, the longest chain and the hearts lost.
## The player sees how well the fight went. It takes no input and leaves by itself.
class FightCard extends Control:
	var _rows: Array = []

	func set_result(turns: int, biggest: int, chain: int, hearts_lost: int, seconds := 2.4) -> void:
		_rows = [["TURN" if turns == 1 else "TURNS", str(turns)], ["BIGGEST HIT", str(biggest)], ["LONGEST CHAIN", str(chain)], ["HEART LOST" if hearts_lost == 1 else "HEARTS LOST", str(hearts_lost)]]
		custom_minimum_size = Vector2(800, 150)
		size = custom_minimum_size
		visible = true
		queue_redraw()
		if is_inside_tree():
			var t := create_tween()
			t.tween_interval(seconds)
			t.tween_callback(hide)

	func _draw() -> void:
		var r := Rect2(24, 0, size.x - 56, size.y - 12)
		Style.draw_plate(self, r, Look.INK, Look.MARIGOLD, 5, Look.TEAL)
		for i in _rows.size():
			var x := r.position.x + 48.0 + (i % 2) * 356.0
			var y := r.position.y + 54.0 + (i / 2) * 58.0
			var value := String(_rows[i][1])
			Style.draw_words(self, Vector2(x, y), value, 44, Look.MARIGOLD)
			Style.draw_words(self, Vector2(x + Style.width(value, 44) + 14.0, y - 4.0), String(_rows[i][0]), Style.SMALL, Look.PAPER)


## The whole display of a fight, laid out: the chips in a lower corner, whose turn it is at the top, the banner
## across the upper third, and the two prompts that show only when they apply. The card that closes the fight
## takes the chips' place, and every label over an animal is gone while it is up.
class Hud extends Control:
	var chips := FightChips.new()
	var turn := TurnPlate.new()
	var banner := Banner.new()
	var tag := Prompt.new()
	var end := Prompt.new()
	var card := FightCard.new()
	var _low := VBoxContainer.new()
	var _row := HBoxContainer.new()
	var _left := false
	var _cam: Camera3D
	var _bodies: Array = []

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_low.alignment = BoxContainer.ALIGNMENT_END
		_low.add_theme_constant_override("separation", 10)
		_low.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_low)
		_row.add_theme_constant_override("separation", 4)
		_low.add_child(_row)
		_row.add_child(tag)
		_row.add_child(end)
		_low.add_child(chips)
		_low.add_child(card)
		_side(false)
		tag.visible = false
		end.set_prompt("end", "end the turn")
		for pair: Array in [[turn, Control.PRESET_CENTER_TOP, 36.0], [banner, Control.PRESET_CENTER_TOP, 150.0]]:
			var box := CenterContainer.new()
			box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(box)
			Style.anchor(box, pair[1], Vector2(0, pair[2]))
			box.add_child(pair[0])
		card.visible = false
		card.visibility_changed.connect(_card_changed)
		turn.set_turn("Tux", true, 1)
		set_process(false)

	func _side(left: bool) -> void:
		_left = left
		Style.anchor(_low, Control.PRESET_BOTTOM_LEFT if left else Control.PRESET_BOTTOM_RIGHT)
		_row.alignment = BoxContainer.ALIGNMENT_BEGIN if left else BoxContainer.ALIGNMENT_END
		for c: Control in [chips, card]:
			c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if left else Control.SIZE_SHRINK_END

	# While the closing card is up nothing else of the fight is on screen, and no label shows from behind it.
	func _card_changed() -> void:
		var on := card.visible
		for c: Control in [chips, end, turn]:
			c.visible = not on
		if on:
			tag.visible = false
			banner.hide()
		if is_inside_tree():
			get_tree().call_group("pinned_labels", "set_shown", not on)

	## The fighters the display must never cover. The chips, and the closing card after them, then take the
	## lower corner that has no fighter under it. Without this call they stay in the lower right corner.
	func keep_off(cam: Camera3D, bodies: Array) -> void:
		_cam = cam
		_bodies = bodies
		set_process(true)
		_process(0.0)

	## The part of the screen the chips take, for a camera that frames the fight outside it.
	func clear_rect() -> Rect2:
		return _low.get_global_rect()

	func _process(_delta: float) -> void:
		if _cam == null:
			return
		var view := get_viewport_rect().size
		var box := _low.get_combined_minimum_size()
		var under := [0, 0]                                   # fighters under the right corner, under the left one
		for b: Variant in _bodies:
			if not is_instance_valid(b) or not (b as Node3D).is_inside_tree():
				continue
			var p := _cam.unproject_position((b as Node3D).global_position + Vector3(0, 0.6, 0))
			var body := Rect2(p - Vector2(90, 110), Vector2(180, 180))     # about the size of an animal on screen
			for i in 2:
				var x := 48.0 if i == 1 else view.x - 48.0 - box.x
				if body.intersects(Rect2(x, view.y - 36.0 - box.y, box.x, box.y)):
					under[i] += 1
		var now := 1 if _left else 0
		if under[now] > 0 and under[1 - now] < under[now]:     # it moves only when it must, and only to a better corner
			_side(not _left)

	## Offers Tag to another cat, or takes the offer away with "".
	func set_tag(cat_name: String) -> void:
		tag.visible = cat_name != ""
		if cat_name != "":
			tag.set_prompt("tag", "hand the go to " + cat_name)
