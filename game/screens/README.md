# Screens

The interface kit's cards, one at a time. Test: `godot --headless --path . --script res://game/screens/selftest.gd`

    const Screens := preload("res://game/screens/screens.gd")
    var screens := Screens.new()
    add_child(screens)            # after Style.setup(get_viewport())

| Call | Signals |
|---|---|
| `title()` | `play(seed_text)`, `quit` (leave the game) |
| `morning(receipt, receipts, chance, days_left, morning_number, last_day := false)` | `again`, `stay` (held, last day only) |
| `pause(receipts)` (pauses the tree) | `resumed`, `quit` (the button says TITLE), `volume_changed(bus, value)`, `feel_changed(what, value)` |
| `end(who, receipts, mornings, fish, played, seed_text, chosen := false, stayed := [])` | `done` |
| `up()`, `close()` | |

- `quit_from_pause` tells the two `quit`s apart.
- The card is gone before its signal fires. A new call replaces the card that is up.
- While `up()`, read no game button. `main.gd` quits on `ui_cancel`: guard that too.
- `receipts` are all of the month's, oldest first; the morning card expects this morning's last.
- After `film.hold_last_frame()`, `end()` waits for the frame: `up()` is false until the card shows.
- The pause card's volumes and feel switches change nothing until the game connects the two signals.
- It adds pad A to `ui_accept`, which Godot does not do. B and Start close the pause card; opening it is the game's job (`ui_cancel` has Esc only).
