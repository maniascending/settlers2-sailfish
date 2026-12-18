#!/bin/sh
# Cross-build DOSBox Staging 0.82.2 with the Sailfish patches. See docs/build.md.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
dl=$root/downloads
out=$root/build
work=$(mktemp -d /tmp/settlers2-build.XXXXXXXX)
echo "Build directory: $work"
src=$work/dosbox
sys=$work/sysroot
mkdir -p "$src" "$dl" "$out"

fetch() {
    file=$1
    if [ ! -s "$dl/$file" ]; then
        curl --fail --location --silent --show-error --retry 3 "$2" -o "$work/$file"
        mv "$work/$file" "$dl/$file"
    fi
    grep -F "  $file" tools/SHA256SUMS > "$work/check"
    (cd "$dl" && shasum -a 256 -c "$work/check")
}
fetch dosbox-staging-0.82.2.tar.gz https://github.com/dosbox-staging/dosbox-staging/archive/f8c24f87d7fb0f41c2b7ef2a1aa97d16a52206be.tar.gz
tar -xzf "$dl/dosbox-staging-0.82.2.tar.gz" -C "$src" --strip-components=1
for patch in patches/*.patch; do
    echo "Applying $patch"
    git -C "$src" apply "$root/$patch"
done
DS_SRC=$src sh tests/input.sh
if [ "${1:-}" = --test ]; then exit 0; fi
if [ ! -s "${SDL2_LIB:-}" ]; then
    echo 'Set SDL2_LIB to a copy of the phone’s libSDL2-2.0.so.0 (see docs/build.md).' >&2
    exit 1
fi
fetch SDL2-2.30.10.tar.gz https://github.com/libsdl-org/SDL/releases/download/release-2.30.10/SDL2-2.30.10.tar.gz
fetch zlib-1.3.1.tar.gz https://github.com/madler/zlib/releases/download/v1.3.1/zlib-1.3.1.tar.gz
fetch libpng-1.6.58.tar.gz https://github.com/pnggroup/libpng/archive/refs/tags/v1.6.58.tar.gz
for name in SDL2-2.30.10 zlib-1.3.1 libpng-1.6.58; do
    tar -xzf "$dl/$name.tar.gz" -C "$work"
done

mkdir -p "$sys/include" "$sys/lib" "$sys/pkgconfig"
cp -R "$work/SDL2-2.30.10/include" "$sys/include/SDL2"
cp "$SDL2_LIB" "$sys/lib/libSDL2.so"
z=$work/zlib-1.3.1
p=$work/libpng-1.6.58
cp "$z/zlib.h" "$z/zconf.h" "$p/png.h" "$p/pngconf.h" "$sys/include/"
cp "$p/scripts/pnglibconf.h.prebuilt" "$sys/include/pnglibconf.h"
# Link against temporary stubs with the phone's SONAMEs. No system libraries ship.
cc=$root/tools/zig/cc
(cd "$z" && "$cc" -shared -fPIC -O1 -DZ_HAVE_UNISTD_H -Wl,-soname,libz.so.1 -o "$sys/lib/libz.so" \
    adler32.c compress.c crc32.c deflate.c infback.c inffast.c inflate.c inftrees.c \
    trees.c uncompr.c zutil.c gzclose.c gzlib.c gzread.c gzwrite.c)
(cd "$p" && cp "$sys/include/pnglibconf.h" . && "$cc" -shared -fPIC -O1 -I"$sys/include" \
    -DPNG_ARM_NEON_OPT=0 -Wl,-soname,libpng16.so.16 -o "$sys/lib/libpng16.so" \
    png.c pngerror.c pngget.c pngmem.c pngpread.c pngread.c pngrio.c pngrtran.c pngrutil.c \
    pngset.c pngtrans.c pngwio.c pngwrite.c pngwtran.c pngwutil.c -L"$sys/lib" -lz)
ln -s libpng16.so "$sys/lib/libpng.so"
for pc in tools/pkgconfig/*.pc.in; do
    sed "s|@SYS@|$sys|g" "$pc" > "$sys/pkgconfig/$(basename "$pc" .in)"
done
# Keep Meson and pkg-config paths free of spaces even if the checkout has them.
cp -R tools/zig "$work/"
sed -e "s|@TOOLS@|$work|g" -e "s|@SYS@|$sys|g" tools/cross.ini.in > "$work/cross.ini"
cp -R tools/subprojects/. "$src/subprojects/"
cache=$src/subprojects/packagecache
mkdir -p "$cache"
for wrap in iir speexdsp ogg opus opusfile; do
    for name in $(awk '/^(patch|source)_filename = / {print $3}' "$src/subprojects/$wrap.wrap"); do
        if [ -f "$dl/$name" ]; then cp "$dl/$name" "$cache/"; fi
    done
done
# An upstream source archive lacks the .git directory expected by get-version.sh.
sed -e 's|^ROOT=.*|ROOT=$(cd "$(dirname "$0")/.." \&\& pwd)|' \
    -e 's|^GIT_HASH=.*|GIT_HASH=f8c24f8-sailfish|' "$src/scripts/get-version.sh" > "$work/version"
cp "$work/version" "$src/scripts/get-version.sh"
(cd "$src" && meson setup build-jolla --cross-file "$work/cross.ini" -Dbuildtype=release -Dcpp_link_args=-Wl,-s \
    -Ddefault_library=static -Duse_opengl=false -Duse_fluidsynth=false -Duse_mt32emu=false \
    -Duse_slirp=false -Duse_sdl2_net=false -Duse_alsa=false -Duse_xinput2=false \
    -Dunit_tests=disabled -Dpagesize=4096 -Duse_zlib_ng=false)
cp "$cache"/* "$dl/"
(cd "$dl" && shasum -a 256 -c "$root/tools/SHA256SUMS")
ninja -C "$src/build-jolla" dosbox -j "${JOBS:-6}"
cp "$src/build-jolla/dosbox" "$out/dosbox"
chmod +x "$out/dosbox"
mkdir -p "$out/resources" "$out/licenses"
# Only the data files used by this profile. Omit the DOS utilities and drive Y.
for dir in mapping mapping-freedos.org mapping-unicode.org mapping-wikipedia.org translations; do
    cp -R "$src/build-jolla/resources/$dir" "$out/resources/"
done
cp "$src"/licenses/*.txt "$src/AUTHORS" "$src/THANKS" "$out/licenses/"
for lib in iir1-1.9.3 libogg-1.3.6 opus-1.6.1 opusfile-0.12 speexdsp-1.2.1; do
    cp "$src/subprojects/$lib/COPYING" "$out/licenses/$lib.txt"
done
for lib in ESFMu PDCurses YM7128B_emu enet ghc manymouse mverb residfp whereami decoders/docs; do
    for license in "$src/src/libs/$lib"/LICENSE* "$src/src/libs/$lib"/COPYING; do
        if [ -f "$license" ]; then cp "$license" "$out/licenses/${lib%/docs}-$(basename "$license")"; fi
    done
done
bun tools/dosbox-pad-overlay.ts
rsvg-convert -o build/settlers2-sailfish.png launcher/settlers2-sailfish.svg
file "$out/dosbox"
echo "Build finished in $out"
