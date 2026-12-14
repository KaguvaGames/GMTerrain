#!/bin/bash
# Builds the GMTerrain demo app for the iOS simulator, without signing: proves that Igor, Xcode and the xcframework fit.
#     [AUTOTEST=1] bash tools/mac/tr_ios_build.sh [work folder]
# AUTOTEST=1 makes the app that tests itself; tools/mac/tr_ios_sim.sh runs it.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmterrain_ios}"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"

echo "== xcframework"
EXT="$ROOT/source/GMTerrain_gml/extensions/GMTerrain/source"
perl "$ROOT/tools/mac/patch_ios_min.pl" || exit 1   # extgen's files stay on the Mac as it wrote them, so this has to happen here
rm -rf "$EXT/out/_xcbuild_ios" "$EXT/out/build/ios-xcframework-native-release"   # stale sub-builds keep old settings
(cd "$EXT" && cmake --preset ios-xcframework-native-release > "$OUT/cmake.log" 2>&1 \
    && cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework >> "$OUT/cmake.log" 2>&1) \
    || { echo "XCFRAMEWORK BUILD FAILED"; grep -E "error" "$OUT/cmake.log" | head -20; exit 1; }
grep -E "warning:" "$OUT/cmake.log" | grep -v "has no symbols" | sort -u | head -10

echo "== igor ($(basename "$RT"))"
# build a copy of the project, never the repo folder (Igor writes beside it)
cp -R "$ROOT/source/GMTerrain_gml/." "$WORK/proj/"
rm -rf "$WORK/proj/extensions/GMTerrain/source/out"
[ -n "${AUTOTEST:-}" ] && sed -i '' 's/DEMO_AUTOTEST false/DEMO_AUTOTEST true/' "$WORK/proj/scripts/scr_tr_demo/scr_tr_demo.gml"
(cd "$WORK" && "$IGOR" -j=8 "--project=$WORK/proj/GMTerrain.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMTerrain.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMTerrain"
[ -d "$XP/GMTerrain.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
# Igor leaves Fw/ empty when it runs on the Mac itself (the IDE unzips the framework when it builds remotely)
unzip -q -o "$WORK/proj/extensions/GMTerrain/iOSSourceFromMac/GMTerrain.zip" -d "$XP/Fw"

echo "== xcodebuild (simulator, no signing)"
# Xcode 27 builds the simulator from iOS 15; the game's own minimum (options_ios) is 15.0 too
(cd "$XP" && xcodebuild -project GMTerrain.xcodeproj -scheme GMTerrain -configuration Release -sdk iphonesimulator \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 build > "$OUT/xcodebuild.log" 2>&1)
APP="$WORK/dd/Build/Products/Release-iphonesimulator/GMTerrain.app"
if ! grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log"; then
    echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols|referenced from" "$OUT/xcodebuild.log" | sort -u | head -30; exit 1
fi
echo "build ok"

echo "app: $APP"
lipo -info "$APP/GMTerrain"
echo "GMTerrain functions in the app: $(nm "$APP/GMTerrain" 2>/dev/null | grep -c "T ___EXT_NATIVE__terrain")"
echo "output: $OUT"
