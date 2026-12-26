#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# bots.sh "<name> <angaben>" "<name> <angaben>" ...  mehrere Durchlaeufe gleichzeitig (hoechstens 3), danach je die letzten Zeilen
L=$AUS
for x in "$@"; do set -- $x; n=$1; shift; ($WZ/bot.sh $n "$@" > /dev/null 2>&1) & N="$N $n"; done; wait
for n in $N; do echo "######## $n"; grep -vE "^$|Godot Engine|cpu-note|leaked|at: cleanup|Hauptmenue|Spiel laeuft|Auftrag [0-9] geschafft .* in 0 s" $L/bot_$n.log | cut -c1-210 | awk '{c[$0]++; if(c[$0]<=2)print}' | tail -${LETZTE:-22}; done
