#!/usr/bin/env fish
# Create a Linux-ready project from the Fish templates.
argparse 'Name=' 'ParentDir=' 'Game2Dir=' 'NoBuild' -- $argv; or exit 2
if not set -q _flag_Name; or not string match -rq '^[A-Za-z][A-Za-z0-9]+$' -- "$_flag_Name"
    echo 'Usage: new-prototype.fish --Name SE2Feature --ParentDir DIR [--Game2Dir DIR] [--NoBuild]' >&2; exit 2
end
if not set -q _flag_ParentDir; or test -z "$_flag_ParentDir"; echo 'Pass --ParentDir.' >&2; exit 2; end
set -l name $_flag_Name
set -l short (string replace -r '^SE2' '' -- "$name")
test -n "$short"; or set short "$name"
set -l skill (path resolve (dirname (status filename))/..)
set -l game_dir
if set -q _flag_Game2Dir
    set game_dir (path resolve "$_flag_Game2Dir")
else
    set -l found (fish "$skill/scripts/find-game.fish")
    string match -q 'Steam|*' "$found"; or begin; echo "$found" >&2; exit 1; end
    set game_dir (string split '|' -- "$found")[2]
end
test -f "$game_dir/Game2.Simulation.dll"; or begin; echo "Not a Game2 folder: $game_dir" >&2; exit 1; end
set -l info "$skill/tools/assembly-info/assembly-info.csproj"
set -l version (dotnet run --project "$info" -- file-version "$game_dir/Game2.Simulation.dll" 2>/dev/null)
test -n "$version"; or begin; echo 'Could not read the game version; install .NET SDK 9+.' >&2; exit 1; end
mkdir -p "$_flag_ParentDir"; or exit 1
set -l dir "$_flag_ParentDir/$name"
test ! -e "$dir"; or begin; echo "Already exists: $dir" >&2; exit 1; end
mkdir -p "$dir/tools" "$dir/Game"; or exit 1
set -l mappings 'project.csproj|'"$name"'.csproj' 'Plugin.cs|'"$short"'Plugin.cs' 'Hooks.cs|Game/Hooks.cs' 'PluginKeys.cs|PluginKeys.cs' 'README.md|README.md' 'gitignore|.gitignore' '0Harmony-LICENSE.txt|tools/0Harmony-LICENSE.txt' 'run-game.fish|run-game.fish' 'package.fish|package.fish' 'launch.fish|tools/launch.fish'
for mapping in $mappings
    set -l pair (string split '|' -- "$mapping")
    set -l src "$skill/templates/$pair[1]"
    set -l dst "$dir/$pair[2]"
    mkdir -p (dirname "$dst")
    string replace -a '__NAME__' "$name" -- (cat "$src") | string replace -a '__SHORT__' "$short" | string replace -a '__GAMEVERSION__' "$version" > "$dst"
end
cp "$skill/scripts/find-game.fish" "$dir/tools/find-game.fish"
mkdir -p "$dir/SE2Core"; cp -R "$skill/core"/* "$dir/SE2Core/"; or exit 1
mkdir -p "$dir/tools/assembly-info"; cp -R "$skill/tools/assembly-info"/* "$dir/tools/assembly-info/"; or exit 1
printf '<Project><PropertyGroup><Game2Dir>%s</Game2Dir></PropertyGroup></Project>\n' "$game_dir" > "$dir/Game2Dir.local.props"
echo "Created $dir"
echo "  game: $game_dir ($version)"
echo "  logs: Proton prefix under Steam compatdata/1133870"
if not set -q _flag_NoBuild
    dotnet build "$dir" -c Debug "-p:Game2Dir=$game_dir" --nologo -v q; or begin; echo 'Scaffold build failed.' >&2; exit 1; end
    echo 'Build OK.'
end
