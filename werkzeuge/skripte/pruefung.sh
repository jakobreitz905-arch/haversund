#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# pruefung.sh "<teile>" "<teile>" ...   je Angabe ein Lauf, hoechstens 3 gleichzeitig
S=$AUS;cd $SPIEL;i=0
for x in "$@"; do i=$((i+1)); (export XDG_DATA_HOME=$S/daten_pr$i; mkdir -p $XDG_DATA_HOME; timeout ${ZEIT:-100} $GODOT --headless --fixed-fps 60 --path . res://test/pruefung.tscn -- $x > $S/pr_$i.log 2>&1) & done; wait
for k in $(seq 1 $i); do grep -vE "^$|Godot Engine|cpu-note|leaked|at: cleanup|resources still|at: clear" $S/pr_$k.log | cut -c1-230 | head -${ZEILEN:-70}; done
