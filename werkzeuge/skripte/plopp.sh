#!/bin/bash
# Wie viel ploppt beim Gehen auf? plopp.sh <name>   (Umgebung: ORT="x,z,grad,stunde;...", STUFE, SCHRITT, ZEIT, G=1280x720)
. "$(dirname "$0")/umgebung.sh"; cd $SPIEL;N=${1:-plopp}
export VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-/usr/share/vulkan/icd.d/lvp_icd.json} LP_NUM_THREADS=${LPT:-4} XDG_DATA_HOME=$AUS/daten_$N XDG_RUNTIME_DIR=$AUS ZIEL=$AUS/$N
timeout ${ZEIT:-100} xvfb-run -a -s "-screen 0 1920x1080x24" stdbuf -oL $GODOT --path . --audio-driver Dummy --disable-vsync --fixed-fps 60 --resolution ${G:-1280x720} res://test/skript.tscn -- test/plopp.gd > $AUS/$N.log 2>&1
grep "PLOPP\|SCRIPT" $AUS/$N.log
