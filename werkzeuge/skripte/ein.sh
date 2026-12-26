#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# nur in Godot einlesen (alles parallel)
cp $LAGER/bau/stadt.json $SPIEL/stadt/
cd $SPIEL; G=$GODOT; L=$AUS
timeout 60 $G --headless --path . -s werkzeuge/einlesen.gd -- $LAGER/bau material > $L/e_material.log 2>&1   # zuerst: die anderen Schritte laden diese Dateien
for a in licht vorlagen teile0/2 teile1/2; do n=${a//\//_}; (timeout 60 $G --headless --path . -s werkzeuge/einlesen.gd -- $LAGER/bau $a > $L/e_$n.log 2>&1) & done; wait
grep -hE "fertig|SCRIPT|^ERROR" $L/e_material.log $L/e_licht.log $L/e_vorlagen.log $L/e_teile0_2.log $L/e_teile1_2.log | grep -vE "leaked|still in use|Pages in use"
