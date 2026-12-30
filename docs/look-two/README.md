# Look two: ink and marigold

This folder holds the pictures the look is aimed at, and the first tests of it in the engine. The rules of the look are in [the look's feature note](../../features/look/design.md). The code that draws it is in `res://look`, and its README explains every piece.

**Read this first: what is here is a prototype of the look.** The owner chose this direction because it can be made entirely in code and does not look generated. The first engine tests below are rough on purpose: they proved that the shaders, the outline and the code-built animals work. The task is to make a real, polished game out of this direction, one that stands beside the reference games in [the bar](../quality-bar.md). Improve on these pictures wherever play or beauty asks for it. Do not treat any of them as finished or as a limit.

## The targets

The ten pictures in `targets/` were drawn on 29 December 2026 with an AI image tool, starting from a first engine render of the look. They show where the look should go. The game does not load them, and nothing in the game is traced from them. Because they are AI-generated, they must never ship inside the game or its store pages.

| File | What it shows |
|---|---|
| `targets/01-hill-town.png` | One screen of the town in this look. Follow this one for how plain the walls should be and how small the animals are. |
| `targets/02-cats.png` | Tux turned five ways, ten action poses, the grey cat, the kitten, eight faces |
| `targets/03-dogs-birds.png` | Terrier, hound and pack leader in their poses, pigeons, a crow |
| `targets/04-fight-freeze.png` | The moment the street freezes into a fight. Its interface is from an older design: the fight now has four move chips (see [the interface](../../features/interface/design.md)). |
| `targets/05-what-things-do.png` | The eight kinds of things, one small scene each |
| `targets/06-build-sheet.png` | How a cat is built from simple solids, the layers of the look, squash and stretch, how a house is built from a box |
| `targets/07-kit.png` | Town pieces and props, each a simple solid |
| `targets/08-marks-and-screens.png` | Numbers, hearts, ground marks, buttons, banners, cards |
| `targets/09-harbour-square-dusk.png` | The one open place, at dusk |
| `targets/10-routes.png` | Three routes over the town, with places to switch between them |

Known faults in the targets:

- The pigeons are drawn bigger than Tux. A pigeon should be about a third of his length.
- `09` and `04` show the animals much bigger than they are in play. In play Tux is about one thirtieth of the screen's width, as in `01`.
- `10` drew the stone with more lines than the flat look allows.
- The whippet, the bulldog, the old cat and the big tomcat were designed after these pictures and are not on them.
- Tux's right ear is torn on every sheet. In the game the torn ear is the scar of a death on the road. Tux has four states: no scar (the opening), a torn ear, a limp, and a split claw (see [the build](../../features/build/design.md)).

## What the targets measure

The colours the code uses are in [the look's feature note](../../features/look/design.md). These are the colours measured on the target pictures, which are a little warmer. Do not code from this table: on the pictures coral and brick measure the same, and in the game coral is for danger alone.

| Use | Measured on the targets |
|---|---|
| Ink | `#0b1c3b`, `#142344` |
| Cream | `#fdebcb`, `#fef0d6` |
| Marigold | `#fcc51b`, `#fdb525` |
| Teal | `#04b5b1`, `#14d4c3` |
| Coral | `#f4825c`, `#fb8a85` |
| Walls in shade | `#555a8c` to `#8385b3` |
| Sand | `#fde1b4` |
| Stone | `#c5c9d2` |
| Brick and roof tiles | `#f4825c` |
| Wood | `#f4b354` |
| Leaf | `#73d554` |
| Tux's coat | `#363b51` |
| The grey cat | `#9a9aab` |
| Kitten | `#faac4a` |
| Terrier | `#f1b96d`, pale `#fde1ad` |
| Hound | rust `#d3764b`, patches `#844a33` |
| Pack leader | rust `#d3764b`, muzzle `#6c4d4a` |
| Dusk | sky `#fdb525` down to `#fc8c54`, shade `#646aa5` and `#354174`, sea `#025b71` |

Tux's coat has to stay lighter than the ink. With the same colour for both he turns into one dark blob.

## Shape rules seen in the targets

- Every animal is built from balls, capsules and cones. The head is almost half the height, the legs are stubs, the tail is a chain of balls.
- The dogs differ by outline: the terrier is a scruffy square, the hound a long thin wedge, the leader a heavy block.
- A house is a plain box with a flat roof. Doors, windows, balconies and awnings are smaller shapes added to it.
- Plants are flat leaf shapes in one green.
- Every panel in the interface leans the same way and has a hard block of teal behind it.
- No gradients on objects, no painted texture, no soft shadows.

## The first engine tests

The pictures in `first-engine-tests/` are real output from Godot 4.8, made before the look code existed. They are kept to show the starting point.

| File | What it proved |
|---|---|
| `2-ink-and-marigold-street.png`, `2-ink-and-marigold-close.png` | Two tones, the ink outline, numbers and slanted panels work in the engine. These pictures still show halftone dots in the shade, which the owner ruled out on 30 December 2026 |
| `feel-solid.png` | A cat built from solids walks, jumps, braces, lands and blinks through procedural animation |
| `town-lane.png`, `town-quay.png` | Houses with roofs, shutters, balconies and awnings from boxes |
| `1-quay-start.png` to `4-steps-under-the-arch.png` | An early grey-box town dressed in the look. It shows what is still wrong: steps and lanes read alike, the flat sea fills the screen, and the picture is busy without being rich. Its on-screen text shows controls from an older design. |

## The kit as it is now

The pictures in `kit/` are real output from the code in `look/`, `levels/`, `cutscene/` and `sampler/` in this repository. Where they differ from the first engine tests, these are right. No picture in `kit/` has a dot pattern, and none may come back.

| File | What it shows | Made by |
|---|---|---|
| `five-cats.png`, `five-dogs.png` | The cast at close range. Tux, the kitten and the old cat each have one white front paw, the family's mark | `look/animals/` |
| `tux-torn-ear.png` | The torn ear as a deep V cut. It is clear in a close shot and faint at game size | `animal.set_scar("ear")` |
| `tux-jump.png` | The crouch, the rise and the landing of one jump | `animal.crouch()` and the springs in `look/anim/` |
| `one-crate.png`, `crates-fixed-and-loose.png` | Sprite stacking on one crate, and the two straps that mark a crate the cat cannot push | `Stack.make("crate")`, `{"strapped": true}` |
| `town-harbour-square.png`, `town-laundry-roofs.png` | Two places of the town, dressed, at the game camera's height | `Dress.place(...)` |
| `gates.png` | Two gates on the quay with their numbers, seen from the game camera | `look/town/` |
| `behind-a-house.png` | The see-through house beside the flat outline of an animal behind a wall | `Ghost.on(animal)`; see "Seeing behind a house" in `look/README.md` |
| `fight-display.png` | Three dogs with their numbers tied to them, the hearts and the turn prompts | `Fight.Hud.new()` |
| `effects.png` | The five effects | `Fx.land`, `Fx.hit`, `Fx.hurt`, `Fx.pick`, `Fx.splash` |
| `town-walk.png` | The cat walking on the dressed town with solid ground | `sampler/walk.tscn` |
| `first-cutscene-sheet.png` | The twelve beats of the first cut-scene on the dressed town | `sampler/film.tscn` |
