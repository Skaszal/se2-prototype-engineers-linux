#!/usr/bin/env fish
# Search and decompile the installed game API with ilspycmd.
argparse 'Game2Dir=' 'Type=' 'Text=' 'Doc=' 'Decompile=' 'Dll=' 'Max=' -- $argv; or exit 2
if not set -q _flag_Game2Dir; or test -z "$_flag_Game2Dir"
    echo 'Usage: api-search.fish --Game2Dir DIR (--Type REGEX | --Text REGEX | --Doc REGEX | --Decompile TYPE [--Dll DLL])' >&2; exit 2
end
set -l game_dir (path resolve "$_flag_Game2Dir")
test -f "$game_dir/Game2.Simulation.dll"; or begin; echo "Not a Game2 folder: $game_dir" >&2; exit 1; end
set -l skill (path resolve (dirname (status filename))/..)
set -l info "$skill/tools/assembly-info/assembly-info.csproj"
set -l version (dotnet run --project "$info" -- file-version "$game_dir/Game2.Simulation.dll" 2>/dev/null)
test -n "$version"; or begin; echo 'Could not read the Game2 build version (requires .NET SDK 9+).' >&2; exit 1; end
set -l cache_home "$HOME/.cache"
set -q XDG_CACHE_HOME; and set cache_home "$XDG_CACHE_HOME"
set -l cache "$cache_home/prototype-engineers/api-cache/$version"
set -l types "$cache/types"; set -l decomp "$cache/decompiled"
mkdir -p "$types" "$decomp"
set -l dlls (find "$game_dir" -maxdepth 1 -type f -name '*.dll' | sort | string match -r '.*/(VRage|Game2|SpaceEngineers2|Keen)[^/]*\.dll$')
set -l ilspy (command -s ilspycmd)
if test -z "$ilspy"; and test -x "$HOME/.dotnet/tools/ilspycmd"; set ilspy "$HOME/.dotnet/tools/ilspycmd"; end
if test -z "$ilspy"; echo 'ilspycmd not found. Install it: dotnet tool install -g ilspycmd' >&2; exit 1; end
set -l max 80; set -q _flag_Max; and set max $_flag_Max

if set -q _flag_Type
    set -l todo
    for dll in $dlls
        set -l out "$types/"(basename "$dll").txt
        if not test -f "$out"; $ilspy "$dll" -l cisde > "$out" 2> "$out.err" &; set -a todo $last_pid; end
    end
    for pid in $todo; wait $pid; end
    rm -f "$types"/*.err
    rg -n --no-heading -i "^[[:alnum:]_]+[[:space:]]+.*($_flag_Type)" "$types"/*.txt | sed -E 's#^([^:]+):[0-9]+:([^ ]+)[[:space:]]+([^ ]+)#\2       \3   [\1]#' | sort | head -n "$max"
    exit 0
end
if set -q _flag_Text
    python3 "$skill/tools/api-text-search.py" "$game_dir" "$_flag_Text"
    exit 0
end
if set -q _flag_Doc
    python3 "$skill/tools/api-doc-search.py" "$game_dir" "$_flag_Doc" "$max"
    exit $status
end
if set -q _flag_Decompile
    set -l output "$decomp/$_flag_Decompile.cs"
    if test -f "$output"; echo "$output"; exit 0; end
    set -l dll_name
    if set -q _flag_Dll
        set dll_name $_flag_Dll
    else
        for index in "$types"/*.txt
            test -f "$index"; or continue
            if rg -q "[[:space:]]$_flag_Decompile$" "$index"
                set dll_name (string replace '.txt' '' -- (basename "$index")); break
            end
        end
    end
    if test -z "$dll_name"
        for dll in $dlls
            set -l index "$types/"(basename "$dll").txt
            if not test -f "$index"; $ilspy "$dll" -l cisde > "$index" 2>/dev/null; end
            if rg -q "[[:space:]]$_flag_Decompile$" "$index"; set dll_name (basename "$dll"); break; end
        end
    end
    test -n "$dll_name"; or begin; echo "Type not found in index: $_flag_Decompile" >&2; exit 1; end
    set -l tmp "$decomp/_tmp_"(random)
    mkdir -p "$tmp"
    $ilspy "$game_dir/$dll_name" -t "$_flag_Decompile" -o "$tmp" >/dev/null
    or begin; rm -rf "$tmp"; exit 1; end
    set -l cs (find "$tmp" -type f -name '*.cs' | head -n 1)
    test -n "$cs"; or begin; echo "ilspycmd produced no output for $_flag_Decompile in $dll_name" >&2; rm -rf "$tmp"; exit 1; end
    mv -n "$cs" "$output"; rm -rf "$tmp"; echo "$output"; exit 0
end
echo "Specify --Type, --Text, --Doc, or --Decompile. Cache: $cache"
