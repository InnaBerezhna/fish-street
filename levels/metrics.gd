extends RefCounted
## The metric sheet. Every map is built from these numbers and from nothing else.
## The movement numbers are copied from the movement note. The jump tables are measured by
## stepping the controller's own arithmetic (see sim_jump), never from a formula alone.

# --- the controller, from the movement note ---
const RUN := 7.5            # tiles a second
const ACCEL := 60.0
const AIR := 40.0
const G := 32.0             # gravity while rising
const FALL := 1.5           # falling is this much heavier
const JUMP_H := 3.0         # a full jump
const CUT := 0.45           # a tap keeps this much of the rise
const COYOTE := 0.1
const BUFFER := 0.12
const R := 0.28             # the cat's half width
const STEP := 0.35          # walks up this without a jump
const CLAW := 0.45          # catches a ledge when this far short
const CLAW_IN := 0.35
const CLAW_T := 0.18
const SNEAK := 0.45         # of a run
const BOUNCE := 4.5         # a jump timed on cloth
const CARRY_RUN := 0.85     # with the big fish
const JUMP_CARRY := 2.3
const THROWN := 6.0         # by a dog that is flattened
const THROWN_TIMED := 8.0
const STOMP_MIN := 0.9      # a fall counts as a hit from this height
const PULL_R := 1.8         # the pull toward a dog
const PULL_V := 6.0
const DT := 1.0 / 120.0     # the controller's step

# --- the grid ---
const HEIGHTS := [2, 4, 6, 8]   # one jump from the ground, one jump from a 2, the roofs, the lookouts
const TERRACE := 6              # one terrace of the hill is one roof high
const STAIR_RISE := 1           # stairs climb one tile for each tile, in three steps of a third
const LANE_MIN := 3
const LANE_MAX := 4
const WAY_UP_EVERY := 8
const NOTHING_TO_DO_MAX := 12
const STRAIGHT_MAX := 15
const TRIP_MIN_S := 40.0
const SMALLEST_TOP := 1         # a top is at least one whole tile each way (wires and rails are narrow and walked)

# --- the three sizes of jump, as a share of the longest gap the controller can cross ---
const EASY := 0.55
const NORMAL := 0.70
const HARD := 0.85          # the envelope of the movement note: 5 on the flat, 6 down a step

# --- the camera, from the camera note ---
const CAM_UP := 11.24       # above a point 1.5 over the cat
const CAM_BACK := 21.54     # toward the sea
const CAM_AIM := 1.5
const CAM_FOV := 40.0
const SCREEN_W := 31.0

# --- dogs in the street, from the dogs note; sight length and speed from the grey-box street ---
## [ASSUMPTION] What the walls' gates wear, by the number their place file gives them. The owner: "the gates are 3 and 4 and they hold nothing behind
## them - it is better to have them raised higher and open on next days as a progression". No find of the day before reaches the next one: 2 and the
## best three finds and a scar are 10. shortcut: raised here because the place files are machine B's, write 12 and 22 there and this goes.
const GATE := {3: 12, 4: 22}

const DOG := {
	"terrier": {"n": 4, "see": 5.0, "fov": 1.1, "speed": 6.8, "bite_up": 1.3, "weak": "yowl", "shrug": "", "bite": 1.0, "move": 4.0},
	"hound": {"n": 8, "see": 6.0, "fov": 1.0, "speed": 8.2, "bite_up": 2.5, "weak": "bat", "shrug": "", "bite": 1.2, "move": 7.0},
	"whippet": {"n": 6, "see": 7.0, "fov": 0.8, "speed": 8.2, "bite_up": 1.3, "weak": "pounce", "shrug": "claw", "bite": 1.0, "move": 5.0},
	"bulldog": {"n": 10, "see": 4.0, "fov": 1.3, "speed": 3.6, "bite_up": 1.3, "weak": "claw", "shrug": "yowl", "bite": 1.2, "move": 3.0},
	"leader": {"n": 12, "see": 6.0, "fov": 1.2, "speed": 6.0, "bite_up": 2.5, "weak": "", "shrug": "", "bite": 1.2, "move": 4.0},
}
# [ASSUMPTION] speed: the terrier, the hound and the leader run faster since the second playtest ("the dogs are too slow"): they were 5.6, 7.4 and 4.4, and Tux runs 7.5.
# see: how far it sees, in tiles. fov: half of its cone of sight, in radians. speed: its run, in tiles a second.
# bite_up: the highest cat it can bite. bite: how near it must be to bite. move: how far it goes on its side of a fight.

# --- the month, from the build note and the dogs note ---
const LEADERS := [12, 15, 18]            # the leaders of the three played days
const LAST_LEADER := 20                  # 24 in a month marked for the road
const LEADER_POSTS := ["quay", "arcade", "slip"]   # where each day's leader stands (the tag of its "leader" row)
const PERCH_CAP := [2, 4, 5]             # the highest top allowed within one jump of each day's leader; nothing over the last one
const JUMP_NUMBER := 3                   # a full jump from the ground: the fall from its top, 2.94, to the nearest whole tile
const SIGHT_UP := 1.3       # a cat this high is not seen
const SMELL := 1.6
const SMELL_QUIET := 0.8
const ALERT_T := 0.45
const CROUCH_T := 0.35
const GIVE_UP_T := 7.0
const TROT := 0.55
const HEAR_CRASH := 8.0
const HEAR_YOWL := 9.0
const SMELL_FISH := 3.0
const EAT_T := 4.0
const LOOKOUT_R := 25.0

# --- the fight, from the fight note ---
const JOIN_R := 7.0
const TURN_RANGE := 6.0           # every dog's ring ("move") is smaller, so the turn always has a safe place to end in: the whippet's was 9 (the owner: "you thinking it is fair?")
const CLAW_REACH := 1.2
const YOWL_R := 4.0
const CHARGE_LEN := 7.0
const GUARD_R := 2.0
const DODGE := 3.0


## Steps one jump with the controller's arithmetic. The cat runs at `speed`, jumps `rise` high and
## lands on a top `dh` above (or below) where it left. Returns how far its middle travelled, how
## long it was in the air and how high it got. `claw` lets it catch the edge when a little short.
static func sim_jump(rise: float, speed: float, dh: float, claw := false) -> Dictionary:
	var vy := sqrt(2.0 * G * rise)
	var y := 0.0
	var x := 0.0
	var t := 0.0
	var apex := 0.0
	var need := dh - (CLAW if claw else 0.0)
	for i in 2400:
		vy -= G * (FALL if vy < 0.0 else 1.0) * DT
		y += vy * DT
		x += speed * DT
		t += DT
		apex = maxf(apex, y)
		if vy <= 0.0 and y <= need:
			break
	if apex < need:
		return {"ok": false, "travel": 0.0, "air": t, "apex": apex}
	return {"ok": true, "travel": x, "air": t + (CLAW_T if claw else 0.0), "apex": apex}


## The longest gap between two edges for a jump that ends `dh` higher. The cat may stand R past
## the edge it leaves and lands as soon as its middle is R short of the edge it reaches.
static func max_gap(rise: float, speed: float, dh: float, claw := false) -> float:
	var s := sim_jump(rise, speed, dh, claw)
	if not s.ok:
		return -1.0
	return float(s.travel) + 2.0 * R + (CLAW_IN - 0.06 if claw else 0.0)   # a catch reaches CLAW_IN further


## The table the maps use. For each rise from +3 (claw only) down to -40, whole tiles:
## [easy, normal, hard, claw, air seconds]. -1 means it cannot be done.
static func table(fish := false) -> Dictionary:
	var rise := JUMP_CARRY if fish else JUMP_H
	var speed := RUN * (CARRY_RUN if fish else 1.0)
	var out := {}
	for dh in range(3, -41, -1):
		var m := max_gap(rise, speed, float(dh))
		var c := -1.0 if fish else max_gap(rise, speed, float(dh), true)
		var air := float(sim_jump(rise, speed, float(dh), m < 0.0 and not fish).air)
		out[dh] = [
			-1 if m < 0.0 else int(floor(m * EASY)),
			-1 if m < 0.0 else int(floor(m * NORMAL)),
			-1 if m < 0.0 else int(floor(m * HARD)),
			-1 if c < 0.0 else int(floor(c * HARD)),
			air,
		]
	return out


## A bounce off cloth: how far and how high.
static func bounce_table(leap := 0) -> Dictionary:      # a bounce off cloth rises 4.5 plus the cat's Leap
	var out := {}
	var rise := BOUNCE + leap
	for dh in range(int(floor(rise)), -1, -1):
		var m := max_gap(rise, RUN, float(dh))
		if m >= 0.0:
			out[dh] = [int(floor(m * NORMAL)), float(sim_jump(rise, RUN, float(dh)).air)]
	return out
