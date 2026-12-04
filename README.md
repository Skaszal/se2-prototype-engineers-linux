# SE2 Prototype Engineers for Linux

A Linux-focused fork of PrototypeEngineers for building Space Engineers 2 gameplay prototypes as
C# plugins. It uses Fish scripts and the Steam Windows build of the game through Proton.

The workflow is experimental. Game startup and loading in-process plugins depend on the user's
Steam and Proton setup.

## Requirements

- Linux with Fish
- Space Engineers 2 installed through Steam and configured to launch with Proton
- .NET SDK 9 or newer
- git, Python 3, jq, zip, and ilspycmd
- A coding assistant that can read repository files and run Fish

## Install

Clone this fork and register the skill with your coding assistant:

    git clone https://github.com/Skaszal/se2-prototype-engineers-linux.git
    cd se2-prototype-engineers-linux

Use the setup flow for your assistant:

- Codex: `fish setup/install-codex.fish`
- Claude Code: `fish install.fish`
- Antigravity: `fish setup/install-antigravity.fish`
- Other assistants: follow [setup/other-assistants.md](setup/other-assistants.md)

The game finder recognizes standard Steam libraries. Set SE2_GAME_DIR or pass --GameDir if the
game is installed in a custom location. It remembers the Steam root under XDG_CONFIG_HOME (or
~/.config).

## Use

Describe the mechanic you want to prototype, for example: "Prototype a jetpack boost in SE2".
The skill researches the installed game API, scaffolds a project, builds it, and can launch it
through Steam with Proton.

## Linux commands

- fish prototype-engineers/scripts/find-game.fish
- fish prototype-engineers/scripts/api-search.fish --Game2Dir PATH --Type REGEX
- fish prototype-engineers/scripts/new-prototype.fish --Name SE2Feature --ParentDir PATH
- fish prototype-engineers/scripts/compat-check.fish --Project PATH
- fish prototype-engineers/scripts/update-core.fish --Root PATH --Build
- fish prototype-engineers/scripts/logs.fish --Short Feature
- fish prototype-engineers/scripts/check-skill-update.fish

New projects include run-game.fish, package.fish, tools/find-game.fish, and tools/launch.fish.

## Update

Run `git pull` in the cloned repository, then follow your assistant's setup instructions if
needed. Linked skill files update in place.

## License

MIT. See LICENSE.txt.
