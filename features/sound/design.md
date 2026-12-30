# Sound and music

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The picture is sunny and the sound is uneasy. Every action answers with a sound made in code, the music follows what the player is doing, and the cats have no voices: a meow, a purr and a bell are all they need. This serves the pillars "The story is told by what cats do" and "The fall is the hit".

The owner's ruling on 30 December 2026: the game needs music and sound effects, and voice acting is not needed. Music is made on the owner's machine with a local music tool. The rules below are Claude's proposal, and nothing here has been heard by a person.

## Rules

### Sound effects

1. Sound effects are made in code first. Each one is computed once at start, kept as an `AudioStreamWAV`, and played like any other sound. This keeps the game free of sound files until someone has something better, and it works on every machine.
2. One function plays every sound, by the name of the event: `Sound.play("land_dog", where)`. It sits beside the feedback function in [feel](../feel/design.md), and each feel tier calls it. No scene plays a sound directly.
3. Every event the player causes answers with a sound within the same frame. The list:

| Event | The sound, in words | Tier |
|---|---|---|
| Step, on stone, tile, cloth, wire | a soft tick that changes with the surface | small |
| Jump, land | a short breath up, a soft thud down | small |
| Catch a ledge | two quick scratches | small |
| Bounce off cloth | a rising boing | medium |
| Land on a dog | a deep thump, deeper for a bigger number | medium |
| A dog goes on its back | a yelp sliding down | medium |
| A dog is flattened | a thump with a low tail, and a little rising ring | large |
| Claw | a short rip | small |
| Bat a thing, a thing lands | a knock, then a crash for what it is made of | medium |
| Yowl | Tux's meow, never twice the same | medium |
| "AGAIN", Tag | a rising two-note call, one note higher along a chain | large |
| Pile-on | every cat at once, then one big hit | large |
| Bite | a snap and a dull hurt | large |
| A dog notices, a dog gives up | a short rising growl, a falling huff | small |
| A step of light is spent | one low bell, and the music moves on | large |
| A find is taken | a bright ring that the dogs hear too | large |
| The tap | two small knocks | small |
| Purr | a low rolling hum, also felt in the controller | |
| The grey cat's bell | one small bell, quieter with distance | |
| A receipt is written | a pencil scratch; a blank one is silent | small |
| Interface: move, press, cannot | a tick, a knock, a dull tick | small |

4. A sound that repeats (steps, meows, hits) varies in pitch and loudness every time.
5. Sound never blocks play, and nothing depends on hearing it: every sound has a picture that says the same thing.

### Music

6. Music is one piece in several states, all in the same tempo and key so that the change from one to the next can land on a bar:

| State | When | In words |
|---|---|---|
| Morning | the day, while steps of light are left | bright, a guitar and an accordion, a music box a little out of tune underneath |
| Dusk light | after the third step, and with the big fish | the same tune, slower in feel, the music box louder |
| Fight | while the street is frozen | the same tune with drums; a layer joins at each "AGAIN" and leaves when the chain ends |
| The dusk frame | lying down | no music; the purr, the dogs far below, the sea |
| The ten days | the cut-scene after a dusk | the music box alone carries the tune, and one instrument comes back when tomorrow's leader is shown, the beat before the camera goes home [ASSUMPTION] |
| The last day | the opening and the end | the tune with its guitar gone |
| The day without you | after "stay" | the music box alone |
| The town running backwards | after the opening death | the tune played backwards |

7. With each step of light the music loses something, so that the player hears the day running out.
8. On a death the music stops at once. The morning starts it again from the beginning.

### Voices

9. The cats have no spoken voices. Their few words are text (see [the cats](../cats/design.md)). A meow, a purr, a hiss and the bell are sound effects.

### Mixing

10. Four buses: Master, Music, Effects, Interface. The pause screen has a slider for each of the last three (see [the interface](../interface/design.md)).
11. Music ducks a little under a large-tier sound and comes back within half a second.

## Making it

- **Sound effects in code.** Build each sound from a few simple parts: a sine or noise source, a pitch slide and a fade. This was checked in Godot 4.8: a thump made of a sine sliding from 180 to 50 Hz with some noise, written into `AudioStreamWAV.data` as 16-bit samples, played and saved correctly. Keep the recipes as data (one line per sound) so that tuning a sound is changing numbers. The Godot classes to use, and the ones to avoid, are in section 9 of [the technology list](../../docs/tech.md).
- **Music with a local music tool.** On a machine that has the ACE Music command line tool, a Claude Code session can make the music itself; the `acemusic` skill there says how. Ask the owner before the first run of a session, because the tool loads large models and other local models may be using the memory. Describe style, instruments, mood, tempo and key, say "instrumental, no vocals", fix the seed, and save as Ogg Vorbis. Give every state the same tempo and key in its description. This was checked once on 30 December 2026: a 40-second instrumental asked for at 100 beats a minute in D minor came back in about a minute as a 48 kHz Ogg Vorbis file, planned at exactly that tempo and key, and Godot 4.8 loaded it with `AudioStreamOggVorbis.load_from_file()` and took a loop, a tempo and a beat count. Nobody has listened to it.

  ```
  acemusic run "instrumental, no vocals, [style, instruments, mood], 100 BPM, D minor" --duration 40 --seed 7 -o sound/music/[name].ogg --json
  ```
- **Files.** Eight loops on one tune are already made and committed in `sound/music/` as `.ogg`, and `sound/README.md` says how each was made. New music goes in the same folder, with its description, its seed and the tool's name added to that page. Music made by a model counts as AI-made content if the game is ever published.
- **Loops.** A made track has a beginning and an end. Set the tempo, the beat count and the loop point on the imported Ogg file so that it loops on a bar, and let the game change state on the next bar.
- **A machine without the music tool** plays the committed files. If there are none yet, the game runs silent on the Music bus, and nothing else changes.
- **Better effects later.** A code-made sound can be replaced by a recorded one at any time by giving the same event name a file. Any file brought in from outside needs its licence written down beside it.
- Skills to use: `audio-design` for the mix and the event list, `godot-audio` for the Godot classes.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Buses | 4 | | |
| Tempo of every state | 100 | beats a minute | A first guess. One tempo for all states matters more than which. |
| Music duck under a large sound | about 6 dB for 0.5 | seconds | |
| Purr | a hum near 25 | cycles a second | Can it be felt in the controller as well as heard? |
| Sound files in the first build | 8 | music loops | Every sound effect is made in code and has no file. |

## Edge cases

- Hit-stop slows the game and does not slow sound: keep hit sounds short, so they do not run on over a frozen picture.
- Two sounds of the same event in one frame: play one, a little louder.
- The window loses focus: the music fades down and comes back.
- A misspelled bus name falls back to Master without an error: check the four bus names at start.

## Open questions

- [ASSUMPTION] The whole sound plan above.
- Does music made by a model sound good enough to ship, and does the owner want it in a released game? The first tracks decide.
- Are code-made meows and barks good enough, or do those few sounds need recordings?
- Should the fight's layers be made as separate stems of one track, or as separate tracks in the same tempo and key?
- A narrator for [the cut-scenes](../cutscenes/design.md) is the owner's open choice. If it is turned on, each line is one recorded file made with a local voice tool, and the same line is always on screen as text, so nothing depends on hearing it.

## History

- 2026-12-30: designed. The owner ruled that the game needs music and sound effects and no voice acting, and that music can be made with a local music tool.
- 2026-12-30: a music state for the cut-scenes after a dusk; the narrator is an open choice.
