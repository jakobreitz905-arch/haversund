#!/bin/bash
# Baut die Mac-App und legt sie mit Anleitung und Lizenzen in eine Zip-Datei: ausgabe.sh [ziel.zip]
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
Z="${1:-$AUS/Haversund-Mac.zip}";T="$LAGER/aus/mac";rm -rf "$T";mkdir -p "$T";cd "$SPIEL"
timeout 170 "$GODOT" --headless --path . --export-release "macOS" "$T/Haversund.zip" 2>&1 | grep -E "ERROR|SCRIPT" | grep -vE "leaked|still in use" | head -5
cp LIESMICH.txt LIZENZEN.txt "$T/"
# an die fertige Zip anhaengen: so bleiben Signatur und Ausfuehrungsrechte der App unveraendert
cd "$T"&&zip -q Haversund.zip LIESMICH.txt LIZENZEN.txt&&mv Haversund.zip "$Z"&&ls -la "$Z"&&unzip -l "$Z"|grep -vE "/$"|awk '{print $1,$4,$5}'|tail -14
