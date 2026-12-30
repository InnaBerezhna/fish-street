extends SceneTree
## One month on one seed, told as a short story.
##   godot --headless --path . --script res://balance/story.gd -- --seed 7 --bot fighter --skill 0.6 --dusk favoured --rules notes
## --bot is one of: first, roofs, fighter, sneak, learner. --dusk is plan:OTG, same:T, favoured, fit or random.

const Rules := preload("res://balance/rules.gd")
const Month := preload("res://balance/month.gd")
const Bots := preload("res://balance/bots.gd")


func _initialize() -> void:
	var a := {"seed": "7", "bot": "fighter", "skill": "0.6", "dusk": "favoured", "rules": "notes", "way": ""}
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i].begins_with("--") and a.has(args[i].substr(2)):
			a[args[i].substr(2)] = args[i + 1]
	var R: Dictionary = Rules.lab() if a["rules"] == "lab" else Rules.notes()
	var changes := {}
	if a["way"] != "":
		changes["way"] = a["way"]
	var bot: Dictionary = Bots.make(a["bot"], float(a["skill"]), a["dusk"], changes)
	var lines: Array = []
	var res: Dictionary = Month.play(int(a["seed"]), bot, R, 0, lines)
	print("A month, as played by the bot \"%s\" (skill %.1f, dusk: %s, building for: %s), under the %s rules." % [a["bot"], float(a["skill"]), a["dusk"], bot["way"], R["set"]])
	for l: String in lines:
		print(l)
	print("")
	print("The end card: %s. Walked out with Tux: %s. Mornings: %d (4 is a month without a death). Deaths: %d, of which blank: %d. Minutes played: %d." % [
		_ending(res), "the kitten" + ("" if res["with"] == "" else " and " + Month.CAT_NAME[res["with"]]) if res["out"] else "nobody",
		res["mornings"], res["deaths"], res["blanks"], int(res["minutes"])])
	print("Nights: %s. Finds kept: %s. Scar: %s. The kitten learned: %s." % [", ".join(res["slept"]), ", ".join(res["row"]), res["scar"], ", ".join(res["learned"])])
	quit(0)


func _ending(res: Dictionary) -> String:
	match String(res["ending"]):
		"road": return "Tux got out by the road"
		"wall": return "Tux got out over the sea wall"
		"shutter": return "Tux got out under the shutter"
		"kitten": return "Tux stayed, and the kitten got out"
		"corner": return "Tux stayed, and the kitten sits at the corner"
	return "the month was given up"
