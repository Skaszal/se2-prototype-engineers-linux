#!/usr/bin/env fish
# Read-only update check: fetches origin and reports local edits.
argparse 'SkillDir=' -- $argv; or exit 2
set -l dir
if set -q _flag_SkillDir
    set dir (path resolve "$_flag_SkillDir")
else
    set dir (path resolve (dirname (status filename))/..)
end
if not git -C "$dir" rev-parse --show-toplevel >/dev/null 2>&1
    echo "NOT A CLONE: $dir cannot be checked for updates."
    exit 0
end
set -l root (git -C "$dir" rev-parse --show-toplevel)
set -l remote (git -C "$root" remote get-url origin 2>/dev/null)
if test -z "$remote"
    echo "NOT A CLONE: $root has no origin remote."
    exit 0
end
git -C "$root" fetch --quiet origin 2>/dev/null
or begin
    echo "CHECK FAILED: couldn't reach $remote; carry on with the installed version."
    exit 0
end
set -l branch (git -C "$root" branch --show-current)
set -l behind (git -C "$root" rev-list --count "HEAD..origin/$branch")
set -l dirty (git -C "$root" status --porcelain)
if test "$behind" -eq 0
    if test -n "$dirty"; echo "LOCAL CHANGES: $root is current with $remote but has uncommitted edits."; else; echo "UP TO DATE: $root matches $remote"; end
    exit 0
end
echo "BEHIND $behind: $root is $behind commit(s) behind $remote"
git -C "$root" log --format='  %h %ad %s' --date=short "HEAD..origin/$branch"
if test -n "$dirty"
    echo 'LOCAL CHANGES: uncommitted edits may conflict with a pull:'
    printf '  %s\n' $dirty
end
echo "Update with: git -C '$root' pull"
echo "Then run:    '$root/setup/install-codex.fish'"
