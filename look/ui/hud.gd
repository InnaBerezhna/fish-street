extends RefCounted
## The small display that is always on in the town: hearts, the light of the day, the fish, the build, the days
## left and the strip of receipts. `Town` lays them all out in the corners.
##     const Hud := preload("res://look/ui/hud.gd")
##     var hud := Hud.Town.new()
##     layer.add_child(hud)
##     game.hearts_changed.connect(hud.hearts.set_hearts)        # set once on connect, then only on events
## Nothing here reads the game: each widget has one function that sets its data and draws again only then.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")
const Fight := preload("res://look/ui/fight.gd")

const CLEAR := Color(0, 0, 0, 0)
const EDGE := Vector2(48, 36)          # how far the display stays from the edge of the screen


## Tux's hearts. The player reads how many bites are left, and which heart fear has taken for this morning.
class Hearts extends Control:
	var _full := 3
	var _total := 3
	var _fear := 0
	var _caption := ""

	## `full` of `total` hearts are left. `fear` of them are grey for this morning: a blank return's price.
	func set_hearts(full: int, total := 3, fear := 0) -> void:
		var hit := full < _full
		_full = full
		_total = total
		_fear = fear
		_fit()
		if hit and is_inside_tree():                         # a lost heart shakes the row once
			pivot_offset = size * 0.5
			var t := create_tween().set_ignore_time_scale(true)
			t.tween_property(self, "scale", Vector2(1.18, 1.18), 0.05)
			t.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	## A name before the row, for a second cat's hearts.
	func set_caption(words: String) -> void:
		_caption = words
		_fit()

	func _name_width() -> float:
		return 0.0 if _caption == "" else Style.width(_caption, Style.SMALL) + 18.0

	func _fit() -> void:
		custom_minimum_size = Vector2(_total * 70.0 + 6.0 + _name_width(), 68.0)
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		for i in _total:
			var state := "full" if i < _full else ("fear" if i >= _total - _fear else "lost")
			Style.draw_heart(self, Vector2(_name_width() + 38.0 + i * 70.0, 36.0), 58.0, state)
		if _caption != "":
			Style.draw_words(self, Vector2(4, 46), _caption, Style.SMALL, Look.PAPER, 8)


## The light of the day in three steps. The player sees how many steps are left to spend on a find, a cat or
## the old cat's round before dusk.
class Light extends Control:
	var _left := 3

	func _init() -> void:
		custom_minimum_size = Vector2(250, 80)
		size = custom_minimum_size

	## How many of the three steps are left. At 0 the plate shows the moon and the word DUSK.
	func set_light(left: int) -> void:
		_left = left
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(14, 0, size.x - 34, size.y - 10)
		Style.draw_plate(self, r, Look.INK, Look.MARIGOLD, 4, Look.TEAL)
		if _left <= 0:
			Style.draw_moon(self, Vector2(r.position.x + 48, r.get_center().y), 19.0)
			Style.draw_words(self, Vector2(r.position.x + 84, r.position.y + 47), "DUSK", 34, Look.PAPER)
			return
		for i in 3:
			Style.draw_sun(self, Vector2(r.position.x + 50.0 + i * 62.0, r.get_center().y), 27.0, i < _left)


## The small fish carried and the big fish. The player counts the bait and sees that the fish is in his mouth.
class FishCount extends Control:
	signal changed
	var _small := 0
	var _big := false

	func _init() -> void:
		set_fish(0)


	func set_fish(small: int, big := false) -> void:
		var new := small != _small or big != _big
		_small = small
		_big = big
		if new:
			changed.emit()
		custom_minimum_size = Vector2(Style.width(str(small), 40) + 292.0, 80.0)
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(14, 0, size.x - 34, size.y - 10)
		Style.draw_plate(self, r, Look.INK, Look.MARIGOLD, 4, Look.TEAL)
		Style.draw_fish(self, Vector2(r.position.x + 58, r.get_center().y), 60.0)
		Style.draw_words(self, Vector2(r.position.x + 98, r.position.y + 50), str(_small), 40, Look.MARIGOLD)
		var x := r.position.x + 118.0 + Style.width(str(_small), 40)
		draw_line(Vector2(x + 6, r.position.y + 14), Vector2(x - 6, r.end.y - 14), Style.GREY, 3.0, true)
		Style.draw_fish(self, Vector2(x + 74, r.get_center().y), 100.0, _big, Look.PAPER)


## The build: Hit, Leap and Push, each a word with its number. Under a number, a dot for each find kept of that
## mark (a ring while its condition does not hold) and claw marks for the scar. A paw print sits on the number
## the month is marked against. The player reads what to take next and what the marked way will ask.
class Build extends Control:
	signal changed
	const WORDS: Array[String] = ["hit", "leap", "push"]
	var _numbers: Array[int] = [0, 0, 2]
	var _finds: Array = []
	var _mark := ""
	var _scar := ""

	func _init() -> void:
		_fit()

	## A plate is as wide as its word and its number: a ham makes the Push two digits long.
	func _wide(i: int) -> float:
		return maxf(144.0, 52.0 + Style.width(WORDS[i].to_upper(), Style.SMALL) + Style.width(str(_numbers[i]), 40))

	func _fit() -> void:
		custom_minimum_size = Vector2(_wide(0) + _wide(1) + _wide(2) + 60.0, 96.0)
		size = custom_minimum_size

	## The game works the numbers out. `finds` are the kept ones: "hit", "leap", "push", with "?" after one whose
	## condition does not hold now ("leap?"). `mark` and `scar` are one of the three words, or "".

	func set_build(hit: int, leap: int, push: int, finds: Array = [], mark := "", scar := "") -> void:
		var new := [_numbers[0], _numbers[1], _numbers[2]] != [hit, leap, push] or _finds != finds or _mark != mark or _scar != scar
		_numbers = [hit, leap, push]
		_finds = finds
		_mark = mark
		_scar = scar
		if new:
			_fit()
			changed.emit()
		queue_redraw()

	func _draw() -> void:
		var left := 12.0
		for i in 3:
			var word := WORDS[i]
			var r := Rect2(left, 12, _wide(i), 52)
			left = r.end.x + 12.0
			Style.draw_plate(self, r, Look.INK, Look.MARIGOLD, 3, Look.TEAL, Style.SKEW, Vector2(4, 4))
			Style.draw_words(self, Vector2(r.position.x + 20, r.position.y + 35), word.to_upper(), Style.SMALL, Look.PAPER)
			var n := str(_numbers[i])
			Style.draw_words(self, Vector2(r.end.x - 18.0 - Style.width(n, 40), r.position.y + 40), n, 40, Look.MARIGOLD)
			var x := r.position.x + 22.0
			for f: Variant in _finds:
				if String(f).trim_suffix("?") != word:
					continue
				var c := Vector2(x, r.end.y + 17)
				draw_circle(c, 10.0, Look.INK)
				if String(f).ends_with("?"):
					draw_arc(c, 6.0, 0.0, TAU, 20, Style.GREY, 2.5, true)
				else:
					draw_circle(c, 7.0, Look.MARIGOLD)
				x += 24.0
			if _scar == word:
				draw_circle(Vector2(x + 4, r.end.y + 17), 13.0, Look.INK)
				Style.draw_slashes(self, Rect2(x - 7, r.end.y + 7, 22, 20), Look.PAPER)
			if _mark == word:
				var c := Vector2(r.end.x, r.position.y)
				draw_circle(c, 19.0, Look.INK)
				draw_circle(c, 16.0, Look.PAPER)
				Style.draw_paw(self, c + Vector2(0, -2), 24.0, Look.INK)


## How many days are left in the month. The player knows how many dusks are still to be given away.
class DaysLeft extends Control:
	signal changed                  # every call: a day starts
	var _days := 30

	func _init() -> void:
		set_days(30)

	## 30, 20, 10, or 0 for the last day.

	func set_days(days: int) -> void:
		changed.emit()
		_days = days
		var words := "LAST DAY" if days <= 0 else "DAYS LEFT"
		custom_minimum_size = Vector2((Style.width(str(days), 44) + 16.0 if days > 0 else 0.0) + Style.width(words, Style.SMALL) + 84.0, 80.0)
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(14, 0, size.x - 34, size.y - 10)
		Style.draw_plate(self, r, Look.INK, Look.MARIGOLD, 4, Look.TEAL)
		var x := r.position.x + 30.0
		if _days > 0:
			Style.draw_words(self, Vector2(x, r.position.y + 52), str(_days), 44, Look.MARIGOLD)
			x += Style.width(str(_days), 44) + 14.0
		Style.draw_words(self, Vector2(x, r.position.y + 46), "LAST DAY" if _days <= 0 else "DAYS LEFT", Style.SMALL, Look.PAPER)


## The strip of receipts: one short line for each return, the newest on top. A blank one is grey.
## The player reads what each death bought, and sees that a blank bought nothing and cost a heart.
class Receipts extends Control:
	signal changed                  # a new receipt
	const WIDE := 540.0
	var shown := 4                  # how many lines are drawn; the end card shows more
	var brief := false              # only the newest line: the street after a return
	var mark_newest := true         # the marigold edge on the top line
	var _lines: Array = []

	## Every receipt of the month, oldest first. "" is a blank.
	func set_receipts(lines: Array) -> void:
		var grew := lines.size() > _lines.size()
		_lines = lines
		fit()
		if grew:
			changed.emit()

	## Sizes the strip again, after `brief` or `shown` changed.
	func fit() -> void:
		var rows := mini(_lines.size(), 1 if brief else shown)
		custom_minimum_size = Vector2(WIDE + 40.0, rows * 50.0 + (34.0 if _lines.size() > shown and not brief else 0.0))
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		var f := Style.text_font()
		var n := _lines.size()
		for row in mini(n, 1 if brief else shown):
			var i := n - 1 - row
			var line := String(_lines[i])
			var blank := line == ""
			var newest := row == 0 and mark_newest
			var r := Rect2(12, row * 50.0, WIDE, 42)
			Style.draw_plate(self, r, Style.DIM if blank else Look.INK, Style.GREY if blank else Look.MARIGOLD, 3 if newest else 0, Look.TEAL if newest and not blank else CLEAR, Style.SKEW, Vector2(4, 4))
			var tag := str(i + 1)
			Style.draw_words(self, Vector2(r.position.x + 22, r.position.y + 31), tag, Style.SMALL, Look.PAPER if blank else Look.MARIGOLD)
			var x := r.position.x + 36.0 + Style.width(tag, Style.SMALL)
			if blank:                                         # a blank says so in words and wears the grey heart it cost
				Style.draw_heart(self, Vector2(x + 16, r.get_center().y + 1), 30.0, "fear")
				line = "nothing new"
				x += 42.0
			while Style.width(line, Style.SMALL, f) > r.end.x - x - 22.0 and line.contains(" "):
				line = line.substr(0, line.rfind(" ")).trim_suffix("...") + "..."
			Style.draw_words(self, Vector2(x, r.position.y + 30), line, Style.SMALL, Look.PAPER, 0, Vector2.ZERO, f)
		if n > shown and not brief:
			Style.draw_words(self, Vector2(34, shown * 50.0 + 24.0), "and %d before" % (n - shown), Style.SMALL, Look.PAPER, 6, Vector2.ZERO, f)


## The whole display of a day in the town. At rest only the hearts and the steps of light are on screen. The fish,
## the days, the build, the newest receipt and a hint each show for a few seconds when they change. While "look"
## is held (LT, or Tab) the player sees the lot. In a fight only the hearts stay.
class Town extends Control:
	signal looked(on: bool)          # show the pack's way and the other marks while it is true
	var hearts := Hearts.new()
	var light := Light.new()
	var days := DaysLeft.new()
	var fish := FishCount.new()
	var build := Build.new()
	var receipts := Receipts.new()
	var hint := Fight.Prompt.new()
	var seconds := 3.0               # how long a change stays on screen
	var learned := {}                # actions whose hint has been shown: save it with the game
	var _left := {}                  # widget: seconds still to show
	var _looking := false
	var _fight := false

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var left := _box(VBoxContainer.new(), Control.PRESET_TOP_LEFT, 14)
		left.add_child(fish)
		left.add_child(days)
		left.add_child(build)
		left.add_child(receipts)
		var top := _box(HBoxContainer.new(), Control.PRESET_CENTER_TOP, 6)
		top.add_child(light)
		var right := _box(VBoxContainer.new(), Control.PRESET_TOP_RIGHT, 14)
		right.add_child(hearts)
		var low := _box(HBoxContainer.new(), Control.PRESET_CENTER_BOTTOM, 0)
		low.add_child(hint)
		for c: Control in [fish, days, build, receipts]:
			c.changed.connect(_flash.bind(c))
		receipts.brief = true
		hearts.set_hearts(3)
		rest()

	func _box(box: BoxContainer, preset: int, gap: int) -> BoxContainer:
		for c: Control in [hearts, light, days, fish, build, receipts, hint]:
			c.size_flags_horizontal = Control.SIZE_SHRINK_END if c == hearts else Control.SIZE_SHRINK_BEGIN
		box.add_theme_constant_override("separation", gap)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(box)
		Style.anchor(box, preset, EDGE)
		return box

	func _flash(c: Control) -> void:
		_left[c] = seconds if c != hint else seconds * maxf(1.0, hint.words.length() / 35.0)      # a sentence stays as long as it takes to read
		_apply()

	## Takes everything that shows for a while off the screen.
	func rest() -> void:
		_left.clear()
		_apply()

	func _process(delta: float) -> void:
		if _left.is_empty():
			return
		for c: Control in _left.keys():
			_left[c] -= delta
			if _left[c] <= 0.0:
				_left.erase(c)
		_apply()

	func _apply() -> void:
		for c: Control in [fish, days, build, receipts, hint]:
			c.visible = not _fight and (_left.has(c) or (_looking and c != hint))
		light.visible = not _fight

	func set_fight(on: bool) -> void:
		_fight = on
		if on:
			set_look(false)
			_left.clear()
		_apply()

	## True while the look button is down. The town reads the button itself.
	func set_look(on: bool) -> void:
		on = on and not _fight
		if on == _looking:
			return
		_looking = on
		receipts.brief = not on
		receipts.fit()
		_apply()
		looked.emit(on)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:      # letting go of look is not heard then
			set_look(false)

	func _unhandled_input(e: InputEvent) -> void:
		if e is InputEventKey and e.keycode == KEY_TAB and not e.echo:
			set_look(e.pressed)
		elif e is InputEventJoypadMotion and e.axis == JOY_AXIS_TRIGGER_LEFT:
			set_look(e.axis_value > 0.5)

	## One short line near the bottom, with the button of `action`: shown once, the first time the action is
	## possible. "" hides it. Call hint_done(action) when the player does the thing.
	func set_hint(action: String, words: String) -> void:
		if words == "":
			_left.erase(hint)
			_apply()
		elif not learned.has(action):
			learned[action] = true
			hint.set_prompt(action, words)
			_flash(hint)

	func hint_done(action: String) -> void:
		learned[action] = true
		if hint.action == action:
			set_hint("", "")
