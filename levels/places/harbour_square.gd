extends RefCounted
## Harbour Square: the east end of the lower town, and its one large open place. The square lies
## by the sea, six tiles below the lanes on either side. A low wall runs along its north side,
## the wet sand and the sea wall close its east end, and the harbour light stands in the inlet.

const DATA := {
	"id": "harbour_square",
	"name": "Harbour Square",
	"origin": [180, 2],
	"size": [60, 34],
	"idea": "Open ground is crossed from island to island. Nothing in the square is higher than a 4, so here a cat adds things up.",
	"open": [[14, 12, 32, 16, "the square"]],
	"terrain": [
		# the ground of the three terraces, the sea, the rock rib and the rock at the east end
		["ground", 0, 0, 60, 4, 12],
		["ground", 0, 4, 60, 12, 6],
		["ground", 0, 16, 60, 12, 0],
		["sea", 0, 28, 60, 6],
		["cliff", 0, 0, 3, 4, 26], ["cliff", 0, 4, 3, 12, 20],
		["cliff", 57, 0, 3, 4, 26], ["cliff", 57, 4, 3, 16, 20],
		# houses everywhere, then the lanes and the square are cut out of them
		["block", 3, 0, 54, 4, 6, "house"],
		["block", 3, 4, 54, 12, 6, "house"],
		["block", 0, 16, 57, 8, 6, "house"],
		# the top lane (12)
		["ground", 3, 4, 14, 4, 12],
		["ground", 14, 0, 15, 4, 12],
		["ground", 26, 4, 15, 4, 12],
		["ground", 38, 0, 15, 4, 12],
		["ground", 50, 4, 7, 4, 12],
		# the middle lane (6) on each side of the square
		["ground", 0, 16, 6, 4, 6],
		["ground", 3, 12, 11, 4, 6],
		["ground", 46, 12, 11, 4, 6],
		# the square (0), with a wide stair down into it at each north corner
		["ground", 14, 12, 32, 16, 0],
		["stairs", 14, 12, 6, 4, "w", 0],
		["stairs", 40, 12, 6, 4, "e", 0],
		# the low wall over the square: a walk for cats, six tiles up
		["yard", 14, 11, 15, 1, 6],
		# the inlet, the wet sand and the sea wall
		["sea", 0, 24, 6, 4],
		["yard", 46, 24, 11, 6, 0],
		["ground", 57, 20, 3, 12, 0],
		["block", 57, 20, 3, 12, 13, "seawall"],
		# stairs from the middle lane to the top lane
		["stairs", 8, 6, 3, 6, "n", 6],
		["stairs", 52, 6, 3, 6, "n", 6],
		# the harbour light in the inlet: a ladder of twos over the water, with the grey cat's perch on top
		["jetty", 0, 28, 1, 4, 0],
		["block", 0, 28, 1, 1, 2, "mast"],
		["block", 0, 29, 1, 1, 4, "mast"],
		["block", 0, 30, 1, 1, 6, "mast"],
		["block", 0, 31, 1, 1, 8, "mast"],
		# lower houses, so the roofs are not one flat line
		["block", 16, 8, 4, 3, 4, "house"],
		["block", 30, 8, 4, 4, 4, "house"],
		["block", 44, 8, 4, 4, 4, "house"],
		["block", 33, 0, 3, 4, 8, "tall"],
		["block", 7, 20, 3, 4, 4, "shed"],
		["block", 50, 16, 3, 8, 4, "shed"],
		# rock shelf in the rib, at the gap to the fish market
		["ground", 1, 15, 2, 1, 6],
		["block", 1, 15, 2, 1, 2, "ledge"],
		# the islands of the square
		["block", 22, 12, 2, 1, 2, "ledge"], ["block", 24, 12, 1, 1, 4, "ledge"],
		["block", 32, 12, 4, 4, 4, "shed"],
		["block", 20, 16, 6, 2, 2, "counter"],
		["block", 36, 16, 4, 2, 2, "counter"],
		["block", 28, 18, 4, 4, 2, "fountain"],
		["block", 23, 22, 2, 2, 4, "tree"],
		["block", 25, 22, 3, 1, 2, "counter"],
		["block", 35, 22, 2, 2, 2, "crate"],
		["block", 19, 24, 2, 4, 2, "boat"],
		["block", 35, 24, 2, 4, 2, "fishbox"],
		["block", 54, 26, 1, 1, 2, "crate"],
		# ladders and steps on the house fronts, north of each lane
		["block", 5, 3, 2, 1, 2, "ledge"], ["block", 7, 3, 1, 1, 4, "ledge"],
		["block", 12, 3, 2, 1, 2, "ledge"],
		["block", 30, 3, 2, 1, 2, "ledge"], ["block", 32, 3, 1, 1, 4, "ledge"],
		["block", 36, 3, 2, 1, 2, "ledge"],
		["block", 54, 3, 2, 1, 2, "ledge"], ["block", 56, 3, 1, 1, 4, "ledge"],
		["block", 4, 11, 2, 1, 2, "ledge"], ["block", 6, 11, 1, 1, 4, "ledge"],
		["block", 12, 11, 2, 1, 2, "ledge"],
		["block", 47, 11, 2, 1, 2, "ledge"], ["block", 49, 11, 1, 1, 4, "ledge"],
		["block", 55, 11, 2, 1, 2, "ledge"],
		["block", 9, 23, 2, 1, 2, "ledge"], ["block", 11, 23, 1, 1, 4, "ledge"],
		# ways up on the top lane, where the hill wall is the north side
		["block", 18, 0, 1, 1, 2, "crate"],
		["block", 25, 0, 1, 1, 2, "barrel"],
		["block", 42, 0, 1, 1, 2, "crate"],
		["block", 49, 0, 1, 1, 2, "barrel"],
	],
	"things": [
		# the sea wall: a way out
		["way_out", 57, 26, "wall", "the sea wall. Its top is 9 tiles above the last awning, or 11 in a month marked for it, when the upper awning is torn away."],
		["awning", 55, 26, 2, 1, 4, "the last awning, 9 tiles under the top of the sea wall. In a month marked for the wall it is torn away."],
		["awning", 55, 28, 2, 1, 2, "the awning under it, 11 tiles under the top of the sea wall"],
		["last", "wall-1", "guard", "any", [[44, 25]], "stands on the quay before the sand on the last day"],
		["last", "wall-2", "guard", "any", [[42, 22]], "stands in the square before the sand on the last day"],
		# the grey cat's perch
		["sleep", 0, 31, "grey", "the grey cat's high perch on the harbour light. The way to it is over the roofs and across four tiles of water that no dog crosses."],
		["cat", 0, 30, "grey", "the grey cat sits here some days, one step under her perch"],
		["cat", 55, 9, "grey", "the grey cat sits here some days, on the roof by the sea wall"],
		# a leader's post
		["leader", 28, 25, "quay", "on the quay of the square, in the open"],
		["cover", 26, 23, "quay", "under the stall awning at the edge of the quay"],
		["awning", 25, 23, 3, 1, 2, "the stall awning at the edge of the quay"],
		# the old cat's round, second and third stops
		["old", "stop-2", "walk", "", [[5, 13], [13, 13], [14, 11], [27, 11]], "the pack: he walks out along the low wall and looks down. Today's pack and its leader are drawn true. On the way a terrier goes for him."],
		["old", "stop-3", "walk", "", [[40, 26], [46, 26], [51, 28]], "the print: he walks onto the wet sand and stands beside a paw print. It is the month's mark."],
		["lookout", 27, 11, "the end of the low wall over the square"],
		["lookout", 0, 31, "the grey cat's perch: the whole harbour"],
		# dogs that may be dealt here
		["dog", "hs-1", "round", "t", [[4, 13], [12, 13]], "the terrier that goes for the old cat on the first day"],
		["dog", "hs-2", "round", "th", [[15, 19], [21, 19], [21, 23], [15, 23]], "walks the west side of the square"],
		["dog", "hs-3", "round", "thw", [[33, 19], [44, 19], [44, 22], [38, 22]], "walks the east side of the square"],
		["dog", "hs-4", "guard", "hb", [[29, 23]], "sits south of the fountain"],
		["dog", "hs-5", "round", "tw", [[22, 26], [33, 26]], "walks the quay"],
		["dog", "hs-6", "round", "th", [[21, 14], [30, 14]], "walks under the low wall"],
		["dog", "hs-7", "round", "tw", [[27, 5], [39, 5]], "walks the top lane"],
		["dog", "hs-8", "guard", "tb", [[50, 13]], "sits on the east lane over the square"],
		["dog", "hs-9", "sleep", "hb", [[9, 25]], "asleep on the west quay, under the harbour light"],
		["dog", "hs-10", "round", "th", [[15, 2], [27, 2]], "walks the top lane"],
		["pack", "hs-p1", "round", "thw", [[38, 26], [44, 26]], "comes out on the east quay"],
		["pack", "hs-p2", "round", "thw", [[47, 13], [55, 13]], "comes out on the east lane"],
		["pack", "hs-p3", "round", "thw", [[1, 17], [5, 17]], "stands in the gap to the fish market"],
		["pack", "hs-p4", "round", "thw", [[15, 16], [18, 16]], "comes down the west stair into the square"],
		# cloth
		["awning", 20, 18, 3, 1, 2, "the awning of the west stalls"],
		["awning", 37, 18, 3, 1, 2, "the awning of the east stalls"],
		# hides
		["hide", 20, 18, 3, 1, "under the west stalls' awning"],
		["hide", 37, 18, 3, 1, "under the east stalls' awning"],
		["hull", 40, 25, 3, 1, 2, "a boat on trestles on the quay: stand on it, or hide under it"],
		["hide", 15, 27, 3, 1, "lobster pots on the quay edge"],
		["hide", 4, 15, 2, 1, "weeds on the west lane"],
		["hide", 47, 15, 2, 1, "weeds on the east lane"],
		["hide", 4, 7, 2, 1, "weeds at the dead end of the top lane"],
		["hull", 48, 27, 3, 1, 2, "a boat pulled up on the sand"],
		# loose things
		["loose", 21, 16, "a jar on the west stalls"],
		["loose", 38, 17, "a jar on the east stalls"],
		["loose", 29, 21, "a can on the fountain rim, facing the quay"],
		["loose", 27, 22, "a fish box on the stall by the quay"],
		["loose", 24, 12, "a pot on the steps of the low wall"],
		["loose", 6, 11, "a pot on the sill"],
		["loose", 49, 11, "a pot on the sill"],
		# pickups
		["fish", 33, 13, "on the kiosk"],
		["fish", 30, 19, "on the fountain"],
		["fish", 41, 25, "under the boat on the quay"],
		["fish", 10, 17, "on the roof over the west quay"],
		["fish", 48, 20, "on the roof over the sand"],
		["fish", 52, 28, "on the wet sand"],
		["fish", 23, 16, "on the west stalls"],
		["milk", 12, 21, "on the roof over the west quay"],
		["catnip", 34, 14, "on the kiosk"],
		# finds: each asks a different skill
		["find", 31, 20, "dash", "on the fountain, in the middle of the open square"],
		["find", 34, 1, "climb", "on the tall house over the square"],
		["find", 0, 29, "cross", "on the harbour light, two steps under the grey cat's perch"],
		["find", 45, 9, "time", "on the cracked tiles of the east roof"],
		# roofs
		["pigeons", 20, 11, "on the low wall over the square: flushed, they pull every dog below to the noise"],
		["pigeons", 10, 9, "on the roof over the west lane"],
		["crow", 20, 8, 9, 3, "the roofs over the square"],
		["tiles", 45, 8, 1, 4, "a cracked strip on the east roof"],
		["tiles", 10, 20, 1, 4, "a cracked strip on the roof over the west quay"],
		["puddle", 46, 29, 11, 1, "wet sand at the water's edge: a running cat slides"],
		# the sea edge
		["kerb", 6, 27, 13, 1], ["kerb", 21, 27, 14, 1], ["kerb", 37, 27, 9, 1],
		# what this place teaches
		["beat", 26, 11, "1 teach: from the low wall the whole square is seen, and nothing in it is higher than a 4."],
		["beat", 24, 21, "2 develop: stall, tree, fountain. Each island is one jump from the next, and the dogs walk between them."],
		["beat", 29, 22, "3 develop: the leader is a 12. A drop from the tree is a 7: on its back. A drop on its back counts double."],
		["beat", 27, 24, "4 twist: a small fish dropped on the open quay makes the leader put the big fish down."],
	],
}
