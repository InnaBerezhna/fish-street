extends SceneTree
## Headless check of the sound kit. It exits with 1 when any check fails.
##   Godot --headless --path <project> --script res://sound/selftest.gd
## Add  -- --note=<path to features/sound/design.md>  if the sound note is somewhere unusual.

# Each row of the event table in the sound note, by its first cell, and the recipes that answer it.
const ROWS := {
	"Step, on stone, tile, cloth, wire": ["step_stone", "step_tile", "step_cloth", "step_wire"],
	"Jump, land": ["jump", "land"],
	"Catch a ledge": ["ledge_catch"],
	"Bounce off cloth": ["cloth_bounce"],
	"Land on a dog": ["land_dog"],
	"A dog goes on its back": ["dog_on_back"],
	"A dog is flattened": ["dog_flat"],
	"Claw": ["claw"],
	"Bat a thing, a thing lands": ["bat", "thing_lands_pot", "thing_lands_can", "thing_lands_tile", "thing_lands_crate"],
	"Yowl": ["yowl"],
	"\"AGAIN\", Tag": ["again", "tag"],
	"Pile-on": ["pile_on"],
	"Bite": ["bite"],
	"A dog notices, a dog gives up": ["dog_notices", "dog_gives_up"],
	"A step of light is spent": ["light_spent"],
	"A find is taken": ["find_taken"],
	"The tap": ["tap"],
	"Purr": ["purr"],
	"The grey cat's bell": ["grey_bell"],
	"A receipt is written": ["receipt"],
	"Interface: move, press, cannot": ["ui_move", "ui_press", "ui_cannot"],
}
# The recipes that answer the Sound column of the six cut-scene scripts.
const CUES := ["sea", "dogs_far", "yelps_far", "kitten_meow", "yowl", "dog_claws", "dog_claws_away", "claws_backwards", "claws_on_roof",
	"grey_bell", "bell_twice", "bell_steps", "bell_coming", "bell_going", "small_paws", "paws_backwards", "paws_on_tile", "paws_on_stone",
	"old_paws", "heavy_paws", "sniff", "sniff_in_tin", "tick", "growl", "growl_pack", "dog_notices", "dog_gives_up", "purr", "purr_kitten",
	"purr_tomcat", "purr_old", "purr_grey", "tap", "gate_hinges", "dull_knock", "tin_click", "cap_on_stone", "land", "fish_on_stone",
	"land_dog", "dog_on_back", "dog_flat", "tongue_on_tin", "cloth_bounce", "shutter_creak", "shutter_down", "ledge_catch"]
const USES := ["street", "fight", "cutscene", "interface"]
const TIERS := ["small", "medium", "large", ""]
const PEAK_TOP := 0.95     # of full scale: every stream must peak below this
const RMS_FLOOR := 0.004   # of full scale: quieter than this over its whole length counts as silent
const SHOT_SECONDS := [0.01, 4.0]    # a one-shot is this long
const HELD_SECONDS := [1.0, 10.0]     # a held sound is this long
const STEP := 1.0 / 60.0

var fails := 0


class Catch extends Logger:
	var lines: Array[String] = []
	var lock := Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor: bool, kind: int, _traces: Array) -> void:
		lock.lock()
		lines.append("%s %s:%d %s %s" % [["error", "warning", "script error", "shader error"][kind], file, line, code, rationale])
		lock.unlock()


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL  ", what)


func _initialize() -> void:
	_run()


func _run() -> void:
	var caught := Catch.new()
	OS.add_logger(caught)
	await process_frame   # the autoloads are ready from the first frame on
	var sound: Node = root.get_node_or_null("Sound")
	if sound == null:
		sound = (load("res://sound/sfx.gd") as GDScript).new()
		root.add_child(sound)
	var music: Node = root.get_node_or_null("Music")
	if music == null:
		music = (load("res://sound/music.gd") as GDScript).new()
		root.add_child(music)
	music.set_process(false)   # this test moves the music's clock itself

	_buses(sound)
	_note(sound)
	_streams(sound)
	await _playing(sound)
	_bars(music)
	await _files(music)
	_cutscene_calls(music)
	await _link(sound, music)
	_no_files()

	var expected := 0   # the two wrong names this test uses on purpose
	for line in caught.lines:
		if "no_such_" in line:
			expected += 1
		else:
			check(false, "the engine reported: " + line)
	check(expected == 4, "a wrong event, state, cue and music name each give one warning, found %d" % expected)
	OS.remove_logger(caught)
	await create_timer(0.3).timeout   # the engine lets go of stopped sounds a moment later, and calls them leaked if it closes first
	print("SELFTEST FAIL: %d checks failed" % fails if fails > 0 else "SELFTEST PASS")
	quit(1 if fails > 0 else 0)


func _buses(sound: Node) -> void:
	for b: String in sound.BUSES:
		check(AudioServer.get_bus_index(b) != -1, "there is an audio bus named %s" % b)
	check(AudioServer.bus_count == 4, "there are four buses, found %d" % AudioServer.bus_count)


func _note(sound: Node) -> void:
	var recipes: Dictionary = sound.RECIPES
	for row: String in ROWS:
		for event: String in ROWS[row]:
			check(recipes.has(event), "the note's event '%s' has the recipe %s" % [row, event])
	for event: String in CUES:
		check(recipes.has(event), "the cut-scene scripts' sound %s has a recipe" % event)
	var paths := ["res://features/sound/design.md", ProjectSettings.globalize_path("res://").path_join("../../../fish-street/features/sound/design.md")]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--note="):
			paths = [arg.trim_prefix("--note=")]
	var text := ""
	for path: String in paths:
		if text == "" and FileAccess.file_exists(path):
			text = FileAccess.get_file_as_string(path)
	if text == "":
		print("note  the sound note was not found, so its table was not read; the list in this file was used")
		return
	var in_table := false
	var rows := 0
	for line in text.split("\n"):
		if line.begins_with("| Event |"):
			in_table = true
		elif in_table and not line.begins_with("|"):
			break
		elif in_table and not line.begins_with("|---"):
			rows += 1
			var first := line.split("|")[1].strip_edges()
			check(ROWS.has(first), "the note's event '%s' is known to this test" % first)
	check(rows == ROWS.size(), "the note's table has %d events and this test knows %d" % [rows, ROWS.size()])
	print("note  %d events read from the sound note, %d recipes in all" % [rows, recipes.size()])


func _streams(sound: Node) -> void:
	var start := Time.get_ticks_msec()
	sound.wait_built()
	print("built every recipe on the worker threads; waited %d ms for it" % (Time.get_ticks_msec() - start))
	var slowest := ["", 0]
	var all_built := 0
	print("%-18s %-7s %4s %8s %9s %9s %8s" % ["event", "tier", "vars", "seconds", "peak dB", "rms dB", "about Hz"])
	for event: String in sound.RECIPES:
		var r: Dictionary = sound.RECIPES[event]
		var held: bool = r.get("loop", false)
		check(r.get("tells", "") != "", "%s says what it tells the player" % event)
		check(r.get("tier") in TIERS, "%s has a tier" % event)
		check(r.get("use", "street") in USES, "%s says where it is used" % event)
		check(AudioServer.get_bus_index(r.get("bus", "Effects")) != -1, "%s plays on a bus that exists" % event)
		var began := Time.get_ticks_usec()
		sound.build(event)
		var took := Time.get_ticks_usec() - began
		all_built += took
		if took > slowest[1]:
			slowest = [event, took]
		var streams: Array = sound.variations(event)
		check(held or streams.size() >= 3, "%s has at least three variations, found %d" % [event, streams.size()])
		var seen := {}
		var worst_peak := 0.0
		var least_rms := 1.0
		var seconds := 0.0
		var pitch := 0.0   # zero crossings, as a rough "how high does it sit", in Hz
		for wav: AudioStreamWAV in streams:
			var data := wav.data
			var n := data.size() / 2
			var top := 0
			var sum := 0.0
			var crossings := 0
			var was := 0
			for i in n:
				var v := data.decode_s16(i * 2)
				top = maxi(top, absi(v))
				sum += float(v) * v
				if v != 0 and signi(v) != was:
					crossings += 1
					was = signi(v)
			var peak := top / 32768.0
			var rms := sqrt(sum / maxi(n, 1)) / 32768.0
			seconds = float(n) / wav.mix_rate
			pitch = crossings / 2.0 / seconds
			var span: Array = HELD_SECONDS if held else SHOT_SECONDS
			check(peak < PEAK_TOP, "%s peaks below full scale, found %.3f" % [event, peak])
			check(rms > RMS_FLOOR, "%s is not silent, rms %.4f" % [event, rms])
			check(seconds >= span[0] and seconds <= span[1], "%s is %.3f s long, wanted %.3f to %.1f" % [event, seconds, span[0], span[1]])
			check(held == (wav.loop_mode == AudioStreamWAV.LOOP_FORWARD), "%s loops only if it is a held sound" % event)
			seen[data.slice(0, 4000)] = true
			worst_peak = maxf(worst_peak, peak)
			least_rms = minf(least_rms, rms)
		check(seen.size() == streams.size(), "the variations of %s differ from each other" % event)
		print("%-18s %-7s %4d %8.3f %9.1f %9.1f %8.0f" % [event, r["tier"] if r["tier"] != "" else "-", streams.size(), seconds, linear_to_db(worst_peak), linear_to_db(least_rms), pitch])
	print("built again on one thread: %.0f ms for all, and %.1f ms for the slowest, %s" % [all_built / 1000.0, slowest[1] / 1000.0, slowest[0]])


func _playing(sound: Node) -> void:
	var duck: AudioEffectAmplify = sound._duck
	check(duck != null and duck.volume_db == 0.0, "the music is not ducked before any sound")
	sound.play("land_dog", null, 6.0)
	check(duck.volume_db == 0.0, "a medium-tier sound does not duck the music")
	check(is_equal_approx(sound._last["land_dog"][1].pitch_scale, pow(2.0, -3.0 / 12.0)), "a landing on a dog for 6 is three semitones deeper")
	sound.play("ui_move")
	sound.play("again", null, 2.0)
	var first: Array = sound._last["again"]
	var before: float = first[1].volume_db
	check(is_equal_approx(first[1].pitch_scale, pow(2.0, 3.0 / 12.0)), "AGAIN at the third place of a chain is three semitones up, the third note of D minor")
	check(first[1].bus == "Effects" and sound._last["ui_move"][1].bus == "Interface", "effects and interface sounds go to their own buses")
	sound.play("again", null, 2.0)
	check(sound._last["again"][1] == first[1] and is_equal_approx(first[1].volume_db, before + 2.0), "two of one event in one frame play once, 2 dB louder")
	var t0: int = sound._duck_from
	check(is_equal_approx(duck.volume_db, sound.DUCK_DB), "a large-tier sound ducks the music by %.0f dB at once" % -sound.DUCK_DB)
	sound._duck_step(t0 + 250)
	check(duck.volume_db < 0.0 and duck.volume_db > sound.DUCK_DB, "the music is on its way back after a quarter of a second")
	sound._duck_step(t0 + 500)
	check(duck.volume_db == 0.0, "the music is all the way back within half a second")
	for event: String in sound.RECIPES:   # every event plays, at a place and everywhere, without an error
		if not sound.RECIPES[event].get("loop", false):
			sound.play(event, Vector3(1, 0, 2) if event.begins_with("thing_") or event == "grey_bell" else null, 1.0)
	sound.play("no_such_event")   # a wrong name is a warning in the log, never a stop
	sound.hold("purr", true)
	check(sound._held.has("purr") and sound._held["purr"].playing, "the purr is held")
	sound.hold("purr", false)
	check(not sound._held.has("purr"), "the purr is let go")
	await process_frame
	sound.play("again")
	check(sound._last["again"][0] == Engine.get_process_frames() and sound._last["again"][1].volume_db == 0.0, "the same event in the next frame plays again")


# Steps the clock until the state is `want`, and returns the clock just before the step that changed it.
func _run_to(music: Node, want: String) -> float:
	var before: float = music.clock
	for i in 2000:
		if music.state == want:
			break
		before = music.clock
		music.advance(STEP)
	return before


func _bars(music: Node) -> void:
	var bar: float = music.BAR
	var fade: float = music.FADE
	music.morning()
	check(music.state == "morning" and music.clock == 0.0, "the morning starts the music from the beginning")
	music.advance(fade + STEP)
	check(is_equal_approx(music.level("morning"), 1.0), "the morning is heard")
	for want: String in ["fight", "dusk_light", "dusk_frame", "ten_days", "ten_days_last_beat", "last_day", "without_you", "backwards", "morning"]:
		var unit: float = music.BEAT if want in music.ON_BEAT else bar
		var was: String = music.state
		for i in 37 + want.length() * 5:   # ask at a different place in the bar each time
			music.advance(STEP)
		music.set_state(want)
		check(music.state == was and music.pending == want, "%s waits for its line" % want)
		var before := _run_to(music, want)
		var line: float = music.last_change
		check(music.state == want, "the music reaches %s" % want)
		check(absf(line / unit - roundf(line / unit)) < 0.0001, "%s lands on a %s line: %.4f s is %.4f of them" % [want, "beat" if unit < bar else "bar", line, line / unit])
		check(before < line - fade and music.clock >= line - fade - 0.0001, "%s starts to change one fade before its line (%.3f, line %.3f)" % [want, music.clock, line])
		while music.clock < line:
			music.advance(STEP)
		check(music.clock - line < STEP + 0.0001, "the test stands on the line of %s" % want)
		for file: String in music.FILES:
			var heard: Dictionary = music.STATES[want]
			var wanted := db_to_linear(heard[file]) if heard.has(file) else 0.0
			check(absf(music.level(file) - wanted) < 0.12, "on the line of %s, %s is at %.2f, found %.2f" % [want, file, wanted, music.level(file)])

	music.set_state("fight", true)
	check(music.state == "fight", "a state can be set at once")
	music.advance(0.3)
	check(music.level("fight_layer") == 0.0, "the fight's layer is silent before an AGAIN")
	for n in [1, 2, 3, 5]:
		music.again(n)
		music.advance(fade + STEP)
		var wanted := db_to_linear(music.LAYER_DB[mini(n, 3) - 1])
		check(absf(music.level("fight_layer") - wanted) < 0.01, "AGAIN %d brings the layer to %.2f, found %.2f" % [n, wanted, music.level("fight_layer")])
	while fposmod(music.clock, bar) < 0.5 or fposmod(music.clock, bar) > 1.0:   # stand well inside a bar
		music.advance(STEP)
	music.chain_ended()
	music.advance(STEP)
	check(music.level("fight_layer") > 0.9, "the layer stays to the end of its bar")
	var next_line: float = (floorf((music.clock + fade) / bar) + 1.0) * bar
	while music.clock < next_line:
		music.advance(STEP)
	check(music.level("fight_layer") < 0.12 and music.chain == 0, "the layer has left on the next bar line, found %.2f" % music.level("fight_layer"))
	music.again(1)
	music.set_state("morning", true)
	check(music.chain == 0, "leaving the fight ends the chain")

	music.light_spent(1)
	check(music._top_hz == music.LIGHT_HZ[1] and music.pending == "", "one step of light takes some of the top off the music")
	music.light_spent(3)
	check(music.pending == "dusk_light", "the third step of light asks for the dusk light")
	music.death()
	check(music.state == "" and music.pending == "" and not music._player.playing, "a death stops the music at once")
	for file: String in music.FILES:
		check(music.level(file) == 0.0, "after a death %s is silent" % file)
	music.set_state("no_such_state")   # a wrong name is a warning in the log, never a stop
	music.morning()
	check(music.state == "morning" and music.clock == 0.0 and music._top_hz == music.LIGHT_HZ[0], "the next morning starts again from the beginning, with all its light")


func _files(music: Node) -> void:
	var lengths := {}
	for file: String in music.FILES:
		check(not music.missing.has(file), "the music file %s.ogg is there" % file)
		if music._index.has(file):
			var stream: AudioStreamOggVorbis = music._sync.get_sync_stream(music._index[file])
			var bars: float = (stream.get_length() - music.LEAD) / music.BAR
			lengths[snappedf(stream.get_length(), 0.001)] = true
			check(absf(bars - roundf(bars)) < 0.002, "%s.ogg is a whole number of bars after its lead-in: %.3f s is %.4f bars" % [file, stream.get_length(), bars])
			check(stream.loop and stream.bpm == music.BPM, "%s.ogg loops at %d beats a minute" % [file, music.BPM])
			print("music %-12s %.3f s: a lead-in of %.1f s and %.4f bars" % [file, stream.get_length(), music.LEAD, bars])
	check(lengths.size() <= 1, "every music file has the same length, found %s" % str(lengths.keys()))
	if music._index.is_empty():
		return
	# The music's own clock, against the audio output's own position: wall time would fail on a busy machine.
	music.morning()
	check(music._player.playing, "with its files the music plays")
	await _follow(music, 1.0, "in the first second")
	var loop: float = music._length
	music._player.seek(music.LEAD + loop - 0.5)
	music.clock = loop - 0.5
	var waited := Time.get_ticks_msec()
	while absf(_heard(music) - (loop - 0.5)) > 0.25 and Time.get_ticks_msec() - waited < 5000:
		await process_frame   # until the output reports the new place
	await _follow(music, loop + 0.5, "across the end of the loop")
	var place: float = music._player.get_playback_position()
	check(place >= music.LEAD - 0.01 and place < music.LEAD + loop * 0.5, "after the loop the files play from just past their lead-in, found %.3f s" % place)
	music.death()


# Where the output is, in seconds into the loop.
func _heard(music: Node) -> float:
	return music._player.get_playback_position() - music.LEAD + AudioServer.get_time_since_last_mix()


# Steps the music's clock once a frame until it passes `until`. The clock never runs back, so it must lie
# between the furthest place read just before a step and the furthest read just after one.
func _follow(music: Node, until: float, when: String) -> void:
	var low: float = music.clock
	var high: float = music.clock
	var began := Time.get_ticks_msec()
	while music.clock < until and Time.get_ticks_msec() - began < 30000:
		await process_frame
		var loop: float = music._length
		var before: float = music.clock + fposmod(_heard(music) - fposmod(music.clock, loop) + loop * 0.5, loop) - loop * 0.5
		music._process(0.0)
		var after: float = music.clock + fposmod(_heard(music) - fposmod(music.clock, loop) + loop * 0.5, loop) - loop * 0.5
		low = maxf(low, before)
		high = maxf(high, maxf(before, after))
	check(music.clock >= until, "%s the output moves and the clock with it, reached %.3f of %.3f s" % [when, music.clock, until])
	check(music.clock >= low - 0.05 and music.clock <= high + 0.05, "%s the clock follows the output: %.3f s, output between %.3f and %.3f" % [when, music.clock, low, high])


func _cutscene_calls(music: Node) -> void:
	music.morning()
	music.advance(1.0)
	music.fade_out(2.0)
	music.advance(1.0)
	check(music.state == "dusk_frame" and absf(music.level("morning") - 0.5) < 0.01, "halfway through a 2 s fade out the music is at half, found %.2f" % music.level("morning"))
	music.advance(1.1)
	check(music.level("morning") == 0.0, "after the fade out there is no music")
	music.set_state("morning", false, 2.0 * music.BAR)
	_run_to(music, "morning")
	music.advance(music.BAR)
	check(music.level("morning") > 0.4 and music.level("morning") < 0.7, "a two-bar change is half in after a bar, found %.2f" % music.level("morning"))
	music.trim_db = -8.0
	music.advance(STEP)
	check(is_equal_approx(music._player.volume_db, music.LEVEL_DB - 8.0), "trim_db lowers the music")
	music.play_to_end("backwards", 8.0)
	check(music.state == "backwards" and music.trim_db == 0.0 and is_equal_approx(music.clock, music.LOOP - 8.0), "play_to_end starts 8 s before the end of the loop")
	music.advance(7.5)
	check(music.state == "backwards", "it still plays half a second before the end")
	for i in 40:
		music.advance(STEP)
	check(music.state == "dusk_frame" and music.level("backwards") == 0.0, "it is silent at the end of the loop")
	music.death()


class Director extends Node:
	signal cue(name: String)
	signal music(state: String)
	signal finished(state: Dictionary)
	var clock := 1.0
	var total := 20.0
	var beats: Array = [{seconds = 6.0, cues = []}, {seconds = 14.0, cues = [{at = 2.0, music = "sea_only"}]}]


func _link(sound: Node, music_node: Node) -> void:
	var director := Director.new()
	var link: Node = (load("res://sound/cutscene_link.gd") as GDScript).new()
	root.add_child(director)
	root.add_child(link)
	link.connect_to(director)
	for cue_name: String in link.CUES:
		var entry: Variant = link.CUES[cue_name]
		var event: String = entry[0] if entry is Array else entry
		check(sound.RECIPES.has(event), "the cue %s names a recipe, %s" % [cue_name, event])
		if not sound.RECIPES.has(event):
			continue
		director.cue.emit(cue_name)
		if sound.RECIPES[event].get("loop", false):
			check(sound._held.has(event), "the cue %s holds its sound" % cue_name)
			director.cue.emit(cue_name + "_off")
			check(not sound._held.has(event), "the cue %s_off lets it go" % cue_name)
		else:
			check(sound._last.has(event), "the cue %s plays" % cue_name)
	for state: String in link.MUSIC:
		director.music.emit(state)
		music_node.advance(3.0)
	director.music.emit("backwards")
	check(is_equal_approx(music_node.clock, music_node.LOOP - 7.0), "backwards is timed to end at the script's quiet, 7 s on, found %.2f" % (music_node.LOOP - music_node.clock))
	director.music.emit("one_instrument")
	check(sound._held.has("string_phrase"), "one instrument joins")
	director.finished.emit({})
	check(sound._held.is_empty(), "the end of a cut-scene lets every held sound go")
	director.cue.emit("no_such_cue")
	director.music.emit("no_such_music")
	music_node.death()
	link.free()
	director.free()
	await process_frame


func _no_files() -> void:
	var bare: Node = (load("res://sound/music.gd") as GDScript).new()
	bare.dir = "res://sound/no-such-folder/"
	root.add_child(bare)
	bare.set_process(false)
	check(bare.missing.size() == bare.FILES.size(), "the second music node finds no files")
	bare.morning()
	bare.advance(1.0)
	bare.set_state("fight")
	_run_to(bare, "fight")
	bare.again(1)
	bare.advance(1.0)
	bare.chain_ended()
	bare.light_spent(3)
	_run_to(bare, "dusk_light")
	check(bare.state == "dusk_light" and bare.last_change > 0.0 and absf(bare.last_change / bare.BAR - roundf(bare.last_change / bare.BAR)) < 0.0001, "with no music files the states still change on bar lines")
	bare.death()
	bare.morning()
	check(bare.state == "morning" and not bare._player.playing, "with no music files nothing plays and nothing breaks")
	bare.free()
