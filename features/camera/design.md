# The camera

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The town is seen from a raised camera that looks down into it like a diorama, and the sea is always behind the viewer. The player never steers the camera to play. It shows the cat, the next jump and the nearest dog, and it gets out of the way. This serves the main rule, "Gameplay goes first".

A camera with these numbers ran in two grey-box builds. Nobody has judged it in motion over a whole day. The rule "the sea is always behind you" is Claude's proposal.

## Rules

1. The camera looks toward the land from the sea side, about 28 degrees down, with a field of view of 40 degrees. One screen is about 31 tiles wide.
2. It follows the cat along the town and up and down the hill. It never makes a quarter turn. In a lane it may swing by up to 30 degrees to look along the lane.
3. It leads the cat a little in the direction of travel, and the right stick looks further ahead.
4. An animal behind a wall always shows as a flat outline, teal for a cat and coral for a dog. The see-through house is for the one house that hides the player's cat. It does not work on the dressed town yet, and that is a jam task. [ASSUMPTION] for the owner to approve or change.
5. No roof in front of a lane is higher than the lane behind it wants to show. Levels are built so that rule 4 is rarely needed.
6. When the street freezes into a fight, the camera frames every animal in the fight, and it moves up to 15 percent closer if they all still fit. Framing everyone comes first.
7. The cat is small on screen, about 40 pixels long at a width of 1280, and dogs are clearly bigger.
8. Screen shake is written to the camera's own offset only, never to anything that collides (see [feel](../feel/design.md)).

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Tilt | 28 | degrees down | Can a landing be judged? |
| Field of view | 40 | degrees | |
| Screen width at the cat | 31 | tiles | Are the next two choices always on screen? |
| Swing in a lane | up to 30 | degrees | Does the swing ever make a player feel lost? |
| Push-in for a fight | 15 | percent | |

## Edge cases

- The cat is behind a tall house: its teal outline shows, and the house is drawn see-through once that works on the dressed town.
- Two cats in a fight are far apart: the camera pulls back until both and every dog in the fight are on screen.
- The cat falls into the sea: the camera stays and does not follow it down.

## Open questions

- [ASSUMPTION] "The sea is always behind you" has not been approved by the owner, who asked how the camera would turn in a town with corners.
- Is a swing of 30 degrees enough for lanes that run straight up the hill?
- Does the player need a map or a pulled-back view of the whole town?

### Found while building, in the jam

- Built in `game/camera/veil.gd`: a house or awning between the camera and a cat turns pale, so the see-through house of rule 4 now works on the dressed town. In a fight it keeps the other cats seen too. Rule 6 is in the fight's flow: the view moves at most 15 percent closer and pulls back up to 1.4 times. The view leads the cat by 0.25 s of its speed.
- Not built: the swing in a lane of rule 2 and the right stick's look ahead of rule 3 (not bound).
- [ASSUMPTION] 0.25 s from solid to see-through and back. A cat is looked for at heights 0.15 and 0.55. A piece standing alone, such as an awning, can hide a cat from 1.5 tall.

## History

- 2026-12-30: designed from two grey-box builds.
- 2026-12-30: after a cold read. In a fight, framing every animal comes before moving closer.
- 2026-12-30: a house that hides the cat is a flat see-through tint. The owner ruled fine dots out of shade and shadows, and the same pattern here would read as the same noise.
- 2026-12-30: found while building: the pale house built.
