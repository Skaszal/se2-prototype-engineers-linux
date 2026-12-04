#!/usr/bin/env fish
# Linux installer for Claude Code: link skills and install helper agents.
set -l root (path resolve (dirname (status filename)))
set -l skills "$HOME/.claude/skills"
mkdir -p "$skills"; or exit 1
for src in "$root"/*
    test -f "$src/SKILL.md"; or continue
    set -l dest "$skills/"(basename "$src")
    if test -L "$dest"
        if test (readlink -f "$dest") = (path resolve "$src")
            echo (basename "$src")': already linked'; continue
        end
        rm "$dest"; or exit 1
    else if test -e "$dest"
        echo "SKIPPED - $dest is a real folder. Rename/remove it, then re-run."; continue
    end
    ln -s "$src" "$dest"; or exit 1
    echo (basename "$src")": linked -> $src"
end
fish "$root/prototype-engineers/scripts/install-agents.fish"; or exit 1
echo 'Start a new Claude Code session to pick up the skill.'
