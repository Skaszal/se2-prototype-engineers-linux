#!/usr/bin/env fish
# Find the Steam/Proton Space Engineers 2 install and print Steam|<Game2>|<build version>.
argparse 'SteamDir=' 'GameDir=' 'Rediscover' 'First' -- $argv
or begin
    echo 'Usage: find-game.fish [--GameDir DIR | --SteamDir DIR] [--Rediscover]' >&2
    exit 2
end
set -l appid 1133870
set -l config_home "$HOME/.config"
if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
    set config_home "$XDG_CONFIG_HOME"
end
set -l config_dir "$config_home/prototype-engineers"
set -l config_file "$config_dir/steam-path.txt"
set -l candidates
if set -q _flag_GameDir
    set -a candidates (string trim -c '"' -- "$_flag_GameDir")
else if set -q SE2_GAME_DIR
    set -a candidates "$SE2_GAME_DIR"
else if set -q _flag_SteamDir
    set -a candidates (string trim -c '"' -- "$_flag_SteamDir")
else if not set -q _flag_Rediscover; and test -f "$config_file"
    set -a candidates (string trim -- (cat "$config_file"))
end
set -a candidates "$HOME/steamapps/common/SpaceEngineers2"
set -a candidates "$HOME/.steam/steam" "$HOME/.local/share/Steam" "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
if set -q STEAM_DIR
    set -p candidates "$STEAM_DIR"
end

set -l steam_root
set -l game_root
for candidate in $candidates
    test -d "$candidate"; or continue
    if test -f "$candidate/Game2/Game2.Simulation.dll"
        set game_root "$candidate/Game2"
        set steam_root (string replace -r '/steamapps/common/[^/]+/?$' '' -- "$candidate")
        break
    else if test -f "$candidate/Game2.Simulation.dll"; and test -f "$candidate/SpaceEngineers2.exe"
        set game_root "$candidate"
        set steam_root "$candidate"
        break
    else if test -d "$candidate/steamapps"
        set steam_root "$candidate"
        break
    end
end

if test -z "$game_root"; and test -n "$steam_root"
    set -l libraries "$steam_root"
    for vdf in "$steam_root/steamapps/libraryfolders.vdf" "$steam_root/config/libraryfolders.vdf"
        if test -f "$vdf"
            for lib in (string match -ar '"path"\s+"([^"]+)"' (cat "$vdf") | string replace -r '^.*"path"\s+"([^"]+)".*$' '$1' | string replace -a '\\\\' '/')
                set -a libraries "$lib"
            end
        end
    end
    for lib in (printf '%s\n' $libraries | sort -u)
        set -l manifest "$lib/steamapps/appmanifest_$appid.acf"
        test -f "$manifest"; or continue
        set -l installdir (string match -r '"installdir"\s+"([^"]+)"' (cat "$manifest") | string replace -r '^.*"installdir"\s+"([^"]+)".*$' '$1')
        test -n "$installdir"; or set installdir SpaceEngineers2
        set -l root "$lib/steamapps/common/$installdir"
        for dir in "$root/Game2" "$root"
            if test -f "$dir/Game2.Simulation.dll"; and test -f "$dir/SpaceEngineers2.exe"
                set game_root "$dir"
                set steam_root "$lib"
                break
            end
        end
        test -n "$game_root"; and break
    end
end

if test -z "$game_root"
    if test -n "$steam_root"
        echo "GAME NOT FOUND: Space Engineers 2 (Steam appid $appid) was not found in $steam_root or its libraries."
    else
        echo 'STEAM NOT FOUND: pass --SteamDir <Steam root> or install the game in a Steam library.'
    end
    exit 1
end
mkdir -p "$config_dir"
printf '%s\n' "$steam_root" > "$config_file"
set -l version unknown
if type -q dotnet
    set -l helper (path resolve (dirname (status filename))/../tools/assembly-info/assembly-info.csproj)
    set version (dotnet run --project "$helper" -- file-version "$game_root/Game2.Simulation.dll" 2>/dev/null)
end
if test -z "$version"; or test "$version" = unknown
    set version (strings "$game_root/Game2.Simulation.dll" | string match -r -m 1 '^\d+\.\d+\.\d+\.\d+$')
end
echo "Steam|$game_root|$version"
