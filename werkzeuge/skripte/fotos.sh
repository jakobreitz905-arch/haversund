#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# fotos.sh name breite hoehe wolken  (x y z gier neig fov stunde nass)...   -> scratchpad/name_0.png ...
L=$AUS;N=$1;B=$2;H=$3;W=$4;shift 4;rm -f $L/${N}_*.png $L/$N.log
A=$(( $# / 8 ));(ZEIT=${ZEIT:-170} $WZ/foto.sh $L/$N.png $B $H 18 0.5 $W "$@" >/dev/null &)
for i in $(seq 1 ${WARTE:-85}); do sleep 1; grep -q "Bild $((A-1)) " $L/$N.log 2>/dev/null && break; grep -qE "SCRIPT ERROR|SHADER ERROR" $L/$N.log 2>/dev/null && { sleep 2; break; }; done
grep -vE "^$|Godot Engine|Vulkan 1|leaked|WARNING|at: cleanup|godot-cpu-note" $L/$N.log | cut -c1-230 | head -${ZEILEN:-24}; echo "($i s)"
