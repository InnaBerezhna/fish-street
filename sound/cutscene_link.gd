extends Node
## Plays a cut-scene director's cue() and music() signals through the Sound and Music autoloads.
##   var link := preload("res://sound/cutscene_link.gd").new()
##   add_child(link)
##   link.connect_to(director)    # before director.play()
## A cue of a held sound switches it on; "<name>_off" switches it off; all are let go when the cut-scene ends.

# Cue name in a script -> recipe in sfx.gd, or [recipe, amount].
const CUES := {
	"sea": "sea", "dogs_far": "dogs_far", "yelps_far": "yelps_far", "dog_claws": "dog_claws",
	"dog_claws_away": "dog_claws_away", "claws_backwards": "claws_backwards", "claws_on_roof": "claws_on_roof",
	"grey_bell": "grey_bell", "grey_bell_faint": ["grey_bell", 3.0], "bell_twice": "bell_twice",
	"bell_steps": "bell_steps", "bell_coming": "bell_coming", "bell_going": "bell_going",
	"small_paws": "small_paws", "paws_backwards": "paws_backwards", "paws_on_tile": "paws_on_tile",
	"paws_on_stone": "paws_on_stone", "old_paws": "old_paws", "heavy_paws": "heavy_paws",
	"purr": "purr", "purr_kitten": "purr_kitten", "purr_tomcat": "purr_tomcat", "purr_old": "purr_old",
	"purr_grey": "purr_grey", "kitten_meow": "kitten_meow", "sniff": "sniff", "sniff_in_tin": "sniff_in_tin",
	"tongue_on_tin": "tongue_on_tin", "tin_click": "tin_click", "cap_on_stone": "cap_on_stone",
	"fish_on_stone": "fish_on_stone", "tick": "tick", "thud": "land", "ledge_catch": "ledge_catch",
	"tap": "tap", "dull_knock": "dull_knock", "gate_hinges": "gate_hinges", "shutter_creak": "shutter_creak",
	"shutter_down": "shutter_down", "awning_boing": "cloth_bounce", "thump": "land_dog", "yelp": "dog_on_back",
	"dog_finished": "dog_flat", "growl_rising": "dog_notices", "huff_falling": "dog_gives_up",
	"growl": "growl", "growl_pack": "growl_pack",
}
# Music name in a script -> what it does: see _music().
const MUSIC := ["silence", "dusk_out", "sea_only", "backwards", "music_box", "one_instrument", "box_slow",
	"box_without_you", "morning", "morning_bars", "last_day", "last_day_low"]
const QUIET := ["sea_only", "silence"]   # a tune that must end "on its last note" ends at the next of these
const OWN := ["string_phrase", "box_slow"]   # the two held sounds that are music

var _director: Node
var _on := {}   # held recipe -> true


func connect_to(director: Node) -> void:
	_director = director
	director.connect("cue", _cue)
	director.connect("music", _music)
	director.connect("finished", _release)


func _cue(cue_name: String) -> void:
	var off := cue_name.ends_with("_off")
	var entry: Variant = CUES.get(cue_name.trim_suffix("_off"))
	if entry == null:
		push_warning("cutscene_link: no sound for the cue %s" % cue_name)
		return
	var event: String = entry[0] if entry is Array else entry
	if Sound.RECIPES[event].get("loop", false):
		_hold(event, not off)
	elif not off:
		Sound.play(event, null, entry[1] if entry is Array else 0.0)


func _music(state: String) -> void:
	if not state in MUSIC:
		push_warning("cutscene_link: no music named %s" % state)
		return
	if state != "one_instrument":
		for event: String in OWN:
			_hold(event, false)
	match state:
		"silence":
			Music.fade_out(0.15)
		"dusk_out":
			Music.fade_out(2.0)
		"sea_only":
			Music.fade_out(0.15)
			_hold("sea", true)
		"backwards":
			Music.play_to_end("backwards", _until_quiet())
			Music.trim_db = -6.0   # the claws and paws of the month running back are heard over it
		"music_box":   # said again on a later beat, it goes on; it does not start over
			if Music.state != "ten_days":
				Music.death()
				Music.set_state("ten_days")
		"one_instrument":   # one plucked string, started at the box's place in its four bars
			_hold("string_phrase", true, fposmod(Music.clock, 4.0 * Music.BAR))
		"box_slow":
			Music.fade_out(0.3)
			_hold("box_slow", true)
		"box_without_you":   # stops on the tune's last note when the script next goes quiet
			Music.play_to_end("without_you", _until_quiet())
		"morning":
			_hold("sea", false)
			Music.morning()
		"morning_bars":
			_hold("sea", false)
			Music.set_state("morning", false, 2.0 * Music.BAR)
		"last_day", "last_day_low":
			Music.set_state("last_day", true)
			Music.trim_db = -8.0 if state == "last_day_low" else 0.0


# Seconds from now until the script's next quiet, or to the end of the cut-scene.
func _until_quiet() -> float:
	var now: float = _director.get("clock")
	var start := 0.0
	for beat: Dictionary in _director.get("beats"):
		for c: Dictionary in beat.get("cues", []):
			var at := start + float(c.get("at", 0.0))
			if c.get("music", "") in QUIET and at > now + 0.1:
				return at - now
		start += float(beat["seconds"])
	return float(_director.get("total")) - now


func _hold(event: String, on: bool, from := 0.0) -> void:
	Sound.hold(event, on, null, from)
	if on:
		_on[event] = true
	else:
		_on.erase(event)


func _release(_state: Variant = null) -> void:
	for event: String in _on.keys():
		_hold(event, false)
