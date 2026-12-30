extends RefCounted
## The soft body: a grid of 7 by 5 points in an animal's side plane (x forward, y up, the feet at y = 0).
## Every frame update() moves the 35 points from a handful of spring values, and the body's mesh follows them
## (in shaders/soft.gdshaderinc for solid bodies, or directly for a sheet). The rules:
##   - volume is kept: what is lost in height is gained in width and length;
##   - the base is anchored: points near the ground spread least, the middle bulges most, the top a little;
##   - the top bends along a curve (the lean grows with height squared), so the feet stay planted;
##   - in the air the stretch runs along the body instead of up;
##   - the crawl is a wave that runs along the spine, and its phase is fed with distance covered, never with time.

const COLS := 7
const ROWS := 5

var x0 := -0.5                  # the grid at rest: where its left and bottom are, how long and how high it is
var y0 := 0.0
var length := 1.0
var height := 1.0
var top := 1.0                  # the height of the whole animal: 0 is the ground, `top` is where the spread is least again

# ---- set these every frame, then call update() ----
var squash := 1.0               # 1 at rest, below 1 flat and wide, above 1 tall and thin
var air := 0.0                  # 0 on the ground, 1 in the air (the stretch then runs along the body)
var bend := 0.0                 # how far the top slides forward, in metres
var arch := 0.0                 # the back curves up (plus) or sags (minus), as a share of the body's height
var crawl := 0.0                # the height of the crawl wave, in metres
var crawl_phase := 0.0          # where the wave is, in turns; advance it by distance covered

var plain := false              # true gives the plain squash of a rigid puppet: the same spread at every height, no arch, no crawl. For comparing

var lat := PackedVector3Array() # the 35 points now: x, y, and how much wider the body is there


func _init() -> void:
	lat.resize(COLS * ROWS)
	update()


func setup(left: float, bottom: float, long: float, high: float, whole_height: float) -> void:
	x0 = left
	y0 = bottom
	length = long
	height = high
	top = whole_height
	update()


func move(x: float, y: float) -> Vector3:
	var s := squash
	var spread := 1.0 / sqrt(s)
	var hg := clampf(y / top, 0.0, 1.0)
	var wide := 1.0 + (spread - 1.0) * (1.0 if plain else 0.4 + 3.6 * hg * (1.0 - hg))      # 0.4 at the ground and the top, 1.3 in the middle
	var gx := x * wide
	var gy := y * s
	var out := Vector3(gx, gy, wide)
	if air > 0.0:
		var cx := x0 + length * 0.5
		var cy := y0 + height * 0.5
		out = out.lerp(Vector3(cx + (x - cx) * s, cy + (y - cy) * spread, spread), air)
	out.x += bend * (hg if plain else hg * hg)
	if plain:
		return out
	var u := (x - x0) / length
	if arch != 0.0:
		out.y += arch * height * (1.0 - (2.0 * u - 1.0) * (2.0 * u - 1.0))
	if crawl != 0.0:
		var a := TAU * (u - crawl_phase)
		out.y += crawl * sin(a)
		out.x += crawl * 0.6 * cos(a)
		out.z /= maxf(1.0 - crawl * 0.6 * TAU / length * sin(a), 0.5)       # where the wave bunches the body up it gets wider
	return out


## Moves the 35 points. Returns them, ready for the shader's `lat` and for at().
func update() -> PackedVector3Array:
	for j in ROWS:
		var y := y0 + height * j / (ROWS - 1.0)
		for i in COLS:
			lat[j * COLS + i] = move(x0 + length * i / (COLS - 1.0), y)
	return lat


## Where a point of the body at rest is now. Use it to hang legs, a head or a tail on the soft body.
func at(p: Vector2) -> Vector2:
	var m := move(p.x, p.y)
	return Vector2(m.x, m.y)


## The volume of the grid now, as a share of its volume at rest. The self-check uses it.
func volume() -> float:
	var now := 0.0
	for j in ROWS - 1:
		for i in COLS - 1:
			var a := lat[j * COLS + i]
			var b := lat[j * COLS + i + 1]
			var c := lat[(j + 1) * COLS + i + 1]
			var d := lat[(j + 1) * COLS + i]
			var area := 0.5 * absf((c.x - a.x) * (d.y - b.y) - (d.x - b.x) * (c.y - a.y))
			now += area * (a.z + b.z + c.z + d.z) * 0.25
	return now / (length * height)
