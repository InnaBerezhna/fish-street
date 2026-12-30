# Building Fish Street

Needs Godot 4.8 stable and its export templates (macOS and Windows x86_64). `godot` is the Godot binary. Run from the project folder, on a clean checkout, because everything in the folder that is not excluded goes into the build.

```
godot --headless --path . --import
mkdir -p build/mac build/windows
godot --headless --path . --export-release "macOS" build/mac/FishStreet.zip
godot --headless --path . --export-release "Windows Desktop" build/windows/FishStreet.exe
```

Save each log and scan it: `grep -nE "ERROR|WARNING" export.log`. No match means clean.

A release build never prints a script error. To look for them, run the pack with the Godot binary, from an empty folder that holds only the pack:

```
godot --headless --main-pack FishStreet.pck --quit-after 1200
```

One warning (ObjectDB instances leaked) and one error (resources still in use) at exit are known. The project prints the same two when it runs without an export.

## What is left out

- `docs/`, `features/`, `playtests/`, `mail/`, `addons/godot_ai/`, every `selftest.gd`, every `checks/` folder and every `.md` file. Godot skips `.claude/` by itself.
- `sampler/`, file by file, except `sampler/film_stage.gd`: `game/month/film_town.gd` extends it, so the game needs it. A new file in `sampler/` ships until it is added to `exclude_filter` in both presets.
- The autoload `_mcp_game_helper`. The Godot AI plugin takes it out of the exported settings by itself and leaves `project.godot` alone. The export log must say `stripping autoload/_mcp_game_helper`. If that line is missing, the plugin was off and the game will print errors at start.

## Starting it on a Mac

The app runs on Apple and Intel processors. It is signed ad hoc, with no Apple developer account, and it is not notarized, so macOS blocks a downloaded copy the first time:

1. Unzip `FishStreet.zip` and open "Fish Street". macOS refuses. Close the message.
2. Open System Settings, Privacy & Security, scroll down and press "Open Anyway", then confirm.

After that it opens normally.

## Starting it on Windows

Keep `FishStreet.exe` and `FishStreet.pck` in the same folder and send both. The `.exe` is not signed, so SmartScreen may warn: "More info", then "Run anyway".

## Not tested

- The Windows build has never been started.
- The Mac app was started only on an Apple processor, and only as far as the title. The Intel half and the first-time steps above have not been tried.
- Nobody has played a whole run in an exported build.
