# The camera

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The town is seen from a raised camera that looks down into it like a diorama, and the sea is always behind the viewer. The player never steers the camera to play. It shows the cat, the next jump and the nearest dog, and it gets out of the way. This serves the main rule, "Gameplay goes first".

A camera with these numbers ran in two grey-box builds. Nobody has judged it in motion over a whole day. The rule "the sea is always behind you" is Claude's proposal.

## Rules

1. The camera looks toward the land from the sea side, about 28 degrees down, with a field of view of 40 degrees. One screen is about 24 tiles wide in the street and 30 on a high roof. [ASSUMPTION]
2. It follows the cat along the town and up and down the hill. It never makes a quarter turn. In a lane it may swing by up to 30 degrees to look along the lane.
3. It leads the cat a little in the direction of travel, and the right stick looks further ahead.
4. An animal behind a wall always shows as a flat outline, teal for a cat and coral for a dog. The see-through house is for the one house that hides the player's cat. It does not work on the dressed town yet, and that is a jam task. [ASSUMPTION] for the owner to approve or change.
5. No roof in front of a lane is higher than the lane behind it wants to show. Levels are built so that rule 4 is rarely needed.
6. When the street freezes into a fight, the camera frames every animal in the fight, and it moves up to 38 percent closer than the high roof's view if they all still fit. [ASSUMPTION] Framing everyone comes first.
7. The cat is small on screen, about 50 pixels long at a width of 1280 in the street, and dogs are clearly bigger.
8. Screen shake is written to the camera's own offset only, never to anything that collides (see [feel](../feel/design.md)).

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Tilt | 28 | degrees down | Can a landing be judged? |
| Field of view | 40 | degrees | |
| Screen width at the cat, in the street | 24 (`STREET_ZOOM` 0.78) | tiles | Are the next two choices always on screen? |
| Screen width at the cat, on a roof 6 tiles over the ground | 30 (`ROOF_ZOOM` 0.98) | tiles | Can a long jump be judged? |
| Nearest view in a fight | 0.62 (`FIGHT_NEAR`) | of 31 tiles | Can every animal still be told apart? |
| Look ahead | 0.35 (`LEAD`) | seconds of his speed | Does a turn swing the view? |
| The leader's entrance | 1.3 (`MEET_T`) | seconds, once a day | Is it ever in the way? |
| Swing in a lane | up to 30 | degrees | Does the swing ever make a player feel lost? |

## Edge cases

- The cat is behind a tall house: its teal outline shows, and the house is drawn see-through once that works on the dressed town.
- Two cats in a fight are far apart: the camera pulls back until both and every dog in the fight are on screen.
- The cat falls into the sea: the camera stays and does not follow it down.

## Open questions

- [ASSUMPTION] "The sea is always behind you" has not been approved by the owner, who asked how the camera would turn in a town with corners.
- Is a swing of 30 degrees enough for lanes that run straight up the hill?
- Does the player need a map or a pulled-back view of the whole town?

### Found while building, in the jam

- Built in `game/camera/veil.gd`: a house or awning between the camera and a cat turns pale, so the see-through house of rule 4 now works on the dressed town. In a fight it keeps the other cats seen too. Rule 6 is in the fight's flow: the view pulls back up to 1.4 times.
- Not built: the swing in a lane of rule 2 and the right stick's look ahead of rule 3 (not bound).
- [ASSUMPTION] 0.25 s from solid to see-through and back. A cat is looked for at heights 0.15 and 0.55. A piece standing alone, such as an awning, can hide a cat from 1.5 tall.

## History

- 2026-12-31: the camera stands nearer: 24 tiles in the street, 30 on a high roof, and at most 0.62 of the old distance in a fight. The owner's day-2 play said the good parts felt "disjointed", and in pictures of three whole days the films were close and Tux in play was a speck. The title looks at the two cats from near by and draws back when play begins. All of it is [ASSUMPTION] until it is played.
- 2026-12-30: designed from two grey-box builds.
- 2026-12-30: after a cold read. In a fight, framing every animal comes before moving closer.
- 2026-12-30: a house that hides the cat is a flat see-through tint. The owner ruled fine dots out of shade and shadows, and the same pattern here would read as the same noise.
- 2026-12-30: found while building: the pale house built.
