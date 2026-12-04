#!/usr/bin/env fish
# Register this repo with Antigravity while preserving all unrelated JSON fields.
set -l root (path resolve (dirname (status filename))/..)
set -l config "$HOME/.gemini/config"
set -l file "$config/skills.json"
mkdir -p "$config"; or exit 1
if test -f "$file"; and not jq empty "$file" >/dev/null 2>&1
    echo "SKIPPED - $file is not valid JSON; fix it or move it aside, then re-run." >&2
    exit 1
end
if test -f "$file"; and jq -e --arg p "$root" 'any(.entries[]?; (.path | gsub("/+$"; "")) == ($p | gsub("/+$"; "")))' "$file" >/dev/null
    echo "already registered: $root"
else
    if test -f "$file"; cp -p "$file" "$file.bak"; end
    if test -f "$file"
        jq --arg p "$root" 'if (.entries|type) == "array" then .entries += [{path:$p}] else .entries=[{path:$p}] end' "$file" > "$file.tmp"
    else
        jq -n --arg p "$root" '{entries:[{path:$p}]}' > "$file.tmp"
    end
    and mv "$file.tmp" "$file"; or exit 1
    echo "registered: $root in $file"
end
for skill in "$root"/*
    test -f "$skill/SKILL.md"; and echo 'skill: '(basename "$skill")
end
echo 'Antigravity lists the skill from your next session.'
