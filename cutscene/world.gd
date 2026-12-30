extends RefCounted
## What a cut-scene asks of the game. The game makes one class that extends this file and hands it to the
## director; the demo's is cutscene/demo/demo_world.gd. Every function here has a harmless default, so a
## game can start with two or three of them and add the rest as its town grows.
##
## What the player gets from it: the cut-scene is played by the game's own town, so the tin, the dogs and
## the kitten they see are the ones of their own month.

const DIALS: Array[String] = ["sun", "tin", "kitten", "dogs", "thin", "back", "shade", "signs"]


## The look kit's animal with this name ("tux", "kitten", "old", "dog1"...), or null if it is not in town.
func actor(_name: String) -> Node3D:
	return null


## Where an animal stands at this mark, as a Vector3 at the height of its feet, or null for no such mark.
func mark(_name: String) -> Variant:
	return null


## Every wall and roof of the town as a box. The camera travels over them and never through one.
func solids() -> Array[AABB]:
	return []


## The camera the game plays with. The cut-scene starts from where it stands and gives the picture back to it.
func game_camera() -> Camera3D:
	return null


## The frame the next day starts from: {"at": where the camera stands, "look": the point it looks at, "fov": degrees}.
func day_pose() -> Dictionary:
	return {}


## Where a dial stands now. The dials:
##   sun     degrees: 0 noon, -90 sunrise, 90 sunset; past either end it sweeps on through more days
##   tin     0 empty to 1 full
##   kitten  0 the first morning to 1 almost Tux's size
##   dogs    how many dogs are in the lanes
##   thin    0 fat to 1 thin
##   back    1 while time runs backwards (cloth, birds and water should run backwards too), else 0
func dial(_name: String) -> float:
	return 0.0


## Turns a dial. It is called every frame while a beat moves it, so it must be cheap.
func set_dial(_name: String, _value: float) -> void:
	pass


## Draws a number over a place. `key` names it, so the same call again moves or changes it.
## `shown` runs from 0 (not there) to 1 (risen). `pale` runs from 0 (a number of today, bright) to 1 (one of
## the three old numbers at the edge of town, faded).
func number(_key: String, _at: Vector3, _value: int, _pale: float, _shown: float) -> void:
	pass
