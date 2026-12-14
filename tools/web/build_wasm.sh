#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMTerrain.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMTerrain/source/GMTerrain_gml/extensions/GMTerrain/source; O=/tmp/gmterrain_wasm; rm -rf $O; mkdir -p $O; cd $O
INC="-I$S/third_party -I$S/third_party/miniz -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/src/include -I$S/code_gen"
F="-O2 -DNDEBUG -msimd128 -ffp-contract=off -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections"
emcc -std=gnu99 $F -w $INC -c $S/third_party/gmterrain_miniz.c -o miniz.o
export INC F
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -fno-rtti -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMTerrainInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMTerrain.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS,_gmt_fetched -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMTerrain.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmterrain_wasm/GMTerrain.wasm _work/web/
python tools/web/make_web.py _work/web/GMTerrain.wasm
python tools/web/make_web.py --yy
