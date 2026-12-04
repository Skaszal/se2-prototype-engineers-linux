#!/usr/bin/env fish
# Linux implementation of the shipped/rebuild/rebuilt compatibility report.
argparse 'Game2Dir=' 'Root=' 'Project=' -- $argv; or exit 2
set -l scriptdir (dirname (status filename))
set -l skill (path resolve "$scriptdir/..")
set -l game_dir
if set -q _flag_Game2Dir
    set game_dir (path resolve "$_flag_Game2Dir")
else
    set -l found (fish "$scriptdir/find-game.fish")
    string match -q 'Steam|*' "$found"; or begin; echo "$found" >&2; exit 1; end
    set game_dir (string split '|' -- "$found")[2]
end
if not test -f "$game_dir/Game2.Simulation.dll"; and test -f "$game_dir/Game2/Game2.Simulation.dll"; set game_dir "$game_dir/Game2"; end
test -f "$game_dir/Game2.Simulation.dll"; or begin; echo "Not a Game2 folder: $game_dir" >&2; exit 1; end
set game_dir (path resolve "$game_dir")
set -l info "$skill/tools/assembly-info/assembly-info.csproj"
set -l version (dotnet run --project "$info" -- assembly-version "$game_dir/VRage.Core.dll" 2>/dev/null)
test -n "$version"; or begin; echo 'Could not read game assembly version.' >&2; exit 1; end
set -l projects
if set -q _flag_Project
    set projects (path resolve "$_flag_Project")
else if set -q _flag_Root
    for p in "$_flag_Root"/*
        test -f "$p/package.fish"; or continue
        set -l csprojs (path filter -f "$p"/*.csproj)
        test (count $csprojs) -gt 0; and set -a projects "$p"
    end
else
    echo 'Pass --Root DIR or --Project DIR.' >&2; exit 2
end
set -l cache_home "$HOME/.cache"
set -q XDG_CACHE_HOME; and set cache_home "$XDG_CACHE_HOME"
set -l host_src "$skill/tools/compat-host"
set -l host_dir "$cache_home/prototype-engineers/compat-host"
set -l host_dll "$host_dir/compat-host.dll"
mkdir -p "$host_dir"
dotnet build "$host_src" -c Release -o "$host_dir" --nologo -v q >/dev/null; or exit 1
set -l rows_file (mktemp)
set -l tmp (mktemp -d)
for project in $projects
    set -l name (basename "$project")
    echo "Checking $name ..."
    set -l shipped no-build
    set -l shipped_off
    set -l shipped_dll
    for config in Release Debug
        if test -f "$project/bin/$config/$name.dll"; set shipped_dll "$project/bin/$config/$name.dll"; break; end
    end
    if test -n "$shipped_dll"
        set -l report (dotnet "$host_dll" "$shipped_dll" "$game_dir" 2>&1)
        set -l code $status
        if test $code -eq 3
            set shipped 'not on SE2Core'
        else if test $code -ne 0
            set shipped 'check crashed'; set shipped_off (printf '%s\n' $report | tail -n 1)
        else
            set -l ok (printf '%s\n' $report | string match -r '^OK\|')
            set shipped_off (printf '%s\n' $report | string match -r '^OFF\|[^|]*\|.*' | string replace -r '^OFF\|([^|]*)\|(.*)$' '$1: $2')
            set -l warn (printf '%s\n' $report | string match -r '^WARN\|[^|]*\|.*' | string replace -r '^WARN\|([^|]*)\|(.*)$' 'changed game member $1 - $2')
            set -l total (math (count $ok) + (count $shipped_off))
            if test $total -eq 0; set shipped 'no features declared'
            else if test (count $shipped_off) -eq 0; set shipped "all $total features OK"
            else; set shipped "(count $shipped_off) of $total features OFF"; end
            if test (count $warn) -gt 0; set shipped "$shipped, (count $warn) warning(s)"; set -a shipped_off $warn; end
        end
    end
    set -l out "$tmp/$name"; mkdir -p "$out"
    set -l buildlog (dotnet build "$project" -c Release "-p:Game2Dir=$game_dir" "-p:OutDir=$out/" '-p:IntermediateOutputPath=obj/compat/' --nologo -v q 2>&1)
    set -l errors (printf '%s\n' $buildlog | string match -r '.*: error .*' | string replace -r '^.*: error ' '' | string replace -r '\s+\[[^]]+\]$' '' | sort -u)
    set -l rebuild OK
    set -l rebuilt '-'
    set -l rebuilt_off
    if test (count $errors) -gt 0
        set rebuild "FAILS (count $errors errors)"
    else if test -f "$out/$name.dll"
        set -l report (dotnet "$host_dll" "$out/$name.dll" "$game_dir" 2>&1)
        set -l code $status
        if test $code -eq 3; set rebuilt 'not on SE2Core'
        else if test $code -ne 0; set rebuilt 'check crashed'
        else
            set -l ok (printf '%s\n' $report | string match -r '^OK\|')
            set rebuilt_off (printf '%s\n' $report | string match -r '^OFF\|[^|]*\|.*' | string replace -r '^OFF\|([^|]*)\|(.*)$' '$1: $2')
            set -l total (math (count $ok) + (count $rebuilt_off))
            if test $total -eq 0; set rebuilt 'no features declared'
            else if test (count $rebuilt_off) -eq 0; set rebuilt "all $total features OK"
            else; set rebuilt "(count $rebuilt_off) of $total features OFF"; end
        end
    else
        set rebuild 'FAILS (no output DLL)'
    end
    printf '%s|%s|%s|%s|%s\n' "$name" "$shipped" "$rebuild" "$rebuilt" (string join '; ' $errors) >> "$rows_file"
    for item in $shipped_off; echo "$name|shipped|$item" >> "$rows_file.off"; end
    for item in $rebuilt_off; echo "$name|rebuilt|$item" >> "$rows_file.off"; end
end
printf '%-22s | %-32s | %-20s | %s\n' Plugin Shipped Rebuild Rebuilt
printf '%s\n' (string repeat -n 110 '-')
while read -l row
    set -l f (string split '|' -- "$row")
    printf '%-22s | %-32s | %-20s | %s\n' $f[1] $f[2] $f[3] $f[4]
end < "$rows_file"
set -l config_home "$HOME/.config"
set -q XDG_CONFIG_HOME; and set config_home "$XDG_CONFIG_HOME"
set -l report_dir "$config_home/prototype-engineers/compat"
mkdir -p "$report_dir"
set -l report_file "$report_dir/$version.md"
begin
    echo "# Compat check: game $version"; echo ''; echo "Game: \`$game_dir\`  "; echo "Checked: "(date '+%Y-%m-%d %H:%M'); echo ''
    echo '| Plugin | Shipped DLL on this build | Rebuild | Rebuilt DLL |'; echo '|---|---|---|---|'
    while read -l row
        set -l f (string split '|' -- "$row")
        printf '| %s | %s | %s | %s |\n' $f[1] $f[2] $f[3] $f[4]
    end < "$rows_file"
    if test -f "$rows_file.off"
        for name in (cut -d '|' -f1 "$rows_file.off" | sort -u)
            echo ''; echo "## $name"
            for kind in shipped rebuilt
                set -l details (awk -F '|' -v n="$name" -v k="$kind" '$1==n && $2==k {print $3}' "$rows_file.off")
                if test (count $details) -gt 0
                    echo ''; echo "$kind DLL, features off:"
                    for d in $details; echo "- $d"; end
                end
            end
            set -l errs (awk -F '|' -v n="$name" '$1==n {print $5}' "$rows_file" | string split ';')
            if test (count $errs) -gt 0
                echo ''; echo 'Rebuild errors (first 15):'
                for e in $errs[1..15]; test -n "$e"; and echo "- \`$e\`"; end
            end
        end
    end
end > "$report_file"
echo "Report: $report_file"
rm -rf "$tmp" "$rows_file" "$rows_file.off"
