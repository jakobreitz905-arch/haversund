#!/bin/bash
# Projekt als Zip sichern: sicherung.sh <ziel.zip>   Inhalt: fertiger Stand (ohne Zwischenspeicher) und der Git-Verlauf aller Quelltexte.
# Der volle Verlauf mit allen frueheren Stadtdaten ist ueber 1 GB gross und bleibt im Original-Repository.
. "$(dirname "$0")/umgebung.sh"; set -e
Z=$(realpath -m "${1:?Ziel fehlt}"); T=$(mktemp -d "$AUS/sicherung.XXXX"); cd "$SPIEL"
[ -z "$(git status --porcelain)" ] || echo "Hinweis: nicht gesicherte Aenderungen fehlen im Zip"
mkdir "$T/Haversund-Projekt"; git archive HEAD | tar -x -C "$T/Haversund-Projekt"
git clone -q --shared . "$T/v"; cd "$T/v"
FILTER_BRANCH_SQUELCH_WARNING=1 git filter-branch -f --prune-empty --index-filter 'git ls-files | grep -vE "\.(gd|gdshader|gdshaderinc|h|inc|cpp|py|sh|md|txt|cfg|godot|html|js|json|tscn|gitignore|gitattributes)$" | git update-index --force-remove --stdin' HEAD > /dev/null
git bundle create -q "$T/Haversund-Projekt/verlauf.bundle" HEAD $(git branch --show-current)
printf 'verlauf.bundle enthaelt den Git-Verlauf aller Quelltexte (ohne Bilder und Stadtdaten).\nAnsehen: git clone verlauf.bundle verlauf && cd verlauf && git log\nProjekt oeffnen: siehe docs/TECHNIK.md, Abschnitt "Auf dem Mac am Projekt arbeiten"\n' > "$T/Haversund-Projekt/SICHERUNG.txt"
cd "$T"; rm -f "$Z"; zip -q -1 -r "$Z" Haversund-Projekt; rm -rf "$T"; ls -la "$Z" | awk '{printf "%.0f MB %s\n",$5/1e6,$9}'
