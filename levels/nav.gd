extends RefCounted
## Where a cat can go. Every top a cat can stand on is a node. Two nodes are joined when the
## controller's numbers (levels/metrics.gd) let a cat walk, jump or drop from one to the other.
## The checks and the seed deal ask this graph for routes and times.

const M := preload("res://levels/metrics.gd")
const TownScript := preload("res://levels/town.gd")

# what a move needs
const WALK := 1
const JUMP := 2
const NORMAL := 4     # a normal jump (not an easy one)
const HARD := 8       # the full envelope of the movement note
const CLAW := 16      # a claw catch
const BOUNCE := 32    # a jump timed on cloth
const NOFISH := 64    # a cat with the big fish cannot do it
const SLOW := 128     # walked at a sneak: a wire, a rail, a wall top
const STEP := 256     # one tile up or down onto the next tile: the big tomcat and the old cat can do it

const REACH := 7      # no jump crosses more tiles than this

var town: TownScript
var n := 0
var n_cell := PackedInt32Array()
var n_y := PackedInt32Array()
var n_class := PackedByteArray()     # 0 ground a dog walks, 1 ground only a cat reaches, 2 a solid top, 3 a thin top
var n_narrow := PackedByteArray()
var n_cloth := PackedByteArray()
var n_thing := PackedInt32Array()    # for a thin top: the thing it belongs to
var base := PackedInt32Array()       # tile -> its node, or -1
var more := {}                       # tile -> Array of the thin nodes over it
var adj: Array = []                  # node -> PackedInt32Array of [to, milliseconds, flags, ...]
var radj: Array = []
var jump_edges := 0
var walk_edges := 0

var leap := 0
var push := 2
var closed := []                 # weights that stay shut to it however hard it pushes

var _t: Dictionary
var _tf: Dictionary
var _tb: Dictionary


## opts: leap (added to every bounce off cloth), push (the heaviest gate this cat opens; Tux starts at 2),
## closed (weights that are no way for it: the shutter, the kitten's porch).
func build(t: TownScript, opts := {}) -> void:
	town = t
	leap = int(opts.get("leap", 0))
	push = int(opts.get("push", 2))
	closed = opts.get("closed", [])
	_t = M.table()
	_tf = M.table(true)
	_tb = M.bounce_table(leap)
	base.resize(t.w * t.d)
	base.fill(-1)
	for i in t.w * t.d:
		if t.standable(i) and t.gate_weight(i) <= push and not t.gate_weight(i) in closed:
			base[i] = _node(i, t.top[i], 0 if t.is_dog_ground(i) else (1 if t.is_ground(i) else 2),
				t.cell[i] == TownScript.BLOCK and TownScript.BLOCKS[t.block_name(i)][0] == "narrow", false, -1)
	for i: int in t.thin:
		more[i] = []
		for s: Dictionary in t.thin[i]:
			more[i].append(_node(i, s.y, 3, s.type in ["wire", "rail"], s.type in ["awning", "line"], s.id))
	adj.resize(n)
	for a in n:
		adj[a] = PackedInt32Array()
	for a in n:
		_edges_from(a)
	radj.resize(n)
	for a in n:
		radj[a] = PackedInt32Array()
	for a in n:
		var e: PackedInt32Array = adj[a]
		for k in range(0, e.size(), 3):
			radj[e[k]].append_array(PackedInt32Array([a, e[k + 1], e[k + 2]]))


func _node(i: int, y: int, cls: int, narrow: bool, cloth: bool, thing: int) -> int:
	n_cell.append(i)
	n_y.append(y)
	n_class.append(cls)
	n_narrow.append(1 if narrow else 0)
	n_cloth.append(1 if cloth else 0)
	n_thing.append(thing)
	n += 1
	return n - 1


func nodes_at(i: int) -> Array:
	var out: Array = []
	if base[i] >= 0:
		out.append(base[i])
	if more.has(i):
		out.append_array(more[i])
	return out


func node_at(x: int, z: int, y := -999) -> int:      # the node on a tile: its highest top, or the one at height y
	var best := -1
	for a: int in nodes_at(town.idx(x, z)):
		if y != -999:
			if n_y[a] == y:
				return a
		elif best < 0 or n_y[a] > n_y[best]:
			best = a
	return best


func number(a: int) -> int:                           # the cat's number when it stands on this node
	return n_y[a] - town.ground[n_cell[a]]


func layer(a: int) -> int:                            # 0 the ground, 1 the ledges (2 to 5), 2 the roofs (6 and up)
	var k := number(a)
	return 0 if k < 2 else (1 if k < 6 else 2)


func _same_y(i: int, y: int) -> int:
	for b: int in nodes_at(i):
		if n_y[b] == y:
			return b
	return -1


func _ceiling(a: int) -> int:                         # the lowest thin top over this node, or a big number
	var c := 9999
	var i := n_cell[a]
	if more.has(i):
		for b: int in more[i]:
			if n_y[b] > n_y[a]:
				c = mini(c, n_y[b])
	return c


func _wall(i: int, y: int) -> bool:                   # is this tile solid above height y?
	var c := town.cell[i]
	if town.arch.has(i) and y >= town.ground[i] + 4:
		return true                                   # the stone over a gate, shut or open
	if c == TownScript.GATE and (town.btype[i] > push or town.btype[i] in closed):
		return y < town.ground[i] + 4                 # a shut gate is a grille 4 tiles high
	return c == TownScript.CLIFF or (c != TownScript.SEA and c != TownScript.VOID and town.top[i] > y)


func _edges_from(a: int) -> void:
	var t := town
	var i := n_cell[a]
	var ax := i % t.w
	var az := i / t.w
	var ay := n_y[a]
	var out: PackedInt32Array = adj[a]
	var edge_node := false
	var walked := {}
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dz == 0:
				continue
			var x := ax + dx
			var z := az + dz
			if not t.inside(x, z):
				edge_node = true
				continue
			var j := t.idx(x, z)
			var b := _same_y(j, ay)
			var ok := b >= 0
			if ok and dx != 0 and dz != 0 and (_wall(t.idx(ax + dx, az), ay) or _wall(t.idx(ax, az + dz), ay)):
				ok = false                                    # a wall on the corner
			if not ok and dx * dz == 0 and base[j] >= 0 and n_class[a] <= 1 and n_class[base[j]] <= 1 and absi(n_y[base[j]] - ay) == 1:
				var sa := t.stair_dir[i]                      # stairs: one tile up or down, along the way the stairs climb
				var sb := t.stair_dir[j]
				var along_z := dz != 0
				if (sa > 0 and (sa <= 2) == along_z) or (sb > 0 and (sb <= 2) == along_z):
					b = base[j]
					ok = true
			if ok:
				var ms := int(round((1.414 if dx != 0 and dz != 0 else 1.0) / M.RUN * 1000.0))
				var fl := WALK
				if n_narrow[a] == 1 or n_narrow[b] == 1:
					ms = int(round(ms / M.SNEAK))
					fl |= SLOW
				out.append_array(PackedInt32Array([b, ms, fl]))
				walked[b] = true
				walk_edges += 1
			else:
				edge_node = true
	if not edge_node:
		return
	var ceil_a := _ceiling(a)
	var reach := REACH + (leap if n_cloth[a] == 1 else 0)   # a higher bounce carries further
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			if dx == 0 and dz == 0:
				continue
			var x := ax + dx
			var z := az + dz
			if not t.inside(x, z):
				continue
			var j := t.idx(x, z)
			if base[j] < 0 and not more.has(j):
				continue
			var gap := Vector2(maxi(absi(dx) - 1, 0), maxi(absi(dz) - 1, 0)).length()
			if gap > reach:
				continue
			for b: int in nodes_at(j):
				if walked.has(b):
					continue
				var dh := n_y[b] - ay
				if dh > (4 if n_cloth[a] == 0 else 4 + leap):
					continue
				var row: Array = _t[clampi(dh, -40, 3)]
				var fl := 0
				if dh <= 3 and int(row[0]) >= 0 and gap <= float(row[0]):
					fl = JUMP
				elif dh <= 3 and int(row[1]) >= 0 and gap <= float(row[1]):
					fl = JUMP | NORMAL
				elif dh <= 3 and int(row[2]) >= 0 and gap <= float(row[2]):
					fl = JUMP | HARD
				elif dh <= 3 and int(row[3]) >= 0 and gap <= float(row[3]):
					fl = JUMP | CLAW | NOFISH
				if n_cloth[a] == 1 and dh >= 0 and _tb.has(dh) and gap <= float(_tb[dh][0]) and (fl == 0 or fl & (HARD | CLAW) != 0):
					fl = JUMP | BOUNCE | NOFISH
				if fl == 0:
					continue
				if gap == 0.0 and absi(dh) == 1:
					fl |= STEP
				var step_off := gap == 0.0 and dh < 0
				if not step_off and ceil_a < maxi(ay, n_y[b]) + 2:
					continue                                   # a roof over the cat's head
				var ceil_b := _ceiling(b)
				if ceil_b < 9999 and not (ay < ceil_b and gap <= 2.0):
					continue                                   # nothing drops through a roof: under cloth is reached from the side
				if absi(dx) == 1 and absi(dz) == 1 and _wall(town.idx(ax + dx, az), maxi(ay, n_y[b])) and _wall(town.idx(ax, az + dz), maxi(ay, n_y[b])):
					continue                                   # no cat slips between two walls that touch at a corner
				if not _clear(ax, az, x, z, ay, n_y[b]):
					continue
				var frow: Array = _tf[clampi(dh, -40, 3)]
				if fl & NOFISH == 0 and not (dh <= 2 and int(frow[1]) >= 0 and gap <= float(frow[1])):
					fl |= NOFISH
				var air := float(row[4]) if dh > 0 else sqrt(2.0 * absf(dh) / (M.G * M.FALL))
				if fl & BOUNCE != 0:
					air = float(_tb[dh][1])
				var ms := int(round(maxf((gap + 1.0) / M.RUN, air) * 1000.0))
				if fl & CLAW != 0:
					ms += int(M.CLAW_T * 1000.0)
				out.append_array(PackedInt32Array([b, ms, fl]))
				jump_edges += 1


func _clear(ax: int, az: int, bx: int, bz: int, ya: int, yb: int) -> bool:   # nothing in the way, and no nearer tile to use instead
	var steps := maxi(absi(bx - ax), absi(bz - az)) * 4
	var hi := maxi(ya, yb)
	var seen := {}
	for s in range(1, steps):
		var u := float(s) / steps
		var x := int(floor(ax + 0.5 + (bx - ax) * u))
		var z := int(floor(az + 0.5 + (bz - az) * u))
		if (x == ax and z == az) or (x == bx and z == bz):
			continue
		var j := town.idx(x, z)
		if seen.has(j):
			continue
		seen[j] = true
		if _wall(j, hi):
			return false
		for c: int in nodes_at(j):
			if n_y[c] == ya or n_y[c] == yb or (n_class[c] == 3 and n_y[c] > hi and n_y[c] <= hi + 3):
				return false                                   # a stepping stone, or cloth overhead
	return true


## The quickest way from the nodes in `src` to everywhere. Options:
## forbid: moves a route may not use (flags). allow: moves that are let through anyway. ok: PackedByteArray, 1 where a node may be used.
## cost: PackedInt32Array of extra milliseconds for entering a node. fish: the cat carries the big fish.
func search(src: Array, opts := {}) -> Dictionary:
	var forbid := int(opts.get("forbid", 0))
	var allow := int(opts.get("allow", 0))            # a move with one of these flags is never forbidden
	var fish := bool(opts.get("fish", false))
	if fish:
		forbid |= NOFISH
	var ok: PackedByteArray = opts.get("ok", PackedByteArray())
	var cost: PackedInt32Array = opts.get("cost", PackedInt32Array())
	var graph: Array = radj if bool(opts.get("back", false)) else adj
	var dist := PackedInt32Array()
	dist.resize(n)
	dist.fill(-1)
	var prev := PackedInt32Array()
	prev.resize(n)
	prev.fill(-1)
	var heap := PackedInt64Array()
	for s: int in src:
		if s >= 0 and (ok.is_empty() or ok[s] == 1):
			dist[s] = 0
			_push(heap, s)
	while not heap.is_empty():
		var key := _pop(heap)
		var a := int(key & 0xFFFFF)
		var da := int(key >> 20)
		if da > dist[a]:
			continue
		var e: PackedInt32Array = graph[a]
		for k in range(0, e.size(), 3):
			var fl := e[k + 2]
			if fl & forbid != 0 and fl & allow == 0:
				continue
			var b := e[k]
			if not ok.is_empty() and ok[b] == 0:
				continue
			var ms := e[k + 1]
			if fish and fl & WALK != 0:
				ms = int(ms / M.CARRY_RUN)
			var nd := da + ms + (0 if cost.is_empty() else cost[b])
			if dist[b] < 0 or nd < dist[b]:
				dist[b] = nd
				prev[b] = a
				heap.append((nd << 20) | b)
				_up(heap, heap.size() - 1)
	return {"dist": dist, "prev": prev}


func path(prev: PackedInt32Array, to: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var a := to
	while a >= 0:
		out.append(a)
		a = prev[a]
	out.reverse()
	return out


func edge_flags(a: int, b: int) -> int:
	var e: PackedInt32Array = adj[a]
	for k in range(0, e.size(), 3):
		if e[k] == b:
			return e[k + 2]
	return 0


func _push(h: PackedInt64Array, node: int) -> void:
	h.append(node)
	_up(h, h.size() - 1)


func _up(h: PackedInt64Array, i: int) -> void:
	while i > 0:
		var p := (i - 1) / 2
		if h[p] <= h[i]:
			break
		var tmp := h[p]
		h[p] = h[i]
		h[i] = tmp
		i = p


func _pop(h: PackedInt64Array) -> int:
	var top := h[0]
	var last := h[h.size() - 1]
	h.resize(h.size() - 1)
	if not h.is_empty():
		h[0] = last
		var i := 0
		var sz := h.size()
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var m := i
			if l < sz and h[l] < h[m]:
				m = l
			if r < sz and h[r] < h[m]:
				m = r
			if m == i:
				break
			var tmp := h[m]
			h[m] = h[i]
			h[i] = tmp
			i = m
	return top


## Is a cat on this node hidden from the game camera by something solid? The camera stands
## CAM_BACK toward the sea and CAM_UP above a point CAM_AIM over the cat (the camera note).
func hidden(a: int) -> bool:
	var t := town
	var i := n_cell[a]
	var from := Vector3(i % t.w + 0.5, n_y[a] + 0.35, i / t.w + 0.5)
	var cam := Vector3(from.x, n_y[a] + M.CAM_AIM + M.CAM_UP, from.z + M.CAM_BACK)
	var steps := 96
	for s in range(1, steps):
		var p := from.lerp(cam, float(s) / steps)
		var x := int(floor(p.x))
		var z := int(floor(p.z))
		if not t.inside(x, z):
			return false
		var j := t.idx(x, z)
		if j == i:
			continue
		var c := t.cell[j]
		if c != TownScript.SEA and c != TownScript.VOID and p.y < t.top[j]:
			if c == TownScript.BLOCK and t.bnames[t.btype[j]] in ["railing", "post"]:
				continue          # ruling 8: a railing is see-through, and a lamp post is as thin as a leg
			return true
		if t.thin.has(j):
			for th: Dictionary in t.thin[j]:
				if th.type != "wire" and th.type != "rail" and p.y < float(th.y) and p.y > float(th.y) - 0.25:
					return true
	return false
