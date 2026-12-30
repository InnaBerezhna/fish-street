extends RefCounted
## Sounds made in code. This file is filled in by the sound work; the names and the call stay as they are.
##     const Sound := preload("res://look/fx/sound.gd")
##     Sound.play(self, "thud")

const NAMES: Array[String] = ["thud", "bite", "pop", "yowl", "splash", "tick", "step"]


## Plays one sound once on a player added to `parent`, which frees itself when done. `pitch` 1 is normal.
static func play(_parent: Node, _what: String, _pitch := 1.0, _volume := 1.0) -> AudioStreamPlayer:
	return null


static func clear() -> void:
	pass
