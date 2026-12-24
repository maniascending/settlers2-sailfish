# Build and test

This repository is a patch set and launcher for [DOSBox Staging v0.82.2](https://github.com/dosbox-staging/dosbox-staging/tree/f8c24f87d7fb0f41c2b7ef2a1aa97d16a52206be). The series starts at 0002 because it already contains the original colour fix. No game files are needed to compile or run the host tests.

## Target

The release targets the **Jolla Phone (2026)**, AArch64 Linux with 4096-byte pages and a glibc 2.41 toolchain. The test phone ran Sailfish OS 5.2.0.22. The executable loads the system’s `libSDL2-2.0.so.0` (2.30.10), `libpng16.so.16`, `libz.so.1`, libc and libm. It uses SDL2 Wayland and PulseAudio. The optional switch to `sink.fast` uses `pactl`.

CPU affinity, the touch offset and button proportions are tuned for this phone. Before trying other hardware, check `uname -m`, `getconf PAGESIZE`, the loader and the libraries. Remove `DOSBOX_CPUS=4-7` on a different CPU layout.

## Host tests

From the repository root, run these with a POSIX shell, Git, curl, tar, shasum and a C++17 compiler.

```sh
sh tests/install.sh
sh tools/build.sh --test
```

The installer test uses temporary stand-ins for game files and checks refusal paths, MT-32 backup, configuration, save preservation and updates. The input test compiles the patched SDL routines with a simulated mouse and clock. It exercises short swipes, queued taps, fine aiming, focus loss, controller removal, invalid game state and the hammer’s tap/hold behaviour.

## Cross-build on macOS

Tested on Apple Silicon with Zig 0.17.0, Meson 1.12.1, Ninja, pkg-config, [Bun](https://bun.sh/), librsvg and the macOS `sips` utility. Install the Xcode command line tools and the listed tools. With Homebrew and Bun available, the remaining setup looks like this.

```sh
brew install zig meson ninja pkgconf librsvg
mkdir -p build
scp defaultuser@192.168.2.15:/usr/lib64/libSDL2-2.0.so.0 build/libSDL2-2.0.so.0
SDL2_LIB="$PWD/build/libSDL2-2.0.so.0" sh tools/build.sh
sh tests/install.sh
```

Use the SSH address of your phone. The library is a local link input and stays out of the release. Set `JOBS=4` before the build command to limit parallel work.

The script creates a fresh directory under `/tmp` and prints its path. It checks hashes for the upstream and dependency downloads, applies the patches, tests input and cross-compiles with Zig. Meson uses temporary zlib and libpng libraries with the phone’s SONAMEs. The release’s **source archive** includes the pinned source downloads and Meson wraps for an offline build with the same tools and SDL2 link input. A plain Git checkout downloads them on first use.

The build generates `build/dosbox`, resources, licences, a launcher icon and ten BMP panels. You can remove the printed temporary directory when you are done inspecting the build. Regenerate just the panels with `bun tools/dosbox-pad-overlay.ts`. If you change `DOSBOX_TOUCH_BUTTONS`, rebuild the images so the controls match their hit areas.

## Preparing a release

Use a clean checkout after committing your changes, run the full build and both tests, then run `sh tools/package.sh`. The output in `dist/` contains the installable AArch64 archive, corresponding source archive and SHA-256 checksums. Extract the binary archive in a fresh directory and follow the [installation guide](../README.md#first-install).

On a phone, check the following before reporting a new device as supported.

1. Open from the app grid with portrait lock on. Tap a landmark near the right edge, minimise the game and repeat after returning. Check that you can tap the close box on a window at the very top of the map.
2. Open a free game. Tap and hold the hammer, then place a flag. Pan with the stick while aiming with the other hand.
3. Connect and disconnect the controller. Check the View layer and return to the game after switching apps.
4. Save to a free slot, quit, reopen and load that slot. Check music and effects separately.

## Implementation notes

| Patches | What changed |
| --- | --- |
| 0002–0004 | SDL2 rotation and pixel format, touch, Kishi input, diagnostics, launcher environment and audio routing |
| 0005–0007 | Direct pointing for a game using relative mouse movement, CPU affinity and scroll stick |
| 0008–0009 | Input handover, release on focus change and display coordinates |
| 0010 | Monochrome buttons, read-only Gold 1.51 state checks and temporary building help |
| 0011 | Current SDL window coordinates after switching apps, top-edge aiming and a square thumbstick |

On the Jolla Phone the logical window height can change from 2272 to 2186 when the app loses focus. The drawable stays at 2186. SDL normalises touch against the logical window. Read its current dimensions on each event, then rotate into the game's coordinate space. A fixed horizontal offset would miss targets by different amounts across the map.

`DOSBOX_TOUCH_TOP` adjusts the upward correction for one-finger taps and the start of fine aiming. The default is 30 display pixels. The correction fades between 64 and 144 pixels from the top of the game after the usual finger offset. Set it to 0 to disable or choose a value up to 64. Side buttons, scrolling gestures and controller input are independent of this setting.

The game can move its own pointer after a click. Direct touch re-establishes the position before aiming. Button indicators read the emulated game’s memory only after checking the version and pointer bounds. Unrecognised states leave indicators neutral. The port’s renderer draws the side panels after the DOS frame, so a raw DOS capture alone misses them.
