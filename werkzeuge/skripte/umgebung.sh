# Gemeinsame Pfade aller Hilfsskripte. Wer andere Ordner nutzt, setzt die Variablen vorher selbst (export LAGER=...).
WZ="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -f "$HOME/.haversund" ] && . "$HOME/.haversund"   # eigene Einstellungen dieses Rechners
export WZ SPIEL="${SPIEL:-$(cd "$WZ/../.." && pwd)}"
export LAGER="${LAGER:-/home/user/lager}"           # Godot, Clipper2, Zwischenergebnisse des Stadtbaus (nicht im Projekt)
export AUS="${AUS:-${TMPDIR:-/tmp}/haversund}"      # Protokolle und Testbilder
export GODOT="${GODOT:-$LAGER/godot/godot}"
mkdir -p "$AUS" "$LAGER/bau"
