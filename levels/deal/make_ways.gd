extends "res://levels/checks/deal_checks.gd"
## Writes levels/deal/ways.gd: for every leader's post and every ham's spot, and for each set of gates that Tux can go through, the quickest
## ground way and the quickest roof way from home. The deal puts trouble on them. Run it after the map changes.
##   godot --headless --path . --script res://levels/deal/make_ways.gd

func _initialize() -> void:
	town.load_places()
	months.append(Deal.month(1, town))                      # one shows every set of gates: the day says what Tux can open, and no seed does
	_build_maps()
	var out := "extends RefCounted\n## Written by levels/deal/make_ways.gd from the map. Do not edit: run that script again.\n## \"post, open gates\": the quickest ground way, roof way and way of all from home, as x, z, height for each tile.\n\nconst WAYS := {\n"
	for gate: String in maps:
		var mp: Dictionary = maps[gate]
		for th: Dictionary in town.things_of(["ham"]):
			var at: int = mp.nav.node_at(th.x, th.z)
			var g := flat(mp.nav, way(mp, mp.home, at, 0))
			if not g.is_empty():
				out += "\t\"%s %s\": {\"ground\": %s,\n\t\t\"roofs\": %s,\n\t\t\"fast\": %s},\n" % [Deal.ham_name(th), gate, str(g).replace(" ", ""),
					str(flat(mp.nav, way(mp, mp.home, at, 2))).replace(" ", ""), str(flat(mp.nav, mp.nav.path(mp.nav.search([mp.home]).prev, at))).replace(" ", "")]
		for th: Dictionary in town.things_of(["leader"]) + town.things_of(["last"]).filter(func(l: Dictionary) -> bool: return l.kinds == "L"):
			var to := post_node(mp, {"day": 3 if th.type == "last" else 0, "leader": th})
			var g := flat(mp.nav, way(mp, mp.home, to, 0))
			if g.is_empty():                                # behind a gate this day's cat cannot open
				continue
			var r := flat(mp.nav, way(mp, mp.home, to, 2))
			var f := flat(mp.nav, mp.nav.path(mp.nav.search([mp.home]).prev, to))   # the quickest of all, whatever its layer
			var old_door: bool = months.any(func(m: Dictionary) -> bool: return Deal.doors(m.stages[1]) == gate)      # the first day, when the old cat's hollow is a place to sleep
			var eyes: Array = watchers(mp, {"day": 0 if old_door else 1, "leader": th}) if th.type == "leader" else []
			var tag: String = th.get("tag", th.get("name", ""))
			out += "\t\"%s %s\": {\"ground\": %s,\n\t\t\"roofs\": %s,\n\t\t\"fast\": %s,\n\t\t\"watch\": %s},\n" % [tag, gate, str(g).replace(" ", ""), str(r).replace(" ", ""), str(f).replace(" ", ""), str(eyes)]
			if gate == maps.keys()[0]:
				print("%s, doors open %s: ground way %d tiles, %.0f%% on the ground, passes %s" % [tag, gate, g.size() / 3, share(mp.nav, way(mp, mp.home, to, 0), 0) * 100.0, str(Deal.met(town.things_of(["dog"]), g, town).map(func(d: Dictionary) -> String: return d.name))])
				print("%s: roof way %d tiles, %.0f%% on the roofs, passes %s" % [tag, r.size() / 3, share(mp.nav, way(mp, mp.home, to, 2), 2) * 100.0, str(Deal.met_up(town.things_of(Deal.TROUBLES), r).map(func(t: Dictionary) -> String: return "%s %d,%d" % [t.type, t.x, t.z]))])
	for key: String in ["slip", "arcade", "quay", "hill", "road-leader"]:   # the roof ways in place tiles, for whoever builds the map
		var mp: Dictionary = maps[maps.keys()[0]]
		var th: Dictionary = (town.things_of(["leader", "last"]).filter(func(l: Dictionary) -> bool: return l.get("tag", l.get("name", "")) == key) + [{}])[0]
		if not th.is_empty():
			var r := flat(mp.nav, way(mp, mp.home, post_node(mp, {"day": 3 if key == "road-leader" else 0, "leader": th}), 2))
			var text := ""
			for i in range(0, r.size(), 9):
				var p: Dictionary = town.places[town.place_at(r[i], r[i + 1])]
				text += " %s %d,%d" % [p.id, r[i] - int(p.ox), r[i + 1] - int(p.oz)]
			print("roof way to %s:%s" % [key, text])
	var file := FileAccess.open("res://levels/deal/ways.gd", FileAccess.WRITE)
	file.store_string(out + "}\n")
	file.close()
	print("WROTE levels/deal/ways.gd")
	quit()
