# Marks on the ground

`marks.gd` draws what the player has to read on the town itself. `flat.gd` is the drawing board it uses; take it only for a new mark. Marks are flat colour, not lit, so they read the same at noon, at dusk and in a fight. Start with `const Marks := preload("res://look/marks/marks.gd")`.

| Call | Looks like | What the player reads |
|---|---|---|
| `Marks.sight(dog_body, Marks.arc(7.0, 1.1))` | marigold fan | where the dog sees: stay out, or walk in on purpose |
| `Marks.reach(parent, 6.0)` | thin teal ring | how far the cat can walk this turn |
| `Marks.stand(parent, safe)` | teal ring under the cat; coral with teeth when not safe | whether ending the turn here costs a heart |
| `Marks.tiles(parent, {Vector2i: height}, safe)` | squares: teal, or coral with teeth on the rim | the board of a fight: where a cat may stand, where a dog bites |
| `Marks.flight(parent, from, to, over)` | teal band through the air with an arrow | where an aimed move takes the cat |
| `Marks.landing(parent)` | teal ring with four ticks, on a dog | where the pounce lands |
| `Marks.bite(parent, radius)` | coral ring with teeth | how far the bite reaches |
| `Marks.back(parent, radius)` | teal wedge behind a dog | the side its teeth do not reach |
| `Marks.charge(parent, length)` | coral arrow | the line the dog will charge along |
| `Marks.round_marks(parent, path, pack)` | cream dots; coral diamonds if `pack` | where the dog walks, to time a crossing |
| `Marks.death(parent)` | coral cross | where Tux died |
| `Marks.way_number(parent, 20, lit)` | big number, faded or marigold | the number the build has to reach |

Shapes point along +x, like an animal at heading 0. Each call returns a node; to redraw `sight`, `reach`, `stand`, `landing`, `bite` or `charge`, pass that node back as the last argument, `into`. Show and remove them yourself: nothing hides on its own. The [interface page](../ui/README.md) says when to show each.

A new shape: `var f := preload("res://look/marks/flat.gd").new()`, then `f.ring(Vector2.ZERO, 1.0, 1.2)` and `f.ground(parent, Look.CORAL)`.

## Effects (`fx/`)

Five short bursts, added with one call and gone on their own. Start with `const Fx := preload("res://look/fx/fx.gd")`; more in [its page](../fx/README.md).

| Call | What the player reads |
|---|---|
| `Fx.land(self, feet, height_fallen)` | I am down, and how far I fell |
| `Fx.hit(self, dog_feet, strong)` | that counted; strong: the dog is knocked down |
| `Fx.hurt(self, cat_feet)` | I was bitten |
| `Fx.pick(self, thing_place)` | I have it now |
| `Fx.splash(self, place_on_water)` | it went into the sea and is gone |

`fx/sound.gd` is an empty stand-in: `Sound.play` returns nothing and makes no sound.
