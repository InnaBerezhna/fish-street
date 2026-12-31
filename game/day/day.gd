extends Node3D
## One day: its three steps of light, what lies in the town, the big fish and the sleeping places.
## Rules: features/the-day/design.md, 3 to 13. See README.md for how the game calls it.

const Look := preload("res://look/look.gd")
const Animal := preload("res://look/animals/animal.gd")
const Pickup := preload("res://look/town/props_pickup.gd")
const Fx := preload("res://look/fx/fx.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Deal := preload("res://levels/deal.gd")

const STEPS := 3
const STAND := 1.0          # [ASSUMPTION] seconds of standing still that take a find or lie down; no note names a button
const STILL := 0.2          # slower than this is standing still, as the pack's quiet cat in main.gd
const REACH := 0.6          # [ASSUMPTION] this near the middle of its tile, Tux is on a thing
const GIVES := 1.5          # [ASSUMPTION] with the big fish he only has to come this near to a cat's place: the owner stood there and it "is not passing", "it must take fish on impact"
const BESIDE := 0.9         # [ASSUMPTION] how far from the leader's feet the big fish lies
const CARRIES := 3           # [ASSUMPTION] small fish in his mouth at most. The owner: "having 20 fish is too much, there is no challenge left"
const LEADER := "leader"
const TUX := "tux"
const GROUND := "ground"

signal light_changed(left: int)
signal dusk
signal fish_changed(small: int, big: bool)
signal find_taken(find: Dictionary, where: Vector3)
signal ham_eaten(ham: Dictionary, where: Vector3)
signal milk_drunk
signal refused(what: String)      # he stands on "milk" with every heart whole, or on a "fish" with his mouth full
signal big_fish_taken
signal won(place: Dictionary)

var light := 0
var small_fish := 0
var has_big: bool:
	get:
		return _holder == TUX

var _town
var _cat: CharacterBody3D
var _pack: Node3D
var _leader: Node3D
var _things: Array = []     # what lies in the town: {what, at, node, find, bait, off}
var _beds: Array = []       # the sleeping places open today
var _holder := ""           # who has the big fish
var _big: Node3D            # the big fish while it lies on the ground
var _big_off := false       # Tux has stood somewhere else since it was laid down
var _taken := false         # it has been picked up once
var _won := false
var _hurt := false
var home_yet := func(_tag: String) -> bool: return true      # is the cat of that place there? If not, Tux lies down alone: that takes a second
var _wall := 0              # the heaviest gate between home and today's leader
var _still := 0.0           # seconds Tux has stood still


## A new morning, or the same one again. Call it after pack.start(), which makes new dogs.
## `_dressed` is not needed: the dresser draws no fish, milk or finds, so they are drawn here.
func start(town, stage: Dictionary, cat: CharacterBody3D, pack: Node3D, _dressed: Dictionary = {}, eaten := 0) -> void:
	for thing: Dictionary in _things:
		thing.node.queue_free()
	_things = []
	if _big != null:
		_big.queue_free()
		_big = null
	_town = town
	_cat = cat
	_pack = pack
	if not pack.bait_eaten.is_connected(_bait_eaten):
		pack.bait_eaten.connect(_bait_eaten)
	light = STEPS
	small_fish = 0          # [ASSUMPTION] no small fish is kept from one day to the next
	_taken = false
	_won = false
	_hurt = false
	_still = 0.0
	cat.carry = false
	for what: String in ["fish", "milk"]:
		for row: Dictionary in stage[what]:
			_lay(what, _middle(row))
	for row: Dictionary in stage.finds:
		_lay("find", _middle(row), row)
	for gate: Dictionary in stage.gates:              # [ASSUMPTION] what the big tomcat's 6 is for: the kitten's milk, at the back of its porch
		if gate.hole:
			_lay("milk", Vector3(gate.x + 1.5, town.top[gate.tiles[0]], gate.z + 0.45))
	_wall = Deal.needs(stage.gates, town.things_of(["home"])[0].x, stage.leader.x)
	for row: Dictionary in stage.hams:                # `eaten`: how many of them are gone, and he eats them in order
		if int(row.which) > eaten:
			_lay("ham", _middle(row), row)
	# dusk note, rule 2: the old cat's hollow on the first day, the kitten's hole after that
	_beds = town.things_of(["sleep"]).filter(func(bed: Dictionary) -> bool: return bed.tag != ("kitten" if stage.day == 0 else "old"))
	_leader = null
	_holder = ""
	for dog: Node3D in pack.dogs:
		if dog.kind == "leader" and dog.id == stage.leader.row:
			_leader = dog
			_holder = LEADER
			dog.look.feel.carry = true
	light_changed.emit(light)
	fish_changed.emit(small_fish, has_big)


## A small fish is eaten and not laid down.
func eat() -> void:
	small_fish -= 1
	Sound.play("tongue_on_tin", _cat.position)
	fish_changed.emit(small_fish, has_big)


## Spends one step. The day does it itself for a find.
func spend(_why: String) -> bool:
	if light == 0:
		return false
	_set_light(light - 1)
	return true


func offer_milk(hurt: bool) -> void:
	for thing: Dictionary in _things:
		thing.off = thing.off or (thing.what == "milk" and hurt and not _hurt)      # he may be standing on it
	_hurt = hurt


func drop_bait() -> bool:
	if small_fish == 0 or not _cat.is_on_floor():
		return false
	small_fish -= 1
	var thing := _lay("fish", _cat.position)
	thing.bait = true
	thing.off = false
	_pack.bait(thing.at)
	Sound.play("fish_on_stone", thing.at)
	fish_changed.emit(small_fish, has_big)
	return true


## In the air he keeps it.
func put_down() -> void:
	if has_big and _cat.is_on_floor():
		lay_down(_cat.position)


## A fight begins: it falls from his mouth onto the ground there (fight rule 22: it is free).
func lay_down(at: Vector3) -> void:
	_cat.carry = false
	_lay_big(at)
	fish_changed.emit(small_fish, false)


## And after the fight he has it again, wherever he stands.
func take_up() -> void:
	if _holder == GROUND and _taken:
		_take_big()


## Fight rule 24. [ASSUMPTION] the leader drops the big fish and no small one.
func dog_flat(dog: Node3D) -> void:
	if dog != _leader:
		_lay("fish", Vector3(dog.position.x, dog.home_y, dog.position.z))
		return
	if _holder == LEADER:
		_drop_from_leader()
	_leader = null          # it never picks the fish up again


func _physics_process(dt: float) -> void:
	if _cat == null or _won:
		return
	_leader_eats()
	var slow := Vector2(_cat.velocity.x, _cat.velocity.z).length() < STILL
	_still = _still + dt if slow and _cat.is_on_floor() else 0.0
	if _holder == GROUND and _cat.is_on_floor():
		if not _on(_big.position):
			_big_off = true
		elif _big_off:
			_take_big()
			return
	if has_big and _cat.is_on_floor():
		for bed: Dictionary in _beds:
			var gap := _cat.position - _middle(bed)
			if (home_yet.call(bed.tag) and Vector2(gap.x, gap.z).length() <= GIVES and absf(gap.y) < 1.0) or (_still >= STAND and _on(_middle(bed))):
				_won = true
				won.emit(bed)
				return
	for thing: Dictionary in _things:
		if not _on(thing.at):
			thing.off = thing.off or _cat.is_on_floor()
		elif thing.off and _take(thing):
			return          # a listener may have started the morning again


## Rule 9: the leader lays the fish down while it eats, and takes it up again if nobody took it.
func _leader_eats() -> void:
	if not is_instance_valid(_leader):
		return
	# its mind is "eat" from the moment it smells the bait; the fish leaves its mouth once it is there and eating
	if _holder == LEADER and _leader.mind == "eat" and _leader.look.feel.state == "eat":
		_drop_from_leader()
	elif _holder == GROUND and not _taken and _leader.mind != "eat" and _leader.down == "":
		_big.queue_free()
		_big = null
		_holder = LEADER
		_leader.look.feel.carry = true


func _drop_from_leader() -> void:
	_leader.look.feel.carry = false
	var feet := Vector3(_leader.position.x, _leader.home_y, _leader.position.z)
	var at := feet
	for side: Vector3 in [Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD]:     # toward the camera first
		var p := feet + side * BESIDE
		var y := Collide.height_at(_town, p.x, p.z, feet.y + 0.5)
		if absf(y - feet.y) < 0.1:              # false where there is no ground
			at = p
			break
	_lay_big(at)


func _lay_big(at: Vector3) -> void:
	_holder = GROUND
	_big_off = false        # so a cat thrown up by the leader does not end the light by falling on the fish
	_big = _sign(Animal.fish(0.62), 0.9)
	_big.position = at
	Sound.play("fish_on_stone", at)


func _take_big() -> void:
	var at := _big.position
	_big.queue_free()
	_big = null
	_holder = TUX
	_cat.carry = true
	_still = 0.0
	Fx.pick(self, at)
	Sound.play("tick", at)
	fish_changed.emit(small_fish, true)
	if _taken:
		return
	_taken = true
	big_fish_taken.emit()
	if light > 0:           # rule 7: steps not spent are lost
		_set_light(0)


## False when the thing stays where it is.
func _take(thing: Dictionary) -> bool:
	match thing.what:
		"milk":
			if not _hurt:
				return _refuse(thing)
		"fish":
			if small_fish >= CARRIES:
				return _refuse(thing)
		"find":
			if _still < STAND or light == 0:
				return false
		"ham":
			if _still < STAND:
				return false
	_things.erase(thing)
	thing.node.queue_free()
	Fx.pick(self, thing.at)
	match thing.what:
		"fish":
			if thing.bait:
				_pack.baits.erase(thing.at)
			small_fish += 1
			Sound.play("tick", thing.at)
			fish_changed.emit(small_fish, has_big)
		"milk":
			Sound.play("tongue_on_tin", thing.at)
			milk_drunk.emit()
		"find":
			Sound.play("find_taken", thing.at)
			spend("find")
			find_taken.emit(thing.find, thing.at)
		"ham":
			Sound.play("find_taken", thing.at)
			spend("ham")                     # story: "taking a find that makes you stronger" moves the sun
			ham_eaten.emit(thing.find, thing.at)
	return true


## It stays where it is, and says so once each time he steps on it.
func _refuse(thing: Dictionary) -> bool:
	thing.off = false
	refused.emit(thing.what)
	return false


## Where the next ham hangs, or null.
func ham() -> Variant:
	for thing: Dictionary in _things:         # they were laid in order
		if thing.what == "ham":
			return thing.at
	return null


func _set_light(left: int) -> void:
	light = left
	Sound.play("light_spent")
	light_changed.emit(light)
	if light == 0:
		# [ASSUMPTION] a ham goes with the finds, but for one that opens the way to today's leader: without it the day could not be won
		for thing: Dictionary in _things.filter(func(t: Dictionary) -> bool: return t.what == "find" or (t.what == "ham" and int(t.find.which) + Deal.STRENGTH[0] > _wall)):
			thing.node.queue_free()
			_things.erase(thing)
		dusk.emit()


func _bait_eaten(where: Vector3) -> void:
	for thing: Dictionary in _things:
		if thing.bait and thing.at == where:
			thing.node.queue_free()
			_things.erase(thing)
			return


func _on(at: Vector3) -> bool:
	var d := _cat.position - at
	return absf(d.x) <= REACH and absf(d.z) <= REACH and d.y > -0.3 and d.y < REACH


static func _middle(row: Dictionary) -> Vector3:
	return Vector3(row.x + row.w * 0.5, row.y, row.z + row.d * 0.5)


# ---------- the drawing ----------

func _lay(what: String, at: Vector3, find := {}) -> Dictionary:
	var body: Node3D
	match what:
		"fish":
			body = Animal.fish(0.5, false)
		"milk":
			body = Node3D.new()
			Look.box(body, Vector3(0.3, 0.4, 0.3), Vector3.ZERO, Look.MILK)
			Look.prism(body, Vector3(0.3, 0.16, 0.3), Vector3(0, 0.28, 0), Look.TEAL)
		"find":
			body = Node3D.new()                 # build note, rule 8: it wears its mark. [ASSUMPTION] the three shapes
			match find.mark:
				"hit": Look.ball(body, Vector3(0.42, 0.42, 0.42), Vector3.ZERO, Look.PAPER)
				"leap": Look.cone(body, Vector3(0.42, 0.5, 0.42), Vector3.ZERO, Look.PAPER)
				"push": Look.box(body, Vector3(0.4, 0.4, 0.4), Vector3.ZERO, Look.PAPER)
		"ham":                                  # on the bone, with a cream rind and a string round it
			body = Node3D.new()
			var tilt := {"rot": Vector3(0, 0, 0.5)}
			Look.ball(body, Vector3(0.72, 0.52, 0.5), Vector3(0, 0.1, 0), Look.BRICK, tilt)
			Look.ball(body, Vector3(0.4, 0.42, 0.52), Vector3(-0.2, 0.0, 0.0), Look.PAPER, tilt)
			Look.bar(body, Vector3(0.26, 0.24, 0), Vector3(0.52, 0.38, 0), 0.1, Look.PAPER)
			Look.ball(body, Vector3(0.15, 0.15, 0.15), Vector3(0.52, 0.44, 0), Look.PAPER)
			Look.ball(body, Vector3(0.15, 0.15, 0.15), Vector3(0.58, 0.34, 0), Look.PAPER)
	var thing := {"what": what, "at": at, "node": _sign(body, 0.7), "find": find, "bait": false, "off": true}
	thing.node.position = at
	_things.append(thing)
	return thing


## The kit's sign over everything that can be picked up: three marigold ticks that throb.
func _sign(body: Node3D, high: float) -> Node3D:
	var p := Pickup.new()
	body.position.y += 0.25
	p.add_child(body)
	Look.shadow(p, Vector2(0.6, 0.4))
	p.ticks = Node3D.new()
	p.ticks.position.y = high
	p.add_child(p.ticks)
	for k: float in [-1.0, 0.0, 1.0]:
		Look.box(p.ticks, Vector3(0.06, 0.18, 0.06), Vector3(k * 0.16, 0.04 * (1.0 - absf(k)), 0), Look.MARIGOLD, {"rot": Vector3(0, 0, -k * 0.5), "shadow": false})
	add_child(p)
	return p
