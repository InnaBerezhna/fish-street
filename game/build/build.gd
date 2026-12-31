extends RefCounted
## The finds Tux keeps, what they add to Hit, Leap and Push, and catnip. Rules 7 to 13 of features/build/design.md.
## Plain rules: no nodes, no drawing. One of these lasts one month.

const KEPT := 3
const WORTH := [0, 1, 4, 7]                    # what 0, 1, 2 and 3 finds of one mark add
const MARK_OF := {"road": "hit", "wall": "leap", "shutter": "push"}
const CATNIP := 3
const SECONDS := 12.0
const TURNS := 2

var finds: Array = []                          # at most three, in slot order, the oldest first

const HAM := 10                                # [ASSUMPTION] what one ham adds to Push: the next wall's gates wear 10 more (levels/deal.gd, STRENGTH)

var hams := 0                                  # [ASSUMPTION] the hams he has eaten this month. They take no slot

var _morning: Array = []                       # the finds he woke with
var _seconds := 0.0
var _turns := 0


## Keeps a find. With three kept, the one in `slot` is dropped for it and is gone (rule 11).
# [ASSUMPTION] No note says which one goes when the player is not asked: the oldest.
func take(find: Dictionary, slot := 0) -> Dictionary:
	var dropped: Dictionary = finds.pop_at(slot) if finds.size() >= KEPT else {}
	finds.append(find)
	return {"kept": true, "dropped": dropped}


## What the finds, and catnip, add to "hit", "leap" or "push" now. The scar and Push's own 2 are not in it.
func number(mark: String, now := {}) -> int:
	var count := finds.filter(func(f: Dictionary) -> bool: return f.mark == mark and counts(f, now)).size()
	# [ASSUMPTION] "Tux's number" of rule 13 is the number of his hits, so catnip adds to Hit and to nothing else.
	# [ASSUMPTION] By the last day the food is long gone and he is hungry again: a ham opens the gates of the month and no way out of it (rule 20).
	return WORTH[count] + (nip() if mark == "hit" else 0) + (hams * HAM if mark == "push" and not now.get("last", false) else 0)


## What of his Push is in a batted thing's hit. [ASSUMPTION] A ham moves gates and crates, and counts 1 in a hit: 10 would end every fight.
func batted(now := {}) -> int:
	return number("push", now) - (0 if now.get("last", false) else hams * (HAM - 1))


## Whether a find's condition holds now (rule 12).
func counts(find: Dictionary, now := {}) -> bool:
	match String(find.cond):
		"": return true
		"alone": return not now.get("beside", false)
		"pack": return now.get("beside", false)
		"wet": return now.get("wet", false)
		"dry": return not now.get("wet", false)
	push_error("a find with an unknown condition: %s" % find.cond)
	return false


## Tux eats catnip: catnip(Build.SECONDS) in the street, catnip(Build.TURNS) in a fight. A whole number is turns.
func catnip(seconds_or_turns: Variant) -> void:
	_seconds = 0.0 if seconds_or_turns is int else float(seconds_or_turns)
	_turns = seconds_or_turns if seconds_or_turns is int else 0


## What catnip adds at this moment: 3 or 0.
func nip() -> int:
	return CATNIP if _seconds > 0.0 or _turns > 0 else 0


## Time passes in the street. Never call it in a fight.
func tick(dt: float) -> void:
	_seconds = maxf(0.0, _seconds - dt)
	_turns = 0                                  # [ASSUMPTION] turns left over end with the fight


## A turn of Tux's ends in a fight. What was left of the seconds is two turns, and this was the first (fight rule 21).
func turn() -> void:
	if _seconds > 0.0:
		_seconds = 0.0
		_turns = TURNS
	_turns = maxi(0, _turns - 1)


## The same morning again: what he took today lies in the town again, and what he dropped for it is back.
## [ASSUMPTION] A ham stays eaten, like the scar (the owner's play: "why my 4 from previous round did not save?"): a death keeps what is in his body.
func died() -> void:
	finds = _morning.duplicate()
	catnip(0)


## The fish is home: the finds of this day are his for the month. [ASSUMPTION] And a find that he won a day with needs no condition
## any more. The owner: "add the powerup that is brought up from level to level if I beat the day with it".
func day_won() -> void:
	finds = finds.map(func(f: Dictionary) -> Dictionary: return f.merged({"cond": ""}, true))
	_morning = finds.duplicate()
	catnip(0)


## Whether the month's mark ("road", "wall" or "shutter", as the deal names it) makes its way higher (rule 18).
# [ASSUMPTION] A find he holds is held, whether or not its condition holds. The balance model counts only those that hold.
func marked(mark_of_month: String) -> bool:
	return finds.filter(func(f: Dictionary) -> bool: return f.mark == MARK_OF[mark_of_month]).size() >= 2
