#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# tonprobe.sh <name> <bot-angaben...>  nimmt den Spielton eines Testlaufs als WAV auf
S=$AUS;N=$1;shift;rm -rf $S/film_$N;mkdir -p $S/film_$N $S/daten_ton_$N
export XDG_DATA_HOME=$S/daten_ton_$N XDG_CACHE_HOME=$HOME/.cache VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json LP_NUM_THREADS=1
cd $SPIEL; rm -f $XDG_DATA_HOME/godot/app_userdata/*/spielstand.json; STUMM3D=1 timeout ${ZEIT:-60} xvfb-run -a -s "-screen 0 320x180x24" $GODOT --path . --resolution 160x90 --rendering-method mobile --write-movie $S/film_$N/t.png --fixed-fps 20 res://test/bot.tscn -- "$@" > $S/ton_$N.log 2>&1
echo "Ende $?"; grep -vE "^$|cpu-note|Godot Engine|Vulkan 1" $S/ton_$N.log | cut -c1-200 | head -${ZEILEN:-14}; ls $S/film_$N | wc -l; ls -la $S/film_$N/*.wav; find $S/film_$N -name "*.png" -delete
