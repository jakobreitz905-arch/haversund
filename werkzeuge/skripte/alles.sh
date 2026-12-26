#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# Stadt neu bauen und in Godot einlesen (alles parallel)
$WZ/bauen.sh ${1:--O2}
$LAGER/bau/stadt $LAGER/bau 2>&1 | grep -iE "fehl|Teile|error" ; cp $LAGER/bau/stadt.json $SPIEL/stadt/
cd $SPIEL; G=$GODOT; L=$AUS
for a in licht vorlagen teile0/2 teile1/2; do n=${a//\//_}; (timeout 60 $G --headless --path . -s werkzeuge/einlesen.gd -- $LAGER/bau $a > $L/e_$n.log 2>&1) & done; wait
grep -hE "fertig|SCRIPT|^ERROR" $L/e_licht.log $L/e_vorlagen.log $L/e_teile0_2.log $L/e_teile1_2.log | grep -vE "leaked|still in use|Pages in use"
