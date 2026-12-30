# The look

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The game looks like a bold comic: flat colour in two tones, halftone dots in the shade, a dark ink outline, marigold and teal, and coral red for danger and nothing else. Animals are chunky and readable at the size of a thumbnail. Everything is drawn by code, so a new prop or a new pose is a few lines and never waits for a picture. This serves the pillar "Gameplay goes first": the look exists to make what can be stood on, what is dangerous and what can be used readable at a glance.

The owner chose this look ("look two, ink and marigold") on 30 December 2026 over a painted look, because it does not look like AI pictures and is quicker to build. **What exists today is a prototype of the look.** The pictures in [docs/look-two](../../docs/look-two/README.md) are targets drawn by an image tool, and the code in `res://look` is a first working version. The job is to turn it into a real, polished game that stands beside the four reference games, and the look may be improved wherever play or beauty asks for it.

## Rules

1. Code only. No picture files, no fonts from files. Shapes, shaders, panels and polygons.
2. Two tones for everything lit: a sun tone and a shade tone, with halftone dots in the shade. No smooth gradients on objects.
3. A dark ink outline on every animal and on every thing the player uses. Animals keep a line of constant width on screen.
4. A thin light rim only on edges that face up and away from the camera.
5. Coral red means danger and is used for nothing else: what a dog is about to do, an unsafe spot, a live wire, a low heart.
6. Yellow on the ground is what a dog sees. White dots are what the cat has learned. Teal is the cat's own side: its range, its marks, its interface.
7. Anything a cat can stand on has a cream top edge. Steps never look like lanes.
8. A cat and a dog can never be mistaken for each other, at any size: cats are small, round and dark or bright; dogs are big, long and brown, with their number over their heads.
9. The game's own motifs are claw scratches, paw prints and fish bones. No shape, colour scheme or layout is taken from another game's interface.
10. The picture is sunny. The dusk is orange and long-shadowed. The unease is in the sound and in what happens, never in dark colours.
11. Animals move by procedural animation, and some props are sprite stacks. Both are part of the look and both are explained in the look code's README.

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
| Outline on animals | 2.5 | pixels | |
| Frame time on a mid-range laptop | under 8 | milliseconds | |

## Open questions

- [ASSUMPTION] Numbers over dogs use a heavy system font. A font drawn in code, or one font file with a free licence, would look better and would break rule 1.
- Which version of the cat is best in play: solid shapes, a soft-body mesh, or a sprite stack? The look code's README gives its answer after trying all three.
- How much of the painted look's mood should come across: the warm dusk light, terracotta roofs, the worn blue band at the foot of the walls, ivy from cracks?

## History

- 2026-12-30: designed. Look two chosen by the owner over the painted look.
