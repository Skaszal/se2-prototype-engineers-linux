#!/usr/bin/env fish
argparse 'Check' -- $argv; or exit 2
set -l src (path resolve (dirname (status filename))/../agents)
set -l dst "$HOME/.claude/agents"
if not set -q _flag_Check; mkdir -p "$dst"; end
for f in "$src"/pe-*.md
    set -l target "$dst/"(basename "$f")
    set -l state missing
    if test -f "$target"
        if cmp -s "$f" "$target"; set state 'up to date'; else; set state 'out of date'; end
    end
    if set -q _flag_Check; or test "$state" = 'up to date'
        echo (string replace '.md' '' -- (basename "$f"))": $state"
    else
        cp "$f" "$target"; and echo (string replace '.md' '' -- (basename "$f"))": installed ($state before)"
    end
end
if not set -q _flag_Check; echo 'Done. Start a new Claude Code session to pick up the agents.'; end
