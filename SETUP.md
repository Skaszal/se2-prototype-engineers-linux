# Setting up the Linux PrototypeEngineers skill

The repository root is the skill home. Use Fish commands from that folder.

## 1. Register the skill for your assistant

| Assistant | Command |
|---|---|
| Codex | fish setup/install-codex.fish |
| Claude Code | fish install.fish |
| Google Antigravity | fish setup/install-antigravity.fish |
| Other assistants | Read setup/other-assistants.md |

These installers link the skill files from this clone so a later git pull updates them in place.
Codex supports --Copy if it cannot follow symlinks. Start a new assistant session after installing.

## 2. Check the Linux environment

Read prototype-engineers/SKILL.md. Confirm:

- Space Engineers 2 is installed in a Steam library and configured to launch with Proton.
- Fish and git are available.
- .NET SDK 9 or newer is available.
- Python 3, jq, zip, and ilspycmd are available.

Find the game with:

    fish prototype-engineers/scripts/find-game.fish

The finder recognizes Steam libraryfolders. For a custom game directory, pass --GameDir PATH or
set SE2_GAME_DIR. To specify a Steam root, pass --SteamDir PATH. The path is remembered
in XDG_CONFIG_HOME/prototype-engineers/steam-path.txt (or ~/.config/prototype-engineers).

Do not install packages without the user's approval. Linux game launch and plugin loading through
Proton are experimental.

## 3. Continue in the same conversation

Once the environment is ready, read prototype-engineers/SKILL.md and ask what the user wants to
prototype. Continue using the Fish scripts from this clone.

## Updating

Run git pull in this repository, then rerun the assistant's registration command above.
