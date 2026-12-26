#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
# Prueft die Startwache im fertigen Paket: Start abbrechen (wie ein Absturz), danach muss das Spiel selbst umschalten
S=$AUS;D=$S/daten_wache;U=$D/godot/app_userdata/Haversund;export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_RUNTIME_DIR=$S XDG_DATA_HOME=$D DISPLAY=:71 LP_NUM_THREADS=4
mkdir -p $D; cp -rn $S/daten_paket/. $D/ 2>/dev/null; rm -f $U/einstellungen.cfg $U/startwache.cfg $S/w_*.png $S/wache.log
Xvfb :71 -noreset -screen 0 640x360x24 >/dev/null 2>&1 & X=$!; sleep 1; cd $LAGER/aus/linux
./Haversund.x86_64 --audio-driver Dummy --resolution 640x360 > $S/wache.log 2>&1 & P=$!; sleep ${1:-6}; import -window root $S/w_0.png; echo "vor dem Abbruch: $(grep offen $U/startwache.cfg)"; kill -9 $P; wait $P 2>/dev/null
echo "nach dem Abbruch: $(tr '\n' ' ' < $U/startwache.cfg)"
./Haversund.x86_64 --audio-driver Dummy --resolution 640x360 >> $S/wache.log 2>&1 &
for i in $(seq 1 ${2:-60}); do sleep 1; if grep -q "offen=false" $U/startwache.cfg && [ $i -gt 12 ]; then break; fi; if [ $i = 30 ]; then import -window root $S/w_1.png; fi; done
echo "$i s, Wache: $(tr '\n' ' ' < $U/startwache.cfg)"; grep "mobil\|vulkan" $U/einstellungen.cfg | tr '\n' ' '; echo; pgrep -af aus/linux/Haversund | cut -c1-200; pgrep -af "Haversund.x86_64" | cut -c1-200
import -window root $S/w_2.png; pkill -x Haversund.x86_6; sleep 1; kill $X; grep -v "^$" $S/wache.log | grep "Godot\|Vulkan\|ERROR\|SCRIPT" | head -8 | cut -c1-160
