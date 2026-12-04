#!/usr/bin/env fish
argparse 'NoBuild' 'NoLaunch' -- $argv; or exit 2
set -l repo (path resolve (dirname (status filename)))
set -l name __NAME__
set -l game_dir
if test -f "$repo/Game2Dir.local.props"
    set game_dir (string match -r '<Game2Dir>([^<]+)</Game2Dir>' (cat "$repo/Game2Dir.local.props") | string replace -r '.*<Game2Dir>([^<]+)</Game2Dir>.*' '$1')
end
if test -z "$game_dir"; or not test -f "$game_dir/Game2.Simulation.dll"
    set -l result (fish "$repo/tools/find-game.fish")
    string match -q 'Steam|*' "$result"; or begin; echo "$result" >&2; exit 1; end
    set game_dir (string split '|' -- "$result")[2]
    printf '<Project><PropertyGroup><Game2Dir>%s</Game2Dir></PropertyGroup></Project>\n' "$game_dir" > "$repo/Game2Dir.local.props"
end
if pgrep -fi 'SpaceEngineers2.exe' >/dev/null
    echo 'Space Engineers 2 is running; close it first so its deployed DLL can be replaced.' >&2; exit 1
end
if not set -q _flag_NoBuild
    dotnet build "$repo" -c Debug "-p:Game2Dir=$game_dir" --nologo -v q; or exit 1
end
set -l deploy "$repo/bin/Deploy"
test -f "$repo/bin/Debug/$name.dll"; or begin; echo "No build output at $repo/bin/Debug/$name.dll" >&2; exit 1; end
mkdir -p "$deploy"
cp "$repo"/bin/Debug/*.dll "$deploy/"; or exit 1
cp "$repo"/bin/Debug/*.pdb "$deploy/" 2>/dev/null
echo "Deployed: $deploy/$name.dll"
if set -q _flag_NoLaunch
    echo "Not launching. Steam launch argument: -plugins:$deploy/$name.dll"; exit 0
end
steam -applaunch 1133870 "-plugins:$deploy/$name.dll"
