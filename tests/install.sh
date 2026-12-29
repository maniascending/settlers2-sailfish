#!/bin/sh
# Use a private tree with fake game files. Never read or modify a player's data.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d /tmp/settlers2-test.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
export HOME=$tmp/player
game=$HOME/games/settlers2/S2
port=$HOME/games/settlers2/port
pkg=$tmp/package
app=$HOME/.local/share/applications/settlers2-sailfish.desktop
mkdir -p "$pkg/launcher" "$pkg/build/overlay" "$pkg/build/resources/mapping"
cp install.sh prepare-s2.sh dosbox.env s2.conf "$pkg/"
cp launcher/*.desktop "$pkg/launcher/"
cd "$pkg"
for file in dosbox settlers2-sailfish.png resources/mapping/MAIN.TXT; do echo fixture > "build/$file"; done
for side in left right; do
    for layer in base view touch touch-pressed touch-active; do
        echo fixture > "build/overlay/$side-$layer.bmp"
    done
done
reject() {
    if sh install.sh > "$tmp/error" 2>&1; then echo "Unexpected success for $1"; exit 1; fi
    grep -F "$1" "$tmp/error"
}
reject S2.EXE
test ! -e "$app"
mkdir -p "$game"/DATA "$game"/GFX "$game"/DRIVERS "$game"/SAVE
for file in S2.EXE DOS4GW.EXE DATA/RESOURCE.DAT SETTLERS2.ins SAVE/SLOT.SAV; do
    echo original > "$game/$file"
done
printf 'DEVICE Roland\r\nDRIVER MT32MPU.MDI\r\nIO_ADDR 330h\r\n' > "$game/DRIVERS/MDI.INI"
cp "$game/DRIVERS/MDI.INI" "$tmp/original"
reject SETTLERS2.gog
echo original > "$game/SETTLERS2.gog"
reject SAVE/MISSION.DAT
echo original > "$game/SAVE/MISSION.DAT"
reject OPL3.MDI
echo original > "$game/DRIVERS/OPL3.MDI"
sh install.sh --check
test ! -e "$port"
cmp "$game/DRIVERS/MDI.INI" "$tmp/original"
sh install.sh
test -x "$port/dosbox-touch"
grep -Fx "Exec=$port/dosbox-touch -conf $port/s2.conf" "$app"
grep -Fx "DOSBOX_PAD_OVERLAY=$port/overlay" "$port/dosbox.env"
grep -Fx "mount c $game" "$port/s2.conf"
grep -F OPL3.MDI "$game/DRIVERS/MDI.INI"
cmp "$game/DRIVERS/MDI.INI.mt32" "$tmp/original"
grep -Fx 'cpu_cycles_protected = 40000' "$port/s2.conf"
sed 's/^cpu_cycles_protected = 40000$/cpu_cycles_protected = 20000/' "$port/s2.conf" > "$tmp/old"
cp "$tmp/old" "$port/s2.conf"
sh install.sh
grep -Fx 'cpu_cycles_protected = 40000' "$port/s2.conf"
cmp "$tmp/old" "$HOME"/games/settlers2/previous.*/port/s2.conf
cp "$tmp/old" "$port/s2.conf"
sed 's/^DOSBOX_TOUCH_OFFSET=.*/DOSBOX_TOUCH_OFFSET=0,0/' "$port/dosbox.env" > "$tmp/custom"
cp "$tmp/custom" "$port/dosbox.env"
echo '# custom' >> "$port/s2.conf"
echo 'DRIVER OTHER.MDI' > "$game/DRIVERS/MDI.INI"
echo updated > build/dosbox
sh install.sh
cmp "$port/dosbox.env" "$tmp/custom"
grep -Fx '# custom' "$port/s2.conf"
grep -Fx 'cpu_cycles_protected = 20000' "$port/s2.conf"
grep -Fx updated "$port/dosbox-touch"
grep -Fx fixture "$HOME"/games/settlers2/previous.*/port/dosbox-touch
grep -Fx 'DRIVER OTHER.MDI' "$game/DRIVERS/MDI.INI"
cmp "$game/DRIVERS/MDI.INI.mt32" "$tmp/original"
mv build/overlay/right-touch-active.bmp "$tmp/active"
reject right-touch-active.bmp
mv "$tmp/active" build/overlay/right-touch-active.bmp
echo DOSBOX_TOUCH_BUTTONS=custom > "$port/dosbox.env"
reject 'Custom button layout'
grep -Fx updated "$port/dosbox-touch"
grep -Fx original "$game/SAVE/SLOT.SAV"
echo 'Installer checks passed.'
