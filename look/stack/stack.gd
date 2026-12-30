extends MeshInstance3D
## A sprite stack: one thing drawn as a pile of horizontal slices, made in code from a short list of solids.
##
##   const Stack := preload("res://look/stack/stack.gd")
##   var crate := Stack.make("crate")        # see KINDS for the names, Stack.use("crate") for what the player does with it
##   visual.add_child(crate)                 # hang it under the visual node of a body, never under the collider
##   crate.heading = atan2(v.x, v.z)         # turn it: the foot follows at once, the top lags and swings past
##   crate.nudge(1.0, cat.global_position)   # something hit it from there: it rocks away and wobbles
##   crate.squash(0.3)                       # a landing: 30 percent shorter and wider on the first swing, then it settles
##
## The pile leans against its own acceleration by itself: it watches where its parent carries it.
## It writes nothing back: it turns only its own node to its heading, and the body and collider are never touched.
## A thing faces +Z at heading 0. One mesh, one draw, one shared material for each kind.
##
## A loose thing is a rigid body with the stack as its look (the project has to run Jolt, as the jam repository does):
##   var tin := Stack.body("tin")            # a RigidBody3D on layer 4, loose things, with colliders made from the kind's solids
##   tin.struck.connect(clatter)             # it hit something at that speed: the noise, the dust, the hurt (see loose.gd)
##   Stack.ground_mask = 1                   # once: every pile then looks down for the town's ground and lays its shade there
##
## The outline is the animals' line: 2.5 pixels on a 720 pixel tall screen, the same rule as look/shaders/hull_core.gdshaderinc.
## Check it with selftest.gd; draw the pictures with shots.gd. Both say how at their top.
##
## shortcut: the camera has to stay outside a pile's box, or the pile is not drawn right; upgrade if a close-up ever goes inside a thing.
## shortcut: a pile is one stiff shape that leans, twists and squashes whole. A pose that moves a limb is another baked kind
## (0.4 s and up to 6 MB for Tux); upgrade to blending two baked kinds if a stack ever has to act.

const Spring := preload("res://look/anim/spring.gd")
const SHADER := preload("res://look/stack/stack.gdshader")

# The palette: this file's own copy of the values in features/look/design.md.
const INK := Color("151a30")
const CREAM := Color("fff3d9")
const MARIGOLD := Color("ffc21a")
const TEAL := Color("18b5a4")
const CORAL := Color("ff5a5f")
const SAND := Color("ecdcb9")
const STONE := Color("c8ced6")
const BRICK := Color("d9765a")
const WOOD := Color("c99a5b")
const WOOD_DARK := Color("a87a44")
const LEAF := Color("63c06e")
const METAL := Color("7d86a0")
const FISH := Color("b9c4d6")
const COAT := Color("363b53")
const EAR := Color("fa9189")
const ENAMEL := Color("f7f1e3")
const IRON := Color("4a5173")
const FISH_DARK := Color("7d8aa6")

const Loose := preload("res://look/stack/loose.gd")
const FAR := 0.12          # distances in the slices are kept up to this far from a surface, in metres
const MARGIN := 0.092      # empty space round the solid, so the ink line and the blend have room
const ADD := 0
const CUT := 1
const PAINT := 2

## Every kind of thing. "use" is what the player does with it. "pal" is its flat colours, at most 8, and a solid's
## "col" is an index into it. "feel" is [swings a second, how soon it settles from 0 never to 1 at once].
## "fixed" true is a thing set in the ground, like the lamp: it never leans, twists or squashes.
## "vox" asks for finer slices than the rule gives. "lid" lightens the faces that look up. "hung" true holds the top and lets the foot swing. "weight" is the number
## the design gives it (Tux's Push has to reach it) and sets its mass as a loose body; "bounce" is how lively it lands;
## "balance" is where its weight sits as a share of its height, for a thing that is heavy at the foot.
## Solids are stamped in order, so a later one paints over an earlier one; edge lines go on last.
static var KINDS := {
	"crate": {
		"use": "Tux jumps onto it as a step of one tile; the big tomcat bats it and it rolls into a line of dogs for 4.",
		"pal": [WOOD, WOOD_DARK, INK, CREAM], "feel": [5.5, 0.45], "lid": 0.4, "weight": 4.0, "bounce": 0.15,
		"solids": [
			slab(0, 0.0, 1.0, 0.45, 0.45, {"corner": 0.03, "line": 2}),       # one tile high, as the town's step
			slab(1, 0.14, 0.86, 0.32, 0.6, {"op": PAINT, "corner": 0.02}),
			slab(1, 0.14, 0.86, 0.6, 0.32, {"op": PAINT, "corner": 0.02}),
			slab(3, 0.92, 1.1, 0.6, 0.6, {"op": PAINT}),                              # the town's cream rim: a cat can stand here
			slab(1, 0.6, 1.1, 0.32, 0.32, {"op": PAINT, "corner": 0.02}),
		],
	},
	"pot": {
		"use": "Tux bats it off a ledge; it falls on the dog below for the height it fell and the noise calls other dogs.",
		"pal": [BRICK, LEAF, EAR, INK], "feel": [4.0, 0.3], "lid": 0.0, "weight": 2.0, "bounce": 0.25, "balance": 0.3,
		"solids": [
			slab(0, 0.0, 0.42, 0.19, 0.19, {"oval": true, "top": 1.45}),
			slab(0, 0.34, 0.48, 0.31, 0.31, {"oval": true, "edge": 0.04}),
			slab(3, 0.265, 0.34, 0.3, 0.3, {"op": PAINT, "oval": true, "edge": 0.0}),
			ball(1, Vector3(-0.13, 0.6, 0.0), Vector3(0.22, 0.2, 0.22)),
			ball(1, Vector3(0.14, 0.62, -0.03), Vector3(0.22, 0.21, 0.22)),
			ball(1, Vector3(0.0, 0.7, 0.09), Vector3(0.21, 0.2, 0.21)),
			ball(2, Vector3(-0.22, 0.74, 0.11), Vector3(0.075, 0.075, 0.075), PAINT),   # flowers: flat spots of colour
			ball(2, Vector3(0.23, 0.78, 0.03), Vector3(0.075, 0.075, 0.075), PAINT),
			ball(2, Vector3(0.01, 0.9, 0.13), Vector3(0.075, 0.075, 0.075), PAINT),
			ball(2, Vector3(-0.1, 0.82, -0.1), Vector3(0.07, 0.07, 0.07), PAINT),
			ball(2, Vector3(0.1, 0.62, 0.27), Vector3(0.07, 0.07, 0.07), PAINT),
			ball(2, Vector3(-0.2, 0.55, 0.19), Vector3(0.065, 0.065, 0.065), PAINT),
		],
	},
	"barrel": {
		"use": "The big tomcat, or Tux with a Push of 4, bats it; it rolls along the ground and hits every dog in a line of 5 tiles for 4.",
		"pal": [WOOD, METAL, WOOD_DARK, INK, CREAM], "feel": [4.5, 0.4], "lid": 0.4, "weight": 4.0, "bounce": 0.2,
		"solids": [
			slab(0, 0.0, 1.0, 0.34, 0.34, {"oval": true, "bulge": 0.2, "edge": 0.045, "line": 3}),
			slab(2, 0.93, 1.2, 0.245, 0.245, {"op": CUT, "oval": true}),
			slab(1, 0.17, 0.26, 0.6, 0.6, {"op": PAINT}),
			slab(1, 0.74, 0.83, 0.6, 0.6, {"op": PAINT}),
			slab(4, 0.945, 1.1, 0.6, 0.6, {"op": PAINT}),                             # the cream rim round its hollow lid
		],
	},
	"washer": {
		"weight": 6.0,         # ours, not the design's: it stands in a home and must not fly off when a cat lands on it
		"use": "A machine: Tux paws it on, it rattles, and the noise pulls dogs to it and off his way. It stands in the laundromat that is home.",
		"pal": [ENAMEL, INK, TEAL, STONE, LEAF, CREAM], "feel": [7.0, 0.22], "lid": 0.0,
		"solids": [
			slab(0, 0.0, 1.0, 0.45, 0.42, {"corner": 0.05, "line": 1}),
			slab(3, 0.8, 0.93, 0.6, 0.6, {"op": PAINT}),
			slab(5, 0.94, 1.1, 0.6, 0.6, {"op": PAINT}),                              # the cream rim, round a white lid
			slab(0, 0.94, 1.1, 0.32, 0.29, {"op": PAINT}),
			ball(1, Vector3(0, 0.42, 0.405), Vector3(0.29, 0.29, 0.07)),
			ball(2, Vector3(0, 0.42, 0.45), Vector3(0.2, 0.2, 0.12), PAINT),
			ball(0, Vector3(-0.06, 0.48, 0.5), Vector3(0.06, 0.045, 0.1), PAINT),
			ball(4, Vector3(-0.27, 0.865, 0.42), Vector3(0.045, 0.045, 0.06), PAINT),
			ball(1, Vector3(-0.13, 0.865, 0.42), Vector3(0.045, 0.045, 0.06), PAINT),
			slab(1, 0.84, 0.89, 0.13, 0.05, {"op": PAINT, "x": 0.2, "z": 0.42}),
			slab(1, 0.1, 0.72, 0.37, 0.05, {"op": PAINT, "z": -0.42}),                  # the back: a panel with a line round it,
			slab(3, 0.14, 0.68, 0.33, 0.06, {"op": PAINT, "z": -0.42}),
			slab(1, 0.56, 0.6, 0.13, 0.07, {"op": PAINT, "x": -0.13, "z": -0.42}),      # a vent of three slots,
			slab(1, 0.47, 0.51, 0.13, 0.07, {"op": PAINT, "x": -0.13, "z": -0.42}),
			slab(1, 0.38, 0.42, 0.13, 0.07, {"op": PAINT, "x": -0.13, "z": -0.42}),
			pill(2, Vector3(0.12, 0.3, -0.4), Vector3(0.12, 0.05, -0.52), 0.045, 0.045),            # and two hoses
			pill(3, Vector3(0.26, 0.3, -0.4), Vector3(0.26, 0.05, -0.52), 0.045, 0.045),
		],
	},
	"lamp": {
		"use": "A dog standing under its hood cannot be pounced on from above; the player has to draw it out first.",
		"pal": [IRON, CREAM, INK], "feel": [1.6, 0.12], "lid": 0.0, "fixed": true,
		"solids": [
			slab(0, 0.0, 0.24, 0.14, 0.14, {"oval": true, "top": 0.6}),
			pill(0, Vector3(0, 0.1, 0), Vector3(0, 2.7, 0), 0.06, 0.05),
			pill(0, Vector3(0, 2.7, 0), Vector3(0.24, 2.96, 0), 0.05, 0.045),
			pill(0, Vector3(0.24, 2.96, 0), Vector3(0.5, 2.86, 0), 0.045, 0.045),
			slab(1, 2.36, 2.66, 0.11, 0.11, {"x": 0.5, "oval": true, "top": 1.4, "edge": 0.02}),
			slab(0, 2.3, 2.38, 0.1, 0.1, {"x": 0.5, "oval": true, "edge": 0.02}),
			slab(0, 2.62, 2.86, 0.23, 0.23, {"x": 0.5, "oval": true, "top": 0.3, "edge": 0.02}),
		],
	},
	"boat": {
		"weight": 8.0,         # ours too: a hull a cat hides in stays where it lies
		"use": "Hollow: Tux lies low inside the hull and a dog walking past does not see him; pulled up on the quay it is also a step.",
		"pal": [WOOD, TEAL, WOOD_DARK, INK], "feel": [1.3, 0.2], "lid": 0.3,
		"solids": [
			slab(0, 0.0, 0.5, 0.33, 0.95, {"oval": true, "top": 1.35, "edge": 0.05}),
			slab(1, 0.33, 0.7, 0.8, 1.6, {"op": PAINT}),
			slab(2, 0.14, 0.7, 0.3, 0.88, {"op": CUT, "oval": true, "top": 1.5}),
			slab(0, 0.3, 0.37, 0.37, 0.11, {"z": -0.1, "edge": 0.02}),
		],
	},
	"bell": {
		"use": "The grey cat rings it: one standing dog within 6 tiles follows her for two moves and bites nobody. The large one in the tower rings when a step of the day's light is spent.",
		"pal": [TEAL, INK, TEAL.darkened(0.22)], "feel": [1.5, 0.07], "lid": 0.0, "hung": true,
		"solids": [
			ball(1, Vector3(0, 0.07, 0), Vector3(0.07, 0.07, 0.07)),
			slab(0, 0.08, 0.46, 0.23, 0.23, {"oval": true, "top": 0.4, "bulge": 0.16, "edge": 0.04}),
			slab(0, 0.06, 0.15, 0.26, 0.26, {"oval": true, "edge": 0.04}),
			ball(0, Vector3(0, 0.49, 0), Vector3(0.065, 0.065, 0.065)),
			slab(2, 0.15, 0.2, 0.4, 0.4, {"op": PAINT}),
		],
	},
	"fish": {
		"use": "Score and bait: Tux carries it and drops it, and a dog that sees it eats for 4 seconds and looks at nothing else. Put down in front of the big tomcat, it wins him.",
		"pal": [FISH, FISH_DARK, INK, CREAM], "feel": [5.0, 0.2], "lid": 0.0,
		"solids": _fish(1.0),
	},
	"big_fish": {
		"use": "The day's goal: Tux takes it from the leader and carries it home; with it he is slow, jumps lower and has no moves.",
		"pal": [FISH, FISH_DARK, INK, CREAM, MARIGOLD], "feel": [3.5, 0.2], "lid": 0.0,
		"solids": _big_fish(),
	},
	"tin": {
		"use": "Loose, weight 1: Tux bats it off a ledge and the clatter turns the dogs' heads. The tin at home shows how much food the month has left.",
		"pal": [STONE, CREAM, INK, TEAL], "feel": [6.0, 0.3], "lid": 0.35, "weight": 1.0, "bounce": 0.5,
		"solids": [
			slab(0, 0.0, 0.24, 0.12, 0.12, {"oval": true, "edge": 0.02, "line": 2}),
			slab(1, 0.05, 0.19, 0.3, 0.3, {"op": PAINT}),
			ball(3, Vector3(0, 0.12, 0.12), Vector3(0.06, 0.035, 0.06), PAINT),
		],
	},
	"tux": {
		"use": "The player is him. This is Tux built as a stack, to set beside the animal in look/animals: it turns, twists and squashes whole, and it has no legs that walk.",
		"pal": [COAT, CREAM, MARIGOLD, INK, EAR, TEAL], "feel": [3.2, 0.3], "lid": 0.0, "vox": 0.016,
		"solids": [
			pill(0, Vector3(0, 0.3, -0.3), Vector3(0, 0.32, 0.0), 0.2, 0.19),                   # the body
			pill(0, Vector3(-0.12, 0.2, 0.06), Vector3(-0.12, 0.075, 0.07), 0.075, 0.07),       # four stubs of legs
			pill(0, Vector3(0.12, 0.2, 0.06), Vector3(0.12, 0.075, 0.07), 0.075, 0.07),
			pill(0, Vector3(-0.13, 0.2, -0.3), Vector3(-0.13, 0.08, -0.3), 0.08, 0.075),
			pill(0, Vector3(0.13, 0.2, -0.3), Vector3(0.13, 0.08, -0.3), 0.08, 0.075),
			pill(0, Vector3(0, 0.36, -0.44), Vector3(0, 0.66, -0.6), 0.075, 0.065),             # the tail
			ball(0, Vector3(0, 0.57, 0.2), Vector3(0.34, 0.27, 0.29)),                          # the head: half his height
			pill(0, Vector3(-0.31, 0.7, 0.16), Vector3(-0.255, 0.96, 0.15), 0.06, 0.04),        # the ears: two edges that
			pill(0, Vector3(-0.1, 0.76, 0.16), Vector3(-0.255, 0.96, 0.15), 0.06, 0.04),        # meet in a point,
			ball(0, Vector3(-0.21, 0.79, 0.16), Vector3(0.1, 0.12, 0.06)),                      # and the ear between them
			pill(0, Vector3(0.31, 0.7, 0.16), Vector3(0.255, 0.96, 0.15), 0.06, 0.04),
			pill(0, Vector3(0.1, 0.76, 0.16), Vector3(0.255, 0.96, 0.15), 0.06, 0.04),
			ball(0, Vector3(0.21, 0.79, 0.16), Vector3(0.1, 0.12, 0.06)),
			ball(5, Vector3(0, 0.6, 0.0), Vector3(0.38, 0.3, 0.2), PAINT),                      # the teal crescent on the back
			ball(0, Vector3(0, 0.575, -0.032), Vector3(0.38, 0.3, 0.2), PAINT),                 # of his head,
			ball(5, Vector3(0, 0.36, -0.25), Vector3(0.24, 0.2, 0.22), PAINT),                  # and the one on his back
			ball(0, Vector3(0, 0.335, -0.28), Vector3(0.24, 0.2, 0.22), PAINT),
			ball(1, Vector3(0, 0.33, 0.2), Vector3(0.13, 0.15, 0.1), PAINT),                    # the cream chest
			ball(1, Vector3(0, 0.455, 0.47), Vector3(0.13, 0.085, 0.1), PAINT),                 # and muzzle
			ball(4, Vector3(0, 0.5, 0.5), Vector3(0.04, 0.03, 0.04), PAINT),                    # the nose
			ball(3, Vector3(-0.145, 0.6, 0.45), Vector3(0.115, 0.12, 0.1), PAINT),              # the eyes: an ink ring,
			ball(3, Vector3(0.145, 0.6, 0.45), Vector3(0.115, 0.12, 0.1), PAINT),
			ball(2, Vector3(-0.145, 0.6, 0.46), Vector3(0.092, 0.097, 0.1), PAINT),             # a marigold disc
			ball(2, Vector3(0.145, 0.6, 0.46), Vector3(0.092, 0.097, 0.1), PAINT),
			ball(3, Vector3(-0.14, 0.6, 0.48), Vector3(0.052, 0.07, 0.1), PAINT),               # and a tall pupil
			ball(3, Vector3(0.14, 0.6, 0.48), Vector3(0.052, 0.07, 0.1), PAINT),
			ball(4, Vector3(-0.215, 0.8, 0.22), Vector3(0.065, 0.1, 0.035), PAINT),             # the pink inside the ears
			ball(4, Vector3(0.215, 0.8, 0.22), Vector3(0.065, 0.1, 0.035), PAINT),
			ball(1, Vector3(0.12, 0.05, 0.08), Vector3(0.1, 0.08, 0.1), PAINT),                 # the one cream paw
			ball(1, Vector3(0, 0.69, -0.615), Vector3(0.088, 0.088, 0.088)),                    # and the cream tip of the tail
		],
	},
}

static var _made := {}          # kind -> {"mesh": ArrayMesh, "mat": ShaderMaterial, "tall": float, ...}

var kind := ""
var tall := 1.0
## Where the thing faces, in radians about Y. 0 faces +Z.
var heading := 0.0: set = _set_heading

## 1 turns the whole pile paper white, for the frame a hit lands.
var flash := 0.0
## True for a thing that hangs, like the bell: its top is held and its foot swings.
var hung := false

## How much the pile gives to being moved: 1 for a look carried by an animal or by code, less for the look of a
## rigid body, whose collider does not give at all.
var limber := 1.0

var _shade: MeshInstance3D      # the one clean ellipse on the ground under the pile
var _half := Vector3.ONE        # half the pile's size
var _mid := Vector3.ZERO        # its middle, in its own space
var _foot_half := Vector3.ONE   # the same for the part that stands on the ground
var _foot_mid := Vector3.ZERO
var _ground := 0.0              # the height of the ground under it
var _lean_x: Spring
var _lean_z: Spring
var _bend_x: Spring
var _bend_z: Spring
var _top: Spring                # the turn of the top slice
var _squash: Spring             # 0 at rest; -0.3 is 30 percent shorter
var _lean := Vector2.ZERO        # how far the free end has swung, kept inside the drawn box
var _bend := Vector2.ZERO        # the second swing: the middle bulging while the end stays
var _foot := 0.0                # the turn of the foot slice
var _aim := 0.0                 # the heading, not wrapped, so a full turn does not unwind
var _last := Vector3.ZERO
var _vel := Vector3.ZERO
var _acc := Vector3.ZERO
var _seen := false


# ---------- the solids a thing is made of ----------

## A slab: a box or an oval column between two heights. Options: "x" "z" where its centre is, "oval" true for an
## ellipse, "corner" the rounding of a box's upright corners, "top" its width at the top as a share of its width at the
## bottom, "bulge" extra width at half height, "edge" the rounding of all its edges, "op" ADD, CUT or PAINT,
## "line" a colour to draw along its top and bottom rims and, on a box, its upright corners.
static func slab(col: int, y0: float, y1: float, rx: float, rz: float, o := {}) -> Dictionary:
	var d := {"form": 0, "col": col, "y0": y0, "y1": y1, "rx": rx, "rz": rz, "op": ADD}
	d.merge(o, true)
	return d


## A ball: an ellipsoid with a centre and three radii.
static func ball(col: int, at: Vector3, r: Vector3, op := ADD) -> Dictionary:
	return {"form": 1, "col": col, "at": at, "r": r, "op": op}


## A pill: a round bar from a to b, as thick as ra at a and rb at b.
static func pill(col: int, a: Vector3, b: Vector3, ra: float, rb: float, op := ADD) -> Dictionary:
	return {"form": 2, "col": col, "a": a, "b": b, "ra": ra, "rb": rb, "op": op}


## A fish lying on its side with its head toward +Z, `k` times the small fish's size.
## Its back is the -X edge and its belly the +X edge, painted from above because that is the side the camera sees.
static func _fish(k: float) -> Array:
	return [
		slab(0, 0.0, 0.08 * k, 0.1 * k, 0.21 * k, {"z": 0.03 * k, "oval": true, "edge": 0.034 * k}),
		pill(0, Vector3(0, 0.04, -0.13) * k, Vector3(0.085, 0.04, -0.27) * k, 0.04 * k, 0.032 * k),
		pill(0, Vector3(0, 0.04, -0.13) * k, Vector3(-0.085, 0.04, -0.27) * k, 0.04 * k, 0.032 * k),
		ball(1, Vector3(-0.2, 0.04, 0.0) * k, Vector3(0.15, 0.3, 0.3) * k, PAINT),
		ball(3, Vector3(0.19, 0.04, 0.03) * k, Vector3(0.15, 0.3, 0.26) * k, PAINT),
		ball(2, Vector3(-0.005, 0.08, 0.15) * k, Vector3(0.028, 0.06, 0.028) * k, PAINT),
	]


## The big fish, the prize of every day: a plump fish on its side with its head toward +Z, its back along -X and
## its belly along +X. Marigold is its colour alone; no other thing in the kit carries it.
static func _big_fish() -> Array:
	return [
		ball(0, Vector3(0, 0.14, 0.1), Vector3(0.25, 0.14, 0.42)),                          # the body
		pill(0, Vector3(0, 0.13, 0.36), Vector3(0.015, 0.11, 0.53), 0.14, 0.075),           # the snout
		pill(0, Vector3(0, 0.12, -0.2), Vector3(0, 0.09, -0.43), 0.12, 0.06),               # the stalk of the tail
		ball(1, Vector3(-0.31, 0.14, 0.0), Vector3(0.2, 0.5, 0.8), PAINT),                  # the dark back
		ball(3, Vector3(0.31, 0.14, 0.1), Vector3(0.2, 0.5, 0.6), PAINT),                   # the cream belly
		ball(2, Vector3(0, 0.14, 0.44), Vector3(0.3, 0.5, 0.215), PAINT),                   # the gill line, and inside it
		ball(0, Vector3(0, 0.14, 0.45), Vector3(0.3, 0.5, 0.185), PAINT),                   # the head in one colour
		ball(4, Vector3(-0.02, 0.24, 0.42), Vector3(0.1, 0.2, 0.1), PAINT),                 # the eye: a marigold disc
		ball(2, Vector3(-0.02, 0.24, 0.425), Vector3(0.06, 0.2, 0.06), PAINT),              # and a big pupil, as the cats have
		ball(4, Vector3(0, 0.07, -0.55), Vector3(0.29, 0.07, 0.15)),                        # the tail: a crescent,
		ball(4, Vector3(0, 0.07, -0.74), Vector3(0.17, 0.3, 0.15), CUT),                    # cut out of an oval
		ball(4, Vector3(-0.21, 0.06, -0.02), Vector3(0.11, 0.06, 0.25)),                    # the fin along its back
		ball(4, Vector3(0.22, 0.05, -0.04), Vector3(0.08, 0.05, 0.1)),                      # and the one under its belly
	]


static func _bounds(s: Dictionary) -> AABB:
	match int(s["form"]):
		0:
			var k: float = maxf(maxf(1.0, float(s.get("top", 1.0))), 1.0 + float(s.get("bulge", 0.0)))
			var rx: float = float(s["rx"]) * k
			var rz: float = float(s["rz"]) * k
			return AABB(Vector3(float(s.get("x", 0.0)) - rx, s["y0"], float(s.get("z", 0.0)) - rz), Vector3(rx * 2.0, float(s["y1"]) - float(s["y0"]), rz * 2.0))
		1:
			var r: Vector3 = s["r"]
			return AABB((s["at"] as Vector3) - r, r * 2.0)
		_:
			var a: Vector3 = s["a"]
			var b: Vector3 = s["b"]
			var ra: float = s["ra"]
			var rb: float = s["rb"]
			return AABB(a - Vector3.ONE * ra, Vector3.ONE * ra * 2.0).merge(AABB(b - Vector3.ONE * rb, Vector3.ONE * rb * 2.0))


# ---------- baking the slices ----------

## Fills one slice: for every texel, the distance to the solid and to each painted colour.
static func _bake_slice(iy: int, c: Dictionary) -> void:
	var nx: int = c["nx"]
	var nz: int = c["nz"]
	var vox: float = c["vox"]
	var lo: Vector3 = c["lo"]
	var np: int = c["paints"]
	var line_r: float = c["line"]
	var y := lo.y + (iy + 0.5) * vox
	var nc := np + 1                # colours, with the base colour 0
	var solid := PackedFloat32Array()
	solid.resize(nx * nz)
	solid.fill(FAR)
	var near := PackedFloat32Array()    # for every texel and colour, how near that colour is
	near.resize(nx * nz * nc)
	near.fill(FAR)
	var solids: Array = c["solids"]
	for n in solids.size() * 2:         # every solid first, then the edge lines of those that have them, over all paint
		var s: Dictionary = solids[n % solids.size()]
		var lines := n >= solids.size()
		if lines and not s.has("line"):
			continue
		var box: AABB = s["box"]
		if y < box.position.y or y > box.end.y:
			continue
		var x0 := maxi(0, floori((box.position.x - lo.x) / vox))
		var x1 := mini(nx, ceili((box.end.x - lo.x) / vox))
		var z0 := maxi(0, floori((box.position.z - lo.z) / vox))
		var z1 := mini(nz, ceili((box.end.z - lo.z) / vox))
		var form: int = s["form"]
		var op: int = s["op"]
		var col: int = s["col"]
		# what a slab needs at this height
		var cx := 0.0
		var cz := 0.0
		var hx := 0.0
		var hz := 0.0
		var cr := 0.0
		var e := 0.0
		var dy := 0.0
		var flat := 1.0
		var oval := false
		var line := -1
		var top_y := 0.0
		var foot_y := 0.0
		# a ball
		var at := Vector3.ZERO
		var r := Vector3.ONE
		# a pill
		var a := Vector3.ZERO
		var ab := Vector3.ZERO
		var ra := 0.0
		var rb := 0.0
		if form == 0:
			var y0: float = s["y0"]
			var y1: float = s["y1"]
			var top: float = s.get("top", 1.0)
			var bulge: float = s.get("bulge", 0.0)
			var u := clampf((y - y0) / (y1 - y0), 0.0, 1.0)
			var k := lerpf(1.0, top, u) + bulge * sin(PI * u)
			var rx: float = float(s["rx"]) * k
			var rz: float = float(s["rz"]) * k
			e = minf(float(s.get("edge", 0.03 if op == ADD else 0.0)), minf(minf(rx, rz), (y1 - y0) * 0.5) * 0.9)
			if s.has("line"):
				e = minf(e, line_r * 0.75)      # the line covers the whole rounding, so no sliver of colour shows beside it
			cx = s.get("x", 0.0)
			cz = s.get("z", 0.0)
			hx = rx - e
			hz = rz - e
			oval = s.get("oval", false)
			cr = clampf(float(s.get("corner", 0.0)) - e, 0.0, minf(hx, hz))
			dy = absf(y - (y0 + y1) * 0.5) - ((y1 - y0) * 0.5 - e)
			# a sloping side is nearer than its distance across the slice says
			var slope: float = (top - 1.0 + bulge * PI * cos(PI * u)) * maxf(float(s["rx"]), float(s["rz"])) / (y1 - y0)
			flat = 1.0 / sqrt(1.0 + slope * slope)
			line = s.get("line", -1)
			top_y = y1 - e * 0.3
			foot_y = y0 + e * 0.3
		elif form == 1:
			at = s["at"]
			r = s["r"]
		else:
			a = s["a"]
			ab = (s["b"] as Vector3) - a
			ra = s["ra"]
			rb = s["rb"]
		for iz in range(z0, z1):
			var z := lo.z + (iz + 0.5) * vox
			for ix in range(x0, x1):
				var x := lo.x + (ix + 0.5) * vox
				var d := 0.0
				var dl := FAR                   # the distance to the slab's edge lines, if it has any
				if form == 0:
					var d2 := 0.0
					var px := absf(x - cx)
					var pz := absf(z - cz)
					if oval:
						var kx := px / hx
						var kz := pz / hz
						var k0 := sqrt(kx * kx + kz * kz)
						var k1 := sqrt(kx * kx / (hx * hx) + kz * kz / (hz * hz))
						d2 = k0 * (k0 - 1.0) / k1 if k1 > 0.0001 else -minf(hx, hz)
					else:
						var qx := px - (hx - cr)
						var qz := pz - (hz - cr)
						var ox := maxf(qx, 0.0)
						var oz := maxf(qz, 0.0)
						d2 = minf(maxf(qx, qz), 0.0) + sqrt(ox * ox + oz * oz) - cr
					d2 *= flat
					var o2 := maxf(d2, 0.0)
					var oy := maxf(dy, 0.0)
					d = minf(maxf(d2, dy), 0.0) + sqrt(o2 * o2 + oy * oy) - e
					if line >= 0:
						# a thin tube along each rim, and down each upright corner of a box
						var side := d2 - e * 0.7
						var rim := minf(absf(y - top_y), absf(y - foot_y))
						dl = sqrt(side * side + rim * rim)
						if not oval and cr < 0.05 and dy < 0.0:
							var kx := px - hx - e * 0.7
							var kz := pz - hz - e * 0.7
							dl = minf(dl, sqrt(kx * kx + kz * kz))
				elif form == 1:
					var p := (Vector3(x, y, z) - at) / r
					var k0 := p.length()
					var k1 := (p / r).length()
					d = k0 * (k0 - 1.0) / k1 if k1 > 0.0001 else -minf(r.x, minf(r.y, r.z))
				else:
					var p := Vector3(x, y, z) - a
					var h := clampf(p.dot(ab) / ab.length_squared(), 0.0, 1.0)
					d = (p - ab * h).length() - lerpf(ra, rb, h)
				var i := iz * nx + ix
				var j := i * nc
				if lines:
					for k in nc:
						near[j + k] = minf(near[j + k], dl - line_r) if k == line else maxf(near[j + k], -maxf(dl - line_r, 0.0))
					continue
				var push := 0.0
				if op == ADD:
					solid[i] = minf(solid[i], d)
					push = vox                  # a solid wins on its own surface over paint laid before it
				elif op == CUT:
					solid[i] = maxf(solid[i], -d)
					d -= vox * 1.5              # the walls of a hole take the hole's colour
				var back := push - maxf(d, 0.0)
				for k in nc:                    # the newest stamp wins: its colour comes near, the others are pushed back
					near[j + k] = minf(near[j + k], d) if k == col else maxf(near[j + k], back)
	# a colour shows where it is nearer than every other colour; that margin is what the shader reads
	var fa := PackedFloat32Array()
	fa.resize(nx * nz * 4)
	var fb := PackedFloat32Array()
	if np > 3:
		fb.resize(nx * nz * 4)
	for i in nx * nz:
		fa[i * 4] = solid[i]
		for k in range(1, 8):
			var g := FAR
			if k < nc:
				var other := FAR
				for m in nc:
					if m != k:
						other = minf(other, near[i * nc + m])
				g = near[i * nc + k] - other
			if k < 4:
				fa[i * 4 + k] = g
			elif np > 3:
				fb[i * 4 + k - 4] = g
	(c["a"] as Array)[iy] = fa
	(c["b"] as Array)[iy] = fb


## Bakes a kind once: its slices, its mesh and its material. Every pile of that kind shares them.
## `keep` also keeps the slices' numbers under "data" (one PackedFloat32Array a slice, 4 numbers a texel, the first
## the distance to the solid), for a test to read.
static func bake(kind: String, keep := false) -> Dictionary:
	if _made.has(kind) and (not keep or _made[kind].has("data")):
		return _made[kind]
	var def: Dictionary = KINDS[kind]
	var solids: Array = def["solids"]
	var body := AABB()
	var foot := AABB()              # what stands on the ground: the shade lies under it
	var first := true
	var grounded := false
	for s: Dictionary in solids:
		var b := _bounds(s)
		s["box"] = b.grow(FAR)
		if int(s["op"]) == ADD:
			body = b if first else body.merge(b)
			first = false
			if b.position.y < 0.12:
				foot = b if not grounded else foot.merge(b)
				grounded = true
	if not grounded:
		foot = body
	var lo := Vector3(body.position.x - MARGIN, minf(body.position.y, 0.0) - MARGIN, body.position.z - MARGIN)
	var hi := body.end + Vector3.ONE * MARGIN
	var span := hi - lo
	# slice size: about 56 texels along the longest side, never coarser than 2.2 cm or finer than 1 cm
	var vox: float = def.get("vox", clampf(maxf(span.x, maxf(span.y, span.z)) / 56.0, 0.01, 0.022))    # a hero may ask for finer
	var nx := ceili(span.x / vox)
	var ny := ceili(span.y / vox)
	var nz := ceili(span.z / vox)
	hi = lo + Vector3(nx, ny, nz) * vox
	var pal: Array = def["pal"]
	# the outline is 3 percent of the thing's size, between 1.2 and 3 cm; a line inside it is a little finer,
	# and never finer than the slices can hold
	var ink_w := clampf(0.03 * maxf(body.size.x, maxf(body.size.y, body.size.z)), 0.012, 0.03)
	var c := {"nx": nx, "nz": nz, "vox": vox, "lo": lo, "paints": pal.size() - 1, "solids": solids, "a": [], "b": [],
		"line": maxf(ink_w * 0.53, vox * 0.8)}
	(c["a"] as Array).resize(ny)
	(c["b"] as Array).resize(ny)
	var job := WorkerThreadPool.add_group_task(_bake_slice.bind(c), ny)
	WorkerThreadPool.wait_for_group_task_completion(job)
	var out := {"tall": body.end.y, "body": body, "lo": lo, "hi": hi, "slices": ny, "size": Vector3i(nx, ny, nz), "vox": vox}
	if keep:
		out["data"] = c["a"]
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("field_a", _texture(c["a"], nx, nz))
	mat.set_shader_parameter("field_b", _texture(c["b"], nx, nz) if pal.size() > 4 else _empty())
	var feel: Array = def.get("feel", [4.0, 0.4])
	var room := minf(0.3 * body.end.y, 0.4) + 0.02
	var reach_lo := lo - Vector3(room, 0.0, room)
	var reach_hi := Vector3(hi.x + room, hi.y * 1.45, hi.z + room)
	var lid: float = def.get("lid", 0.0)
	var colours := PackedColorArray()
	var lighter := PackedColorArray()
	for i in 8:
		var col: Color = pal[i] if i < pal.size() else Color.BLACK
		colours.append(col)
		lighter.append(col if col == INK else col.lerp(CREAM, lid))
	mat.set_shader_parameter("pal", colours)
	mat.set_shader_parameter("pal_up", lighter)
	mat.set_shader_parameter("lid", 1.0 if lid > 0.0 else 0.0)
	mat.set_shader_parameter("paints", pal.size() - 1)
	mat.set_shader_parameter("lo", lo)
	mat.set_shader_parameter("hi", hi)
	mat.set_shader_parameter("reach_lo", reach_lo)
	mat.set_shader_parameter("reach_hi", reach_hi)
	mat.set_shader_parameter("tall", body.end.y)
	mat.set_shader_parameter("margin", MARGIN)
	mat.set_shader_parameter("slices", float(ny))
	mat.set_shader_parameter("ink", INK)
	mat.set_shader_parameter("hung", 1.0 if def.get("hung", false) else 0.0)
	out["foot"] = foot
	out["mat"] = _join(mat)
	out["mesh"] = _box(reach_lo, reach_hi)
	out["feel"] = feel
	_made[kind] = out
	return out


static func _texture(slices: Array, nx: int, nz: int) -> ImageTexture3D:
	var images: Array[Image] = []
	for f: PackedFloat32Array in slices:
		var img := Image.create_from_data(nx, nz, false, Image.FORMAT_RGBAF, f.to_byte_array())
		img.convert(Image.FORMAT_RGBAH)
		images.append(img)
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGBAH, nx, nz, images.size(), false, images)
	return t


static func _empty() -> ImageTexture3D:
	var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBAH)
	img.fill(Color(FAR, FAR, FAR, FAR))
	var images: Array[Image] = [img]
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGBAH, 1, 1, 1, false, images)
	return t


static func _box(lo: Vector3, hi: Vector3) -> ArrayMesh:
	var arrays := BoxMesh.new().get_mesh_arrays()
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in v.size():
		v[i] = lo + (v[i] + Vector3.ONE * 0.5) * (hi - lo)
	arrays[Mesh.ARRAY_VERTEX] = v
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


# ---------- one pile ----------

## A new pile of the given kind. Add it under a visual node.
static func make(kind: String, o := {}) -> MeshInstance3D:
	var made := bake(_strapped(kind) if o.get("strapped", false) else kind)
	var s: MeshInstance3D = new()
	s.kind = kind
	s.tall = made["tall"]
	s.mesh = made["mesh"]
	s.material_override = made["mat"]
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.hung = KINDS[kind].get("hung", false)
	if KINDS[kind].get("fixed", false):
		s.limber = 0.0                      # fixed to the ground: it never leans, twists or squashes
	var box: AABB = made["body"]
	s._half = box.size * 0.5
	s._mid = box.get_center()
	var foot: AABB = made["foot"]
	s._foot_half = foot.size * 0.5
	s._foot_mid = foot.get_center()
	s._shade = MeshInstance3D.new()
	s._shade.name = "shade"
	s._shade.mesh = _disc()
	s._shade.top_level = true               # it lies on the ground, whatever the pile does above it
	s._shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.add_child(s._shade)
	var feel: Array = made["feel"]
	var hz: float = feel[0]
	var damp: float = feel[1]
	s._lean_x = Spring.new(hz, damp)
	s._lean_z = Spring.new(hz, damp)
	s._bend_x = Spring.new(hz * 2.3, damp + 0.1)
	s._bend_z = Spring.new(hz * 2.3, damp + 0.1)
	s._top = Spring.new(hz * 0.8, damp)
	s._squash = Spring.new(hz * 1.2, damp)
	return s


## The fixed one of a crate or a barrel: the same size and cream rim with two ink straps, so the player knows it
## will not move. Baked once, as a kind of its own.
static func _strapped(kind: String) -> String:
	var key := kind + " strapped"
	if not KINDS.has(key):
		var def: Dictionary = KINDS[kind].duplicate(true)
		var ink: int = def["pal"].find(INK)
		for y: float in ([0.2, 0.66] if kind == "crate" else [0.15, 0.72]):     # the barrel's cover its metal hoops
			def["solids"].append(slab(ink, y, y + 0.12, 0.6, 0.6, {"op": PAINT}))
		KINDS[key] = def
	return key


## A loose thing: a rigid body on layer 4 ("loose things") with colliders made from the kind's solids, and the pile
## as the look that follows it. The body tilts, tips and rolls; the pile is its child and goes with it whole.
## The look is the child named "look".
static func body(kind: String) -> RigidBody3D:
	var def: Dictionary = KINDS[kind]
	var b: RigidBody3D = Loose.new()
	b.name = kind
	b.collision_layer = 1 << 3              # layer 4, loose things
	b.collision_mask = 0b1111               # the town, cats, dogs and other loose things
	b.mass = float(def.get("weight", 1.0)) * 2.0
	b.continuous_cd = true
	b.contact_monitor = true                # loose.gd reads its contacts
	b.max_contacts_reported = 4
	if def.has("balance"):                  # where its weight sits, as a share of its height
		b.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		b.center_of_mass = Vector3(0.0, float(def["balance"]) * float(bake(kind)["tall"]), 0.0)
	var pm := PhysicsMaterial.new()
	pm.friction = 1.0                       # a shoved thing grips and tips before it slides
	pm.bounce = def.get("bounce", 0.2)
	b.physics_material_override = pm
	for s: Dictionary in def["solids"]:
		if int(s["op"]) != ADD:
			continue
		var shape: Shape3D
		var at := Transform3D.IDENTITY
		match int(s["form"]):
			0:
				var k: float = (1.0 + float(s.get("top", 1.0))) * 0.5 + float(s.get("bulge", 0.0)) * 0.64
				var h: float = float(s["y1"]) - float(s["y0"])
				var rx: float = float(s["rx"]) * k
				var rz: float = float(s["rz"]) * k
				if not s.get("oval", false):
					var cube := BoxShape3D.new()
					cube.size = Vector3(rx * 2.0, h, rz * 2.0)
					shape = cube
				elif absf(rx - rz) < 0.15 * maxf(rx, rz):
					var cyl := CylinderShape3D.new()
					cyl.radius = maxf(rx, rz)
					cyl.height = h
					shape = cyl
				else:
					shape = _hull(Vector3(rx, h * 0.5, rz), false)
				at.origin = Vector3(s.get("x", 0.0), (float(s["y0"]) + float(s["y1"])) * 0.5, s.get("z", 0.0))
			1:
				var r: Vector3 = s["r"]
				var mean := (r.x + r.y + r.z) / 3.0
				if mean < 0.1:
					continue                    # a detail too small to collide
				if maxf(r.x, maxf(r.y, r.z)) - minf(r.x, minf(r.y, r.z)) < 0.15 * mean:
					var round := SphereShape3D.new()
					round.radius = mean
					shape = round
				else:
					shape = _hull(r, true)
				at.origin = s["at"]
			_:
				var a: Vector3 = s["a"]
				var ab: Vector3 = (s["b"] as Vector3) - a
				var cap := CapsuleShape3D.new()
				cap.radius = (float(s["ra"]) + float(s["rb"])) * 0.5
				cap.height = ab.length() + cap.radius * 2.0
				shape = cap
				at = Transform3D(Basis(Quaternion(Vector3.UP, ab.normalized())), a + ab * 0.5)
		var col := CollisionShape3D.new()
		col.shape = shape
		col.transform = at
		b.add_child(col)
	if def.get("fixed", false) or def.get("hung", false):      # the lamp in the ground, the bell on its hook: they stop a cat and never fall
		b.freeze = true
	var look := make(kind)
	look.name = "look"
	look.limber = 0.2                       # a hint of give on a hit; 0 makes the look as rigid as the collider
	b.add_child(look)
	return b


## A convex collider for what is not round: a stretched ball, or an oval column.
static func _hull(r: Vector3, ball_shaped: bool) -> ConvexPolygonShape3D:
	var points := PackedVector3Array()
	for i in 12:
		var turn := TAU * i / 12.0
		for lift: float in ([-0.5, 0.0, 0.5] if ball_shaped else [-1.0, 1.0]):
			var wide := cos(lift * PI * 0.5) if ball_shaped else 1.0
			points.append(Vector3(cos(turn) * wide * r.x, (sin(lift * PI * 0.5) if ball_shaped else lift) * r.y, sin(turn) * wide * r.z))
	if ball_shaped:
		points.append(Vector3(0, r.y, 0))
		points.append(Vector3(0, -r.y, 0))
	var hull := ConvexPolygonShape3D.new()
	hull.points = points
	return hull


## The physics layers the ground is on. With 0, the shade lies at the pile's own foot; with the town's layer here,
## every pile looks down for the ground once a physics step and lays its shade there, also while it falls.
static var ground_mask := 0
static var _shade_mat: ShaderMaterial
static var _shade_mesh: PlaneMesh

## The look kit, when the stack lives beside it: its dusk tint and fight freeze then reach the piles and their shades.
const KIT := "res://look/look.gd"


## Hands a material to the look kit so that dusk and the freeze reach it. Without the kit it stays as it is.
static func _join(m: ShaderMaterial) -> ShaderMaterial:
	if ResourceLoader.exists(KIT):
		(load(KIT) as GDScript).call("register", m)
	return m


## The shade under a pile: the same clean ellipse as under the kit's animals (look/shaders/shadow.gdshader),
## darkening the ground to the world's one shade colour.
static func _disc() -> PlaneMesh:
	if _shade_mesh == null:
		var sh := Shader.new()
		sh.code = """shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec3 shade : source_color = vec3(0.40, 0.42, 0.66);
uniform vec3 lit_tint : source_color = vec3(1.0);
uniform float freeze = 0.0;
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float fw = fwidth(d);
	ALBEDO = mix(vec3(1.0), shade, 1.0 - smoothstep(1.0 - fw * 1.5, 1.0, d));
}
"""
		_shade_mat = ShaderMaterial.new()
		_shade_mat.shader = sh
		_shade_mat.render_priority = -1          # under the piles, so their soft edges lie on it
		_join(_shade_mat)
		_shade_mesh = PlaneMesh.new()
		_shade_mesh.size = Vector2(2, 2)
		_shade_mesh.material = _shade_mat
	return _shade_mesh


## What the player does with a kind of thing.
static func use(kind: String) -> String:
	return KINDS[kind]["use"]


## Something pushed the pile: it rocks away from `from` (a point in the world) and wobbles back.
## A strength of 1 swings the top about a seventh of the pile's height.
func nudge(strength: float, from: Vector3) -> void:
	var away := global_basis.inverse() * (global_position - from)
	var dir := Vector2(away.x, away.z)
	dir = dir.normalized() if dir.length() > 0.001 else Vector2(0, 1)
	var peak := strength * 0.14 * tall * limber
	_lean_x.kick(dir.x * peak)
	_lean_z.kick(dir.y * peak)
	_bend_x.kick(-dir.x * peak * 0.5)
	_bend_z.kick(-dir.y * peak * 0.5)


## A squash kick, for a landing. `peak` is the share of its height the pile loses on the first swing; it gets wider
## by as much as keeps its volume.
func squash(peak: float) -> void:
	_squash.kick(-peak * limber)


func _set_heading(to: float) -> void:
	_aim += wrapf(to - heading, -PI, PI)
	heading = to
	if not _seen:           # the first heading is where it starts, not a turn
		_foot = _aim
		_top.value = _aim
		rotation.y = _foot


## Where one slice is now. `share` is its height in the pile, 0 at the foot and 1 at the top.
## Returns {"offset": Vector2 on x and z, "turn": radians past the foot's turn, "wide": its width as a share of rest,
## "y": its height}, all in the pile's own space.
func slice_pose(share: float) -> Dictionary:
	var v := clampf(share, 0.0, 1.0)
	var s := 1.0 + _squash.value
	var m := 1.0 - v if hung else v          # how far this slice is from the end that is held
	return {
		"offset": _lean * m * m + _bend * 4.0 * m * m * (1.0 - m),
		"turn": lerpf(0.0, _top.value - _foot, m),
		"wide": 1.0 / sqrt(s),
		"y": v * tall * s,
	}


func _ready() -> void:
	_last = global_position
	_ground = global_position.y
	set_physics_process(ground_mask != 0)
	_lay_shade()


func _physics_process(_delta: float) -> void:
	# look straight down for the ground, past the body this pile hangs under
	var from := global_transform * _mid
	var ray := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 12.0, ground_mask)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	_ground = hit["position"].y if not hit.is_empty() else from.y - 12.0


func _lay_shade() -> void:
	var b := global_basis
	# the lowest point of the pile, however it lies
	var bottom := (global_transform * _mid).y - absf(b.x.y) * _half.x - absf(b.y.y) * _half.y - absf(b.z.y) * _half.z
	if ground_mask == 0:
		_ground = bottom
	# standing, the shade lies under the foot; tipped over, under all of it
	var lying := clampf((1.0 - b.y.y) * 4.0, 0.0, 1.0)
	var half := _foot_half.lerp(_half, lying)
	var mid := global_transform * _foot_mid.lerp(_mid, lying)
	# the ellipse that the pile's three half-axes make on the ground, turned the way the pile is turned
	var mxx := 0.0
	var mzz := 0.0
	var mxz := 0.0
	for axis: Vector3 in [b.x * half.x, b.y * half.y * lying, b.z * half.z]:
		mxx += axis.x * axis.x
		mzz += axis.z * axis.z
		mxz += axis.x * axis.z
	var mean := (mxx + mzz) * 0.5
	var diff := sqrt((mxx - mzz) * (mxx - mzz) * 0.25 + mxz * mxz)
	var k := 1.0 / (1.0 + 0.2 * maxf(bottom - _ground, 0.0))    # a thing in the air has a smaller shade
	var long := (sqrt(mean + diff) * 1.22 + 0.05) * k
	var short := (sqrt(maxf(mean - diff, 0.0)) * 1.22 + 0.05) * k
	_shade.global_transform = Transform3D(Basis(Vector3.UP, -0.5 * atan2(2.0 * mxz, mxx - mzz)) * Basis.from_scale(Vector3(long, 1.0, short)),
		Vector3(mid.x, _ground + 0.012, mid.z))


func _process(delta: float) -> void:
	advance(delta)


## Moves the springs on by `delta` seconds. The scene calls it every frame; a test can call it by hand.
func advance(delta: float) -> void:
	if delta <= 0.0:
		return
	var here := global_position
	var vel := (here - _last) / delta
	var jolt := global_basis.inverse() * (vel - _vel) if _seen else Vector3.ZERO
	_last = here
	_vel = vel
	_seen = true
	# steady speeding up or slowing down: the free end hangs back, and the spring chases that
	_acc = _acc.lerp((jolt / delta).limit_length(30.0), 1.0 - exp(-delta * 20.0))
	var want := (Vector2(-_acc.x, -_acc.z) * 0.012 * tall * limber).limit_length(0.22 * tall)
	_lean_x.target = want.x
	_lean_z.target = want.y
	# a sudden change, a landing or a hit: the free end keeps going for a moment
	if jolt.length() > 1.0:
		_lean_x.velocity -= jolt.x * 0.5 * limber
		_lean_z.velocity -= jolt.z * 0.5 * limber
		_squash.velocity -= jolt.y * 0.5 * limber / tall
	_top.target = _aim
	_foot = lerpf(_foot, _aim, 1.0 - exp(-delta * 30.0))
	_lean_x.advance(delta)
	_lean_z.advance(delta)
	_bend_x.advance(delta)
	_bend_z.advance(delta)
	_top.advance(delta)
	_squash.value = clampf(_squash.advance(delta), -0.5, 0.4)
	var room := minf(0.3 * tall, 0.4)        # the drawn box has this much room on each side
	_lean = Vector2(_lean_x.value, _lean_z.value).limit_length(room * 0.75 * limber)
	_bend = Vector2(_bend_x.value, _bend_z.value).limit_length(room * 0.4 * limber)
	set_instance_shader_parameter(&"lean", Vector4(_lean.x, _lean.y, _bend.x, _bend.y))
	rotation.y = _foot                       # the pile turns its own node, so its box stays a tight fit
	_lay_shade()
	set_instance_shader_parameter(&"pose", Vector4(0.0, _top.value - _foot, 1.0 + _squash.value, flash))
