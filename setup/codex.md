# Setup flow: Codex on Linux

1. From this repository root, run fish setup/install-codex.fish and show the user what it printed.
   It links each skill folder into ~/.codex/skills or $CODEX_HOME/skills. Use --Copy only if Codex
   does not follow symlinks; copied installs must be refreshed after every git pull.
   - If the installer reports a real folder it did not create, preserve it and ask the user to
     rename it before retrying.
2. Codex loads new skills from the next message. For the current setup, read
   prototype-engineers/SKILL.md and continue with SETUP.md step 2.
3. Do not register Claude helper agents from Codex. Use available tools directly when a task needs
   API research, log reading, build repair, or review.

## Linux command conventions

Run repository tools with Fish, for example:

    fish prototype-engineers/scripts/check-skill-update.fish
    fish prototype-engineers/scripts/api-search.fish --Game2Dir PATH --Type REGEX

Use long options such as --Root and --Project. Steam paths are discovered by find-game.fish and
cached under XDG_CONFIG_HOME (or ~/.config). API indexes and compatibility data are stored under
XDG_CACHE_HOME (or ~/.cache).
