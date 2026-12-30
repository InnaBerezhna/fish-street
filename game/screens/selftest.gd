extends SceneTree
## godot --headless --path . --script res://game/screens/selftest.gd

const Screens := preload("res://game/screens/screens.gd")
const Cards := preload("res://look/ui/cards.gd")
const Style := preload("res://look/ui/style.gd")
const Look := preload("res://look/look.gd")

const Track := preload("res://game/stay/track.gd")

class Game extends Node:            # the main scene, as far as the card reads it
	var track: Node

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

	screens.morning("", [], "25%", 0, 11, true)
	var plain: String = card()._warning.text
	check(plain.begins_with("Hold to stay") and plain.contains("cannot be undone"), "with no track beside it the last day's card keeps the kit's words")
	var game := Game.new()
	game.track = Track.new()
	game.track.process_mode = Node.PROCESS_MODE_DISABLED
	game.add_child(game.track)
	root.add_child(game)
	screens.reparent(game)
	screens.morning("", [], "25%", 0, 11, true)
	check(card()._warning.text.contains("waits at the corner"), "a month with no one way: the kitten waits at the corner")
	game.track.time.roofs = 10.0
	screens.morning("", [], "25%", 0, 11, true)
	check(card()._warning.text.contains("knows no dog yet") and card()._warning.text.ends_with(plain), "nothing taught: the kitten knows no dog yet, and the warning stands")
	for way: Array in [["roofs", "over the roofs"], ["ground", "along the ground"], ["dogs", "through the dogs"]]:
		game.track.time = {"roofs": 0.0, "ledges": 0.0, "ground": 0.0, "dogs": 0.0}
		game.track.time[way[0]] = 10.0
		game.track.kinds = ["terrier", "hound"]
		screens.morning("", [], "25%", 0, 11, true)
		var said: String = card()._warning.text
		check(said.contains(way[1]) and said.contains("terrier, hound") and said.ends_with(plain), "stay names the way and each dog: %s" % said.get_slice("\n", 0))
		await frames()
		check(root.get_visible_rect().encloses(card()._warning.get_global_rect()), "and the words are on the screen")
	screens.morning("", [], "25%", 3, 11)
	check(card()._warning.text == plain and not card()._warning.visible, "another day's card does not change")
	screens.close()

	game.queue_free()
	await frames()
	Look.clear()
	Style.clear()
	print("RESULT failed=%d" % fails)
	quit(1 if fails > 0 else 0)
