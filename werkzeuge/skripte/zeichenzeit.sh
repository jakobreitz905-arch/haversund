#!/bin/bash
# Zeichenzeit je Bild an mehreren Orten vergleichen: zeichenzeit.sh   (Umgebung: ZEIT, ORTE, STUFE=0..3, RM=mobile, NAME fuer gleichzeitige Laeufe)
. "$(dirname "$0")/umgebung.sh"; cd $SPIEL
export VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-/usr/share/vulkan/icd.d/lvp_icd.json} LP_NUM_THREADS=${LPT:-4} XDG_DATA_HOME=$AUS/daten_zeichenzeit$NAME XDG_RUNTIME_DIR=$AUS
[ -n "$RM" ] && R="--rendering-method $RM"
timeout ${ZEIT:-100} xvfb-run -a -s "-screen 0 1280x720x24" stdbuf -oL $GODOT --path . --audio-driver Dummy --disable-vsync $R --resolution 640x360 res://test/skript.tscn -- test/zeichenzeit.gd > $AUS/zeichenzeit$NAME.log 2>&1
grep "je Bild\|SCRIPT\|ERROR" $AUS/zeichenzeit$NAME.log
