#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# portraet.sh <name> <stunde> <Modell:Bewegung:Zeitpunkt[:Drehung]> ...   Nahaufnahme von Gesichtern -> /tmp/haversund/po_<name>.png   (BLICK Hoehe, FOV, ABST Abstand)
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_RUNTIME_DIR=$AUS LP_NUM_THREADS=${LPT:-2} BLICK=${BLICK:-1.60} FOV=${FOV:-12} ABST=${ABST:-.44}
n=$1; h=$2; shift 2; cd $SPIEL && timeout ${ZEIT:-90} xvfb-run -a -s "-screen 0 1920x1080x24" $GODOT --path . --audio-driver Dummy --disable-vsync --resolution ${GR:-1760x640} res://test/figuren.tscn -- $AUS/po_$n.png ${B:-1760} ${H:-640} $h "$@" 2>&1 | grep -E "ERROR|gespeichert" | head -5
