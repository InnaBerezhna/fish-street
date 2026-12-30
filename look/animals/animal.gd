extends Node3D
## One cat or dog of Fish Street, built in code as flat sticker art: flat colour, one thick ink line, painted patches.
##     const Animal := preload("res://look/animals/animal.gd")
##     var tux := Animal.make("tux")          # one of KINDS: five cats (the kitten in three sizes) and five dogs
##     body.add_child(tux)                    # it watches its parent, the body the game moves
##     tux.feel.ray = Probe.boxes(solids)     # optional: lets it see the ground and walls coming
##     tux.feel.state = "sneak"               # lasting states, see STATES
##     tux.feel.act("claw")                   # one-shot actions, see ACTIONS
## The animal only watches the body. It never moves it and has no collider. Its origin is at the feet.
## Two layers: `feel` (anim/feel.gd) turns the body's motion into numbers, and this script draws them.

const Look := preload("res://look/look.gd")
const Feel := preload("res://look/anim/feel.gd")
const SoftBody := preload("res://look/anim/soft_body.gd")

const CATS: Array[String] = ["tux", "kitten", "kitten_half", "kitten_grown", "old", "tom", "grey"]
const DOGS: Array[String] = ["terrier", "hound", "whippet", "bulldog", "leader"]
const KINDS: Array[String] = ["tux", "kitten", "kitten_half", "kitten_grown", "old", "tom", "grey", "terrier", "hound", "whippet", "bulldog", "leader"]
const STATES: Array[String] = ["", "sneak", "sit", "asleep", "alert", "catnip", "eat", "back", "flat", "giveup", "charge", "chase"]
const ACTIONS: Array[String] = ["pounce", "claw", "bat", "yowl", "bite", "ram", "hurt"]
const SCARS: Array[String] = ["", "ear", "limp", "claw"]      # what set_scar() takes: none, a torn ear, a limp, a split claw
const FACES: Array[String] = ["calm", "alert", "squint", "blink", "focus", "angry", "hiss", "hurt", "fright", "sleep", "catnip", "ko"]

# What every pose changes, away from standing. Lengths are in the animal's own units (before its scale).
const POSES := {
	"sit": {"sit": 1.0, "b_swing": 1.0, "b_bend": 0.16},
	"sneak": {"crouch": 0.5, "crawl": 1.0, "head_x": 0.05, "head_y": -0.05},
	"crouch": {"crouch": 0.6, "head_y": -0.04},
	"land": {"crouch": 0.45, "f_swing": 0.3, "b_swing": -0.3},
	"jump": {"f_swing": 1.0, "b_swing": -0.9},
	"fall": {"f_swing": 0.6, "b_swing": -0.7},
	"brace": {"f_swing": 0.3, "b_swing": -0.2},
	"pounce": {"f_swing": 1.3, "b_swing": -1.25, "jaw": 0.5, "head_pitch": 0.15},
	"claw": {"crouch": 0.15, "head_x": 0.03},
	"bat": {"crouch": 0.1},
	"yowl": {"head_pitch": 0.25, "head_x": 0.03, "f_swing": -0.18, "b_swing": 0.18, "jaw": 1.0},
	"bite": {"crouch": 0.2},
	"ram": {"head_down": 0.35, "crouch": 0.25, "head_pitch": -0.3},
	"hurt": {"head_pitch": 0.3, "f_swing": 0.45, "b_swing": -0.45, "crouch": 0.2},
	"asleep": {"lie": 1.0, "head_down": 0.85, "head_x": -0.06, "tail_yaw": 2.3, "tail_curl": 0.45, "tail_lift": -0.8},
	"eat": {"head_down": 1.0, "head_pitch": -0.55, "crouch": 0.12},
	"back": {"roll": 1.0, "f_swing": 0.5, "b_swing": -0.5, "jaw": 0.7, "head_pitch": 0.4},
	"flat": {"lie": 1.0, "splay": 1.0, "head_down": 0.95, "jaw": 0.5, "tail_lift": -0.9},
}
# What a lasting state adds on top of the pose.
const ADDS := {
	"alert": {"head_y": 0.04, "head_pitch": 0.14},
	"giveup": {"head_down": 0.35, "head_pitch": -0.3},
	"charge": {"head_down": 0.3, "head_pitch": -0.25, "head_x": 0.08},
	"chase": {"jaw": 0.45},
	"catnip": {"head_y": 0.02},
}
# For each face: how far the lids are shut, how the lids slant (plus is angry, minus is sad), how big the pupil is,
# how far the mouth is open, and the curve of the closed eye's line (minus is a cup, plus is an arch).
const FACE := {
	"calm": [0.0, 0.0, 1.0, 0.0, 0.0], "alert": [0.0, 0.0, 0.72, 0.0, 0.0], "squint": [0.82, 0.3, 1.0, 0.0, 0.0], "blink": [1.0, 0.0, 1.0, 0.0, 0.4],
	"focus": [0.42, 0.5, 0.85, 0.0, 0.0], "angry": [0.48, 0.8, 0.85, 0.0, 0.0], "hiss": [0.42, 0.7, 0.7, 1.0, 0.0], "hurt": [0.5, -0.55, 0.9, 0.0, 0.3],
	"fright": [0.0, 0.0, 0.45, 0.3, 0.0], "sleep": [1.0, 0.0, 1.0, 0.0, 0.4], "catnip": [1.0, 0.0, 1.0, 0.7, 0.55], "ko": [1.0, 0.0, 1.0, 0.5, -0.4],
}

var kind := "tux"
var feel: Feel
var soft := SoftBody.new()
var mouth: Node3D                 # hang a carried thing here; the big fish hangs here when feel.carry is true
var spec := {}
var size := 1.0                   # the animal's scale: 1 is Tux

var _p := {"sit": 0.0, "crouch": 0.0, "crawl": 0.0, "head_x": 0.0, "head_y": 0.0, "head_pitch": 0.0, "head_down": 0.0, "jaw": 0.0,
	"f_swing": 0.0, "f_bend": 0.0, "b_swing": 0.0, "b_bend": 0.0, "splay": 0.0, "lie": 0.0, "tail_lift": 0.0, "tail_yaw": 0.0, "tail_curl": 0.0, "roll": 0.0}
var _turn: Node3D
var _air: Node3D
var _rig: Node3D
var _head: Node3D
var _face: Node3D
var _neck: MeshInstance3D
var _torso: MeshInstance3D
var _jaw: Node3D
var _fish: Node3D
var _shadow: MeshInstance3D
var _legs: Array[Dictionary] = []
var _tail: Array[Node3D] = []
var _ears: Array[Node3D] = []
var _soft_mats: Array[ShaderMaterial] = []
var _air_blend := 0.0
var _lid := 0.0
var _slant := 0.0
var _pupil := 1.0
var _open := 0.0
var _curve := 0.0
var _shadow_amount := -1.0

## How strongly the round dotted shadow shows while the animal stands on the ground (0 to 1). In the air it
## always shows, straight below the animal, growing with the gap: that is how a landing is judged.
var shadow_on_ground := 0.0
var _flash_until := 0
var _base := {}                   # the options every piece of a flat character shares: {"flat": true, "tall": its height}
var _wide := 1.0
var _far_eye := 0.0
var _whiskers: Array[MeshInstance3D] = []
var _head_mat: ShaderMaterial     # the head of a flat character: its face is drawn by this material
var _kept := false
var scar := ""                    # "", "ear", "limp" or "claw": change it with set_scar()
var _scar_ear: Array = []         # the ear that can be torn: its two meshes, and the whole and the torn shape of each
var _claw: MeshInstance3D         # the split in the white paw's claw
var _jaw_rest := 0.0
var _top := {}                    # the options the head and all that sits on it share: they are outlined as one shape


## Builds an animal. `kind` is one of KINDS.
static func make(animal_kind: String) -> Node3D:
	var a: Node3D = new()
	a.kind = animal_kind
	a.name = animal_kind.capitalize()
	a._build()
	return a


## All the numbers of one kind of animal. Lengths are in the animal's own units; "long" is its real length in metres.
static func spec_of(k: String) -> Dictionary:
	var cat := {                # measured from the chosen sheet: the head is half the height and wider than the body, the legs are stubs
		"cat": true, "long": 0.9, "weight": 1.0, "hop": 3.3,
		"coat": Look.TUX, "belly": Look.PAPER, "muzzle": Look.PAPER, "socks": Look.PAPER, "paws": "one", "tip": Look.PAPER, "tip_from": 3, "mark": Look.TUX, "rim": 0.4,
		"eye": Look.MARIGOLD, "lash": Look.PAPER, "whisker": Look.INK, "eye_r": 0.098, "eye_at": Vector3(0.2, 0.01, 0.17), "ring": 0.022,
		"mid": Vector2(-0.13, 0.31), "body": Vector3(0.66, 0.36, 0.44),
		"hip_f": Vector2(0.07, 0.2), "hip_b": Vector2(-0.35, 0.2), "hip_z": 0.115, "leg_r": 0.066,
		"neck": Vector2(0.13, 0.565), "head": Vector3(0.64, 0.45, 0.62),
		"tail_at": Vector2(-0.42, 0.38), "tail_step": 0.08, "tail_r": 0.058, "tail_rest": [0.5, 0.4, 0.35, 0.3, 0.25],
		"blots": [[Vector3(0.215, 0.21, 0.0), Vector3(0.07, 0.2, 0.1)]],      # the bib stops short of the front legs, so no leg cuts it
		"head_blots": [[Vector3(0.34, -0.15, 0.0), Vector3(0.1, 0.125, 0.14)]],
	}
	var dog := {                # the terrier, as on the sheet: a big square head, a short deep body, short thick legs. A snout is: its length, how thin it is (0.45 a broad block, 0.8 a thin muzzle), how far it points down
		"cat": false, "long": 1.8, "weight": 2.0, "hop": 1.5,
		"coat": Look.TERRIER, "belly": Look.TERRIER_PALE, "muzzle": Look.TERRIER_PALE, "socks": Look.TERRIER_PALE, "paws": "all", "sock": 0.06, "tip": Look.TERRIER, "tip_from": 5, "mark": Color("d9a05a"), "rim": 0.0,
		"eye": Look.INK, "lash": Look.INK, "whisker": Look.INK, "eye_r": 0.022, "eye_at": Vector3(0.15, 0.05, 0.17), "ring": 0.011,
		"mid": Vector2(0.0, 0.4), "body": Vector3(0.8, 0.4, 0.46),
		"hip_f": Vector2(0.2, 0.27), "hip_b": Vector2(-0.26, 0.27), "hip_z": 0.13, "leg_r": 0.085,
		"neck": Vector2(0.3, 0.66), "head": Vector3(0.44, 0.46, 0.52), "snout": Vector3(0.22, 0.6, -0.3),
		"tail_at": Vector2(-0.36, 0.52), "tail_step": 0.055, "tail_r": 0.062, "tail_rest": [1.2, 0.25, 0.3, 0.3, 0.2],
		"ears": "fold", "ear_colour": Color("d9a05a"), "beard": true,
		"blots": [[Vector3(0.3, 0.3, 0.0), Vector3(0.1, 0.13, 0.15)]], "head_blots": [],
	}
	match k:
		"tux":
			cat.merge({"torn": true}, true)
		"kitten", "kitten_half", "kitten_grown":       # Tux's colours and his white paw; a bigger head on a shorter body
			var age: int = ["kitten", "kitten_half", "kitten_grown"].find(k)
			cat.merge({"long": [0.5, 0.62, 0.74][age], "weight": [0.5, 0.65, 0.8][age], "hop": 2.2 + 0.5 * age,
				"mid": Vector2(-0.07, 0.29), "body": Vector3(0.5, 0.32, 0.4), "hip_f": Vector2(0.07, 0.17), "hip_b": Vector2(-0.22, 0.17), "hip_z": 0.105, "leg_r": 0.062,
				"neck": Vector2(0.12, 0.54), "head": Vector3(0.64, 0.47, 0.64), "eye_r": 0.105, "ear": 1.08,
				"tail_at": Vector2(-0.29, 0.36), "tail_step": 0.06, "tail_r": 0.045,
				"blots": [[Vector3(0.2, 0.2, 0.0), Vector3(0.05, 0.17, 0.09)]]}, true)
		"old":                                           # Tux's build gone thin: the head carried low, the lids half down, the muzzle grey
			cat.merge({"weight": 1.1, "hop": 2.4, "coat": Color("42465a"), "belly": Color("cfccd6"), "muzzle": Color("cfccd6"), "tip": Color("cfccd6"), "rim": 0.3,
				"body": Vector3(0.66, 0.3, 0.36), "mid": Vector2(-0.13, 0.3), "leg_r": 0.056, "hip_z": 0.1, "arch": 0.05,
				"neck": Vector2(0.21, 0.49), "head": Vector3(0.6, 0.43, 0.6), "head_pitch": -0.12, "lid": 0.5, "eye_r": 0.09,
				"tail_rest": [-0.6, -0.1, 0.05, 0.15, 0.2],
				"head_blots": [[Vector3(0.32, -0.13, 0.0), Vector3(0.13, 0.14, 0.17)]]}, true)
		"tom":                                           # one and a half times Tux's width, heavy lids, small calm eyes
			cat.merge({"long": 1.12, "weight": 2.2, "hop": 2.2, "coat": Look.KITTEN, "mark": Look.CALICO_ORANGE, "paws": "all", "rim": 0.0, "lash": Look.INK,
				"body": Vector3(0.74, 0.44, 0.66), "mid": Vector2(-0.15, 0.34), "hip_f": Vector2(0.07, 0.2), "hip_b": Vector2(-0.4, 0.2), "hip_z": 0.18, "leg_r": 0.085,
				"neck": Vector2(0.14, 0.6), "head": Vector3(0.66, 0.46, 0.74), "eye_r": 0.07, "eye_at": Vector3(0.2, 0.03, 0.19), "lid": 0.42, "ear": 0.85,
				"tail_at": Vector2(-0.48, 0.42), "tail_r": 0.075, "tail_step": 0.085,
				"blots": [[Vector3(0.24, 0.24, 0.0), Vector3(0.08, 0.22, 0.14)], [Vector3(-0.32, 0.56, 0.0), Vector3(0.04, 0.14, 0.4), 1], [Vector3(-0.17, 0.57, 0.0), Vector3(0.04, 0.14, 0.4), 1], [Vector3(-0.02, 0.56, 0.0), Vector3(0.04, 0.14, 0.4), 1]],
				"head_blots": [[Vector3(0.34, -0.15, 0.0), Vector3(0.1, 0.125, 0.16)], [Vector3(0.22, 0.25, 0.0), Vector3(0.2, 0.1, 0.03), 1], [Vector3(0.2, 0.24, 0.11), Vector3(0.18, 0.1, 0.028), 1], [Vector3(0.2, 0.24, -0.11), Vector3(0.18, 0.1, 0.028), 1]]}, true)
		"grey":                                          # lean and long-legged, cool eyes that look sideways, a small bell
			cat.merge({"long": 1.0, "weight": 0.9, "hop": 3.6, "coat": Look.GREY, "socks": Look.GREY, "paws": "none", "tip": Look.GREY_DARK, "tip_from": 4, "mark": Look.GREY_DARK, "rim": 0.0,
				"lash": Look.INK, "bell": true, "rings": true,
				"body": Vector3(0.62, 0.3, 0.36), "mid": Vector2(-0.12, 0.41), "hip_f": Vector2(0.07, 0.3), "hip_b": Vector2(-0.33, 0.3), "hip_z": 0.1, "leg_r": 0.052,
				"neck": Vector2(0.13, 0.66), "head": Vector3(0.58, 0.42, 0.58), "eye_r": 0.088, "eye_at": Vector3(0.19, 0.01, 0.155), "lid": 0.34, "gaze": Vector2(0.75, 0.0),
				"tail_at": Vector2(-0.4, 0.47), "tail_r": 0.048, "tail_step": 0.09,
				"blots": [[Vector3(0.195, 0.33, 0.0), Vector3(0.06, 0.16, 0.085)], [Vector3(-0.32, 0.56, 0.0), Vector3(0.04, 0.2, 0.3), 1], [Vector3(-0.2, 0.57, 0.0), Vector3(0.04, 0.22, 0.3), 1], [Vector3(-0.08, 0.57, 0.0), Vector3(0.04, 0.22, 0.3), 1], [Vector3(0.04, 0.56, 0.0), Vector3(0.04, 0.2, 0.3), 1]],
				"head_blots": [[Vector3(0.31, -0.14, 0.0), Vector3(0.1, 0.12, 0.13)], [Vector3(0.2, 0.23, 0.0), Vector3(0.18, 0.1, 0.028), 1], [Vector3(0.18, 0.22, 0.1), Vector3(0.16, 0.1, 0.026), 1], [Vector3(0.18, 0.22, -0.1), Vector3(0.16, 0.1, 0.026), 1]]}, true)
		"terrier":
			return dog
		"hound":                                         # lean and long-legged: long drop ears, a saddle patch, cream lower legs and muzzle, a cross brow
			dog.merge({"long": 2.25, "weight": 2.4, "coat": Look.HOUND, "sock": 0.2, "tip": Look.HOUND, "mark": Look.HOUND_PATCH, "ear_colour": Look.HOUND_PATCH, "beard": false,
				"mid": Vector2(0.0, 0.6), "body": Vector3(0.8, 0.36, 0.34), "chest": 1.15, "waist": 0.75,
				"hip_f": Vector2(0.26, 0.45), "hip_b": Vector2(-0.3, 0.48), "hip_z": 0.11, "leg_r": 0.07, "stance_b": [-0.3, 0.3],
				"neck": Vector2(0.5, 1.0), "head": Vector3(0.36, 0.34, 0.34), "snout": Vector3(0.22, 0.65, -0.15),
				"tail_at": Vector2(-0.38, 0.66), "tail_step": 0.085, "tail_r": 0.045, "tail_rest": [-0.3, -0.1, 0.1, 0.15, 0.15], "ears": "drop",
				"eye_at": Vector3(0.1, 0.06, 0.125), "eye_r": 0.02, "ring": 0.01, "lid": 0.3, "slant": 0.8,
				"blots": [[Vector3(-0.1, 0.75, 0.0), Vector3(0.28, 0.13, 0.4), 1], [Vector3(0.36, 0.5, 0.0), Vector3(0.1, 0.16, 0.13)]]}, true)
		"whippet":                                       # a deep chest, a tucked waist, a long neck, a narrow head, long legs with real joints
			dog.merge({"long": 2.0, "weight": 1.6, "coat": Look.WHIPPET, "belly": Look.PAPER, "muzzle": Look.WHIPPET, "paws": "none", "tip": Look.WHIPPET, "mark": Look.WHIPPET_PATCH, "ear_colour": Look.WHIPPET_PATCH, "beard": false,
				"mid": Vector2(0.0, 0.66), "body": Vector3(0.74, 0.3, 0.26), "chest": 1.3, "waist": 0.55, "arch": 0.1,
				"hip_f": Vector2(0.25, 0.52), "hip_b": Vector2(-0.3, 0.56), "hip_z": 0.085, "leg_r": 0.052, "stance_b": [-0.25, 0.25],
				"neck": Vector2(0.46, 0.98), "head": Vector3(0.3, 0.28, 0.27), "snout": Vector3(0.26, 0.78, -0.2),
				"tail_at": Vector2(-0.37, 0.64), "tail_step": 0.09, "tail_r": 0.024, "tail_rest": [-0.55, -0.2, 0.2, 0.3, 0.3], "ears": "rose",
				"eye_at": Vector3(0.08, 0.04, 0.1), "eye_r": 0.018, "ring": 0.009,
				"blots": [[Vector3(-0.12, 0.8, 0.0), Vector3(0.24, 0.1, 0.3), 1]], "head_blots": [[Vector3(-0.1, 0.1, 0.0), Vector3(0.14, 0.12, 0.3), 1]]}, true)
		"bulldog":                                       # a wide low barrel on bowed legs, with an underbite
			dog.merge({"long": 1.9, "weight": 3.0, "coat": Look.BULLDOG, "belly": Look.BULLDOG, "muzzle": Look.BULLDOG, "paws": "none", "tip": Look.BULLDOG, "mark": Look.BULLDOG_PATCH, "ear_colour": Look.BULLDOG_PATCH, "beard": false,
				"mid": Vector2(0.0, 0.42), "body": Vector3(0.74, 0.46, 0.62), "chest": 1.12, "waist": 0.9,
				"hip_f": Vector2(0.22, 0.25), "hip_b": Vector2(-0.25, 0.25), "hip_z": 0.21, "leg_r": 0.095, "bow": 0.22,
				"neck": Vector2(0.34, 0.62), "head": Vector3(0.5, 0.46, 0.6), "snout": Vector3(0.1, 0.45, -0.35), "underbite": true, "collar": Look.CORAL,
				"tail_at": Vector2(-0.35, 0.56), "tail_step": 0.025, "tail_r": 0.05, "tail_rest": [0.9, 0.0, 0.0, 0.0, 0.0], "ears": "small",
				"eye": Look.MARIGOLD, "eye_at": Vector3(0.17, 0.07, 0.17), "eye_r": 0.05, "ring": 0.018, "lid": 0.42, "slant": 0.7,
				"blots": [[Vector3(-0.2, 0.58, 0.12), Vector3(0.18, 0.16, 0.24), 1]], "head_blots": [[Vector3(0.14, 0.12, 0.2), Vector3(0.16, 0.16, 0.14), 1]]}, true)
		"leader":                                        # mastiff-like: a huge square head and front end, a dark jowly muzzle, yellow cross eyes, a cream chest
			dog.merge({"long": 3.15, "weight": 4.0, "coat": Look.LEADER, "tip": Look.LEADER, "mark": Look.LEADER_DARK, "muzzle": Look.LEADER_DARK, "mask": 1.25, "ear_colour": Color("864b31"), "beard": false,
				"mid": Vector2(0.0, 0.6), "body": Vector3(0.95, 0.6, 0.7), "chest": 1.22, "waist": 0.8,
				"hip_f": Vector2(0.27, 0.36), "hip_b": Vector2(-0.34, 0.36), "hip_z": 0.22, "leg_r": 0.13,
				"neck": Vector2(0.44, 0.94), "head": Vector3(0.58, 0.54, 0.64), "snout": Vector3(0.17, 0.45, -0.3),
				"tail_at": Vector2(-0.47, 0.72), "tail_step": 0.03, "tail_r": 0.06, "tail_rest": [0.4, 0.0, 0.0, 0.0, 0.0], "ears": "flap",
				"eye": Look.MARIGOLD, "eye_at": Vector3(0.2, 0.09, 0.17), "eye_r": 0.06, "ring": 0.02, "lid": 0.5, "slant": 0.85,
				"blots": [[Vector3(0.38, 0.46, 0.0), Vector3(0.18, 0.24, 0.26)]]}, true)
	return cat if CATS.has(k) else dog


func _build() -> void:
	spec = spec_of(kind)
	var mid: Vector2 = spec["mid"]
	var body: Vector3 = spec["body"]
	var neck: Vector2 = spec["neck"]
	var hs: Vector3 = spec["head"]
	var tail_at: Vector2 = spec["tail_at"]
	var tail_step: float = spec["tail_step"]
	var is_cat: bool = spec["cat"]
	var nose_x := neck.x + hs.x * 0.5 + (float((spec["snout"] as Vector3).x) * 0.8 if spec.has("snout") else 0.0)
	size = float(spec["long"]) / (nose_x - (mid.x - body.x * 0.5))

	feel = Feel.new()
	feel.name = "Feel"
	feel.hop_height = spec["hop"]
	feel.process_priority = -1                     # the layer works out its numbers before the animal draws them
	feel.stride = (0.9 if is_cat else 1.25) * size
	feel.run_stride = float(spec["long"]) * 2.2
	feel.body_length = float(spec["long"])
	feel.run_speed = 3.2 if is_cat else 3.6
	feel.sits = is_cat
	var rest: Array[float] = []
	rest.assign(spec["tail_rest"])
	feel.tail_rest = rest
	feel.tail.assign(rest)
	add_child(feel)
	feel.set_weight(float(spec["weight"]))

	_base = {"flat": true, "tall": (neck.y + hs.y * 0.5 + (0.2 if is_cat else 0.05)) * size}
	shadow_on_ground = 1.0
	_shadow = Look.shadow(self, Vector2.ONE)
	_turn = _node(self, Vector3.ZERO)
	_turn.scale = Vector3.ONE * size
	_air = _node(_turn, Vector3(0, mid.y, 0))
	_rig = _node(_air, Vector3(0, -mid.y, 0))

	var coat: Color = spec["coat"]
	soft.setup(mid.x - body.x * 0.5 - 0.04, 0.0, body.x + 0.08, mid.y + body.y * 0.5 + 0.02, neck.y + hs.y * 0.5)

	# ---- the soft torso: a bean with a flatter belly, deeper at the chest and tucked at the waist where a breed asks ----
	var centre := Vector3(mid.x, mid.y, 0)
	var chest: float = spec.get("chest", 1.0)
	var waist: float = spec.get("waist", 1.0)
	var body_mat := Look.flat(coat, _o({"soft": true, "rim": spec["rim"], "colour2": spec["belly"], "colour3": spec["mark"], "blots": spec["blots"]}))
	_torso = MeshInstance3D.new()
	_torso.mesh = Look.blob(func(d: Vector3) -> Vector3:
		var k := lerpf(waist, chest, smoothstep(-0.8, 0.6, d.x))
		return centre + d * body * 0.5 * Vector3(1, k * (0.95 if d.y < 0.0 else 1.0), k), "body " + kind)
	_torso.material_override = body_mat
	_torso.extra_cull_margin = 2.0
	_rig.add_child(_torso)
	_soft_mats = [body_mat, body_mat.next_pass as ShaderMaterial]
	for m in _soft_mats:
		m.set_shader_parameter("lat_rest", Vector4(soft.x0, soft.y0, soft.length, soft.height))
	if spec.get("beard", false):                         # a scruffy coat: points of fur on the chest
		for t: Array in [[0.4, 0.02, -2.0], [0.37, -0.1, -2.4]]:
			Look.cone(_torso, Vector3(0.12, 0.17, 0.12), Vector3(mid.x + float(t[0]), mid.y + float(t[1]), 0), spec["belly"], _o({"rot": Vector3(0, 0, float(t[2]))}))

	# ---- legs: an upper piece and a lower piece each, hanging from the soft body ----
	var hip_f: Vector2 = spec["hip_f"]
	var hip_b: Vector2 = spec["hip_b"]
	var r: float = spec["leg_r"]
	var paws: String = spec["paws"]
	for side: int in [-1, 1]:
		for front: bool in [true, false]:
			var hip := hip_f if front else hip_b
			var hip_z := float(spec["hip_z"]) * (1.0 if front else 0.86)      # the back legs hide behind the front ones in a front view
			hip.x += side * (r * 0.53 + maxf(hip.y - 0.2, 0.0) * 0.25)      # left and right stand apart, more so on long legs, so the far leg reads as a leg and not as a doubled line
			var up := _node(_rig, Vector3(hip.x, hip.y, side * hip_z))
			var knee := hip.y * 0.5
			var low := _node(up, Vector3(0, -knee, 0))
			var white := paws == "all" or (paws == "one" and front and side > 0)
			Look.pill(up, r, knee + r * 2.0, Vector3(0, -knee * 0.5, 0), coat, _o())      # its top is buried in the body, so the line runs down its sides only
			var foot := MeshInstance3D.new()             # a round bar with a flat rounded foot; the pale paw is its lower end
			var long := hip.y - knee + 0.03
			foot.mesh = _stub_mesh(r, long)
			foot.material_override = Look.flat(coat, _o({"colour2": spec["socks"] if white else coat, "sock": float(spec.get("sock", 0.07)) - long}))
			foot.position.y = 0.03
			low.add_child(foot)
			if paws == "one" and white:                  # the split claw: a dark nick up the front of the white paw
				_claw = Look.box(low, Vector3(0.016, 0.05, 0.02), Vector3(r * 0.97, 0.058 - long, 0.0), Look.INK, {"flat": true, "line": 0.0})
				_claw.visible = false
			_legs.append({"up": up, "low": low, "front": front, "side": side, "hip": Vector3(hip.x, hip.y, side * hip_z), "swing": 0.0, "bend": 0.0, "n": _legs.size(),
				"walk": 0.0 if front == (side > 0) else 0.5, "run": (0.0 if front else 0.5) + (0.0 if side > 0 else 0.08)})

	# ---- the tail: a chain of five pills ----
	var at := _node(_rig, Vector3(tail_at.x, tail_at.y, 0))
	var tr: float = spec["tail_r"]
	for i in 5:
		var colour: Color = spec["tip"] if i >= int(spec["tip_from"]) or (spec.get("rings", false) and i % 2 == 1) else coat
		var fat := (1.1 if i >= 3 else 1.0) if is_cat else 1.0 - 0.1 * i
		# shortcut: a dog's tail pieces share one outline by counting their colour a little nearer; a cat's keep theirs, as the short tail hides the joins
		Look.pill(at, tr * fat, tail_step + tr * 2.0, Vector3(tail_step * 0.5, 0, 0), colour, _o({"rot": Vector3(0, 0, PI * 0.5)} if is_cat else {"rot": Vector3(0, 0, PI * 0.5), "lift": 0.04 * size, "line_lift": 0.0}))
		_tail.append(at)
		if i < 4:
			at = _node(at, Vector3(tail_step, 0, 0))

	# ---- the head, and for a dog the neck that carries it ----
	if not is_cat:
		_neck = Look.pill(_rig, 0.5, 2.0, Vector3.ZERO, coat, _o())
	_head = _node(_rig, Vector3(neck.x, neck.y, 0))
	_face = _node(_head, Vector3.ZERO)
	# The head lies over the body like a sticker, with its whole outline. The head and all that sits on it share
	# one outline: their colour counts as nearer than their lines, so no line shows where an ear lies over the head.
	_top = {"lift": 0.8 * hs.x * size, "line_lift": 0.3 * hs.x * size}
	if is_cat:
		_flat_head()
	else:
		_dog_head()
	set_scar("ear" if spec.get("torn", false) else "")
	_fish = fish(0.62 / size)
	_fish.rotation = Vector3(0.0, 1.1, -0.25)
	_fish.visible = false
	mouth.add_child(_fish)
	_no_cast(_turn)                                     # a flat character has one drawn shadow and casts none


## Tux's scar, the one thing he keeps from a life: "" none, "ear" a torn ear, "limp" a front paw he holds up, "claw" a split claw.
func set_scar(which: String) -> void:
	scar = which
	if _scar_ear.size() == 4:
		(_scar_ear[0] as MeshInstance3D).mesh = _scar_ear[3 if which == "ear" else 2][0]
		(_scar_ear[1] as MeshInstance3D).mesh = _scar_ear[3 if which == "ear" else 2][1]
	if _claw != null:
		_claw.visible = which == "claw"


func _no_cast(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_no_cast(c)


# The options for one piece of this animal: what every piece shares, plus `extra`.
func _o(extra: Dictionary = {}) -> Dictionary:
	var o := _base.duplicate()
	o.merge(extra, true)
	return o


# An ear: a thick rounded triangle, `wide` across, `high` tall and `deep` thick, with its base at the origin.
# `point` is how sharp the tip is: 0.7 a cat's point, 0.3 the round end of a hound's ear.
static func _ear_mesh(wide: float, high: float, deep: float, torn := 0.0, slope := 0.0, lean := 0.0, point := 0.7) -> ArrayMesh:
	return Look.blob(func(d: Vector3) -> Vector3:
		var t := (d.y + 1.0) * 0.5
		var r := Vector2(d.x, d.z)
		if r.length() < 0.0001:
			return Vector3(0, t * high, lean * t)
		r = r.normalized()
		var w := pow(1.0 - t, point) * smoothstep(-0.2, 0.18, t)     # it narrows again at the foot, which is buried in the head
		if torn != 0.0:                                 # two bites out of the inner edge (`torn` is the side it is on); the tip stays, so both ears are one height
			var bite := maxf(smoothstep(0.34, 0.37, t) * (1.0 - smoothstep(0.4, 0.56, t)), 0.75 * smoothstep(0.58, 0.61, t) * (1.0 - smoothstep(0.63, 0.78, t)))
			w *= 1.0 - 0.62 * bite * smoothstep(-0.1, 0.5, r.y * torn)
		var across := r.y * wide * 0.5 * w             # the foot drops by `slope` toward one side, and the tip leans by `lean`
		return Vector3(r.x * deep * 0.5 * w, t * high - slope * across, across + lean * t), "ear %s %s %s %s %s %s %s" % [wide, high, deep, torn, slope, lean, point], 40, 40)


# A leg below the knee: a round bar, `long` from its top at the origin down to a flat foot with a rounded edge.
static func _stub_mesh(r: float, long: float) -> ArrayMesh:
	return Look.blob(func(d: Vector3) -> Vector3:
		var k := pow(pow(Vector2(d.x, d.z).length(), 3.5) + pow(absf(d.y), 3.5), -1.0 / 3.5)
		return Vector3(d.x * k * r, (d.y * k - 1.0) * long * 0.5, d.z * k * r), "stub %s %s" % [r, long], 28, 20)


# The head of a cat: a wide squashed ball with cheeks and a small muzzle. Its eyes, nose and mouth are
# drawn by its material, so they stay round and crisp from every side. The ears are buried in it, so the
# ink line runs round head and ears as one outline.
func _flat_head() -> void:
	var hs: Vector3 = spec["head"]
	var coat: Color = spec["coat"]
	var mesh := Look.blob(func(d: Vector3) -> Vector3:
		var n := lerpf(2.3, 3.0, smoothstep(0.3, -0.5, d.y))                  # a rounder top, a squarer jaw below: a bun
		var p := d * hs * 0.5 * pow(pow(absf(d.x), n) + pow(absf(d.y), n) + pow(absf(d.z), n), -1.0 / n)
		p.z *= 1.0 + 0.07 * exp(-pow((d.y + 0.3) / 0.4, 2.0))                 # the cheeks: widest below the middle
		p.y *= 0.92 if d.y < 0.0 else 1.0                                     # a flatter chin
		p.x += 0.03 * smoothstep(0.7, 1.0, d.dot(Vector3(0.92, -0.39, 0.0)))  # the muzzle pushes out a little
		return p, "head " + kind)
	_head_mat = Look.flat(coat, _o(_top.merged({"rim": spec["rim"], "colour2": spec["muzzle"], "colour3": spec["mark"], "blots": spec["head_blots"],
		"face": {"eye_pos": spec["eye_at"], "eye_colour": spec["eye"], "eye_ring": spec["ring"], "gaze": spec.get("gaze", Vector2.ZERO), "nose": Vector2(0.0, -0.068)}})))
	var head := MeshInstance3D.new()
	head.mesh = mesh
	head.material_override = _head_mat
	_face.add_child(head)
	var k: float = float(spec.get("ear", 1.0)) * hs.z / 0.62
	for s: float in [-1.0, 1.0]:
		# Measured from the sheet: a big triangle on the corner of the head. Its foot follows the skull from the side to the top, and its outer edge runs on into the cheek.
		var ear := _node(_face, Vector3(-0.06, hs.y * 0.19, s * hs.z * 0.266))
		var outer := MeshInstance3D.new()
		outer.mesh = _ear_mesh(0.35 * k, 0.3 * k, 0.2, 0.0, s * 0.7, s * 0.085 * k)
		outer.material_override = Look.flat(coat, _o(_top))
		ear.add_child(outer)
		var inner := MeshInstance3D.new()                # the pink inside: a smaller ear that stands a little proud of the front
		inner.mesh = _ear_mesh(0.35 * 0.64 * k, 0.3 * 0.66 * k, 0.2, 0.0, s * 0.7, s * 0.055 * k)
		inner.material_override = Look.flat(Look.EAR, {"line": 0.0, "lift": _top["lift"]})
		inner.position = Vector3(0.03, 0.06 * k, 0.0)
		ear.add_child(inner)
		if s > 0.0 and kind == "tux":                    # his right ear is the one a scar can tear
			_scar_ear = [outer, inner, [outer.mesh, inner.mesh],
				[_ear_mesh(0.35 * k, 0.3 * k, 0.2, -s, s * 0.7, s * 0.085 * k), _ear_mesh(0.35 * 0.64 * k, 0.3 * 0.66 * k, 0.2, -s, s * 0.7, s * 0.055 * k)]]
		_ears.append(ear)
		for w: float in [0.0, 1.0]:                      # whiskers: thin ink strokes past the cheek, shown only when the cat is big on screen
			var hair := Look.box(_face, Vector3(0.016, 0.016, 0.19), Vector3(0.1, -0.05 - 0.06 * w, s * (hs.z * 0.5 + 0.07)), spec["whisker"], {"flat": true, "line": 0.0, "lift": _top["lift"], "rot": Vector3(-s * (0.1 - 0.28 * w), 0, 0)})
			hair.visibility_range_end = 12.0
			hair.set_meta("side", s)
			_whiskers.append(hair)
	if spec.get("bell", false):                          # a thin collar under the chin and the small bell she rings
		Look.cyl(_head, Vector3(hs.z * 0.62, 0.05, hs.z * 0.62), Vector3(-0.02, -hs.y * 0.5 + 0.012, 0), Look.CORAL, _o(_top))
		Look.ball(_head, Vector3.ONE * 0.1, Vector3(hs.x * 0.2, -hs.y * 0.5 - 0.04, 0), Look.MARIGOLD, _o(_top))
	mouth = _node(_face, Vector3(hs.x * 0.5 + 0.02, -0.11, 0))


# The head of a dog: a skull with the snout grown out of it as one form, so one line runs round both. The
# breed is in the snout (a broad block or a thin muzzle), the ears, the jaw and what hangs from it.
func _dog_head() -> void:
	var hs: Vector3 = spec["head"]
	var sn: Vector3 = spec["snout"]
	var coat: Color = spec["coat"]
	var pale: Color = spec["muzzle"]
	var sd := Vector3(1.0, sn.z, 0.0).normalized()       # the way the snout points
	var mesh := Look.blob(func(d: Vector3) -> Vector3:
		var p := d * hs * 0.5 * pow(pow(absf(d.x), 2.4) + pow(absf(d.y), 2.4) + pow(absf(d.z), 2.4), -1.0 / 2.4)
		return p + sd * sn.x * smoothstep(sn.y, minf(sn.y + 0.2, 0.99), d.dot(sd)), "head " + kind, 64, 40)
	var r_m := hs.z * 0.5 * sqrt(1.0 - sn.y * sn.y)      # half the snout's width
	var tip := sd * (hs.x * 0.5 + sn.x)
	var blots: Array = (spec["head_blots"] as Array).duplicate()
	var mask: float = spec.get("mask", 1.0)
	if pale != coat:                                     # the muzzle's own colour
		blots.append([sd * (hs.x * 0.5 + sn.x * 0.45) + Vector3(0, -r_m * 0.2, 0), Vector3(sn.x * 0.75 + 0.07, r_m * 0.85 * mask, r_m * mask)])
	_head_mat = Look.flat(coat, _o(_top.merged({"colour2": pale, "colour3": spec["mark"], "blots": blots,
		"face": {"eye_pos": spec["eye_at"], "eye_colour": spec["eye"], "eye_ring": spec["ring"], "nose": Vector2(0.0, -9.0)}})))       # no drawn nose or mouth: a dog has a real jaw
	var head := MeshInstance3D.new()
	head.mesh = mesh
	head.material_override = _head_mat
	_face.add_child(head)
	Look.ball(_face, Vector3(0.42, 0.34, 0.5) * r_m, tip + Vector3(0.015, r_m * 0.3, 0), Look.INK, _o(_top))      # the nose: a bump on the top corner of the snout, so it shows from the side too

	# The lower jaw swings down to bark and bite. The pink of the mouth rides on it, inside the head until the jaw opens.
	var jl := sn.x + hs.x * 0.14 + (0.05 if spec.get("underbite", false) else 0.0)
	_jaw = _node(_face, sd * (hs.x * 0.36) + Vector3(0, -r_m * 0.55, 0))
	_jaw_rest = atan2(sd.y, sd.x)
	_jaw.rotation.z = _jaw_rest
	Look.ball(_jaw, Vector3(jl * 1.1, r_m * 0.9, r_m * 1.7), Vector3(jl * 0.5, -r_m * 0.1, 0), pale, _o(_top))
	Look.ball(_jaw, Vector3(jl * 0.6, r_m * 0.9, r_m * 1.2), Vector3(jl * 0.35, r_m * 0.45, 0), Look.EAR, {"flat": true, "line": 0.0})
	if spec.get("underbite", false):                     # two teeth that never go away
		for s: float in [-1.0, 1.0]:
			Look.cone(_jaw, Vector3(0.04, 0.06, 0.04), Vector3(jl * 0.72, r_m * 0.38, s * r_m * 0.55), Look.PAPER, _o(_top))
	if spec.get("beard", false):                         # the terrier: a zigzag beard under the jaw and a tuft over each eye
		for b: Array in [[0.15, 0.0], [0.5, 0.55], [0.5, -0.55], [0.88, 0.3], [0.88, -0.3]]:
			Look.cone(_jaw, Vector3(0.12, 0.18, 0.12), Vector3(jl * float(b[0]), -r_m * 0.6, r_m * float(b[1])), pale, _o(_top.merged({"rot": Vector3(PI, 0, 0.2 - 0.3 * float(b[0]))})))
		for s: float in [-1.0, 1.0]:
			Look.cone(_face, Vector3(0.08, 0.13, 0.08), Vector3(hs.x * 0.42, hs.y * 0.3, s * hs.z * 0.2), pale, _o(_top.merged({"rot": Vector3(s * 0.2, 0, -1.2)})))
			for c in 2:                                  # scruffy cheeks: two points of fur down each side of the face
				Look.cone(_face, Vector3(0.11, 0.17, 0.11), Vector3(hs.x * (0.12 - 0.2 * c), -hs.y * (0.3 - 0.08 * c), s * hs.z * 0.4), coat, _o(_top.merged({"rot": Vector3(PI - s * 0.7, 0, 0)})))

	# An ear is: how wide (a share of the head's length), how long (a share of its height), how round its end, where
	# it sits on the head, which way its tip points and which way its broad face looks.
	var e: Array = {
		"drop": [0.75, 1.35, 0.3, Vector3(-0.1, 0.34, 0.44), Vector3(0.05, -1.0, 0.1), Vector3(0.2, 0.1, 1.0)],       # a long flap that hangs past the jaw
		"fold": [0.6, 0.44, 0.22, Vector3(-0.12, 0.36, 0.36), Vector3(0.2, 0.8, 0.55), Vector3(0.7, -0.3, 0.6)],      # it stands up and out, and its tip folds forward and down
		"rose": [0.5, 0.8, 0.5, Vector3(-0.25, 0.34, 0.38), Vector3(-0.9, 0.2, 0.25), Vector3(0.0, 0.5, 0.85)],       # a small ear laid back along the neck
		"flap": [0.55, 0.62, 0.4, Vector3(-0.1, 0.42, 0.42), Vector3(0.15, -0.9, 0.3), Vector3(0.3, 0.2, 0.9)],       # a heavy flap down the side of a big head
		"small": [0.4, 0.42, 0.5, Vector3(-0.08, 0.44, 0.38), Vector3(0.3, -0.5, 0.7), Vector3(0.4, 0.5, 0.75)],      # a small flap that hangs out to the side
	}[spec["ears"]]
	for s: float in [-1.0, 1.0]:
		var side := Vector3(1, 1, s)
		var ear := _node(_face, (e[3] as Vector3) * hs * side)
		var flap := MeshInstance3D.new()
		flap.mesh = _ear_mesh(hs.x * float(e[0]), hs.y * float(e[1]), hs.x * 0.16, 0.0, 0.0, 0.0, e[2])
		var up := ((e[4] as Vector3) * side).normalized()
		var out := (e[5] as Vector3) * side
		out = (out - up * out.dot(up)).normalized()
		flap.basis = Basis(out, up, out.cross(up))       # the ear's tip points along `up`, its broad face looks along `out`
		flap.material_override = Look.flat(spec["ear_colour"], _o(_top))
		ear.add_child(flap)
		if spec["ears"] == "fold":                       # the folded tip: a second small triangle from the top of the first
			var fold := MeshInstance3D.new()
			fold.mesh = _ear_mesh(hs.x * 0.56, hs.y * 0.42, hs.x * 0.16, 0.0, 0.0, 0.0, 0.5)
			var down := (Vector3(0.7, -0.45, 0.55) * side).normalized()
			var look := Vector3(0.5, 0.6, 0.6) * side
			look = (look - down * look.dot(down)).normalized()
			fold.basis = Basis(look, down, look.cross(down))
			fold.position = up * hs.y * 0.36
			fold.material_override = flap.material_override
			ear.add_child(fold)
		_ears.append(ear)
	if spec.has("collar"):
		var c := Look.cyl(_head, Vector3(hs.z * 0.86, 0.07, hs.z * 0.86), Vector3(-hs.x * 0.42, -hs.y * 0.3, 0), spec["collar"], _o(_top))
		c.rotation.z = -0.55
	mouth = _node(_face, tip + Vector3(0.0, -r_m * 0.5, 0))


func _node(parent: Node3D, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	return n


## The big fish, `length` metres long, lying along x with its head at plus x. Used in a mouth and as a pickup.
## A small fish (big = false) has no back fin.
static func fish(length: float, big := true) -> Node3D:
	var f := Node3D.new()
	f.name = "Fish"
	var u := Node3D.new()                               # the fish is modelled one metre long and sized here
	u.scale = Vector3.ONE * length
	f.add_child(u)
	var o := {"flat": true, "tall": length * 1.2}       # a heavy line for its size, as the sheet draws it: the fish is the prize
	var parts := [
		[func(d: Vector3) -> Vector3: return Vector3(d.x * 0.4 + 0.06, d.y * 0.16 * (1.0 - 0.45 * smoothstep(0.1, -1.0, d.x)), d.z * 0.07), Look.FISH, {"colour2": Look.PAPER, "sock": -0.035}],
		[func(d: Vector3) -> Vector3:                   # the tail: a fan with a flat end
			var t := (d.y + 1.0) * 0.5
			var r := Vector2(d.x, d.z).normalized() if Vector2(d.x, d.z).length() > 0.0001 else Vector2.ZERO
			return Vector3(-0.3 - t * 0.2 + 0.09 * t * t * (1.0 - absf(r.x)), r.x * 0.17 * pow(t, 0.7), r.y * 0.025), Look.FISH_DARK, {}],     # forked: the middle of its end is drawn in
	]
	if big:
		parts.append([func(d: Vector3) -> Vector3:      # the back fin
			var t := (d.y + 1.0) * 0.5
			var r := Vector2(d.x, d.z).normalized() if Vector2(d.x, d.z).length() > 0.0001 else Vector2.ZERO
			return Vector3(0.02 - t * 0.08 + r.x * 0.1 * (1.0 - t), 0.12 + t * 0.09, r.y * 0.02 * (1.0 - t)), Look.FISH_DARK, {}])
	for i in parts.size():
		var m := MeshInstance3D.new()
		m.mesh = Look.blob(parts[i][0], "fish %d" % i, 32, 20)
		var oo: Dictionary = o.duplicate()
		oo.merge(parts[i][2], true)
		m.material_override = Look.flat(parts[i][1], oo)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		u.add_child(m)
	for s: float in [-1.0, 1.0]:
		for turn: float in [0.78, -0.78]:               # a cross for an eye: this fish is dinner
			var x := Look.box(u, Vector3(0.07, 0.016, 0.012), Vector3(0.33, 0.025, s * 0.052), Look.INK, {"flat": true, "line": 0.0, "rot": Vector3(0, 0, turn)})
			x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return f


func _enter_tree() -> void:
	if feel != null and feel.body == null and get_parent() is Node3D:
		feel.body = get_parent()


## True keeps this animal in full colour while the world is frozen blue-violet (a fighter).
func set_kept(on: bool) -> void:
	_kept = on
	Look.set_all(_turn, "keep", 1.0 if on else 0.0)


## Turns the animal paper white for a moment: the frame a hit lands. It runs on real time, so it ends during a hit-stop.
func flash(seconds := 0.07) -> void:
	_flash_until = Time.get_ticks_msec() + int(seconds * 1000.0)
	Look.set_all(_turn, "flash", 1.0)


## False draws the body with plain squash and no soft grid, to compare.
func set_soft(on: bool) -> void:
	soft.plain = not on


# Where a point of the body at rest is now, after the soft grid, the sit and the crouch.
func _now(p: Vector2, tilt: float, drop: float) -> Vector2:
	var q := soft.at(p)
	var pivot: Vector2 = spec["hip_b"]
	return pivot + (q - pivot).rotated(tilt) - Vector2(0, drop)


func _process(delta: float) -> void:
	if feel == null:
		return
	var f := feel
	if _flash_until > 0 and Time.get_ticks_msec() >= _flash_until:
		_flash_until = 0
		Look.set_all(_turn, "flash", 0.0)
	var pose := f.pose
	var want: Dictionary = POSES.get(pose, {})
	var add: Dictionary = ADDS.get(f.state, {})
	var k := 1.0 - exp(-14.0 * delta)
	for key: String in _p:
		_p[key] = lerpf(_p[key], float(want.get(key, 0.0)) + float(add.get(key, 0.0)), k)
	var go := clampf(f.speed / (f.run_speed * 1.5), 0.0, 1.0)
	var t := f.action_t
	var beat := sin(t * PI)
	var mid: Vector2 = spec["mid"]
	var body: Vector3 = spec["body"]
	var hip_f: Vector2 = spec["hip_f"]
	var hip_b: Vector2 = spec["hip_b"]

	# ---- the whole animal: heading, tip, roll ----
	_turn.global_rotation = Vector3(0, f.heading, 0)
	var rolled: float = _p["roll"]
	_air.rotation = Vector3(f.roll + rolled * PI, 0, f.pitch)
	_air.position.y = mid.y - rolled * (mid.y - body.y * 0.5 - 0.02)
	if pose == "panic":
		_air.rotation.z += sin(f.flail * TAU) * 0.25
	elif pose == "run":
		_air.rotation.z += sin(f.phase * TAU) * 0.07 * go                # the body rocks with the gallop
	elif pose == "back":
		_air.rotation.x += sin(f.clock * 5.0) * 0.08                     # it squirms on its back
	elif pose == "brace":
		_air.rotation.z *= 0.3

	# ---- the soft body ----
	_air_blend = move_toward(_air_blend, 1.0 if f.airborne and pose != "brace" else 0.0, delta * 8.0)
	soft.squash = f.squash
	soft.air = _air_blend
	soft.bend = f.lean
	soft.arch = f.arch + float(spec.get("arch", 0.0)) + (sin(f.phase * TAU + 1.0) * 0.07 * go if pose == "run" else 0.0)
	soft.crawl = float(_p["crawl"]) * 0.022 * clampf(f.speed, 0.0, 1.0)
	soft.crawl_phase = f.phase
	var lat := soft.update()
	for m in _soft_mats:
		m.set_shader_parameter("lat", lat)
	var tilt := 0.45 * float(_p["sit"])
	var belly := soft.at(Vector2(mid.x, mid.y - body.y * 0.5)).y
	var drop := lerpf(sin(tilt) * (hip_f.x - hip_b.x) + float(_p["crouch"]) * hip_f.y * 0.62, belly - 0.015, float(_p["lie"]))
	var pivot := Vector3(hip_b.x, hip_b.y, 0)
	_torso.transform = Transform3D(Basis(Vector3.BACK, tilt), pivot - Basis(Vector3.BACK, tilt) * pivot - Vector3(0, drop, 0))

	# ---- the head: it rides on the soft body, lags a little, and squashes a third as much ----
	var fs := f.feature_squash
	var thin := 1.0 / sqrt(fs)
	var neck := _now(spec["neck"], tilt, drop)
	var hs: Vector3 = spec["head"]
	var down: float = _p["head_down"]
	var rest_y := hs.y * 0.45 + 0.02
	var head_at := Vector2(neck.x + f.head.x + float(_p["head_x"]) + down * 0.1, lerpf(neck.y + f.head.y + float(_p["head_y"]), rest_y, down))
	if f.action == "bite" or f.action == "ram":
		head_at.x += 0.2 * beat
	if f.action == "yowl" or f.action == "hurt":
		head_at += Vector2(sin(f.clock * 70.0), cos(f.clock * 57.0)) * 0.006
	if f.carry:
		head_at.y += 0.02
	_head.position = Vector3(head_at.x, head_at.y, 0)
	_head.scale = Vector3(thin, fs, thin).lerp(Vector3(fs, thin, thin), _air_blend)
	_head.rotation.z = float(_p["head_pitch"]) + float(spec.get("head_pitch", 0.0)) + (0.18 if f.carry else 0.0) + (0.12 * sin(f.clock * 14.0) if pose == "eat" else 0.0)
	_head.rotation.x = 0.25 * sin(f.clock * 3.0) if f.state == "catnip" else 0.0
	var cam := get_viewport().get_camera_3d()
	var yaw := 0.0
	if cam != null and spec["cat"] and pose != "asleep" and pose != "eat":       # a chibi head turns toward the camera, so both eyes show
		var to := cam.global_position - global_position
		var a := wrapf(atan2(to.z, to.x) + f.heading, -PI, PI)
		yaw = clampf(a * 0.6, -0.6, 0.6) * smoothstep(3.0, 2.2, absf(a))
	_face.rotation.y = lerp_angle(_face.rotation.y, -yaw, 1.0 - exp(-10.0 * delta))
	if _neck != null:
		var from := _now(Vector2(hip_f.x - 0.02, mid.y + body.y * 0.1), tilt, drop)
		var d := head_at - from
		var long := maxf(d.length(), 0.01)
		var thick := minf(hs.y, body.y) * 0.62
		_neck.transform = Transform3D(Basis(Vector3(d.y, -d.x, 0) / long * thick, Vector3(d.x, d.y, 0) / long * (long * 0.5 + thick * 0.25), Vector3(0, 0, thick)), Vector3((from.x + head_at.x) * 0.5, (from.y + head_at.y) * 0.5, 0))

	# ---- the face ----
	var look: Array = FACE.get(f.face, FACE["calm"])
	var quick := 1.0 - exp(-38.0 * delta)
	_lid = lerpf(_lid, float(look[0]), quick)
	_slant = lerpf(_slant, float(look[1]), quick)
	_pupil = lerpf(_pupil, float(look[2]), quick)
	var open: float = maxf(float(look[3]), float(_p["jaw"]))
	if f.action == "bite":
		open = clampf(t * 3.0, 0.0, 1.0) if t < 0.55 else clampf(1.0 - (t - 0.55) * 8.0, 0.0, 1.0)      # wide, then snap
	elif pose == "eat":
		open = 0.5 + 0.5 * sin(f.clock * 14.0)
	_open = lerpf(_open, open, quick)
	_curve = lerpf(_curve, float(look[4]), quick)
	if _head_mat != null:
		for hair in _whiskers:                           # a whisker shows only where it stands clear of the face
			hair.visible = cam == null or (hair.global_basis.z * float(hair.get_meta("side"))).normalized().dot((cam.global_position - hair.global_position).normalized()) < 0.15
		var er: float = float(spec["eye_r"]) * _wide
		_head_mat.set_shader_parameter("lid_top", maxf(_lid, float(spec.get("lid", 0.0))))                    # heavy lids never lift past where the breed carries them
		_head_mat.set_shader_parameter("lid_slant", (_slant if _slant < 0.0 else maxf(_slant, float(spec.get("slant", 0.0)))) * 0.9)
		_head_mat.set_shader_parameter("pupil", Vector2(0.5, 0.68) * lerpf(0.5, 1.0, _pupil))
		_head_mat.set_shader_parameter("mouth", _open)
		_head_mat.set_shader_parameter("arc", -1.0 if _curve < -0.01 else 1.0)
		_head_mat.set_shader_parameter("arc_colour", spec["eye"] if f.face == "catnip" and spec["cat"] else spec["lash"])
		_wide = lerpf(_wide, 1.12 if f.face == "fright" or f.face == "alert" else 1.0, quick)
		_head_mat.set_shader_parameter("eye_r", er)
		_head_mat.set_shader_parameter("rim_dir", (_head.basis * _face.basis).inverse() * Vector3(-0.55, 0.83, 0.0))    # the crescent stays on the back of the head as the face turns
		if cam != null:                                  # the far eye narrows as the head turns, and past a point it is not drawn: a side view shows one eye
			var to_cam := (_face.global_basis.inverse() * (cam.global_position - _face.global_position)).normalized()
			var a := absf(atan2(to_cam.z, to_cam.x))     # how far round the head the viewer stands
			var ea: Vector3 = spec["eye_at"]
			var out := ea.x * sin(a) + ea.z * cos(a)      # how far from the middle of the picture the far eye then sits
			var edge := Vector2(hs.x * sin(a), hs.z * cos(a)).length() * 0.5      # where the head's outline is on that side
			var room := minf(edge - 0.02 - out, out - 0.45 * hs.x * sin(a))       # it must fit between the middle of the face and the outline
			_head_mat.set_shader_parameter("eye_far", -signf(to_cam.z))
			_head_mat.set_shader_parameter("eye_narrow", clampf(room / (er + float(spec["ring"])), 0.0, 1.0))
	if _jaw != null:
		_jaw.rotation.z = _jaw_rest - 0.75 * _open
	_fish.visible = f.carry

	# ---- ears ----
	for i in _ears.size():
		if spec["cat"]:
			_ears[i].rotation.z = -f.ears[i] * 0.55
		else:
			_ears[i].rotation.x = (-1.0 if i == 0 else 1.0) * (maxf(-f.ears[i], 0.0) * 0.7 + absf(f.ears[i]) * 0.25)
			_ears[i].rotation.z = -maxf(f.ears[i], 0.0) * 0.3

	# ---- the tail ----
	var root := _now(spec["tail_at"], tilt, drop)
	_tail[0].position = Vector3(root.x, root.y, 0)
	_tail[0].rotation = Vector3(0, float(_p["tail_yaw"]), PI - f.tail[0] - float(_p["tail_lift"]) + tilt)
	for i in range(1, 5):
		_tail[i].rotation = Vector3(0, float(_p["tail_curl"]), -f.tail[i])

	# ---- legs ----
	var ease := 1.0 - exp(-22.0 * delta)
	for leg in _legs:
		var front: bool = leg["front"]
		var side: int = leg["side"]
		var hip: Vector3 = leg["hip"]
		var now := _now(Vector2(hip.x, hip.y), tilt, drop)
		var up: Node3D = leg["up"]
		var low: Node3D = leg["low"]
		var squashed := clampf(now.y / hip.y, 0.12, 1.3)
		up.position = Vector3(now.x, now.y, hip.z * soft.move(hip.x, hip.y).z)
		up.scale.y = lerpf(squashed, 1.0, maxf(_air_blend, clampf(float(_p["splay"]), 0.0, 1.0)))
		var swing: float = _p["f_swing"] if front else _p["b_swing"]
		var bend: float = _p["f_bend"] if front else _p["b_bend"]
		if pose == "brace":
			swing -= _air.rotation.z                                     # whatever way it is tipped, the legs reach straight down for the ground
		elif pose == "land" or pose == "crouch" or pose == "sneak":
			bend -= swing
		leg["swing"] = lerpf(leg["swing"], swing, ease)                 # poses blend into each other, they do not snap
		leg["bend"] = lerpf(leg["bend"], bend, ease)
		var cycle := 0.0
		var lift := 0.0
		var splay: float = _p["splay"] * 1.35
		match pose:
			"walk", "run", "sneak":
				var a: float = (f.phase + float(leg["run"] if pose == "run" else leg["walk"])) * TAU
				cycle = sin(a) * (0.95 * go if pose == "run" else 0.3 + 0.35 * go)
				lift = -maxf(0.0, cos(a)) * (0.9 * go if pose == "run" else 0.35 + 0.3 * go)
			"panic":
				var n: int = leg["n"]
				cycle = sin(f.flail * TAU + n * 1.7) * 1.1
				lift = sin(f.flail * TAU * 1.3 + n * 2.1) * 0.7
			"back":
				var n: int = leg["n"]
				cycle = sin(f.clock * 6.0 + n * 1.9) * 0.3
				lift = -0.5
			"claw":
				if front and side > 0:                                   # one front paw winds back and rakes forward and up
					cycle = lerpf(-0.9, 1.7, smoothstep(0.15, 0.6, t)) * smoothstep(1.0, 0.8, t)
					lift = -0.3 * beat
			"bat":
				if front and side < 0:                                   # the other paw slaps sideways
					cycle = 0.7 * beat
					splay = 1.2 * smoothstep(0.1, 0.5, t) * smoothstep(1.0, 0.75, t)
		var stance: Array = spec.get("stance_f" if front else "stance_b", [0.0, 0.0])      # a long-legged dog stands on bent legs
		cycle += float(stance[0])
		lift += float(stance[1])
		if front:
			splay += float(spec.get("bow", 0.0))
		if scar == "limp" and front and side < 0 and not f.airborne:     # the hurt paw is held off the ground and takes short steps
			cycle = cycle * 0.4 + 0.2
			lift = minf(lift, -0.55)
		up.rotation = Vector3(-side * splay, 0, float(leg["swing"]) + cycle)
		low.rotation.z = float(leg["bend"]) + lift

	# ---- the shadow on the ground below shows how high it is ----
	var show := maxf(shadow_on_ground, smoothstep(0.05, 0.5, f.ground_gap))
	if absf(show - _shadow_amount) > 0.01:
		_shadow_amount = show
		_shadow.visible = show > 0.01
		_shadow.set_instance_shader_parameter("amount", show)
	_shadow.position.y = 0.03 - f.ground_gap
	var shrink := 1.0 - clampf(f.ground_gap / 12.0, 0.0, 0.6)
	_shadow.scale = Vector3(float(spec["long"]) * 0.9 * shrink, 0.01, body.z * size * 1.2 * shrink)
	_shadow.rotation.y = f.heading
