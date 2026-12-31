extends SceneTree
## The whole game with a controller alone, then with a keyboard alone: only device events go in, and each check is
## something the player would see. The test itself only puts Tux beside a dog, sets the clock and picks the day.
##   godot --headless --fixed-fps 60 --path . --script res://game/pad/selftest.gd

const Keys := preload("res://game/input.gd")
const Style := preload("res://look/ui/style.gd")
const Cards := preload("res://look/ui/cards.gd")
const LIMIT_MS := 300000
const FULL_MOVE := 1.5            # tiles: less than this and the stick did not move him

# a button's name on the screen -> what must be bound for it to be true
const PAD := {"A": JOY_BUTTON_A, "B": JOY_BUTTON_B, "X": JOY_BUTTON_X, "Y": JOY_BUTTON_Y, "LB": JOY_BUTTON_LEFT_SHOULDER,
	"RB": JOY_BUTTON_RIGHT_SHOULDER, "Start": JOY_BUTTON_START, "Back": JOY_BUTTON_BACK, "RS": JOY_BUTTON_RIGHT_STICK}
const KEY := {"Space": KEY_SPACE, "J": KEY_J, "K": KEY_K, "L": KEY_L, "Shift": KEY_SHIFT, "Q": KEY_Q, "E": KEY_E, "Enter": KEY_ENTER,
	"F": KEY_F, "T": KEY_T, "Esc": KEY_ESCAPE, "R": KEY_R}
const ACTION := {"pounce": "jump", "end": "end_turn"}      # a prompt's name -> the game's action, where they differ
const STICK := {"left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0], "up": [JOY_AXIS_LEFT_Y, -1.0], "down": [JOY_AXIS_LEFT_Y, 1.0]}
const ARROW := {"left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN}

var failed := 0
var main: Node3D
var pad := true
var who := "pad"
var _stopped := false


func _init() -> void:
	_run.call_deferred()


## A script error stops _run without a word: then this ends the test.
func _process(_dt: float) -> bool:
	if Time.get_ticks_msec() > LIMIT_MS and not _stopped:
		_stopped = true
		print("FAIL  the test did not reach its end")
		print("RESULT failed=%d" % (failed + 1))
		quit(1)
	return false


func _run() -> void:
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await _frames(5)
	_tables()
	await _play(true)
	await _to_title()                                  # the keys play another month each time: a red line prints its number
	await _play(false)
	await _to_title()
	await _seed()

	print("RESULT failed=%d" % failed)
	_stopped = true
	paused = false
	main.free()
	preload("res://look/fx/fx.gd").clear()
	preload("res://look/look.gd").clear()
	Style.clear()
	root.get_node("Music").death()                    # quitting while the music plays makes Godot report its files as left over
	await process_frame
	OS.delay_msec(300)
	await process_frame
	quit(1 if failed > 0 else 0)


# ---------------------------------------------------------------- what is bound

func _tables() -> void:
	print("--- the buttons")
	who = "both"
	for action: String in Keys.KEYS:
		var events := InputMap.action_get_events(action)
		_ok(events.any(func(e: InputEvent) -> bool: return e is InputEventKey), "%s has a key" % action)
		if action != "pile":                           # LB and RB together, read by the fight
			_ok(events.any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton or e is InputEventJoypadMotion), "%s has a controller button" % action)
	for action: String in Keys.KEYS:                    # a second controller, or one plugged in again, has another number
		_ok(InputMap.action_get_events(action).all(func(e: InputEvent) -> bool: return e is InputEventKey or e.device == -1), "%s hears any controller" % action)
	for dir: String in STICK:
		_ok(InputMap.action_get_events(dir).any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton), "the d-pad moves Tux %s" % dir)
	for named: String in Style.NAMES:                  # accept and back are the cards' own, look is the display's
		if named in ["tap", "again"] and not InputMap.has_action(named):      # named for later: red below if the pause card lists one
			print("note  both: \"%s\" has a prompt name and no action yet" % named)
		elif not named in ["accept", "back", "look"]:
			_ok(InputMap.has_action(ACTION.get(named, named)), "the prompt name \"%s\" (%s, %s) has an action" % [named, Style.NAMES[named][0], Style.NAMES[named][1]])
	for action: String in Keys.KEYS:
		if not STICK.has(action):
			var named: Variant = ACTION.find_key(action)
			_ok(Style.NAMES.has(named if named != null else action), "the action %s has a prompt name" % action)
	for shown: Array in Cards.CONTROLS:                # the pause card's own list
		var named: String = shown[0]
		if named in ["move", "look", "pile"]:          # the stick, the display's own LT and Tab, and the pair
			continue
		var action: String = ACTION.get(named, named)
		if not InputMap.has_action(action):
			_ok(false, "the pause card lists \"%s\" on %s and %s, and the game has no such action" % [shown[1], Style.NAMES[named][0], Style.NAMES[named][1]])
			continue
		var events := InputMap.action_get_events(action)
		_ok(events.any(func(e: InputEvent) -> bool: return e is InputEventKey and e.physical_keycode == KEY[Style.NAMES[named][1]]), "%s is on the key its prompt names" % action)
		_ok(events.any(func(e: InputEvent) -> bool:
			if Style.NAMES[named][0] == "RT":
				return e is InputEventJoypadMotion and e.axis == JOY_AXIS_TRIGGER_RIGHT
			return e is InputEventJoypadButton and e.button_index == PAD[Style.NAMES[named][0]]), "%s is on the button its prompt names" % action)


# ---------------------------------------------------------------- one device, from the title to the end card

func _play(on: bool) -> void:
	pad = on
	who = "pad" if on else "keys"
	print("--- %s: the title" % who)
	var card := _card()
	_ok(card is Cards.Title and paused, "the title is up and the town waits")
	if not card is Cards.Title:
		return
	_ok(root.gui_get_focus_owner() == card.play_button, "PLAY has the focus")
	var slider: Cards.Notches = card.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is Cards.Notches)[0]
	for i in 2:
		await _push("down")
	_named("on the title")
	_ok(root.gui_get_focus_owner() == slider, "down twice goes past the seed to the music: %s" % _focus())
	slider.grab_focus()
	var notch := slider.notch
	await _push("left")
	_ok(slider.notch == notch - 1, "one push is one notch: %d to %d" % [notch, slider.notch])
	await _push("right")
	_ok(slider.notch == notch, "and one push back: %d" % slider.notch)
	for i in 2:
		await _push("up")
	_ok(root.gui_get_focus_owner() == card.play_button, "up twice is PLAY again: %s" % _focus())
	await _push("down")
	await _tap("accept")
	_ok(_card() == card, "%s on the seed field does not start the game" % Style.button("accept"))
	if _card() != card:
		return
	if not pad:
		await _tap("back")                             # while he types, Down is the field's own: Esc ends the typing
	await _push("down")
	_ok(root.gui_get_focus_owner() != card.seed_field, "and the seed field can be left again: %s" % _focus())
	await _push("up")
	await _push("up")
	_ok(root.gui_get_focus_owner() == card.play_button, "and up twice from the music is PLAY again: %s" % _focus())
	card.play_button.grab_focus()
	await _tap("accept")
	_ok(not main.screens.up() and not paused and main.opening, "PLAY starts the opening")

	print("--- %s: the opening" % who)
	await _moves()
	main.clock = main.PACK_COMES
	await _until(func() -> bool: return main.watch != null, 40.0)
	_ok(main.hunted and main.flow.killer != "" and main.watch == main.cats.kitten, "the pack comes, its bites kill him, and the kitten is left on the screen (a %s bit last)" % main.flow.killer)
	await _until(func() -> bool: return main.memory._director != null, 4.0)
	_ok(main.memory._director != null, "the death plays the cut-scene")
	await _frames(20)
	await _tap("pause")
	_ok(main.memory._director != null and main.memory._director.paused, "a tap of pause stops the film")
	await _tap("pause")
	_ok(main.memory._director != null and not main.memory._director.paused, "and a tap starts it")
	await _film_left()
	await _press("pause", true)
	await _frames(15)
	var film: Node = main.memory._director
	_ok(film != null and film._note.visible and film._note.text != "" and film._held > 0.0, "holding pause shows a word and the ring")
	_ok(film != null and Style.button("pause") in film._note.text, "and names the button: \"%s\"" % (film._note.text if film != null else ""))
	await _until(func() -> bool: return main.memory._director == null and main.index == 1 and not main.opening and main.cat.control, 6.0)
	await _press("pause", false)
	_ok(main.memory._director == null and not main.opening and main.index == 1, "holding pause skips it, and it is day 1")
	_ok(not main.screens.up() and not paused, "with no card in the way")

	print("--- %s: day 1" % who)
	await _wait(0.3)
	await _moves()
	await _pause_card()
	await _bait()
	await _fight()

	print("--- %s: the last day, and out" % who)
	main.day(4)
	await _wait(0.3)
	main._out("road")
	await _wait(0.5)
	if not main.screens.up():                          # the last frame, which takes no input (interface note, rule 17)
		await _tap("pause")
		_ok(not main.screens.up() and not paused, "the last frame takes no input: pause opens nothing over it")
		if _card() is Cards.Pause:
			await _tap("pause")
		await _until(func() -> bool: return main.screens.up(), 20.0)
	await _end_card()

	print("--- %s: the last day, and stay" % who)
	main.opening = false
	main.day(4)
	await _wait(0.3)
	await _die()
	card = _card()
	_ok(card is Cards.MorningCard and card.stay_button.is_visible_in_tree(), "the last day's card offers STAY")
	if not card is Cards.MorningCard:
		return
	await _push("right")
	_ok(root.gui_get_focus_owner() == card.stay_button, "right goes to STAY: %s" % _focus())
	card.stay_button.grab_focus()
	await _press("accept", true)
	await _wait(card.stay_button.seconds + 0.5)
	_ok(not main.screens.up(), "holding %s on STAY is taken, the clock runs at %.2f" % [Style.button("accept"), Engine.time_scale])
	await _press("accept", false)
	_ok(_card() != null or not paused, "and the game is not left frozen with no card")
	await _wait(1.0)
	await _press("pause", true)
	await _until(func() -> bool: return main.screens.up(), 4.0)
	await _press("pause", false)
	await _wait(0.5)
	await _end_card()


## The end card's one prompt, and the new month behind it.
func _end_card() -> void:
	var card := _card()
	_ok(card is Cards.EndCard, "the month ends on the end card")
	if not card is Cards.EndCard:
		return
	_ok(root.gui_get_focus_owner() == card.done_button, "its one prompt has the focus: %s" % _focus())
	var was := main.get_instance_id()
	await _tap("accept")
	await _until(func() -> bool: return current_scene != null and current_scene.get_instance_id() != was, 5.0)
	_ok(current_scene != null and current_scene.get_instance_id() != was, "it deals a new month")
	main = current_scene
	await _frames(5)
	_ok(main.opening and not main.screens.up() and not paused, "which starts in its opening")


## The player looks at another window during the film, and comes back.
func _film_left() -> void:
	var film: Node = main.memory._director
	if film == null:
		return
	root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _frames(5)
	_ok(film.paused and film._note.visible, "the film waits while the window is not in front")
	root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await _frames(5)
	_ok(not film.paused or Style.button("pause") in film._note.text, "back at the window it goes on, or says which button does: \"%s\"" % film._note.text)
	if film.paused:
		await _tap("pause")
	_ok(not film.paused, "a tap of pause goes on")


## A seed typed on the keyboard, then the controller's A.
func _seed() -> void:
	print("--- a typed seed")
	var card := _card()
	if not card is Cards.Title:
		return
	await _push("down")
	await _type("7")
	_ok(card.seed_field.text == "7", "typing works as soon as the seed field has the focus: \"%s\"" % card.seed_field.text)
	await _type("7")
	_ok(card.seed_field.text == "77", "and goes on: \"%s\"" % card.seed_field.text)
	pad = true
	who = "pad"
	var was := main.get_instance_id()
	await _tap("accept")
	await _frames(10)
	var at_once: bool = current_scene != null and current_scene.get_instance_id() != was
	print("      A in the field %s" % ("starts the seed" if at_once else "does not start it, the focus is on %s" % _focus()))
	if not at_once:
		await _push("up")
		_ok(root.gui_get_focus_owner() == card.play_button, "up from the field is PLAY: %s" % _focus())
		card.play_button.grab_focus()
		await _tap("accept")
		await _until(func() -> bool: return current_scene != null and current_scene.get_instance_id() != was, 5.0)
	main = current_scene
	await _frames(5)
	_ok(main.seed_value == 77 and main.opening and not main.screens.up(), "A on PLAY starts that seed: %d" % main.seed_value)


func _type(words: String) -> void:
	for c in words:
		for down: bool in [true, false]:
			var k := InputEventKey.new()
			k.keycode = OS.find_keycode_from_string(c)
			k.physical_keycode = k.keycode
			k.unicode = c.unicode_at(0)
			k.pressed = down
			Input.parse_input_event(k)
			await _frames(2)


func _moves() -> void:
	var from: Vector3 = main.cat.position
	await _press("left", true)
	await _wait(0.5)
	await _press("left", false)
	var far := Vector2(main.cat.position.x - from.x, main.cat.position.z - from.z).length()
	_ok(far > FULL_MOVE, "he runs: %.1f tiles" % far)
	_named("in the street")
	for named: String in ["pounce", "bat", "bait"]:    # the hints the game gives
		main.street.learned.erase(named)
		main.street.set_hint(named, "a hint")
		await _frames(2)
		await _redrawn("the hint for %s" % named, main.street.hint)
	main.street.learned.erase("bat")
	main.street.set_hint("", "")
	main.morning()                                     # back on the roof, whatever he ran into
	await _wait(0.3)
	from = main.cat.position
	await _press("jump", true)
	await _wait(0.25)
	_ok(main.cat.position.y > from.y + 1.0, "he jumps: %.1f up" % (main.cat.position.y - from.y))
	await _press("jump", false)
	await _wait(0.8)


func _pause_card() -> void:
	for leave: String in ["pause", "back", "accept"]:
		main.morning()
		await _wait(0.2)
		main.cat.look.feel.action = ""
		await _tap("pause")
		_ok(_card() is Cards.Pause and paused, "pause opens the pause card")
		if not _card() is Cards.Pause:
			continue
		_ok(root.gui_get_focus_owner() == _card().resume_button, "RESUME has the focus: %s" % _focus())
		pad = not pad                                  # the other device, while the tree is paused
		await _push("down")
		_named("on the pause card, the device changed")
		if leave == "pause":
			await _redrawn("the pause card's list of controls", _card()._controls)
		pad = not pad
		await _push("up")
		_named("and back")
		_card().resume_button.grab_focus()
		await _tap(leave)
		_ok(not main.screens.up() and not paused, "%s leaves it" % Style.button(leave))
		_ok(main.cat.look.feel.action == "" and main.cat.is_on_floor(), "and Tux does nothing by it: %s%s" % [main.cat.look.feel.action, "" if main.cat.is_on_floor() else " in the air"])


func _bait() -> void:
	main.morning()
	await _wait(0.3)
	main.today.small_fish = 3
	await _press("bait", true)
	await _press("bait", false)
	_ok(main.today.small_fish == 2, "one pull of bait lays one fish down: %d of 3 left" % main.today.small_fish)

	main.morning()
	await _wait(0.3)
	main.today._lay_big(main.cat.position)
	main.today._big_off = true                         # as if he had walked off it and back
	main.today._taken = true                           # or the leader picks it up again
	await _until(func() -> bool: return main.today.has_big, 3.0)
	_ok(main.today.has_big, "standing on the big fish takes it")
	await _tap("bat")
	_ok(not main.today.has_big, "%s puts the big fish down, as the pause card says" % Style.button("bat"))
	if main.today.has_big:
		main.today.small_fish = 3
		await _press("bait", true)
		await _press("bait", false)
		_ok(not main.today.has_big and main.today.small_fish == 3, "%s puts it down and lays no small fish: %d of 3 left" % [Style.button("bait"), main.today.small_fish])


func _fight() -> void:
	print("--- %s: a fight" % who)
	main.morning()
	await _wait(0.2)
	var flow: Node = main.flow
	var cat: CharacterBody3D = main.cat
	var hound := _dog("hound", true)
	hound.frozen = true                                # it walks its round: a drop on where it was can miss
	cat.put(hound.position + Vector3(0, 2, 0))
	await _until(func() -> bool: return flow.fight != null, 2.0)
	_ok(flow.fight != null, "a short drop on a hound opens a fight: month %d, he is %s from it, it is %s, hearts %d, clock %.2f" % [main.seed_value, cat.position - hound.position, hound.down if hound.down != "" else "up", flow.tux.hearts, Engine.time_scale])
	await _wait(1.5)
	if flow.fight == null:
		return
	_named("in the fight")
	_ok(flow.hud.chips.visible, "the four moves show")
	for move: String in flow.hud.chips.chips:
		await _redrawn("the chip of %s" % move, flow.hud.chips.chips[move])
	flow.hud.set_board({"risk": "", "tag": "the big tomcat"})
	flow.hud.banner.set_banner("Pile-on", "", "pile")
	await _frames(2)
	await _redrawn("the Tag prompt", flow.hud.tag)
	await _redrawn("the end of the turn", flow.hud.end)
	await _redrawn("the pile-on's banner", flow.hud.banner)
	flow.hud.banner.clear()
	for d: Dictionary in flow.fight.dogs:              # nobody goes flat while the buttons are tried
		d.n = 60
	await _until(func() -> bool: return not flow.busy, 5.0)
	flow._turn_ring()
	var stood := cat.position
	var ran := 0.0
	for way: String in ["right", "left", "down", "up"]:
		await _press(way, true)
		await _wait(0.3)
		await _press(way, false)
		ran = maxf(ran, Vector2(cat.position.x - stood.x, cat.position.z - stood.z).length())
	_ok(ran > 0.9, "a direction runs him about in his turn: %.1f tiles" % ran)
	await _tap("jump")
	await _wait(0.1)
	_ok(not cat.is_on_floor() and flow.tux.jump, "%s jumps, and a jump that hits no dog costs nothing" % Style.button("pounce"))
	await _wait(0.8)
	for move: String in ["claw", "yowl"]:
		flow.tux.merge({"paw": true, "jump": true}, true)
		flow._turn_ring()
		if flow.board.can[move].is_empty():
			continue
		var action: String = flow.BUTTON[move]
		await _tap(action)
		_ok(flow.busy or not flow.tux.paw, "%s does the %s at one press" % [Style.button(move), move])
		await _until(func() -> bool: return flow.fight == null or not flow.busy, 10.0)
		if flow.fight == null:
			_ok(false, "the fight is still on after the %s" % move)
			return
	flow.tux.hearts = 9
	flow.tux.paw = true                                # so that the turn does not end by itself first
	var round_was: int = flow.fight.round
	await _tap("end_turn")
	await _until(func() -> bool: return flow.fight == null or (flow.fight.round > round_was and not flow.busy), 10.0)
	_ok(flow.fight != null and flow.fight.round > round_was, "%s ends the turn, and it comes back to Tux" % Style.button("end"))

	await _pile_on()
	await _tag()
	await _die()
	var card := _card()
	_ok(card is Cards.MorningCard, "a death brings the morning card")
	if card is Cards.MorningCard:
		_ok(root.gui_get_focus_owner() == card.again_button, "AGAIN has the focus: %s" % _focus())
		await _tap("accept")
		_ok(not main.screens.up() and not paused and main.cat.control, "and it starts the morning")


## The pile-on with the controller's two buttons a few frames apart, each one first, and with Enter.
func _pile_on() -> void:
	for order: Array in ([["tag", "end_turn"], ["end_turn", "tag"]] if pad else [["pile"]]):
		main.morning()
		await _wait(0.2)
		var flow: Node = main.flow
		var two: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "terrier" and d.n == 4).slice(0, 2)
		for d: Node3D in two:
			d.frozen = true
		two[1].position = two[0].position + Vector3(1.5, 0, 0)
		main.cat.put(two[0].position + Vector3(0.7, 0, 1.2))
		await _wait(0.3)
		await _tap("yowl")
		await _until(func() -> bool: return flow.fight != null and not flow.busy, 3.0)
		if flow.fight == null or not flow.fight.pile_offered():
			_ok(false, "a Yowl on two terriers offers the pile-on")
			continue
		for action: String in order:
			await _press(action, true)
		var hit := func() -> bool: return two.any(func(d: Node3D) -> bool: return d.down == "flat") or flow.facts[two[0]].n < 3
		await _until(hit, 3.0)                         # they leap, and then it is hit
		var flat: bool = hit.call()
		for action: String in order:
			await _press(action, false)
		_ok(flat, "the pile-on answers %s" % " then ".join(PackedStringArray(order)))
		await _until(func() -> bool: return flow.fight == null or not flow.busy, 8.0)


## LB is Sneak in the street and Tag in a fight; the keys are two.
func _tag() -> void:
	main.morning()
	await _wait(0.2)
	await _press("sneak", true)
	_ok(main.cat.sneak and main.flow.hand == main.cat, "%s in the street only sneaks" % Style.button("sneak"))
	await _press("sneak", false)
	var dog := _dog("hound")
	main.cat.put(dog.position + Vector3(1.5, 0, 0))
	main.cats.tom.put(dog.position + Vector3(-1.5, 0, 0))
	main.beside = [main.cats.tom]
	main.flow._open(dog, "faceoff")
	await _wait(0.3)
	await _press("tag", true)
	_ok(main.flow.hand == main.cats.tom, "%s in a fight hands over to the big tomcat" % Style.button("tag"))
	_ok(not main.cats.tom.sneak, "and does not make him sneak as well")
	await _press("tag", false)

	# he sneaks up on two dogs with the button held, and a Yowl puts both on their backs
	main.morning()
	await _wait(0.2)
	var two: Array = main.pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "terrier" and d.n == 4).slice(0, 2)
	for d: Node3D in two:
		d.frozen = true
	two[1].position = two[0].position + Vector3(1.5, 0, 0)
	main.cat.put(two[0].position + Vector3(0.7, 0, 1.2))
	main.cats.tom.put(two[0].position + Vector3(0.7, 0, 2.6))
	main.beside = [main.cats.tom]
	await _wait(0.3)
	await _press("sneak", true)
	await _tap("yowl")
	await _until(func() -> bool: return main.flow.fight != null and not main.flow.busy, 3.0)
	_ok(main.flow.fight != null and main.flow.fight.pile_offered() and main.flow.hand == main.cat, "a Yowl out of a sneak offers the pile-on, and it is Tux's go")
	await _press("sneak", false)
	_ok(main.flow.hand == main.cat, "letting go of the Sneak he held before the fight does not hand the go over")
	main.beside = []


func _die() -> void:
	main.flow._close()
	main.flow._open(_dog("hound"), "caught")
	main.flow.tux.hearts = 0
	main.flow._close("lost")
	await _frames(5)


## The pause card's TITLE, with the keys: it is the only way back to the title in the middle of a month.
func _to_title() -> void:
	pad = false
	who = "keys"
	print("--- back to the title")
	await _tap("pause")
	if not _card() is Cards.Pause:
		_ok(false, "pause opens the card in the opening")
		return
	await _push("up")
	_ok(root.gui_get_focus_owner() == _card().quit_button, "up from RESUME is TITLE: %s" % _focus())
	_card().quit_button.grab_focus()
	var was := main.get_instance_id()
	await _tap("accept")
	await _until(func() -> bool: return current_scene != null and current_scene.get_instance_id() != was, 5.0)
	main = current_scene
	await _frames(5)
	_ok(_card() is Cards.Title, "TITLE goes back to the title")


# ---------------------------------------------------------------- what a player sees

func _card() -> Control:
	return main.screens._stack.top() if main.screens.up() else null


func _focus() -> String:
	var c := root.gui_get_focus_owner()
	if c == null:
		return "nothing"
	return c.text if c is Button else (c.title if c is Cards.Notches else c.get_class())


## The prompts name the device in use.
func _named(where: String) -> void:
	_ok(Style.pad == pad and Style.button("pounce") == ("A" if pad else "Space"), "%s the prompts name the %s" % [where, "controller" if pad else "keyboard"])
	if main.flow.fight != null:
		_ok(main.flow.hud.chips.chips.claw.button_name == Style.NAMES.claw[0 if pad else 1], "%s Claw's chip says %s" % [where, main.flow.hud.chips.chips.claw.button_name])


## A prompt on screen draws itself again when the other device is used, and again when this one is: it asks Style.button() as it draws.
func _redrawn(what: String, prompt: Control) -> void:
	_ok(prompt.is_visible_in_tree(), "%s is on screen" % what)
	var drawn: Array = []
	var note := func() -> void: drawn.append(Style.pad)
	prompt.draw.connect(note)
	var now := Style.pad
	pad = not now
	await _nudge()
	pad = now
	await _nudge()
	prompt.draw.disconnect(note)
	_ok(drawn.has(not now) and not drawn.is_empty() and drawn[-1] == now, "%s follows the device: drawn for %s" % [what, drawn.map(func(p: bool) -> String: return "pad" if p else "keys")])


## A button that no action and no card reads.
func _nudge() -> void:
	for down: bool in [true, false]:
		if pad:
			var b := InputEventJoypadButton.new()
			b.button_index = JOY_BUTTON_MISC1
			b.pressed = down
			Input.parse_input_event(b)
		else:
			var k := InputEventKey.new()
			k.keycode = KEY_F9
			k.physical_keycode = KEY_F9
			k.pressed = down
			Input.parse_input_event(k)
		await _frames(2)


## `open`: with nothing solid in the 3 tiles over it. In one month in fifteen the first hound stands under a ledge.
func _dog(kind: String, open := false) -> Node3D:
	var space := main.get_world_3d().direct_space_state
	return main.pack.dogs.filter(func(d: Node3D) -> bool:
		return d.kind == kind and d.down == "" and (not open or space.intersect_ray(PhysicsRayQueryParameters3D.create(
			d.position + Vector3.UP * 3.0, d.position + Vector3.UP * 0.2, 1)).is_empty()))[0]


# ---------------------------------------------------------------- the devices

## One event of the device in hand. A stick or a trigger sends several on its way, as a real one does.
func _press(action: String, down: bool) -> void:
	if not pad:
		var key: Key = ARROW.get(action, {"accept": KEY_ENTER, "back": KEY_ESCAPE}.get(action, KEY_NONE))
		if key == KEY_NONE:
			key = Keys.KEYS[action][0]
		var k := InputEventKey.new()
		k.physical_keycode = key
		k.keycode = key
		k.pressed = down
		Input.parse_input_event(k)
	elif STICK.has(action) or action == "bait":
		var axis: Array = STICK.get(action, [JOY_AXIS_TRIGGER_RIGHT, 1.0])
		for part: float in ([0.3, 0.6, 1.0] if down else [0.6, 0.3, 0.0]):
			var m := InputEventJoypadMotion.new()
			m.axis = axis[0]
			m.axis_value = axis[1] * part
			Input.parse_input_event(m)
			await process_frame
	else:
		var b := InputEventJoypadButton.new()
		b.button_index = {"accept": JOY_BUTTON_A, "back": JOY_BUTTON_B}.get(action, Keys.BUTTONS.get(action, JOY_BUTTON_INVALID))
		b.pressed = down
		Input.parse_input_event(b)
	await _frames(3)


func _tap(action: String) -> void:
	await _press(action, true)
	await _press(action, false)


func _push(dir: String) -> void:
	await _tap(dir)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


## In frames and not by a timer: a timer of the tree's runs in the pause too, but the game's time scale bends it.
func _wait(seconds: float) -> void:
	await _frames(ceili(seconds * 60.0))


func _until(what: Callable, seconds: float) -> void:
	for i in ceili(seconds * 60.0):
		if what.call():
			return
		await process_frame


func _ok(ok: bool, what: String) -> void:
	print("%s  %s: %s" % ["ok  " if ok else "FAIL", who, what])
	if not ok:
		failed += 1
