#!/bin/sh
# Install in the current Sailfish user's home. Run from an extracted release.
set -eu
cd "$(dirname "$0")"
fail() { echo "$*" >&2; exit 1; }
case "${1:-}" in
    ""|--check) ;;
    *) fail "Usage: sh install.sh [--check]" ;;
esac
case "$HOME" in
    *[!A-Za-z0-9_./-]*|/|"") fail 'Use a normal absolute Sailfish home directory without spaces.' ;;
    /*) ;;
    *) fail 'HOME must be absolute.' ;;
esac
base=$HOME/games/settlers2
game=$base/S2
apps=$HOME/.local/share/applications
port=$base/port
launcher=settlers2-sailfish.desktop

for file in build/dosbox build/settlers2-sailfish.png "launcher/$launcher" prepare-s2.sh dosbox.env s2.conf build/resources/mapping/MAIN.TXT; do
    test -s "$file" || fail "Missing $file. Extract the aarch64 release archive or build it first."
done
for side in left right; do
    for layer in base view touch touch-pressed touch-active; do
        file=build/overlay/$side-$layer.bmp
        test -s "$file" || fail "Incomplete release. Missing $file."
    done
done
for file in S2.EXE DOS4GW.EXE DATA/RESOURCE.DAT SETTLERS2.ins SETTLERS2.gog DRIVERS/MDI.INI SAVE/MISSION.DAT; do
    test -s "$game/$file" || fail "Missing $game/$file. Copy the full installed GOG folder. Check case and extra S2 subfolders."
done
test -d "$game/GFX" || fail "Missing $game/GFX"
test -w "$game" || fail "The game directory must be writable."
if [ -d "$game/SAVE" ]; then
    test -w "$game/SAVE" || fail "Make $game/SAVE writable first."
fi
sh prepare-s2.sh "$game" --check
if [ -e "$port" ] && [ ! -f "$port/.settlers2-sailfish" ]; then
    fail "Unrecognised $port. Move it aside before installing."
fi
if [ -f "$port/dosbox.env" ]; then
    grep -Fxq "$(grep '^DOSBOX_TOUCH_BUTTONS=' dosbox.env)" "$port/dosbox.env" ||
        fail "Custom button layout found. Back it up and restore the release layout first."
fi
echo "Found game and port files."
if [ "${1:-}" = --check ]; then exit 0; fi

mkdir -p "$apps"
stage=$(mktemp -d "$base/.install.XXXXXX")
for file in dosbox.env s2.conf; do
    if [ -f "$port/$file" ]; then
        cp "$port/$file" "$stage/"
    else
        sed "s|@HOME@|$HOME|g" "$file" > "$stage/$file"
    fi
done
# Migrate only a byte-for-byte match for the original 0.1.0 template.
# Preserve any user edits, including a deliberate choice of CPU speed.
if [ -f "$port/s2.conf" ]; then
    sed -e "s|@HOME@|$HOME|g" -e 's/^cpu_cycles_protected = 40000$/cpu_cycles_protected = 20000/' s2.conf > "$stage/legacy.conf"
    if cmp -s "$port/s2.conf" "$stage/legacy.conf"; then
        sed "s|@HOME@|$HOME|g" s2.conf > "$stage/s2.conf"
    fi
    rm -f "$stage/legacy.conf"
fi
cp build/dosbox "$stage/dosbox-touch"
chmod 755 "$stage/dosbox-touch"
cp build/settlers2-sailfish.png "$stage/"
cp -R build/overlay build/resources "$stage/"
sed "s|@HOME@|$HOME|g" "launcher/$launcher" > "$stage/$launcher"
touch "$stage/.settlers2-sailfish"
sh prepare-s2.sh "$game"
if [ -d "$port" ]; then
    previous=$(mktemp -d "$base/previous.XXXXXX")
    mv "$port" "$previous/port"
    echo "Previous port saved in $previous/port"
fi
if ! mv "$stage" "$port"; then
    if [ -n "${previous:-}" ]; then mv "$previous/port" "$port"; fi
    fail 'Could not activate the new port.'
fi
mv "$port/$launcher" "$apps/$launcher"
echo "Installed. Lock Sailfish to portrait and launch Settlers II with the camera on the left."
