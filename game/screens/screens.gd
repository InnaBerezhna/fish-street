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
var _stack: Cards.Stack


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # the pause card works while the tree is paused
	add_child(Device.new())                          # the game's own one stops in a pause, and prompts must still follow
	# Godot's own ui_accept has no pad button, so without this no card can be pressed with a controller
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	if not InputMap.action_has_event("ui_accept", a):
		InputMap.action_add_event("ui_accept", a)


# B and Start leave the pause card. They stay out of ui_cancel, which the game reads for other things.
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_B, JOY_BUTTON_START] and up() and _stack.top() is Cards.Pause:
		get_viewport().set_input_as_handled()
		_chose(resumed)


func title() -> void:
	var card := Cards.Title.new()
	card.play.connect(func(seed_text: String) -> void:
		close()
		play.emit(seed_text))
	card.quit.connect(func() -> void:
		quit_from_pause = false
		_chose(quit))
	_show(card)


func morning(receipt: String, receipts: Array, chance: String, days_left: int, morning_number: int, last_day := false) -> void:
	var card := Cards.MorningCard.new()
	card.set_morning(receipt, chance, days_left, last_day, morning_number)
	card.set_receipts(receipts)
	card.again.connect(func() -> void: _chose(again))
	card.stay.connect(func() -> void: _chose(stay))
	_show(card)


func pause(receipts: Array) -> void:
	var card := Cards.Pause.new()
	card.set_receipts(receipts)
	card.resumed.connect(func() -> void: _chose(resumed))
	card.quit.connect(func() -> void:
		quit_from_pause = true
		_chose(quit))
	card.volume_changed.connect(volume_changed.emit)
	card.feel_changed.connect(feel_changed.emit)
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
	close()
	what.emit()
