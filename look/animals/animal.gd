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
const STATES: Array[String] = ["", "sneak", "sit", "asleep", "alert", "catnip", "eat", "back", "flat", "giveup", "charge", "chase", "still"]
const ACTIONS: Array[String] = ["pounce", "claw", "bat", "yowl", "bite", "ram", "hurt"]
const SCARS: Array[String] = ["", "ear", "limp", "claw"]      # what set_scar() takes: none, a torn ear, a limp, a split claw
const FACES: Array[String] = ["calm", "alert", "squint", "blink", "focus", "angry", "hiss", "hurt", "fright", "sleep", "catnip", "ko"]

# What every pose changes, away from standing. Lengths are in the animal's own units (before its scale).
const POSES := {
	"sit": {"sit": 1.0, "b_swing": 1.5, "b_bend": 0.05},
	"sneak": {"crouch": 0.5, "crawl": 1.0, "head_x": 0.05, "head_y": -0.05},
	"crouch": {"crouch": 0.6, "head_y": -0.04},
	"land": {"crouch": 0.45, "f_swing": 0.3, "b_swing": -0.3},
	"jump": {"f_swing": 1.0, "b_swing": -0.9},
	"fall": {"f_swing": 0.6, "b_swing": -0.7},
	"brace": {"f_swing": 0.3, "b_swing": -0.2},
	"pounce": {"f_swing": 1.7, "b_swing": -1.4, "jaw": 0.5, "head_pitch": 0.15, "head_y": 0.09, "head_x": -0.06},
	"claw": {"crouch": 0.1, "head_x": -0.13, "head_y": 0.08, "head_pitch": 0.1},
	"bat": {"crouch": 0.3, "head_x": -0.13, "head_y": 0.04, "head_pitch": -0.2},
	"yowl": {"head_pitch": 0.25, "head_x": 0.03, "f_swing": -0.18, "b_swing": 0.18, "jaw": 1.0},
	"bite": {"crouch": 0.2},
	"ram": {"head_down": 0.35, "crouch": 0.25, "head_pitch": -0.3},
	"hurt": {"head_pitch": 0.3, "f_swing": 0.45, "b_swing": -0.45, "crouch": 0.2},
	"asleep": {"lie": 1.0, "head_down": 0.85, "head_x": -0.06, "tail_yaw": 2.3, "tail_curl": 0.45, "tail_lift": -0.8},
	"eat": {"head_down": 1.0, "head_pitch": -0.55, "crouch": 0.12},
	"still": {"lie": 1.0, "head_down": 1.0, "head_x": 0.13, "head_pitch": -0.1, "f_swing": 1.45, "b_swing": -1.45},
	"back": {"roll": 1.0, "f_swing": 0.5, "b_swing": -0.5, "jaw": 0.7, "head_pitch": 0.4},
	"flat": {"lie": 1.0, "splay": 0.25, "f_swing": 1.5, "b_swing": -1.5, "head_down": 0.95, "jaw": 0.5, "tail_lift": -0.9},
}
# What a lasting state adds on top of the pose.
const ADDS := {
	"alert": {"head_y": 0.04, "head_pitch": 0.14},
	"giveup": {"head_down": 0.35, "head_pitch": -0.3},
	"charge": {"head_down": 0.3, "head_pitch": -0.25, "head_x": 0.08},
	"chase": {"jaw": 0.45},
	"catnip": {"head_y": 0.02},
}
# A dog holds some poses its own way: what the player reads at a glance in a fight.
const DOG_POSES := {
	"yowl": {"head_pitch": 0.4, "head_y": 0.06, "jaw": 1.0, "tail_lift": 0.4},
	"hurt": {"head_pitch": 0.55, "head_x": -0.14, "head_y": 0.05, "f_swing": 0.7, "b_swing": -0.15, "crouch": 0.3, "tail_lift": -0.7},
	"asleep": {"lie": 1.0, "head_down": 1.0, "head_pitch": -0.2, "head_x": -0.1, "f_swing": 1.5, "b_swing": 1.45, "tail_yaw": 2.3, "tail_curl": 0.45, "tail_lift": -0.2},
	"back": {"roll": 1.0, "head_down": 0.9, "head_x": 0.14, "f_swing": 0.45, "b_swing": -0.35, "jaw": 0.55},
	"flat": {"lie": 1.0, "head_down": 1.0, "jaw": 0.4, "tail_lift": 0.45, "f_swing": 1.55, "b_swing": -1.55, "head_x": -0.06},
}
# For each face: how far the lids are shut, how the lids slant (plus is angry, minus is sad), how big the pupil is,
# how far the mouth is open, and the curve of the closed eye's line (minus is a cup, plus is an arch).
const FACE := {
	"calm": [0.0, 0.0, 1.0, 0.0, 0.0], "alert": [0.0, 0.0, 0.72, 0.0, 0.0], "squint": [0.82, 0.3, 1.0, 0.0, 0.0], "blink": [1.0, 0.0, 1.0, 0.0, 0.4],
	"focus": [0.42, 0.5, 0.85, 0.0, 0.0], "angry": [0.48, 0.8, 0.85, 0.0, 0.0], "hiss": [0.42, 0.7, 0.7, 1.0, 0.0], "hurt": [0.5, -0.55, 0.9, 0.0, 0.3],
	"fright": [0.0, 0.0, 0.45, 0.3, 0.0], "sleep": [1.0, 0.0, 1.0, 0.0, 0.4], "catnip": [0.55, -0.25, 1.0, 0.7, 0.0], "ko": [1.0, 0.0, 1.0, 0.5, -0.4],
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
var _maw: Node3D                   # the inside of a dog's mouth: shown only while the jaw is open
var _cross: Node3D                 # the crosses over a knocked-out dog's eyes
var _shut: Array[Node3D] = []      # the straight closed lids of a cat, one for each eye
var _tufts: Array = []             # [node, where it sits on the torso at rest]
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
const AWAY := 2.0                 # metres outside the camera's view where an animal is no longer posed
var _away := false
var _windup := 0.0                # seconds of crouch left before a jump: see crouch()
var _tail_shown: Array[float] = []   # the tail as drawn: it follows feel.tail over a few frames, so a take-off cannot flip it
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
		"coat": Look.TERRIER, "belly": Look.TERRIER_PALE, "muzzle": Look.TERRIER_PALE, "socks": Look.TERRIER_PALE, "paws": "all", "sock": 0.1, "tip": Look.TERRIER, "tip_from": 5, "mark": Color("d9a05a"), "rim": 0.0,
		"eye": Look.INK, "lash": Look.INK, "whisker": Look.INK, "eye_r": 0.042, "eye_at": Vector3(0.15, 0.04, 0.17), "ring": 0.006, "ink": 1.45,
		"mid": Vector2(-0.02, 0.43), "body": Vector3(0.76, 0.48, 0.52),
		"hip_f": Vector2(0.17, 0.26), "hip_b": Vector2(-0.27, 0.26), "hip_z": 0.14, "leg_r": 0.105,
		"neck": Vector2(0.36, 0.85), "head": Vector3(0.44, 0.46, 0.52), "snout": Vector3(0.22, 0.6, -0.3),
		"tail_at": Vector2(-0.36, 0.52), "tail_step": 0.055, "tail_r": 0.062, "tail_rest": [1.2, 0.25, 0.3, 0.3, 0.2],
		"ears": "fold", "ear_colour": Color("d9a05a"), "beard": true, "nose": 1.2,
			"flap": [Vector3(-0.38, 0.28, 0.18), Vector3(-0.28, 0.72, 0.4), Vector3(0.02, 0.7, 0.46), Vector3(-0.02, 0.22, 0.42)],
			"tip_fold": [Vector3(-0.28, 0.72, 0.42), Vector3(0.1, 0.74, 0.54), Vector3(0.26, 0.42, 0.62), Vector3(0.02, 0.54, 0.52)],
		"blots": [[Vector3(0.3, 0.3, 0.0), Vector3(0.1, 0.13, 0.15)]], "head_blots": [],
	}
	match k:
		"tux":
			cat.merge({"torn": true}, true)
		"kitten", "kitten_half", "kitten_grown":       # ginger, one white front paw, cream chin and belly; a bigger head on a shorter body
			var age: int = ["kitten", "kitten_half", "kitten_grown"].find(k)
			cat.merge({"sock": 0.105, "long": [0.5, 0.62, 0.74][age], "weight": [0.5, 0.65, 0.8][age], "hop": 2.2 + 0.5 * age,
				"mid": Vector2(-0.07, 0.29), "body": Vector3(0.5, 0.32, 0.4), "hip_f": Vector2(0.07, 0.17), "hip_b": Vector2(-0.22, 0.17), "hip_z": 0.105, "leg_r": 0.062,
				"neck": Vector2(0.12, 0.54), "head": Vector3(0.64, 0.47, 0.64), "eye_r": 0.105, "ear": 1.08,
				"tail_at": Vector2(-0.29, 0.36), "tail_step": 0.06, "tail_r": 0.045,
				"coat": Look.KITTEN, "mark": Look.CALICO_ORANGE, "tip": Look.CALICO_ORANGE, "rim": 0.0, "lash": Look.INK,
				"blots": [[Vector3(0.2, 0.2, 0.0), Vector3(0.05, 0.17, 0.09)], [Vector3(-0.22, 0.48, 0.0), Vector3(0.035, 0.11, 0.3), 1], [Vector3(-0.1, 0.49, 0.0), Vector3(0.035, 0.11, 0.3), 1]],
				"head_blots": [[Vector3(0.34, -0.15, 0.0), Vector3(0.1, 0.125, 0.15)], [Vector3(0.22, 0.25, 0.0), Vector3(0.2, 0.1, 0.028), 1], [Vector3(0.2, 0.24, 0.11), Vector3(0.18, 0.1, 0.024), 1], [Vector3(0.2, 0.24, -0.11), Vector3(0.18, 0.1, 0.024), 1]]}, true)
		"old":                                           # white gone to ivory, Tux's build gone thin: the head carried low, the lids half down, the muzzle grey
			cat.merge({"weight": 1.1, "hop": 2.4, "coat": Color("f7f1de"), "mark": Color("f7f1de"), "belly": Color("f7f1de"), "muzzle": Color("b4b1bd"), "tip": Color("8f8b9a"), "shin": Color("8f8b9a"), "ear_coat": Color("8f8b9a"), "paws": "one", "socks": Color("fffefa"), "sock": 0.11, "rim": 0.0, "lash": Look.INK, "blots": [],
				"body": Vector3(0.66, 0.3, 0.36), "mid": Vector2(-0.13, 0.3), "leg_r": 0.056, "hip_z": 0.1, "arch": 0.05,
				"neck": Vector2(0.21, 0.49), "head": Vector3(0.6, 0.43, 0.6), "head_pitch": -0.12, "lid": 0.5, "eye_r": 0.09,
				"tail_rest": [-0.6, -0.1, 0.05, 0.15, 0.2],
				"head_blots": [[Vector3(0.32, -0.13, 0.0), Vector3(0.13, 0.14, 0.17)]]}, true)
		"tom":                                           # a dark brown tabby, one and a half times Tux's width, heavy lids, small calm eyes
			cat.merge({"long": 1.12, "weight": 2.2, "hop": 2.2, "coat": Color("7a543c"), "mark": Color("422c25"), "muzzle": Color("f6e2bd"), "belly": Color("f6e2bd"), "paws": "all", "socks": Color("4a3128"), "tip": Color("4a3128"), "rim": 0.0, "lash": Look.PAPER,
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
				"hip_f": Vector2(0.24, 0.45), "hip_b": Vector2(-0.3, 0.48), "hip_z": 0.11, "leg_r": 0.068, "stance_b": [-0.3, 0.3], "thigh": 1.9,
				"neck": Vector2(0.52, 1.1), "head": Vector3(0.42, 0.4, 0.4), "snout": Vector3(0.22, 0.65, -0.15),
				"tail_at": Vector2(-0.38, 0.66), "tail_step": 0.085, "tail_r": 0.045, "tail_rest": [-0.3, -0.1, 0.1, 0.15, 0.15], "ears": "drop", "neck_thick": 1.65,
				"eye_at": Vector3(0.13, 0.06, 0.14), "eye_r": 0.034, "ring": 0.008, "lid": 0.3, "slant": 0.8,
				"blots": [[Vector3(-0.1, 0.75, 0.0), Vector3(0.28, 0.13, 0.4), 1], [Vector3(0.36, 0.5, 0.0), Vector3(0.1, 0.16, 0.13)]]}, true)
		"whippet":                                       # a deep chest, a tucked waist, a long neck, a narrow head, long legs with real joints
			dog.merge({"long": 2.0, "weight": 1.6, "coat": Look.WHIPPET, "belly": Look.PAPER, "muzzle": Look.WHIPPET, "tip": Look.WHIPPET, "mark": Look.WHIPPET_PATCH, "ear_colour": Look.WHIPPET_PATCH, "beard": false,
				"mid": Vector2(0.0, 0.61), "body": Vector3(0.74, 0.36, 0.32), "chest": 1.35, "waist": 0.58, "arch": 0.1,
				"hip_f": Vector2(0.23, 0.45), "hip_b": Vector2(-0.3, 0.49), "hip_z": 0.1, "leg_r": 0.064, "stance_b": [-0.3, 0.3], "thigh": 2.0,
				"neck": Vector2(0.49, 1.08), "head": Vector3(0.4, 0.38, 0.38), "snout": Vector3(0.24, 0.72, -0.18),
				"tail_at": Vector2(-0.37, 0.59), "tail_step": 0.09, "tail_r": 0.033, "paws": "all", "socks": Color("fffefa"), "sock": 0.17,
				"flap": [Vector3(-0.04, 0.44, 0.24), Vector3(-0.54, 0.9, 0.44), Vector3(-0.5, 0.52, 0.54), Vector3(-0.34, 0.32, 0.46)], "tail_rest": [-0.55, -0.2, 0.2, 0.3, 0.3], "ears": "rose", "nose": 1.3, "neck_thick": 1.55,
				"eye_at": Vector3(0.13, 0.05, 0.135), "eye_r": 0.036, "ring": 0.008, "lid": 0.34, "slant": 0.25,
				"blots": [[Vector3(-0.12, 0.8, 0.0), Vector3(0.24, 0.1, 0.3), 1]], "head_blots": [[Vector3(-0.1, 0.1, 0.0), Vector3(0.14, 0.12, 0.3), 1]]}, true)
		"bulldog":                                       # a wide low barrel on bowed legs, with an underbite
			dog.merge({"long": 1.9, "weight": 3.0, "coat": Look.BULLDOG, "belly": Look.BULLDOG, "muzzle": Color("cfa88c"), "paws": "none", "tip": Look.BULLDOG, "mark": Look.BULLDOG_PATCH, "ear_colour": Look.BULLDOG_PATCH, "beard": false,
				"mid": Vector2(0.0, 0.42), "body": Vector3(0.74, 0.46, 0.62), "chest": 1.12, "waist": 0.9,
				"hip_f": Vector2(0.22, 0.25), "hip_b": Vector2(-0.25, 0.25), "hip_z": 0.21, "leg_r": 0.095, "bow": 0.22,
				"neck": Vector2(0.41, 0.75), "head": Vector3(0.5, 0.46, 0.6), "snout": Vector3(0.1, 0.45, -0.35), "underbite": true, "collar": Look.CORAL, "brow": true, "folds": true, "nose": 1.15,
				"tail_at": Vector2(-0.35, 0.56), "tail_step": 0.025, "tail_r": 0.05, "tail_rest": [0.9, 0.0, 0.0, 0.0, 0.0], "ears": "small",
				"eye": Look.MARIGOLD, "eye_at": Vector3(0.17, 0.07, 0.17), "eye_r": 0.05, "ring": 0.018, "lid": 0.42, "slant": 0.7,
				"blots": [[Vector3(-0.2, 0.58, 0.12), Vector3(0.18, 0.16, 0.24), 1]], "head_blots": [[Vector3(0.14, 0.12, 0.2), Vector3(0.16, 0.16, 0.14), 1]]}, true)
		"leader":                                        # mastiff-like: a huge square head and front end, a dark jowly muzzle, yellow cross eyes, a cream chest
			dog.merge({"long": 3.15, "weight": 4.0, "coat": Look.LEADER, "tip": Look.LEADER, "mark": Look.LEADER_DARK, "muzzle": Look.LEADER_DARK, "mask": 1.25, "box": 0.15, "gape": 1.15, "chest_out": true, "neck_thick": 1.45, "ear_colour": Color("864b31"), "beard": false,
				"mid": Vector2(0.0, 0.6), "body": Vector3(0.95, 0.6, 0.7), "chest": 1.22, "waist": 0.8,
				"hip_f": Vector2(0.27, 0.36), "hip_b": Vector2(-0.34, 0.36), "hip_z": 0.22, "leg_r": 0.14, "folds": true, "brow": true, "nose": 1.2,
				"neck": Vector2(0.66, 1.12), "head": Vector3(0.58, 0.54, 0.64), "snout": Vector3(0.0, 0.45, 0.0),
				"tail_at": Vector2(-0.46, 0.74), "tail_step": 0.055, "tail_r": 0.06, "tail_rest": [0.1, -0.4, -0.4, -0.35, -0.2], "ears": "flap",
				"eye": Look.MARIGOLD, "eye_at": Vector3(0.2, 0.09, 0.17), "eye_r": 0.06, "ring": 0.02, "lid": 0.5, "slant": 0.85,
				"blots": [[Vector3(0.4, 0.5, 0.0), Vector3(0.24, 0.3, 0.31)]]}, true)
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
	var nose_x := neck.x + hs.x * 0.5 + (float((spec["snout"] as Vector3).x) * 0.8 if spec.has("snout") else 0.0) + float(spec.get("box", 0.0))
	size = float(spec["long"]) / (nose_x - (mid.x - body.x * 0.5))

	feel = Feel.new()
	feel.name = "Feel"
	feel.hop_height = spec["hop"]
	feel.process_priority = -1                     # the layer works out its numbers before the animal draws them
	feel.stride = (0.55 if is_cat else 0.7) * size           # short enough that the planted paw mostly keeps up with the ground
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

	_base = {"flat": true, "tall": (neck.y + hs.y * 0.5 + (0.2 if is_cat else 0.05)) * size * (1.0 if is_cat else float(spec["ink"]))}
	shadow_on_ground = 1.0
	_shadow = Look.shadow(self, Vector2.ONE)
	_turn = _node(self, Vector3.ZERO)
	_turn.scale = Vector3.ONE * size
	_air = _node(_turn, Vector3(0, mid.y, 0))
	_rig = _node(_air, Vector3(0, -mid.y, 0))
	if not is_cat:                                      # a dog's head lies over its body with this lift; fur and ears reuse it
		_top = {"lift": 0.8 * hs.x * size, "line_lift": 0.3 * hs.x * size}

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
	if spec.get("beard", false):                         # a shaggy coat: points of fur round the body, seen from the side and from the front
		for a: float in [-48.0, -88.0, -128.0, 218.0]:
			var p := Vector2(cos(deg_to_rad(a)) * body.x, sin(deg_to_rad(a)) * body.y) * 0.46
			_tuft(_torso, Vector3(mid.x + p.x, mid.y + p.y, 0), Vector2(p.x / body.x, p.y / body.y).angle() - 0.45, 0.13, spec["belly"] if a < -60.0 and a > -140.0 else coat)
		for a: float in [-36.0, 214.0]:
			var p := Vector2(cos(deg_to_rad(a)) * body.z, sin(deg_to_rad(a)) * body.y) * 0.46
			var at_side := Vector3(mid.x, mid.y + p.y, p.x)
			_tufts.append([Look.cone(_torso, Vector3(0.1, 0.12, 0.13), at_side, coat, _o({"rot": Vector3(signf(p.x) * (PI - 0.6), 0, 0)})), at_side])

	if not is_cat:                                       # a pale belly: the lower edge standing, the whole front on its back
		body_mat = Look.flat(coat, _o({"soft": true, "rim": spec["rim"], "colour2": spec["belly"], "colour3": spec["mark"], "blots": (spec["blots"] as Array) + [[Vector3(mid.x, mid.y - body.y * 0.52, 0), Vector3(body.x * 0.36, body.y * 0.24, body.z * 0.7)]]}))
		_torso.material_override = body_mat
		_soft_mats = [body_mat, body_mat.next_pass as ShaderMaterial]
		for m in _soft_mats:
			m.set_shader_parameter("lat_rest", Vector4(soft.x0, soft.y0, soft.length, soft.height))
	if spec.get("folds", false):                         # the creases of a heavy dog's skin, on both flanks
		for side: float in [-1.0, 1.0]:
			for st: Array in [[0.18, 0.62, 0.42, 0.16], [0.55, 0.14, 0.7, -0.22], [-0.5, 0.22, -0.46, -0.28]]:
				var a := Vector2(st[0], st[1])
				var b := Vector2(st[2], st[3])
				var bow := (b - a).orthogonal().normalized() * 0.09 * signf(a.x + 0.01)
				var last := _flank(a, side)
				for n in range(1, 5):                    # a short curve that follows the form
					var next := _flank(a.lerp(b, n / 4.0) + bow * sin(PI * n / 4.0), side)
					_stroke(_torso, last, next, 0.024, 0.1 * size)
					last = next
	if spec.get("chest_out", false):                     # a deep cream chest pushed out in front of the forelegs
		Look.ball(_torso, Vector3(body.x * 0.34, body.y * 0.74, body.z * 0.66), Vector3(mid.x + body.x * 0.43, mid.y - body.y * 0.1, 0), spec["belly"], _o({"lift": 0.04 * size, "line_lift": 0.0}))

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
			# a dog's two leg pieces and its body are one shape: no line crosses where a leg joins
			var paw_top := {} if is_cat else {"lift": 0.05 * size, "line_lift": 0.0}
			if is_cat and paws == "one" and front and side > 0:          # no line crosses the white paw either
				paw_top = {"lift": 0.02 * size, "line_lift": 0.0}
			var low := _node(up, Vector3(0, -knee, 0))
			if not is_cat and spec.has("thigh"):               # a long-legged dog: a full haunch and shoulder that taper into the leg
				var thigh: float = float(spec["thigh"]) * (1.0 if not front else 0.75)
				Look.ball(up, Vector3(r * 2.0 * thigh, knee * 1.35, r * 2.1), Vector3(0, -knee * 0.22, 0), coat, _o(paw_top))
			var white := paws == "all" or (paws == "one" and front and side > 0)
			if is_cat and not (paws == "one" and white):
				Look.pill(up, r, knee + r * 2.0, Vector3(0, -knee * 0.5, 0), coat, _o())      # its top is buried in the body, so the line runs down its sides only
			elif is_cat:                                      # the family's white paw: the upper leg stops at the knee, so the whole foot shows
				Look.pill(up, r, knee + r, Vector3(0, -knee * 0.5 + r * 0.5, 0), coat, _o({"lift": 0.02 * size, "line_lift": 0.0}))
			else:                                             # a dog's ends at the knee, so no line crosses the paw
				Look.pill(up, r * 0.98, knee + r, Vector3(0, -knee * 0.5 + r * 0.5, 0), coat, _o(paw_top))
			var foot := MeshInstance3D.new()             # a round bar with a flat rounded foot; the pale paw is its lower end
			var into := 0.03 if is_cat else 0.03 + r * 1.3     # how far the lower leg reaches up into the upper one
			var long := hip.y - knee + into
			foot.mesh = _stub_mesh(r, long, 0.0 if is_cat else 1.0)
			var shin: Color = spec.get("shin", coat)
			foot.material_override = Look.flat(shin, _o(paw_top.merged({"colour2": spec["socks"] if white else shin, "sock": float(spec.get("sock", 0.07)) - long})))
			foot.position.y = into
			if is_cat and paws == "one" and white:               # the white paw is a shade bigger than the leg, so it reads as a foot from across a roof
				foot.scale = Vector3(1.18, 1.0, 1.18)
			low.add_child(foot)
			if not is_cat:                                      # two toe lines on the front of the paw
				for z: float in [-0.36, 0.36]:
					Look.box(low, Vector3(0.03, r * 0.62, 0.016), Vector3(r * 1.42, into - long + r * 0.42, z * r), Look.INK, {"flat": true, "line": 0.0, "lift": paw_top["lift"]})
			if paws == "one" and white:                  # the split claw: a dark nick up the front of the white paw
				_claw = Look.box(low, Vector3(0.016, 0.05, 0.02), Vector3(r * 0.97, into + 0.028 - long, 0.0), Look.INK, {"flat": true, "line": 0.0})
				_claw.visible = false
			_legs.append({"paw": spec["socks"] if white else shin, "shin": shin, "sock": float(spec.get("sock", 0.07)) - long, "over": false, "mesh": foot, "upper": up.get_children().filter(func(c: Node) -> bool: return c is MeshInstance3D), "lit": foot.material_override, "up": up, "low": low, "front": front, "side": side, "hip": Vector3(hip.x, hip.y, side * hip_z), "swing": 0.0, "bend": 0.0, "n": _legs.size(),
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
static func _ear_mesh(wide: float, high: float, deep: float, torn := 0.0, slope := 0.0, lean := 0.0, point := 0.7, notch := Vector3.ZERO) -> ArrayMesh:
	return Look.blob(func(d: Vector3) -> Vector3:
		var t := (d.y + 1.0) * 0.5
		var r := Vector2(d.x, d.z)
		if r.length() < 0.0001:
			return Vector3(0, t * high, lean * t)
		r = r.normalized()
		var w := pow(1.0 - t, point) * smoothstep(-0.2, 0.18, t)     # it narrows again at the foot, which is buried in the head
		var across := r.y * wide * 0.5 * w             # the foot drops by `slope` toward one side, and the tip leans by `lean`
		var thick := r.x * deep * 0.5 * w
		var y := t * high - slope * across
		if torn != 0.0:                                 # one V bitten out of one edge (`torn` is that side), past the middle; the tip stays on
			var v := clampf(1.0 - absf(y / high - notch.x) / notch.y, 0.0, 1.0)      # measured in the drawn height, so both arms of the V slope
			if v > 0.0:
				across = torn * minf(across * torn, wide * 0.5 * lerpf(0.75, -notch.z, v))      # only across moves: the cut keeps its shape
				thick *= 1.0 - 0.8 * v                      # pinched through as well, so the side view is broken too
		return Vector3(thick, y, across + lean * t), "ear %s %s %s %s %s %s %s %s" % [wide, high, deep, torn, slope, lean, point, notch], 40, 64)


# A flat rounded flap with the outline of `corners` (in order round it), `thick` through: a folded ear.
static func _flap_mesh(corners: Array, thick: float, key: String) -> ArrayMesh:
	var centre := Vector3.ZERO
	var normal := Vector3.ZERO
	for i in corners.size():
		var a: Vector3 = corners[i]
		centre += a / corners.size()
		normal += a.cross(corners[(i + 1) % corners.size()])
	normal = normal.normalized()
	var u := ((corners[0] as Vector3) - centre).slide(normal).normalized()
	var v := normal.cross(u)
	var flat: Array[Vector2] = []
	for c: Vector3 in corners:
		flat.append(Vector2((c - centre).dot(u), (c - centre).dot(v)))
	return Look.blob(func(d: Vector3) -> Vector3:
		var dir := Vector2(d.x, d.y)
		var len := dir.length()
		if len < 0.0001:
			return centre + normal * d.z * thick * 0.5
		dir /= len
		var sum := 0.0                               # how far the outline is that way: the edges, with their corners rounded off
		for i in flat.size():
			var a := flat[i]
			var e := flat[(i + 1) % flat.size()] - a
			var out := Vector2(e.y, -e.x).normalized()
			if out.dot(a) < 0.0:
				out = -out
			sum += pow(maxf(dir.dot(out), 0.0) / maxf(out.dot(a), 0.001), 9.0)
		var p := dir * pow(sum, -1.0 / 9.0) * pow(len, 0.55)
		return centre + u * p.x + v * p.y + normal * d.z * thick * 0.5, key, 48, 40)


# A point on the torso's side, `at` in shares of its half length and half height.
func _flank(at: Vector2, side: float) -> Vector3:
	var mid: Vector2 = spec["mid"]
	var body: Vector3 = spec["body"]
	var k := lerpf(float(spec.get("waist", 1.0)), float(spec.get("chest", 1.0)), smoothstep(-0.8, 0.6, at.x))
	return Vector3(mid.x + at.x * body.x * 0.5, mid.y + at.y * body.y * 0.5 * k, side * body.z * 0.5 * k * (sqrt(maxf(1.0 - at.length_squared(), 0.0)) + 0.02))


# A drawn ink stroke from `a` to `b`.
func _stroke(parent: Node3D, a: Vector3, b: Vector3, thick: float, lift: float) -> void:
	var d := (b - a).normalized() * thick * 0.4          # the ends overlap, so two strokes make one curve
	Look.bar(parent, a - d, b + d, thick, Look.INK, {"flat": true, "line": 0.0, "lift": lift})


# A point of fur on `parent`, `long` from base to tip, pointing along `angle` in the side view.
func _tuft(parent: Node3D, at: Vector3, angle: float, long: float, colour: Color, extra := {}) -> void:
	var o := _o(extra)
	o["rot"] = Vector3(0, 0, angle - PI * 0.5)
	var c := Look.cone(parent, Vector3(long * 0.95, long, long * 0.7), at, colour, o)
	if parent == _torso:
		_tufts.append([c, at])


# A leg below the knee: a round bar, `long` from its top at the origin down to a flat foot with a rounded edge.
static func _stub_mesh(r: float, long: float, paw := 0.0) -> ArrayMesh:
	return Look.blob(func(d: Vector3) -> Vector3:
		var k := pow(pow(Vector2(d.x, d.z).length(), 3.5) + pow(absf(d.y), 3.5), -1.0 / 3.5)
		var w := paw * smoothstep(-0.25, -0.7, d.y)           # a dog's leg ends in a rounded paw that stands forward
		return Vector3(d.x * k * r * (1.0 + 0.2 * w) + 0.28 * r * w, (d.y * k - 1.0) * long * 0.5, d.z * k * r * (1.0 + 0.14 * w)), "stub %s %s %s" % [r, long, paw], 28, 20)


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
		outer.material_override = Look.flat(spec.get("ear_coat", coat), _o(_top))
		ear.add_child(outer)
		var inner := MeshInstance3D.new()                # the pink inside: a smaller ear that stands a little proud of the front
		inner.mesh = _ear_mesh(0.35 * 0.64 * k, 0.3 * 0.66 * k, 0.2, 0.0, s * 0.7, s * 0.055 * k)
		inner.material_override = Look.flat(Look.EAR, {"line": 0.0, "lift": _top["lift"]})
		inner.position = Vector3(0.03, 0.06 * k, 0.0)
		ear.add_child(inner)
		if s > 0.0 and kind == "tux":                    # his right ear is the one a scar can tear
			_scar_ear = [outer, inner, [outer.mesh, inner.mesh],
				[_ear_mesh(0.35 * k, 0.3 * k, 0.2, s, s * 0.7, s * 0.085 * k, 0.7, Vector3(0.47, 0.3, 0.45)),      # the outer edge; notch is (height, half width, how far past the middle)
					_ear_mesh(0.35 * 0.64 * k, 0.3 * 0.66 * k, 0.2, s, s * 0.7, s * 0.055 * k, 0.7, Vector3(0.41, 0.45, 0.8))]]
		_ears.append(ear)
		for w: float in [0.0, 1.0]:                      # whiskers: thin ink strokes past the cheek, shown only when the cat is big on screen
			var hair := Look.box(_face, Vector3(0.016, 0.016, 0.19), Vector3(0.1, -0.05 - 0.06 * w, s * (hs.z * 0.5 + 0.07)), spec["whisker"], {"flat": true, "line": 0.0, "lift": _top["lift"], "rot": Vector3(-s * (0.1 - 0.28 * w), 0, 0)})
			hair.visibility_range_end = 12.0
			hair.set_meta("side", s)
			_whiskers.append(hair)
	if spec.get("bell", false):                          # a thin collar under the chin and the small bell she rings
		Look.cyl(_head, Vector3(hs.z * 0.62, 0.05, hs.z * 0.62), Vector3(-0.02, -hs.y * 0.5 + 0.012, 0), Look.TEAL, _o(_top))      # coral means danger, nothing else
		Look.ball(_head, Vector3.ONE * 0.1, Vector3(hs.x * 0.2, -hs.y * 0.5 - 0.04, 0), Look.MARIGOLD, _o(_top))
	var eye: Vector3 = spec["eye_at"]
	var er: float = spec["eye_r"]
	for s: float in [-1.0, 1.0]:
		var lid := _node(_face, Vector3.ZERO)
		var c := Vector3(eye.x + 0.04, eye.y, s * (eye.z + 0.01))
		var across := Vector3(0.6, 0.0, -s * 0.8) * maxf(er, 0.08) * 0.95
		Look.bar(lid, c - across, c + across, maxf(er, 0.08) * 0.3, spec["lash"], {"flat": true, "line": 0.0, "lift": float(_top["lift"]) * 1.16})
		lid.visible = false
		_shut.append(lid)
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
	var box: float = spec.get("box", 0.0)                # a short square muzzle built in front of the skull: how far it sticks out
	if box > 0.0:
		r_m = hs.z * 0.29
		tip = Vector3(hs.x * 0.5 + box, -hs.y * 0.04, 0)
	var blots: Array = (spec["head_blots"] as Array).duplicate()
	var mask: float = spec.get("mask", 1.0)
	if pale != coat and not spec.has("box"):             # the muzzle's own colour
		blots.append([sd * (hs.x * 0.5 + sn.x * 0.45) + Vector3(0, -r_m * 0.2, 0), Vector3(sn.x * 0.75 + 0.07, r_m * 0.85 * mask, r_m * mask)])
	_head_mat = Look.flat(coat, _o(_top.merged({"colour2": pale, "colour3": spec["mark"], "blots": blots,
		"face": {"eye_pos": spec["eye_at"], "eye_colour": spec["eye"], "eye_ring": spec["ring"], "nose": Vector2(0.0, -9.0)}})))       # no drawn nose or mouth: a dog has a real jaw
	var head := MeshInstance3D.new()
	head.mesh = mesh
	head.material_override = _head_mat
	_face.add_child(head)
	Look.ball(_face, Vector3(0.42, 0.34, 0.5) * r_m * float(spec.get("nose", 1.0)), tip + (Vector3(-0.012, 0.012, 0) if box > 0.0 else Vector3(0.028, r_m * 0.34, 0)), Look.INK, _o({"lift": float(_top["lift"]) * 1.12, "line_lift": float(_top["lift"]) * 0.3}))      # the nose: a bump on the top corner of the snout, so it shows from the side too

	if box > 0.0:
		var from := hs.x * 0.22
		var centre := Vector3((from + tip.x) * 0.5, -hs.y * 0.17, 0)
		var half := Vector3((tip.x - from) * 0.5, hs.y * 0.23, hs.z * 0.33)
		var muzzle := MeshInstance3D.new()
		muzzle.mesh = Look.blob(func(d: Vector3) -> Vector3:
			return centre + d * half * pow(pow(absf(d.x), 4.0) + pow(absf(d.y), 4.0) + pow(absf(d.z), 4.0), -0.25), "muzzle " + kind)
		muzzle.material_override = Look.flat(pale, _o({"lift": float(_top["lift"]) * 1.06, "line_lift": float(_top["lift"]) * 1.02}))
		_face.add_child(muzzle)
		var x := tip.x + 0.012                       # the parting of the lips: a line down from the nose that forks
		var fork := Vector3(x, tip.y - r_m * 0.3, 0)
		_stroke(_face, Vector3(x, tip.y + r_m * 0.05, 0), fork, r_m * 0.11, float(_top["lift"]) * 1.12)
		for s: float in [-1.0, 1.0]:
			_stroke(_face, fork, Vector3(x - r_m * 0.06, tip.y - r_m * 0.72, s * r_m * 0.42), r_m * 0.11, float(_top["lift"]) * 1.12)
	if spec.get("brow", false):                          # a heavy brow drawn down toward the nose
		var eye: Vector3 = spec["eye_at"]
		var er: float = spec["eye_r"]
		for s: float in [-1.0, 1.0]:
			var inner := Vector3(eye.x + er * 1.1, eye.y + er * 0.55, s * (eye.z - er * 1.05))
			var outer := Vector3(eye.x + er * 0.1, eye.y + er * 1.55, s * (eye.z + er * 1.15))
			_stroke(_face, inner, outer, er * 0.55, float(_top["lift"]) * 1.1)

	# The lower jaw swings down to bark and bite. The pink of the mouth rides on it, inside the head until the jaw opens.
	var jl := sn.x + hs.x * 0.14 + (0.05 if spec.get("underbite", false) else 0.0)
	if box > 0.0:
		jl = tip.x - hs.x * 0.4
	_jaw = _node(_face, sd * (hs.x * 0.36) + Vector3(0, -r_m * 0.55, 0))
	_jaw_rest = atan2(sd.y, sd.x)
	_jaw.rotation.z = _jaw_rest
	Look.ball(_jaw, Vector3(jl * 1.1, r_m * 0.9, r_m * 1.7), Vector3(jl * 0.5, -r_m * 0.1, 0), pale, _o(_top))
	_maw = _node(_jaw, Vector3(0, r_m * 0.3, 0))         # no pink at rest: this shows only when the jaw opens
	var over := float(_top["lift"])
	Look.ball(_maw, Vector3(jl * 0.95, r_m * 1.3, r_m * 1.5), Vector3(jl * 0.55, r_m * 0.2, 0), Look.INK, {"flat": true, "line": 0.0, "lift": over * 1.16})
	Look.ball(_maw, Vector3(jl * 0.6, r_m * 0.55, r_m * 1.1), Vector3(jl * 0.66, -r_m * 0.12, 0), Look.EAR, {"flat": true, "line": 0.0, "lift": over * 1.18})
	for s: float in [-1.0, 1.0]:
		var fang := r_m * (1.6 if box > 0.0 else 1.0)    # the big dog's teeth are twice as plain
		Look.cone(_maw, Vector3(fang * 0.34, fang * 0.55, fang * 0.34), Vector3(jl * 0.88, r_m * 0.55, s * r_m * 0.45), Look.PAPER, {"flat": true, "line": 0.0, "lift": over * 1.2, "rot": Vector3(PI, 0, 0)})
		if box > 0.0:
			Look.cone(_maw, Vector3(fang * 0.3, fang * 0.45, fang * 0.3), Vector3(jl * 0.95, -r_m * 0.2, s * r_m * 0.55), Look.PAPER, {"flat": true, "line": 0.0, "lift": over * 1.2})
	_maw.visible = false
	if true:                                             # a cross over each eye, for a dog knocked flat
		var eye: Vector3 = spec["eye_at"]
		var er := maxf(float(spec["eye_r"]) * 1.15, 0.045)
		_cross = _node(_face, Vector3.ZERO)
		for s: float in [-1.0, 1.0]:
			var c := Vector3(eye.x + 0.03, eye.y, s * (eye.z + 0.01))
			var across := Vector3(0.75, 0.0, -s * 0.66) * er
			var up := Vector3(0, er, 0)
			_stroke(_cross, c - across - up, c + across + up, er * 0.42, over * 1.2)
			_stroke(_cross, c - across + up, c + across - up, er * 0.42, over * 1.2)
		_cross.visible = false
	if spec.get("underbite", false):                     # two teeth that never go away
		var up := float(_top["lift"]) * 1.14
		var mid_lip := Vector3(jl * 1.07, r_m * 0.16, 0)
		for s: float in [-1.0, 1.0]:                     # a frown of a mouth line, with a tooth standing up out of each half
			_stroke(_jaw, mid_lip, Vector3(jl * 0.9, -r_m * 0.14, s * r_m * 0.66), r_m * 0.11, up)
			Look.cone(_jaw, Vector3(0.055, 0.075, 0.055), Vector3(jl * 1.02, r_m * 0.26, s * r_m * 0.4), Look.PAPER, _o({"lift": up * 1.02, "line_lift": up}))
	if spec.get("beard", false):                         # the terrier: a zigzag beard under the jaw and a tuft over each eye
		Look.ball(_jaw, Vector3(jl * 0.85, r_m * 1.15, r_m * 1.9), Vector3(jl * 0.36, -r_m * 0.22, 0), pale, _o(_top))
		for b: Array in [[0.0, 0.3], [0.0, -0.3], [0.3, 0.75], [0.3, -0.75], [0.36, 0.0], [0.68, 0.4], [0.68, -0.4], [0.9, 0.0]]:
			Look.cone(_jaw, Vector3(0.12, 0.13, 0.1), Vector3(jl * float(b[0]) * 0.85, -r_m * 0.68, r_m * float(b[1])), pale, _o(_top.merged({"rot": Vector3(PI - float(b[1]) * 0.4, 0, 0.45 - 0.5 * float(b[0]))})))
		for s: float in [-1.0, 1.0]:
			for b: Array in [[0.44, 0.2, 0.08, -1.0], [0.42, 0.25, 0.21, -0.75], [0.36, 0.25, 0.34, -1.3]]:      # a jagged fringe over each eye
				Look.cone(_face, Vector3(0.085, 0.13, 0.07), Vector3(hs.x * float(b[0]), hs.y * float(b[1]), s * hs.z * float(b[2])), pale, _o(_top.merged({"rot": Vector3(s * 0.35, 0, b[3])})))

	# An ear is: how wide (a share of the head's length), how long (a share of its height), how round its end, where
	# it sits on the head, which way its tip points and which way its broad face looks.
	var e: Array = {
		"drop": [0.66, 0.96, 0.34, Vector3(-0.3, 0.32, 0.48), Vector3(0.05, -1.0, 0.16), Vector3(0.62, 0.1, 0.8)],       # a long flap that hangs past the jaw
		"fold": [0.55, 0.46, 0.6, Vector3(-0.2, 0.38, 0.36), Vector3(0.0, 0.82, 0.57), Vector3(0.85, -0.1, 0.5)],   # a short stand; its tip folds forward and down
		"rose": [0.5, 0.8, 0.45, Vector3(-0.22, 0.32, 0.42), Vector3(-0.9, -0.08, 0.42), Vector3(0.45, 0.45, 0.77)],       # a small ear laid back along the neck
		"flap": [0.55, 0.62, 0.4, Vector3(-0.1, 0.42, 0.42), Vector3(0.15, -0.9, 0.3), Vector3(0.3, 0.2, 0.9)],       # a heavy flap down the side of a big head
		"small": [0.4, 0.42, 0.5, Vector3(-0.08, 0.44, 0.38), Vector3(0.3, -0.5, 0.7), Vector3(0.4, 0.5, 0.75)],      # a small flap that hangs out to the side
	}[spec["ears"]]
	for s: float in [-1.0, 1.0]:
		var side := Vector3(1, 1, s)
		if spec["ears"] == "fold" or spec["ears"] == "rose":      # an ear drawn as one folded shape: its corners in shares of the head
			var corners: Array = spec["flap"]
			var base: Vector3 = ((corners[0] as Vector3).lerp(corners[2], 0.5)) * hs * side
			var holder := _node(_face, base)
			var pts: Array = []
			for c: Vector3 in corners:
				pts.append(c * hs * side - base)
			var one := MeshInstance3D.new()
			one.mesh = _flap_mesh(pts, hs.x * 0.2, "flap %s %s" % [kind, s])
			one.material_override = Look.flat(spec["ear_colour"], _o({"lift": float(_top["lift"]) * 1.1, "line_lift": float(_top["lift"]) * 1.1}))
			holder.add_child(one)
			if spec["ears"] == "fold":                   # the top third folds forward and down: the fold is what says terrier
				var fold_flap := MeshInstance3D.new()
				fold_flap.mesh = _flap_mesh((spec["tip_fold"] as Array).map(func(c: Vector3) -> Vector3: return c * hs * side - base), hs.x * 0.22, "tip fold %s %s" % [kind, s])
				fold_flap.material_override = Look.flat((spec["ear_colour"] as Color).darkened(0.18), _o({"lift": float(_top["lift"]) * 1.2, "line_lift": float(_top["lift"]) * 1.17}))
				holder.add_child(fold_flap)
			if spec["ears"] == "rose":                   # the pink inside of an ear laid back
				var mean := (pts[0] + pts[1] + pts[2] + pts[3]) as Vector3 * 0.25
				var inside := MeshInstance3D.new()
				inside.mesh = _flap_mesh(pts.map(func(p: Vector3) -> Vector3: return mean.lerp(p, 0.55) + Vector3(0.01, 0.0, s * 0.02)), hs.x * 0.3, "inner %s %s" % [kind, s])
				inside.material_override = Look.flat(Look.EAR, {"flat": true, "line": 0.0, "lift": float(_top["lift"]) * 1.14})
				holder.add_child(inside)
			_ears.append(holder)
			continue
		var ear := _node(_face, (e[3] as Vector3) * hs * side)
		var flap := MeshInstance3D.new()
		flap.mesh = _ear_mesh(hs.x * float(e[0]), hs.y * float(e[1]), hs.x * 0.16, 0.0, 0.0, 0.0, e[2])
		var up := ((e[4] as Vector3) * side).normalized()
		var out := (e[5] as Vector3) * side
		out = (out - up * out.dot(up)).normalized()
		flap.basis = Basis(out, up, out.cross(up))       # the ear's tip points along `up`, its broad face looks along `out`
		flap.material_override = Look.flat(spec["ear_colour"], _o({"lift": float(_top["lift"]) * 1.04, "line_lift": float(_top["lift"]) * 1.02}))
		ear.add_child(flap)
		if false:
			var fold := MeshInstance3D.new()
			fold.mesh = _ear_mesh(hs.x * 0.56, hs.y * 0.46, hs.x * 0.16, 0.0, 0.0, 0.0, 0.6)
			var down := (Vector3(0.7, -0.5, 0.52) * side).normalized()
			var face := Vector3(0.55, 0.65, 0.5) * side
			face = (face - down * face.dot(down)).normalized()
			fold.basis = Basis(face, down, face.cross(down))
			fold.position = up * hs.y * 0.34
			fold.material_override = Look.flat(spec["ear_colour"], _o({"lift": float(_top["lift"]) * 1.08, "line_lift": float(_top["lift"]) * 1.06}))
			ear.add_child(fold)
		_ears.append(ear)
	if spec.has("collar"):                               # a ring round the neck: it follows the underside of the head
		var o := Vector3(-hs.x * 0.1, -hs.y * 0.32, 0)
		var last := Vector3.ZERO
		for i in 25:
			var turn := TAU * i / 24.0
			var dir := Vector3(0.93, -0.37, 0.0) * cos(turn) + Vector3(0, 0, 1) * sin(turn)
			var far := 0.0
			while far < 1.0:
				var p := (o + dir * far) / (hs * 0.5)
				if pow(absf(p.x), 2.4) + pow(absf(p.y), 2.4) + pow(absf(p.z), 2.4) >= 1.0:
					break
				far += 0.004
			var next := o + dir * (far + 0.008)
			if i > 0:
				_stroke(_head, last, next, 0.095, float(_top["lift"]) * 1.03)
				Look.bar(_head, last, next, 0.055, spec["collar"], {"flat": true, "line": 0.0, "lift": float(_top["lift"]) * 1.03 + 0.06 * size})
			last = next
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


## The wind-up of a jump: call it at the button press and give the body its jump speed about 3 frames later.
func crouch(seconds := 0.05) -> void:
	_windup = seconds
	feel.bump(-0.25)                                     # the squash spring goes down, and releases into the take-off


func _process(delta: float) -> void:
	if feel == null:
		return
	var f := feel
	if _flash_until > 0 and Time.get_ticks_msec() >= _flash_until:
		_flash_until = 0
		Look.set_all(_turn, "flash", 0.0)
	var eye := get_viewport().get_camera_3d()
	if eye != null and eye.get_frustum().any(func(side: Plane) -> bool: return side.distance_to(global_position) > AWAY):
		_away = true                                     # nobody sees it: posing 34 of them took a third of the frame
		_windup = maxf(_windup - delta, 0.0)
		return
	var pose := "still" if f.state == "still" and f.action == "" else f.pose      # the dead: no breath, no blink, nothing moves
	var dog: bool = not spec["cat"]
	var want: Dictionary = DOG_POSES[pose] if dog and DOG_POSES.has(pose) else POSES.get(pose, {})
	var add: Dictionary = ADDS.get(f.state, {})
	if dog and f.state == "alert":                       # a pointer's freeze: head high, tail up, one paw off the ground
		add = {"head_y": 0.15, "head_x": -0.03, "head_pitch": 0.22, "tail_lift": 0.7}
	var k := 1.0 - exp(-14.0 * delta)
	if _windup > 0.0:
		_windup -= delta
		pose = "crouch"
		want = {"crouch": 0.95, "head_y": -0.06, "f_swing": 0.2, "b_swing": 0.8}      # down on folded hind legs, gathered to spring
		k = 1.0 - exp(-45.0 * delta)                        # there are only about three frames: get down fast
	if _away:                                            # back in view: straight into the pose, not eased from an old one
		_away = false
		k = 1.0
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
	elif pose == "walk":
		_air.position.y += (absf(cos(f.phase * TAU)) - 1.0) * 0.04 * size     # it dips when the legs spread: the step is felt
	elif pose == "brace":
		_air.rotation.z *= 0.3

	# ---- the soft body ----
	_air_blend = move_toward(_air_blend, 1.0 if f.airborne and pose != "brace" else 0.0, delta * 8.0)
	soft.squash = 1.0 if pose == "still" else lerpf(1.0, f.squash, 0.3 if dog else 0.5) if pose == "flat" else f.squash      # a flattened animal stays a mound, not a plank
	soft.air = _air_blend
	soft.bend = f.lean
	soft.arch = f.arch + float(spec.get("arch", 0.0)) + (sin(f.phase * TAU + 1.0) * 0.07 * go if pose == "run" else 0.0)
	if dog:
		soft.arch = float(spec.get("arch", 0.0)) + (sin(f.phase * TAU + 1.0) * 0.07 * go if pose == "run" else 0.0)      # only a cat arches its back
	for fur: Array in _tufts:                            # fur rides on the soft body, so no point of it comes loose
		var rest_at: Vector3 = fur[1]
		var q := soft.at(Vector2(rest_at.x, rest_at.y))
		(fur[0] as Node3D).position = Vector3(q.x, q.y, rest_at.z * soft.move(rest_at.x, rest_at.y).z)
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
		head_at.x += (0.08 if dog else 0.2) * beat
	head_at.x -= (0.2 if dog else 0.1) * rolled          # on its back the head comes in to meet the chest
	if f.action == "yowl" or f.action == "hurt":
		head_at += Vector2(sin(f.clock * 70.0), cos(f.clock * 57.0)) * 0.006
	if f.carry:
		head_at.y += 0.02
	var bite_tip := 0.0
	if dog and f.action == "bite":                       # drawn back and up first, then thrown forward and down
		var wind := 1.0 - smoothstep(0.35, 0.5, t)
		head_at += Vector2(-0.16, 0.13) * wind + Vector2(0.1, -0.05) * (1.0 - wind) * smoothstep(1.0, 0.8, t)
		bite_tip = 0.3 * wind - 0.2 * (1.0 - wind)
	_head.position = Vector3(head_at.x, head_at.y, 0)
	_head.scale = Vector3(thin, fs, thin).lerp(Vector3(fs, thin, thin), _air_blend) * (0.86 if pose == "still" else 1.0)      # slack on the ground, so the body shows behind it
	_head.rotation.z = float(_p["head_pitch"]) + float(spec.get("head_pitch", 0.0)) + (0.18 if f.carry else 0.0) + (0.12 * sin(f.clock * 14.0) if pose == "eat" else 0.0)
	_head.rotation.z += bite_tip
	var cam := get_viewport().get_camera_3d()
	_head.rotation.x = 0.25 * sin(f.clock * 3.0) if f.state == "catnip" else -rolled * PI      # on its back the head stays the right way up
	if pose == "still":                                  # the cheek on the ground, the head tipped over toward whoever looks
		_head.rotation.x = 0.55 if cam == null or (cam.global_position - global_position).dot(_air.global_basis.z) >= 0.0 else -0.55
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
		thick *= float(spec.get("neck_thick", 1.35))
		_neck.visible = rolled < 0.5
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
		open = 0.0 if dog else 0.5 + 0.5 * sin(f.clock * 14.0)      # a dog's nose works the ground with its mouth shut
	_open = lerpf(_open, open, quick)
	_curve = lerpf(_curve, float(look[4]), quick)
	if dog and pose == "hurt":                           # eyes squeezed shut
		_lid = 1.0
		_curve = 0.4
	var shut: bool = not dog and (pose == "still" or f.face == "ko")      # eyes closed as two straight lines: only sleep has arcs
	if shut:
		_lid = 1.0
	if pose == "still":
		_open = 0.0
	var out_cold := dog and pose == "flat"
	if _cross != null:
		_cross.visible = out_cold
		if out_cold:
			_lid = 1.0
	if _head_mat != null:
		for hair in _whiskers:                           # a whisker shows only where it stands clear of the face
			hair.visible = cam == null or (hair.global_basis.z * float(hair.get_meta("side"))).normalized().dot((cam.global_position - hair.global_position).normalized()) < 0.15
		var er: float = float(spec["eye_r"]) * _wide
		_head_mat.set_shader_parameter("lid_top", maxf(_lid, float(spec.get("lid", 0.0))))                    # heavy lids never lift past where the breed carries them
		_head_mat.set_shader_parameter("lid_slant", (_slant if _slant < 0.0 else maxf(_slant, float(spec.get("slant", 0.0)))) * 0.9)
		_head_mat.set_shader_parameter("pupil", Vector2(0.5, 0.68) * lerpf(0.5, 1.0, _pupil))
		_head_mat.set_shader_parameter("mouth", _open)
		_head_mat.set_shader_parameter("arc", 0.0 if shut else -1.0 if _curve < -0.01 else 1.0)      # 0 draws no arc
		if dog:                                          # a shut eye is a line thick enough to read
			_head_mat.set_shader_parameter("eye_ring", maxf(float(spec["ring"]), 0.016) if _lid > 0.9 else float(spec["ring"]))
		_head_mat.set_shader_parameter("arc_colour", spec["coat"] if out_cold else (spec["eye"] if f.face == "catnip" and spec["cat"] else spec["lash"]))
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
			var narrow := clampf(room / (er + float(spec["ring"])), 0.0, 1.0)
			_head_mat.set_shader_parameter("eye_narrow", narrow if narrow > 0.62 else 0.0)      # a sliver of an eye on the nose bridge reads as a fault
		for i in _shut.size():
			var z := -1.0 if i == 0 else 1.0
			_shut[i].visible = shut and (cam == null or z * (cam.global_position - _face.global_position).dot(_face.global_basis.z) > -0.3)
	if _jaw != null:
		_jaw.rotation.z = _jaw_rest - float(spec.get("gape", 0.75)) * _open
		_maw.visible = _open > 0.12
		_maw.scale.y = clampf(_open, 0.12, 1.0)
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
	if _tail_shown.is_empty():
		_tail_shown.assign(f.tail)
	for i in 5:
		_tail_shown[i] = lerpf(_tail_shown[i], f.tail[i], 1.0 - exp(-18.0 * delta))
	_tail[0].rotation = Vector3(0, float(_p["tail_yaw"]), PI - _tail_shown[0] - float(_p["tail_lift"]) + tilt)
	for i in range(1, 5):
		_tail[i].rotation = Vector3(0, float(_p["tail_curl"]), -_tail_shown[i])

	if pose == "still":                                  # the tail lies straight out behind, flat on the ground
		_tail[0].rotation = Vector3(0, 0, PI + 0.15)      # it drops from the rump and lies slack along the ground
		for i in range(1, 5):
			_tail[i].rotation = Vector3(0, 0.05, -0.04)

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
		up.scale.y = lerpf(squashed, 1.0, maxf(_air_blend, clampf(float(_p["lie" if dog else "splay"]), 0.0, 1.0)))
		if not dog:                                                     # sat or lying, a cat's leg rests on the ground, not in it
			up.position.y = maxf(up.position.y, float(spec["leg_r"]) * maxf(float(_p["sit"]), float(_p["lie"])))
		if dog:
			up.position.y = maxf(up.position.y, float(spec["leg_r"]) * 0.9 * float(_p["lie"]))      # a lying leg rests on the ground, not in it
			up.scale.y *= 1.0 + 0.45 * maxf(float(_p["lie"]), rolled)      # stretched out, or in the air, a leg shows its whole length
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
				cycle = sin(a) * (0.95 * go if pose == "run" else 0.45 + 0.35 * go)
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
					cycle = lerpf(-0.9, 2.3, smoothstep(0.15, 0.55, t)) * smoothstep(1.0, 0.8, t)
					lift = -0.3 * beat
			"bat":
				if front and side > 0:                                   # the paw slaps sideways, low and out
					cycle = 1.15 * beat
					splay = 0.8 * smoothstep(0.1, 0.5, t) * smoothstep(1.0, 0.75, t)
		var stance: Array = spec.get("stance_f" if front else "stance_b", [0.0, 0.0])      # a long-legged dog stands on bent legs
		var bent := 1.0 - float(_p["lie"])
		cycle += float(stance[0]) * bent
		lift += float(stance[1]) * bent
		if dog and pose == "stand" and not front and spec.has("stance_b"):
			cycle += 0.24 * side * bent                              # one hind leg forward, one back: a long-legged dog must not read as three-legged
		if dog and f.state == "alert" and front and side > 0:      # the lifted paw
			cycle = 0.55
			lift = -1.6
		if front:
			splay += float(spec.get("bow", 0.0))
		if scar == "limp" and front and side < 0 and not f.airborne:     # the hurt paw is held off the ground and takes short steps
			cycle = cycle * 0.4 + 0.2
			lift = minf(lift, -0.55)
		if not dog and front:                            # a chibi leg is a stub: striking and pouncing paws reach out past the big head
			var reach := beat if side > 0 and (pose == "claw" or pose == "bat") else (1.0 if pose == "pounce" else 0.0)
			up.scale.y *= 1.0 + 0.12 / hip.y * reach          # a stub gains most; a long leg needs less
			up.position.y += 0.05 * reach                     # it strikes from the chest, not from under it
		up.rotation = Vector3(-side * splay, 0, float(leg["swing"]) + cycle)
		if pose == "still":                              # on its side: all four legs lie out the same way, toward whoever looks
			var toward := 1.0 if cam == null or (cam.global_position - global_position).dot(_air.global_basis.z) >= 0.0 else -1.0
			var far := float(side) != toward
			up.rotation = Vector3(-toward * 0.25, 0, (1.0 if front else -1.0) * (2.05 if far else 1.45))      # four stiff legs, the far two a little raised so each is counted
			up.scale.y *= 2.6 if front else 2.2          # stretched right out, the front paws past the chin
			up.position += Vector3(0.52 if front else -0.02, 0.0, 0.0)
			up.position.y = float(spec["leg_r"]) * (3.2 if far else 1.0)
			low.rotation.z = 0.0
		else:
			low.rotation.z = float(leg["bend"]) + lift
		if not dog and (pose == "still" and not front) != bool(leg["over"]):      # lying on its side, the hind legs lie over the body, each with its own line
			leg["over"] = not bool(leg["over"])
			var o := _o({"lift": float(_top["lift"]) * 1.2, "line_lift": float(_top["lift"]) * 1.15} if leg["over"] else {})
			(leg["mesh"] as MeshInstance3D).material_override = Look.flat(leg["shin"], o.merged({"colour2": leg["paw"], "sock": leg["sock"]})) if leg["over"] else leg["lit"]
			for m: MeshInstance3D in leg["upper"]:
				m.material_override = Look.flat(spec["coat"], o)

	if not spec["cat"] and cam != null:                  # the far pair of legs is a darker shape, as on the sheet
		var to := (cam.global_position - global_position).normalized()
		for leg in _legs:
			var far: bool = to.dot(_air.global_basis.z.normalized() * float(leg["side"])) < -0.35
			for m: MeshInstance3D in [leg["mesh"]] + (leg["upper"] as Array):
				if far != m.has_meta("far"):
					var was: Material = m.material_override
					if not m.has_meta("other"):
						var dim: Color = (spec["coat"] as Color).darkened(0.24)
						m.set_meta("other", Look.flat(dim, _o({"colour2": dim, "lift": 0.05 * size, "line_lift": 0.0})))
					m.material_override = m.get_meta("other")
					m.set_meta("other", was)
					if far:
						m.set_meta("far", true)
					else:
						m.remove_meta("far")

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
