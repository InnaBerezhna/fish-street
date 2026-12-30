extends RefCounted
## The Laundry: the home valley, between two rock ribs. Every day starts on the laundromat's roof.
## Two spurs of rock run down from the hill and cut the valley into three yards that meet only on the
## quay: the Steps in the west, the home court in the middle, the broad stair in the east.
## Heights: the top 12, the middle lanes 6, the quay 0 with its wharf at 2.

const DATA := {
	"id": "laundry",
	"name": "The Laundry",
	"origin": [60, 2],
	"size": [60, 34],
	"idea": "Your number is your height. Home is a ladder of 2, 4 and 6 over a lane, and the first dog walks under it.",
	"open": [],
	"terrain": [
		# the ground of the three terraces and the sea
		["ground", 0, 0, 60, 4, 12],
		["ground", 0, 4, 60, 12, 6],
		["ground", 0, 16, 60, 12, 0],
		["sea", 0, 28, 60, 6],
		# houses everywhere, then the lanes are cut out of them
		["block", 0, 4, 60, 12, 6, "house"],
		["block", 0, 16, 60, 8, 6, "house"],
		# the two ribs. A wall of rock runs down each, and the only ways through are its two gates, one at the top and one on the quay.
		# Both gates of a rib wear one number: 2 to the lower town, 3 to the kitten's end of it
		["cliff", 0, 11, 3, 5, 11], ["cliff", 0, 16, 3, 8, 8],
		["cliff", 0, 4, 1, 12, 20], ["cliff", 0, 16, 1, 8, 16],
		["gate", 0, 0, 1, 4, 3, 10],
		["gate", 0, 24, 1, 4, 3, 10],
		["cliff", 0, 28, 1, 3, 5],               # the rib's foot runs on into the sea: nobody hops round the end of the door
		["cliff", 57, 11, 3, 5, 11], ["cliff", 57, 16, 3, 8, 8],
		["cliff", 59, 4, 1, 12, 20], ["cliff", 59, 16, 1, 8, 16],
		["yard", 1, 4, 2, 7, 12],                # a ledge on each side of the wall: up here a cat looks at the next valley and does not get there
		["yard", 57, 4, 2, 7, 12],
		["gate", 59, 0, 1, 4, 2, 10],
		["gate", 59, 24, 1, 4, 2, 10],           # the first gate of the game: Tux pushes a 2, so it opens to him as he is
		["cliff", 59, 28, 1, 3, 5],              # and its foot in the sea, as in the west
		# the two spurs: every layer squeezes past their feet on the quay
		["cliff", 14, 0, 3, 16, 24], ["cliff", 14, 18, 3, 6, 11],
		["yard", 14, 16, 3, 2, 8],               # the rock's shoulder: a cat hops over it from the middle lane, a dog goes round by the quay
		["cliff", 44, 0, 3, 16, 24], ["cliff", 44, 18, 3, 6, 11],
		["yard", 44, 16, 3, 2, 8],               # the same in the east: so from home there is a middle road as well as the quay, and it leads to the top gates
		["yard", 15, 24, 1, 4, 1],               # a raised step at each foot: hop it and the dog behind you stops
		["yard", 45, 24, 1, 4, 1],
		["yard", 5, 0, 1, 4, 13],                # and one on the top lane of the Steps
		# --- the quay: a raised wharf in the middle ---
		["ground", 19, 24, 12, 4, 2],
		["stairs", 17, 24, 2, 4, "e", 0],
		["stairs", 31, 24, 2, 4, "w", 0],
		# --- the Steps (x 3..13): quay, stairs west, lane, stairs east, top lane ---
		["stairs", 3, 18, 3, 6, "n", 0],
		["ground", 3, 16, 3, 2, 6],
		["ground", 3, 12, 11, 4, 6],
		["stairs", 11, 6, 3, 6, "n", 6],
		["ground", 11, 4, 3, 2, 12],
		["block", 3, 4, 8, 1, 4, "ledge"],       # gutters: 2 under the lane, out of a dog's way, and a jump back up
		["block", 10, 5, 1, 7, 4, "ledge"],
		["block", 3, 5, 2, 7, 4, "house"],
		["block", 6, 16, 8, 1, 4, "ledge"],
		["block", 6, 17, 1, 6, 4, "ledge"], ["block", 6, 23, 1, 1, 2, "ledge"],
		["block", 11, 17, 3, 7, 4, "shed"],
		["block", 7, 23, 3, 1, 2, "ledge"], ["block", 10, 23, 1, 1, 4, "ledge"],
		["block", 7, 11, 3, 1, 2, "ledge"],
		# --- the broad stair (x 47..56): quay, stairs, lane, a stair that climbs east, a terrace at the top ---
		["stairs", 54, 18, 3, 6, "n", 0],
		["ground", 54, 16, 3, 2, 6],
		["ground", 47, 12, 10, 4, 6],
		["ground", 47, 9, 1, 3, 6],
		["stairs", 48, 9, 6, 3, "e", 6],
		["ground", 54, 4, 3, 8, 12],
		["block", 47, 4, 7, 5, 4, "house"], ["block", 53, 5, 1, 2, 8, "chimney"],
		["block", 47, 16, 7, 1, 4, "ledge"],
		["block", 53, 17, 1, 6, 4, "ledge"],
		["block", 47, 17, 2, 6, 4, "tin"],
		["block", 47, 23, 2, 1, 2, "ledge"], ["block", 52, 23, 2, 1, 2, "ledge"],
		# --- the home court (x 17..43) ---
		# the middle lane: west bend, the first dog's lane, east bend
		["ground", 17, 12, 7, 4, 6],
		["ground", 20, 16, 15, 4, 6],
		["ground", 31, 12, 13, 4, 6],
		["stairs", 36, 18, 3, 6, "n", 0],
		["ground", 36, 16, 3, 2, 6],
		["yard", 35, 12, 1, 4, 7],               # east of home: a raised step, a dog stops here
		# the drying yard behind home, between two high houses
		["yard", 25, 0, 10, 4, 12],
		["block", 17, 0, 8, 4, 6, "house"],
		["block", 35, 0, 9, 4, 6, "house"],
		["block", 25, 0, 1, 2, 4, "ledge"], ["block", 26, 0, 1, 2, 2, "ledge"],
		["block", 34, 0, 1, 2, 4, "ledge"], ["block", 33, 0, 1, 2, 2, "ledge"],
		# home, the laundromat: the roof (6), the ledge (4), the porch with the dryers (2), and the old cat's hollow in its front
		["block", 24, 4, 7, 7, 6, "laundry"],
		["ground", 24, 11, 7, 5, 6],
		["block", 24, 11, 7, 5, 2, "terrace"],
		["block", 24, 10, 3, 1, 4, "ledge"],
		["block", 29, 6, 1, 1, 8, "chimney"],
		["block", 24, 15, 2, 1, 2, "dryer"],
		["opening", 27, 15, 1, 1, 6],
		["block", 24, 4, 7, 1, 4, "ledge"], ["block", 30, 5, 1, 4, 4, "ledge"], ["block", 24, 5, 1, 4, 4, "ledge"],   # the gutter round home
		["block", 31, 4, 1, 8, 4, "ledge"],
		# the roofs west and east of home: houses with alleys between them
		["yard", 20, 4, 2, 8, 6],
		["block", 22, 4, 2, 8, 4, "house"],
		["yard", 36, 4, 4, 8, 6],
		# the row under the lane
		["block", 17, 16, 3, 4, 4, "shed"], ["block", 23, 15, 1, 2, 2, "crate"],     # the crates before the porch cut the home lane's long run: a dog goes round, a cat hops
		["block", 17, 20, 2, 4, 2, "shed"],
		["block", 19, 20, 6, 1, 4, "ledge"], ["block", 30, 20, 5, 1, 2, "ledge"],
		["block", 25, 20, 1, 1, 4, "ledge"],
		["block", 26, 20, 4, 4, 2, "shed"],      # a gap of 4 in the roof line: a timed jump, or down among the dogs of the wharf
		["block", 35, 16, 1, 8, 2, "ledge"], ["block", 39, 16, 1, 8, 2, "ledge"],   # low gutters beside the quay stairs: the roofs are 5 apart here
		["block", 40, 16, 4, 1, 4, "ledge"],
		["block", 42, 17, 2, 5, 4, "shed"],
		["block", 40, 22, 4, 2, 2, "ledge"],
		["block", 20, 23, 2, 1, 2, "ledge"], ["block", 22, 23, 2, 1, 4, "ledge"],

		# ladders from the middle lane to the roofs
		["block", 18, 11, 2, 1, 2, "ledge"], ["block", 17, 11, 1, 1, 4, "ledge"],
		["block", 41, 11, 3, 1, 2, "ledge"], ["block", 40, 11, 1, 1, 4, "ledge"],
		# ways up from the ground
		["block", 23, 12, 1, 1, 2, "barrel"],
		["block", 30, 16, 1, 1, 2, "crate"],
		["block", 40, 12, 1, 1, 2, "crate"],
		["block", 6, 12, 1, 1, 2, "barrel"],
		["block", 56, 12, 1, 1, 2, "crate"],
		["block", 47, 9, 1, 1, 2, "crate"],
		["block", 50, 12, 1, 1, 2, "crate"], ["yard", 53, 15, 1, 1, 6], ["yard", 52, 15, 1, 1, 7],
		["block", 3, 0, 1, 1, 2, "crate"],
		["block", 9, 0, 1, 1, 2, "barrel"],
		["block", 50, 0, 1, 1, 2, "barrel"],
		["block", 56, 3, 1, 1, 2, "crate"],
		["block", 7, 26, 1, 1, 2, "bollard"],     # this one and the last stand 7 tiles or more from the quay doors: from nearer a cat jumps over the leaf
		["block", 12, 24, 1, 1, 2, "crate"],
		["block", 24, 24, 1, 1, 2, "fishbox"],
		["block", 34, 24, 1, 1, 2, "bollard"],
		["block", 47, 24, 1, 1, 2, "crate"],
		["block", 51, 24, 1, 1, 2, "bollard"],
		# lamp posts: four up, over a dog's round. Only a timed jump from a sill or a crate gets there, and a drop from it is a 7
		["block", 26, 19, 1, 1, 4, "post"], ["block", 42, 27, 1, 1, 4, "post"], ["block", 22, 27, 1, 1, 4, "post"],
		["block", 33, 19, 1, 1, 4, "post"], ["block", 19, 15, 1, 1, 4, "post"], ["block", 42, 15, 1, 1, 4, "post"],
		["block", 13, 0, 1, 1, 4, "post"], ["block", 8, 27, 1, 1, 4, "post"], ["block", 56, 9, 1, 1, 4, "post"],
		["block", 54, 17, 1, 1, 4, "post"], ["block", 8, 15, 1, 1, 4, "post"],
		# boats and a jetty in the water: they catch a bad jump off the quay
		["jetty", 7, 31, 6, 2, 0],
		["block", 8, 31, 2, 2, 2, "cabin"],
		["jetty", 17, 31, 3, 2, 0], ["block", 19, 31, 1, 1, 2, "cabin"],   # with the boat before it: the sea way round the west rock
		["jetty", 34, 28, 2, 4, 0],
		["jetty", 40, 31, 3, 2, 0],                                        # from the jetty to the east boat: the sea way round the east rock
		["jetty", 46, 31, 5, 2, 0],
		["block", 47, 31, 2, 1, 2, "cabin"],
		# two steps up from the ledge: from here a cat jumps over the lane to the sills and stays off the dogs' ground
		["yard", 10, 15, 1, 1, 6], ["yard", 9, 15, 1, 1, 7],
	],
	"things": [
		["loose", 9, 15, "a pot on the step over the lane: bat it at the dog, then jump the lane"],
		["home", 27, 8, "the roof of the laundromat: every day starts here, with the kitten"],
		["tin", 29, 15, "the fish tin on the edge of the porch. Batted off, it rings in the lane and the first terrier comes."],
		["sleep", 27, 15, "old", "the old cat's hollow in the front of the laundromat: the first dusk only, walked to beside him at his pace"],
		["lookout", 29, 6, "the chimney over home"],
		["beat", 27, 9, "1 teach: wake on the roof. The number over Tux reads 6. Step down to the ledge and it reads 4, to the porch and it reads 2."],
		["beat", 29, 16, "2 teach: bat the tin off the porch. It rings, and the terrier with the collar comes and walks under the porch. Hop off onto it: 5 on 4, flat."],
		["beat", 22, 13, "3 develop: a second terrier in the west bend. Jump from the barrel or from the ground: a jump from the ground is a 3, it lands on its back, and a Claw finishes it."],
		["beat", 14, 25, "4 test: the foot of the rock. Every way west goes past one dog. Over the awnings, past the boats, or hop the step with the dog behind you."],
		["beat", 58, 26, "5 the first gate wears a 2, and Tux pushes a 2: this one opens. The one in the west wears a 3, and that is tomorrow's."],
		# the old cat's round, first stop
		["old", "stop-1", "walk", "", [[50, 25], [54, 25], [58, 25]], "the gate: he walks up to it and taps it twice. From now on every gate, door and shutter wears its number, and this one is a 2."],
		# dogs that may be dealt here
		["dog", "yard-1", "round", "t", [[21, 18], [32, 18]], "the first dog: it walks under the home yard"],
		["dog", "yard-2", "sleep", "h", [[41, 25]], "asleep on the quay at the foot of the east rock: go past at a sneak, or drop on it from the shed"],
		["dog", "yard-3", "round", "tw", [[20, 26], [29, 26], [29, 24]], "walks the wharf"],
		["dog", "yard-4", "round", "th", [[32, 14], [34, 14], [34, 17]], "walks the east bend and turns down the corner: the cat waits for its back at the turn"],
		["dog", "yard-5", "round", "tw", [[7, 2], [12, 2], [12, 5]], "walks the top of the Steps, before the door"],
		["dog", "yard-6", "guard", "hb", [[8, 25]], "sits on the quay at the foot of the Steps"],
		["dog", "yard-7", "round", "th", [[18, 13], [22, 13], [22, 17]], "walks the west bend of the middle lane"],
		["dog", "yard-8", "guard", "tb", [[55, 10]], "sits at the head of the broad stair"],
		["pack", "yard-p1", "round", "thw", [[56, 13], [56, 16]], "comes out at the turn of the broad stair"],
		["pack", "yard-p2", "round", "thw", [[3, 17], [3, 13], [5, 13]], "comes out at the turn of the Steps"],
		["pack", "yard-p3", "round", "th", [[41, 13], [37, 13], [37, 16]], "comes out in the east bend, over the quay stairs"],
		# cloth
		["awning", 13, 24, 1, 2, 2, "a net-mender's awning at the foot of the west rock"],
		["awning", 39, 24, 2, 1, 2, "a stall awning at the foot of the east rock: a long jump from it lands on the step"],
		["awning", 17, 24, 2, 1, 2, "a striped cloth over the wharf stairs"],
		["awning", 26, 24, 3, 1, 2, "the fish stall on the wharf"],
		["awning", 37, 12, 3, 1, 2, "a low awning on the east bend"],
		["line", 35, 7, 40, 7, "washing over the alley east of home: a bounce lands on the drying yard's high house"],
		# hides
		["hide", 17, 14, 2, 2, "baskets in the west bend"],
		["hide", 37, 13, 3, 1, "under the east awning"],
		["hide", 26, 25, 3, 1, "under the fish stall"],
		["hide", 5, 26, 2, 1, "a net heap by the Steps"],
		["hide", 10, 14, 2, 1, "baskets on the lane of the Steps"],
		["hide", 9, 3, 2, 1, "weeds at the top of the Steps"],
		["hide", 43, 26, 2, 1, "a net heap at the foot of the east rock"],
		["hide", 51, 14, 2, 1, "crates on the lane of the broad stair"],
		["hide", 54, 5, 2, 1, "weeds at the head of the broad stair"],
		["hide", 31, 19, 2, 1, "sacks under the home lane's wall"],
		["hide", 47, 10, 1, 2, "weeds at the foot of the broad stair"],
		["hide", 50, 26, 2, 1, "crab pots on the east quay"],
		["hide", 49, 2, 2, 1, "weeds inside the top door"],
		# loose things
		["loose", 17, 11, "a pot on the sill"],
		["loose", 43, 11, "a pot on the sill"],
		["loose", 23, 23, "a can on the sill over the wharf"],
		["loose", 25, 10, "a tile on the ledge behind home"],
		["loose", 9, 11, "a pot on the sill"],
		["loose", 9, 23, "a float on the sill over the quay"],
		["loose", 10, 5, "a tile on the gutter's edge"],
		["loose", 53, 8, "a pot on the edge over the broad stair"],
		["loose", 42, 23, "a float on the shed's edge"],
		["loose", 55, 26, "a float on the quay before the shut door"],
		["loose", 56, 1, "a can by the top door"],
		["loose", 12, 22, "a float on the shed at the foot of the rock"],
		["loose", 22, 23, "a can on the sill under the roof line"],
		["fish", 6, 20, "on the ledge under the lane of the Steps"],
		["loose", 4, 8, "a pot on the ledge over the Steps"],
		["fish", 1, 6, "on the ledge by the west wall"],
		["loose", 23, 15, "a pot on the crates before the porch: bat it at the first dog"],
		["fish", 47, 9, "on the crate at the head of the broad stair"],
		["loose", 43, 19, "a can on the ledge by the quay stairs"],
		["loose", 53, 19, "a can on the ledge by the broad stair"],
		["fish", 22, 20, "on the ledge under the home lane"],
		["loose", 20, 4, "a pot on the ledge over the lane west of home"],
		["loose", 47, 4, "a pot on the ledge over the east rock's foot"],
		["fish", 56, 9, "on the lamp post at the head of the broad stair"],
		["loose", 58, 2, "a can inside the top door"],
		["loose", 48, 21, "a float on the shed under the broad stair"],
		["loose", 50, 12, "a pot on the crate at the foot of the broad stair"],
		["loose", 31, 9, "a tile in the gutter east of home"],
		["loose", 25, 1, "a pot on the sill of the high house"],
		["loose", 3, 0, "a pot on the crate inside the west door"],
		["loose", 53, 23, "a float on the sill over the east quay"],
		# pickups
		["fish", 30, 15, "on the corner of the yard floor"],
		["fish", 47, 31, "on the cabin of the east boat"],
		["fish", 8, 31, "on the cabin of the west boat"],
		["fish", 23, 9, "on the low roof west of home"],
		["fish", 51, 19, "on the shed by the broad stair"],
		["fish", 35, 31, "at the end of the jetty"],
		["fish", 7, 7, "on the roof over the Steps"],
		["fish", 13, 0, "on the lamp post at the top of the Steps"],
		["fish", 34, 0, "on the sill of the high house, over the drying yard"],
		["fish", 42, 27, "on the lamp post over the sleeping hound"],
		["line", 24, 2, 35, 2, "washing across the drying yard"],
		["milk", 38, 9, "in the alley east of home"],
		["catnip", 41, 1, "on the high house over the east spur"],
		# roofs
		["pigeons", 21, 22, "on the roof you jump from, over the wharf"],
		["tiles", 30, 20, 5, 1, "a rotten gutter under the lane: it gives way, so nobody sneaks round the crow"],
		["crow", 30, 21, 5, 3, "the roof under the home lane: jump off again at once, or wait on the far edge until it has dived"],
		["mark", 27, 8, "open", "the laundromat roof where the game opens: Tux and the kitten"],
		["loose", 1, 25, "a float behind the west gate"],
		["wire", 35, 8, 40, 8, "a wire over the alley east of home: slow and sure where the jump is 4, unless it is the live one"],
		["fish", 18, 31, "on the boat on the sea way"],
		["pigeons", 12, 24, "gulls on the crate at the foot of the west rock: sneak past, take the lane, or go round by the boats"],
		["pigeons", 1, 8, "on the ledge by the west wall"],
		["pigeons", 41, 31, "on the boat of the sea way: sneak through them, or be thrown toward the water"],
		["mark", 26, 8, "tin", "the fish tin on the roof"],
		["mark", 28, 17, "hollow-side", "beside the hollow, where Tux lies down by the old cat"],
		["mark", 27, 15, "hollow", "the hollow worn in the floor beside the washing machines, where the old cat lies"],
		["mark", 27, 8, "frame-opening", "the camera's first frame looks at this spot"],
		["mark", 27, 8, "frame-day-1", "the first day starts on this frame"],
		["mark", 27, 8, "frame-day-2", "the second day starts on this frame"],
		["mark", 27, 8, "frame-day-3", "the third day starts on this frame"],
		["mark", 27, 8, "frame-last-day", "the last day starts on this frame"],
		["pigeons", 8, 19, "on the shed by the Steps"],
		["pigeons", 15, 16, "on the shoulder of the west rock: sneak through them, or be thrown down the far side"],
		["pigeons", 45, 16, "on the shoulder of the east rock"],
		["crow", 32, 4, 4, 8, "the roof east of home"],
		["tiles", 40, 19, 2, 1, "a cracked strip on the roof you land on over the quay stairs"],
		["tiles", 40, 8, 4, 1, "a cracked strip on the east roof"],
		["crow", 17, 4, 3, 7, "the roof west of home, before the rock"],
		["crow", 5, 7, 5, 6, "the roof by the west wall: jump off again at once, or wait on the far edge until it has dived"],
		["crow", 57, 4, 2, 7, "the ledge by the wall: the crow dives at a cat that stays, so it takes the fish and goes"],
		# the sea edge
		["kerb", 3, 27, 3, 1], ["kerb", 7, 27, 8, 1], ["kerb", 19, 27, 12, 1], ["kerb", 33, 27, 1, 1], ["kerb", 36, 27, 2, 1], ["kerb", 39, 27, 6, 1], ["kerb", 46, 27, 6, 1], ["kerb", 53, 27, 4, 1],
		# finds: each asks a different skill
		["find", 35, 31, "cross", "at the end of the jetty: a missed jump back is the sea"],
		["find", 27, 25, "sneak", "under the fish stall on the wharf, inside a dog's round"],
		["find", 33, 9, "time", "on the roof east of home, under the crow"],
		["find", 55, 8, "fight", "at the head of the broad stair, where a dog sits on it"],
		# cats
		["cat", 19, 1, "grey", "the grey cat sits here some days, on the high house over the west bend"],
	],
}
