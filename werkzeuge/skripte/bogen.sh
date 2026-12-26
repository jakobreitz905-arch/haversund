#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# bogen.sh <name> <angaben fuer den Bot, z.B. ab=0 bis=1 bilder=8>   Bilderbogen einer Mission: scratchpad/bf_<name>_*.jpg
L=$AUS;N=$1;shift;rm -f $L/bf_${N}_*.jpg
export XDG_DATA_HOME=$L/daten_bogen_$N VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_RUNTIME_DIR=$L LP_NUM_THREADS=${LPT:-2} STUMM3D=1 BOTNAME=$N; mkdir -p $XDG_DATA_HOME/godot/app_userdata
[ -d $XDG_DATA_HOME/godot/app_userdata/Haversund ] || cp -r $HOME/.local/share/godot/app_userdata/Haversund $XDG_DATA_HOME/godot/app_userdata/ 2>/dev/null
cd $SPIEL; rm -f $XDG_DATA_HOME/godot/app_userdata/*/spielstand.json; timeout ${ZEIT:-100} xvfb-run -a -s "-screen 0 1280x720x24" stdbuf -oL $GODOT --path . --audio-driver Dummy --disable-vsync --fixed-fps 60 --resolution ${GR:-960x540} res://test/bot.tscn -- "$@" > $L/bogen_$N.log 2>&1
grep -E "^Bild|SCRIPT|ENDE|geschafft" $L/bogen_$N.log | cut -c1-170 | awk "{c[\$0]++; if(c[\$0]<=1)print}" | tail -${LETZTE:-40}
