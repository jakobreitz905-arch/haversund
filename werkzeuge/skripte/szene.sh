#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# szene.sh <testszene> <logname> <args...>   startet eine Testszene mit Bildausgabe, wartet auf "Bild 0" / Fehler
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_RUNTIME_DIR=$AUS LP_NUM_THREADS=${LPT:-4}
L=$AUS;S=$1;N=$2;shift 2;rm -f $L/$N.log;touch $L/$N.log
(cd $SPIEL && timeout ${ZEIT:-100} xvfb-run -a -s "-screen 0 1920x1080x24" stdbuf -oL $GODOT --path . --rendering-method ${RM:-forward_plus} --audio-driver Dummy --disable-vsync res://test/$S.tscn -- "$@" > $L/$N.log 2>&1 &)
for i in $(seq 1 ${WARTE:-80}); do sleep 1; grep -q "${ENDE:-Bild 0}" $L/$N.log && break; grep -qE "SCRIPT ERROR|SHADER ERROR|Parse Error" $L/$N.log && { sleep 2; break; }; done
grep -vE "^$|Godot Engine|Vulkan 1|leaked|WARNING|at: cleanup|godot-cpu-note" $L/$N.log | cut -c1-230 | head -${ZEILEN:-24}; echo "($i s)"
