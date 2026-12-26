#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/umgebung.sh"
CL=$LAGER/lib/Clipper2/CPP/Clipper2Lib
cd $SPIEL/werkzeuge/stadtbau && g++ -std=c++17 ${1:--O2} -march=native -pthread -I$CL/include -o $LAGER/bau/stadt stadt.cpp $LAGER/bau/clipper.*.o 2>&1 | grep -E "error|undefined" | head -20
