# The look

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The game looks like a bold comic. The town is flat colour in two tones, a sun tone and a shade tone, with a clean edge between them. The animals are flat sticker art on top of it: three or four flat colours each, one thick ink line, big heads and huge eyes. Marigold and teal lead, and coral red is for danger and nothing else. Everything is drawn by code, so a new prop or a new pose is a few lines and never waits for a picture. This serves the main rule, "Gameplay goes first": the look exists to make what can be stood on, what is dangerous and what can be used readable at a glance.

The owner chose this look ("look two, ink and marigold") on 30 December 2026 over a painted look, because it does not look like AI pictures and is quicker to build. **What exists today is a prototype of the look.** The pictures in [docs/look-two](../../docs/look-two/README.md) are targets drawn by an image tool, and the code in `res://look` is a first working version. The job is to turn it into a real, polished game that stands beside the four reference games, and the look may be improved wherever play or beauty asks for it.

## The bar, set by the owner

On 30 December 2026 the owner looked at the first animals the look code drew and turned them down: "the images look low fidelity and people need polished good luxury look even in this style to enjoy the visuals and the game", and "they lack taste and style". Two things follow, and both are part of done:

- **Finish.** Every edge is clean at 1080p under a three-times zoom. Nothing is noisy, ragged, broken or overlapping by accident. An animal should look like a designer toy that a player wants to own.
- **Style.** The animals match the cat and dog sheets in [docs/look-two](../../docs/look-two/README.md) in proportion, line and restraint. A render that is clean and does not look like those sheets has failed.

Check every animal by putting its render beside the sheet, at the same size, on plain cream.

## The living body, set by the owner

The owner asked for two techniques by name, procedural animation and sprite stacking, and listed their parts. Every row below is part of the look and part of done. The research and the snippets are in [procedural-animation.md](../../docs/tech/procedural-animation.md) and [sprite-stacking.md](../../docs/tech/sprite-stacking.md).

**The animation only watches.** The game moves a body and its collider. The look layer reads where the body is and how fast it moves, and draws. It never changes the body's speed, timing or collider. Take the look layer away and the game plays the same.

| Part | What must be true | What the player gets |
|---|---|---|
| Damped springs | Each spring has a frequency and a damping. It advances in steps of 1/240 of a second at any frame rate. A kick helper takes the peak that is wanted (how far to squash or to lag) and works out the push. | The same weight and bounce on a slow machine and a fast one. |
| Soft body | Each animal is a grid of 7 by 5 points, moved every frame from the springs. Volume is kept. The base on the ground is anchored and spreads least, the squashed middle bulges, and the top bends along a curve. A crawl or a step cycle advances by distance covered, never by time. | A landing that looks as heavy as the number it deals. |
| Look-ahead | Rays run ahead of the body. The animal braces just before it lands, panics when a fall is longer than a normal hop, squints just before a wall, rises from a flat puddle when it appears and when the morning comes again, and fidgets and blinks when it stands still, sometimes twice. Eyes and face squash about a third as much as the body. | The player reads a fall before it ends: a brace means safe, a panic means it will hurt. |
| Sprite stacks | Things are piles of flat slices made in code, so a flat drawing reads as a solid toy that can turn. Each pile leans, wobbles, twists and squashes on the same springs. | A thing that wobbles when a cat lands near it is loose: it can be pushed or batted. |

The first version of the springs, the soft body and the look-ahead passed 20 checks of 20 on Jolt on 30 December 2026, before it came into this repository: a body with the look layer moved exactly like a body without it. The sprite stacks were built later the same night and are in `look/stack/`.

## Rules

1. Code only. No picture files, no fonts from files. Shapes, shaders, panels and polygons.
2. The town has two tones: a sun tone and a shade tone, with one clean edge between them. A cast shadow is one flat shade tone with a clean edge. No halftone dots and no fine pattern in shade or in shadows: the owner saw them on 30 December 2026 and said "the shades with dots annoy and look bad". No smooth gradients on objects. The round marks of a dog's learned round stay: each is one mark the size of a paw.
3. Animals are never lit. Each is three or four flat palette colours. Where the sheets show a second colour on a form, it is a painted shape. No dots, no dither and no cast shade on a body. Under each animal lies one clean ellipse of shade colour. A flat animal on a toned town is also what makes the player's cat easy to find.
4. One thick ink line round every animal, the same width all the way, about 2.4 percent of the animal's height on screen and never under 2 pixels. Inside the outline there are lines only where a limb crosses the body and round the eyes. Things the player uses have an ink line too.
5. Animals are chibi. A cat's head is half its height and wider than its body, its legs are stubs, and its eyes are marigold discs about 40 percent of the head's height with a black pupil that fills more than half the disc. Lids and the mouth carry the expression.
6. Every dog has a real breed's outline: a scruffy terrier, a hound with drop ears, a whippet with a deep chest and a tucked waist, a wide low bulldog, a mastiff-like leader.
7. On the town, a thin light rim only on edges that face up and away from the camera. On Tux, the teal crescent along the back of his head and his back is a painted shape.
8. Coral red means danger and is used for nothing else: what a dog is about to do, an unsafe spot, a live wire, a low heart.
9. Yellow on the ground is what a dog sees. White dots are what the cat has learned. Teal is the cat's own side: its range, its marks, its interface.
10. Anything a cat can stand on has a cream top edge. Steps never look like lanes.
11. A cat and a dog can never be mistaken for each other, at any size: cats are small, round and dark or bright; dogs are big, long and brown, with their number over their heads.
12. The game's own motifs are claw scratches, paw prints and fish bones. No shape, colour scheme or layout is taken from another game's interface.
13. The picture is sunny. The dusk is orange and long-shadowed. The unease is in the sound and in what happens, never in dark colours.
14. Animals move by procedural animation and things are sprite stacks, as set out under "The living body". A pose has to read as a clear outline first; the springs add life on top.
15. The picture is drawn with anti-aliasing on, at every size.

### The palette

| Name | Colour | Used for |
|---|---|---|
| Ink | `#151a30` | outlines, panels, text on light |
| Cream | `#fff3d9` | text on dark, standable edges, Tux's chest |
| Marigold | `#ffc21a` | the player's attention: numbers, prompts, sun |
| Teal | `#18b5a4` | the cats' side, the sea, shutters |
| Coral | `#ff5a5f` | danger only |
| Sand | `#ecdcb9` | ground |
| Stone | `#c8ced6` | steps, quay, walls in shade |
| Wall | `#f2e6cc` | house walls |
| Brick | `#d9765a` | roofs, chimneys |
| Wood | `#c99a5b` | crates, doors, boats |
| Leaf | `#63c06e` | plants, awning stripes |
| Tux's coat | `#2b3152` | Tux |

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Tux on screen | about 40 | pixels long at a width of 1280 | Can his face still be read? |
| Terrier | twice Tux | length | |
| Leader | three and a half times Tux | length | |
| Outline on animals | about 2.4 percent of the animal's height, 2 to 6 | pixels | Does the line hold at game size? |
| A cat's head | half | of its height | |
| A cat's eye | about 40 percent | of the head's height | |
| Flat colours on one animal | 3 or 4 | | |
| Frame time on a mid-range laptop | under 8 | milliseconds | |

## Open questions

- [ASSUMPTION] Numbers over dogs use a heavy system font. A font drawn in code, or one font file with a free licence, would look better and would break rule 1.
- Is the cat a soft-body mesh or a sprite stack? Research says stacks suit rigid things better than animals that bend. [ASSUMPTION] for the owner to approve or change: animals are flat soft bodies on springs (`look/animals/`) and rigid things are sprite stacks (`look/stack/`). The pictures in `docs/look-two/kit/` show both.
- How much of the painted look's mood should come across: the warm dusk light, terracotta roofs, the worn blue band at the foot of the walls, ivy from cracks?

## History

- 2026-12-30: designed. Look two chosen by the owner over the painted look. Later the same day the owner turned down the first animals as low fidelity and lacking taste and style, and the bar and rules 3 to 6 were written. "The living body" was written in from the owner's own list.
- 2026-12-30: halftone dots removed from shade and shadows, by the owner.
