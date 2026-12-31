extends Node3D
## The dogs of one dealt day. See README.md for how the game calls it.

const Dog := preload("res://game/dogs/dog.gd")
const Ground := preload("res://game/dogs/ground.gd")
const TownScript := preload("res://levels/town.gd")

const BARK := 8.0          # [ASSUMPTION] a bark carries as far as a crash (dogs note, rule 6)
const HUNTERS := 5         # the opening's pack: "last_pack" in levels/deal.gd, the number that stands on the road on the last day
const MUSTER := 1.0        # [ASSUMPTION] seconds between two looks at which dogs are nearest to the hunted cat
const KEEPS := 6.0         # [ASSUMPTION] a dog that hunts already counts as this many tiles nearer, so two do not swap places every second

signal noticed(dog)
signal bit(dog)             # the bite landed on the watched cat; the dog is frozen until the game lets it go
signal bait_eaten(where)
signal mustered            # the opening's hunters were picked again

var dogs: Array = []
var town: TownScript
var ground: Ground
var cat: CharacterBody3D
var quiet := Callable()
var passes: Array = []      # the cats a dog on its round lets pass while it is calm: Tux and the old cat
var calm := Callable()      # the game sets it: true while Tux walks beside the old cat at his pace, and then no dog chases
var hides := {}             # the tiles where a low cat is not seen
var baits: Array = []       # where small fish lie
var carried := false        # the watched cat has the big fish in his mouth: the game sets it

var _beside: Node3D         # the hound that sleeps beside a leader that is never alone
var _hunting := false
var _next := 0.0            # seconds until the hunters are picked again
var _to_come: Array = []    # the pack that comes out when the big fish is taken


## `t` already holds `stage` (Deal.apply was called) and its solid ground is built.
func start(t: TownScript, stage: Dictionary) -> void:
	for dog: Node in dogs:
		dog.queue_free()
	dogs = []
	baits = []
	carried = false
	_hunting = false
	town = t
	hides = {}
	for th: Dictionary in town.things_of(["hide", "hull"]):      # a boat on trestles is one too: the cat on top of it is not low
		for z in th.d:
			for x in th.w:
				hides[town.idx(th.x + x, th.z + z)] = true
	ground = Ground.new()
	ground.build(town, {"push": 0})
	for d: Dictionary in stage.dogs + stage.last:
		_add(d)
	var boss: Dictionary = stage.leader.duplicate()    # the deal gives the leader a post and no round
	var post := Vector2i(boss.x, boss.z)
	if boss.get("trait", "") == "under cover":
		post = boss.cover
	boss.merge({"how": "guard", "round": [post]})
	_add(boss)
	_beside = null
	if boss.get("trait", "") == "never alone":
		_add_beside(post)
	_to_come = stage.pack.duplicate()


func watch(cat_body: CharacterBody3D, is_quiet: Callable) -> void:
	cat = cat_body
	quiet = is_quiet


## [ASSUMPTION] the radius is a straight line in all three directions, so a terrace up or down counts.
func noise(where: Vector3, radius: float) -> void:
	for dog: Dog in dogs:
		dog.hear(where, radius)


## A dog has noticed the cat: the calm dogs near it come to where it stands. [ASSUMPTION] a sleeping dog sleeps on.
func bark(from: Node3D) -> void:
	for dog: Dog in dogs:
		if dog != from and dog.mind != "sleep":
			dog.hear(from.global_position, BARK)


## The end of the opening (story, "The last day": "the noise brings the pack"): the HUNTERS standing dogs with the shortest
## road to the cat come down the streets for him, and the rest walk their rounds. When one is down or left behind, the next
## nearest takes its place, so nobody outruns the pack. The leader keeps the road. `false` calls them off.
func hunt(on := true) -> void:
	_hunting = on
	if on:
		_muster()
		return
	for dog: Dog in dogs:
		dog.hunt = false
		if dog.down == "":
			dog.frozen = false
			dog.go_home()


func _physics_process(dt: float) -> void:
	_next -= dt
	if _hunting and _next <= 0.0:
		_muster()


func _muster() -> void:
	_next = MUSTER
	var up: Array = dogs.filter(func(d: Dog) -> bool: return d.kind != "leader" and d.down == "")
	var gaps: Array = ground.gaps(cat.global_position, up.map(func(d: Dog) -> Vector3: return d.global_position))
	var far := {}
	for i in up.size():
		far[up[i]] = 0.0 if up[i].mind == "spring" else gaps[i] - (KEEPS if up[i].hunt else 0.0)
	up.sort_custom(func(a: Dog, b: Dog) -> bool: return far[a] < far[b])
	for i in up.size():
		var was: bool = up[i].hunt
		up[i].hunt = i < HUNTERS
		if was and not up[i].hunt:
			up[i].go_home()
	mustered.emit()


## The leader was hit: the hound that sleeps beside it wakes.
func wake() -> void:
	if is_instance_valid(_beside):
		_beside.wake()


## The hound of a leader that is never alone. [ASSUMPTION] it lies on the next tile and is a plain 8. The deal has no row for it, so its id is none of the deal's.
func _add_beside(post: Vector2i) -> void:
	for step: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT]:
		var at := post + step
		if ground._dog_node(at.x, at.y) >= 0 and town.ground[town.idx(at.x, at.y)] == town.ground[town.idx(post.x, post.y)]:
			_add({"row": -2, "kind": "hound", "n": Dog.M.DOG.hound.n, "how": "sleep", "round": [at]})
			_beside = dogs[-1]
			return


## Rule 9. [ASSUMPTION] they appear at the start of their rounds.
func fish_taken() -> void:
	for d: Dictionary in _to_come:
		_add(d)
		dogs[-1].follows = true                        # "Done means" 6: the pack follows
	_to_come = []


## A small fish lies here: dogs that see it or come near walk over and eat.
func bait(where: Vector3) -> void:
	baits.append(where)


func eaten(where: Vector3) -> void:                    # two dogs may eat the same fish: the first to finish ends it
	if where in baits:
		baits.erase(where)
		bait_eaten.emit(where)


## The round a dealt dog walks, tile by tile, as dog.gd makes it. For the marks a death writes on the town.
func round_of(dealt: Dictionary) -> PackedVector3Array:
	var tile := func(c: Vector2i) -> Vector3: return Vector3(c.x + 0.5, town.ground[town.idx(c.x, c.y)], c.y + 0.5)
	var out := PackedVector3Array([tile.call(dealt.round[0])])
	for k in range(1, dealt.round.size()):
		out.append_array(ground.way_tiles(out[-1], tile.call(dealt.round[k])))
	return out


func _add(dealt: Dictionary) -> void:
	var dog := Dog.new()
	dog.setup(dealt, self)
	add_child(dog)
	dogs.append(dog)
