#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# Stadt neu bauen und in Godot einlesen
$WZ/bauen.sh ${1:--O2}
$LAGER/bau/stadt $LAGER/bau 2>&1 | grep -iE "fehl|Teile|error"
$WZ/ein.sh
cd $SPIEL; for t in kasten_ergaenzen stufen navi_bauen umwege; do timeout 200 $GODOT --headless --path . res://test/skript.tscn -- werkzeuge/$t.gd 2>&1 | grep -aE "Kaesten|Stufen|Polygone|Umwege|SCRIPT"; done
