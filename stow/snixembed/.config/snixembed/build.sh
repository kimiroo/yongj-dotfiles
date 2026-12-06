#!/bin/sh
# Build and install snixembed (XEmbed tray -> StatusNotifierItem bridge) into ~/.local/bin.
# Needed so XEmbed tray icons (Wine apps like KakaoTalk, older X11 apps) show up in Waybar's tray.
# Build deps (Fedora): sudo dnf install vala gtk3-devel libdbusmenu-gtk3-devel make git
set -eu
VERSION="${SNIXEMBED_VERSION:-0.3.3}"
SRC="${XDG_DATA_HOME:-$HOME/.local/share}/src/snixembed"
PREFIX="$HOME/.local"

for c in valac make git pkg-config; do
    command -v "$c" >/dev/null || { echo "missing: $c (see build deps above)" >&2; exit 1; }
done
for p in gtk+-3.0 dbusmenu-gtk3-0.4; do
    pkg-config --exists "$p" || { echo "missing dev package for: $p" >&2; exit 1; }
done

if [ -d "$SRC/.git" ]; then
    git -C "$SRC" fetch --tags --quiet
else
    mkdir -p "$(dirname "$SRC")"
    git clone --quiet https://git.sr.ht/~steef/snixembed "$SRC"
fi
git -C "$SRC" checkout --quiet "$VERSION"
make -C "$SRC" clean >/dev/null 2>&1 || true
make -C "$SRC"
make -C "$SRC" install PREFIX="$PREFIX"
echo "installed: $PREFIX/bin/snixembed ($VERSION)"
