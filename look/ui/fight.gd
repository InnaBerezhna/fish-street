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
const Animal := preload("res://look/animals/animal.gd")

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
		if not visible:
			return
		var head := _head(at)
		var home := Vector2(head.x, at.y) - Vector2(size.x * 0.5 if foot < 0.0 else foot, size.y) + nudge
		position = home.clamp(area.position, (area.end - size).max(area.position)).round()
		_make_room(area)
		_moved(position - home.round(), head - position)

	# Where on the screen the label's animal has its head; `at` for a label that does not care.
	func _head(at: Vector2) -> Vector2:
		return at

	# Whether this label steps out of `other`'s way: by default the one that came first keeps its place.
	func _yields(_other: Pinned, other_first: bool) -> bool:
		return other_first

	# For a label that has to show which animal it belongs to: how far it was pushed, and where its animal is.
	func _moved(_by: Vector2, _to: Vector2) -> void:
		pass

	# Two animals close together: a label steps up over the ones placed before it, or down when there is no room above.
	func _make_room(area: Rect2) -> void:
		var placed: Array[Rect2] = []
		var first := true
		for other: Node in get_tree().get_nodes_in_group("pinned_labels"):
			if other == self:
				first = false
			elif _yields(other as Pinned, first) and (other as Pinned).visible and other.get_parent() == get_parent():
				placed.append(Rect2((other as Pinned).position, (other as Pinned).size))
		for panel: Node in get_tree().get_nodes_in_group("fight_panels"):
			if (panel as Control).is_visible_in_tree():
				placed.append((panel as Control).get_global_rect())
		var want := position.y
		for up: bool in [true, false]:
			position.y = want
			for i in placed.size():
				for r in placed:
					if r.intersects(Rect2(position, size)):
						position.y = r.position.y - size.y - 2.0 if up else r.end.y + 2.0
			if position.y >= area.position.y and position.y + size.y <= area.end.y:
				return


## The number that rises from a hit. The player reads how hard the hit landed. It stacks above the labels and the
## numbers before it, and leaves by itself.
class HitNumber extends Pinned:
	var _words := ""

	func set_hit(amount: int, seconds := 0.9) -> void:
		_words = str(amount)
		size = Vector2(Style.width(_words, 84) + 28.0, 92.0)
		custom_minimum_size = size
		queue_redraw()
		if is_inside_tree():
			var t := create_tween().set_ignore_time_scale(true)      # a hit-stop holds the street, not the number
			t.tween_property(self, "nudge", Vector2(0, -60), seconds).from(Vector2.ZERO).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_callback(queue_free)

	func _draw() -> void:
		Style.draw_words(self, Vector2(14, 76), _words, 84, Look.PAPER, 16, Vector2(6, 6))


## The number over a fighter or a dog in view, the one word for its next move, and what is known of its weak
## point. That second line shows only on the dog the player is aiming at, and for two seconds when it is first
## learned. The player reads it to choose which dog to land on and from how high.
class DogTag extends Pinned:
	const NUM := 68
	const LEARNED := 2.0
	const SHIELD := 24.0            # from one piece of a guard to the next, in pixels
	var number := 0
	var next_move := ""
	var marks := ""
	var strong := false
	var aimed := false
	var guard := 0                  # the pieces of a leader's guard that still stand, and
	var guard_full := 0             # how many it has. 0 draws none
	var _learn := 0.0
	const PUSHED := 24.0            # pixels from over its own head at which a tag gets its tie line
	var tie := Node2D.new()         # an ink line down to the dog, under every label so it covers no number
	var tie_to := Vector2.ZERO
	var tied := false

	func _init() -> void:
		super()
		tie.z_index = -1
		tie.draw.connect(_draw_tie)
		add_child(tie)

	func _head(at: Vector2) -> Vector2:
		var animal: Node = _target if _target.get("_head") != null or _target.get_child_count() == 0 else _target.get_child(0)
		var head: Variant = animal.get("_head")
		return _cam.unproject_position((head as Node3D).global_position) if head is Node3D else at

	# The dog nearest the camera keeps its tag right over its head; farther ones make room.
	func _yields(other: Pinned, other_first: bool) -> bool:
		if not other is DogTag or not is_instance_valid(other._target) or not other._target.is_inside_tree():
			return other_first
		var mine := _cam.global_position.distance_to(_target.global_position)
		var theirs := _cam.global_position.distance_to(other._target.global_position)
		return other_first if is_equal_approx(mine, theirs) else theirs < mine

	func _moved(by: Vector2, to: Vector2) -> void:
		var now := by.length() > PUSHED
		if now != tied or not to.is_equal_approx(tie_to):
			tied = now
			tie_to = to
			tie.queue_redraw()

	func _draw_tie() -> void:
		if not tied:
			return
		var from := Vector2(foot, size.y - 18.0)
		tie.draw_line(from, tie_to, Look.INK, 7.0, true)          # as heavy as the outline round the number
		tie.draw_circle(tie_to, 13.0, Look.INK, true, -1.0, true)
		tie.draw_circle(tie_to, 5.0, Look.PAPER, true, -1.0, true)

	## `next` is one word ("bite", "charge", "gets up"), "" in the street. `marks_words` is "weak to ?",
	## "weak to BAT" or "shrugs Claw". `is_strong` turns the number coral: more than this cat can beat from here.
	func set_dog(n: int, next := "", marks_words := "", is_strong := false) -> void:
		if marks != "" and marks_words != "" and marks_words != marks:
			_learn = LEARNED
			set_process(true)
		number = n
		next_move = next
		marks = marks_words
		strong = is_strong
		_fit()

	## A leader's guard: a row of small shields under its number, one for each piece, hollow when it is broken. The player counts what is left to break.
	func set_guard(left: int, whole: int) -> void:
		if [left, whole] != [guard, guard_full]:
			guard = left
			guard_full = whole
			_fit()

	## True on the one dog the player is aiming at.
	func set_aimed(on: bool) -> void:
		aimed = on
		_fit()

	func shows_marks() -> bool:
		return marks != "" and (aimed or _learn > 0.0)

	func _fit() -> void:
		var side := 0.0
		if next_move != "":
			side = maxf(side, Style.width(next_move.to_upper(), Style.SMALL) + 76.0)
		if shows_marks():
			side = maxf(side, Style.width(marks, Style.SMALL, Style.text_font()) + 78.0)
		size = Vector2(maxf(Style.width(str(number), NUM) + 26.0 + side, guard_full * SHIELD + 12.0), 96.0 + (30.0 if guard_full > 0 else 0.0))
		custom_minimum_size = size
		foot = Style.width(str(number), NUM) * 0.5 + 6.0     # the number stands over the dog, the words beside it
		queue_redraw()

	func _process(delta: float) -> void:
		super(delta)
		if _learn > 0.0:
			_learn -= delta
			if _learn <= 0.0:
				_fit()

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
		for i in guard_full:
			var c := Vector2(18.0 + i * SHIELD, 108.0)
			var shield := PackedVector2Array([c + Vector2(-9, -11), c + Vector2(9, -11), c + Vector2(9, 2), c + Vector2(0, 12), c + Vector2(-9, 2)])
			var rim := shield.duplicate()
			rim.append(shield[0])
			draw_polyline(rim, Look.INK, 8.0, true)
			draw_colored_polygon(shield, Look.PAPER if i < guard else Look.INK)
			if i >= guard:
				draw_polyline(rim, Style.GREY, 2.0, true)
		if shows_marks():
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

	func _init() -> void:
		super()
		add_to_group("outcome_on_dog")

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
	var teeth := false             # the dog bites back at this move: a coral plate beside its name
	var button_name := ""
	var _shake := 0.0
	var _refusing := false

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

	## Shows the chip for a moment and shakes it: the move was pressed and cannot be used, and the line says why.
	func shake() -> void:
		_refusing = true
		visible = true
		var t := create_tween()
		t.tween_method(func(v: float) -> void:
			_shake = sin(v * 30.0) * 9.0 * (1.0 - v)
			queue_redraw(), 0.0, 1.0, 0.3)
		t.tween_interval(1.2)
		t.tween_callback(func() -> void:
			_refusing = false
			queue_redraw())

	## The line shows on every chip: what the move would do now, or why it cannot be used. (The first playtest could not read the chips when
	## only the one in focus spoke and the others came and went.)
	func says() -> bool:
		var on_dog := move == "pounce" and is_inside_tree() and get_tree().get_nodes_in_group("outcome_on_dog").any(
			func(n: Node) -> bool: return (n as Control).is_visible_in_tree())
		return (_refusing or not on_dog) and result != ""

	## How wide the chip has to be.
	func wanted() -> float:
		var top := 24.0 + Style.badge_width(button_name, 38.0) + 52.0 + Style.width(move.to_upper(), 28) + 24.0
		return top + 40.0

	func _draw() -> void:
		var r := Rect2(16.0 + _shake, 2.0 if says() else 17.0, size.x - 40.0, size.y - 12.0 if says() else 54.0)
		var bg: Color = Look.MARIGOLD if hot else (Look.INK if usable else Style.DIM)
		var border: Color = Look.INK if hot else (Look.MARIGOLD if usable else Style.GREY)
		Style.draw_plate(self, r, bg, border, 4, Look.TEAL if usable else CLEAR)
		var alpha := 1.0 if usable else 0.55
		var bw := Style.draw_badge(self, Vector2(r.position.x + 24, r.position.y + 27), button_name, 38.0, alpha)
		var title: Color = Look.INK if hot else (Look.PAPER if usable else Style.GREY)
		Style.draw_move(self, Vector2(r.position.x + 24 + bw + 27, r.position.y + 27), 30.0, move, Look.INK if hot else (Look.MARIGOLD if usable else Style.GREY))
		Style.draw_words(self, Vector2(r.position.x + 24 + bw + 52, r.position.y + 38), move.to_upper(), 28, title)
		if teeth and usable:
			var at := Vector2(r.position.x + 24 + bw + 66 + Style.width(move.to_upper(), 28), r.position.y + 9)
			Style.draw_plate(self, Rect2(at, Vector2(Style.width("BITES", 26) + 46, 36)), Look.CORAL, Look.INK, 3, CLEAR)
			draw_colored_polygon(PackedVector2Array([at + Vector2(12, 9), at + Vector2(24, 9), at + Vector2(18, 25)]), Look.INK)
			Style.draw_words(self, at + Vector2(32, 27), "BITES", 26, Look.INK)
		var line: Color = Look.INK if hot else (Look.MARIGOLD if usable else Look.PAPER)
		if says():
			var f := Style.text_font()
			var words := result
			while Style.width(words, Style.SMALL, f) > r.size.x - 30.0 and words.contains(" "):
				words = words.trim_suffix("...").rsplit(" ", true, 1)[0] + "..."
			Style.draw_words(self, Vector2(r.position.x + 18, r.position.y + 71), words, Style.SMALL, line, 0, Vector2.ZERO, f)


## The four moves in a block of two by two, each always in its own place: claw, bat, yowl, pounce. Each shows its button, its name and the
## live result. The player reads them to pick the move that puts a dog on its back.
class FightChips extends Control:
	signal pressed(move: String)
	const WIDE := 400.0            # one width in every state, so no chip ever moves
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

	# Each move has its own place; one that cannot be used leaves its place empty.
	func _layout() -> void:
		var w := WIDE
		var h := 96.0
		var at := {"claw": Vector2.ZERO, "bat": Vector2(w - 16, 0), "yowl": Vector2(0, h - 6), "pounce": Vector2(w - 16, h - 6)}
		for m: String in MOVES:
			var c: MoveChip = chips[m]
			c.position = at[m]
			c.custom_minimum_size.x = w
			c.size.x = w
			c.queue_redraw()
		custom_minimum_size = Vector2(w * 2 - 16, h * 2 - 6)
		size = custom_minimum_size

	## What one move would do now. A move that cannot be used stays in its place, dim, with `result` as why.
	func set_chip(move: String, result: String, usable := true, hot := false, teeth := false) -> void:
		var c: MoveChip = chips[move]
		c.result = result
		c.usable = usable
		c.hot = hot
		c.teeth = teeth
		c.visible = true
		_layout()

	## The player pressed a move that cannot be used: the chip shakes and its line already says why.
	func refuse(move: String) -> void:
		(chips[move] as MoveChip).shake()
		_layout()


## A button and a few words: Tag, the end of the turn, or a hint near the bottom of the screen.
## The player reads which button does the thing named.
class Prompt extends Control:
	signal pressed
	var action := ""
	var words := ""
	var danger := false             # coral: pressing this now would hurt

	func _init() -> void:
		add_to_group("button_names")

	## `which` is a key of Style.NAMES ("tag", "end", "bait") or "" for words alone.
	func set_prompt(which: String, what: String) -> void:
		action = which
		words = what
		danger = false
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
		Style.draw_plate(self, Rect2(10, 0, size.x - 26, size.y - 8), Look.CORAL if danger else Look.INK, Look.INK if danger else Look.PAPER, 3, CLEAR)
		var x := 30.0
		if action != "":
			x += Style.draw_badge(self, Vector2(x, 26), Style.button(action), 40.0) + 14.0
		Style.draw_words(self, Vector2(x, 36), words, Style.SMALL, Look.INK if danger else Look.PAPER, 0, Vector2.ZERO, Style.text_font())


## The slanted banner: how the fight started, AGAIN, WEAK POINT, and the pile-on on offer.
## The player learns at a glance that they go again, or that every cat can leap now.
class Banner extends Control:
	signal taken
	var word := ""
	var sub := ""
	var action := ""
	var big := Style.HUGE           # the size of the big word
	var _queue: Array = []
	var _tween: Tween

	func _init() -> void:
		add_to_group("button_names")
		visible = false

	## `line` is a few words under the big one. `which` ("pile") shows that action's button and keeps the banner
	## up until hide() is called; without it the banner leaves after `seconds`. One banner shows at a time: a new
	## one waits for the timed one on screen to leave.
	func set_banner(words: String, line := "", which := "", seconds := 1.1) -> void:
		if visible and _tween != null and _tween.is_running() and action == "":
			_queue.append([words, line, which, seconds])
			return
		word = words.to_upper()
		sub = line
		action = which
		big = mini(Style.HUGE, int(Style.HUGE * 1500.0 / Style.width(word, Style.HUGE)))      # a long name must not leave the screen
		_fit()
		visible = true
		if is_inside_tree():
			scale = Vector2(1.25, 1.25)
			_tween = create_tween().set_ignore_time_scale(true)
			_tween.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if action == "":
				_tween.tween_interval(seconds)
				_tween.tween_callback(_next)

	func _next() -> void:
		_tween = null
		hide()
		if not _queue.is_empty():
			callv("set_banner", _queue.pop_front())

	## Takes the banner and every waiting one off the screen.
	func clear() -> void:
		_queue.clear()
		if _tween != null:
			_tween.kill()
		hide()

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
## The player sees whether they can still act. At the second round it says LOUD NEXT: finish now, or a third round
## spends a step of the day's light and brings more dogs.
class TurnPlate extends Control:
	var who := ""
	var cats := true
	var round_now := 1
	## False hides the three steps and the LOUD words, for a game with no LOUD rule.
	var loud_steps := true:
		set(on):
			loud_steps = on
			set_turn(who, cats, round_now)

	## `name_words` is the cat that has the go, or "DOGS". The third round is the loud one.
	func set_turn(name_words: String, cats_side: bool, round_number: int) -> void:
		who = name_words.to_upper()
		cats = cats_side
		round_now = round_number
		var loud := "" if round_now < 2 else ("LOUD NEXT" if round_now == 2 else "LOUD")
		var steps := 229.0 if loud == "" else 252.0 + Style.width(loud, Style.SMALL)
		custom_minimum_size = Vector2(Style.width(who, 40) + (steps if loud_steps else 130.0), 76.0)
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
		if not loud_steps:
			return
		for i in 3:
			var p := Vector2(x + i * 34.0, r.get_center().y)
			var loud := i == 2
			if i < round_now:
				draw_circle(p, 11.0, Look.CORAL if loud else Look.MARIGOLD)
			else:
				draw_arc(p, 9.5, 0.0, TAU, 24, Look.CORAL if loud else Style.GREY, 3.5, true)
		if round_now >= 2:
			Style.draw_words(self, Vector2(x + 96.0, r.position.y + 43), "LOUD NEXT" if round_now == 2 else "LOUD", Style.SMALL, Look.CORAL)


## The cats of a fight, one row each: who it is, its hearts, and whether it still has its Pounce and its paw move this round. The bright row is
## the cat in hand. The player sees who can still act, and who is one bite from out. Hidden while Tux is alone.
class PartyPlate extends Control:
	const HIGH := 58.0
	var rows: Array = []

	## Each row: {"name", "hearts", "whole": hearts at the start, "jump", "paw", "now"}.
	func set_party(party: Array) -> void:
		if party == rows:
			return
		rows = party
		visible = rows.size() > 1
		custom_minimum_size = Vector2(500, rows.size() * HIGH)
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		for i in rows.size():
			var row: Dictionary = rows[i]
			var r := Rect2(14, i * HIGH, size.x - 40, HIGH - 8)
			var out: bool = row.hearts <= 0
			Style.draw_plate(self, r, Look.INK, Look.MARIGOLD if row.now else (Style.GREY if out else Look.TEAL), 5 if row.now else 3, Look.TEAL if row.now else CLEAR)
			var ink: Color = Look.MARIGOLD if row.now else (Style.GREY if out else Look.PAPER)
			Style.draw_words(self, Vector2(r.position.x + 22, r.position.y + 34), String(row.name).to_upper(), Style.SMALL, ink)
			for h: int in row.whole:
				Style.draw_heart(self, Vector2(r.position.x + 262 + h * 30, r.get_center().y), 24.0, "full" if h < row.hearts else "lost")
			for k in 2:
				var left: bool = [row.jump, row.paw][k] and not out
				Style.draw_move(self, Vector2(r.end.x - 74 + k * 42, r.get_center().y), 28.0, ["pounce", "claw"][k], Look.MARIGOLD if left else Color(Style.GREY, 0.45))


## The short card that closes a fight: the turns taken, the biggest hit, the longest chain and the hearts lost.
## The player sees how well the fight went. It takes no input and leaves by itself.
class FightCard extends Control:
	var _rows: Array = []

	func set_result(turns: int, biggest: int, chain: int, hearts_lost: int, seconds := 2.7) -> void:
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


## The slanted marigold band with the acting cat's narrowed eyes. It slides across the top of the screen when a
## fight starts, on AGAIN and on the pile-on: the player sees who goes. It takes no input, and it stays above the
## line the labels over animals never cross.
class EyesCut extends Control:
	const HIGH := 118.0
	const WIDE := 1100.0
	var _view := SubViewport.new()
	var _cam := Camera3D.new()
	var _cat: Node3D
	var _tween: Tween

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(WIDE, HIGH)
		visible = false
		_view.size = Vector2i(int(WIDE), int(HIGH))
		_view.own_world_3d = true
		_view.transparent_bg = true
		_view.msaa_3d = Viewport.MSAA_8X
		_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(_view)
		var light := DirectionalLight3D.new()
		light.rotation = Vector3(-0.6, 0.3, 0)
		_view.add_child(light)
		_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		_view.add_child(_cam)

	## `who` is a cat of the look kit ("tux", "grey", "tom", "old", "kitten"). `hold` is how long it stays.
	func play(who := "tux", hold := 0.35) -> void:
		if _cat == null or _cat.get_child(0).kind != who:
			if _cat != null:
				_cat.free()
			_cat = Node3D.new()
			_view.add_child(_cat)
			var a: Node3D = Animal.make(who)
			_cat.add_child(a)
			a.feel.snap_heading(-PI * 0.5)                  # it looks out of the screen
			a.feel.sits = false
			a.feel.face_override = "angry"
			a.feel.settle()
			a.set_kept(true)
			_cam.size = 0.27 * a.size
			_cam.position = Vector3(0, 0.6 * a.size, 4)
		_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		visible = true
		var view := get_viewport_rect().size
		var mid := (view.x - WIDE) * 0.5
		if _tween != null:
			_tween.kill()
		position = Vector2(view.x, 0)
		_tween = create_tween().set_ignore_time_scale(true)
		_tween.tween_property(self, "position:x", mid, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_interval(hold)
		_tween.tween_property(self, "position:x", -WIDE - 60.0, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_tween.tween_callback(_done)

	func _done() -> void:
		visible = false
		_view.render_target_update_mode = SubViewport.UPDATE_DISABLED

	func _process(_delta: float) -> void:
		if visible and _cat != null:                          # the camera follows the head as the cat breathes
			var head: Node3D = _cat.get_child(0).get("_head")
			_cam.position.y = head.global_position.y
			_cam.position.x = head.global_position.x
			queue_redraw()

	func _draw() -> void:
		var lean := HIGH * Style.SKEW
		var pts := PackedVector2Array([Vector2(lean, -4), Vector2(WIDE, -4), Vector2(WIDE - lean, HIGH - 8), Vector2(0, HIGH - 8)])
		var block := pts.duplicate()
		for i in block.size():
			block[i] += Vector2(8, 8)
		draw_colored_polygon(block, Look.TEAL)
		draw_colored_polygon(pts, Look.MARIGOLD)
		var uv := PackedVector2Array()
		for p in pts:
			uv.append(p / Vector2(WIDE, HIGH))
		draw_colored_polygon(pts, Color.WHITE, uv, _view.get_texture())
		pts.append(pts[0])
		draw_polyline(pts, Look.INK, 6.0, true)


## The whole display of a fight, laid out: the chips in a lower corner, whose turn it is at the top, the banner
## across the upper third, and the two prompts that show only when they apply. The card that closes the fight
## takes the chips' place, and every label over an animal is gone while it is up.
class Hud extends Control:
	var chips := FightChips.new()
	var turn := TurnPlate.new()
	var banner := Banner.new()
	var tag := Prompt.new()
	var end := Prompt.new()
	var bait := Prompt.new()
	var card := FightCard.new()
	var party := PartyPlate.new()
	var eyes := EyesCut.new()
	var _low := VBoxContainer.new()
	var _row := VBoxContainer.new()      # the prompts, over the chips: bait, tag, end of the turn
	var _left := false              # always false: the cluster lives in the lower right corner

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_low.alignment = BoxContainer.ALIGNMENT_END
		_low.add_theme_constant_override("separation", 10)
		_low.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_low)
		_row.add_theme_constant_override("separation", 4)
		_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_low.add_child(_row)
		for c: Prompt in [bait, tag, end]:
			c.size_flags_horizontal = Control.SIZE_SHRINK_END
			_row.add_child(c)
		_low.add_child(chips)
		_low.add_child(card)
		Style.anchor(_low, Control.PRESET_BOTTOM_RIGHT)
		for c: Control in [chips, card]:
			c.size_flags_horizontal = Control.SIZE_SHRINK_END
		for c: Control in [turn, bait, tag, end] + chips.chips.values():
			c.add_to_group("fight_panels")
		tag.visible = false
		bait.visible = false
		end.set_prompt("end", "end the turn")
		for pair: Array in [[turn, Control.PRESET_CENTER_TOP, 36.0], [banner, Control.PRESET_CENTER_TOP, 150.0]]:
			var box := CenterContainer.new()
			box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(box)
			Style.anchor(box, pair[1], Vector2(0, pair[2]))
			box.add_child(pair[0])
		add_child(party)
		Style.anchor(party, Control.PRESET_BOTTOM_LEFT, Vector2(48, 112))      # the hints have the line under it
		party.visible = false
		add_child(eyes)
		card.visible = false
		card.visibility_changed.connect(_card_changed)
		turn.set_turn("Tux", true, 1)

	# While the closing card is up nothing else of the fight is on screen, and no label shows from behind it.
	func _card_changed() -> void:
		var on := card.visible
		for c: Control in [chips, end, turn]:
			c.visible = not on
		if on:
			party.set_party([])
			tag.visible = false
			bait.visible = false
			banner.clear()
		if is_inside_tree():
			get_tree().call_group("pinned_labels", "set_shown", not on)

	## Kept so older callers still run; the cluster no longer moves. Frame the camera outside clear_rect().
	func keep_off(_cam: Camera3D, _bodies: Array) -> void:
		pass

	func _process(_delta: float) -> void:
		pass

	## The part of the screen the chips and prompts take.
	func clear_rect() -> Rect2:
		return _low.get_global_rect()

	## The end of the turn. `risk` says what ending now would cost ("on the hound's line") and turns it coral.
	func set_end_turn(risk := "") -> void:
		end.set_prompt("end", "end the turn" if risk == "" else "end: " + risk)
		end.danger = risk != ""

	## Offers to drop a small fish, or takes the offer away with 0.
	func set_bait(fish_left: int, lure := true, eat := false) -> void:
		bait.visible = fish_left > 0
		if fish_left > 0:
			bait.set_prompt("bait", ("tap: drop a fish, hold: eat it (%d)" if lure and eat else ("hold: eat a fish (%d)" if eat else "drop a fish (%d)")) % fish_left)

	## Slides the eyes across the top: call it when a fight starts, on AGAIN and on the pile-on.
	func cut_in(who := "tux", hold := 0.35) -> void:
		eyes.play(who, hold)

	## Offers Tag to another cat, or takes the offer away with "".
	func set_tag(cat_name: String) -> void:
		tag.visible = cat_name != ""
		if cat_name != "":
			tag.set_prompt("tag", "hand the go to " + cat_name)
