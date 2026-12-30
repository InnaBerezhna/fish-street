# Animals

Cats, dogs and birds drawn in code as flat stickers. No image files. An animal only watches the body it is a child of: it never moves it and has no collider. Its origin is at the feet.

```gdscript
const Animal := preload("res://look/animals/animal.gd")
var tux := Animal.make("tux")
body.add_child(tux)
tux.feel.state = "sneak"      # a lasting state
tux.feel.act("claw")          # a one-shot action
tux.set_scar("limp")
```

## Look-ahead needs a ray

`Animal.make` does not set one. Until the game does, the look-ahead does nothing: no bracing before a landing, no squinting at a wall.

```gdscript
const Probe := preload("res://look/anim/probe.gd")
animal.feel.ray = Probe.boxes(solids)     # a list of AABBs
# animal.feel.ray = Probe.physics(body)   # or ask Godot's colliders
```

## Jump wind-up: `crouch()`

```gdscript
animal.crouch()      # at the button press: the body drops and the hind legs fold
# give the body its jump speed about 3 frames (0.05 s) later
```

Nothing calls it by itself: a game that does not gets a jump with no wind-up.

## Kinds

`Animal.CATS`: `tux`, `kitten`, `kitten_half`, `kitten_grown`, `old`, `tom`, `grey`.
`Animal.DOGS`: `terrier`, `hound`, `whippet`, `bulldog`, `leader`.
`Animal.KINDS` is both lists. Birds are in `bird.gd` (below).

## Coats

| Kind | Coat | White front paw |
|---|---|---|
| `tux` | black tuxedo, cream muzzle and chest, teal line, torn ear | yes |
| `kitten`, `kitten_half`, `kitten_grown` | ginger, cream muzzle and belly, faint stripes; three ages | yes |
| `old` | ivory, smoky grey lower legs, ears and tail tip, grey muzzle | yes |
| `tom` | dark brown tabby, cream muzzle and belly | no |
| `grey` | grey tabby, long legs, teal collar with a bell | no |
| `terrier` | sandy, beard, one folded ear | no |
| `hound` | red-brown, long drop ears, saddle patch | no |
| `whippet` | pale cream with blue-grey patches, long legs | no |
| `bulldog` | white with brown patches, underbite, coral collar | no |
| `leader` | rust mastiff, dark muzzle, cream chest | no |

Rule: the single white front paw belongs to `tux`, `kitten` (all ages) and `old` only. It is how the player reads that they are one line, so give it to nobody else. Coral means danger: dogs may wear it, friends may not.

## States (`feel.state`, lasting)

| State | What it shows |
|---|---|
| `""` | free: stand, walk, run, jump, fall and land follow the body |
| `sneak` | low and crawling |
| `sit` | sitting |
| `asleep` | curled down, eyes shut in an arc |
| `alert` | noticed something |
| `catnip` | dazed |
| `eat` | head down, eating |
| `back` | rolled on its back |
| `flat` | knocked flat |
| `giveup` | beaten, head low |
| `charge` | charging |
| `chase` | chasing |
| `still` | lying dead still on its side, straight shut lids, no breathing |

## Actions (`feel.act(name, seconds := 0.0)`, one shot)

`pounce`, `claw`, `bat`, `yowl`, `bite`, `ram`, `hurt`. `seconds` 0 uses the action's own length. `feel.hold(name, t)` freezes one at `t` (0 to 1) for a picture or cut scene; `act()` or `hold("", 0.0)` ends it.

`feel.carry = true` puts the big fish in its mouth. `feel.face_override` forces a face from `Animal.FACES`.

## `still`

```gdscript
a.feel.state = "still"        # end it with a.feel.state = ""
```

Any running action takes precedence until it ends. It reads best from the side or three-quarter; from straight in front the head hides the body.

## `set_scar(which)`

| Value | Effect |
|---|---|
| `""` | no scar (this also heals the torn ear Tux is built with) |
| `"ear"` | a V bitten out of the outer edge of his right ear (always that one; on the camera side when he faces +x), `tux` only. Reads best from the front, behind, three-quarter and close up; side-on at game size it is faint |
| `"limp"` | one front paw held off the ground, short steps |
| `"claw"` | split claw on the white paw, so only the white-paw cats show it |

## Other calls

`flash(seconds)` turns it paper white for a hit. `set_kept(true)` keeps full colour while the world is frozen. `mouth` is the node to hang a carried thing on.

## Birds

```gdscript
const Bird := preload("res://look/animals/bird.gd")
var crow := Bird.make("crow")     # pigeon, crow, gull
crow.set_state("circle")          # perch, peck, startle, fly, circle, dive
```

`hold(state, seconds)` freezes a moment. `over()` is where the bird's picture is now (put a circling crow's ring shadow under it). The `flown` signal says a startled bird has left.

## Checks

`selftest.gd` builds every kind, state, action, scar and bird. The gallery pictures are `godot --path . res://look/gallery.tscn -- --only animals --shot <folder> --page <name>`.

## Still off

- Cat paws still slide a little when walking (judged by eye from leg length and stride, not measured), and a cat's walk is quiet at game size.
- The terrier's laid-back ears look scratchy in `bark` and `hurt`.
- Run, turning round, `claw` and `pounce` have not been checked in motion, nor has any animal through a cut-scene camera.
- The torn ear is weak at game size and barely reads side-on (the ear lies against the head or is seen edge-on): show it in close shots.
