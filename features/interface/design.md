# The interface

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The screen is the town. What the player needs to know is drawn on the town itself, on the ground and over the animals, and the few panels that exist are quick, slanted and gone the moment they are not needed. The game plays fully on a controller and fully on a keyboard, and starts like a classic platformer: the player is moving within seconds. This serves the main rule, "Gameplay goes first".

Nothing here has been played. The fight chips were built once as a first sketch.

## Rules

### In the town

1. Dogs wear their numbers over their heads. Everything a dog knows or intends is on the ground: yellow for what it sees, coral for what it will do.
2. The display is small, and only part of it stays up at rest (see "Uncluttered and input aware" below): Tux's hearts, the three steps of light, the three find slots with the scar beside them, the small fish carried, and how many days are left.
3. A hint is one short line near the bottom, shown when the player first meets a thing and has not done it within 5 seconds, and never again once they have done it. No hint is shown in the first minute of the game. A whole run uses about 150 words of hints, counted apart from the cats' own words. [ASSUMPTION]
4. Button names in hints follow the device that was last used.
5. A round shadow under the cat and a ring on the dog it will land on are always shown (see [movement](../movement/design.md)).
6. The day's leader and the three ways out are seen from the first morning, faded, each wearing its number (see [the end](../the-end/design.md)). The ways' numbers are painted in the town at its edge and are not part of the screen's furniture, so they are always there. [ASSUMPTION]
7. The strip of receipts runs along one edge of the screen: one short line for each return, and a blank one is grey (see [regression and the seed](../regression-and-seed/design.md)). It shows when it changes, for about three seconds, and while the look button is held. [ASSUMPTION]
8. After the old cat's night, the tap shows what a thing is: a dog's four marks, a leader's trait, a gate's weight, what a find is worth this month.

### Uncluttered and input aware

The owner asked: "make sure that UI is not cluttered at all ... it must be useful and minimal, at the same time input aware, i.e. controller vs the keyboard."

- [ASSUMPTION] At rest the street shows only the hearts, the steps of light and the number over each dog in view.
- [ASSUMPTION] Everything else shows when it changes, for about three seconds, or while the look button is held. The look button is the left trigger or Tab, and neither does anything else.
- In a fight at rest the screen shows the hearts, whose turn it is, end the turn, all four moves each with one line (what it would do now, or why it cannot be used), a number for each fighter, a next-move line for each dog and the weak point of the lit dog. Until the first playtest only the move in focus had a line, and the player could not tell what the others would do.
- [ASSUMPTION] In a fight the second line of a dog's chip (its four marks) shows only on the lit dog, the nearest one that the cat faces.
- [ASSUMPTION] A leader wears its guard as a row of shields under its bar, and a broken piece is an empty one. A teal shield over a cat is a move it has not used, and takes one bite. A teal wedge behind a dog is its soft side.
- [ASSUMPTION] With another cat in the fight a panel at the bottom left has a row for each cat: its name, its hearts, and whether its Pounce and its paw move are left. The cat in hand has the marigold edge.
- [ASSUMPTION] In a fight a row at the top names everyone in the order they act, and a leader has a wide bar under it: its number, what the best move on it would take, the mark where it gets angry, and its shields. No banner names each turn: the row moves on.
- [ASSUMPTION] At rest a leader shows only its number. Its trait word shows while it is the lit dog of a fight, and while the look button is held.
- A move that cannot be used stays in its place, dim, and its line says why. A refused press shakes it. Until the first playtest it was hidden, and chips that came and went read as confusing. [ASSUMPTION] Outside a fight an action that cannot be used is still not shown.
- [ASSUMPTION] Every prompt shows the device last used and switches at once, with brand-neutral pad glyphs.

### In a fight

9. Four chips sit in the shape of the pad's face buttons, near the active cat: Pounce, Claw, Bat, Yowl. Each shows the button and the move, and what it would do from here. One press does it, at the lit dog. A move that cannot be used is dim and says why.
10. Two more prompts appear only when they apply: Tag, and the pile-on.
11. Teal tiles show where the cat in hand may stand, and coral ones with teeth where a dog bites.
12. Each dog shows its number and one word for its next move. The lit dog also shows its four marks.
13. A slanted banner names how the fight started, and a short card closes it.

### Screens

14. The flow is: title, the opening last day, the cut-scene "A month back", the town, pause, the morning-again card, the dusk frame and the cut-scene after it, the last frame, the end card, and back to the title. Screens are a stack: the top one takes the input, and the one below gets its focus back.
15. Every screen can be used with a controller alone: one control has the focus when a screen opens, and the focus cannot leave a screen that is on top.
16. The morning-again card shows the new receipt, the chance reading and "again". On the last day it also shows "stay", which has to be held.
17. The dusk frame, the cut-scenes and the last frame show no panel. The frames take no input. A cut-scene takes one: the pause button, tapped to pause and held to skip, with a small ring that fills while it is held (see [the cut-scenes](../cutscenes/design.md)).
18. The pause screen holds the three feel switches, the volume and the controls.

### Layout

19. One scaling rule for everything: a 1920 by 1080 design that scales to fit, with the corners of the display anchored outward on wider screens.
20. Text that carries play is at least 26 pixels at 1080p and has a contrast of at least 4.5 to 1. Colour is never the only signal: danger is coral and also has a shape.
21. The display listens to events (hearts changed, fish changed, turn changed, a step spent, a find taken) and sets itself once when it connects. It never reads the game every frame.

### Controls

| Action | Controller | Keyboard |
|---|---|---|
| Move, also in a fight | left stick or d-pad | arrows or WASD |
| In a fight: do a move; once more as it lands for 1 more | the move's button | the move's key |
| Dodge a bite as the ring shuts | A | Space |
| Jump, and Pounce by landing | A | Space |
| Claw | X | J |
| Bat, push a gate, and put the big fish down | Y | K |
| Yowl | B | L |
| Sneak | a light push of the stick, or LB | Shift |
| The next cat, or Tag (in a fight) | LB | Q |
| End the turn, lie down at a sleeping place | RB | E |
| Pile-on (when offered) | LB and RB together | Enter |
| Small fish: bait, or in a fight a hurt Tux eats it | RT | F |
| Look: days, fish, build and receipts (hold) | LT | Tab |
| Look ahead | right stick | |
| The tap (after the old cat's night) | click the right stick | T |
| Pause | Start | Esc |
| Morning again (hold) | Back | R |

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Smallest play text | 26 | pixels at 1080p | |
| Words of hints in a run | about 150 | | Does a new player still get stuck? |
| Time from launch to moving | under 10 | seconds | |

## Edge cases

- The player switches from keys to a controller in the middle of a fight: the chips change their button names at once.
- A screen 21 by 9 wide, or a phone-shaped screen: nothing is cut off and nothing overlaps.
- The mouse moves over a menu: the selection may follow it, and a menu never ends up with nothing selected.

## Open questions

- [ASSUMPTION] The tap is a click of the right stick. In the story Tux taps a thing twice with his paw.
- [ASSUMPTION] No map screen. Lookouts show the rounds on the town itself.
- [ASSUMPTION] The controls table names the buttons by their Xbox letters. The screen draws brand-neutral pad glyphs.
- Does the game need words at all beyond hints and the cards?

### Found while building, in the jam

- Built: the title, pause, morning-again and end cards (`game/screens/`), hearts, light, fish, days left and the build slots, four hints (the goal, a small fish, the big fish, a gate's number) and the feel switches.
- Mismatch with rule 3: the goal hint shows as day 1 starts, and no hint waits 5 s. A hint shows once until the game is closed.
- Not wired: the pause card gets no receipts and its volumes change nothing; "stay" does nothing; holding look does not show the pack's way.
- Controls not bound yet: the d-pad, morning again (Back, or R), look ahead (right stick), the tap. Lying down is laying the big fish at the place, on the bait button, not RB. The bait button also lays the big fish down, not Y.

## History

- 2026-12-31: the cat runs freely in a fight, one press does a move, and shields over a cat show the moves it has kept. The two-press aim is gone.
- 2026-12-31: the fight is a board. The order of turns and the leader's bar are at the top, a move is aimed before it is done, and a ring shows when to press.

- 2026-12-31: the goal line is a few words ("STEAL THE BIG FISH"), and a second line shows only beside the thing it speaks of. A pointer wears no distance: over a thing, a number is how strong it is. When the leader lets go of the fish, the goal and the arrow go to the fish at once. While the view is on another animal there is no goal. All words are [ASSUMPTION].
- 2026-12-30: after the first playtest (`playtests/30-1653-first-fight.md`): the four moves always show, each with its line, and each side's turn is announced.

- 2026-12-30: the display is cut to what is useful, after the owner asked for an uncluttered and input aware interface.
- 2026-12-30: designed. Added for the original design: the steps of light, the find slots, the strip of receipts, the tap, the dusk frame.
- 2026-12-30: after a cold read. No hint in the first minute. Bat pushes a gate.
- 2026-12-30: the cut-scenes added to the flow, with their one input.
- 2026-12-30: found while building: the cards, the hints and what is not wired.
