#!/bin/bash
# Packt eine fertige Mac-Zip dichter, ohne den Inhalt zu aendern (dauert 2 bis 3 Minuten): packen.sh <eingang.zip> <ziel.zip>
set -e
E="$(realpath "$1")";Z="$(realpath -m "$2")";T="$(mktemp -d)";trap 'rm -rf "$T"' EXIT
cd "$T"&&mkdir a b&&cd a&&unzip -qo "$E"&&P=Haversund.app/Contents/Resources/Haversund.pck
rm -f "$Z"&&7z a -tzip -mm=Deflate -mx=9 -mfb=258 -mpass=3 "$Z" "$P" >/dev/null
zip -q -r -9 -y -X "$Z" Haversund.app LIESMICH.txt LIZENZEN.txt -x "$P"
cd ../b&&unzip -qo "$Z"&&diff -r . ../a&&echo "Inhalt identisch, $(( $(stat -c %s "$Z")/1048576 )) MB"
