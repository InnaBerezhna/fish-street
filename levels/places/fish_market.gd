extends RefCounted
## Fish Market: the valley east of home, a hill cut into three yards by two spurs of old rock.
## West yard: the wharf, the fish shop with its shutter, and the big tomcat's wall. Middle yard: the
## market hall on the quay, and the top terrace where a leader can stand. East yard: the basin.
## A cat gets from yard to yard at the quay (under the arches or over them) and, between the middle
## and the east yard, at the very top. Dropping is free everywhere; a climb has its place.

const DATA := {
	"id": "fish_market",
	"name": "Fish Market",
	"origin": [120, 2],
	"size": [60, 34],
	"idea": "A roof is a dog's cover. Nothing drops on a dog under the arcade, so a cat needs a shoulder, a sill or a fish.",
	"open": [],
	"terrain": [
		# the ground of the three terraces, the sea and the two rock ribs
		["ground", 0, 0, 60, 4, 12],
		["ground", 0, 4, 60, 12, 6],
		["ground", 0, 16, 60, 12, 0],
		["sea", 0, 28, 60, 6],
		["cliff", 0, 0, 3, 4, 26], ["cliff", 0, 4, 3, 4, 12], ["cliff", 0, 8, 3, 8, 13], ["cliff", 0, 16, 3, 8, 14],
		["cliff", 57, 0, 3, 4, 26], ["cliff", 57, 4, 3, 12, 20],
		# a ledge in the rock over the rib to the Laundry: the wall behind it is solid
		["yard", 0, 9, 3, 2, 12],
		# the top lane runs on through the rib to the top gate (its row is in the Laundry)
		["ground", 0, 0, 3, 4, 12],
		# a step one tile high across each way in: a cat hops it, a dog stops at it
		["yard", 1, 9, 1, 2, 13],
		["yard", 3, 24, 1, 4, 1],
		["ground", 1, 23, 2, 1, 0],
		# houses everywhere, then the lanes are cut out of them
		["block", 3, 0, 54, 4, 6, "house"],
		["block", 3, 4, 54, 12, 6, "house"],
		["block", 3, 16, 57, 8, 6, "house"],
		# --- the two spurs ---
		["cliff", 16, 0, 9, 4, 26], ["cliff", 22, 8, 2, 8, 18], ["cliff", 18, 16, 6, 4, 12], ["cliff", 18, 20, 1, 4, 12], ["cliff", 22, 20, 2, 4, 12],
		["cliff", 40, 4, 2, 12, 18], ["cliff", 39, 16, 3, 8, 12],
		# --- the top lane (12) ---
		["ground", 3, 0, 13, 4, 12],
		["ground", 12, 4, 10, 4, 12],
		["yard", 12, 0, 1, 5, 13],
		# an iron fence in the first spur: the leader's terrace is seen through it. A dog stops at it, and a cat goes over it from the rail beside it
		["ground", 22, 4, 2, 4, 12],
		["block", 22, 4, 1, 4, 4, "railing"],
		# the leader's terrace, in the middle yard: nothing over it is higher than its rail
		["ground", 24, 4, 4, 4, 12],
		["ground", 25, 0, 15, 4, 12],
		# the way in at the top of the second spur: one step up that a cat hops and a dog does not
		["yard", 40, 0, 2, 4, 13],
		["yard", 36, 0, 1, 4, 13],
		["ground", 42, 0, 15, 4, 12],
		["ground", 54, 4, 3, 6, 12],
		["stairs", 54, 10, 3, 6, "n", 6],
		# --- the middle lane (6) ---
		["ground", 3, 16, 15, 4, 6],
		["ground", 24, 16, 15, 4, 6],
		["ground", 42, 16, 8, 4, 6],
		["yard", 50, 16, 1, 4, 7],
		["ground", 51, 16, 9, 4, 6],
		# --- the quay (0): a raised wharf in the west yard, the market hall across it in the middle yard, a boat basin in the east ---
		["stairs", 5, 24, 2, 4, "e", 0],
		["ground", 7, 24, 12, 4, 2],
		["stairs", 19, 24, 2, 4, "w", 0],
		["block", 30, 24, 3, 4, 6, "hall"], ["block", 31, 24, 1, 4, 8, "chimney"],
		["sea", 45, 24, 6, 4],
		["sea", 54, 24, 6, 4],
		# stairs from the quay to the middle lane. The second in the west yard is the short way to the big tomcat
		["stairs", 3, 18, 3, 6, "n", 0],
		["stairs", 15, 18, 3, 6, "n", 0],
		["stairs", 24, 18, 3, 6, "n", 0],
		["stairs", 36, 18, 3, 6, "n", 0],
		["stairs", 42, 18, 3, 6, "n", 0],
		["stairs", 51, 18, 3, 6, "n", 0],
		# the fish shop on the wharf, with its shutter (7) in the front
		["block", 7, 20, 8, 4, 6, "shop"],
		["ground", 13, 23, 2, 1, 2],
		["gate", 13, 23, 2, 1, 7],
		# the big tomcat's wall: a stair of one-tile steps at its east end, then the wall top, five over the lane. Rock behind the stair, so nothing drops onto it
		["cliff", 3, 15, 6, 1, 16], ["cliff", 12, 15, 7, 1, 16],
		["yard", 17, 16, 1, 1, 7], ["yard", 16, 16, 1, 1, 8], ["yard", 15, 16, 1, 1, 9], ["yard", 14, 16, 1, 1, 10],
		["yard", 8, 16, 6, 1, 11],
		# --- the edges of the lanes: a rail two up, or a gutter two down, so no roof is level with a lane ---
		["block", 3, 4, 8, 1, 8, "railing"], ["block", 11, 4, 1, 4, 4, "ledge"], ["block", 12, 8, 10, 1, 8, "railing"],
		["block", 24, 8, 4, 1, 8, "railing"], ["block", 28, 4, 12, 1, 8, "railing"], ["block", 28, 5, 1, 3, 8, "railing"],
		["block", 42, 4, 12, 1, 8, "railing"], ["block", 53, 5, 1, 5, 8, "railing"],
		["block", 6, 20, 9, 1, 4, "ledge"],
		["block", 28, 20, 7, 1, 8, "railing"], ["block", 27, 20, 1, 4, 2, "ledge"], ["block", 35, 20, 1, 4, 2, "ledge"],
		["block", 46, 20, 2, 1, 4, "shed"], ["block", 48, 20, 3, 1, 8, "railing"], ["block", 45, 20, 1, 4, 2, "ledge"], ["block", 54, 20, 6, 1, 8, "railing"],
		# --- roofs between the lanes: alleys cut them into houses. A cat that falls walks out onto the lane below ---
		["block", 7, 5, 2, 10, 4, "house"], ["block", 14, 9, 3, 6, 4, "house"], ["block", 3, 7, 3, 2, 8, "tall"], ["block", 10, 11, 2, 2, 4, "house"],
		["yard", 24, 9, 15, 4, 6], ["yard", 32, 13, 4, 3, 6],
		["yard", 42, 9, 11, 4, 6], ["yard", 47, 5, 6, 4, 6], ["yard", 46, 13, 4, 3, 6],
		["block", 34, 7, 3, 2, 8, "tall"], ["block", 30, 7, 2, 2, 4, "house"], ["block", 42, 6, 2, 3, 4, "house"],
		["block", 31, 20, 2, 1, 8, "railing"], ["block", 31, 21, 2, 3, 2, "ledge"], ["block", 31, 21, 1, 1, 4, "ledge"], ["block", 29, 21, 1, 3, 8, "chimney"], ["block", 34, 21, 1, 3, 8, "chimney"], ["block", 46, 21, 2, 3, 4, "tin"], ["block", 50, 21, 1, 3, 8, "chimney"],
		# --- lamps: each stands three tiles from the nearest rail, so a timed jump over the lane lands on it, right over the dogs ---
		["block", 9, 0, 1, 1, 4, "post"], ["block", 14, 4, 1, 1, 4, "post"], ["block", 49, 0, 1, 1, 4, "post"], ["block", 57, 16, 1, 1, 8, "post"], ["block", 3, 16, 1, 1, 4, "post"],
		["ground", 53, 27, 1, 1, 0], ["block", 53, 27, 1, 1, 8, "post"],
		# --- steps, crates and sills ---
		["block", 7, 17, 1, 1, 2, "crate"], ["block", 11, 17, 1, 1, 2, "crate"], ["block", 15, 17, 1, 1, 2, "crate"],
		["block", 1, 23, 2, 1, 2, "ledge"],
		["block", 5, 0, 1, 1, 2, "crate"], ["block", 13, 0, 1, 1, 2, "barrel"],
		["block", 34, 0, 1, 1, 2, "crate"], ["block", 45, 0, 1, 1, 2, "barrel"], ["block", 53, 0, 1, 1, 2, "crate"],
		["block", 28, 15, 2, 1, 2, "ledge"], ["block", 37, 15, 2, 1, 2, "ledge"], ["block", 44, 15, 2, 1, 2, "ledge"],
		["block", 13, 27, 1, 1, 2, "lamp"],
		["block", 27, 24, 1, 1, 2, "fishbox"], ["block", 51, 24, 1, 1, 2, "crate"],
		# boats moored round the foot of the spur: with the big fish a cat goes over their decks, off the quay and out of the pack's sight
		["jetty", 20, 30, 6, 2, 0], ["block", 21, 30, 4, 2, 2, "boat"], ["block", 26, 27, 1, 1, 2, "bollard"],
		["block", 38, 24, 1, 1, 2, "crate"],
		# boats in the basin: decks that carry a cat across the water
		["jetty", 46, 25, 3, 2, 0],
		# a boat moored at the foot of the harbour light: the west half of its net
		["jetty", 57, 29, 3, 5, 0], ["block", 57, 29, 3, 5, 2, "boat"],
	],
	"things": [
		# the fish shop: a way out
		["way_out", 13, 23, "shutter", "the shutter of the fish shop. It wears its weight: 7, or 9 in a month marked for it. Only Tux's own Push lifts it."],
		["last", "shutter-1", "guard", "any", [[11, 25]], "stands under the arcade on the last day"],
		["last", "shutter-2", "guard", "any", [[17, 25]], "stands under the arcade on the last day"],
		["arcade", 7, 24, 8, 2, 6, "the arcade of the fish market: a roof on posts along the shop front"],
		# the arches over the quay: the roof road goes on over them, and the dogs pass under them
		["arcade", 21, 24, 3, 1, 6, "the west arch: from the shop's arcade it is a jump of four tiles, too far with the big fish"],
		["arcade", 39, 24, 3, 1, 6, "the east arch, from the middle yard to the east yard over the dogs' heads"],
		# a leader's post, on the top terrace of the middle yard
		# things on the roof edges to push onto a dog below
		["loose", 30, 4, "a pot on the rail over the leader's terrace"], ["loose", 38, 4, "a pot on the rail by the step"],
		["loose", 10, 15, "a tile on the edge over the big tomcat's lane"],
		["loose", 14, 8, "a pot on the rail over the grille lane"], ["loose", 20, 8, "a pot on the rail before the fence"],
		["loose", 44, 4, "a pot on the rail of the east terrace"], ["loose", 51, 4, "a pot at the far end of that rail"],
		["loose", 53, 7, "a tile over the east stair"],
		["loose", 56, 20, "a pot on the rail over the basin"],
		["loose", 11, 12, "a bucket in the gutter"],
		# where a scene stands
		["mark", 10, 16, "evening-tomcat", "the big tomcat on his wall in the evening"],
		["mark", 14, 25, "edge-shutter", "the shutter of the fish shop, and its faded number"],
		["loose", 14, 16, "a pot on the last step of the big tomcat's wall"],
		["loose", 11, 6, "a bucket at the top of the gutter"],
		["loose", 50, 17, "a pot on the step across the lane"],
		["loose", 47, 4, "a pot in the middle of that rail"],
		["loose", 2, 3, "a pot inside the top gate"],
		["loose", 25, 8, "a pot on the rail over the middle yard"],
		["loose", 19, 15, "a tile on the edge over the gate house"],
		["loose", 4, 14, "a tile on the edge over the big tomcat's lane"],
		["loose", 10, 6, "a tile on the ridge"],
		["fish", 34, 13, "between the two roofs of the middle court"],
		["fish", 45, 0, "on the barrel of the east terrace"],
		["fish", 57, 16, "on the high lamp: one timed jump from the rail"],
		# a pipe over the east stairs
		["rail", 50, 20, 54, 20, "a pipe over the east stairs: walk it to pass over the dogs at the stair head without a jump"],
		["leader", 32, 2, "arcade", "on the top terrace, behind the grille: seen early, reached last"],
		["hull", 29, 0, 3, 1, 2, "a boat on trestles on the terrace: stand on it, or hide under it"],
		["cover", 29, 0, "arcade", "under the boat on the terrace"],
		# the big tomcat's wall
		["sleep", 8, 16, "tomcat", "the big tomcat's wall behind the fish shop. The way to it is along the ground and through the pack."],
		["cat", 9, 16, "tomcat", "the big tomcat, on his wall, watching instead of eating"],
		["bowl", 9, 16], ["bowl", 10, 16], ["bowl", 11, 16], ["bowl", 12, 16], ["bowl", 13, 16],
		# dogs that may be dealt here
		["dog", "fm-1", "round", "thw", [[25, 21], [25, 18], [28, 18]], "walks the head of the west flight and turns into the middle lane"],
		["dog", "fm-2", "round", "th", [[10, 17], [10, 19], [14, 19]], "walks behind the fish shop, under the tomcat's wall: a cat on the crates goes over it"],
		["dog", "fm-3", "round", "tw", [[8, 26], [17, 26], [17, 24]], "walks the wharf in front of the arcade"],
		["dog", "fm-4", "guard", "hb", [[43, 17]], "sits at the head of the stairs in the east yard"],
		["dog", "fm-5", "round", "thw", [[34, 26], [43, 26], [43, 21]], "walks the quay under the east arch"],
		["dog", "fm-6", "sleep", "hb", [[52, 25]], "asleep at the end of the quay"],
		["dog", "fm-7", "round", "tw", [[44, 2], [53, 2], [55, 6]], "walks the top lane and turns down to the stairs"],
		["dog", "fm-8", "round", "th", [[52, 20], [52, 17], [58, 17]], "walks the lane to the square"],
		["dog", "fm-9", "guard", "twb", [[14, 5]], "sits at the turn of the top lane, before the grille"],
		["dog", "fm-10", "guard", "th", [[4, 25]], "sits behind the step inside the quay gate: in the months when the low road is watched"],
		["dog", "fm-11", "guard", "tb", [[6, 2]], "sits by the crate inside the top gate: in the months when the high road is watched"],
		["pack", "fm-p1", "round", "thw", [[22, 26], [29, 26], [29, 24]], "comes out on the quay under the west arch"],
		["pack", "fm-p2", "round", "thw", [[4, 1], [10, 1], [10, 3]], "comes out on the top lane"],
		["pack", "fm-p3", "round", "thw", [[58, 19], [53, 19], [53, 17]], "comes in through the gap from the square"],
		# cloth
		# hides
		["hide", 10, 24, 3, 1, "fish crates under the arcade"],
		["hide", 6, 19, 2, 1, "weeds at the foot of the shop"],
		["hide", 30, 19, 3, 1, "baskets on the middle lane"],
		["hide", 23, 5, 1, 2, "weeds behind the fence: wait here until the leader looks away"],
		["hide", 20, 6, 2, 1, "weeds before the fence: the dog of the bend walks past them"],
		["loose", 5, 0, "a can on the crate by the top gate"],
		["hide", 45, 17, 3, 1, "fish baskets on the east lane"],
		["hide", 27, 27, 3, 1, "lobster pots on the quay edge"],
		["hide", 38, 25, 2, 1, "nets under the east arch"],
		["hide", 51, 26, 2, 1, "a net heap at the end of the quay"],
		["hide", 8, 3, 2, 1, "weeds on the top lane"],
		["hide", 0, 24, 2, 1, "weeds in the corner inside the quay gate"],
		["loose", 2, 24, "a can inside the quay gate: bat it at the dog behind the step"],
		["hide", 48, 3, 2, 1, "weeds on the top lane"],
		["hide", 56, 19, 2, 1, "weeds on the lane to the square"],
				["hide", 36, 16, 2, 1, "weeds under the sill at the end of the middle lane"],
		["hide", 37, 0, 2, 1, "weeds at the back of the terrace: the last cover before the leader"],
		# loose things
		["loose", 13, 27, "a can on the lamp"],
		["loose", 28, 15, "a pot on the sill"],
		["loose", 38, 15, "a pot on the sill"],
		["loose", 18, 8, "a tile on the rail over the bend"],
		["loose", 5, 4, "a pot on the rail of the top lane"],
		["loose", 44, 4, "a pot on the rail of the top lane"],
		["loose", 52, 4, "a pot on the rail of the top lane"],
		["loose", 44, 15, "a can on the sill"],
		["loose", 27, 23, "a float on the sill over the quay"],
		["loose", 35, 23, "a float on the sill over the quay"],
		["loose", 51, 24, "a can on the crate"],
		["loose", 53, 0, "a can on the crate"],
		["loose", 13, 0, "a pot on the barrel"],
		["loose", 31, 0, "an oar on the boat"],
		["loose", 34, 0, "a pot on the crate"],
		# pickups
		["fish", 8, 10, "on the low roof"],
		["fish", 15, 11, "on the low roof"],
		["fish", 28, 14, "on the island roof over the middle lane"],
		["fish", 51, 14, "on the roof by the stairs"],
		["fish", 26, 11, "in the alley under the terrace: a cat that fell off the roofs finds it"],
		["fish", 38, 10, "in the alley under the terrace"],
		["fish", 50, 7, "in the garden under the top lane"],
		["fish", 44, 11, "in the garden under the top lane"],
		["fish", 23, 30, "on the moored boat"],
		["fish", 55, 12, "on the stairs"],
		["fish", 1, 10, "on the ledge in the rock"],
		["fish", 20, 22, "on the gate house"],
		["fish", 32, 26, "on the market hall"],
		["milk", 37, 14, "on the roof by the spur"],
		["catnip", 50, 22, "on the roof over the basin"],
		# the ham that makes Tux a 3: one of these a month, each at the end of a climb
		["ham", 1, 9, "1", "on the ledge in the rock, over the gate he came in by"],
		["ham", 32, 24, "1", "on the market hall, over the pack's way along the quay"],
		["ham", 35, 8, "1", "on the tall house under the terrace"],
		# finds: each asks a different skill
		["find", 12, 24, "sneak", "among the fish crates under the arcade, where the dogs stand"],
		["find", 53, 27, "climb", "on top of the mast at the end of the quay: a jump of three tiles from the roofs, and up"],
		["find", 47, 25, "cross", "on the boat in the basin: a jump over water each way"],
		["find", 19, 21, "time", "on the gate house between the arcade and the arch"],
		# cats
		["cat", 4, 7, "grey", "the grey cat sits here some days, on the high roof with her back to the lane"],
		# roofs
		["pigeons", 11, 14, "on the low roof over the big tomcat's lane: sneak through them, or wake the lane"],
		["tiles", 48, 21, 1, 3, "a cracked strip where the jump from the east arch comes up"],
		["pigeons", 36, 14, "on the island roof over the middle lane"],
		["pigeons", 47, 21, "on the roof over the basin"],
		["pigeons", 14, 22, "on the corner of the shop roof: the way round the gate on the stairs goes past them"],
		["crow", 28, 20, 7, 4, "the roofs over the middle quay"],
		["tiles", 33, 21, 1, 3, "a cracked strip before the long jump to the east arch"],
		["lookout", 4, 8, "the tall house over the west yard"],
		["lookout", 35, 7, "the tall house under the terrace"],
		["lookout", 43, 14, "the island roof over the east lane"],
		# the sea edge
		["kerb", 0, 27, 3, 1], ["kerb", 7, 27, 3, 1], ["kerb", 33, 27, 6, 1], ["kerb", 40, 27, 5, 1],
		# what this place teaches
		["beat", 12, 25, "1 teach: a dog under the arcade. A drop from the lamp or the shop roof lands on tiles, not on the dog."],
		["beat", 16, 26, "2 develop: a small fish dropped on the open wharf draws the dog out, and so does a Claw that pushes it."],
		["beat", 14, 18, "3 develop: the big tomcat's wall. Its steps are at the far end, so a cat with the fish walks the whole lane under it first."],
		["beat", 21, 5, "4 twist: the leader through the bars. The way to it goes down to the quay, under both arches and up again behind it."],
	],
}
