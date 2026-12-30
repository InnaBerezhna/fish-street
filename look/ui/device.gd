extends Node
## Watches which device the player used last and renames every button on screen when it changes.
##     add_child(preload("res://look/ui/device.gd").new())      # once, anywhere in the game
## Every widget that shows a button name is in the group "button_names" and has set_pad(on).

const Style := preload("res://look/ui/style.gd")

signal changed(pad: bool)


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5):
		use(true)
	elif e is InputEventKey or e is InputEventMouseButton:
		use(false)


## Says which device is in use. The game never needs to call it: _input does.
func use(pad: bool) -> void:
	if pad == Style.pad:
		return
	Style.pad = pad
	get_tree().call_group("button_names", "set_pad", pad)
	changed.emit(pad)
