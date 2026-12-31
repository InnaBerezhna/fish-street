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
		["ground", 0, 0, 60, 4, 6],
		["ground", 0, 4, 60, 12, 6],
		["ground", 0, 16, 60, 12, 0],
		["sea", 0, 28, 60, 6],
		["cliff", 0, 0, 3, 4, 26], ["cliff", 0, 4, 3, 12, 20],
		["cliff", 57, 0, 3, 4, 26], ["cliff", 57, 4, 3, 19, 20],
		# houses everywhere, then the lanes and the square are cut out of them
		["block", 3, 0, 54, 4, 6, "house"],
		["block", 3, 4, 54, 12, 6, "house"],
		["block", 0, 16, 57, 8, 6, "house"],
		# the middle lane (6) on each side of the square, with a step across it: a cat hops it, a dog stops
		["ground", 0, 16, 6, 4, 6],
		["ground", 3, 12, 11, 4, 6],
		["ground", 46, 12, 11, 4, 6],
		["yard", 1, 16, 1, 4, 7],
		["yard", 13, 24, 1, 4, 1],
		# --- the square: a low floor (0) in the west and in the east, and a stage (2) between them from the houses to the quay ---
		["ground", 14, 12, 32, 16, 0],
		["ground", 24, 12, 12, 16, 2],
		# a wide stair down into it at each north corner, and one narrow stair on each side of the stage: dogs must take them, a cat hops the edge anywhere
		["stairs", 14, 12, 6, 4, "w", 0],
		["stairs", 40, 12, 6, 4, "e", 0],
		["stairs", 22, 14, 2, 6, "e", 0],
		["stairs", 36, 15, 2, 5, "w", 0],
		# a flower bed along the foot of the houses
		["yard", 20, 12, 4, 2, 1], ["yard", 24, 12, 12, 1, 3], ["yard", 36, 12, 4, 3, 1],
		# the low wall over the square: a walk for cats, six tiles up
		["yard", 14, 11, 15, 1, 6],
		# the inlet, the wet sand and the sea wall
		["sea", 0, 24, 6, 4],
		["yard", 46, 24, 8, 2, 0], ["yard", 54, 24, 3, 6, 0], ["sea", 46, 26, 8, 2],
		["ground", 57, 23, 3, 9, 0],
		["block", 57, 23, 3, 9, 13, "seawall"],
		# --- the harbour light in the inlet: a ladder of twos over the water, each step two wide, with the grey cat's perch on top ---
		["jetty", 0, 29, 2, 5, 0],
		["block", 0, 33, 2, 1, 2, "cabin"],
		["block", 0, 32, 2, 1, 4, "chimney"],
		["block", 0, 31, 2, 1, 6, "cabin"],
		["block", 0, 29, 2, 2, 8, "chimney"],
		# its net: this shed, the raft and the boat in the Fish Market catch a cat that slips. Open water is left north of the top.
		# By the graph a cat with the big fish cannot jump here from the quay or the roofs. In play a long jump from the roof edge lands on the boat
		["jetty", 2, 30, 3, 2, 0], ["block", 2, 30, 3, 2, 4, "shed"], ["jetty", 2, 29, 1, 1, 0], ["block", 2, 29, 1, 1, 2, "crate"],
		# --- the sea road: boats and rafts moored in front of the square, from the wet sand to the harbour light.
		# It lies four tiles off the quay: a cat jumps that, a cat with the big fish does not, so with the fish it is the whole road ---
		["jetty", 50, 31, 2, 2, 0],
		["jetty", 43, 32, 4, 2, 0],
		["jetty", 37, 32, 3, 2, 0],
		["jetty", 31, 32, 4, 2, 0], ["block", 32, 32, 2, 2, 2, "crate"],
		["jetty", 27, 32, 1, 2, 0],
		["jetty", 21, 32, 4, 2, 0],
		["jetty", 18, 32, 1, 1, 0],
		["jetty", 13, 32, 3, 2, 0], ["block", 15, 32, 1, 2, 2, "crate"],
		["jetty", 7, 32, 3, 2, 0],
		["jetty", 2, 32, 3, 2, 0],
		# --- things standing in the square, all long from north to south so nothing hides the floor behind it ---
		["block", 14, 24, 2, 4, 2, "boat"],
		["block", 28, 16, 4, 1, 2, "counter"], ["block", 26, 16, 2, 1, 2, "crate"], ["block", 32, 16, 2, 1, 2, "crate"],
		["block", 28, 17, 4, 3, 2, "fountain"],
		["block", 25, 22, 1, 3, 2, "crate"],
		["block", 43, 22, 1, 4, 2, "fishbox"],
		# a stone's throw from the stage: with the fish a cat goes stage, crate, fish boxes, boat, sand, over the heads of the dogs
		["block", 39, 26, 1, 1, 2, "crate"],
		["block", 56, 24, 1, 1, 2, "crate"],
		# lamps: each stands three tiles from the nearest top, so a timed jump lands on it, over the dogs
		["block", 20, 22, 1, 1, 4, "post"], ["block", 39, 22, 1, 1, 4, "post"],
		["block", 2, 16, 1, 1, 4, "post"], ["block", 9, 27, 1, 1, 8, "post"],
		# the way up to the low wall
		["block", 22, 12, 2, 1, 2, "ledge"], ["block", 24, 12, 1, 1, 2, "ledge"],
		# ladders and steps on the house fronts, north of each lane
		["block", 5, 11, 2, 1, 2, "ledge"], ["block", 12, 11, 2, 1, 2, "ledge"],
		["block", 47, 11, 2, 1, 2, "ledge"], ["block", 55, 11, 2, 1, 2, "ledge"],
		["block", 8, 24, 1, 1, 2, "crate"],
		# the edges of the lanes: a roof beside a lane stands two above it
		["block", 6, 16, 8, 1, 8, "railing"], ["block", 6, 17, 1, 3, 8, "railing"], ["block", 46, 16, 11, 1, 8, "railing"], ["block", 0, 20, 7, 1, 8, "railing"],
		["block", 6, 20, 1, 4, 4, "house"], ["block", 7, 18, 3, 4, 4, "shed"], ["block", 0, 22, 3, 2, 4, "shed"], ["block", 50, 17, 3, 7, 4, "shed"],
		# --- the roofs over the square: five houses with alleys of four between. Only the second has steps up to it (from the low wall);
		# every other is a timed jump, and a cat that falls drops into the square and starts again ---
		["yard", 15, 0, 4, 11, 6], ["yard", 23, 0, 4, 11, 6], ["yard", 32, 0, 4, 12, 6], ["yard", 40, 0, 4, 12, 6],
		["block", 23, 2, 1, 1, 2, "ledge"], ["block", 23, 1, 1, 1, 4, "ledge"],
		# chimney rows: jump up 2, and cover from the crow
		["block", 20, 0, 1, 11, 8, "chimney"], ["block", 22, 2, 1, 9, 8, "chimney"], ["block", 29, 0, 1, 12, 8, "chimney"], ["block", 38, 0, 1, 12, 8, "chimney"], ["block", 44, 0, 1, 12, 8, "chimney"],
		["block", 27, 0, 1, 11, 8, "chimney"], ["block", 36, 0, 1, 12, 8, "chimney"],
		# the two end roofs are quartered into higher and lower, so a roof runner climbs and drops
		["block", 3, 0, 6, 6, 8, "tall"], ["block", 9, 6, 6, 5, 8, "tall"], ["block", 46, 0, 5, 6, 8, "tin"], ["block", 52, 6, 5, 5, 8, "tall"],
		["block", 52, 0, 5, 4, 8, "tall"], ["block", 51, 4, 1, 7, 4, "shed"], ["block", 46, 8, 5, 3, 8, "tall"],
	],
	"things": [
		# the sea wall: a way out
		["way_out", 57, 26, "wall", "the sea wall. Its top is 9 tiles above the last awning, or 11 in a month marked for it, when the upper awning is torn away."],
		["awning", 55, 26, 2, 1, 4, "the last awning, 9 tiles under the top of the sea wall. In a month marked for the wall it is torn away."],
		["awning", 55, 28, 2, 1, 2, "the awning under it, 11 tiles under the top of the sea wall"],
		["last", "wall-1", "guard", "any", [[45, 26]], "stands on the quay before the sand on the last day"],
		["last", "wall-2", "guard", "any", [[42, 22]], "stands in the square before the sand on the last day"],
		# the grey cat's perch
		["sleep", 0, 30, "grey", "the grey cat's high perch on the harbour light. With the big fish the way to it is the sea road: the whole chain of boats from the wet sand, where no dog goes."],
		["cat", 0, 31, "grey", "the grey cat sits here some days, one step under her perch"],
		["cat", 55, 9, "grey", "the grey cat sits here some days, on the roof by the sea wall"],
		# a leader's post
		["leader", 30, 25, "quay", "on the quay end of the stage, in the open"],
		["cover", 30, 22, "quay", "under the boat on trestles behind the fountain"],
		["hull", 29, 22, 3, 1, 2, "a boat on trestles behind the fountain: stand on it, or hide under it"],
		# the old cat's round, second and third stops
		["old", "stop-2", "walk", "", [[5, 13], [13, 13], [14, 11], [27, 11]], "the pack: he walks out along the low wall and looks down. Today's pack and its leader are drawn true. On the way a terrier goes for him."],
		["old", "stop-3", "walk", "", [[40, 25], [46, 25], [54, 25], [54, 28]], "the print: he walks onto the wet sand and stands beside a paw print. It is the month's mark."],
		["lookout", 22, 11, "the low wall over the square"],
		["lookout", 0, 30, "the grey cat's perch: the whole harbour"],
		# dogs that may be dealt here
		["dog", "hs-1", "round", "t", [[4, 17], [4, 13], [12, 13]], "the terrier that goes for the old cat on the first day"],
		["dog", "hs-2", "round", "th", [[21, 18], [21, 24], [18, 24]], "walks round the lamp on the west floor"],
		["dog", "hs-3", "round", "thw", [[38, 18], [38, 24], [41, 24]], "walks the east floor round the lamp"],
		["dog", "hs-4", "guard", "hb", [[37, 22]], "sits under the lamp at the foot of the stage"],
		["dog", "hs-5", "round", "tw", [[16, 21], [19, 21], [19, 17]], "walks the west floor from the lamp to the stair"],
		["dog", "hs-6", "round", "th", [[25, 14], [33, 14], [34, 18]], "walks the back of the stage under the low wall"],
		["dog", "hs-7", "round", "tw", [[7, 26], [11, 26], [11, 24]], "walks the west quay and turns at its end"],
		["dog", "hs-8", "guard", "tb", [[50, 13]], "sits on the east lane over the square"],
		["dog", "hs-9", "sleep", "hb", [[9, 25]], "asleep on the west quay, under the harbour light"],
		["dog", "hs-10", "round", "th", [[37, 16], [40, 17], [40, 21]], "walks the foot of the east stair"],
		["pack", "hs-p1", "round", "thw", [[40, 20], [42, 20], [42, 25]], "comes out on the east floor, between the fish boxes and the stair"],
		["pack", "hs-p2", "round", "thw", [[47, 12], [55, 12], [55, 14]], "comes out on the east lane"],
		["pack", "hs-p3", "round", "thw", [[3, 19], [3, 17], [5, 14]], "stands in the gap to the fish market"],
		["pack", "hs-p4", "round", "thw", [[16, 17], [20, 18], [20, 20]], "comes down the west stair into the square"],
		# cloth
		# hides
		["hide", 27, 17, 1, 2, "baskets beside the stall"],
		["hide", 32, 17, 1, 2, "baskets beside the stall"],
		["hull", 41, 18, 3, 1, 2, "a boat on trestles on the quay: stand on it, or hide under it"],
		["hide", 16, 27, 2, 1, "lobster pots on the quay edge"],
		["hide", 4, 15, 2, 1, "weeds on the west lane"],
		["hide", 25, 27, 2, 1, "nets on the west corner of the stage"],
		["hide", 33, 26, 2, 1, "ropes on the quay end of the stage"],
		["hide", 47, 15, 2, 1, "weeds on the east lane"],
		["hull", 47, 24, 3, 1, 2, "a boat pulled up on the sand"],
		# loose things
		["loose", 28, 16, "a jar on the west end of the stall"],
		["loose", 31, 16, "a jar on the east end of the stall"],
		["loose", 29, 19, "a can on the fountain rim, facing the quay"],
		["loose", 25, 24, "a fish box on the crates by the quay"],
		["loose", 24, 12, "a pot on the steps of the low wall"],
		["loose", 3, 20, "a pot on the rail over the inlet"],
		["loose", 21, 8, "a tile on the second house"],
		["loose", 8, 24, "a can on the crate on the west quay"],
		["loose", 15, 25, "an oar on the boat in the west floor"],
		["loose", 39, 26, "a can on the crate by the quay"],
		["loose", 43, 23, "a fish box in the east floor"],
		["loose", 51, 17, "a pot on the shed over the east lane"],
		["loose", 55, 20, "a tile over the sand"],
		["fish", 38, 12, "in the flower bed under the wall"],
		["loose", 41, 11, "a pot on the low edge over the east stair"],
		["loose", 11, 16, "a pot on the rail by the west stair"],
		["fish", 38, 33, "on the third raft of the sea road"],
		["fish", 27, 33, "on the narrow raft of the sea road"],
		# where a scene stands
		["mark", 30, 26, "slip", "the day's leader on the quay end of the stage, open to a camera in the west"],
		["mark", 24, 26, "slip-look", "where that leader faces"],
		["mark", 0, 31, "evening-grey", "the grey cat on her perch in the evening"],
		["mark", 52, 25, "evening-old", "the old cat waits here at dusk on the first day"],
		["mark", 54, 27, "print", "the wet sand by the quay, where the print is"],
		["mark", 56, 25, "edge-wall", "the foot of the sea wall, and its faded number"],
		["loose", 23, 1, "a pot on the ladder ledge of the second house"],
		["loose", 13, 17, "a pot over the west floor"],
		["loose", 22, 10, "a tile behind the chimney"],
		["loose", 39, 10, "a tile over the east bed"],
		["loose", 56, 18, "a tile over the sand"],
		["fish", 20, 1, "on the chimney of the second house"],
		["loose", 53, 16, "a pot on the rail over the east lane"],
		["loose", 8, 17, "a pot over the west lane"],
		["loose", 37, 11, "a tile over the east stair"],
		["loose", 24, 10, "a pot over the back of the stage"],
		["loose", 4, 10, "a tile over the west lane"],
		["loose", 6, 11, "a pot on the sill"],
		["loose", 48, 11, "a pot on the sill"],
		# pickups
		["fish", 30, 16, "on the stall"],
		["fish", 32, 33, "on the crates of the sea road's big raft"],
		["fish", 42, 18, "under the boat on the east floor"],
		["fish", 12, 19, "on the roof over the west quay"],
		["fish", 25, 2, "in the alley between the second and the third house: a fall is not for nothing"],
		["fish", 42, 2, "in the alley before the last house"],
		["fish", 8, 33, "on a raft of the sea road"],
		["fish", 54, 1, "on the last roof over the square"],
		["fish", 5, 2, "on the first roof over the square"],
		["fish", 48, 20, "on the roof over the sand"],
		["fish", 54, 26, "on the wet sand"],
		["fish", 45, 33, "on the first raft of the sea road"],
		["fish", 18, 32, "on the smallest raft of the sea road"],
		["milk", 12, 21, "on the roof over the west quay"],
		["catnip", 20, 22, "on the lamp in the west floor"],
		# finds: each asks a different skill
		["find", 30, 18, "dash", "on the fountain, in the middle of the open square"],
		["find", 37, 2, "climb", "on the fourth house over the square"],
		["find", 0, 32, "cross", "on the harbour light, two steps under the grey cat's perch"],
		["find", 45, 9, "time", "on the cracked tiles of the east roof"],
		# roofs
		["pigeons", 20, 11, "on the low wall over the square: flushed, they pull every dog below to the noise"],
		["pigeons", 8, 22, "on the roofs over the inlet: sneak through them, or wake the west quay"],
		["pigeons", 10, 9, "on the roof over the west lane"],
		["crow", 28, 0, 5, 12, "over the chimney row in the middle: stand by a chimney as it dives, or wait it out"],
		["tiles", 46, 8, 1, 4, "a cracked strip on the east roof"],
		["tiles", 11, 20, 1, 4, "a cracked strip on the roof over the west quay"],
		["puddle", 54, 29, 3, 1, "wet sand at the water's edge: a running cat slides"],
		# the sea edge
		["kerb", 0, 29, 2, 1],     # behind the top of the harbour light: a cat that lands running stops here
		["kerb", 6, 27, 3, 1], ["kerb", 10, 27, 14, 1], ["kerb", 24, 27, 12, 1], ["kerb", 36, 27, 10, 1],
		# what this place teaches
		["beat", 26, 11, "1 teach: from the low wall the whole square is seen, and nothing in it is higher than a 4."],
		["beat", 21, 21, "2 develop: the lamp. From the edge of the stage a timed jump lands on it, four over the dogs of the west floor."],
		["beat", 29, 24, "3 develop: the leader is a 12 and nothing near it is over a 2. A drop is not enough: add a loose thing, a friend or bait."],
		["beat", 45, 30, "4 twist: with the big fish the grey cat's perch is in sight across the water, and the way to it is the whole sea road."],
		# a clothes line over the first alley: time the jump on the washing and it throws the cat over, or up onto a chimney
		["line", 14, 4, 19, 4, "washing over the alley: a jump timed on it rises 4.5"],
		# a wire over the last alley
		["wire", 38, 3, 44, 3, "a wire over the last alley: slow and sure where the jump is timed, unless it is the live one"],
	],
}
