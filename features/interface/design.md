# The interface

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The screen is the town. What the player needs to know is drawn on the town itself, on the ground and over the animals, and the few panels that exist are quick, slanted and gone the moment they are not needed. The game plays fully on a controller and fully on a keyboard, and starts like a classic platformer: the player is moving within seconds. This serves the pillar "Gameplay goes first".

Nothing here has been played. The fight chips were built once as a first sketch.

## Rules

### In the town

1. Dogs wear their numbers over their heads. Everything a dog knows or intends is on the ground: yellow for what it sees, coral for what it will do.
2. The always-on display is small: Tux's hearts, the small fish carried, the day and the morning, and one line saying where the leader stands today.
3. A hint is one short line near the bottom, shown when the player first meets a thing, and never again once they have done it. A whole run uses about 150 words of hints. [ASSUMPTION]
4. Button names in hints follow the device that was last used.
5. A round shadow under the cat and a ring on the dog it will land on are always shown (see [movement](../movement/design.md)).

### In a fight

6. Four chips sit in the shape of the pad's face buttons, near the active cat: Pounce, Claw, Bat, Yowl. Each shows the button, the move and the live result. A chip that cannot be used is dim and says why when pressed.
7. Two more prompts appear only when they apply: Tag, and the pile-on.
8. The ring under the active cat shows its range and turns coral where ending the turn would cost a heart.
9. Each dog shows its number, its four marks and one word for its next move.
10. A slanted banner names how the fight started, and a short card closes it.

### Screens

11. The flow is: title, the town, pause, the morning-again card, the dusk, the end card, and back to the title. Screens are a stack: the top one takes the input, and the one below gets its focus back.
12. Every screen can be used with a controller alone: one control has the focus when a screen opens, and the focus cannot leave a screen that is on top.
13. The morning-again card shows what was learned, the chance of getting the fish home today, and "again". On the last day it also shows "stay", which has to be held.
14. The pause screen holds the three feel switches, the volume and the controls.

### Layout

15. One scaling rule for everything: a 1920 by 1080 design that scales to fit, with the corners of the display anchored outward on wider screens.
16. Text that carries play is at least 26 pixels at 1080p and has a contrast of at least 4.5 to 1. Colour is never the only signal: danger is coral and also has a shape.
17. The display listens to events (hearts changed, fish changed, turn changed) and sets itself once when it connects. It never reads the game every frame.

### Controls

| Action | Controller | Keyboard |
|---|---|---|
| Move | left stick or d-pad | arrows or WASD |
| Jump, and Pounce by landing | A | Space |
| Claw | X | J |
| Bat, and put the big fish down | Y | K |
| Yowl | B | L |
| Sneak | a light push of the stick, or LB | Shift |
| Tag (in a fight) | LB | Q |
| End the turn, sleep at dusk | RB | E |
| Pile-on (when offered) | LB and RB together | Enter |
| Drop a small fish as bait | RT | F |
| Look ahead | right stick | |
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

- [ASSUMPTION] No map screen. Lookouts show the rounds on the town itself.
- [ASSUMPTION] Button names are Xbox names. PlayStation and Switch glyphs can follow the same code.
- Does the game need words at all beyond hints and the cards?

## History

- 2026-12-30: designed.
