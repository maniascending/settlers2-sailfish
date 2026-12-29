#!/bin/sh
# Einmal pro frischer GOG-Spielkopie, auf dem Mac oder auf dem Telefon.
set -eu
game=${1:-"$HOME/games/settlers2/S2"}
cd "$game/DRIVERS"
if ! test -r MDI.INI; then echo "Missing DRIVERS/MDI.INI." >&2; exit 1; fi
# Nur den MT-32-Treiber ersetzen. Andere Musikeinstellungen gehören dem Spieler.
if ! awk 'toupper($1)=="DRIVER" { sub(/\r$/, "", $2); found=(toupper($2)=="MT32MPU.MDI") } END { exit !found }' MDI.INI; then
    exit 0
fi
if ! test -s OPL3.MDI; then echo "Missing DRIVERS/OPL3.MDI." >&2; exit 1; fi
if [ "${2:-}" = --check ]; then exit 0; fi
tmp=$(mktemp ./MDI.XXXXXX)
trap 'rm -f "$tmp"' EXIT
awk '
    toupper($1)=="DEVICE"  { printf "DEVICE      Yamaha OPL-3 FM Music\r\n"; next }
    toupper($1)=="DRIVER"  { printf "DRIVER      OPL3.MDI\r\n"; next }
    toupper($1)=="IO_ADDR" { printf "IO_ADDR     388h\r\n"; next }
    { print }
' MDI.INI > "$tmp"
# Hardlink bewahrt das Original auch bei Abbruch vor dem atomaren Austausch.
if [ ! -e MDI.INI.mt32 ]; then
    ln MDI.INI MDI.INI.mt32 || test -f MDI.INI.mt32
fi
mv "$tmp" MDI.INI
