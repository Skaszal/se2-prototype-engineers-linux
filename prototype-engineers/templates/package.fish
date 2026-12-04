#!/usr/bin/env fish
argparse 'Version=' -- $argv; or exit 2
set -l version 0.1.0; set -q _flag_Version; and set version $_flag_Version
set -l repo (path resolve (dirname (status filename)))
set -l name __NAME__
dotnet build "$repo" -c Release --nologo -v q; or begin; echo 'Release build failed' >&2; exit 1; end
set -l dist "$repo/dist"; set -l stage "$dist/stage"
rm -rf "$stage"; and mkdir -p "$stage"; or exit 1
for f in "$repo/bin/Release/$name.dll" "$repo/bin/Release/0Harmony.dll" "$repo/tools/launch.fish" "$repo/tools/find-game.fish" "$repo/README.md" "$repo/tools/0Harmony-LICENSE.txt"
    test -f "$f"; or begin; echo "Required package file missing: $f" >&2; exit 1; end
    cp "$f" "$stage/"; or exit 1
end
if test -f "$repo/Game2Dir.local.props"
    set -l game_dir (string match -r '<Game2Dir>([^<]+)</Game2Dir>' (cat "$repo/Game2Dir.local.props") | string replace -r '.*<Game2Dir>([^<]+)</Game2Dir>.*' '$1')
    if test -f "$game_dir/Game2.Simulation.dll"
        set -l info "$repo/tools/assembly-info/assembly-info.csproj"
        dotnet run --project "$info" -- file-version "$game_dir/Game2.Simulation.dll" > "$stage/built-for.txt"; or exit 1
    end
end
set -l zip "$dist/$name"_v"$version".zip
rm -f "$zip"
command zip -qrj "$zip" "$stage/"; or begin; rm -rf "$stage"; exit 1; end
rm -rf "$stage"
echo "Package created: $zip"
