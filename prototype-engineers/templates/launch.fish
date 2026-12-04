#!/usr/bin/env fish
set -l plugin (path resolve (dirname (status filename))/__NAME__.dll)
test -f "$plugin"; or begin; echo '__NAME__.dll not found next to this script.' >&2; exit 1; end
set -l minimum 0.0
test -f (dirname (status filename))/built-for.txt; and set minimum (string trim (cat (dirname (status filename))/built-for.txt))
set -l line (fish (dirname (status filename))/find-game.fish)
string match -q 'Steam|*' "$line"; or begin; echo "$line" >&2; exit 1; end
set -l fields (string split '|' -- "$line")
set -l game_dir $fields[2]
set -l version $fields[3]
if test "$minimum" != 0.0; and test "$version" != unknown
    set -l oldest (printf '%s\n' "$minimum" "$version" | sort -V | head -n 1)
    if test "$oldest" = "$version"; and test "$version" != "$minimum"
        echo "This plugin needs Space Engineers 2 $minimum or newer; Steam has $version installed. Update the game and retry." >&2
        exit 1
    end
end
echo "Game: $game_dir"
echo "Plugin: $plugin"
echo 'Launches through Steam (appid 1133870) with -plugins:<plugin path>.'
steam -applaunch 1133870 "-plugins:$plugin"
