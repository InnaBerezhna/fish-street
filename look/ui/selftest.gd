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
	await _promises()
	await _budget()
	await _cluster()
	await _gaps()
	await _devices()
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
	for step: int in [0, 3]:
		var order := Fight.OrderStrip.new()
		order.set_order([{"name": "Tux", "cat": true, "now": true, "done": false}, {"name": "hound", "cat": false, "now": false, "done": false}], step)
		made.append(order)
	var boss := Fight.BossBar.new()
	boss.set_boss(9, 18, 2, 6, true)
	boss.set_hit({"dealt": 3, "pieces": 1})
	made.append(boss)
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
	var build := Hud.Build.new()
	build.set_build(4, 0, 2, ["hit", "hit", "leap?"], "push", "leap")
	made.append(build)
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
	film.line.set_line("the kitten", "Which way?")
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


# The promises added for play: labels step apart, one banner at a time, the end card waits for the last frame,
# the street's receipts stay small, and the eyes and hit numbers build.
func _promises() -> void:
	var cam := Camera3D.new()
	root.add_child(cam)
	var body := Node3D.new()
	body.position = Vector3(0, 0, -10)
	root.add_child(body)
	var holder := Control.new()
	root.add_child(holder)
	var labels: Array[Control] = []
	for i in 3:
		var tag := Fight.DogTag.new()
		tag.set_dog(4 + i, "bite", "weak to ?")
		holder.add_child(tag)
		tag.pin(cam, body)
		labels.append(tag)
	var hit := Fight.HitNumber.new()
	hit.set_hit(5, 60.0)
	holder.add_child(hit)
	hit.pin(cam, body)
	labels.append(hit)
	await frames(3)
	var apart := true
	for i in labels.size():
		for j in range(i + 1, labels.size()):
			apart = apart and not labels[i].get_global_rect().intersects(labels[j].get_global_rect())
	check(apart, "three tags and a hit number on one spot do not overlap")
	var banner := Fight.Banner.new()
	holder.add_child(banner)
	banner.set_banner("again", "", "", 0.3)
	banner.set_banner("weak point", "", "", 0.3)
	check(banner.word == "AGAIN", "a second banner waits for the first")
	await create_timer(0.6).timeout
	check(banner.word == "WEAK POINT" and banner.visible, "the waiting banner then shows")
	banner.clear()
	var hud := Fight.Hud.new()
	holder.add_child(hud)
	hud.cut_in("grey", 0.1)
	await frames(2)
	check(hud.eyes.visible and hud.eyes.get_global_rect().end.y <= Fight.Pinned.SAFE.y, "the eyes slide in above the line the labels never cross")
	await create_timer(0.6).timeout
	check(not hud.eyes.visible, "the eyes leave by themselves")
	var film := Cutscene.Layer.new()
	holder.add_child(film)
	var stack := Cards.Stack.new()
	root.add_child(stack)
	var end := Cards.EndCard.new()
	end.set_month("Tux walked out", ["a"], 4, 1, [], "7QF2-MARL", false, ["The grey cat stayed."])
	film.hold_last_frame(0.3)
	stack.push(end)
	await frames()
	check(stack.top() == null and not end.is_inside_tree(), "the end card is not drawn over the last frame")
	await create_timer(0.5).timeout
	check(stack.top() == end and _inside(end), "after the last frame the end card opens with one control focused")
	stack.pop()
	await frames()
	stack.free()
	holder.free()
	cam.free()
	body.free()


# What the player can see, counted by kind.
func _on_screen(node: Node, seen := {}) -> Dictionary:
	var kinds: Array[String] = []
	if node is Control and (node as Control).is_visible_in_tree():
		if node is Fight.DogTag:
			kinds.append("number")
			if node.next_move != "":
				kinds.append("next")
			if node.shows_marks():
				kinds.append("marks")
		elif node is Fight.MoveChip:
			kinds.append("move")
			if node.says():
				kinds.append("outcome")
		else:
			var named := {"hearts": Hud.Hearts, "light": Hud.Light, "days": Hud.DaysLeft, "fish": Hud.FishCount, "build": Hud.Build,
				"receipts": Hud.Receipts, "prompt": Fight.Prompt, "order": Fight.OrderStrip, "boss": Fight.BossBar, "banner": Fight.Banner, "card": Fight.FightCard,
				"eyes": Fight.EyesCut, "pounce": Fight.PounceChip}
			for kind: String in named:
				if is_instance_of(node, named[kind]):
					kinds.append(kind)
	for kind in kinds:
		seen[kind] = int(seen.get(kind, 0)) + 1
	for c in node.get_children():
		_on_screen(c, seen)
	return seen


func _within(seen: Dictionary, budget: Dictionary) -> bool:
	for kind: String in seen:
		if seen[kind] > budget.get(kind, 0):
			return false
	return true


func _tag(on: Node, number: int, next := "", marks := "") -> Fight.DogTag:
	var tag := Fight.DogTag.new()
	on.add_child(tag)
	tag.set_dog(number, next, marks)
	return tag


# The screen at rest holds only what the player uses at that moment, and more than the budget fails.
func _budget() -> void:
	var holder := Control.new()
	root.add_child(holder)
	var town := Hud.Town.new()
	town.seconds = 0.2
	holder.add_child(town)
	town.light.set_light(2)
	town.days.set_days(20)
	town.fish.set_fish(3)
	town.build.set_build(1, 0, 2, ["hit"])
	town.receipts.set_receipts(["a"])
	for n in [3, 4]:
		_tag(holder, n)
	await frames()
	check(town.days.visible and town.fish.visible and town.build.visible and town.receipts.visible, "a change shows the days, the fish, the build and the receipt")
	await create_timer(0.4).timeout
	var seen := _on_screen(holder)
	check(_within(seen, {"hearts": 1, "light": 1, "number": 2}), "the street at rest holds the hearts, the light and the numbers: %s" % seen)
	town.fish.set_fish(3)
	town.build.set_build(1, 0, 2, ["hit"])
	town.receipts.set_receipts(["a"])
	await frames()
	check(not (town.fish.visible or town.build.visible or town.receipts.visible), "the same numbers again show nothing")
	town.set_look(true)
	seen = _on_screen(holder)
	check(seen.has("days") and seen.has("fish") and seen.has("build") and seen.has("receipts"), "while look is held the player sees the lot")
	town.set_look(false)
	check(not town.days.visible, "letting look go clears it")
	for e: Array in [[true, 1.0], [false, 0.0]]:
		var pull := InputEventJoypadMotion.new()
		pull.axis = JOY_AXIS_TRIGGER_LEFT
		pull.axis_value = e[1]
		Input.parse_input_event(pull)
		await frames()
		check(town.days.visible == e[0], "the left trigger %s the look" % ("holds" if e[0] else "ends"))
	town.set_hint("pounce", "land on a dog")
	check(town.hint.visible, "a hint shows the first time")
	await create_timer(0.4).timeout
	town.set_hint("pounce", "land on a dog")
	check(not town.hint.visible, "and never again")

	town.set_fight(true)
	var hud := Fight.Hud.new()
	holder.add_child(hud)
	hud.chips.set_chip("pounce", "5 on 4: flat", true, true)
	hud.chips.set_chip("claw", "2 on 4: stands")
	hud.chips.set_chip("bat", "nothing loose", false)
	hud.chips.set_chip("yowl", "1 each, 2 hear")
	var tags := holder.get_children().filter(func(c: Node) -> bool: return c is Fight.DogTag)
	tags[0].set_dog(3, "charge", "weak to YOWL")
	tags[1].set_dog(4, "bite", "weak to ?")
	tags[1].set_aimed(true)
	await frames(3)
	seen = _on_screen(holder)
	check(_within(seen, {"hearts": 1, "order": 1, "boss": 1, "prompt": 1, "move": 4, "outcome": 4, "number": 2, "next": 2, "marks": 1}),      # every move keeps its place and its line: the first playtest could not read chips that came and went
		"a fight at rest is within its budget: %s" % seen)
	hud.chips.refuse("bat")
	var bat: Fight.MoveChip = hud.chips.chips["bat"]
	check(bat.visible and bat.says(), "a refused press shows the move and says why")
	await create_timer(1.8).timeout
	check(bat.visible and not bat.usable, "and it stays in its place, dim")
	tags[1].set_aimed(false)
	tags[0].set_dog(3, "charge", "weak to BAT")
	check(tags[0].shows_marks(), "a weak point just learned shows on its dog")
	tags[0]._process(Fight.DogTag.LEARNED + 0.1)
	check(not tags[0].shows_marks(), "for two seconds only")
	holder.free()


# Every prompt wears the device used last, and no screen wears both.
func _devices() -> void:
	var holder := Control.new()
	root.add_child(holder)
	var device := Device.new()
	holder.add_child(device)
	var hud := Fight.Hud.new()
	holder.add_child(hud)
	hud.set_board({"risk": "", "tag": "Grey"})
	hud.banner.set_banner("pile-on", "every dog is on its back", "pile")
	var hint := Fight.Prompt.new()
	holder.add_child(hint)
	hint.set_prompt("pounce", "land on a dog")
	var ring := Cutscene.SkipRing.new()
	holder.add_child(ring)
	ring.set_process(false)
	ring.set_held(true)
	var pause := Cards.Pause.new()
	holder.add_child(pause)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_X
	button.pressed = true
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 0.9
	var key := InputEventKey.new()
	key.keycode = KEY_D
	key.pressed = true
	for step: Array in [["a pad button", button, false], ["a key", key, true], ["a stick move", stick, false], ["a key", key, true]]:
		Input.parse_input_event(step[1])
		await frames()
		Style.drawn = []
		holder.propagate_call("queue_redraw")
		await frames(3)
		var drawn: Array = Style.drawn
		var caps: int = drawn.count("cap")
		check(drawn.size() > 15 and (caps == drawn.size() if step[2] else caps == 0),
			"after %s every one of the %d prompts is a %s" % [step[0], drawn.size(), "keycap" if step[2] else "pad shape"])
	Style.drawn = null
	holder.free()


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
# The fight's buttons: one corner and one place for each, and nothing on anything, in every state.
func _cluster() -> void:
	var stage := SubViewport.new()
	stage.size = Vector2i(1920, 1080)
	root.add_child(stage)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(0, 0, 10)
	cam.current = true
	var body := Node3D.new()
	stage.add_child(body)
	body.position = Vector3(5.5, -4.0, 0)                  # an animal under the cluster
	var hud := Fight.Hud.new()
	stage.add_child(hud)
	var tagged := _tag(stage, 8, "bite")
	var pounce := Fight.PounceChip.new()
	stage.add_child(pounce)
	pounce.set_pounce(6, 8, "not enough")
	var long := "8 on 12: it shrugs off the claw and gets up again"
	var states := {"all": [true, true, true, true, 3, "Grey", "pounce"], "one": [false, false, false, true, 0, "", ""],
		"long": [true, true, false, true, 1, "the big tomcat", "claw"], "refused": [true, false, false, false, 0, "Grey", "bat"]}
	var places := {}
	var bad := ""
	for state: String in states:
		var st: Array = states[state]
		for i in 4:
			var m: String = Fight.MOVES[i]
			hud.chips.set_chip(m, long, st[i], st[6] == m)
		hud.set_board({"risk": "a dog bites here", "tag": st[5], "fish": st[4], "lure": true})
		if state == "refused":
			hud.chips.refuse("bat")
		pounce.pin(cam, body, Vector3.ZERO)
		tagged.pin(cam, body, Vector3.ZERO)
		await frames(4)
		var shown: Array[Rect2] = []
		for c: Control in [hud.bait, hud.tag, hud.end] + hud.chips.chips.values():
			if not c.is_visible_in_tree():
				continue
			var r := c.get_global_rect()
			if c is Fight.MoveChip:                          # the drawn plate, not the whole slot
				r = Rect2(r.position + Vector2(16, 2 if c.says() else 17), Vector2(c.size.x - 40.0, c.size.y - 12.0 if c.says() else 54.0))
				if places.get(c.move, r.position.x) != r.position.x:
					bad += " %s moved in '%s'" % [c.move, state]
				places[c.move] = r.position.x
			for other in shown:
				if r.intersects(other):
					bad += " overlap in '%s' at %s" % [state, r]
			shown.append(r)
		for label: Control in [pounce, tagged]:
			for other in shown:
				if label.get_global_rect().intersects(other):
					bad += " %s label under the buttons in '%s'" % [label.get_class(), state]
		var corner := hud.chips.get_global_rect().end
		if places.get("corner", corner) != corner:
			bad += " corner moved in '%s'" % state
		places["corner"] = corner
		check(not hud.chips.chips["pounce"].says() or state == "refused", "the pounce's outcome is written once, on the dog ('%s')" % state)
	check(bad == "", "fight buttons: one corner, one place each, nothing overlaps%s" % bad)
	pounce.set_shown(false)
	hud.chips.set_chip("pounce", "6 on 8", true, true)
	check(hud.chips.chips["pounce"].says(), "with no chip on the dog the button says the pounce's outcome")
	stage.free()


# What the lab found missing: tie lines, no LOUD rule, a risky end of turn, a named row of hearts.
func _gaps() -> void:
	var stage := SubViewport.new()
	stage.size = Vector2i(1920, 1080)
	root.add_child(stage)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(0, 0, 14)
	cam.current = true
	var tags: Array = []
	for i in 3:
		var body := Node3D.new()
		stage.add_child(body)
		body.position = Vector3(i * 0.3, 0, 0)
		var t := _tag(stage, 4 + i, "bite")
		t.pin(cam, body)
		tags.append([t, body])
	await frames(4)
	var tied := 0
	var right := true
	for pair: Array in tags:
		var t: Fight.DogTag = pair[0]
		if t.tied:
			tied += 1
			var dog := cam.unproject_position((pair[1] as Node3D).position + Vector3(0, 1.5, 0))
			right = right and (t.position + t.tie_to).distance_to(dog) < 2.0
	check(tied >= 2 and right and not tags[0][0].tied, "of three dogs shoulder to shoulder, each pushed tag is tied to its own dog (%d tied)" % tied)
	var hud := Fight.Hud.new()
	stage.add_child(hud)
	var rows := [{"name": "Tux", "cat": true, "now": true, "done": false}, {"name": "leader", "cat": false, "now": false, "done": false}]
	hud.order.set_order(rows, 2)
	var with_words: float = hud.order.size.x
	hud.order.set_order(rows, 1)
	Style.drawn = null
	check(hud.order.size.x < with_words - 100.0, "far from the loud round the order of turns does not speak of it")
	hud.set_board({"risk": "a dog bites here"})
	check(hud.end.danger and hud.end.words == "end the turn: a dog bites here" and not hud.tag.visible and not hud.bait.visible, "an end of turn that would hurt is coral and says why")
	hud.set_board({"risk": "", "fish": 2, "lure": true})
	check(not hud.end.danger and hud.end.words == "end the turn" and hud.bait.visible, "a safe end of turn is not coral, and a fish that can be laid is offered")
	hud.set_board({"risk": "", "tag": "the big tomcat"})
	check(hud.tag.visible and hud.tag.words == "the big tomcat" and not hud.bait.visible, "with another cat beside him the Tag names it")
	hud.set_board({})
	check(not hud.end.visible and not hud.tag.visible and not hud.bait.visible, "on the dogs' side nothing is offered")
	hud.ring.close_on(cam, tags[0][1], 0.4, 0.1)
	check(hud.ring.visible, "the ring closes on an animal")
	for i in 90:
		if hud.ring.visible:
			await frames(1)
	check(not hud.ring.visible, "and is gone once it has shut")
	var hearts := Hud.Hearts.new()
	stage.add_child(hearts)
	hearts.set_hearts(2, 2)
	var bare: float = hearts.size.x
	hearts.set_caption("Grey")
	check(hearts.size.x > bare + 50.0, "a second row of hearts carries a name")
	stage.free()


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
		town.build.set_build(1, 2, 3, ["hit", "leap", "push"], "leap", "leap")
		town.receipts.set_receipts(["the terrier by the steps hates a yowl", "", "the hound at the well turns left", "the crow dives after its caw", "the pack comes down the stair lane"])
		town.set_hint("pounce", "jump, and land on a dog to hit it")
		town.set_look(true)
		var fight := Fight.Hud.new()
		stage.add_child(fight)
		fight.chips.set_chip("pounce", "5 on 8: on its back", true, true)
		fight.chips.set_chip("yowl", "1 each, 2 more hear")
		fight.set_board({"risk": "a dog bites here", "tag": "The big tomcat", "fish": 3, "eat": true})
		fight.order.set_order([{"name": "Tux", "cat": true, "now": false, "done": true}, {"name": "big tomcat", "cat": true, "now": true, "done": false}, {"name": "leader", "cat": false, "now": false, "done": false},
			{"name": "terrier", "cat": false, "now": false, "done": false}, {"name": "terrier", "cat": false, "now": false, "done": false}], 2)
		fight.boss.visible = true
		fight.boss.set_boss(18, 18, 6, 6, false)
		fight.banner.set_banner("The big tomcat's turn")
		await frames(3)
		var screen := Rect2(Vector2.ZERO, Vector2(canvas))
		var day: Array[Control] = [town.hearts, town.light, town.days, town.fish, town.build, town.receipts, town.hint]
		var battle: Array[Control] = [fight.chips, fight.tag, fight.end, fight.banner, fight.order, fight.boss, town.hearts, town.fish]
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


# The interface note's numbers: text of 27 pixels or more (18 at 720p), contrast of 4.5 to 1 or more.
func _rules() -> void:
	check(Style.SMALL >= 27, "the smallest play text is %d pixels at 1080p" % Style.SMALL)
	var pairs := {"cream on ink": [Look.PAPER, Look.INK], "marigold on ink": [Look.MARIGOLD, Look.INK], "ink on marigold": [Look.INK, Look.MARIGOLD],
		"ink on coral": [Look.INK, Look.CORAL], "ink on cream": [Look.INK, Look.PAPER], "cream on the dim plate": [Look.PAPER, Style.DIM],
		"grey on the dim plate": [Style.GREY, Style.DIM], "grey on ink": [Style.GREY, Look.INK], "teal on ink": [Look.TEAL, Look.INK], "coral on ink": [Look.CORAL, Look.INK]}
	for pair_name: String in pairs:
		var ratio := contrast(pairs[pair_name][0], pairs[pair_name][1])
		check(ratio >= 4.5, "%s has a contrast of %.1f to 1" % [pair_name, ratio])
