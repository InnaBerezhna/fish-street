extends SceneTree
## Prints one seed's month as text.
##   godot --headless --path . --script res://levels/deal/show.gd -- --seed 7

const TownScript := preload("res://levels/town.gd")
const Deal := preload("res://levels/deal.gd")

var town := TownScript.new()


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var k := args.find("--seed")
	town.load_places()
	print(text(Deal.month(int(args[k + 1]) if k >= 0 and k + 1 < args.size() else 1, town)))
	quit()


func at(e: Dictionary) -> String:
	var p: Dictionary = town.places[e.place]
	return "%s %d,%d" % [p.name, int(e.x) - int(p.ox), int(e.z) - int(p.oz)]


func list(a: Array, f: Callable) -> String:
	return ", ".join(a.map(f)) if not a.is_empty() else "none"


func text(m: Dictionary) -> String:
	var out := "SEED %d\nThe ways out: " % m.seed
	out += list(m.ways.keys(), func(w: String) -> String: return "%s %d%s" % [w, m.ways[w].n, " (the trap: %d for a cat with two finds of its mark)" % m.ways[w].marked if m.ways[w].trap else ""])
	out += "\nThe kitten meets: over the roofs %s; along the ground %s; through the dogs %s\n" % [", ".join(m.kitten_ways.roofs), ", ".join(m.kitten_ways.ground), ", ".join(m.kitten_ways.dogs)]
	for s: Dictionary in m.stages:
		var L: Dictionary = s.leader
		out += "\n%s%s\n" % [String(s.name).to_upper(), ", wet" if s.wet else ", dry"]
		out += "  leader   %d at the %s (%s), weak to %s%s%s\n" % [L.n, L.post, at(L), L.weak, ", shrugs off %s" % L.shrug if L.shrug != "" else "", ", %s" % L["trait"] if L["trait"] != "" else ""]
		if s.name == "opening":
			out += "  the same dogs, troubles and gates as the last day below\n"
			continue
		for p in town.places.size():
			var here: Array = s.dogs.filter(func(g: Dictionary) -> bool: return g.place == p)
			if not here.is_empty():
				out += "  %-15s dogs: %s\n" % [town.places[p].name, list(here, func(g: Dictionary) -> String: return "%s %d %s (%s)" % [g.kind, g.n, {"round": "walks", "sleep": "sleeps", "guard": "sits"}.get(g.how, g.how), g.name])]
				out += "  %-15s roofs: %s\n" % ["", list(s.troubles.filter(func(t: Dictionary) -> bool: return t.place == p), func(t: Dictionary) -> String: return "%s at %d,%d" % [{"wire": "live wire", "tiles": "loose tiles"}.get(t.type, t.type), int(t.x) - int(town.places[p].ox), int(t.z) - int(town.places[p].oz)])]
		if not s.pack.is_empty():
			out += "  when the fish is taken: %s\n" % list(s.pack, func(g: Dictionary) -> String: return "%s %d (%s)" % [g.kind, g.n, g.name])
		if not s.last.is_empty():
			out += "  before the ways out: %s\n" % list(s.last, func(g: Dictionary) -> String: return "%s %d (%s)" % [g.kind, g.n, g.name])
		out += "  gates    %s\n" % list(s.gates, func(g: Dictionary) -> String: return "%s %s" % [at({"place": town.place_at(g.x, g.z), "x": g.x, "z": g.z}), ("stands open" if g.open else "shut, %d" % g.weight) + ("" if g.clear in ["", "door"] else ", clear by the %s" % g.clear)])
		if not s.finds.is_empty():
			out += "  finds    %s\n" % list(s.finds, func(f: Dictionary) -> String: return "%s%s at %s (%s)" % [f.id, " if %s" % f.cond if f.cond != "" else "", at(f), f.skill])
		out += "  food     %d small fish, %d milk, %d catnip; %d loose things\n" % [s.fish.size(), s.milk.size(), s.catnip.size(), s.loose.size()]
		if not s.trap.is_empty():
			out += "  trap     the fish at %s: %s lies by it\n" % [at(s.trap), s.trap.dog]
		if not s.grey_seat.is_empty():
			out += "  grey cat %s\n" % at(s.grey_seat)
	return out
