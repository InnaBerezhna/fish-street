extends RefCounted
## The small display that is always on in the town: hearts, the light of the day, the fish, the finds, the days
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

	## `full` of `total` hearts are left. `fear` of them are grey for this morning: a blank return's price.
	func set_hearts(full: int, total := 3, fear := 0) -> void:
		var hit := full < _full
		_full = full
		_total = total
		_fear = fear
		custom_minimum_size = Vector2(total * 70.0 + 6.0, 68.0)
		size = custom_minimum_size
		queue_redraw()
		if hit and is_inside_tree():                         # a lost heart shakes the row once
			pivot_offset = size * 0.5
			var t := create_tween()
			t.tween_property(self, "scale", Vector2(1.18, 1.18), 0.05)
			t.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		for i in _total:
			var state := "full" if i < _full else ("fear" if i >= _total - _fear else "lost")
			Style.draw_heart(self, Vector2(38.0 + i * 70.0, 36.0), 58.0, state)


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
	var _small := 0
	var _big := false

	func _init() -> void:
		set_fish(0)

	func set_fish(small: int, big := false) -> void:
		_small = small
		_big = big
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


## The three finds kept, each with the word of its mark, and the scar beside them.
## The player reads the build: which of the three numbers this month is growing.
class Finds extends Control:
	var _finds: Array = ["", "", ""]
	var _scar := ""

	func _init() -> void:
		set_finds(["", "", ""])

	## Each find is "hit", "leap", "push" or "" for an empty slot. A find whose condition does not hold now
	## ends in "?" ("leap?") and is drawn grey. `scar` is the mark of the scar, or "" for none.
	func set_finds(finds: Array, scar := "") -> void:
		_finds = finds
		_scar = scar
		custom_minimum_size = Vector2(3 * 112.0 + (150.0 if scar != "" else 0.0) + 30.0, 64.0)
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		for i in 3:
			var word := String(_finds[i]) if i < _finds.size() else ""
			var r := Rect2(12.0 + i * 112.0, 0, 100, 50)
			if word == "":
				Style.draw_plate(self, r, Style.DIM, Style.GREY, 3, CLEAR)
				continue
			var holds := not word.ends_with("?")
			Style.draw_plate(self, r, Look.INK if holds else Style.DIM, Look.MARIGOLD if holds else Style.GREY, 3, Look.TEAL if holds else CLEAR, Style.SKEW, Vector2(4, 4))
			var w := Style.width(word.to_upper(), Style.SMALL)
			Style.draw_words(self, Vector2(r.get_center().x - w * 0.5, r.position.y + 35), word.to_upper(), Style.SMALL, Look.MARIGOLD if holds else Look.PAPER)
		if _scar != "":
			var r := Rect2(12.0 + 3 * 112.0 + 6.0, 0, 138, 50)
			Style.draw_plate(self, r, Look.PAPER, Look.INK, 3, CLEAR)
			Style.draw_slashes(self, Rect2(r.position.x + 8, r.position.y + 9, 40, 32), Look.INK)
			Style.draw_words(self, Vector2(r.position.x + 52, r.position.y + 35), _scar.to_upper(), Style.SMALL, Look.INK)


## How many days are left in the month. The player knows how many dusks are still to be given away.
class DaysLeft extends Control:
	var _days := 30

	func _init() -> void:
		set_days(30)

	## 30, 20, 10, or 0 for the last day.
	func set_days(days: int) -> void:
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
	const WIDE := 540.0
	var shown := 4                  # how many lines are drawn; the end card shows more
	var _lines: Array = []

	## Every receipt of the month, oldest first. "" is a blank.
	func set_receipts(lines: Array) -> void:
		var grew := lines.size() > _lines.size() and not _lines.is_empty()
		_lines = lines
		custom_minimum_size = Vector2(WIDE + 40.0, mini(lines.size(), shown) * 50.0 + (34.0 if lines.size() > shown else 0.0))
		size = custom_minimum_size
		queue_redraw()
		if grew and is_inside_tree():                        # a new receipt slides in from the edge
			position.x -= 60.0
			create_tween().tween_property(self, "position:x", position.x + 60.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var f := Style.text_font()
		var n := _lines.size()
		for row in mini(n, shown):
			var i := n - 1 - row
			var line := String(_lines[i])
			var blank := line == ""
			var newest := row == 0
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
		if n > shown:
			Style.draw_words(self, Vector2(34, shown * 50.0 + 24.0), "and %d before" % (n - shown), Style.SMALL, Look.PAPER, 6, Vector2.ZERO, f)


## The whole display of a day in the town, laid out in the corners. On a wider screen the corners move outward.
class Town extends Control:
	var hearts := Hearts.new()
	var light := Light.new()
	var days := DaysLeft.new()
	var fish := FishCount.new()
	var finds := Finds.new()
	var receipts := Receipts.new()
	var hint := Fight.Prompt.new()

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var left := _box(VBoxContainer.new(), Control.PRESET_TOP_LEFT, 14)
		left.add_child(fish)
		left.add_child(finds)
		var gap := Control.new()
		gap.custom_minimum_size.y = 20
		left.add_child(gap)
		left.add_child(receipts)
		var top := _box(HBoxContainer.new(), Control.PRESET_CENTER_TOP, 6)
		top.add_child(days)
		top.add_child(light)
		var right := _box(VBoxContainer.new(), Control.PRESET_TOP_RIGHT, 14)
		right.add_child(hearts)
		var low := _box(HBoxContainer.new(), Control.PRESET_CENTER_BOTTOM, 0)
		low.add_child(hint)
		hint.visible = false
		hearts.set_hearts(3)

	func _box(box: BoxContainer, preset: int, gap: int) -> BoxContainer:
		for c: Control in [hearts, light, days, fish, finds, receipts, hint]:
			c.size_flags_horizontal = Control.SIZE_SHRINK_END if c == hearts else Control.SIZE_SHRINK_BEGIN
		box.add_theme_constant_override("separation", gap)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(box)
		Style.anchor(box, preset, EDGE)
		return box

	## In a fight only the hearts and the fish stay: the fight's own display takes the rest of the screen.
	func set_fight(on: bool) -> void:
		for c: Control in [light, days, finds, receipts]:
			c.visible = not on
		if on:
			hint.visible = false

	## Shows one short line near the bottom, with the button of `action` if it has one. "" hides it.
	func set_hint(action: String, words: String) -> void:
		hint.visible = words != ""
		if words != "":
			hint.set_prompt(action, words)
