#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# bot.sh <name> <angaben...>  spielt ohne Bild durch, Protokoll in scratchpad/bot_<name>.log
L=$AUS;N=$1;shift
export XDG_DATA_HOME=$L/daten_$N; mkdir -p $XDG_DATA_HOME
cd $SPIEL; rm -rf $XDG_DATA_HOME/godot/app_userdata/*/spielstand.json; timeout ${ZEIT:-100} stdbuf -oL $GODOT --headless --fixed-fps 60 --path . res://test/bot.tscn -- "$@" > $L/bot_$N.log 2>&1
echo "Ende $? "; grep -vE "^$|Godot Engine|cpu-note|leaked|at: cleanup" $L/bot_$N.log | cut -c1-${BREIT:-220} | awk '{c[$0]++; if(c[$0]<=2)print}' | head -${ZEILEN:-70}
