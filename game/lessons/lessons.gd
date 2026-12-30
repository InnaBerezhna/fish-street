extends Node
## What the kitten has learned this month. It learns a kind of dog by finishing ONE that a grown cat left for it;
## watching teaches nothing. Rules: the fight note 26 and 27, the build note 14, the cats note 9 to 11. See README.md.

const Rules := preload("res://game/rules/rules.gd")
const M := preload("res://levels/metrics.gd")

const NEEDED := 1                 # dogs of a kind it has to finish ("a kind of dog it has finished once")
const NEAR := M.JOIN_R            # [ASSUMPTION] the notes give no distance: what is near enough for a fight is near enough to see and to reach
const UP := 3.0                   # cats note: the highest step it follows
const WIGGLE: Array[float] = [3.0, 3.0, 1.0]     # [ASSUMPTION] seconds by dusks passed, from cut-scenes 03 and 04: far too long, then as long as Tux

signal went_for(dog_body: Node3D)                        # it wiggles now: bring it to the dog
signal done(dog_body: Node3D)                            # it pounced: the dog is flat now
signal learned(kind: String, seen: int, needed: int)     # a new kind, today: the mark over the kitten
signal finished(kind: String)                            # the day reached its dusk: the kind is written for the month

var kinds: Array = []             # written for the month
var today: Array = []             # finished today: lost if Tux dies before dusk
var caps := 0                     # [ASSUMPTION] one for each night that gives one, not one for each of the 30 days
var seen := {}                    # kind -> how often it watched Tux hit one. It decides nothing
var first := false                # its two nights: a left dog is finished at once

var _kitten: Node3D
var _dusks := 0
var _seen_at_dusk := {}
var _queue: Array = []            # the dogs left for it, one after another
var _morning := 0                 # a wiggle begun before a new morning ends in nothing


## Each morning, and again after a death. `_tux` is not needed yet.
func start(kitten_body: Node3D, _tux: Node3D) -> void:
	died()
	_kitten = kitten_body


## Tux dropped a dog ("flat" or "back") at `where`.
func saw(what: String, kind: String, where: Vector3) -> void:
	if what in ["flat", "back"] and is_instance_valid(_kitten) and Rules.flat_dist(_kitten.position, where) <= NEAR:
		seen[kind] = seen.get(kind, 0) + 1


## Can the kitten finish this dog: on its back, 2 or less left, and within its reach?
func can(dog: Node3D, n: int) -> bool:
	return is_instance_valid(_kitten) and dog.down == "back" and n > 0 and n <= Rules.KITTEN_LEFT \
		and Rules.flat_dist(_kitten.position, dog.position) <= NEAR and dog.position.y - _kitten.position.y <= UP


## A dog was left on its back with `n` to go. True: it is the kitten's, so keep it down until `done`.
func left(dog: Node3D, kind: String, n := Rules.KITTEN_LEFT) -> bool:
	if not can(dog, n):
		return false
	if _queue.any(func(job: Array) -> bool: return job[0] == dog):
		return true
	_queue.append([dog, kind])
	if _queue.size() == 1:
		_work()
	return true


## Every dusk, also when the night was not the kitten's: then with [].
func night(gives: Array) -> void:
	_dusks += 1
	if "cap" in gives or "first" in gives:       # its second night is a night in the hole too
		caps += 1
	first = first or "first" in gives
	_seen_at_dusk = seen.duplicate()
	var new := today
	today = []
	kinds.append_array(new)
	for kind: String in new:
		finished.emit(kind)


## Tux died before dusk: the kitten has not learned what it did today. Kinds, caps and nights stay.
func died() -> void:
	_morning += 1
	_queue.clear()
	today = []
	seen = _seen_at_dusk.duplicate()


func _work() -> void:
	var morning := _morning
	while not _queue.is_empty():
		var dog: Variant = _queue[0][0]           # untyped: the body may be freed while it waits
		var kind: String = _queue[0][1]
		if is_instance_valid(dog) and dog.down == "back":
			went_for.emit(dog)
			if not first:
				var wait := WIGGLE[mini(_dusks, WIGGLE.size() - 1)]
				_kitten.look.crouch(wait)
				await get_tree().create_timer(wait, false).timeout
				if morning != _morning:
					return
			if is_instance_valid(dog) and dog.down == "back":      # it may have got up, or Tux took it
				_kitten.look.feel.act("pounce")
				_finish(kind)
				done.emit(dog)
		if morning != _morning:
			return
		_queue.pop_front()


func _finish(kind: String) -> void:
	if kind == "leader" or kind in kinds or kind in today:         # [ASSUMPTION] a leader is no kind to learn, as in balance/fight.gd
		return
	today.append(kind)
	learned.emit(kind, NEEDED, NEEDED)
