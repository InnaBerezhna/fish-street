extends RefCounted
## Fish Market: the valley east of home. The fish shop stands on the wharf with its shutter under
## the arcade, the big tomcat's wall is behind it, and the only ground way in from home is the
## gap in the rock at the quay.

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
		["cliff", 0, 0, 3, 4, 26], ["cliff", 0, 4, 3, 12, 20], ["cliff", 0, 16, 3, 8, 14],
		["cliff", 57, 0, 3, 4, 26], ["cliff", 57, 4, 3, 12, 20],
		# houses everywhere, then the lanes are cut out of them
		["block", 3, 0, 54, 4, 6, "house"],
		["block", 3, 4, 54, 12, 6, "house"],
		["block", 3, 16, 57, 8, 6, "house"],
		# the top lane (12)
		["ground", 3, 0, 13, 4, 12],
		["ground", 13, 4, 15, 4, 12],
		["ground", 25, 0, 15, 4, 12],
		["ground", 37, 4, 15, 4, 12],
		["ground", 49, 0, 8, 4, 12],
		# the middle lane (6)
		["ground", 3, 16, 15, 4, 6],
		["ground", 15, 12, 15, 4, 6],
		["ground", 27, 16, 15, 4, 6],
		["ground", 39, 12, 15, 4, 6],
		["ground", 51, 16, 9, 4, 6],
		# the quay (0): the wharf of the fish market is two tiles up, and the quay goes round one basin
		["stairs", 5, 24, 2, 4, "e", 0],
		["ground", 7, 24, 14, 4, 2],
		["stairs", 21, 24, 2, 4, "w", 0],
		["ground", 35, 20, 15, 4, 0],
		["sea", 38, 24, 9, 4],
		["sea", 54, 24, 6, 4],
		# stairs from the quay to the middle lane: the west one is behind a gate that wears a 5
		["stairs", 3, 18, 3, 6, "n", 0],
		["gate", 3, 23, 3, 1, 5],
		["stairs", 30, 18, 3, 6, "n", 0],
		["stairs", 51, 18, 3, 6, "n", 0],
		# stairs from the middle lane to the top lane
		["stairs", 22, 6, 3, 6, "n", 6],
		["stairs", 46, 6, 3, 6, "n", 6],
		# the fish shop on the wharf, with its shutter (7) in the front
		["block", 7, 20, 14, 4, 6, "shop"],
		["ground", 13, 23, 2, 1, 2],
		["gate", 13, 23, 2, 1, 7],
		# the big tomcat's wall behind the shop: three steps of one tile, then the wall top
		["yard", 8, 16, 1, 1, 7],
		["yard", 9, 16, 1, 1, 8],
		["yard", 10, 16, 4, 1, 9],
		# lower houses, so the roofs are not one flat line
		["block", 9, 8, 4, 4, 4, "house"],
		["block", 33, 8, 5, 4, 4, "house"],
		["block", 21, 20, 3, 4, 4, "shed"],
		["block", 44, 0, 3, 4, 8, "tall"],
		# rock shelves in the ribs, at the gaps to the next valleys
		["ground", 1, 23, 2, 1, 0],
		["block", 1, 23, 2, 1, 2, "ledge"],
		["ground", 55, 15, 2, 1, 6],
		["block", 55, 15, 2, 1, 2, "ledge"],
		# ladders and steps on the house fronts, north of each lane
		["block", 17, 3, 2, 1, 2, "ledge"], ["block", 19, 3, 1, 1, 4, "ledge"],
		["block", 23, 3, 2, 1, 2, "ledge"],
		["block", 41, 3, 2, 1, 2, "ledge"], ["block", 43, 3, 1, 1, 4, "ledge"],
		["block", 47, 3, 2, 1, 2, "ledge"],
		["block", 6, 15, 2, 1, 2, "ledge"],
		["block", 13, 15, 2, 1, 2, "ledge"],
		["block", 17, 11, 2, 1, 2, "ledge"], ["block", 19, 11, 1, 1, 4, "ledge"],
		["block", 27, 11, 2, 1, 2, "ledge"],
		["block", 34, 15, 2, 1, 2, "ledge"], ["block", 36, 15, 1, 1, 4, "ledge"], ["block", 38, 15, 1, 1, 2, "ledge"],
		["block", 41, 11, 2, 1, 2, "ledge"], ["block", 43, 11, 1, 1, 4, "ledge"],
		["block", 51, 11, 2, 1, 2, "ledge"],
		["block", 8, 23, 2, 1, 4, "ledge"],
		["block", 25, 23, 2, 1, 2, "ledge"], ["block", 27, 23, 1, 1, 4, "ledge"],
		["block", 33, 23, 2, 1, 2, "ledge"],
		["block", 43, 19, 2, 1, 2, "ledge"], ["block", 45, 19, 1, 1, 4, "ledge"],
		["block", 50, 23, 1, 1, 2, "ledge"],
		# ways up where there is no house front to the north
		["block", 6, 0, 1, 1, 2, "crate"],
		["block", 12, 0, 1, 1, 2, "barrel"],
		["block", 29, 0, 1, 1, 2, "crate"],
		["block", 36, 0, 1, 1, 2, "barrel"],
		["block", 53, 0, 1, 1, 2, "crate"],
		["block", 35, 20, 1, 1, 2, "barrel"],
		["block", 17, 27, 1, 1, 2, "lamp"],
		["block", 19, 24, 1, 1, 2, "fishbox"],
		# a boat in the basin
		["jetty", 41, 25, 3, 2, 0],
	],
	"things": [
		# the fish shop: a way out, and a leader's post
		["way_out", 13, 23, "shutter", "the shutter of the fish shop. It wears its weight: 7, or 9 in a month marked for it. Only Tux's own Push lifts it."],
		["last", "shutter-1", "guard", "any", [[11, 25]], "stands under the arcade on the last day"],
		["last", "shutter-2", "guard", "any", [[17, 25]], "stands under the arcade on the last day"],
		["arcade", 7, 24, 14, 2, 4, "the arcade of the fish market: a roof on posts along the shop front"],
		["leader", 15, 26, "arcade", "on the wharf in front of the arcade, beside the lamp"],
		["cover", 15, 25, "arcade", "under the arcade, in front of the shutter"],
		# the big tomcat's wall
		["sleep", 12, 16, "tomcat", "the big tomcat's wall behind the fish shop. The way to it is along the ground and through the pack."],
		["cat", 11, 16, "tomcat", "the big tomcat, on his wall, watching instead of eating"],
		["bowl", 9, 16], ["bowl", 10, 16], ["bowl", 11, 16], ["bowl", 12, 16], ["bowl", 13, 16],
		# the old cat's round, first stop
		["old", "stop-1", "walk", "", [[0, 26], [4, 25], [8, 25], [13, 24]], "the doors: he walks through the gap, past the gate that wears a 5 and up to the shutter that wears a 7, and taps each twice. From now on every gate, shutter and gap wears its number."],
		# dogs that may be dealt here
		["dog", "fm-1", "round", "thw", [[16, 14], [28, 14]], "walks the west bend of the middle lane"],
		["dog", "fm-2", "round", "th", [[6, 18], [16, 18]], "walks behind the fish shop, under the tomcat's wall"],
		["dog", "fm-3", "round", "tw", [[8, 26], [19, 26]], "walks the wharf in front of the arcade"],
		["dog", "fm-4", "guard", "hb", [[2, 25]], "sits in the gap between the valleys"],
		["dog", "fm-5", "round", "thw", [[24, 26], [36, 26], [36, 22], [48, 22]], "walks the quay and round the basin"],
		["dog", "fm-6", "sleep", "hb", [[51, 25]], "asleep at the end of the quay"],
		["dog", "fm-7", "round", "tw", [[26, 2], [38, 2]], "walks the top lane"],
		["dog", "fm-8", "round", "th", [[40, 14], [52, 14]], "walks the east bend of the middle lane"],
		["dog", "fm-9", "guard", "tb", [[14, 2]], "sits at the turn of the top lane"],
		["pack", "fm-p1", "round", "thw", [[28, 17], [40, 17]], "comes out on the middle lane, over the quay stairs"],
		["pack", "fm-p2", "round", "thw", [[14, 5], [26, 5]], "comes out on the top lane"],
		["pack", "fm-p3", "round", "thw", [[52, 17], [58, 17]], "comes in through the gap from the square"],
		# cloth
		["awning", 44, 12, 3, 1, 2, "a stall awning on the east bend"],
		["line", 21, 9, 25, 9, "washing over the stairs to the top lane"],
		["wire", 29, 21, 33, 21, "a wire over the quay stairs"],
		# hides
		["hide", 10, 24, 3, 1, "fish crates under the arcade"],
		["hide", 6, 17, 2, 1, "weeds at the foot of the tomcat's wall"],
		["hide", 25, 13, 2, 1, "baskets on the west bend"],
		["hide", 34, 19, 3, 1, "nets over the quay"],
		["hide", 44, 13, 3, 1, "under the stall awning"],
		["hide", 26, 27, 3, 1, "lobster pots on the quay edge"],
		["hide", 4, 3, 2, 1, "weeds at the dead end of the top lane"],
		["hide", 55, 3, 2, 1, "weeds at the east dead end"],
		["hull", 40, 22, 3, 1, 2, "a boat on trestles by the basin: stand on it, or hide under it"],
		# loose things
		["loose", 9, 23, "a fish box on the shop's sill, inside the arcade: it falls on a dog that nothing else can drop on"],
		["loose", 19, 3, "a pot on the sill"],
		["loose", 19, 11, "a pot on the sill"],
		["loose", 36, 15, "a can on the sill"],
		["loose", 43, 11, "a pot on the sill"],
		["loose", 27, 23, "a float on the sill over the quay"],
		["loose", 45, 19, "a float on the sill over the basin"],
		# pickups
		["fish", 10, 9, "on the low roof"],
		["fish", 20, 1, "on the high roof over the west bend"],
		["fish", 35, 9, "on the low roof"],
		["fish", 55, 13, "on the roof by the rib"],
		["fish", 25, 21, "on the roof over the quay"],
		["fish", 41, 22, "under the boat by the basin"],
		["milk", 34, 13, "on the roof over the quay stairs"],
		["catnip", 44, 2, "on the tall house"],
		# finds: each asks a different skill
		["find", 12, 24, "sneak", "among the fish crates under the arcade, where the dogs stand"],
		["find", 45, 2, "climb", "on the tall house over the east bend"],
		["find", 42, 25, "cross", "on the boat in the basin: a jump over water each way"],
		["find", 5, 13, "time", "on the cracked tiles behind the tomcat's wall. It is loud, and he is watching."],
		# cats
		["cat", 21, 2, "grey", "the grey cat sits here some days, on the high roof with her back to the lane"],
		# roofs
		["pigeons", 32, 5, "on the roof between the lanes"],
		["pigeons", 46, 17, "on the roof over the basin"],
		["crow", 14, 8, 7, 4, "the roof over the west bend"],
		["tiles", 5, 12, 1, 4, "a cracked strip behind the tomcat's wall"],
		["tiles", 40, 8, 1, 4, "a cracked strip on the roof"],
		["lookout", 4, 14, "over the gate stairs and the gap"],
		["lookout", 44, 0, "the tall house over the east bend"],
		# the sea edge
		["kerb", 0, 27, 5, 1], ["kerb", 7, 27, 14, 1], ["kerb", 23, 27, 15, 1], ["kerb", 38, 23, 9, 1], ["kerb", 47, 27, 7, 1],
		# what this place teaches
		["beat", 15, 24, "1 teach: a dog under the arcade. A drop from the lamp or the shop roof lands on tiles, not on the dog."],
		["beat", 9, 22, "2 develop: the fish box on the sill is inside the arcade. Bat it and it falls on the dog."],
		["beat", 13, 26, "3 develop: a small fish dropped on the open wharf draws the dog out, and so does a Claw that pushes it."],
		["beat", 11, 17, "4 twist: the big tomcat's shoulder slides a dog 3 tiles, out from under any roof."],
	],
}
