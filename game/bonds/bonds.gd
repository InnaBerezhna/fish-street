extends RefCounted
## Whose nights the month's three dusks were, and what they give. Rules only: nothing is drawn here.
## Rules: features/dusk-and-bonds/design.md, features/the-end/design.md rule 6. See README.md.
## Cats go by their kit names: "old", "kitten", "tom", "grey".

const CATS := ["old", "kitten", "tom", "grey"]
const STORY := {"old": "old_cat", "kitten": "kitten", "tom": "tomcat", "grey": "grey", "": "nobody"}   # cutscene/months.gd
const GIVES := {"old": ["marks"], "kitten": ["cap", "first"], "tom": ["walks", "heart"], "grey": ["walks", "stays"]}   # rule 8: one night, two nights
const CANNOT := {"road": "", "wall": "tom", "shutter": "grey"}      # the end, rule 3
const LAST_DUSK := 3
const HEARTS := 3

var nights: Dictionary:           # cat -> 0, 1 or 2; 2 means two or more
	get: return _nights(LAST_DUSK)

var _dusks := {}                  # day -> the cat whose night it was, "" for nobody


## Tux lay down on day 1, 2 or 3. `tag` is place.tag from day.won. `emptied`: a loud fight drove the cat away (rule 5).
func dusk(day: int, tag: String, emptied := false) -> Dictionary:
	assert(day >= 1 and day <= LAST_DUSK)
	var cat := "tom" if tag == "tomcat" else tag
	assert(cat == "" or cat in CATS)
	# rule 2: the hollow is a place on the first day only, the kitten's hole after it
	if emptied or cat == ("kitten" if day == 1 else "old"):
		cat = ""
	var before := gone()
	_dusks[day] = cat
	var n: int = nights.get(cat, 0)
	var gives: Array = []
	if cat != "" and _nights(day - 1)[cat] < GIVES[cat].size():       # a third night gives nothing new
		gives.append(GIVES[cat][n - 1])
	if gone() != before:
		gives.append("left")
	return {"cat": cat, "nights": n, "gives": gives}


## The grown cats that walk and fight beside Tux from that day's morning, with no act needed (rule 7).
func walks(day: int) -> Array:
	var had := _nights(day - 1)
	var away := _gone(day - 1)
	return ["tom", "grey"].filter(func(cat: String) -> bool: return had[cat] > 0 and not cat in away)


func hearts() -> int:
	return HEARTS + (1 if nights.tom == 2 else 0)


## The cats that have left town.
func gone() -> Array:
	return _gone(LAST_DUSK)


## The grown cat that had two nights, or "". It walks behind the kitten when Tux stays (the end, rule 14).
func kept() -> String:
	var n := nights
	return "tom" if n.tom == 2 else "grey" if n.grey == 2 else ""


## Who leaves town with Tux by "road", "wall" or "shutter". "" is no way: nobody.
func follows_out(way: String) -> Array:
	if way == "":
		return []
	var cat := kept()
	return ["kitten"] if cat in ["", CANNOT[way]] else ["kitten", cat]


## [ASSUMPTION] everyone still in town who does not follow, a cat with no night too. The cats of gone() are not in it.
func stays_behind(way: String) -> Array:
	var away := gone() + follows_out(way)
	return CATS.filter(func(cat: String) -> bool: return not cat in away)


## The keys of the story's month that the nights decide, with the story's names. `way`: the way out, once Tux is through it.
func story(way := "") -> Dictionary:
	var n := {}
	for cat: String in CATS:
		n[STORY[cat]] = nights[cat]
	var name_of := func(cat: String) -> String: return STORY[cat]
	return {
		"lay_against": STORY[_dusks.get(_dusks.keys().max(), "") if _dusks else ""], "nights": n, "left": gone().map(name_of),
		"way_out": way, "walks_out": follows_out(way).map(name_of),
	}


# Each cat's nights after the dusks up to and including this day's.
func _nights(day: int) -> Dictionary:
	var out := {}
	for cat: String in CATS:
		out[cat] = mini(2, _dusks.keys().filter(func(d: int) -> bool: return d <= day and _dusks[d] == cat).size())
	return out


func _gone(day: int) -> Array:
	var out: Array = []
	if day >= 1 and _dusks.has(1):                                      # rule 9
		out.append("old")
	# rule 10. [ASSUMPTION] a night a loud fight emptied at her place does not keep her
	if day >= LAST_DUSK and _dusks.has(LAST_DUSK) and _dusks[LAST_DUSK] != "grey" and _nights(LAST_DUSK).grey < 2:
		out.append("grey")
	return out
