#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# foto.sh ziel.png breite hoehe stunde nass wolken  x y z gier neig fov [weitere Ansichten]
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_RUNTIME_DIR=$AUS LP_NUM_THREADS=${LPT:-4}
LOG=${1%.png}.log
cd $SPIEL && timeout ${ZEIT:-75} xvfb-run -a -s "-screen 0 1920x1080x24" stdbuf -oL $GODOT --path . --rendering-method ${RM:-forward_plus} --audio-driver Dummy --disable-vsync res://test/foto.tscn -- "$@" > $LOG 2>&1
grep -vE "^$|Godot Engine|Vulkan|leaked|WARNING: .*resources|at: cleanup|XDG|PagedAlloc|OBJ|godot-cpu-note" $LOG | head -${ZEILEN:-30}
