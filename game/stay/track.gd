extends Node
## How the month was played: where Tux spent his time, and which kinds of dog the kitten has finished.
## A child of the game's main scene for the whole month. See README.md.

const M := preload("res://levels/metrics.gd")

const SHARE := 0.4                # the end, rule 13: a way needs more than this much of his time
const LEDGE := 2                  # levels/nav.gd, layer(): a top 2 to 5 over its tile's ground is a ledge,
const ROOF := 6                   # and 6 or more a roof

var time := {"roofs": 0.0, "ledges": 0.0, "ground": 0.0, "dogs": 0.0}      # seconds
var kinds: Array = []             # the kinds of dog the kitten has finished this month
var fights := 0

var _on := "roofs"                # where he last had floor under him: home is a roof


func finished(kind: String) -> void:
	if not kinds.has(kind):
		kinds.append(kind)


func fight() -> void:
	fights += 1


## The way the kitten saw Tux take most: "roofs", "ground", "dogs", or "" when none had more than 40 percent.
## [ASSUMPTION] ledges are in the whole and are no way of their own: the note names three ways and no ledge.
func most() -> String:
	for way: String in ["roofs", "ground", "dogs"]:
		if time[way] > SHARE * _all():
			if time[way] >= maxf(maxf(time.roofs, time.ground), time.dogs):
				return way
	return ""


## Rows of [words, value] for the end card.
func played() -> Array:
	var rows: Array = []
	for row: Array in [["roofs", "of the time on the roofs"], ["ledges", "on the ledges"], ["ground", "on the ground"], ["dogs", "fighting dogs"]]:
		rows.append([row[1], "%d%%" % roundi(100.0 * time[row[0]] / maxf(_all(), 0.001))])
	rows.append(["fights", str(fights)])
	rows.append(["kinds of dog the kitten finished", str(kinds.size())])
	return rows


func _all() -> float:
	return time.roofs + time.ledges + time.ground + time.dogs


func _physics_process(dt: float) -> void:
	var game := get_parent()
	if game.opening:
		return                                         # the month starts after it
	if game.flow.fight != null:
		time.dogs += dt
		return
	var cat: CharacterBody3D = game.cat
	if not cat.control:
		return                                         # a cut-scene, or he lies down
	if cat.is_on_floor():
		_on = _where(game.town, cat.position)
	time[_on] += dt                                    # a jump belongs to the place it left


func _where(town: RefCounted, at: Vector3) -> String:
	var up: float = at.y - town.ground[town.idx(floori(at.x), floori(at.z))]
	return "roofs" if up > ROOF - M.STEP else ("ledges" if up > LEDGE - M.STEP else "ground")
