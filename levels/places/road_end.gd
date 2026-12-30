extends RefCounted
## Road End: the west end of the lower town. The road out of town leaves here along a sea cliff,
## the kitten's hole is in a wall of the middle lane, and a stone mole runs out into the sea.
## Two walls of rock make the way: the hill spur in the east is passed on the quay, and the sea spur in
## the west is passed at the top. So the way from home to the leader on the mole (his row is still called "slip") goes down, up and down again.
## Heights: the top 12, the middle lanes 6, the quay 0.

const DATA := {
	"id": "road_end",
	"name": "Road End",
	"origin": [0, 2],
	"size": [60, 34],
	"idea": "A cat's door is a dog's wall. The kitten's hole, the fence gap above it and the gate that wears a 6 let a cat through and stop a dog.",
	"open": [[0, 12, 12, 4, "the road out"]],
	"terrain": [
		# the ground of the three terraces, the sea, and the hill over the road
		["ground", 12, 0, 48, 4, 12],
		["ground", 12, 4, 48, 12, 6],
		["ground", 12, 16, 48, 12, 0],
		["sea", 0, 16, 12, 18],
		["sea", 12, 28, 48, 6],
		["ground", 0, 12, 12, 4, 6],
		["cliff", 0, 0, 12, 4, 26], ["cliff", 0, 4, 12, 8, 20],
		# houses everywhere, then the lanes are cut out of them
		["block", 12, 4, 48, 12, 6, "house"],
		["block", 12, 16, 48, 8, 6, "house"],
		# the rib to the next valley: a door at the top, a cat's saddle beside it, rock below
		["cliff", 57, 11, 3, 5, 11], ["cliff", 57, 16, 3, 8, 8],
		# both gates through the rib wear a 3 (their rows are in the Laundry)
		["yard", 57, 4, 3, 7, 12],
		# the hill spur: passed on the quay
		["cliff", 45, 0, 3, 16, 24], ["cliff", 45, 18, 3, 6, 11],
		["yard", 45, 16, 3, 2, 8],               # the spur's shoulder: a cat hops over it from the middle lane, a dog goes round by the quay
		["yard", 46, 24, 1, 4, 1],
		# the sea spur: a wall of rock with two gates that wear a 4, one at the top and one on the quay
		["cliff", 21, 4, 3, 3, 13],
		["cliff", 21, 7, 3, 17, 14],
		["cliff", 22, 4, 1, 20, 20],
		["gate", 22, 0, 1, 4, 4, 10],
		# --- the east stairs (x 48..56): the top door, stairs, lane, stairs, quay ---
		["stairs", 48, 6, 3, 6, "n", 6],
		["ground", 48, 4, 3, 2, 12],
		["ground", 48, 12, 9, 4, 6],
		["ground", 54, 16, 3, 2, 6],
		["stairs", 54, 18, 3, 6, "n", 0],
		["block", 51, 4, 6, 1, 4, "ledge"], ["block", 51, 5, 1, 7, 4, "ledge"],
		["block", 48, 16, 6, 1, 4, "ledge"], ["block", 53, 17, 1, 7, 4, "ledge"],
		["block", 48, 17, 2, 6, 4, "tin"], ["block", 48, 23, 2, 1, 2, "ledge"],
		["block", 54, 11, 2, 1, 2, "ledge"], ["block", 53, 11, 1, 1, 4, "ledge"],
		["block", 50, 23, 2, 1, 2, "ledge"], ["block", 52, 23, 1, 1, 4, "ledge"],
		["block", 48, 24, 1, 1, 2, "crate"], ["block", 44, 24, 1, 1, 2, "crate"],   # one each side of the spur's foot: crate, step, crate
		["yard", 36, 24, 1, 4, 1],               # a raised step on the quay
		# --- the kitten's side (x 24..44) ---
		# the quay goes round the slip basin
		["ground", 24, 20, 12, 4, 0],
		["ground", 21, 24, 6, 4, 0], ["sea", 27, 24, 6, 4], ["sea", 21, 28, 6, 6],
		["gate", 22, 24, 1, 4, 4, 10],
		["cliff", 22, 28, 1, 3, 5],              # the spur's foot runs on into the sea: nobody hops round the end of the door
		["stairs", 40, 18, 3, 6, "n", 0],
		["ground", 40, 16, 3, 2, 6],
		# the middle lane: the kitten's lane in the east, a corner, and the lane over the basin
		["ground", 33, 12, 12, 4, 6],
		["ground", 24, 16, 12, 4, 6],
		["yard", 32, 16, 1, 4, 7],               # a raised step: hop it, and a dog stops
		# stairs to the top lane, at the far end from the kitten
		["stairs", 24, 10, 3, 6, "n", 6],
		["ground", 24, 4, 3, 6, 12],
		["yard", 34, 0, 1, 4, 13],
		# the kitten's hole, and beside it the gate that wears a 6: a porch in the front of the house, with the kitten's milk at the back
		# of it. Only the big tomcat's 6 opens it. It was an alley open to the roofs and the top lane, and the owner walked round the gate.
		["ground", 38, 10, 3, 2, 6],
		["gate", 38, 10, 3, 2, 6, 6],
		["opening", 37, 11, 1, 1, 6],
		# roofs: gutters 2 under the top lane, houses, an alley
		["block", 27, 4, 10, 1, 4, "ledge"], ["block", 42, 4, 3, 1, 4, "ledge"], ["block", 27, 5, 1, 11, 4, "ledge"],
		["yard", 31, 5, 4, 7, 6],                # an alley 4 wide: a timed jump, or down and up the sills
		["block", 42, 11, 2, 1, 2, "ledge"], ["block", 44, 11, 1, 1, 4, "ledge"],
		["block", 28, 15, 2, 1, 2, "ledge"], ["block", 30, 15, 1, 1, 4, "ledge"],
		["block", 35, 11, 1, 1, 2, "ledge"], ["block", 36, 11, 1, 1, 4, "ledge"],
		# the row under the lane
		["block", 36, 16, 4, 1, 4, "ledge"], 		["block", 36, 17, 1, 7, 4, "ledge"], ["block", 36, 18, 1, 1, 8, "chimney"], ["block", 39, 17, 1, 7, 4, "ledge"], ["block", 43, 16, 2, 8, 4, "shed"],
		["block", 36, 23, 2, 1, 2, "ledge"], ["block", 38, 23, 1, 1, 4, "ledge"],
		# --- the corner, the road and the mole (x 12..20) ---
		["stairs", 12, 6, 3, 6, "n", 6],
		["ground", 12, 4, 3, 2, 12],
		["ground", 12, 12, 3, 4, 6],
		["ground", 12, 16, 9, 4, 6],
		["stairs", 18, 18, 3, 6, "n", 0],
		["block", 15, 4, 6, 1, 4, "ledge"], ["block", 15, 5, 1, 1, 4, "ledge"], ["block", 15, 6, 1, 6, 8, "chimney"], ["block", 15, 11, 1, 4, 2, "ledge"],
		["block", 18, 12, 3, 4, 4, "house"],
		["block", 15, 15, 1, 1, 2, "ledge"], ["block", 16, 15, 5, 1, 2, "ledge"],
		["block", 12, 20, 6, 4, 4, "shed"], ["block", 14, 22, 1, 2, 8, "tall"], ["block", 12, 21, 3, 1, 8, "tall"],
		# the way over the corner, out of the dogs' sight: up these steps, across on the crate in the lane, on to the ledge
		["block", 12, 23, 2, 1, 2, "ledge"], ["block", 13, 22, 1, 1, 6, "house"], ["block", 15, 19, 1, 1, 2, "crate"],
		["block", 15, 23, 3, 1, 2, "ledge"],
		["block", 16, 12, 2, 3, 4, "house"],
		["yard", 11, 12, 1, 4, 7],               # a raised step where the road leaves the town
		["block", 10, 12, 2, 1, 2, "ledge"],     # the gutter over the road's mouth: Tux goes round by it, above the lane where he died
		["yard", 11, 24, 1, 4, 1],               # and one where the mole leaves the quay
		# the stairs at the corner are open: the plain way down to the mole, and the dogs of the corner and the quay hold it
		["ground", 0, 24, 11, 4, 0],              # the mole: it runs west into the sea, under the road out
		# ways up from the ground
		["block", 15, 0, 1, 1, 2, "crate"],
		["block", 19, 3, 1, 1, 2, "crate"], ["block", 24, 3, 1, 1, 2, "crate"],   # one each side of the pass: a cat goes crate, step, crate and never touches the lane
		["block", 30, 0, 1, 1, 2, "barrel"],
		["block", 43, 0, 1, 1, 2, "crate"], ["block", 35, 0, 1, 1, 2, "crate"],
		["block", 52, 0, 1, 1, 2, "barrel"],
		["block", 56, 0, 1, 1, 2, "crate"],
		["block", 52, 12, 1, 1, 2, "crate"],
		["block", 27, 16, 1, 1, 2, "barrel"],
		["block", 36, 12, 1, 1, 2, "crate"],
		["block", 7, 24, 1, 1, 2, "bollard"],
		["block", 15, 24, 1, 1, 2, "bollard"],    # 7 tiles from the quay door: from nearer a cat jumps over the leaf
		["block", 39, 24, 1, 1, 2, "bollard"],
		["block", 24, 20, 1, 1, 2, "crate"], ["block", 29, 23, 1, 1, 2, "post"], ["block", 53, 26, 1, 1, 2, "crate"],   # a mooring post on the basin: thin, so the camera sees past it
		# lamp posts: four up, over a dog's round. Only a timed jump from a sill or a crate gets there, and a drop from it is a 7
		["block", 40, 15, 1, 1, 4, "post"], ["block", 39, 0, 1, 1, 4, "post"], ["block", 12, 17, 1, 1, 4, "post"], ["block", 25, 19, 1, 1, 4, "post"],
		["block", 5, 27, 1, 1, 4, "post"], ["block", 13, 24, 1, 1, 4, "post"], ["block", 50, 27, 1, 1, 4, "post"], ["block", 35, 27, 1, 1, 4, "post"],
		["block", 48, 0, 1, 1, 4, "post"], ["block", 49, 15, 1, 1, 4, "post"], ["block", 26, 0, 1, 1, 4, "post"],
		# boats in the bay
		["jetty", 40, 31, 3, 2, 0],              # with the two below: the sea way round the hill spur, out of every dog's sight
		["jetty", 47, 31, 3, 2, 0],
		["jetty", 52, 32, 2, 2, 0],
		["block", 49, 31, 1, 1, 2, "cabin"],
	],
	"things": [
		# the road out
		["way_out", 0, 13, "road", "the road out of town. It wears the last leader's number: 20, or 24 in a month marked for the road."],
		["last", "road-leader", "guard", "L", [[1, 13]], "the last leader, on open ground with nothing above it"],
		["last", "road-1", "guard", "any", [[7, 12]], "the pack on the road"],
		["last", "road-2", "guard", "any", [[7, 14]], "the pack on the road"],
		["last", "road-3", "guard", "any", [[9, 13]], "the pack on the road"],
		["last", "road-4", "guard", "any", [[4, 12]], "the pack on the road"],
		["last", "road-5", "guard", "any", [[4, 15]], "the pack on the road"],
		["corner", 15, 15, "the ledge at the corner, where the kitten waits on the last day"],
		["kerb", 0, 15, 10, 1],
		# the kitten's hole
		["sleep", 37, 11, "kitten", "the kitten's hole in the wall, from the second day. A hound of the pack sits in front of it."],
		# the two posts of a leader
		["leader", 54, 2, "hill", "on the hill lane, just inside the top gate: raise it and the leader looks at you. The kitten's hole is down the stairs, round the foot of the rock and up again"],
		["awning", 53, 0, 2, 1, 2, "an awning against the hill wall"],
		["cover", 53, 0, "hill", "under the awning on the hill lane"],
		["leader", 1, 26, "slip", "at the end of the mole, with the sea on three sides and the road out above it"],
		["cover", 2, 25, "slip", "under the boat-builder's awning on the mole"],
		["awning", 2, 25, 2, 1, 2, "the boat-builder's awning on the mole"],
		["awning", 16, 17, 3, 1, 2, "an awning over the corner lane: the stepping stone from the sheds to the sills"],
		# dogs that may be dealt here
		["dog", "re-1", "round", "thw", [[43, 14], [34, 14], [34, 17]], "walks past the kitten's hole"],
		["dog", "re-2", "round", "th", [[13, 14], [13, 17], [19, 17]], "walks the lane at the corner"],
		["dog", "re-3", "round", "tw", [[30, 17], [25, 17], [25, 13]], "walks the lane over the basin and up the stairs"],
		["dog", "re-4", "round", "thw", [[21, 26], [19, 26], [19, 19]], "comes round from the quay door and walks the corner stairs, up and down: the short way from the mole"],
		["dog", "re-5", "sleep", "hb", [[49, 25]], "asleep on the quay under the east stairs"],
		["dog", "re-6", "round", "tw", [[34, 25], [34, 22], [28, 22]], "turns the corner behind the basin: seen late, from either arm"],
		["dog", "re-7", "guard", "tb", [[49, 2]], "sits at the head of the east stairs, before the hill spur"],
		["dog", "re-8", "round", "th", [[49, 13], [55, 13], [55, 16]], "turns the corner between the two flights of the east stairs: the cat times it at the turn"],
		["dog", "re-9", "guard", "tb", [[27, 2]], "sits on the top lane before the pass over the sea spur"],
		["dog", "re-10", "round", "thw", [[57, 25], [54, 25], [54, 27]], "walks the quay inside the west gate: in the months when the low road is watched"],
		["pack", "re-p1", "guard", "hb", [[37, 13]], "sits in front of the kitten's hole"],
		["pack", "re-p2", "round", "thw", [[3, 13], [10, 13], [10, 15]], "comes in along the road"],
		["pack", "re-p3", "round", "thw", [[43, 2], [36, 2]], "comes out on the top lane, by the hill spur"],
		# cloth
		["awning", 28, 16, 3, 1, 2, "an awning on the lane"],
		# hides
		["hide", 13, 19, 2, 1, "weeds at the corner"],
		["hide", 40, 14, 2, 1, "baskets by the kitten's wall"],
		["hide", 28, 17, 3, 1, "under the awning"],
		["hull", 29, 20, 3, 1, 2, "a boat on trestles by the basin: stand on it, or hide under it"],
		["hide", 12, 27, 2, 1, "lobster pots at the head of the mole"],
		["hide", 8, 24, 2, 1, "nets on the mole"],
		["hide", 3, 27, 2, 1, "coiled rope at the end of the mole"],
		["hide", 24, 6, 3, 1, "weeds at the head of the stairs"],
		["hide", 17, 1, 2, 1, "weeds by the pass"],
		["hide", 38, 26, 2, 1, "crab pots on the quay"],
		["hide", 43, 25, 2, 1, "nets at the foot of the hill spur"],
		["hide", 38, 1, 2, 1, "weeds under the hill wall"],
		["hide", 47, 26, 2, 1, "a net heap at the foot of the hill spur"],
		["hide", 52, 13, 2, 1, "crates between the two flights"],
		["hide", 51, 3, 2, 1, "weeds inside the top gate"],
		["hide", 28, 3, 2, 1, "weeds on the top lane"],
		# loose things
		["loose", 17, 4, "a pot in the gutter over the corner"],
		["loose", 15, 24, "a can on the bollard, over the quay"],
		["loose", 12, 22, "a pot on the hidden steps: roll it down on the quay, and the dog leaves the stairs"],
		["loose", 14, 21, "a tile on the corner roof, over the lane: it falls on the dog of the corner"],
		["loose", 36, 11, "a pot on the sill beside the kitten's hole: it falls on whatever sits in front"],
		["loose", 30, 15, "a can on the sill"],
		["loose", 27, 5, "a tile on the gutter's edge"],
		["loose", 5, 26, "a float on the mole: roll it at the leader"],
		["loose", 55, 25, "a float on the quay: roll it at the sleeper"],
		["loose", 43, 16, "a pot on the shed under the lane"],
		["loose", 24, 3, "a pot on the crate by the pass"],
		["loose", 53, 11, "a pot on the sill"],
		["loose", 38, 23, "a float on the sill over the quay"],
		["loose", 33, 18, "a float on the edge of the lane, over the basin"],
		["loose", 15, 23, "a float on the shed's sill, over the quay"],
		["loose", 52, 23, "a float on the sill over the quay"],
		["loose", 51, 5, "a pot on the gutter's edge"],
		["loose", 17, 15, "a pot on the sill at the corner"],
		["loose", 20, 5, "a tile on the roof's edge, over the pass"],
		# pickups
		["fish", 29, 8, "on the roof west of the alley"],
		["fish", 43, 21, "on the shed at the foot of the hill spur"],
		["fish", 49, 20, "on the shed by the east stairs"],
		["fish", 30, 20, "under the boat by the basin"],
		["fish", 54, 8, "on the roof by the rib"],
		["fish", 39, 5, "on the roof over the kitten's porch"],
		["fish", 58, 9, "on the ledge by the wall, out of the dogs' reach"],
		["fish", 43, 0, "on the crate under the hill wall"],
		["loose", 15, 0, "a pot on the crate above the corner stairs"],
		["loose", 35, 0, "a pot on the crate you climb by, over the top lane's dog"],
		["loose", 56, 0, "a pot on the crate by the top door"],
		["loose", 31, 7, "a pot on the ledge over the alley"],
		["fish", 15, 6, "on the chimney over the corner"],
		["loose", 39, 16, "a pot on the ledge at the end of the kitten's lane"],
		["loose", 41, 17, "a float at the head of the alley stairs: roll it down at whoever climbs"],
		["fish", 11, 24, "on the step of the mole: hop up for it, and no dog follows"],
		["loose", 44, 11, "a pot on the sill by the hill spur"],
		["loose", 13, 5, "a barrel hoop at the head of the corner stairs: roll it down at the dog of the corner"],
		["loose", 10, 12, "a pot in the gutter over the road's mouth"],
		["fish", 53, 26, "on the crate at the foot of the east stairs"],
		["fish", 41, 32, "on the boat on the sea way"],
		["fish", 26, 0, "on the lamp post by the pass"],
		["fish", 48, 0, "on the lamp post inside the top door"],
		["fish", 50, 27, "on the lamp post over the sleeper"],
		["fish", 13, 22, "on the shed over the quay"],
		["milk", 43, 8, "on the roof east of the alley"],
		["catnip", 19, 13, "on the low house over the corner"],
		# the ham that makes Tux a 4: one of these a month, each at the end of a climb or a crossing on this side of the wall
		["ham", 58, 6, "2", "on the ledge by the wall, over the gate he came in by"],
		["ham", 28, 7, "2", "on the roof by the sea spur, over the next gate"],
		["ham", 49, 31, "2", "on the cabin of the boat in the bay"],
		# finds: each asks a different skill
		["find", 19, 8, "climb", "on the roof over the corner"],
		["find", 30, 20, "sneak", "under the boat by the basin, inside a dog's round"],
		["find", 52, 32, "cross", "on the far boat in the bay: two jumps over open water"],
		["find", 55, 6, "time", "on the roof by the top door, under the crow"],
		# cats
		["cat", 18, 6, "grey", "the grey cat sits here some days, on the roof with her back to the lane"],
		# roofs
		["pigeons", 20, 2, "before the top gate: sneak through them, or be thrown and wake the lane"],
		["pigeons", 44, 24, "gulls on the crate at the foot of the hill spur: sneak past, take the lane, or go round by the boats"],
		["pigeons", 37, 20, "on the shed under the kitten's lane"],
		["pigeons", 50, 19, "on the shed over the east quay"],
		["pigeons", 43, 9, "on the roof over the kitten's porch"],
		["tiles", 53, 4, 6, 1, "the rotten gutter below the hill post: it gives way under a cat that waits there"],
		["pigeons", 46, 16, "on the shoulder of the hill spur: sneak through them, or be thrown down the far side"],
		["wire", 30, 8, 35, 8, "a wire over the alley: slow and sure, unless it is the live one"],
		["mark", 9, 14, "fall", "where Tux dies: the open road, the town behind him, the sea in front"],
		["mark", 0, 14, "half-mid", "the leader in the middle of the half ring of dogs"],
		["mark", 10, 12, "gutter", "the ledge over the road's mouth, where Tux goes round"],
		["mark", 1, 13, "edge-road", "the road out of town, and its faded number"],
		["mark", 37, 11, "evening-kitten", "the kitten's hole, where it sleeps"],
		["crow", 52, 5, 5, 6, "the roof by the top door"],
		["crow", 35, 5, 2, 6, "the narrow roof between two alleys: land and leave at once, or wait on the edge until it has dived"],
		["tiles", 30, 5, 1, 10, "a cracked strip on the edge you jump from: run and jump, or fall into the alley"],
		["tiles", 16, 9, 5, 1, "a cracked strip on the roof over the corner"],
		["lookout", 16, 11, "over the road and the corner"],
		# the sea edge
		["kerb", 0, 27, 5, 1], ["kerb", 6, 27, 12, 1], ["kerb", 19, 27, 2, 1], ["kerb", 21, 27, 6, 1], ["kerb", 0, 24, 7, 1], ["kerb", 33, 27, 7, 1], ["kerb", 41, 27, 5, 1], ["kerb", 47, 27, 9, 1], ["kerb", 27, 23, 6, 1],
		# what this place teaches
		["beat", 37, 13, "1 teach: the hole. A cat walks in. The hound in front of it cannot."],
		["beat", 39, 12, "2 develop: the gate beside it wears a 6. Tux pushes a 2. The big tomcat pushes a 6."],
		["beat", 39, 3, "3 twist: the fence gap at the top of the alley. From the top lane the hole is reached from behind."],
		["beat", 11, 26, "4 test: the mole. One way on, one way off, and the leader at the end of it."],
	],
}
