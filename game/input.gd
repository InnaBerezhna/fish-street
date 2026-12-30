extends RefCounted
## The game's input actions, added in code so that project.godot is not edited by hand. Call setup() once.
## LT and Tab are the look button and belong to Hud.Town (look/ui/README.md): nothing here binds them.
## The pile-on on a pad is LB and RB together; the fight's flow reads the two actions.

const KEYS := {
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
	"jump": [KEY_SPACE], "sneak": [KEY_SHIFT], "claw": [KEY_J], "bat": [KEY_K], "yowl": [KEY_L],
	"end_turn": [KEY_E], "tag": [KEY_Q], "pile": [KEY_ENTER], "bait": [KEY_F], "pause": [KEY_ESCAPE],
}
const BUTTONS := {
	"jump": JOY_BUTTON_A, "claw": JOY_BUTTON_X, "bat": JOY_BUTTON_Y, "yowl": JOY_BUTTON_B,
	"sneak": JOY_BUTTON_LEFT_SHOULDER, "tag": JOY_BUTTON_LEFT_SHOULDER, "end_turn": JOY_BUTTON_RIGHT_SHOULDER, "pause": JOY_BUTTON_START,
	"left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT, "up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN,
}
const AXES := {
	"left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0], "up": [JOY_AXIS_LEFT_Y, -1.0], "down": [JOY_AXIS_LEFT_Y, 1.0],
	"bait": [JOY_AXIS_TRIGGER_RIGHT, 1.0],
}


static func setup() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, 0.25)
		for key: Key in KEYS[action]:
			var e := InputEventKey.new()
			e.physical_keycode = key
			InputMap.action_add_event(action, e)
		if BUTTONS.has(action):
			var b := InputEventJoypadButton.new()
			b.button_index = BUTTONS[action]
			b.device = -1                                  # any controller, not only the first one plugged in
			InputMap.action_add_event(action, b)
		if AXES.has(action):
			var m := InputEventJoypadMotion.new()
			m.axis = AXES[action][0]
			m.axis_value = AXES[action][1]
			m.device = -1
			InputMap.action_add_event(action, m)
