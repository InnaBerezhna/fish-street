extends SceneTree
## Measures the tempo and the place of the beat in sound files. It cannot hear; it counts.
##   Godot --headless --path <project> --script res://sound/tools/beat.gd -- [--loop=3,24] [--grid=4] <file.raw> ...
## Each file is mono 16-bit samples at 11000 a second, made with
##   ffmpeg -i music.ogg -ac 1 -ar 11000 -f s16le music.raw
## For each file it prints
##   pulse     the strongest pulse between 70 and 140 beats a minute
##   tempo     the tempo found from how the note grid drifts against 100 a minute over the file
##             (the grid is eighth notes; --grid=4 follows sixteenths, for music that plays them)
##   beat ms   where the first beat lies after the start of the file
##   wobble    how far the grid strays from a steady tempo, in ms
## With --loop=<first bar>,<bars> it also prints where that run of bars starts and ends, counting
## bar 1 from the first beat, and the stretch that makes it exactly that many bars at 100 a minute.

const RATE := 11000
const HOP := 110             # 10 ms
const FPS := float(RATE) / HOP
const PLANNED := 100.0
const BEAT := 60.0 / PLANNED
const WINDOW := 8.0          # seconds of music in one measurement of the grid
const EVERY := 4.0           # seconds from one measurement to the next


var _step := BEAT / 2.0      # the grid that is followed: eighth notes


func _initialize() -> void:
	var loop: PackedStringArray = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--grid="):
			_step = BEAT / float(arg.trim_prefix("--grid="))
	print("%-22s %8s %7s %8s %8s %7s" % ["file", "seconds", "pulse", "tempo", "beat ms", "wobble"])
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--loop="):
			loop = arg.trim_prefix("--loop=").split(",")
		elif not arg.begins_with("--"):
			_measure(arg, loop)
	quit()


func _measure(path: String, loop: PackedStringArray) -> void:
	var bytes := FileAccess.get_file_as_bytes(path)
	var frames := bytes.size() / 2 / HOP
	var rise := PackedFloat32Array()   # how much louder each 10 ms is than the one before: where notes start
	rise.resize(frames)
	var last := 0.0
	for n in frames:
		var sum := 0.0
		for i in HOP:
			var v := bytes.decode_s16((n * HOP + i) * 2) / 32768.0
			sum += v * v
		var level := log(sum / HOP + 0.000001)
		rise[n] = maxf(level - last, 0.0) if n > 0 else 0.0
		last = level

	var pulse := 0.0
	var pulse_power := 0.0
	for pass_no in 2:   # every half beat a minute, then every hundredth around the best
		var bpm := 70.0 if pass_no == 0 else pulse - 1.0
		var to := 140.0 if pass_no == 0 else pulse + 1.0
		while bpm <= to:
			var power := 0.0
			for harmonic: int in [1, 2, 4]:
				power += _pulse(rise, 0, frames, bpm * harmonic)[0]
			if power > pulse_power:
				pulse_power = power
				pulse = bpm
			bpm += 0.5 if pass_no == 0 else 0.01

	# The note grid, measured every few seconds and followed along the file.
	var at: Array[float] = []      # the middle of each measurement, seconds
	var grid: Array[float] = []    # where the grid lies there: a grid line is at grid + any number of grid notes
	var start := 0.0
	while (start + WINDOW) * FPS <= frames:
		var angle: float = _pulse(rise, int(start * FPS), int((start + WINDOW) * FPS), 60.0 / _step)[1]
		var here := fposmod(-angle / TAU * _step, _step)
		if not grid.is_empty():   # the nearest place to the last one, so a slow drift is followed
			here = grid[-1] + fposmod(here - grid[-1] + _step * 0.5, _step) - _step * 0.5
		at.append(start + WINDOW * 0.5)
		grid.append(here)
		start += EVERY
	var count := at.size()
	if OS.get_cmdline_user_args().has("--show"):   # the grid at each measurement, in ms
		print("    grid ms: ", " ".join(grid.map(func(g: float) -> String: return "%.0f" % (g * 1000.0))))
	var mean_t := 0.0
	var mean_g := 0.0
	for i in count:
		mean_t += at[i] / count
		mean_g += grid[i] / count
	var above := 0.0
	var below := 0.0
	for i in count:
		above += (at[i] - mean_t) * (grid[i] - mean_g)
		below += (at[i] - mean_t) * (at[i] - mean_t)
	var drift := above / below        # seconds the grid moves in a second of music
	var wobble := 0.0
	for i in count:
		wobble += pow(grid[i] - (mean_g + drift * (at[i] - mean_t)), 2.0) / count

	# The first beat: the beat's own pulse says which grid note, the grid says exactly where.
	var first_beat := _on_grid(fposmod(-float(_pulse(rise, 0, int(16.0 * FPS), PLANNED)[1]) / TAU * BEAT, BEAT), at, grid, drift)
	if first_beat > BEAT - 0.1:
		first_beat -= BEAT
	print("%-22s %8.2f %7.2f %8.3f %8.0f %7.1f" % [path.get_file(), frames / FPS, pulse, PLANNED * (1.0 - drift), first_beat * 1000.0, sqrt(wobble) * 1000.0])

	if loop.size() == 2:
		var bars := int(loop[1])
		var from := _on_grid(first_beat + (int(loop[0]) - 1) * 4 * BEAT * (1.0 + drift), at, grid, drift)
		var to := _on_grid(from + bars * 4 * BEAT * (1.0 + drift), at, grid, drift)
		print("    bar %s starts at %.4f s, %d bars end at %.4f s: %.4f s long, to be played %.5f times as fast for %.1f s" % [
			loop[0], from, bars, to, to - from, (to - from) / (bars * 4 * BEAT), bars * 4 * BEAT])
		print("    CUT %s %d %d %.6f" % [path.get_file().get_basename(), roundi(from * 48000.0), roundi(to * 48000.0), (to - from) / (bars * 4 * BEAT)])


# The strength and the angle of a pulse of `bpm` in the rises between two frames.
func _pulse(rise: PackedFloat32Array, from: int, to: int, bpm: float) -> Array:
	var turn := TAU * bpm / 60.0 / FPS
	var re := 0.0
	var im := 0.0
	for n in range(from, to):
		re += rise[n] * cos(turn * (n + 0.5))
		im -= rise[n] * sin(turn * (n + 0.5))
	return [sqrt(re * re + im * im) / (to - from), atan2(im, re)]


# The grid line nearest to a time, by the measurement taken nearest to that time.
func _on_grid(time: float, at: Array[float], grid: Array[float], drift: float) -> float:
	var near := 0
	for i in at.size():
		if absf(at[i] - time) < absf(at[near] - time):
			near = i
	var line := grid[near] + drift * (time - at[near])
	return line + roundf((time - line) / _step) * _step
