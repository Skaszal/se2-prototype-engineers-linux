#!/usr/bin/env fish
argparse 'Short=' 'Lines=' 'Since=' -- $argv; or exit 2
if not set -q _flag_Short; or test -z "$_flag_Short"
    echo 'Usage: logs.fish --Short AutoDock [--Lines 80] [--Since 30]' >&2; exit 2
end
set -l lines 80; set -q _flag_Lines; and set lines $_flag_Lines
set -l since 30; set -q _flag_Since; and set since $_flag_Since
set -l appdata "$HOME/.local/share/SpaceEngineers2"
if set -q XDG_DATA_HOME; set appdata "$XDG_DATA_HOME/SpaceEngineers2"; end
set -l proton_roots
for lib in "$HOME/steamapps" "$HOME/.steam/steam/steamapps" "$HOME/.local/share/Steam/steamapps"
    set -a proton_roots "$lib/compatdata/1133870/pfx/drive_c/users/steamuser/AppData/Roaming/SpaceEngineers2"
end
set -l roots "$appdata" $proton_roots
set -l cutoff (date -d "$since minutes ago" +%s)
for root in $roots
    set -l plugin_dir "$root/$_flag_Short"
    set -l matches
    for f in "$plugin_dir"/*.log
        test -f "$f"; or continue
        test (stat -c %Y "$f") -ge "$cutoff"; and set -a matches "$f"
    end
    if test (count $matches) -eq 0
        echo "== No plugin log in the last $since min under $plugin_dir (plugin may never have constructed)"
    end
    set -l recent (printf '%s\n' $matches | xargs -r ls -t | head -n 2)
    for f in $recent
        echo "== PLUGIN $f"
        tail -n "$lines" "$f"
    end
    set -l logdir "$root/Temp/Logs"
    set -l glogs
    for f in "$logdir"/*.log
        test -f "$f"; or continue
        string match -q '*_Stats*' (basename "$f"); and continue
        test (stat -c %Y "$f") -ge "$cutoff"; and set -a glogs "$f"
    end
    for f in (printf '%s\n' $glogs | xargs -r ls -t 2>/dev/null | head -n 2)
        echo "== GAME $f"
        rg -n -i "Plugin|Harmony|Exception|Unhandled|DEVICE_REMOVED|Device removed|Crash|FATAL|$_flag_Short" "$f" | tail -n "$lines"
    end
end
