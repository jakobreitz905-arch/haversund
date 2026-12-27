#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# Uebersetzt alle Skripte und zeigt Fehler mit Datei und Zeile
cd $SPIEL; G=$GODOT; timeout 100 $G --headless --import --path . 2>&1 | grep -E -A1 "SCRIPT ERROR|Parse Error|^ERROR" | grep -vE "^--|Failed to compile depended|\(res://skripte/[a-z]*.gd:0\)|Failed to load script" | cut -c1-240 | head -${1:-40}
# Testskripte gehoeren nicht zum Spiel und werden einzeln geprueft
ls test/*.gd | xargs -P 3 -I{} sh -c 'timeout 60 '$G' --headless --path . --check-only -s res://{} 2>&1 | grep -A1 "Parse Error" | grep -v "^--" | cut -c1-240'
python3 werkzeuge/skripte/sonst.py
echo "geprueft"
