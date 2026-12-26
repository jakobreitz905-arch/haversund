#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# spielbild.sh <name> <breite> <hoehe> "<x z gier neig stunde wolken nass sek befehl>" ...   Bilder aus dem laufenden Spiel
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_RUNTIME_DIR=$AUS LP_NUM_THREADS=${LPT:-4}
L=$AUS;N=$1;B=$2;H=$3;shift 3;rm -f $L/${N}_*.png;export XDG_DATA_HOME=$L/daten_bild_$N XDG_CACHE_HOME=$HOME/.cache;mkdir -p $XDG_DATA_HOME
cd $SPIEL; timeout ${ZEIT:-85} xvfb-run -a -s "-screen 0 1920x1080x24" stdbuf -oL $GODOT --path . --rendering-method ${RM:-forward_plus} --audio-driver Dummy --disable-vsync --fixed-fps 60 res://test/spielbild.tscn -- $L/$N.png $B $H "$@" > $L/$N.log 2>&1
echo "Ende $?"; grep -vE "^$|Godot Engine|Vulkan 1|leaked|at: cleanup|godot-cpu-note" $L/$N.log | cut -c1-230 | awk '{c[$0]++; if(c[$0]<=2)print}' | head -${ZEILEN:-24}
