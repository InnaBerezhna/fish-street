extends Node
## Every sound effect of the game, made in code and kept as AudioStreamWAV. Autoload it as "Sound".
##   Sound.play("land_dog", where, amount)   one shot. where: a Vector3, or null for everywhere.
##   Sound.hold("purr", true)                a held sound, on and off. A purr is also felt in the controller.
## Tuning a sound is changing the numbers on its line in RECIPES. README.md says how to add one.

const RATE := 44100
const BUSES := ["Master", "Music", "Effects", "Interface"]
const PEAK := {"small": 0.28, "medium": 0.5, "large": 0.7, "": 0.3}  # a tier is also a loudness
const DUCK_DB := -6.0     # the music under a large-tier sound
const DUCK_HOLD := 0.12   # seconds it stays down
const DUCK_BACK := 0.5    # seconds until the music is all the way back
const VOICES := 12        # sounds at once, of each kind (at a place, and everywhere)
const MINOR := [0, 2, 3, 5, 7, 8, 10, 12, 14, 15, 17]  # the notes of D minor, in semitones
const SOURCES := ["sine", "tri", "saw", "square", "noise"]
const MID := 0.35         # where the middle pitch of a three-pitch slide falls, 0 to 1

# A recipe: tier, tells (what the sound tells the player), parts, and if needed
#   vars    how many variations are made (3)        jit   how far they differ, semitones (0.8)
#   rnd     [semitones, dB] changed on every play ([0.6, 1.5])
#   amt     what `amount` does: semitones for each 1 of it, or "note" to climb D minor
#   amt_db  dB for each 1 of amount, up to 3        bus   "Effects" unless said
#   loop    true for a held sound                   peak  loudness, if not the tier's
#   use     where it is heard: "street" unless said; "fight", "cutscene", "interface"
#   of, times, levels   in place of parts: another recipe's sound, repeated at these seconds and levels
#   rev     true plays it backwards
# A part: s  sine | tri | saw | square | noise      f  [from, to] or [from, middle, to], Hz
#   len  seconds      at  start, seconds      a  fade in, seconds      curve  fade out (0 = none)
#   vol     vib [Hz, semitones]     am [Hz, depth]     lp [from, to] Hz     hp Hz     bp [from, to, Q]
static var RECIPES := {
	# Moving
	step_stone = {tier = "small", tells = "Your paws are on stone: firm ground, where dogs walk too.", vars = 4, parts = [
		{s = "noise", len = 0.035, lp = [2600, 700], a = 0.001}, {s = "sine", f = [230, 140], len = 0.03, vol = 0.6}]},
	step_tile = {tier = "small", tells = "Your paws are on roof tile: you are up high.", vars = 4, parts = [
		{s = "noise", len = 0.02, hp = 1500, a = 0.001, vol = 0.7}, {s = "sine", f = [1900, 1500], len = 0.035}]},
	step_cloth = {tier = "small", tells = "Your paws are on cloth: a jump from here bounces.", vars = 4, parts = [
		{s = "noise", len = 0.07, lp = [900, 250], a = 0.008}]},
	step_wire = {tier = "small", tells = "Your paws are on a wire: narrow footing.", vars = 4, parts = [
		{s = "sine", f = [2600, 2560], len = 0.09, curve = 3.0}, {s = "sine", f = [3900, 3850], len = 0.05, vol = 0.4},
		{s = "sine", f = [190, 170], len = 0.12, vol = 0.5}]},
	step_tin = {tier = "small", tells = "Your paws are on tin: it may slide or give way.", vars = 4, parts = [
		{s = "noise", len = 0.03, bp = [1800, 1400, 4.0], a = 0.001}, {s = "square", f = [640, 600], len = 0.04, vol = 0.25, lp = [3000, 1200]}]},
	jump = {tier = "small", tells = "Your jump was taken: you are in the air.", parts = [
		{s = "noise", len = 0.13, bp = [500, 1900, 1.2], a = 0.02, curve = 1.5}]},
	land = {tier = "small", tells = "You are down and can jump again.", parts = [
		{s = "sine", f = [140, 60], len = 0.09}, {s = "noise", len = 0.04, lp = [700, 300], vol = 0.5}]},
	ledge_catch = {tier = "small", tells = "Your claws caught the ledge: you did not fall.", parts = [
		{s = "noise", len = 0.045, bp = [3200, 2200, 2.0], a = 0.002}, {s = "noise", len = 0.05, at = 0.075, bp = [2800, 1900, 2.0], a = 0.002}]},
	cloth_bounce = {tier = "medium", tells = "The cloth threw you up: you are higher than a jump goes.", parts = [
		{s = "sine", f = [140, 430], len = 0.3, vib = [24, 1.2], curve = 1.5}, {s = "tri", f = [280, 860], len = 0.2, vol = 0.3}]},

	# The fight
	land_dog = {use = "fight", tier = "medium", tells = "Your pounce hit a dog: the deeper the thump, the bigger the number.", amt = -0.5, parts = [
		{s = "sine", f = [180, 50], len = 0.22}, {s = "noise", len = 0.05, lp = [1200, 300], vol = 0.45}]},
	dog_on_back = {use = "fight", tier = "medium", tells = "The dog is on its back: the next hit on it counts double.", parts = [
		{s = "saw", f = [950, 1150, 380], len = 0.3, bp = [2000, 800, 2.5], a = 0.01, curve = 1.2},
		{s = "sine", f = [950, 1150, 380], len = 0.3, vol = 0.4, a = 0.01, curve = 1.2}]},
	dog_flat = {use = "fight", tier = "large", tells = "The dog is flat and out of the fight.", parts = [
		{s = "sine", f = [160, 45], len = 0.26}, {s = "noise", len = 0.06, lp = [1500, 300], vol = 0.5},
		{s = "sine", f = [58, 40], len = 0.55, vol = 0.7, a = 0.03}, {s = "sine", f = [587, 880], len = 0.24, at = 0.1, vol = 0.3, a = 0.01}]},
	claw = {use = "fight", tier = "small", tells = "Your Claw swung: a dog in reach is hit and pushed.", parts = [
		{s = "noise", len = 0.09, bp = [4500, 1500, 1.5], am = [90, 0.6], a = 0.002}]},
	bat = {use = "fight", tier = "medium", tells = "Your Bat connected: the thing is flying.", parts = [
		{s = "sine", f = [420, 250], len = 0.06}, {s = "noise", len = 0.015, lp = [4000, 1500], vol = 0.6}]},
	thing_lands_pot = {use = "fight", tier = "medium", tells = "The pot came down and broke: what was under it is hit, and dogs near heard it.", parts = [
		{s = "sine", f = [260, 150], len = 0.08, vol = 0.8}, {s = "noise", len = 0.05, hp = 1000},
		{s = "sine", f = [2100, 2000], len = 0.07, at = 0.02, vol = 0.5}, {s = "sine", f = [3300, 3200], len = 0.06, at = 0.06, vol = 0.4},
		{s = "sine", f = [2700, 2650], len = 0.09, at = 0.11, vol = 0.35}]},
	thing_lands_can = {use = "fight", tier = "medium", tells = "The can came down: what was under it is hit, and dogs near heard it.", parts = [
		{s = "square", f = [830, 800], len = 0.18, lp = [5000, 1500], vol = 0.5}, {s = "sine", f = [1370, 1350], len = 0.22, vol = 0.5},
		{s = "sine", f = [2210, 2190], len = 0.15, vol = 0.35}, {s = "noise", len = 0.03, hp = 2500, vol = 0.6},
		{s = "sine", f = [1370, 1340], len = 0.1, at = 0.17, vol = 0.3}]},
	thing_lands_tile = {use = "fight", tier = "medium", tells = "The tile came down and cracked: what was under it is hit, and dogs near heard it.", parts = [
		{s = "noise", len = 0.03, hp = 2000}, {s = "sine", f = [1500, 1400], len = 0.05, vol = 0.7},
		{s = "noise", len = 0.08, at = 0.04, bp = [3000, 1800, 1.0], vol = 0.5}]},
	thing_lands_crate = {use = "fight", tier = "medium", tells = "The crate came down: what was under it is hit, and dogs near heard it.", parts = [
		{s = "sine", f = [300, 170], len = 0.09}, {s = "noise", len = 0.12, lp = [2200, 500], vol = 0.7},
		{s = "sine", f = [240, 150], len = 0.08, at = 0.09, vol = 0.6}, {s = "noise", len = 0.06, at = 0.09, lp = [1500, 400], vol = 0.4}]},
	yowl = {use = "fight", tier = "medium", tells = "Tux yowled: dogs near take 1 and turn, dogs farther off are coming.", vars = 6, jit = 2.0, rnd = [1.5, 2.0], parts = [
		{s = "saw", f = [520, 800, 430], len = 0.55, bp = [1000, 2300, 2.0], vib = [6, 0.3], a = 0.04, curve = 0.8},
		{s = "sine", f = [520, 800, 430], len = 0.55, vol = 0.5, vib = [6, 0.3], a = 0.04, curve = 0.8}]},
	again = {use = "fight", tier = "large", tells = "AGAIN: this cat has another go. The note climbs with the chain.", amt = "note", amt_db = 0.7, jit = 0.1, rnd = [0.1, 0.5], parts = [
		{s = "tri", f = [587, 587], len = 0.1, curve = 1.0}, {s = "square", f = [587, 587], len = 0.1, vol = 0.15, lp = [3000, 3000], curve = 1.0},
		{s = "tri", f = [880, 880], len = 0.2, at = 0.09}, {s = "square", f = [880, 880], len = 0.2, at = 0.09, vol = 0.15, lp = [3000, 3000]}]},
	tag = {use = "fight", tier = "large", tells = "Tag: the go has passed to another cat, and its next hit counts more.", amt = "note", amt_db = 0.7, jit = 0.1, rnd = [0.1, 0.5], parts = [
		{s = "sine", f = [440, 440], len = 0.09, curve = 1.0}, {s = "sine", f = [587, 587], len = 0.22, at = 0.08},
		{s = "tri", f = [1174, 1174], len = 0.12, at = 0.08, vol = 0.25}, {s = "noise", len = 0.12, bp = [800, 3000, 1.0], a = 0.05, vol = 0.25}]},
	pile_on = {use = "fight", tier = "large", tells = "The pile-on: every cat hits every dog that is down, and the cats' side ends.", parts = [
		{s = "saw", f = [480, 760, 520], len = 0.34, bp = [1100, 2300, 2.0], a = 0.02, curve = 0.7, vol = 0.5},
		{s = "saw", f = [610, 900, 640], len = 0.3, at = 0.04, bp = [1300, 2600, 2.0], a = 0.02, curve = 0.7, vol = 0.5},
		{s = "saw", f = [300, 430, 330], len = 0.36, at = 0.02, bp = [800, 1500, 2.0], a = 0.02, curve = 0.7, vol = 0.5},
		{s = "saw", f = [820, 1200, 900], len = 0.26, at = 0.09, bp = [1800, 3200, 2.0], a = 0.02, curve = 0.7, vol = 0.4},
		{s = "sine", f = [170, 40], len = 0.34, at = 0.42, vol = 1.6}, {s = "noise", len = 0.1, at = 0.42, lp = [2500, 300], vol = 0.9}]},
	bite = {use = "fight", tier = "large", tells = "A dog bit a cat: one heart is gone.", parts = [
		{s = "noise", len = 0.025, hp = 2500, a = 0.001}, {s = "square", f = [1300, 700], len = 0.02, vol = 0.4},
		{s = "sine", f = [150, 70], len = 0.24, at = 0.03, a = 0.012, vol = 0.9}]},
	dog_notices = {tier = "small", tells = "A dog has noticed you: get out of its sight or above its reach.", parts = [
		{s = "saw", f = [75, 125], len = 0.32, lp = [500, 1100], am = [38, 0.7], a = 0.03, curve = 0.6}]},
	dog_gives_up = {tier = "small", tells = "The dog has given up on you.", parts = [
		{s = "noise", len = 0.32, bp = [1000, 300, 1.0], a = 0.04, curve = 1.2}]},

	# The day
	light_spent = {tier = "large", tells = "A step of light is spent: the day is shorter.", jit = 0.1, rnd = [0.1, 1.0], parts = bell(146.83, 2.2)},
	find_taken = {tier = "large", tells = "The find is yours, and every dog near has heard it.", jit = 0.1, rnd = [0.1, 1.0],
		parts = bell(880.0, 0.8) + bell(1174.66, 0.9, 0.07)},
	tap = {tier = "small", tells = "The tap was taken: the thing will show what it is.", parts = [
		{s = "sine", f = [520, 380], len = 0.03}, {s = "noise", len = 0.01, lp = [3000, 1500], vol = 0.4},
		{s = "sine", f = [560, 400], len = 0.03, at = 0.11}, {s = "noise", len = 0.01, at = 0.11, lp = [3000, 1500], vol = 0.4}]},
	purr = {use = "cutscene", tier = "", loop = true, tells = "A cat is at ease beside you.", parts = purring(25, 0.5, 300, 0.5)},
	grey_bell = {tier = "", peak = 0.4, tells = "The grey cat is near: the louder her bell, the closer she is.", amt_db = -3.0, jit = 0.1, rnd = [0.1, 1.5], parts = bell(1760.0, 0.6)},
	receipt = {use = "interface", tier = "small", tells = "A receipt is written: this death bought something new.", parts = [
		{s = "noise", len = 0.3, bp = [3200, 2600, 2.5], am = [26, 0.85], a = 0.01, curve = 0.5}]},

	# The interface
	ui_move = {use = "interface", tier = "small", bus = "Interface", tells = "The choice moved.", parts = [{s = "sine", f = [1800, 1500], len = 0.02}]},
	ui_press = {use = "interface", tier = "small", bus = "Interface", tells = "The press was taken.", parts = [
		{s = "sine", f = [600, 380], len = 0.045}, {s = "noise", len = 0.012, lp = [3500, 1500], vol = 0.5}]},
	ui_cannot = {use = "interface", tier = "small", bus = "Interface", tells = "That cannot be done now.", parts = [{s = "tri", f = [230, 180], len = 0.06, lp = [900, 500]}]},

	# Not in the sound note's list of events: rule 9 names the hiss, and the dusk frame names the dogs and the sea.
	hiss = {tier = "small", tells = "A cat is warning something off.", parts = [
		{s = "noise", len = 0.5, bp = [4000, 5500, 2.0], a = 0.03, curve = 1.0}]},
	dogs_far = {use = "cutscene", tier = "", peak = 0.12, tells = "Dusk: the dogs hunt far below, out of reach.", rnd = [1.0, 2.0], parts = [
		{s = "saw", f = [420, 520, 260], len = 0.09, lp = [900, 600], a = 0.008}, {s = "saw", f = [400, 500, 250], len = 0.09, at = 0.24, lp = [900, 600], a = 0.008},
		{s = "saw", f = [440, 540, 270], len = 0.1, at = 0.95, lp = [800, 500], a = 0.008, vol = 0.7}]},
	sea = {use = "cutscene", tier = "", loop = true, peak = 0.15, tells = "Dusk: the day is over.", parts = [
		{s = "noise", len = 6.0, lp = [700, 700], am = [1.0 / 6.0, 0.7]}, {s = "noise", len = 6.0, bp = [2500, 2500, 0.7], am = [1.0 / 6.0, 0.9], vol = 0.25}]},

	# Other animals in the street: one step each, like Tux's steps
	dog_claw = {tier = "small", tells = "A dog is walking near: its claws click on the stone.", vars = 4, parts = [
		{s = "noise", len = 0.012, hp = 2500, a = 0.001}, {s = "sine", f = [3200, 2600], len = 0.015, vol = 0.5}]},
	step_kitten = {tier = "small", tells = "The kitten is on your heels.", vars = 4, parts = [
		{s = "noise", len = 0.025, lp = [3500, 1200], a = 0.001, vol = 0.8}, {s = "sine", f = [420, 300], len = 0.02, vol = 0.5}]},
	step_heavy = {tier = "small", tells = "The big tomcat is walking: slow, and not to be hurried.", vars = 4, parts = [
		{s = "sine", f = [120, 60], len = 0.07}, {s = "noise", len = 0.05, lp = [900, 300], vol = 0.6}]},

	# The sounds the cut-scene scripts name. One name is one whole sound, because a beat gives one cue.
	purr_kitten = {use = "cutscene", tier = "", loop = true, peak = 0.22, tells = "The kitten is at ease against you.", parts = purring(31, 0.6, 450, 0.4)},
	purr_tomcat = {use = "cutscene", tier = "", loop = true, peak = 0.36, tells = "The big tomcat is at ease beside you.", parts = purring(20, 0.4, 240, 0.6)},
	purr_old = {use = "cutscene", tier = "", loop = true, tells = "The old cat is at ease beside you.", parts = purring(22, 0.7, 260, 0.7)},
	purr_grey = {use = "cutscene", tier = "", loop = true, peak = 0.25, tells = "The grey cat is at ease beside you.", parts = purring(27, 0.5, 340, 0.35)},
	kitten_meow = {use = "cutscene", tier = "medium", tells = "The kitten is calling for you, and nothing answers.", vars = 5, jit = 1.5, rnd = [1.0, 1.5], parts = [
		{s = "saw", f = [900, 1300, 800], len = 0.35, bp = [1800, 3200, 2.0], vib = [7, 0.3], a = 0.03, curve = 0.8},
		{s = "sine", f = [900, 1300, 800], len = 0.35, vol = 0.5, vib = [7, 0.3], a = 0.03, curve = 0.8}]},
	sniff = {use = "cutscene", tier = "small", tells = "The kitten is sniffing at something it does not know yet.", parts = [
		{s = "noise", len = 0.11, bp = [1500, 3500, 1.5], a = 0.03, curve = 1.0}, {s = "noise", len = 0.11, at = 0.42, bp = [1500, 3500, 1.5], a = 0.03, curve = 1.0}]},
	sniff_in_tin = {use = "cutscene", tier = "small", peak = 0.4, tells = "The kitten sniffs inside the tin: it is empty.", parts = [
		{s = "noise", len = 0.25, bp = [1500, 3200, 1.5], a = 0.05, curve = 1.0}, {s = "noise", len = 0.3, bp = [1100, 1100, 10.0], a = 0.05, vol = 0.5},
		{s = "noise", len = 0.3, bp = [2400, 2400, 10.0], a = 0.05, vol = 0.35}]},
	tongue_on_tin = {use = "cutscene", tier = "small", tells = "The kitten is licking the tin: almost nothing is left in it.", parts = [
		{s = "noise", len = 0.1, bp = [1800, 2600, 3.0], a = 0.02, curve = 1.0}, {s = "noise", len = 0.12, bp = [1100, 1100, 10.0], a = 0.02, vol = 0.3},
		{s = "noise", len = 0.1, at = 0.24, bp = [1800, 2600, 3.0], a = 0.02, curve = 1.0}, {s = "noise", len = 0.12, at = 0.24, bp = [1100, 1100, 10.0], a = 0.02, vol = 0.3},
		{s = "noise", len = 0.1, at = 0.48, bp = [1800, 2600, 3.0], a = 0.02, curve = 1.0}, {s = "noise", len = 0.12, at = 0.48, bp = [1100, 1100, 10.0], a = 0.02, vol = 0.3}]},
	tin_click = {use = "cutscene", tier = "small", tells = "A bottle cap goes into the kitten's row: one more day is counted.", parts = [
		{s = "sine", f = [2900, 2800], len = 0.05, curve = 3.0}, {s = "sine", f = [4700, 4600], len = 0.03, vol = 0.5}, {s = "noise", len = 0.008, hp = 3000, a = 0.001, vol = 0.6}]},
	cap_on_stone = {use = "cutscene", tier = "small", tells = "The kitten has put a bottle cap down in front of you.", of = "tin_click", times = [0.0, 0.13, 0.22, 0.28, 0.32], levels = [1.0, 0.6, 0.4, 0.25, 0.15]},
	fish_on_stone = {use = "cutscene", tier = "small", tells = "The fish is put down: it is shared.", parts = [
		{s = "noise", len = 0.06, lp = [1800, 400], a = 0.002}, {s = "sine", f = [160, 90], len = 0.07, vol = 0.7}, {s = "noise", len = 0.09, at = 0.02, bp = [900, 500, 1.5], vol = 0.4}]},
	tick = {use = "cutscene", tier = "small", peak = 0.35, tells = "A number has come up: read it.", parts = [{s = "sine", f = [1500, 1200], len = 0.02}]},
	growl = {use = "cutscene", tier = "medium", tells = "This is the leader that stands between you and the fish.", parts = [
		{s = "saw", f = [60, 75, 55], len = 0.9, lp = [400, 700], am = [32, 0.75], a = 0.08, curve = 0.7},
		{s = "noise", len = 0.9, lp = [300, 300], am = [32, 0.75], a = 0.08, curve = 0.7, vol = 0.2}]},
	growl_pack = {use = "cutscene", tier = "medium", tells = "The whole pack is on the road out.", parts = [
		{s = "saw", f = [55, 70, 50], len = 1.2, lp = [400, 700], am = [27, 0.75], a = 0.1, curve = 0.6},
		{s = "saw", f = [80, 95, 70], len = 1.1, at = 0.12, lp = [500, 800], am = [34, 0.75], a = 0.1, curve = 0.6, vol = 0.8},
		{s = "saw", f = [48, 60, 45], len = 1.1, at = 0.25, lp = [350, 600], am = [30, 0.75], a = 0.1, curve = 0.6},
		{s = "saw", f = [95, 110, 85], len = 1.0, at = 0.05, lp = [600, 900], am = [40, 0.75], a = 0.1, curve = 0.6, vol = 0.6}]},
	yelps_far = {use = "cutscene", tier = "", peak = 0.2, tells = "The dogs are running off, further and further.", of = "dog_on_back", times = [0.0, 0.35, 0.8, 1.3, 1.9], levels = [1.0, 0.7, 0.45, 0.28, 0.15]},
	dog_claws = {use = "cutscene", tier = "small", tells = "A dog is passing below.", of = "dog_claw", times = [0.0, 0.09, 0.22, 0.31, 0.44, 0.53, 0.66, 0.75]},
	dog_claws_away = {use = "cutscene", tier = "small", tells = "The dog is going away: it has given up, or been drawn off.", of = "dog_claw",
		times = [0.0, 0.09, 0.22, 0.31, 0.44, 0.53, 0.66, 0.75, 0.88, 0.97], levels = [1.0, 0.9, 0.78, 0.66, 0.54, 0.43, 0.33, 0.24, 0.16, 0.1]},
	claws_backwards = {use = "cutscene", tier = "small", tells = "The pack is running backwards: the month is being undone.", of = "dog_claw", rev = true,
		times = [0.0, 0.07, 0.15, 0.24, 0.3, 0.38, 0.47, 0.55, 0.61, 0.7, 0.78, 0.85]},
	claws_on_roof = {use = "cutscene", tier = "small", tells = "Tux is back on the roof where the month starts.", of = "ledge_catch", times = [0.0, 0.2, 0.42]},
	small_paws = {use = "cutscene", tier = "small", tells = "The kitten is walking.", of = "step_kitten", times = [0.0, 0.16, 0.32, 0.48, 0.64, 0.8]},
	paws_backwards = {use = "cutscene", tier = "small", tells = "The kitten is walking backwards: the month is being undone.", of = "step_kitten", rev = true, times = [0.0, 0.16, 0.32, 0.48, 0.64, 0.8]},
	paws_on_tile = {use = "cutscene", tier = "small", tells = "Tux is walking on the roof.", of = "step_tile", times = [0.0, 0.24, 0.48, 0.72]},
	paws_on_stone = {use = "cutscene", tier = "small", tells = "Tux is walking on the street.", of = "step_stone", times = [0.0, 0.24, 0.48, 0.72]},
	old_paws = {use = "cutscene", tier = "small", peak = 0.45, tells = "The old cat is walking his round, slow and even.", of = "step_stone", times = [0.0, 0.55, 1.1, 1.65], levels = [0.8, 0.8, 0.8, 0.8]},
	heavy_paws = {use = "cutscene", tier = "small", tells = "The big tomcat is coming, slow and heavy.", of = "step_heavy", times = [0.0, 0.6, 1.2, 1.8]},
	gate_hinges = {use = "cutscene", tier = "medium", tells = "A gate is open: that way through is yours now.", parts = [
		{s = "saw", f = [38, 70, 45], len = 1.1, bp = [1100, 1500, 8.0], a = 0.05, curve = 0.6}, {s = "saw", f = [38, 70, 45], len = 1.1, bp = [2300, 2900, 8.0], a = 0.05, curve = 0.6, vol = 0.5}]},
	dull_knock = {use = "cutscene", tier = "small", tells = "The gate did not move: it is too heavy for this cat.", parts = [
		{s = "sine", f = [170, 110], len = 0.09}, {s = "noise", len = 0.03, lp = [800, 300], vol = 0.5}]},
	shutter_creak = {use = "cutscene", tier = "small", tells = "The shutter hangs loose: it can be lifted.", parts = [
		{s = "saw", f = [50, 62, 48], len = 0.7, bp = [1800, 2100, 9.0], a = 0.05, curve = 0.6}, {s = "saw", f = [50, 62, 48], len = 0.7, bp = [3100, 3400, 9.0], a = 0.05, curve = 0.6, vol = 0.4}]},
	shutter_down = {use = "cutscene", tier = "medium", tells = "The shutter is down: nobody else gets out that way.", parts = [
		{s = "noise", len = 1.1, bp = [1600, 900, 2.0], am = [26, 0.9], a = 0.03, curve = 0.3},
		{s = "square", f = [230, 150], len = 1.1, lp = [2500, 900], am = [26, 0.9], a = 0.03, curve = 0.3, vol = 0.3},
		{s = "sine", f = [120, 45], len = 0.25, at = 1.1, vol = 1.4}, {s = "noise", len = 0.12, at = 1.1, lp = [2000, 300], vol = 0.9}]},
	bell_twice = {use = "cutscene", tier = "", peak = 0.4, tells = "The grey cat rings her bell twice, and a dog goes after it.", of = "grey_bell", times = [0.0, 0.28]},
	bell_steps = {use = "cutscene", tier = "", peak = 0.4, tells = "The grey cat is walking with you.", of = "grey_bell", times = [0.0, 0.5, 1.0, 1.5], levels = [1.0, 0.85, 1.0, 0.85]},
	bell_coming = {use = "cutscene", tier = "", peak = 0.4, tells = "The grey cat is coming back along the road.", of = "grey_bell",
		times = [0.0, 0.5, 1.0, 1.5, 2.0, 2.5], levels = [0.1, 0.18, 0.3, 0.5, 0.75, 1.0]},
	bell_going = {use = "cutscene", tier = "", peak = 0.4, tells = "The grey cat is leaving along the road, and her bell fades.", of = "grey_bell",
		times = [0.0, 0.5, 1.0, 1.5, 2.0, 2.5], levels = [1.0, 0.75, 0.5, 0.3, 0.18, 0.1]},

	# Code-made parts of the tune (bars 1 to 4 of its score), for what the eight files cannot do.
	string_phrase = {use = "cutscene", tier = "", loop = true, peak = 0.22, tells = "One instrument has joined the music box: tomorrow is coming.", parts = strings()},
	box_slow = {use = "cutscene", tier = "", loop = true, peak = 0.25, tells = "The music box is slowing down.", parts = slow_box()},
}

var _streams := {}          # event -> AudioStreamRandomizer, or AudioStreamWAV for a held sound
var _lock := Mutex.new()
var _warm := -1
var _names: Array = []
var _flat: Array[AudioStreamPlayer] = []
var _placed: Array[AudioStreamPlayer3D] = []
var _turn := [0, 0]
var _held := {}             # event -> its own player
var _last := {}             # event -> [frame, player], for two of one event in one frame
var _warned := {}
var _duck: AudioEffectAmplify
var _duck_from := -100000


## The parts of a bell at pitch f: the note, the hum under it, and three overtones that die sooner.
static func bell(f: float, length: float, at := 0.0) -> Array:
	return [
		{s = "sine", f = [f, f], len = length, at = at, curve = 3.0},
		{s = "sine", f = [f * 0.5, f * 0.5], len = length, at = at, vol = 0.3},
		{s = "sine", f = [f * 2.0, f * 2.0], len = length * 0.7, at = at, vol = 0.45, curve = 3.0},
		{s = "sine", f = [f * 2.76, f * 2.76], len = length * 0.45, at = at, vol = 0.3, curve = 3.0},
		{s = "sine", f = [f * 5.4, f * 5.4], len = length * 0.25, at = at, vol = 0.18, curve = 4.0},
	]


## One plucked string on the chords of the tune's four bars: Dm Gm, C F, Bb Gm, A, at 100 beats a minute.
static func strings() -> Array:
	var out := []
	var roots := [50, 55, 48, 53, 46, 55, 45]
	for i in roots.size():
		var f := 440.0 * pow(2.0, (roots[i] - 69) / 12.0)
		var length := 2.4 if i == 6 else 1.2
		out.append({s = "saw", f = [f, f], len = length, at = i * 1.2, lp = [1800, 350], curve = 2.5})
		out.append({s = "tri", f = [f * 1.498, f * 1.498], len = length - 0.05, at = i * 1.2 + 0.03, vol = 0.3, curve = 3.0})
	return out


## The tune's first two bars on a music box a little out of tune, at 75 beats a minute. Each note is
## [beat, semitone as MIDI counts them, length in beats].
static func slow_box() -> Array:
	var out := []
	var beat := 60.0 / 75.0
	for n: Array in [[0, 74, 0.5], [0.5, 69, 0.5], [1, 69, 0.5], [1.5, 69, 0.5], [2, 70, 0.5], [2.5, 67, 1], [3.5, 65, 0.5],
			[4, 64, 0.75], [4.75, 65, 0.25], [5, 67, 0.5], [5.5, 64, 0.5], [6, 69, 1], [7, 65, 1]]:
		var f := 440.0 * pow(2.0, (n[1] + 12 - 69) / 12.0) * (1.006 if out.size() % 4 == 0 else 1.0)
		var at: float = n[0] * beat
		var length := minf(1.4, 8.0 * beat - at)
		out.append({s = "sine", f = [f, f], len = length, at = at, curve = 3.0})
		out.append({s = "sine", f = [f * 2.76, f * 2.76], len = length * 0.3, at = at, vol = 0.2, curve = 4.0})
	return out


## The parts of a purr: a buzz at `hz` that breathes in and out every two seconds, and its rattle.
static func purring(hz: float, breath: float, dark: float, rattle: float) -> Array:
	return [
		{s = "saw", f = [hz, hz], len = 2.0, lp = [dark, dark], am = [0.5, breath]},
		{s = "noise", len = 2.0, lp = [500, 500], am = [hz, 0.9], vol = rattle},
	]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # the duck and the interface sounds go on in a pause
	for b: String in BUSES:
		if AudioServer.get_bus_index(b) == -1:
			push_error("Sound: there is no audio bus named %s, so its sounds would play on Master" % b)
	var music := AudioServer.get_bus_index("Music")
	if music != -1:
		_duck = AudioEffectAmplify.new()   # its own effect, so the player's Music slider is left alone
		AudioServer.add_bus_effect(music, _duck)
	for i in VOICES:
		_flat.append(AudioStreamPlayer.new())
		_placed.append(AudioStreamPlayer3D.new())
		add_child(_flat[i])
		add_child(_placed[i])
	_names = RECIPES.keys()
	_warm = WorkerThreadPool.add_group_task(func(i: int) -> void: _stream(_names[i]), _names.size())


func _process(_delta: float) -> void:
	_duck_step(Time.get_ticks_msec())


## Plays one event. `where` is a Vector3 for a sound at a place, or null for one heard everywhere.
## `amount` is the hit's number for land_dog and the place in the chain (0, 1, 2...) for again and tag.
func play(event: String, where: Variant = null, amount: float = 0.0) -> void:
	if not RECIPES.has(event):
		if not _warned.has(event):
			_warned[event] = true
			push_warning("Sound: no recipe named %s" % event)
		return
	var r: Dictionary = RECIPES[event]
	var frame := Engine.get_process_frames()
	if _last.has(event) and _last[event][0] == frame:
		_last[event][1].volume_db += 2.0   # two of one event in a frame: one, a little louder
		return
	var p: Node = _voice(where)
	var amt: Variant = r.get("amt", 0.0)
	var semis := float(MINOR[clampi(int(amount), 0, MINOR.size() - 1)]) if amt is String else clampf(float(amt) * amount, -12.0, 12.0)
	p.set("stream", _stream(event))
	p.set("bus", r.get("bus", "Effects"))
	p.set("pitch_scale", pow(2.0, semis / 12.0))
	p.set("volume_db", minf(float(r.get("amt_db", 0.0)) * amount, 3.0))
	if where is Vector3:
		p.set("global_position", where)
	p.call("play")
	_last[event] = [frame, p]
	if r["tier"] == "large":
		_duck_from = Time.get_ticks_msec()
		_duck_step(_duck_from)


## Turns a held sound (purr, sea) on or off, with a short fade.
func hold(event: String, on: bool, where: Variant = null, from := 0.0) -> void:
	var p: Node = _held.get(event)
	if on == (p != null) or not RECIPES.has(event):
		return
	if event.begins_with("purr") and DisplayServer.get_name() != "headless" and DisplayServer.window_is_focused():   # never from a test or a window in the background: those left a pad buzzing
		for pad in Input.get_connected_joypads():
			if on:
				Input.start_joy_vibration(pad, 0.15, 0.0, 0.4)   # one short, weak pulse as the purr starts: an endless one ran on for a whole session (owner's play)
			else:
				Input.stop_joy_vibration(pad)
	if on:
		p = AudioStreamPlayer3D.new() if where is Vector3 else AudioStreamPlayer.new()
		add_child(p)
		p.set("stream", _stream(event))
		p.set("bus", RECIPES[event].get("bus", "Effects"))
		p.set("volume_db", -30.0)
		if where is Vector3:
			p.set("global_position", where)
		p.call("play", from)
		_held[event] = p
		create_tween().tween_property(p, "volume_db", 0.0, 0.3)
	else:
		_held.erase(event)
		var t := create_tween()
		t.tween_property(p, "volume_db", -40.0, 0.3)
		t.tween_callback(p.queue_free)


## Waits until every recipe is built. The game does not need it; a test does.
func wait_built() -> void:
	if _warm != -1:
		WorkerThreadPool.wait_for_group_task_completion(_warm)
		_warm = -1


func _exit_tree() -> void:
	wait_built()   # the thread pool wants every task waited for before the game closes


## The streams made for an event, one for each variation.
func variations(event: String) -> Array:
	var s := _stream(event)
	var out: Array = []
	if s is AudioStreamRandomizer:
		for i in s.streams_count:
			out.append(s.get_stream(i))
	else:
		out.append(s)
	return out


func _voice(where: Variant) -> Node:
	var kind := int(where is Vector3)
	var pool: Array = _placed if kind == 1 else _flat
	for i in VOICES:   # a free voice first; when all are busy, the oldest is taken
		_turn[kind] = (_turn[kind] + 1) % VOICES
		if not pool[_turn[kind]].playing:
			break
	return pool[_turn[kind]]


func _stream(event: String) -> AudioStream:
	_lock.lock()
	var s: AudioStream = _streams.get(event)
	_lock.unlock()
	if s == null:   # built at start on other threads; this is the path for a sound asked for sooner
		s = build(event)
		_lock.lock()
		_streams[event] = s
		_lock.unlock()
	return s


# Real time, so that hit-stop (which slows the game's clock) does not stretch the duck.
func _duck_step(now_ms: int) -> void:
	if _duck != null:
		var t := (now_ms - _duck_from) / 1000.0
		_duck.volume_db = DUCK_DB * clampf(1.0 - (t - DUCK_HOLD) / (DUCK_BACK - DUCK_HOLD), 0.0, 1.0)


## Makes the stream of one event from its recipe.
static func build(event: String) -> AudioStream:
	var r: Dictionary = RECIPES[event]
	var peak := float(r.get("peak", PEAK[r["tier"]]))
	if r.get("loop", false):
		return to_wav(render(event, 0), peak, true)
	var rnd := AudioStreamRandomizer.new()
	var change: Array = r.get("rnd", [0.6, 1.5])
	rnd.random_pitch_semitones = change[0]
	rnd.random_volume_offset_db = change[1]
	var base: Array = []   # for a recipe made `of` another: that one's variations, made once
	if r.has("of"):
		for i in int(RECIPES[r["of"]].get("vars", 3)):
			base.append(render(r["of"], i))
	for i in int(r.get("vars", 3)):
		var samples := repeated(base, r, i) if r.has("of") else render(event, i)
		if r.get("rev", false):
			samples.reverse()
		rnd.add_stream(-1, to_wav(samples, peak, false))
	return rnd


## Another recipe's sound, laid down at each of the recipe's times and levels. Each repeat takes the
## next variation, so no two steps in a row are the same.
static func repeated(base: Array, r: Dictionary, vary: int) -> PackedFloat32Array:
	var times: Array = r["times"]
	var levels: Array = r.get("levels", [])
	var out := PackedFloat32Array()
	for k in times.size():
		var one: PackedFloat32Array = base[(k + vary) % base.size()]
		var start := int(float(times[k]) * RATE)
		var level := float(levels[k]) if k < levels.size() else 1.0
		if out.size() < start + one.size():
			out.resize(start + one.size())
		for i in one.size():
			out[start + i] += one[i] * level
	return out


## The samples of one variation of a recipe, before levelling. Variation 0 is the recipe as written.
static func render(event: String, vary: int) -> PackedFloat32Array:
	var r: Dictionary = RECIPES[event]
	var loop: bool = r.get("loop", false)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(event) + vary * 7919
	var jit := 0.0 if vary == 0 else float(r.get("jit", 0.8))
	var wander := 0.0 if vary == 0 else 0.1
	var tune := pow(2.0, rng.randf_range(-jit, jit) / 12.0)
	var stretch := 1.0 + rng.randf_range(-wander, wander)
	var seam := int(0.05 * RATE) if loop else 0   # a held sound is made a little long and folded back
	var total := 0.0
	for p: Dictionary in r["parts"]:
		total = maxf(total, (float(p.get("at", 0.0)) + float(p["len"])) * stretch)
	var out := PackedFloat32Array()
	out.resize(int(total * RATE) + seam + 1)
	for p: Dictionary in r["parts"]:
		var n := int(float(p["len"]) * stretch * RATE) + seam
		var start := int(float(p.get("at", 0.0)) * stretch * RATE)
		var vol := float(p.get("vol", 1.0)) * (1.0 + rng.randf_range(-wander, wander))
		var src := SOURCES.find(p["s"])
		var f: Array = p.get("f", [440.0, 440.0])
		var f0 := float(f[0]) * tune
		var f1 := float(f[f.size() - 1]) * tune
		var fm := float(f[1]) * tune if f.size() == 3 else f0 * pow(f1 / f0, MID)
		var mid_i := int(n * MID)
		var k1 := pow(fm / f0, 1.0 / maxf(mid_i, 1.0))
		var k2 := pow(f1 / fm, 1.0 / maxf(n - mid_i, 1.0))
		var attack := maxf(float(p.get("a", 0.003)), 1.0 / RATE)
		var curve := float(p.get("curve", 2.0))
		var vib: Array = p.get("vib", [0.0, 0.0])
		var vib_r := float(vib[0])
		var vib_d := float(vib[1])
		var am: Array = p.get("am", [0.0, 0.0])
		var am_r := float(am[0])
		var am_d := float(am[1])
		var lp: Array = p.get("lp", [])
		var bp: Array = p.get("bp", [])
		var has_lp := lp.size() == 2
		var has_bp := bp.size() == 3
		var hp := float(p.get("hp", 0.0))
		var hp_a := 1.0 - exp(-TAU * hp / RATE)
		var freq := f0
		var phase := 0.0
		var lp_a := 1.0
		var lp_s := 0.0
		var lp_s2 := 0.0
		var bp_low2 := 0.0
		var bp_band2 := 0.0
		var hp_s := 0.0
		var bp_f := 0.0
		var bp_low := 0.0
		var bp_band := 0.0
		var bp_damp := 1.0 / float(bp[2]) if has_bp else 1.0
		for i in n:
			var t := float(i) / n
			var sec := float(i) / RATE
			var fr := freq
			if vib_d > 0.0:
				fr *= pow(2.0, sin(TAU * vib_r * sec) * vib_d / 12.0)
			phase += fr / RATE
			phase -= floorf(phase)
			var x: float
			if src == 0:
				x = sin(TAU * phase)
			elif src == 1:
				x = 4.0 * absf(phase - 0.5) - 1.0
			elif src == 2:
				x = 2.0 * phase - 1.0
			elif src == 3:
				x = 1.0 if phase < 0.5 else -1.0
			else:
				x = rng.randf() * 2.0 - 1.0
			freq *= k1 if i < mid_i else k2
			if i & 15 == 0:   # the filters' slides are set every 16 samples
				if has_lp:
					lp_a = 1.0 - exp(-TAU * float(lp[0]) * pow(float(lp[1]) / float(lp[0]), t) / RATE)
				if has_bp:
					bp_f = 2.0 * sin(PI * minf(float(bp[0]) * pow(float(bp[1]) / float(bp[0]), t), 7000.0) / RATE)
			if has_bp:   # twice over, for steeper sides: noise must sit in its band and not hiss above it
				bp_low += bp_f * bp_band
				bp_band += bp_f * (x - bp_low - bp_band * bp_damp)
				bp_low2 += bp_f * bp_band2
				bp_band2 += bp_f * (bp_band - bp_low2 - bp_band2 * bp_damp)
				x = bp_band2 * bp_damp
			if has_lp:   # twice over, for the same reason
				lp_s += (x - lp_s) * lp_a
				lp_s2 += (lp_s - lp_s2) * lp_a
				x = lp_s2
			if hp > 0.0:
				hp_s += (x - hp_s) * hp_a
				x -= hp_s
			if am_d > 0.0:
				x *= 1.0 - am_d * (0.5 - 0.5 * cos(TAU * am_r * sec))
			var env := 1.0
			if not loop or p.has("curve"):   # a held sound made of notes fades each note
				env = minf(sec / attack, 1.0) * (pow(1.0 - t, curve) if curve > 0.0 else minf((n - i) / (0.01 * RATE), 1.0))
			out[start + i] += x * env * vol
	if loop:
		var body := out.size() - seam - 1
		for i in seam:   # the extra tail is faded over the head, so the end meets the start
			var w := float(i) / seam
			out[i] = out[i] * w + out[body + i] * (1.0 - w)
		out.resize(body)
	return out


## 16-bit mono at RATE, levelled so that its highest sample is `peak` of full scale.
static func to_wav(samples: PackedFloat32Array, peak: float, loop: bool) -> AudioStreamWAV:
	var top := 0.000001
	for v in samples:
		top = maxf(top, absf(v))
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(samples[i] / top * peak * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = samples.size()
	return wav
