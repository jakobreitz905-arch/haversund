#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# Stadt neu bauen und in Godot einlesen
$WZ/bauen.sh ${1:--O2}
$LAGER/bau/stadt $LAGER/bau 2>&1 | grep -iE "fehl|Teile|error"
exec $WZ/ein.sh
