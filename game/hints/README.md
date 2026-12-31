# The hints

One plain line about a button, at the moment it first matters, once a month. Every line and its moment is in `LINES` and `_due` in `hints.gd`; the rules are in `features/interface/design.md`, 3 and 4. Nobody has played it.

```gdscript
const Hints := preload("res://game/hints/hints.gd")
hints = Hints.new()          # once, in _ready, before day(): it lives as long as the month
add_child(hints)
hints.start(self)            # in morning(), after today.start
```

Nothing in `game/main.gd` has to go: `start` marks its own first-time lines (the goal, the small fish, the shut gate) as said. The line a refused gate gives still shows, and no hint shows beside it.

It draws its own line: the street display's hides in a fight and counts by button, and Bat alone has three hints. The line is at the bottom centre in the street and at the bottom left in a fight, where the chips have the right side.

## The rules it keeps

- One line at a time, for 5 seconds (longer when it is long) or until the player does the thing. What he has done already is never said.
- In the first minute of play only four lines are said: move, jump, where the leader is, and what raises Push. The last one is said once a gate has refused on a day that has a ham. [ASSUMPTION] The interface note, rule 3, allows none; two playtests stood on the first morning with an empty screen, because move and jump were done in the opening.
- Where the leader is comes first on day 1, and again each morning until Tux has been near it. [ASSUMPTION]
- A thing that stays (a move in a fight, carrying the fish) is said 5 seconds after the player meets it. A thing that passes (a dog below, an Again) is said at once. [ASSUMPTION]
- Nothing during the title, a card, a film, a frame or the dogs' side.

It reads some private names, and must follow if they change: `flow._chips`, `fight._again`, `today._beds`, `gates._shut`, `gates._chip`.

Wanted from the kit: a sign for the stick in `Style.NAMES`. Until then the move hint says "left stick" or "arrow keys" in words.

Check, half a minute:

    godot --headless --fixed-fps 60 --path . --script res://game/hints/selftest.gd

In a fight they come in this order, each at its moment: run and jump, land on a dog or use a paw, leave the red, once more as a hit lands, a move you keep, again, from behind, the howl, the shields, end of the turn.

Dropped for the freeze: feeding the big tomcat, look, pause, tag, the pile-on and the troubles of the roofs.
