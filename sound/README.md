# The sound kit

## Judge it by ear

From the project root (`godot` stands for the Godot 4.8 binary):

    godot --path . res://sound/audition.tscn

Press **M**: the month's music plays by itself, thirty seconds a state, about four minutes.
**1** to **9** pick one state. **0** stops. Click any effect to hear it (held ones switch on and off).
**A** AGAIN, **C** chain ends, **L** a step of light, **D** a death, **H** a new morning,
**P** near or far, **-** and **=** change the number. Keep the window in front: the music drops when it is not.

Nobody has heard any of it yet. What would make it a no:

- the states do not sound like one tune
- the music box states (5, 7) have other instruments in them, or the last day (6) has a guitar
- the loop jumps (leave a state on for a minute)
- the drums under AGAIN fight the fight's rhythm
- a meow, a growl or a purr that reads as a machine noise

## Put it in the game

**Copying `sound/` alone loses the buses: `default_bus_layout.tres` must sit at the other project's root, as `res://default_bus_layout.tres`.**

Copy the `sound/` folder to `res://sound/` and `default_bus_layout.tres` to the project root
(buses Master, Music, Effects, Interface). Add the autoloads `Sound` (`res://sound/sfx.gd`)
and `Music` (`res://sound/music.gd`).

### An effect

    Sound.play("land_dog", dog.global_position, 4)   # name, where (null = everywhere), the hit's number
    Sound.play("again", null, place_in_chain)        # 0, 1, 2: one note higher each time
    Sound.hold("purr_old", true)                     # held sounds: purr, purr_*, sea; false stops

A new effect is one line in `RECIPES` in `sfx.gd`; the comment above the table explains the fields.

### The music

    Music.morning()                  # from the top
    Music.set_state("fight")         # changes on the next bar line, in time
    Music.set_state("fight", true)   # changes at once
    Music.again(2)                   # fight: the drum layer joins
    Music.chain_ended()              # it leaves on the next bar line
    Music.light_spent(1)             # duller with each step; 3 brings dusk_light
    Music.death()                    # silence at once

States: `morning`, `dusk_light`, `fight`, `dusk_frame` (no music), `ten_days`,
`ten_days_last_beat`, `last_day`, `without_you`, `backwards`.

### Quitting

Use `Music.quit_game()` instead of `get_tree().quit()`, or Godot prints "resources still in use at exit".
Closing the window still prints it; it does no harm.

### A change on the beat

`set_state` waits for the next bar line by itself (2.4 s at most); `ten_days_last_beat` waits only
for the next beat. To do something when the change lands:

    Music.state_changed.connect(func(state: String) -> void: show_leader())

`Music.clock` is the seconds played; `Music.BEAT` is 0.6 s and `Music.BAR` is 2.4 s.

### Cut-scenes

    Music.fade_out(2.0)                              # the music leaves; purr and sea are Sound.hold
    Music.death(); Music.set_state("ten_days")       # the music box from its first bar
    Music.set_state("morning", false, 2 * Music.BAR) # the morning comes in over two bars
    Music.play_to_end("backwards", 8.0)              # silent in 8 s, on the tune's first note
    Music.play_to_end("without_you", 50.0)           # silent in 50 s, on its last note
    Music.trim_db = -8.0                             # the same state, lower

## The cut-scene link

`cutscene_link.gd` turns the director's `cue` and `music` signals into sound. Once, before `play()`:

    var link := preload("res://sound/cutscene_link.gd").new()
    add_child(link)
    link.connect_to(director)

In a script: `{"at": 0.4, "cue": "tick"}`, `{"at": 0.0, "music": "music_box"}`. The names are in `CUES` and `MUSIC` at
the top of the file. Held sounds (`sea`, `purr_*`) stay on until `<name>_off` or the end of the cut-scene.
`backwards` and `box_without_you` are timed to end at the script's next `sea_only` or `silence`.
A name it does not know prints a warning and plays nothing. Pausing the director does not pause sound.

## Check it

    godot --headless --path . --script res://sound/selftest.gd

The last line is `SELFTEST PASS`. Godot prints script errors without failing, so also look for
`SCRIPT ERROR` in the output.

## What the music cannot do yet

The eight files are full mixes, so no instrument can be taken out of them or brought in from them.

- Instruments cannot enter one by one: `morning_bars` is a crossfade.
- One instrument joining the music box is a string made in code (`one_instrument`), not the files' guitar.
- The slower music box is made in code (`box_slow`): the tune's first two bars, round and round.
