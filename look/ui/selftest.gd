extends SceneTree
## The self-test of the interface kit and the ground marks. It runs without a window and exits 1 on any failure.
##   Godot --headless --path . -s res://look/ui/selftest.gd
## It checks that every widget builds and draws with no error in the log, that every screen opens with one
## control focused and keeps the focus inside, that "stay" and the skip ring act only after the whole hold,
## that the button names follow the device, that nothing leaves the screen or overlaps at three screen shapes,
## and that the text sizes and contrasts keep the interface note's rules.

const Look := preload("res://look/look.gd")
const Style := preload("res://look/ui/style.gd")
const Device := preload("res://look/ui/device.gd")
const Fight := preload("res://look/ui/fight.gd")
const Hud := preload("res://look/ui/hud.gd")
const Cards := preload("res://look/ui/cards.gd")
const Cutscene := preload("res://look/ui/cutscene.gd")
const Marks := preload("res://look/marks/marks.gd")
const Flat := preload("res://look/marks/flat.gd")

var fails := 0
var checks := 0
var catcher := Catch.new()


## Counts every error and warning the engine logs, so a broken widget fails the test and not only the log.
class Catch extends Logger:
	var errors := 0
	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		errors += 1


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func frames(n := 2) -> void:
	for i in n:
		await process_frame


func press(action: String, down := true) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)
	await frames()


func _initialize() -> void:
	OS.add_logger(catcher)
	await frames()
	await _widgets()
	await _marks()
	await _screens()
	await _holds()
	await _names()
	await _layout()
	_rules()
	await frames()
	check(catcher.errors == 0, "no error was logged during the whole test (%d logged)" % catcher.errors)
	OS.remove_logger(catcher)
	Look.clear()
	Flat.clear()
	Style.clear()
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)


# Every widget is built, given data, put on screen and drawn, and no error may be logged.
func _widgets() -> void:
	var before := catcher.errors
	var holder := Control.new()
	root.add_child(holder)
	var cam := Camera3D.new()
	root.add_child(cam)
	var body := Node3D.new()
	body.position = Vector3(0, 0, -10)
	root.add_child(body)
	var made: Array[Control] = []
	var tag := Fight.DogTag.new()
	tag.set_dog(8, "bite", "weak to ?")
	made.append(tag)
	var tag2 := Fight.DogTag.new()
	tag2.set_dog(12, "ram", "shrugs Claw", true)
	made.append(tag2)
	var tag3 := Fight.DogTag.new()
	tag3.set_dog(4, "", "weak to YOWL")
	made.append(tag3)
	var pounce := Fight.PounceChip.new()
	pounce.set_pounce(5, 4, "flat")
	made.append(pounce)
	var chips := Fight.FightChips.new()
	chips.set_chip("pounce", "5 on 8: on its back", true, true)
	chips.set_chip("bat", "nothing loose in reach", false)
	made.append(chips)
	var prompt := Fight.Prompt.new()
	prompt.set_prompt("tag", "hand the go to Grey")
	made.append(prompt)
	for words: String in ["again", "weak point", "ambush"]:
		var banner := Fight.Banner.new()
		banner.set_banner(words)
		made.append(banner)
	var pile := Fight.Banner.new()
	pile.set_banner("pile-on", "every dog is on its back", "pile")
	made.append(pile)
	var turn := Fight.TurnPlate.new()
	turn.set_turn("Tux", true, 1)
	made.append(turn)
	var turn2 := Fight.TurnPlate.new()
	turn2.set_turn("dogs", false, 3)
	made.append(turn2)
	var card := Fight.FightCard.new()
	card.set_result(3, 11, 4, 1)
	made.append(card)
	var hearts := Hud.Hearts.new()
	hearts.set_hearts(1, 3, 1)
	made.append(hearts)
	for left in [3, 1, 0]:
		var light := Hud.Light.new()
		light.set_light(left)
		made.append(light)
	var fish := Hud.FishCount.new()
	fish.set_fish(3, true)
	made.append(fish)
	var finds := Hud.Finds.new()
	finds.set_finds(["hit", "leap?", ""], "push")
	made.append(finds)
	for days in [30, 0]:
		var left := Hud.DaysLeft.new()
		left.set_days(days)
		made.append(left)
	var receipts := Hud.Receipts.new()
	receipts.set_receipts(["the hound at the well turns left", "", "a line that is far too long to fit on one receipt of the strip at this size of text", "a", "b"])
	made.append(receipts)
	made.append(Hud.Town.new())
	made.append(Fight.Hud.new())
	var film := Cutscene.Layer.new()
	film.bars.set_bars(true, 0.0)
	film.line.set_line("the kitten", "He always came back before the lamps.")
	film.days.set_days(20)
	film.ring.set_held(true)
	made.append(film)
	for c in made:
		holder.add_child(c)
	tag.pin(cam, body)
	pounce.pin(cam, body, Vector3.ZERO)
	chips.refuse("bat")
	hearts.set_hearts(0, 3, 1)
	await frames(4)
	check(catcher.errors == before, "every widget builds, takes its data and draws with no error (%d widgets)" % made.size())
	check(tag.visible and tag.position != Vector2.ZERO, "a pinned tag follows its dog onto the screen")
	check(receipts.custom_minimum_size.x <= Hud.Receipts.WIDE + 40.0, "a receipt that is too long is cut to the strip and does not widen it")
	holder.free()
	cam.free()
	body.free()


func _marks() -> void:
	var before := catcher.errors
	var world := Node3D.new()
	root.add_child(world)
	var made: Array[Node] = [
		Marks.sight(world, Marks.arc(7.0, 1.1)), Marks.reach(world, 6.0), Marks.stand(world, true), Marks.stand(world, false),
		Marks.landing(world), Marks.bite(world, 2.2), Marks.charge(world, 5.0), Marks.death(world),
		Marks.round_marks(world, PackedVector3Array([Vector3.ZERO, Vector3(4, 0, 0), Vector3(4, 1, 3)])),
		Marks.round_marks(world, PackedVector3Array([Vector3.ZERO, Vector3(0, 0, 5)]), true),
		Marks.way_number(world, 20), Marks.way_number(world, 9, true)]
	var ring: MeshInstance3D = made[2]
	var same := Marks.stand(world, false, 0.8, ring)
	await frames()
	check(catcher.errors == before, "every mark builds with no error (%d marks)" % made.size())
	check(same == ring and ring.mesh.get_surface_count() == 1, "a mark can be filled again in place (the ring under the cat turns unsafe)")
	var step_marks: MeshInstance3D = made[8]
	check(step_marks.mesh.get_aabb().size.y > 0.5, "the marks of a round climb with the path")
	check(Marks.PAW >= 0.15 and Marks.PAW <= 0.3, "one mark of a round is the size of a paw (%.2f m)" % Marks.PAW)
	world.free()


func _inside(card: Control) -> bool:
	var owner := root.gui_get_focus_owner()
	return owner != null and card.is_ancestor_of(owner)


# Every screen opens with one control focused, keeps the focus inside whatever is pressed, and the stack
# gives the focus back to the screen below.
func _screens() -> void:
	var stack := Cards.Stack.new()
	root.add_child(stack)
	var morning := Cards.MorningCard.new()
	morning.set_morning("the hound at the well turns left", "50%", 20)
	var last := Cards.MorningCard.new()
	last.set_morning("", "less than 1%", 0, true, 11)
	var pause := Cards.Pause.new()
	pause.set_pause({"Music": 0.6}, {"shake": 0.7})
	var end := Cards.EndCard.new()
	end.set_month("Tux walked out", ["a", ""], 6, 3, [["times seen", "2"]], "7QF2-MARL")
	var screens := {"the morning-again card": morning, "the morning-again card of the last day": last, "the title": Cards.Title.new(), "the pause screen": pause, "the end card": end}
	for screen_name: String in screens:
		var card: Control = screens[screen_name]
		stack.push(card)
		await frames()
		check(_inside(card), "%s opens with one control focused" % screen_name)
		var first := root.gui_get_focus_owner()
		var kept := true
		var moved := false
		for action: String in ["ui_down", "ui_down", "ui_right", "ui_right", "ui_up", "ui_left", "ui_focus_next", "ui_focus_prev"]:
			for i in 9:
				await press(action)
				await press(action, false)
				kept = kept and _inside(card)
				moved = moved or root.gui_get_focus_owner() != first
		check(kept, "%s keeps the focus inside, whatever direction is pressed" % screen_name)
		if screen_name != "the morning-again card":
			check(moved, "%s lets the focus move between its controls" % screen_name)
		stack.pop()
		await frames()
	check(not is_instance_valid(last) or not last.is_inside_tree(), "a popped screen is gone")
	var low := Cards.MorningCard.new()
	stack.push(low)
	await frames()
	var top := Cards.Pause.new()
	stack.push(top)
	await frames()
	check(_inside(top) and stack.top() == top, "a screen pushed on top takes the focus")
	stack.pop()
	await frames()
	check(root.gui_get_focus_owner() == low.again_button, "the screen below gets its focus back")
	var slider: Cards.Notches = Cards.Notches.new("Music", 0.5)
	low.body.add_child(slider)
	var heard := [-1.0]
	slider.changed.connect(func(v: float) -> void: heard[0] = v)
	slider.grab_focus()
	await press("ui_right")
	await press("ui_right", false)
	check(is_equal_approx(heard[0], 0.6), "a slider moves one notch with right, by a controller or the keys")
	stack.pop()
	await frames()
	stack.free()


# "Stay" and the skip ring act only after the whole hold.
func _holds() -> void:
	var stack := Cards.Stack.new()
	root.add_child(stack)
	var card := Cards.MorningCard.new()
	card.set_morning("", "less than 1%", 0, true)
	var stayed := [0]
	card.stay.connect(func() -> void: stayed[0] += 1)
	stack.push(card)
	await frames()
	var button := card.stay_button
	check(button.visible and button.seconds >= 1.0, "the last day offers stay, and its hold is at least a second (%.1f s)" % button.seconds)
	button.set_process(false)                          # the test moves the clock itself
	button.hold_start()
	button.advance(button.seconds * 0.95)
	check(stayed[0] == 0, "stay held for 95 percent of its time does nothing")
	button.hold_stop()
	check(button.progress == 0.0, "letting go empties the hold")
	button.hold_start()
	button.advance(button.seconds * 0.5)
	button.advance(button.seconds * 0.49)
	check(stayed[0] == 0, "a second hold starts from nothing")
	button.advance(button.seconds * 0.02)
	button.advance(button.seconds)
	check(stayed[0] == 1, "stay fires once, after the whole hold")
	button.hold_stop()
	button.set_process(true)                           # now with the real button and the real clock
	button.grab_focus()
	await press("ui_accept")
	await create_timer(button.seconds * 0.5).timeout
	check(stayed[0] == 1 and button.progress > 0.2, "holding the accept button fills the hold and does not fire at half time")
	await press("ui_accept", false)
	check(stayed[0] == 1 and button.progress == 0.0, "a tap or a short press of stay does nothing")
	await press("ui_accept")
	await create_timer(button.seconds + 0.25).timeout
	check(stayed[0] == 2, "holding the accept button for the whole time stays")
	await press("ui_accept", false)
	card.set_morning("x", "50%", 20)
	check(not card.stay_button.visible, "a day that is not the last offers no stay")
	stack.pop()
	stack.free()
	var ring := Cutscene.SkipRing.new()
	root.add_child(ring)
	var skipped := [0]
	ring.skipped.connect(func() -> void: skipped[0] += 1)
	ring.set_process(false)
	ring.set_held(true)
	ring.advance(0.9)
	check(skipped[0] == 0 and ring.visible, "skip held for 0.9 seconds shows the ring and does not skip")
	ring.advance(0.2)
	check(skipped[0] == 1, "skip held for the whole second skips")
	ring.set_held(false)
	check(not ring.visible and ring.progress == 0.0, "letting go hides the ring")
	ring.free()


# The names of the buttons follow the device that was used last.
func _names() -> void:
	var device := Device.new()
	root.add_child(device)
	var chips := Fight.FightChips.new()
	root.add_child(chips)
	var prompt := Fight.Prompt.new()
	root.add_child(prompt)
	prompt.set_prompt("end", "end the turn")
	device.use(false)
	await frames()
	var wide_keys := prompt.custom_minimum_size.x
	check((chips.chips["pounce"] as Fight.MoveChip).button_name == "Space" and (chips.chips["yowl"] as Fight.MoveChip).button_name == "L", "with the keys the chips say Space, J, K, L")
	var e := InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_A
	e.pressed = true
	Input.parse_input_event(e)
	await frames()
	check(Style.pad, "a controller button switches the names to the controller")
	check((chips.chips["pounce"] as Fight.MoveChip).button_name == "A" and (chips.chips["claw"] as Fight.MoveChip).button_name == "X"
		and (chips.chips["bat"] as Fight.MoveChip).button_name == "Y" and (chips.chips["yowl"] as Fight.MoveChip).button_name == "B", "the chips rename at once to A, X, Y, B")
	check(prompt.custom_minimum_size.x != wide_keys, "a prompt fits itself again to the new name")
	var k := InputEventKey.new()
	k.keycode = KEY_J
	k.pressed = true
	Input.parse_input_event(k)
	await frames()
	check(not Style.pad and (chips.chips["pounce"] as Fight.MoveChip).button_name == "Space", "a key switches them back")
	for action: String in ["pounce", "claw", "bat", "yowl", "tag", "end", "pile", "bait", "pause", "again"]:
		if Style.NAMES[action][0] == "" or Style.NAMES[action][1] == "":
			check(false, "the action %s has a name on both devices" % action)
	device.free()
	chips.free()
	prompt.free()


# Nothing leaves the screen and nothing overlaps: at 16 by 9, at 21 by 9 and on a tall screen.
func _layout() -> void:
	for canvas: Vector2i in [Vector2i(1920, 1080), Vector2i(2560, 1080), Vector2i(1920, 1440)]:
		var stage := SubViewport.new()
		stage.size = canvas
		root.add_child(stage)
		var town := Hud.Town.new()
		stage.add_child(town)
		town.hearts.set_hearts(2, 4, 1)
		town.light.set_light(2)
		town.days.set_days(20)
		town.fish.set_fish(12, true)
		town.finds.set_finds(["hit", "leap", "push"], "leap")
		town.receipts.set_receipts(["the terrier by the steps hates a yowl", "", "the hound at the well turns left", "the crow dives after its caw", "the pack comes down the stair lane"])
		town.set_hint("pounce", "jump, and land on a dog to hit it")
		var fight := Fight.Hud.new()
		stage.add_child(fight)
		fight.chips.set_chip("pounce", "5 on 8: on its back", true, true)
		fight.chips.set_chip("yowl", "1 each, 2 more hear")
		fight.set_tag("Grey")
		fight.turn.set_turn("the big tomcat", true, 2)
		fight.banner.set_banner("weak point")
		await frames(3)
		var screen := Rect2(Vector2.ZERO, Vector2(canvas))
		var day: Array[Control] = [town.hearts, town.light, town.days, town.fish, town.finds, town.receipts, town.hint]
		var battle: Array[Control] = [fight.chips, fight.tag, fight.end, fight.banner, fight.turn, town.hearts, town.fish]
		var ok := true
		var why := ""
		for group: Array[Control] in [day, battle]:
			if group == battle:
				town.set_fight(true)
				await frames(3)
				ok = ok and not town.receipts.is_visible_in_tree() and town.hearts.is_visible_in_tree()
			for i in group.size():
				var a := group[i].get_global_rect()
				if not screen.encloses(a):
					ok = false
					why = "%s leaves the screen" % group[i].get_script().resource_path.get_file()
				for j in range(i + 1, group.size()):
					if a.intersects(group[j].get_global_rect()):
						ok = false
						why = "%s and %s overlap" % [a, group[j].get_global_rect()]
		check(ok, "at %d by %d nothing leaves the screen and nothing overlaps %s" % [canvas.x, canvas.y, why])
		check(town.hearts.get_global_rect().end.x > canvas.x - 120 and fight.chips.get_global_rect().end.x > canvas.x - 120, "at %d by %d the right corner stays at the right edge" % [canvas.x, canvas.y])
		stage.free()


static func _luminance(c: Color) -> float:
	var l := c.srgb_to_linear()
	return 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b


static func contrast(a: Color, b: Color) -> float:
	var la := _luminance(a)
	var lb := _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


# The interface note's numbers: text of 26 pixels or more, contrast of 4.5 to 1 or more.
func _rules() -> void:
	check(Style.SMALL >= 26, "the smallest play text is %d pixels at 1080p" % Style.SMALL)
	var pairs := {"cream on ink": [Look.PAPER, Look.INK], "marigold on ink": [Look.MARIGOLD, Look.INK], "ink on marigold": [Look.INK, Look.MARIGOLD],
		"ink on coral": [Look.INK, Look.CORAL], "ink on cream": [Look.INK, Look.PAPER], "cream on the dim plate": [Look.PAPER, Style.DIM],
		"grey on the dim plate": [Style.GREY, Style.DIM], "grey on ink": [Style.GREY, Look.INK], "teal on ink": [Look.TEAL, Look.INK], "coral on ink": [Look.CORAL, Look.INK]}
	for pair_name: String in pairs:
		var ratio := contrast(pairs[pair_name][0], pairs[pair_name][1])
		check(ratio >= 4.5, "%s has a contrast of %.1f to 1" % [pair_name, ratio])
