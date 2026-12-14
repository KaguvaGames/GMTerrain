#!/bin/bash
# Builds and runs tests/core_test.cpp with clang++ or g++ (Linux, macOS); compiles only what changed.
# Extra flags: OUT=/tmp/gmt_san FLAGS="-fsanitize=address,undefined" bash tests/build_core_test.sh
set -e
cd "$(dirname "$0")/.."
S=source/GMTerrain_gml/extensions/GMTerrain/source
OUT=${OUT:-/tmp/gmterrain_core_test}
mkdir -p "$OUT"
CXX=${CXX:-clang++}
CC=${CC:-clang}
I="-I$S/src/core -I$S/src/include -I$S/third_party -I$S/third_party/miniz"
for f in $S/third_party/gmterrain_miniz.c $S/src/core/*.cpp tests/core_test.cpp; do
  o="$OUT/$(basename "$f").o"
  if [ ! -e "$o" ] || [ -n "$(find "$f" $S/src/core/*.h -newer "$o" | head -1)" ]; then
    echo "compiling $(basename "$f")"
    if [ "${f##*.}" = c ]; then $CC -O2 $FLAGS $I -c "$f" -o "$o"
    else $CXX -std=c++17 -O2 -ffp-contract=off -Wall -Wextra -Wshadow $FLAGS $I -c "$f" -o "$o"; fi
  fi
done
$CXX $FLAGS "$OUT"/*.o -o "$OUT/core_test" -lpthread $LIBS
"$OUT/core_test" "$OUT"
