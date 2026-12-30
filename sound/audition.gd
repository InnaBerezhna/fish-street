extends Control
## The audition: every state of the music and every sound effect by name. Click a name or use its key.
## Run the project to open it. Nothing plays until something is pressed.

# The note's eight states, in the month's order (keys 1 to 8), then the ninth the cut-scenes use (key 9).
const MONTH := ["morning", "fight", "dusk_light", "dusk_frame", "ten_days", "last_day", "without_you", "backwards"]
const STATE_SECONDS := 30.0
const NAMES := {
	"morning": "Morning, the whole tune", "fight": "Fight", "dusk_light": "Dusk light",
	"dusk_frame": "Lying down, no music", "ten_days": "The ten days, music box",
	"last_day": "The last day, no guitar", "without_you": "The day without you",
	"backwards": "Backwards", "ten_days_last_beat": "Ten days, last beat",
}
const GROUPS := {"street": "STREET", "fight": "FIGHT", "cutscene": "CUT-SCENE", "interface": "MENUS"}
const PLACES := [["everywhere", null], ["near", Vector3(0, 0, -2)], ["far", Vector3(0, 0, -25)]]
const YELLOW := Color("ffc21a")
const CREAM := Color("fff3d9")

var _keys := {}       # keycode -> what it does
var _buttons := {}    # name -> its button, to flash it
var _held := {}       # held sound -> on or off
var _amount := 0
var _place := 0
var _steps := 0
var _chain := 0
var _month := -1      # which of MONTH is playing, or -1 when the month is not running
var _page := VBoxContainer.new()
var _now := Label.new()
var _detail := Label.new()
var _tells := Label.new()


func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color("1b1d24")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var ears := Camera3D.new()   # sounds at a place are heard from here
	add_child(ears)
	ears.current = true
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	_page.add_theme_constant_override("separation", 14)
	theme = Theme.new()
	for kind: String in ["normal", "hover", "pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("333845") if kind == "normal" else Color("4a5163")
		box.set_corner_radius_all(6)
		box.set_content_margin_all(8)
		theme.set_stylebox(kind, "Button", box)
	add_child(_page)

	_label(_now, 44, YELLOW)
	_label(_detail, 18, CREAM)
	var month := _row("MUSIC")
	_button(month, "month", "M   Play the month, 30 s a state", _play_month, KEY_M)
	_button(month, "stop", "0   Stop", _death, KEY_0)
	var states := _row("")
	var order: Array = MONTH + ["ten_days_last_beat"]
	for i in order.size():
		_button(states, order[i], "%d   %s" % [i + 1, NAMES[order[i]]], _state.bind(order[i]), KEY_1 + i, Music.TELLS[order[i]])
	var acts := _row("IN PLAY")
	_button(acts, "again", "A   AGAIN", _again, KEY_A, "The call one note higher, and in the fight the drum layer joins.")
	_button(acts, "chain", "C   chain ends", _chain_ends, KEY_C, "The drum layer leaves on the next bar line.")
	_button(acts, "light", "L   a step of light", _light, KEY_L, "The low bell and a duller tune; the third brings the dusk light.")
	_button(acts, "death", "D   a death", _death, KEY_D, "The music stops at once.")
	_button(acts, "new_day", "H   a new morning", _morning, KEY_H, "The tune from the top with all its light.")
	_button(acts, "place", "P   heard from: everywhere", _next_place, KEY_P, "Where the next effects come from: everywhere, near, far.")

	for use: String in GROUPS:
		var row := _row(GROUPS[use])
		for event: String in Sound.RECIPES:
			if Sound.RECIPES[event].get("use", "street") == use:
				var held: bool = Sound.RECIPES[event].get("loop", false)
				_button(row, event, event + ("  (on/off)" if held else ""), _effect.bind(event), KEY_NONE, Sound.RECIPES[event]["tells"])
	_label(_tells, 24, CREAM)
	_keys[KEY_EQUAL] = func() -> void: _amount = mini(_amount + 1, 24)
	_keys[KEY_MINUS] = func() -> void: _amount = maxi(_amount - 1, 0)
	(_buttons["month"] as Button).grab_focus()
	_unattended()


func _process(_delta: float) -> void:
	if _month >= 0 and int(Music.clock / STATE_SECONDS) > _month:
		_month = int(Music.clock / STATE_SECONDS)
		if _month < MONTH.size():
			_month_state(MONTH[_month])
		else:
			_death()
	var state: String = Music.state
	_now.text = NAMES.get(state, "Stopped") if state != "" else "Stopped"
	if _month >= 0:
		_now.text = "The month, %d of %d: %s   (%d s left)" % [_month + 1, MONTH.size(), _now.text, ceili((_month + 1) * STATE_SECONDS - Music.clock)]
	var heard: Array[String] = []
	for file: String in Music.FILES:
		if Music.level(file) > 0.005:
			heard.append(file + ".ogg")
	_detail.text = "bar %d, beat %d    next: %s    playing: %s    number: %d (- and =)%s" % [
		Music.bar() + 1, int(fposmod(Music.clock, Music.BAR) / Music.BEAT) + 1,
		NAMES.get(Music.pending, "-"), ", ".join(heard) if not heard.is_empty() else "nothing", _amount,
		"    MISSING FILES: " + ", ".join(Music.missing) if not Music.missing.is_empty() else ""]


# For checking this page without a person:  -- --try-all  presses everything once and closes,
# and  --shot=<file.png>  saves a picture of the page before closing.
func _unattended() -> void:
	var args := OS.get_cmdline_user_args()
	if "--try-all" in args:
		var press := InputEventKey.new()
		press.keycode = KEY_5
		press.pressed = true
		get_viewport().push_input(press)
		assert(Music.state == "ten_days", "key 5 reaches the music while a button has the focus")
		for code: int in _keys.keys():
			_keys[code].call()
			await get_tree().create_timer(0.05).timeout
		for event: String in Sound.RECIPES:
			(_buttons[event] as Button).pressed.emit()
			await get_tree().create_timer(0.05).timeout
		_play_month()
		for i in MONTH.size():   # step the clock through the month instead of waiting four minutes
			Music.advance(STATE_SECONDS)
			await get_tree().process_frame
		assert(_month == -1 and Music.state == "", "the month runs through and stops")
		print("audition: every key, every effect and the month ran")
	for arg in args:
		if arg.begins_with("--shot="):
			_play_month()
			await get_tree().create_timer(1.0).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(arg.trim_prefix("--shot="))
	if not args.is_empty():
		Music.death()   # the engine lets go of stopped sounds a moment later, and calls them leaked if it closes first
		for event: String in _held:
			Sound.hold(event, false)
		await get_tree().create_timer(1.0).timeout
		get_tree().quit()


# _input, not _unhandled: a focused button must not swallow the letters and numbers.
func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or not _keys.has(key.keycode):
		return
	_keys[key.keycode].call()
	get_viewport().set_input_as_handled()


func _effect(event: String) -> void:
	_tells.text = "%s: %s" % [event, Sound.RECIPES[event]["tells"]]
	if Sound.RECIPES[event].get("loop", false):
		_held[event] = not _held.get(event, false)
		Sound.hold(event, _held[event], null, fposmod(Music.clock, 4.0 * Music.BAR) if event == "string_phrase" else 0.0)   # in time with the box
		(_buttons[event] as Button).self_modulate = YELLOW if _held[event] else Color.WHITE
		return
	Sound.play(event, PLACES[_place][1], _amount)
	_flash(event)


func _state(state: String) -> void:
	_month = -1
	_quiet_dusk(false)
	Music.set_state(state)
	_quiet_dusk(state == "dusk_frame")
	_tells.text = Music.TELLS[state]
	_flash(state)


func _play_month() -> void:
	_morning()
	_month = 0
	_month_state(MONTH[0])
	_flash("month")


func _month_state(state: String) -> void:
	_quiet_dusk(state == "dusk_frame")   # thirty seconds of nothing would sound like a fault
	Music.set_state(state)
	_tells.text = Music.TELLS[state]


func _quiet_dusk(on: bool) -> void:
	for event: String in ["sea", "purr"]:
		if on or _held.get(event, false):
			_held[event] = on
			Sound.hold(event, on)
			(_buttons[event] as Button).self_modulate = YELLOW if on else Color.WHITE


func _again() -> void:
	Sound.play("again", null, _chain)
	_chain += 1
	Music.again(_chain)
	_flash("again")


func _chain_ends() -> void:
	_chain = 0
	Music.chain_ended()
	_flash("chain")


func _light() -> void:
	_month = -1
	_steps = mini(_steps + 1, 3)
	Sound.play("light_spent")
	Music.light_spent(_steps)
	_flash("light")


func _death() -> void:
	_month = -1
	_chain = 0
	_quiet_dusk(false)
	Music.death()
	_flash("death")


func _morning() -> void:
	_month = -1
	_steps = 0
	_chain = 0
	_quiet_dusk(false)
	Music.morning()
	_flash("new_day")


func _next_place() -> void:
	_place = (_place + 1) % PLACES.size()
	(_buttons["place"] as Button).text = "P   heard from: %s" % PLACES[_place][0]


func _label(label: Label, size_px: int, colour: Color) -> void:
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", colour)
	_page.add_child(label)


func _row(title: String) -> HFlowContainer:
	var line := HBoxContainer.new()
	_page.add_child(line)
	var head := Label.new()
	head.text = title
	head.custom_minimum_size.x = 120
	head.add_theme_font_size_override("font_size", 20)
	head.add_theme_color_override("font_color", Color("18b5a4"))
	line.add_child(head)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(flow)
	return flow


func _button(into: Container, id: String, text: String, act: Callable, code := KEY_NONE, tells := "") -> void:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 22)
	button.pressed.connect(act)
	if tells != "":
		var show := func() -> void: _tells.text = tells
		button.mouse_entered.connect(show)
		button.focus_entered.connect(show)
	into.add_child(button)
	_buttons[id] = button
	if code != KEY_NONE:
		_keys[code] = act


func _flash(id: String) -> void:
	var button: Button = _buttons[id]
	button.modulate = YELLOW
	create_tween().tween_property(button, "modulate", Color.WHITE, 0.6)
