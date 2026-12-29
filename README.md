# The Settlers II Gold on Sailfish OS

[**ARM64 release candidate**](https://github.com/maniascending/settlers2-sailfish/releases/tag/v0.1.1-rc.3) · [Stable release](https://github.com/maniascending/settlers2-sailfish/releases/latest) · [**Deutsche Anleitung**](README.de.md) · [Controls](#controls) · [Troubleshooting](#troubleshooting) · [Build from source](docs/build.md)

![A settlement with building sites, names and production figures. The square scroll stick sits below the highlighted hammer on the right.](docs/screenshots/building-sites.png)

*Gold 1.51 with building help active. Captured on a Jolla Phone (2026) using the SDL software renderer.*

This community port runs the original DOS game in a modified build of [DOSBox Staging 0.82.2](https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.82.2). **Bring your own installed copy of [The Settlers II Gold Edition from GOG](https://www.gog.com/en/game/the_settlers_2_gold_edition).** Game files and saves are excluded.

## Before you start

These instructions cover **v0.1.1-rc.3**. This release candidate installs to `~/games/settlers2/` following the one-folder-per-game convention (see docs/layout.md) and includes the review fixes from rc.2. For the stable release, see the [v0.1.0 guide](https://github.com/maniascending/settlers2-sailfish/blob/v0.1.0/README.md).

- **Test device** — Jolla Phone (2026), Sailfish OS 5.2, ARM64. The game profile targets Gold 1.51. Other phones, the History Edition and the 10th Anniversary remake are untested.
- **How it plays** — Free play and campaign missions have been played with the port. Touch works on its own. A controller (I use a Razer Kishi V3) is optional. The controller guide on screen (where text is used) is in German.
- **Installation** — No root or Android support needed. This is a manual install. The launcher runs outside Sailjail with your user permissions. Use trusted game files and read the [security notes](SECURITY.md).
- **Orientation** — Lock Sailfish to **Portrait** before starting. The port rotates the picture itself. Hold the phone sideways with the front camera on the left.

## First install

### 1. Prepare the files on your computer

Get `settlers2-sailfish-0.1.1-rc.3-aarch64.tar.gz` and `SHA256SUMS` from the [release](https://github.com/maniascending/settlers2-sailfish/releases/tag/v0.1.1-rc.3). The GitHub source ZIP contains no executable.

Make a **copy** of the whole installed GOG game directory and name the copy `S2`. Put it next to the two downloads. Keep all subdirectories. These are the landmarks to check, including the case of each name.

```text
S2/
├── S2.EXE
├── DOS4GW.EXE
├── SETTLERS2.ins
├── SETTLERS2.gog
├── DATA/RESOURCE.DAT
├── DRIVERS/MDI.INI
├── DRIVERS/OPL3.MDI
├── GFX/
└── SAVE/MISSION.DAT
```

**Copy the entire `SAVE` directory even on a fresh install.** The game reads `SAVE/MISSION.DAT` before the main menu. An empty folder leads to a `FILE::RESET` error.

The installer needs the extracted files. A GOG installer alone will not work. Keep both CD files together. The small `.ins` points to the large `.gog`.

### 2. Transfer the files

Enable [Developer mode and Remote connection](https://docs.sailfishos.org/Support/Help_Articles/Enabling_Developer_Mode/) on the unlocked phone. Connect over USB in developer mode or use a trusted Wi-Fi network. See Jolla’s SSH guides for [Linux](https://docs.sailfishos.org/Support/Help_Articles/SSH_and_SCP/SSH_and_SCP_Linux/), [macOS](https://docs.sailfishos.org/Support/Help_Articles/SSH_and_SCP/SSH_and_SCP_Mac/) and [Windows](https://docs.sailfishos.org/Support/Help_Articles/SSH_and_SCP/SSH_and_SCP_Windows/).

Run these commands **on the computer** in the directory containing the downloads and `S2`. This example uses a POSIX shell and the USB address. For Wi-Fi, substitute the address shown in Developer tools. Use your Sailfish username. If you already have `~/games/settlers2/S2` on the phone, skip the game transfer and follow [Updates](#updates-and-saves).

```sh
PHONE=defaultuser@192.168.2.15
ssh "$PHONE" 'mkdir -p ~/games/settlers2'
scp -r S2 "$PHONE:games/settlers2/"
scp settlers2-sailfish-0.1.1-rc.3-aarch64.tar.gz SHA256SUMS "$PHONE:games/settlers2/"
ssh "$PHONE"
```

### 3. Install on the phone

In the **phone shell** opened by the last command, run the following as your regular user. Continue only if the checksum reports `OK`.

```sh
cd ~/games/settlers2
grep '  settlers2-sailfish-0.1.1-rc.3-aarch64.tar.gz$' SHA256SUMS | sha256sum -c -
```

```sh
tar -xzf settlers2-sailfish-0.1.1-rc.3-aarch64.tar.gz
cd settlers2-sailfish-0.1.1-rc.3
sh install.sh --check && sh install.sh
cd ~ && rm -rf ~/games/settlers2/settlers2-sailfish-* ~/games/settlers2/*.tar.gz ~/games/settlers2/SHA256SUMS
```

Open **Settlers II** in the app grid. The first tap can capture the mouse. Start a free game and tap the hammer to reveal building sites. For larger targets, choose **640 × 480** in the game’s main menu. Disable Remote connection once you are done transferring files.

![The Gold Edition title screen with both touch panels and the square scroll stick on the right.](docs/screenshots/jolla-title.png)

*Title screen with the square scroll stick, captured directly from SDL on a Jolla Phone (2026).*

## Controls

| On the map | Result |
| --- | --- |
| Tap | Left-click under your finger |
| Swipe immediately | Drag the map |
| Hold still for 450 ms, move, release | Aim at half speed, then click |
| Tap with two fingers | Right-click |
| Drag the scroll stick on the right | Scroll continuously. Move further to go faster. Release to stop. |

**Left panel, top to bottom** — Building status, names, zoom, map, messages, headquarters.

**Right panel, top to bottom** — Close window, pause, building help, scroll stick, speed, save, options. Tap the hammer to toggle building help. Hold it for at least 350 ms to peek. Releasing it restores the previous state when the game version is recognised.

**With a controller** the side buttons become reference panels. The left stick moves the pointer, the right stick scrolls, A selects and B right-clicks. Hold View for the second layer. See the [complete gamepad layout](docs/controller.md).

## Troubleshooting

| Symptom | What to try |
| --- | --- |
| Taps land too far right after switching apps | In v0.1.0, close the game and reopen it with Portrait lock on. The release candidate tracks changes to the window size automatically. Keep your existing finger offset. |
| Near the top, taps land too high | In the release candidate, reduce `DOSBOX_TOUCH_TOP` in `~/games/settlers2/port/dosbox.env` and restart. The default is 30 pixels. Use 0 to disable the extra correction. |
| A swipe clicks instead | Start moving before the 450 ms fine-aim delay. Start on open terrain, away from the bottom toolbar. |
| Buttons are missing or show text | Disconnect the controller. Check that `~/games/settlers2/port/overlay` contains ten BMP files. |
| Buttons work but stay dark | Indicators read game state in Gold 1.51. In menus or on an unrecognised version they stay neutral. The hammer then sends a single keypress. |
| Missing file or CD error | Run `sh install.sh --check` in the extracted package. Look for an extra `S2/S2` folder, mixed case or an incomplete CD transfer. |
| Sound effects but no music | In the phone copy, the installer switches MT-32 to OPL3 and saves `DRIVERS/MDI.INI.mt32`. Check for `OPL3.MDI` and rerun the installer after replacing game data. |
| Choppy audio | Check `pactl list short sinks`. The port requests `sink.fast` on the Jolla. If unavailable, remove the `DOSBOX_PULSE_SINK` line and try a larger `prebuffer` in `s2.conf`, e.g. 120 ms. This adds latency. |
| Nothing opens | In the phone terminal run `~/games/settlers2/port/dosbox-touch --version`. Check the [runtime requirements](docs/build.md) if it reports a missing library. |

## Calibration and customization

Edit `~/games/settlers2/port/dosbox.env` on the phone and restart the game. The installer preserves this file across updates. For a one-off test, exported variables take precedence, e.g. `DOSBOX_TOUCH_TOP=0 ~/games/settlers2/port/dosbox-touch -conf ~/games/settlers2/port/s2.conf`.

- `DOSBOX_TOUCH_OFFSET` – finger offset in landscape screen pixels, horizontal and vertical. The reported touch point sits about 1 mm below and slightly left of the aimed spot; the default `8,-16` compensates for that. Adjust if taps land consistently off in one direction.
- `DOSBOX_TOUCH_TOP` – extra upward correction for one-finger taps near the top edge of the game area, 0–64 pixels, default 30. The fingertip covers the top bevel there, so the correction helps hit small close boxes. It can also feel like taps near the top must be placed lower than the target; lower the value (or set 0) if that bothers you.
- `DOSBOX_MOUSE_TRACE` – set to a file path to log every pointer jump with target coordinates and take a raw screenshot per jump into `~/games/settlers2/captures`. Useful when reporting a tap offset: it gives exact pixel numbers.

### Custom icon

The launcher icon is `~/games/settlers2/port/settlers2-sailfish.png` (172×172). Replace it with your own PNG of the same size and restart the home screen to see it:

```sh
systemctl --user restart lipstick
```

Updates replace the icon with the release artwork; copy your own file back after updating.

See [docs/layout.md](docs/layout.md) for the one-folder-per-game layout convention (`~/games/<game>/` with its own copy of the DOSBox distribution), which keeps multiple games from colliding.

## Updates and saves

Close the game. Back up **`~/games/settlers2/S2/SAVE/`** to your computer. Copy only the new archive and checksums, then repeat step 3 using the new version. The installer keeps `dosbox.env` and any edits to `s2.conf`. It moves the previous runtime to `~/games/settlers2/previous.*/port`. A custom button order stops the update so the artwork and hit areas stay in sync.

The installer changes `cpu_cycles_protected` from 20000 to 40000 only if `s2.conf` still matches the v0.1.0 default exactly. If you have edited that file, you can set `cpu_cycles_protected = 40000` under `[cpu]` yourself for smoother scrolling.

To roll back, close the game, move the current `port` folder aside and move the desired previous `port` back to `~/games/settlers2/port`. To uninstall, remove `~/.local/share/applications/settlers2-sailfish.desktop` and the runtime and downloaded package folders. **Keep `S2` for your game and saves.**

## Project

[Release history](CHANGELOG.md) · [Build and test](docs/build.md) · [Report a problem](https://github.com/maniascending/settlers2-sailfish/issues/new/choose) · [Contributing](CONTRIBUTING.md)

Thanks to the DOSBox and DOSBox Staging teams and the Sailfish community. This is an independent project. The port code is [GPL-2.0-or-later](LICENSE). See [credits and third-party notices](NOTICE.md) for the emulator, dependencies and screenshots.
