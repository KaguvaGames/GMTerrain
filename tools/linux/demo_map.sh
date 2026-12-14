#!/bin/bash
# From the laptop: makes the demo's island on the Ubuntu VM and fetches it
set -e
cd "$(dirname "$0")/../.."
tar cf - tests source/GMTerrain_gml/extensions/GMTerrain/source/src source/GMTerrain_gml/extensions/GMTerrain/source/third_party | ssh ubuntuvm 'mkdir -p ~/Github/GMTerrain && cd ~/Github/GMTerrain && tar xf - 2>/dev/null
S=source/GMTerrain_gml/extensions/GMTerrain/source; O=/tmp/gmterrain_map; mkdir -p $O
I="-I$S/src/core -I$S/src/include -I$S/third_party -I$S/third_party/miniz"
clang -O2 -w $I -c $S/third_party/gmterrain_miniz.c -o $O/miniz.o
clang++ -O2 -std=c++17 -ffp-contract=off $I tests/make_demo_map.cpp $S/src/core/*.cpp $O/miniz.o -o $O/make -lpthread -ldl
$O/make $O/island.gmterrain; ls -la $O/island.gmterrain' 2>&1 | grep -v '^\*\*'
mkdir -p source/GMTerrain_gml/datafiles
scp -q ubuntuvm:/tmp/gmterrain_map/island.gmterrain source/GMTerrain_gml/datafiles/
