extends SceneTree
## godot --headless --path . --script res://game/screens/selftest.gd

const Screens := preload("res://game/screens/screens.gd")
const Cards := preload("res://look/ui/cards.gd")
const Style := preload("res://look/ui/style.gd")
const Look := preload("res://look/look.gd")

var fails := 0
var screens: Node
var heard: Array = []


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func frames(n := 3) -> void:
	for i in n:
		await process_frame


func send(e: InputEvent) -> void:
	for down: bool in [true, false]:
		var c := e.duplicate()
		c.set("pressed", down)
		Input.parse_input_event(c)
		await frames()


func key(code := KEY_ENTER) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	await send(e)


func pad(button := JOY_BUTTON_A) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	await send(e)


func card() -> Control:
	return screens._stack.top() if screens.up() else null


func focused() -> bool:
	var f := root.gui_get_focus_owner()
	return f != null and card() != null and card().is_ancestor_of(f)


func cards_in_tree() -> int:
	return root.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is Cards.Card).size()


func says(n: Node, words: String) -> bool:
	if n is Label and (n as Label).is_visible_in_tree() and (n as Label).text == words:
		return true
	return n.get_children().any(func(c: Node) -> bool: return says(c, words))


func _initialize() -> void:
	_run()


func _run() -> void:
	await frames()
	screens = Screens.new()
	root.add_child(screens)
	for s: String in ["play", "quit", "again", "stay", "resumed", "done"]:
		var note := func(a: Variant = null) -> void: heard.append(s if a == null else "%s:%s" % [s, a])
		screens.connect(s, note)
	check(not screens.up(), "nothing is up at the start")

	for press: Callable in [key, pad]:
		var by := "key" if press == key else "pad"
		heard.clear()
		screens.title()
		await frames()
		check(screens.up() and focused(), "%s: the title is up with a focused control" % by)
		await press.call()
		check(heard == ["play:"] and not screens.up() and cards_in_tree() == 0, "%s: accept plays and the title is gone" % by)

		heard.clear()
		screens.morning("the hound at the well turns left", ["a", "the hound at the well turns left"], "50%", 20, 2)
		await frames()
		check(focused() and says(card(), "the hound at the well turns left"), "%s: the morning card shows the receipt" % by)
		await press.call()
		check(heard == ["again"] and not screens.up(), "%s: accept says again" % by)

		heard.clear()
		screens.pause(["a"])
		await frames()
		check(paused and screens.up() and focused(), "%s: pause pauses the tree and has focus" % by)
		await press.call()
		check(heard == ["resumed"] and not paused and not screens.up(), "%s: resume clears the pause" % by)

		heard.clear()
		screens.end("Tux walked out", ["a", ""], 6, 3, [["times seen", "2"]], "7QF2")
		await frames()
		check(screens.up() and focused(), "%s: the end card is up with a focused control" % by)
		await press.call()
		check(heard == ["done"] and not screens.up(), "%s: accept says done" % by)

	heard.clear()
	screens.pause([])
	await frames()
	await key(KEY_ESCAPE)
	check(heard == ["resumed"] and not paused, "Esc resumes")
	for button: JoyButton in [JOY_BUTTON_B, JOY_BUTTON_START]:
		heard.clear()
		screens.pause([])
		await frames()
		await pad(button)
		check(heard == ["resumed"] and not paused, "pad button %d resumes" % button)

	screens.pause([])
	card().flashing.pressed.emit()
	screens.close()
	screens.pause([])
	check(card().flashing.on, "the pause card still says what was switched on")
	card().flashing.pressed.emit()
	screens.title()
	await frames()
	check(cards_in_tree() == 1 and card() is Cards.Title and not paused, "a second call leaves one card, and ends the pause")
	screens.close()
	check(not screens.up() and cards_in_tree() == 0, "close takes the card away")

	heard.clear()
	screens.morning("", [], "25%", 0, 11, true)
	await frames()
	var stay: Cards.HoldButton = card().stay_button
	stay.grab_focus()
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	Input.parse_input_event(a)
	await frames()
	stay.advance(stay.seconds)
	await frames()
	check(heard == ["stay"] and not screens.up(), "stay, held on the last day, says stay")

	screens.queue_free()
	await frames()
	Look.clear()
	Style.clear()
	print("RESULT failed=%d" % fails)
	quit(1 if fails > 0 else 0)
