extends Node
## Shows the interface kit's cards, one at a time, and says what the player chose. README.md has the calls.

const Cards := preload("res://look/ui/cards.gd")
const Device := preload("res://look/ui/device.gd")

signal play(seed_text: String)
signal quit                       # from the title or the pause card; quit_from_pause says which
signal again
signal stay
signal resumed
signal done
signal volume_changed(bus: String, value: float)
signal feel_changed(what: String, value: float)

var quit_from_pause := false
static var volumes := {"Music": 0.7, "Effects": 0.7, "Interface": 0.7}      # kept through a new game
static var feels := {"shake": 0.7, "flashing": 0.0, "motion": 0.0}           # and so are these, as game/feel/ keeps them
var _stack: Cards.Stack


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # the pause card works while the tree is paused
	add_child(Device.new())                          # the game's own one stops in a pause, and prompts must still follow
	# Godot's own ui_accept has no pad button, so without this no card can be pressed with a controller
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.device = -1
	if not InputMap.action_has_event("ui_accept", a):
		InputMap.action_add_event("ui_accept", a)


func _enter_tree() -> void:
	get_viewport().gui_focus_changed.connect(func(_c: Control) -> void:
		if up():
			get_node("/root/Sound").play("ui_move"))


# B and Start leave the pause card. They stay out of ui_cancel, which the game reads for other things.
func _unhandled_input(e: InputEvent) -> void:
	# B closes on its release: on its press the game would read the same B as a Yowl in the frame the pause ends.
	if e is InputEventJoypadButton and up() and _stack.top() is Cards.Pause and ((e.pressed and e.button_index == JOY_BUTTON_START) or (not e.pressed and e.button_index == JOY_BUTTON_B)):
		get_viewport().set_input_as_handled()
		_chose(resumed)


## A slider's notch as loudness: 0.7, where every slider starts, is the kit's own mix; 0 is silent.
func set_volume(bus: String, value: float) -> void:
	volumes[bus] = value
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_mute(index, value <= 0.0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.01) / 0.7))
	volume_changed.emit(bus, value)


func title() -> void:
	var card := Cards.Title.new()
	var column: Control = card.quit_button.get_parent()        # the player sets the loudness before the first sound of the day
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", Cards.Style.plate(Cards.Look.INK, Cards.Look.MARIGOLD, 4, Color(0, 0, 0, 0)))
	var rows := VBoxContainer.new()
	plate.add_child(rows)
	column.add_child(plate)
	column.move_child(plate, card.quit_button.get_index())
	var order: Array = [card.play_button, card.seed_field]
	for bus: String in ["Music", "Effects"]:
		var slider := Cards.Notches.new(bus, volumes[bus])
		slider.changed.connect(func(v: float) -> void: set_volume(bus, v))
		rows.add_child(slider)
		order.append(slider)
	card._traps = [[order + [card.quit_button], false]]
	card.play.connect(func(seed_text: String) -> void:
		close()
		play.emit(seed_text))
	card.quit.connect(func() -> void:
		quit_from_pause = false
		_chose(quit))
	_show(card)


func morning(receipt: String, receipts: Array, chance: String, days_left: int, morning_number: int, last_day := false, why := "") -> void:
	var card := Cards.MorningCard.new()
	card.set_morning(receipt, chance, days_left, last_day, morning_number)
	card.set_receipts(receipts)
	card.set_why(why)
	var track: Node = get_parent().get("track")
	if last_day and track != null:
		card._warning.text = _stay_words(track.most(), track.kinds) + "\n" + card._warning.text
	card.again.connect(func() -> void: _chose(again))
	card.stay.connect(func() -> void: _chose(stay))
	_show(card)


## What staying means for the kitten: the way it saw Tux take most, and what he taught it. It does not say how it ends.
## [ASSUMPTION] the words.
func _stay_words(way: String, kinds: Array) -> String:
	if way == "":                                    # the end, rule 13
		return "Tux stays. The kitten saw him keep to no one way, and it waits at the corner."
	var goes: String = {"roofs": "over the roofs", "ground": "along the ground", "dogs": "through the dogs"}[way]
	var knows := "It knows no dog yet." if kinds.is_empty() else "It can get past: %s." % ", ".join(PackedStringArray(kinds))
	return "Tux stays. The kitten goes alone, %s. %s" % [goes, knows]


func pause(receipts: Array) -> void:
	var card := Cards.Pause.new()
	card.set_receipts(receipts)
	card.resumed.connect(func() -> void: _chose(resumed))
	card.quit.connect(func() -> void:
		quit_from_pause = true
		_chose(quit))
	card.set_pause(volumes, feels)
	card.volume_changed.connect(set_volume)
	card.feel_changed.connect(func(what: String, value: float) -> void:
		feels[what] = value
		feel_changed.emit(what, value))
	_show(card)
	get_tree().paused = true


func end(who: String, receipts: Array, mornings: int, fish: int, played: Array, seed_text: String, chosen := false, stayed: Array = []) -> void:
	var card := Cards.EndCard.new()
	card.set_month(who, receipts, mornings, fish, played, seed_text, chosen, stayed)
	card.done.connect(func() -> void: _chose(done))
	_show(card)


## True while a card is on screen. An end card waiting for the last frame is not on screen yet.
func up() -> bool:
	return _stack != null and _stack.top() != null


func close() -> void:
	if _stack == null:
		return
	if _stack.top() is Cards.Pause:
		get_tree().paused = false
	# a stack for each card: freeing it also drops an end card still waiting for the last frame
	remove_child(_stack)
	_stack.queue_free()
	_stack = null


func _show(card: Control) -> void:
	close()
	_stack = Cards.Stack.new()
	_stack.layer = 100
	add_child(_stack)
	_stack.push(card)


func _chose(what: Signal) -> void:
	get_node("/root/Sound").play("ui_press")
	close()
	what.emit()
