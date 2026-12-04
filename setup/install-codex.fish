#!/usr/bin/env fish
# Link skill folders from this repository into $CODEX_HOME/skills, safely and idempotently.
argparse 'Copy' -- $argv; or exit 2
set -l root (path resolve (dirname (status filename))/..)
set -l codex_home "$HOME/.codex"
set -q CODEX_HOME; and set codex_home "$CODEX_HOME"
set -l skills "$codex_home/skills"
mkdir -p "$skills"; or exit 1
for src in "$root"/*
    test -f "$src/SKILL.md"; or continue
    set -l dest "$skills/"(basename "$src")
    set -l marker "$dest/.installed-by-prototype-engineers"
    if test -L "$dest"
        set -l target (readlink -f "$dest")
        if not set -q _flag_Copy; and test "$target" = (path resolve "$src")
            echo (basename "$src")': already linked'; continue
        end
        rm "$dest"; or exit 1
    else if test -e "$dest"
        if not test -f "$marker"
            echo "$(basename "$src"): SKIPPED - $dest is a folder this installer did not create. Rename or remove it, then re-run."; continue
        end
        rm -rf "$dest"; or exit 1
    end
    if set -q _flag_Copy
        cp -R "$src" "$dest"; or exit 1
        echo "Copied from $src. Re-run setup/install-codex.fish --Copy after updating." > "$marker"
        echo (basename "$src")": copied -> $dest"
    else
        ln -s "$src" "$dest"; or exit 1
        echo (basename "$src")": linked -> $src"
    end
end
echo 'Codex picks up new skills on your next message.'
