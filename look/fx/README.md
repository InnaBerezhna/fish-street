# Effects

Five short bursts of flat shapes. One call adds a playing effect under a parent, at a place in the world; it frees itself.

    const Fx := preload("res://look/fx/fx.gd")

| The player learns | Call | Lasts |
|---|---|---|
| "I am down, and how far I fell." | `Fx.land(self, feet, height_fallen)` | 0.35 s |
| "That counted"; the big one: "that dog is knocked down." | `Fx.hit(self, dog_feet, strong)` | 0.28 s, strong 0.45 s |
| "I was bitten." Coral is for the cat only. | `Fx.hurt(self, cat_feet)` | 0.4 s |
| "I have it now." | `Fx.pick(self, thing_place)` | 0.4 s |
| "It went into the sea and is gone." | `Fx.splash(self, place_on_water)` | 0.5 s |

`feet` is where the animal stands; each effect lifts itself from there. Call `Fx.clear()` before quitting a test.

`seek(seconds)` holds an effect at an age, for a picture. Effects stop when the tree pauses, and hold still in a hit-stop.

The numbers over dogs are drawn on top of everything, so no effect can cover them.

Check (36 checks: each call builds, holds at three ages, lasts 0.25 to 0.5 s and is gone after):

    godot --headless --fixed-fps 60 --path . --script res://look/fx/selftest.gd

The sheet of all five at three ages:

    godot --path . res://look/fx/sheet.tscn -- --out <folder>
