extends Control
## The audition: every sound effect and every state of the music by name, on the keys shown.
## Run the project to open it. Nothing plays until a key is pressed.

const EFFECT_KEYS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P",
	"A", "S", "D", "F", "G", "H", "J", "K", "L", "Z", "X", "C", "V", "B", "N", "M", "Comma", "Period", "Slash"]
const PLACES := [["everywhere", null], ["near, 2 tiles in front", Vector3(0, 0, -2)], ["far, 25 tiles in front", Vector3(0, 0, -25)]]

var _keys := {}     # keycode -> what it does
var _rows := {}     # name -> its row, to flash it
var _held := {}     # held sound -> on or off
var _amount := 0
var _place := 0
var _steps := 0
var _chain := 0
var _status := Label.new()


func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color("1b1d24")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var ears := Camera3D.new()   # sounds at a place are heard from here
	add_child(ears)
	ears.current = true
	var columns := HBoxContainer.new()
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
	columns.add_theme_constant_override("separation", 40)
	add_child(columns)
	var left := _column(columns)
	var right := _column(columns)

	_row(left, "KEY", "SOUND EFFECT", "TIER", "WHAT IT TELLS THE PLAYER", Color("8fd3ff"))
	var i := 0
	for event: String in Sound.RECIPES:
		var r: Dictionary = Sound.RECIPES[event]
		var tier: String = "held" if r.get("loop", false) else r["tier"]
		_rows[event] = _row(left, EFFECT_KEYS[i], event, tier, r["tells"])
		_keys[OS.find_keycode_from_string(EFFECT_KEYS[i])] = _effect.bind(event)
		i += 1

	_row(right, "KEY", "MUSIC STATE", "", "WHAT IT TELLS THE PLAYER", Color("8fd3ff"))
	i = 0
	for state: String in Music.STATES:
		_rows[state] = _row(right, "F%d or Shift+%d" % [i + 1, i + 1], state, "", Music.TELLS[state])
		_keys[KEY_F1 + i] = _state.bind(state)
		_keys[KEY_MASK_SHIFT | (KEY_1 + i)] = _state.bind(state)
		i += 1
	_row(right, "", "", "", "")
	_row(right, "KEY", "WHAT HAPPENS", "", "", Color("8fd3ff"))
	for line: Array in [
		["Space", "AGAIN", "the call one note higher, and the fight's layer joins (in the fight state)", _again],
		["Backspace", "the chain ends", "the fight's layer leaves on the next bar line", _chain_ends],
		["Enter", "a step of light", "the low bell, and the music loses some of its top; the third brings the dusk light", _light],
		["Delete", "a death", "the music stops at once", _death],
		["Home", "the morning", "the music starts again from the beginning, with all its light", _morning],
		["Up, Down", "the number", "the hit's number for land_dog, the place in the chain for again and tag", Callable()],
		["Tab", "the place", "where the next effects are heard from: everywhere, near, far", _next_place],
	]:
		_rows[line[1]] = _row(right, line[0], line[1], "", line[2])
		if line[3].is_valid():
			_keys[OS.find_keycode_from_string(line[0])] = line[3]
	_keys[KEY_UP] = func() -> void: _amount = mini(_amount + 1, 24)
	_keys[KEY_DOWN] = func() -> void: _amount = maxi(_amount - 1, 0)
	_row(right, "", "", "", "")
	_status.add_theme_font_size_override("font_size", 20)
	_status.add_theme_color_override("font_color", Color("ffe08a"))
	right.add_child(_status)
	Music.state_changed.connect(func(state: String) -> void: _flash(state))
	_unattended()


func _process(_delta: float) -> void:
	var heard: Array[String] = []
	for file: String in Music.FILES:
		if Music.level(file) > 0.005:
			heard.append("%s %.2f" % [file, Music.level(file)])
	_status.text = "\n".join([
		"music now: %s      next: %s" % [Music.state if Music.state != "" else "stopped", Music.pending if Music.pending != "" else "-"],
		"bar %d, beat %d      chain %d      steps of light spent %d" % [Music.bar() + 1, int(fposmod(Music.clock, Music.BAR) / Music.BEAT) + 1, _chain, _steps],
		"heard: %s" % (", ".join(heard) if not heard.is_empty() else "no music"),
		"music files not found: %s" % (", ".join(Music.missing) if not Music.missing.is_empty() else "none"),
		"",
		"the number: %d      the place: %s" % [_amount, PLACES[_place][0]],
		"held sounds on: %s" % ", ".join(_held.keys().filter(func(k: String) -> bool: return _held[k])),
	])


# For checking this page without a person:  -- --try-all  presses every key once and closes,
# and  --shot=<file.png>  saves a picture of the page before closing.
func _unattended() -> void:
	var args := OS.get_cmdline_user_args()
	if "--try-all" in args:
		for code: int in _keys.keys():
			_keys[code].call()
			await get_tree().create_timer(0.05).timeout
	for arg in args:
		if arg.begins_with("--shot="):
			await get_tree().create_timer(0.5).timeout
			get_viewport().get_texture().get_image().save_png(arg.trim_prefix("--shot="))
	if not args.is_empty():
		Music.death()   # the engine lets go of stopped sounds a moment later, and calls them leaked if it closes first
		for event: String in _held:
			Sound.hold(event, false)
		await get_tree().create_timer(1.0).timeout
		get_tree().quit()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var code := key.keycode | (KEY_MASK_SHIFT if key.shift_pressed else 0)
	if _keys.has(code):
		_keys[code].call()


func _effect(event: String) -> void:
	if Sound.RECIPES[event].get("loop", false):
		_held[event] = not _held.get(event, false)
		Sound.hold(event, _held[event])
	else:
		Sound.play(event, PLACES[_place][1], _amount)
	_flash(event)


func _state(state: String) -> void:
	Music.set_state(state)
	_flash(state, Color("7fa6ff"))   # blue when asked for, yellow when it lands


func _again() -> void:
	Sound.play("again", null, _chain)
	_chain += 1
	Music.again(_chain)
	_flash("AGAIN")


func _chain_ends() -> void:
	_chain = 0
	Music.chain_ended()
	_flash("the chain ends")


func _light() -> void:
	_steps = mini(_steps + 1, 3)
	Sound.play("light_spent")
	Music.light_spent(_steps)
	_flash("a step of light")


func _death() -> void:
	_chain = 0
	Music.death()
	_flash("a death")


func _morning() -> void:
	_steps = 0
	_chain = 0
	Music.morning()
	_flash("the morning")


func _next_place() -> void:
	_place = (_place + 1) % PLACES.size()


func _column(into: Container) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 1)
	into.add_child(column)
	return column


func _row(into: Container, key: String, title: String, tier: String, tells: String, colour := Color.WHITE) -> Control:
	var row := HBoxContainer.new()
	for cell: Array in [[key, 130], [title, 190], [tier, 70], [tells, 0]]:
		var label := Label.new()
		label.text = cell[0]
		label.custom_minimum_size.x = cell[1]
		label.add_theme_font_size_override("font_size", 16)
		label.add_theme_color_override("font_color", colour)
		row.add_child(label)
	into.add_child(row)
	return row


func _flash(title: String, colour := Color("ffd23f")) -> void:
	var row: Control = _rows[title]
	row.modulate = colour
	create_tween().tween_property(row, "modulate", Color.WHITE, 0.6)
