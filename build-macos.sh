#!/usr/bin/env bash
# Builds the client on macOS and copies in the Tibia 7.60 files.
#
# usage: ./build-macos.sh <dir with Tibia.dat and Tibia.spr from a 7.60 client>
#
# Needs Homebrew and XQuartz (the client draws through X11: brew install --cask xquartz).
# Tibia.dat and Tibia.spr are CipSoft's files and are not in this repository; bring your own.
set -euo pipefail

VERSION=760
DAT_SIGNATURE=439d5a33
SPR_SIGNATURE=439852be

assets=${1:?usage: $0 <dir with Tibia.dat and Tibia.spr>}
here=$(cd "$(dirname "$0")" && pwd)

signature() { xxd -l4 -e "$1" | awk '{print $2}'; }

for f in Tibia.dat Tibia.spr; do
	[ -f "$assets/$f" ] || { echo "missing $assets/$f" >&2; exit 1; }
done
if [ "$(signature "$assets/Tibia.dat")" != $DAT_SIGNATURE ] || [ "$(signature "$assets/Tibia.spr")" != $SPR_SIGNATURE ]; then
	echo "warning: these files are not the 7.60 ones (dat $DAT_SIGNATURE, spr $SPR_SIGNATURE); items may look wrong" >&2
fi
[ -d /opt/X11 ] || { echo "XQuartz is missing: brew install --cask xquartz, then log out and in" >&2; exit 1; }

brew install --quiet cmake boost physfs glew luajit libvorbis libogg openssl@3

opt="$(brew --prefix)/opt"
cmake -S "$here" -B "$here/build" -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
	-DLUAJIT=ON -DCRASH_HANDLER=OFF \
	-DCMAKE_PREFIX_PATH="$opt/luajit;$opt/physfs;$opt/glew;$opt/boost;$opt/libvorbis;$opt/libogg;$opt/openssl@3" \
	-DCMAKE_CXX_FLAGS="-I$opt/glew/include -I$opt/libogg/include" >/dev/null
cmake --build "$here/build" -j"$(sysctl -n hw.ncpu)"
cp "$here/build/otclient" "$here/otclient"

mkdir -p "$here/data/things/$VERSION"
cp "$assets/Tibia.dat" "$assets/Tibia.spr" "$here/data/things/$VERSION/"

echo "ready: cd \"$here\" && ./otclient"
