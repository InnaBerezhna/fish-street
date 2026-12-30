extends RefCounted
## What a town piece tells the game about itself, as plain data, because the game owns the physics.
##     const Piece := preload("res://look/town/piece.gd")
## Every builder in the town kit returns a Node3D made with Piece.make(). Its origin is on the ground, at a
## corner or the middle of its footprint as the builder says, and it sits on the 1 metre grid. It carries:
##   kind    which of the eight kinds of thing it is (see KINDS), or "" for a plain piece
##   solids  boxes that block movement, in the piece's own space
##   tops    places a cat can stand: { "at": AABB (flat: its position.y is the standing height), "kind": String }
## Read them in world space with Piece.solids(node), Piece.tops(node) or Piece.collect(root).
##     feel.ray = Probe.boxes(Piece.collect(level)["solids"])      # the look layer then sees the town coming

const KINDS: Array[String] = ["", "cloth", "loose", "hollow", "narrow", "machine", "smell", "wet", "broken", "opening"]


static func make(piece_name: String, kind := "") -> Node3D:
	var n := Node3D.new()
	n.name = piece_name
	n.set_meta("kind", kind)
	n.set_meta("solids", [])
	n.set_meta("tops", [])
	return n


## Adds a box that blocks movement, from corner (x0, y0, z0) to corner (x1, y1, z1) in the piece's own space.
static func solid(piece: Node3D, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	(piece.get_meta("solids") as Array).append(AABB(Vector3(x0, y0, z0), Vector3(x1 - x0, y1 - y0, z1 - z0)))


## Adds a place to stand at height `y`. `kind` says what standing there does: "" plain, "cloth" bounces,
## "narrow" is a tightrope, "wet" slides, "broken" gives way, "loose" tips over.
static func top(piece: Node3D, x0: float, x1: float, z0: float, z1: float, y: float, kind := "") -> void:
	(piece.get_meta("tops") as Array).append({"at": AABB(Vector3(x0, y, z0), Vector3(x1 - x0, 0.0, z1 - z0)), "kind": kind})


## The common case: a solid box whose whole top can be stood on.
static func block(piece: Node3D, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, kind := "") -> void:
	solid(piece, x0, x1, y0, y1, z0, z1)
	top(piece, x0, x1, z0, z1, y1, kind)


static func _xf(piece: Node3D) -> Transform3D:
	return piece.global_transform if piece.is_inside_tree() else piece.transform


## The piece's solid boxes where it stands now. Turn pieces in quarter turns only, so the boxes stay exact.
static func solids(piece: Node3D) -> Array[AABB]:
	var out: Array[AABB] = []
	for b: AABB in piece.get_meta("solids", []):
		out.append(_xf(piece) * b)
	return out


## The piece's standing places where it stands now.
static func tops(piece: Node3D) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in piece.get_meta("tops", []):
		out.append({"at": _xf(piece) * (t["at"] as AABB), "kind": t["kind"], "piece": piece})
	return out


## Every solid box and standing place of every piece below `root`: { "solids": [AABB], "tops": [Dictionary] }.
static func collect(root: Node, into := {}) -> Dictionary:
	if into.is_empty():
		into = {"solids": [], "tops": []}
	if root is Node3D and root.has_meta("solids"):
		(into["solids"] as Array).append_array(solids(root))
		(into["tops"] as Array).append_array(tops(root))
	for c in root.get_children():
		collect(c, into)
	return into
