#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMTerrain.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMTerrain/source/GMTerrain_gml/extensions/GMTerrain
ssh macmini "cd ~/Github && tar cf - GMTerrain/docs GMTerrain/source/GMTerrain_gml/scripts/GMTerrain_API GMTerrain/source/GMTerrain_gml/scripts/ExtensionCore_api \
  $E/GMTerrain.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMTerrain_native.h \
  \$(ls -d $E/libGMTerrain.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
