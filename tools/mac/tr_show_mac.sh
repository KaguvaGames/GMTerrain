#!/bin/bash
# Renders the showcase's film on the Mac, after tr_run_mac.sh has built it: pictures in the runner's save folder, gmterrain_show/0000...
#     bash tools/mac/tr_show_mac.sh canyon|meteor|sculpt|rain|seasons|lines|dive|evening [quick]
D=/tmp/gmx_gmterrain/bin/game.ios; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1); L=/tmp/gmx_gmterrain/show.log
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/gmterrain_show"; rm -rf "$S"; rm -f "$L"
open -n -a "$RT/mac/YoYo Runner.app" --stdout "$L" --stderr "$L" --env GMTERRAIN_SHOW=${1:-canyon} ${2:+--env GMTERRAIN_QUICK=1} --args -game "$D"
sleep 4; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; grep -q "ERROR in action" "$L" && break; sleep 1; done
grep -A9 "ERROR in action" "$L" | head -12; pkill -f "game $D"; echo "film done"
