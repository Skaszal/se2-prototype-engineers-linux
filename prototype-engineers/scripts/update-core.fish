#!/usr/bin/env fish
argparse 'Root=' 'Build' -- $argv; or exit 2
if not set -q _flag_Root; or test -z "$_flag_Root"; echo 'Usage: update-core.fish --Root DIR [--Build]' >&2; exit 2; end
set -l scriptdir (dirname (status filename))
set -l core (path resolve "$scriptdir/../core")
set -l core_version (string match -r 'CoreVersion\s*=\s*"([^"]+)"' (cat "$core/Compat.cs") | string replace -r '.*"([^"]+)".*' '$1')
for proj in "$_flag_Root"/*
    test -d "$proj"; or continue
    set -l csproj (path filter -f "$proj"/*.csproj)
    test (count $csproj) -gt 0; or continue
    set -l target "$proj/SE2Core"
    if not test -d "$target"
        test -f "$proj/package.fish"; and echo (basename "$proj")' not on SE2Core (skipped)'
        continue
    end
    set -l old unknown
    if test -f "$target/Compat.cs"
        set old (string match -r 'CoreVersion\s*=\s*"([^"]+)"' (cat "$target/Compat.cs") | string replace -r '.*"([^"]+)".*' '$1')
    end
    rm -rf "$target"; and mkdir -p "$target"; and cp -R "$core"/* "$target/"
    or begin; echo "Failed updating $proj" >&2; exit 1; end
    set -l status "core $old -> $core_version"
    if set -q _flag_Build
        if dotnet build "$proj" -c Debug --nologo -v q >/dev/null 2>&1; set status "$status, build OK"; else; set status "$status, BUILD FAILED"; end
    end
    printf '%-22s %s\n' (basename "$proj") "$status"
end
