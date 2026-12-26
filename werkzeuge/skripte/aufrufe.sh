#!/bin/bash
# Zeichenaufrufe nach Gruppen: aufrufe.sh   (Umgebung: ORT="x,z,grad,stunde;...", STUFE, ZEIT, NAME)
. "$(dirname "$0")/umgebung.sh"; cd $SPIEL
export VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-/usr/share/vulkan/icd.d/lvp_icd.json} LP_NUM_THREADS=${LPT:-4} XDG_DATA_HOME=$AUS/daten_aufrufe$NAME XDG_RUNTIME_DIR=$AUS
[ -n "$RM" ] && R="--rendering-method $RM"
timeout ${ZEIT:-100} xvfb-run -a -s "-screen 0 1280x720x24" stdbuf -oL $GODOT --path . --audio-driver Dummy --disable-vsync $R --fixed-fps 60 --resolution 96x54 res://test/skript.tscn -- test/aufrufe.gd > $AUS/aufrufe$NAME.log 2>&1
grep "ORT\|Aufrufe\|ohne\|SCRIPT" $AUS/aufrufe$NAME.log
