extends Node
## The music: one tune in several states. Every state's file runs all the time, in step, inside
## one player, and a state is which of them is heard. Autoload it as "Music".
##   Music.set_state("fight")          the change lands on the next bar line
##   Music.again(2), Music.chain_ended()   the fight's layer joins, and leaves on the next bar line
##   Music.light_spent(1)              the music loses its top with each step of light
##   Music.death()                     silence at once
##   Music.morning()                   from the beginning again
##   Music.fade_out(2.0)               the music leaves over two seconds (the purr, the sea)
##   Music.play_to_end("backwards", 8) the last 8 seconds of the loop, then silence on its last note
##   Music.trim_db = -8.0              the same state, lower; death() and morning() set it back to 0
## A file that is not there is left out, without an error; with no files at all the states and
## the bar count still run, and nothing is heard.

signal state_changed(state: String)

const BPM := 100.0
const BAR_BEATS := 4
const BEAT := 60.0 / BPM
const BAR := BEAT * BAR_BEATS
const FADE := 0.15      # seconds; a change starts this long before its line and is whole on the line
const LOOP := BAR * 24  # every file's loop, after its lead-in
const LEAD := BEAT      # seconds at the head of every file that are never heard: the loop goes back to
						# here and not to the file's first samples, which Ogg Vorbis does not keep exactly
const FILES := ["morning", "dusk_light", "fight", "fight_layer", "ten_days", "last_day", "without_you", "backwards"]
# What is heard in each state: file -> level in dB.
const STATES := {
	"morning": {"morning": 0.0},
	"dusk_light": {"dusk_light": 0.0},
	"fight": {"fight": 0.0},
	"dusk_frame": {},   # no music: the purr, the far dogs and the sea are sound effects
	"ten_days": {"ten_days": 0.0},
	"ten_days_last_beat": {"ten_days": 0.0, "last_day": -4.0},   # one instrument comes back
	"last_day": {"last_day": 0.0},
	"without_you": {"without_you": 0.0},
	"backwards": {"backwards": 0.0},
}
const TELLS := {
	"morning": "The day is on, and there are steps of light left to spend.",
	"dusk_light": "The light is spent: what is left is the fish and the way home.",
	"fight": "The street is frozen: cats and dogs take turns.",
	"dusk_frame": "Tux has lain down: the day is over, and no music plays.",
	"ten_days": "Ten days are running past: watch, there is nothing to do.",
	"ten_days_last_beat": "Tomorrow's leader is shown: the next day is about to start.",
	"last_day": "This is the last day of the month.",
	"without_you": "The last day once more, without Tux.",
	"backwards": "The town is running backwards: the month starts again.",
}
const ON_BEAT := ["ten_days_last_beat"]      # these land on the next beat, the others on the next bar
const LAYER := "fight_layer"
const LAYER_DB := [-6.0, -3.0, 0.0]          # the layer at the first, second and later AGAIN of a chain
const LIGHT_HZ := [20500.0, 9000.0, 5000.0, 3200.0]   # what is left of the top after 0, 1, 2, 3 steps of light
const LEVEL_DB := -4.0                       # the music under the effects; the files are at -16 LUFS
const UNFOCUSED := 0.1                       # how much is left while the window is not in front

var dir := "res://sound/music/"
var state := ""          # what is heard now
var pending := ""        # what will be heard from the next line
var clock := 0.0         # seconds of music since it last started; bars and beats are counted from it
var last_change := 0.0   # the line, on the clock, where the last change landed
var chain := 0
var trim_db := 0.0       # for "the tune, low"
var missing: Array[String] = []

var _player := AudioStreamPlayer.new()
var _sync := AudioStreamSynchronized.new()
var _index := {}         # file -> its place in _sync
var _gain := {}          # file -> how much of it is heard now, 0 to 1
var _length := 0.0
var _running := false
var _chain_ending := false
var _fade := FADE        # how long the change that is heard now takes
var _next_fade := FADE
var _end := 0.0          # the clock at which play_to_end falls silent; 0 for never
var _tick := 0
var _top: AudioEffectLowPassFilter
var _top_hz: float = LIGHT_HZ[0]
var _focus := 1.0         # where the level is going: 1, or UNFOCUSED
var _focus_now := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for file: String in FILES:
		_gain[file] = 0.0
		var stream := _load(file)
		if stream == null:
			missing.append(file)
			continue
		stream.loop = true
		stream.loop_offset = LEAD
		stream.bpm = BPM
		stream.bar_beats = BAR_BEATS
		_length = stream.get_length() - LEAD
		_index[file] = _sync.stream_count
		_sync.stream_count += 1
		_sync.set_sync_stream(_index[file], stream)
		_sync.set_sync_stream_volume(_index[file], -80.0)
	_player.bus = "Music"
	_player.volume_db = LEVEL_DB
	if not _index.is_empty():
		_player.stream = _sync
	add_child(_player)
	var bus := AudioServer.get_bus_index("Music")
	if bus != -1:
		_top = AudioEffectLowPassFilter.new()
		_top.cutoff_hz = _top_hz
		AudioServer.add_bus_effect(bus, _top)
	_tick = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var step := (now - _tick) / 1000000.0   # real time: hit-stop slows the game's clock, not the music
	_tick = now
	if _player.playing and _length > 0.0:   # better still, the music's own clock, across its loop
		var heard := _player.get_playback_position() - LEAD + AudioServer.get_time_since_last_mix()
		step = fposmod(heard - fposmod(clock, _length) + _length * 0.5, _length) - _length * 0.5
	if _running:
		advance(maxf(step, 0.0))


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not OS.has_feature("movie"):   # a film is recorded at full level, watched or not
		_focus = UNFOCUSED
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focus = 1.0


## Asks for a state. It lands on the next bar line (or beat, for ON_BEAT), or at once with `now`.
## `fade` is how many seconds the change takes once it starts.
func set_state(to: String, now := false, fade := FADE) -> void:
	if not STATES.has(to):
		push_warning("Music: no state named %s" % to)
		return
	_next_fade = fade
	_end = 0.0
	if not _running:   # nothing was playing: start from the beginning
		_running = true
		clock = 0.0
		now = true
		if _player.stream != null:
			_player.play(LEAD)
	if now:
		pending = ""
		_land(to, clock)
	elif to != state or pending != "":
		pending = to


## The music leaves over `seconds`, starting now. The next set_state brings it back.
func fade_out(seconds := 2.0) -> void:
	if not _running:
		return
	pending = ""
	_end = 0.0
	_next_fade = seconds
	_land("dusk_frame", clock)


## Starts a state `seconds` before the end of its loop and falls silent there, so that it stops on
## the tune's last note (backwards: on the tune's first). seconds is at most LOOP, 57.6.
func play_to_end(to: String, seconds: float) -> void:
	if not STATES.has(to):
		push_warning("Music: no state named %s" % to)
		return
	death()
	_running = true
	clock = LOOP - clampf(seconds, 0.0, LOOP)
	_end = LOOP
	_land(to, clock)
	if _player.stream != null:
		_player.play(LEAD + clock)


## An AGAIN: the fight's layer joins at once, louder along the chain. n is the place in the chain, from 1.
func again(n: int) -> void:
	chain = maxi(n, 1)
	_chain_ending = false


## The chain is over: the layer leaves on the next bar line.
func chain_ended() -> void:
	_chain_ending = chain > 0


## Steps of light spent so far today, 0 to 3. Each takes some of the top off the music; the third brings the dusk light.
func light_spent(steps: int) -> void:
	_top_hz = LIGHT_HZ[clampi(steps, 0, LIGHT_HZ.size() - 1)]
	if steps >= 3:
		set_state("dusk_light")


## A death: the music stops at once.
func death() -> void:
	_player.stop()
	_running = false
	state = ""
	pending = ""
	chain = 0
	trim_db = 0.0
	_fade = FADE
	_next_fade = FADE
	_end = 0.0
	for file: String in FILES:
		_set_gain(file, 0.0)


## The morning: the music starts again from the beginning, with all its light.
func morning() -> void:
	death()
	_top_hz = LIGHT_HZ[0]
	if _top != null:
		_top.cutoff_hz = _top_hz
	set_state("morning")


## Quits the game. Quitting while the music plays makes Godot report its files as still in use.
func quit_game() -> void:
	death()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()


## Moves the music's clock on. The game does this itself every frame; a test calls it to step time.
func advance(seconds: float) -> void:
	var before := clock + FADE
	clock += seconds
	var after := clock + FADE
	if _chain_ending and floorf(after / BAR) > floorf(before / BAR):
		chain = 0
		_chain_ending = false
	if pending != "":
		var unit := BEAT if pending in ON_BEAT else BAR
		if floorf(after / unit) > floorf(before / unit):
			var to := pending
			pending = ""
			_land(to, floorf(after / unit) * unit)
	if _end > 0.0 and clock + FADE >= _end:
		fade_out(FADE)
	for file: String in FILES:
		_set_gain(file, move_toward(_gain[file], _target(file), seconds / _fade))
	if _top != null:
		_top.cutoff_hz = lerpf(_top.cutoff_hz, _top_hz, 1.0 - exp(-4.0 * seconds))
	_focus_now = move_toward(_focus_now, _focus, seconds * 2.0)
	_player.volume_db = LEVEL_DB + trim_db + linear_to_db(_focus_now)


## How much of a file is heard now, 0 to 1.
func level(file: String) -> float:
	return _gain.get(file, 0.0)


func bar() -> int:
	return int(clock / BAR)


func _land(to: String, line: float) -> void:
	state = to
	last_change = line
	_fade = _next_fade
	_next_fade = FADE
	if state != "fight":
		chain = 0
	state_changed.emit(state)


func _target(file: String) -> float:
	if file == LAYER:
		return db_to_linear(LAYER_DB[mini(chain, LAYER_DB.size()) - 1]) if state == "fight" and chain > 0 else 0.0
	var heard: Dictionary = STATES.get(state, {})
	return db_to_linear(heard[file]) if heard.has(file) else 0.0


func _set_gain(file: String, gain: float) -> void:
	_gain[file] = gain
	if _index.has(file):
		_sync.set_sync_stream_volume(_index[file], linear_to_db(maxf(gain, 0.0001)))


func _load(file: String) -> AudioStreamOggVorbis:
	var path := dir + file + ".ogg"
	if ResourceLoader.exists(path):   # imported by the editor: how an exported game finds it
		return load(path) as AudioStreamOggVorbis
	if FileAccess.file_exists(path):  # a file the editor has not seen yet
		return AudioStreamOggVorbis.load_from_file(path)
	return null
