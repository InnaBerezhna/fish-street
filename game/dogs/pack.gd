extends Node3D
## The dogs of one dealt day. See README.md for how the game calls it.

const Dog := preload("res://game/dogs/dog.gd")
const Ground := preload("res://game/dogs/ground.gd")
const TownScript := preload("res://levels/town.gd")

signal noticed(dog)
signal bit(dog)             # the bite landed on the watched cat; the dog is frozen until the game lets it go
signal bait_eaten(where)

var dogs: Array = []
var town: TownScript
var ground: Ground
var cat: CharacterBody3D
var quiet := Callable()
var baits: Array = []       # where small fish lie
var carried := false        # the watched cat has the big fish in his mouth: the game sets it

var _to_come: Array = []    # the pack that comes out when the big fish is taken


## `t` already holds `stage` (Deal.apply was called) and its solid ground is built.
func start(t: TownScript, stage: Dictionary) -> void:
	for dog: Node in dogs:
		dog.queue_free()
	dogs = []
	baits = []
	carried = false
	town = t
	ground = Ground.new()
	ground.build(town, {"push": 0})
	for d: Dictionary in stage.dogs + stage.last:
		_add(d)
	var boss: Dictionary = stage.leader.duplicate()    # the deal gives the leader a post and no round
	boss.merge({"how": "guard", "round": [Vector2i(boss.x, boss.z)]})
	_add(boss)
	_to_come = stage.pack.duplicate()


func watch(cat_body: CharacterBody3D, is_quiet: Callable) -> void:
	cat = cat_body
	quiet = is_quiet


## [ASSUMPTION] the radius is a straight line in all three directions, so a terrace up or down counts.
func noise(where: Vector3, radius: float) -> void:
	for dog: Dog in dogs:
		dog.hear(where, radius)


## The end of the opening (story, "The last day": "the noise brings the pack"): every dog but the leader, which keeps
## the road, comes for the cat wherever he is and does not give up. `false` calls them off.
func hunt(on := true) -> void:
	for dog: Dog in dogs:
		dog.hunt = on and dog.kind != "leader"
		if not on and dog.down == "":
			dog.frozen = false
			dog.go_home()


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
