# __NAME__

Space Engineers 2 prototype plugin. TODO: one line on what the player gets.

## Before you run it

This is a prototype plugin, not part of the game. A plugin runs inside Space Engineers 2 with
access to your PC. Only run it if you trust the person who gave you this zip, and back up any
save you care about first.

## Try it

1. Unzip anywhere.
2. Run fish launch.fish. It discovers Space Engineers 2 through Steam and starts it through
   Proton with the plugin. For a custom game location, first run:
   fish find-game.fish --GameDir PATH
3. Load a world. TODO: what to do in game to see it.

Prefer starting from Steam? Add this launch argument:
-plugins:/full/path/to/__NAME__.dll

## What it does

TODO: short bullets, player-facing.

## Keys

TODO: one line per key (default key - what it does - its id).

To rebind, create keys.json next to __NAME__.dll, e.g. {"toggle": "Keyboard::F6"}.

## Known limits

- Prototype: single player only unless stated otherwise.
- Built against Space Engineers 2 __GAMEVERSION__ (Steam). A game update can break it.
- Running the Windows game build through Proton is experimental; plugin loading depends on the
  local Steam and Proton configuration.

## Logs

Find logs in Steam's compatdata/1133870 Proton prefix:
drive_c/users/steamuser/AppData/Roaming/SpaceEngineers2

## Third-party

Uses Harmony (0Harmony.dll), MIT licence - see 0Harmony-LICENSE.txt.

## Build from source

fish run-game.fish builds, deploys to bin/Deploy, and launches the game.
fish package.fish creates the shareable zip in dist/.
