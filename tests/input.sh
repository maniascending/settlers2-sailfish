#!/bin/sh
# Compile the patched input routines against a simulated DOS mouse.
set -eu
src=${DS_SRC:?Use tools/build.sh --test}/src/gui/sdlmain.cpp
out=$(mktemp -d)
trap 'rm -f "$out/backend.inc" "$out/input" "$out/sdlmain.cpp"; rmdir "$out"' EXIT
awk '
  /^struct TouchGestures |^static void direct_jump_px\(.*;$/ ||
  /^struct PadLayer |^struct TouchButtons |^static void pointer_move\(.*$/ ||
  /^static void pad_tick\(\)|^static void pad_release_inputs\(\)/ { capture=1 }
  /^\/\/ Normalized touch coordinates|^\/\/ A click must last|^\/\/ Cheat sheets|^static bool touch_buttons_active\(/ ||
  /^static void pad_open\(|^static void pad_button\(|^bool GFX_Events\(/ { capture=0 }
  capture { print }
' "$src" > "$out/backend.inc"
"${CXX:-c++}" -std=c++17 -I"$out" "$(dirname "$0")/input.cpp" -o "$out/input"
"$out/input"
