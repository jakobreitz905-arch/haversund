#!/bin/bash
# Richtet einen neuen Linux-Rechner (zum Beispiel eine frische Cloud-Umgebung) zum Weiterbauen ein. Mehrfach aufrufbar.
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
set -e
V=4.8.stable;CL="$LAGER/lib/Clipper2"
# Bildausgabe ohne Bildschirm und ohne Grafikkarte (nur fuer Testbilder noetig), Uebersetzer fuer den Stadtbau
command -v xvfb-run >/dev/null && [ -f /usr/share/vulkan/icd.d/lvp_icd.json ] && command -v g++ >/dev/null || { apt-get update -q; apt-get install -y -q xvfb mesa-vulkan-drivers libvulkan1 g++ unzip git python3-pil python3-numpy; }
if [ ! -x "$GODOT" ]; then
  mkdir -p "$LAGER/godot"; cd "$LAGER/godot"; python3 -I "$WZ/hol.py"; unzip -oq godot.zip; ln -sf "$LAGER/godot/Godot_v4.8-stable_linux.x86_64" "$GODOT"
fi
if [ ! -f "$HOME/.local/share/godot/export_templates/$V/macos.zip" ]; then mkdir -p "$HOME/.local/share/godot/export_templates/$V"; cp "$LAGER/godot/templates/"* "$HOME/.local/share/godot/export_templates/$V/"; fi
if [ ! -d "$CL" ]; then mkdir -p "$LAGER/lib"; git clone -q https://github.com/AngusJohnson/Clipper2 "$CL"; git -C "$CL" checkout -q 4be4655694d7e15e76ac6bfe9024fa534eed3428; fi
cd "$LAGER/bau"; for t in engine offset rectclip triangulation; do [ -f clipper.$t.o ] || g++ -std=c++17 -O2 -march=native -I"$CL/CPP/Clipper2Lib/include" -c -o clipper.$t.o "$CL/CPP/Clipper2Lib/src/clipper.$t.cpp"; done
# Godot liest alle Texturen und Modelle einmal ein (beim ersten Mal einige Minuten)
"$GODOT" --headless --path "$SPIEL" --import 2>&1 | grep -E "ERROR|SCRIPT" | head -5 || true
echo "Fertig. Pruefen mit: $WZ/pruef.sh"
