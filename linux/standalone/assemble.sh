#!/usr/bin/env bash
#
# assemble.sh — stage the Linux portable (standalone) distribution.
#
# Usage: assemble.sh <core-source-dir> <build-dir> <qt-root> <output-dir>
#
# Layout produced (matches how Core locates its files relative to bin/):
#   gamemodmanager.sh        launcher (picks system Qt or the bundled Qt)
#   bin/gamemodmanager
#   plugins/*.so             game/tool plugins   (<app>/../plugins)
#   resources/               icons, icon packs   (<app>/../resources)
#   themes/                  themes              (<app>/../themes)
#   share/gamemodmanager/schemas/
#   lib/                     non-Qt shared libraries the app needs
#   qt/lib, qt/plugins       Qt 6 build used by CI, used only when the system
#                            Qt is missing or older (see the launcher)
#   qt/VERSION               version of the bundled Qt
#
# Why two Qt modes: a Qt app only loads the KDE/GNOME platform theme plugin
# (and therefore the user's real desktop theme and icons) from the SAME Qt it
# runs on. Bundled Qt can never load the distro's plasma-integration, so it
# falls back to Fusion. Qt is backwards compatible, so a binary built against
# Qt 6.8 runs on any newer system Qt 6 - the launcher prefers that.

set -euo pipefail

SRC="${1:?core source dir}"
BUILD="${2:?build dir}"
QT_ROOT="${3:?Qt root (contains lib/ and plugins/)}"
OUT="${4:?output dir}"

rm -rf "$OUT"
mkdir -p "$OUT"/{bin,plugins,lib,qt/lib,qt/plugins,share/gamemodmanager}

cp "$BUILD/gamemodmanager" "$OUT/bin/"
cp "$BUILD"/plugins/*.so "$OUT/plugins/" 2>/dev/null || true
[ -x "$BUILD/gmm_lootcli" ] && cp "$BUILD/gmm_lootcli" "$OUT/bin/" || true
# LD_PRELOAD intercept libraries are searched for next to the binary.
cp "$BUILD"/libgmm_*.so "$OUT/bin/" 2>/dev/null || true

# Data that Core resolves relative to the binary.
for d in resources themes; do
  [ -d "$SRC/$d" ] && cp -a "$SRC/$d" "$OUT/$d"
done
cp -a "$SRC/schemas" "$OUT/share/gamemodmanager/schemas"

# Qt plugins used by the bundled-Qt fallback.
for d in platforms platformthemes imageformats iconengines styles tls \
         xcbglintegrations platforminputcontexts multimedia; do
  [ -d "$QT_ROOT/plugins/$d" ] && cp -a "$QT_ROOT/plugins/$d" "$OUT/qt/plugins/"
done
basename "$(readlink -f "$QT_ROOT")" | grep -Eo '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1 > "$OUT/qt/VERSION" || true
[ -s "$OUT/qt/VERSION" ] || "$QT_ROOT/bin/qmake" -query QT_VERSION > "$OUT/qt/VERSION"

# Libraries that must come from the system (libc, GPU/driver, display server).
skip() {
  case "$1" in
    libc.so*|libstdc++.so*|libm.so*|libgcc_s.so*|ld-linux*|libdl.so*|libpthread.so*|\
    librt.so*|libresolv.so*|libutil.so*|libnss_*|libGLdispatch*|libGL.so*|libGLX*|\
    libEGL*|libOpenGL*|libgbm*|libdrm*|libvulkan*|libwayland-*|libX11.so*|libxcb.so*)
      return 0 ;;
  esac
  return 1
}

deps_of() { ldd "$1" 2>/dev/null | awk '/=> \// {print $3}'; }

# 1. Everything Qt-related (Qt libs, their transitive deps, the Qt plugins'
#    deps) goes to qt/lib - it is only needed in bundled-Qt mode.
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
{
  for bin in "$OUT/bin/gamemodmanager" "$OUT"/plugins/*.so; do [ -f "$bin" ] && deps_of "$bin"; done
  find "$OUT/qt/plugins" -name '*.so' | while read -r so; do deps_of "$so"; done
} | sort -u > "$tmp/all"

grep -E '/libQt6|/libicu|/libdouble-conversion|/libmd4c|/libb2|/libpcre2|/libharfbuzz|/libgraphite|/libfreetype|/libpng|/libglib|/libgthread|/libxkbcommon|/libxcb-|/libXau|/libXdmcp|/libfontconfig|/libpulse|/libasound|/libz\.|/libzstd' "$tmp/all" > "$tmp/qt" || true
grep -vxFf "$tmp/qt" "$tmp/all" > "$tmp/app" || true

# Qt libs resolved from QT_ROOT may not appear via ldd of plugins alone.
find "$QT_ROOT/lib" -maxdepth 1 \( -name 'libQt6*.so*' -o -name 'libicu*.so*' \) >> "$tmp/qt"
sort -u "$tmp/qt" -o "$tmp/qt"

while read -r lib; do
  skip "$(basename "$lib")" || cp -aL "$lib" "$OUT/qt/lib/"
done < "$tmp/qt"
while read -r lib; do
  skip "$(basename "$lib")" || cp -aL "$lib" "$OUT/lib/"
done < "$tmp/app"

# Launcher.
cat > "$OUT/gamemodmanager.sh" <<'LAUNCH'
#!/bin/bash
# Prefers the system Qt 6 (so the KDE/GNOME desktop theme and icons apply);
# falls back to the Qt bundled in qt/ when the system one is missing or older.
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
bundled="$(cat "$DIR/qt/VERSION" 2>/dev/null)"

sys_qt_version() {
  local core
  core="$(ldconfig -p 2>/dev/null | awk '/libQt6Core\.so\.6 /{print $NF; exit}')"
  [ -n "$core" ] || return 1
  local v
  v="$(basename "$(readlink -f "$core")" | grep -Eo '[0-9]+\.[0-9]+(\.[0-9]+)?$')"
  [ -n "$v" ] || return 1
  echo "$v"
}

use_system=0
if [ "${GMM_FORCE_BUNDLED_QT:-0}" != 1 ] && sv="$(sys_qt_version)"; then
  # Need the same or newer minor version, and the Multimedia module.
  if [ -n "$bundled" ] && [ "$(printf '%s\n%s\n' "$bundled" "$sv" | sort -V | head -1)" = "$bundled" ] \
     && ldconfig -p 2>/dev/null | grep -q 'libQt6Multimedia\.so\.6 '; then
    use_system=1
  fi
fi

export LD_LIBRARY_PATH="$DIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
if [ "$use_system" = 0 ]; then
  export LD_LIBRARY_PATH="$DIR/qt/lib:$LD_LIBRARY_PATH"
  export QT_PLUGIN_PATH="$DIR/qt/plugins"
fi
exec "$DIR/bin/gamemodmanager" "$@"
LAUNCH
chmod +x "$OUT/gamemodmanager.sh"

echo "Portable layout staged in $OUT"
du -sh "$OUT"/*/ 2>/dev/null
