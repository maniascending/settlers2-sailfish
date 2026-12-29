#!/bin/sh
# Assemble the release from tracked files and named build inputs only.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
version=0.1.1-rc.3
name=settlers2-sailfish-$version
stage=$(mktemp -d /tmp/settlers2-package.XXXXXXXX)
trap 'rm -rf "$stage"' EXIT
export COPYFILE_DISABLE=1
git diff --quiet HEAD -- || { echo "Commit changes before packaging." >&2; exit 1; }
file build/dosbox | grep 'ARM aarch64.*stripped'
(cd downloads && shasum -a 256 -c ../tools/SHA256SUMS)
bin=$stage/$name
src=$stage/$name-source
mkdir -p dist "$bin/build/overlay" "$bin/launcher" "$bin/docs" "$src/downloads"
git archive -o "$stage/port.tar" HEAD
tar xf "$stage/port.tar" -C "$src"
while read -r hash file; do
    cp "downloads/$file" "$src/downloads/"
    chmod 644 "$src/downloads/$file"
done < tools/SHA256SUMS
cp install.sh prepare-s2.sh dosbox.env s2.conf LICENSE NOTICE.md SECURITY.md "$bin/"
cp docs/DOSBox-LICENSE.txt "$bin/docs/"
cp launcher/settlers2-sailfish.desktop "$bin/launcher/"
cp build/dosbox build/settlers2-sailfish.png "$bin/build/"
cp -R build/licenses "$bin/build/"
mkdir "$bin/build/resources"
for dir in mapping mapping-freedos.org mapping-unicode.org mapping-wikipedia.org translations; do
    cp -R "build/resources/$dir" "$bin/build/resources/"
done
for side in left right; do
    for layer in base view touch touch-pressed touch-active; do
        cp "build/overlay/$side-$layer.bmp" "$bin/build/overlay/"
    done
done
printf '%s\n' 'Installation / Anleitung' \
    "https://github.com/maniascending/settlers2-sailfish/tree/v$version" \
    'Copy the full game to ~/games/settlers2/S2 first, including SAVE/MISSION.DAT.' \
    'Run sh install.sh --check and then sh install.sh as your Sailfish user.' \
    'Lock Sailfish to portrait. Hold the phone with the camera on the left.' > "$bin/INSTALL.txt"
if find "$stage" \( -type l -o -name '.DS_Store' -o -name '._*' -o -iname '*.exe' -o -iname '*.gog' -o -iname '*.ins' -o -iname '*.sav' -o -iname '*.dat' -o -name '*.so*' \) | grep .; then
    echo "Unexpected release content" >&2
    exit 1
fi
# BSD tar on macOS. Omit local ownership and extended attributes.
pack() {
    tar --uid 0 --gid 0 --uname root --gname root --no-xattrs -czf "$root/dist/$1.tar.gz" -C "$stage" "$2"
}
pack "$name-aarch64" "$name"
pack "$name-source" "$name-source"
(cd dist && shasum -a 256 "$name-aarch64.tar.gz" "$name-source.tar.gz" > SHA256SUMS && shasum -a 256 -c SHA256SUMS)
