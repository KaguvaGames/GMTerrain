#!/bin/bash
# From the laptop: copies the sources to the Ubuntu VM and runs the core test there
cd "$(dirname "$0")/../.."
tar cf - tests source/GMTerrain_gml/extensions/GMTerrain/source/src source/GMTerrain_gml/extensions/GMTerrain/source/third_party | ssh ubuntuvm 'mkdir -p ~/Github/GMTerrain && cd ~/Github/GMTerrain && tar xf - 2>/dev/null; '"$*"' bash tests/build_core_test.sh' 2>&1 | grep -v '^\*\*'
