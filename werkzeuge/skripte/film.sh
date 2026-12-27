#!/bin/bash
# Bilderfolge einer Bewegung: film.sh <szene>   (einstieg ausstieg klau zielen losgehen sprung satz wende schleichen tauchen gehsteig rede; WAFFE= und ART= wählen Waffe und Auto)
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
export SZENE=$1 AUS VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_RUNTIME_DIR=$AUS LP_NUM_THREADS=${LPT:-4} XDG_DATA_HOME=$AUS/daten_film_$1; mkdir -p "$XDG_DATA_HOME"
cd "$SPIEL"; timeout "${ZEIT:-90}" xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --path . --audio-driver Dummy --disable-vsync --fixed-fps 60 res://test/skript.tscn -- test/film.gd 2>&1 | grep -E "fertig|SCRIPT|Parse|at: .*gd:"
