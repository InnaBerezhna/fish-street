extends RefCounted
## The five short effects. One call adds a playing effect under `parent` at a world place and returns it;
## it frees itself. What each one tells the player is in README.md beside this file.
##     const Fx := preload("res://look/fx/fx.gd")
##     Fx.hit(self, dog.global_position, true)

const Look := preload("res://look/look.gd")
const Effect := preload("res://look/fx/effect.gd")
const _SHADER := preload("res://look/fx/fx.gdshader")

enum { PUFF, SHARD, STAR, STREAK, SPLAT, RING }
enum { FACING, ALONG, FLAT }

static var _quad: QuadMesh
static var _mat: ShaderMaterial


## A cat lands: a ring and a puff to each side. `height` is how far it fell, in metres.
static func land(parent: Node, where: Vector3, height := 1.0) -> Effect:
	var k := clampf(0.7 + height * 0.2, 0.7, 1.5)
	var fx := Effect.new()
	var at := where + Vector3(0, 0.06, 0)
	fx.bit(RING, FLAT, at, Vector3.ZERO, _v(0.5 * k), _v(1.9 * k), 0.0, 0.3, Look.PAPER)
	for side: float in [-1.0, 1.0]:
		for i in 2:
			fx.bit(PUFF, FACING, at + Vector3(side * 0.25, 0.08, 0.1 * i), Vector3(side * (0.45 + 0.25 * i) * k, 0.2 * i, 0),
				_v(0.5 * k), _v(0.25 * k), 0.0, 0.35 - 0.07 * i, Look.PAPER)
	return _play(parent, fx)


## A jump or a claw lands on a dog. `strong` is the knock-down.
static func hit(parent: Node, where: Vector3, strong := false) -> Effect:
	var k := 1.5 if strong else 1.0
	var t := 0.45 if strong else 0.28
	var fx := Effect.new()
	var at := where + Vector3(0, 0.55, 0)
	fx.bit(STAR, FACING, at, Vector3.ZERO, _v(0.4 * k), _v(1.25 * k), 0.0, t * 0.8, Look.MARIGOLD).pop = true
	fx.bit(STAR, FACING, at + Vector3(0, 0.03, 0.06), Vector3.ZERO, _v(0.2 * k), _v(0.65 * k), 0.0, t * 0.6, Look.PAPER, false).pop = true
	_burst(fx, at, 8 if strong else 5, 0.95 * k, Vector2(0.55, 0.3) * k, t, Look.MARIGOLD)
	if strong:
		fx.bit(RING, FLAT, where + Vector3(0, 0.06, 0), Vector3.ZERO, _v(0.8), _v(2.8), 0.05, t, Look.PAPER)
	return _play(parent, fx)


## The cat takes a bite. The only coral effect.
static func hurt(parent: Node, where: Vector3) -> Effect:
	var fx := Effect.new()
	var at := where + Vector3(0, 0.5, 0)
	fx.bit(SPLAT, FACING, at, Vector3.ZERO, _v(0.45), _v(1.2), 0.0, 0.36, Look.CORAL).pop = true
	_burst(fx, at, 6, 1.0, Vector2(0.5, 0.3), 0.4, Look.CORAL)
	return _play(parent, fx)


## A fish or a find is picked up: two thin glints that rise. No burst, so it never reads as a hit.
static func pick(parent: Node, where: Vector3) -> Effect:
	var fx := Effect.new()
	for g: Array in [[Vector3(0, 0.7, 0), 0.85, 0.0, Look.PAPER], [Vector3(0.45, 0.45, 0.05), 0.5, 0.1, Look.TEAL]]:
		for turn: float in [0.0, PI * 0.5]:
			fx.bit(STREAK, FACING, where + g[0], Vector3(0, 0.5, 0), _v(0.0), Vector2(g[1], g[1] * 0.26),
				g[2], g[2] + 0.3, g[3]).roll = turn
	return _play(parent, fx)


## Something falls into the sea. `where` is on the water.
static func splash(parent: Node, where: Vector3) -> Effect:
	var fx := Effect.new()
	var at := where + Vector3(0, 0.08, 0)
	fx.bit(RING, FLAT, at, Vector3.ZERO, _v(0.4), _v(2.4), 0.0, 0.5, Look.PAPER)
	fx.bit(RING, FLAT, at + Vector3(0, 0.01, 0), Vector3.ZERO, _v(0.2), _v(1.4), 0.1, 0.5, Look.TEAL)
	for i in 7:
		var x := (i - 3) / 3.0
		fx.bit(PUFF, FACING, at + Vector3(x * 0.2, 0.1, 0.02 * i), Vector3(x * 0.8, 1.2 - 0.6 * absf(x), 0),
			_v(0.45), _v(0.22), 0.0, 0.42, Look.PAPER if i % 2 == 0 else Look.SEA_PALE)
	return _play(parent, fx)


## Forgets the shared mesh and material. Call it before quitting a test.
static func clear() -> void:
	_quad = null
	_mat = null


static func _v(s: float) -> Vector2:
	return Vector2(s, s)


## Shards that fly out from `at` all round, pointing the way they go.
static func _burst(fx: Effect, at: Vector3, n: int, reach: float, size: Vector2, t: float, colour: Color) -> void:
	for i in n:
		var a := TAU * (i + 0.3) / n
		var d := Vector3(cos(a), sin(a), 0)
		fx.bit(SHARD, FACING, at + d * reach * 0.4 + Vector3(0, 0, 0.1), d * reach * 0.6, size, size * 0.6, 0.0, t, colour).roll = a


static func _play(parent: Node, fx: Effect) -> Effect:
	if _quad == null:
		_quad = QuadMesh.new()
		_mat = ShaderMaterial.new()
		_mat.shader = _SHADER
	parent.add_child(fx)            # first: entering the tree turns processing on, which would undo a seek()
	fx.play(_quad, _mat)
	return fx
