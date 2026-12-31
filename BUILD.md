# Building Fish Street

Needs Godot 4.8 stable and its export templates: macOS, Windows x86_64 and Linux x86_64. `godot` is the Godot binary. Run from the project folder, on a clean checkout, because everything in the folder that is not excluded goes into the build.

```
godot --headless --path . --import
mkdir -p build/mac build/windows build/linux
godot --headless --path . --export-release "macOS" build/mac/FishStreet.zip
godot --headless --path . --export-release "Windows Desktop" build/windows/FishStreet.exe
godot --headless --path . --export-release "Linux" build/linux/FishStreet.x86_64
```

Save each log and scan it: `grep -nE "ERROR|WARNING" export.log`. No match means clean.

A release build never prints a script error. To look for them, run the pack with the Godot binary, from an empty folder that holds only the pack:

```
godot --headless --main-pack FishStreet.pck --quit-after 900
```

One warning (ObjectDB instances leaked) and one error (resources still in use) at exit are known. The project prints the same two when it runs without an export.

## Packing the downloads

The front page links to these three names on the newest release, so keep them.

| File | What is in it |
|---|---|
| `FishStreet-windows.zip` | A folder `FishStreet` with the `.exe` and the `.pck` |
| `FishStreet-macos-arm64.zip` | The export's own zip, renamed |
| `FishStreet-linux.tar.gz` | A folder `FishStreet` with the program and the `.pck`. It is a `tar.gz` because a zip can lose the mark that lets the program run |

`SHA256SUMS.txt` beside them holds their checksums.

The release page shows the pictures in `docs/release/`, from `main`: keep their names, or change the page too. They are real frames of the game. The title plate and the buttons are drawn by `look/ui/style.gd`, and nothing in `docs/` ships.

## What is left out

- `docs/`, `features/`, `playtests/`, `mail/`, `addons/godot_ai/`, every `selftest.gd`, every `checks/` folder and every `.md` file. Godot skips `.claude/` by itself.
- `sampler/`, file by file, except `sampler/film_stage.gd`: `game/month/film_town.gd` extends it, so the game needs it. A new file in `sampler/` ships until it is added to `exclude_filter` in all three presets.
- The autoload `_mcp_game_helper`. The Godot AI plugin takes it out of the exported settings by itself and leaves `project.godot` alone. The export log must say `stripping autoload/_mcp_game_helper`. If that line is missing, the plugin was off and the game will print errors at start.

## Signing

The Mac app is for Apple chips only. It is signed ad hoc, with no Apple developer account, and it is not notarized. The Windows program is not signed. The front page tells the player what each system asks the first time.

## Not tested

- The Windows and Linux programs have never been started. Their pack is the same game, and it runs clean with the Mac's Godot.
- The Mac app was started on one Apple computer, as far as the title.
- Letters use the fonts of the player's system, so the look of the words differs. Nobody has seen it on Windows or Linux.
- Nobody has played a whole run in an exported build.
