# Folder layout: one folder per game

This port follows a one-folder-per-game convention so that multiple DOS
games can coexist on one phone without sharing state.

## Layout

```text
~/games/<game>/            everything for one game lives here
├── port/                  the DOSBox distribution + per-game configuration
│   ├── dosbox-touch       the patched binary
│   ├── resources/         mapping files and other runtime data
│   ├── licenses/          license texts
│   ├── overlay/           per-game touch button images
│   ├── dosbox.env         per-game environment (read from the binary's own directory)
│   └── <game>.conf        per-game DOSBox configuration (mounts the game data)
└── <GAME>/                the game data, including SAVE
```

## Why a copy of the distribution per game

The patched binary reads `dosbox.env` from **its own directory** (patch 0004).
A single shared binary would therefore share one environment file across all
games, and games with different touch layouts or calibration would collide.
Copying the distribution into each game folder keeps every game fully
independent: own binary, own `dosbox.env`, own configuration, own overlay.

The distribution template is the set `dosbox-touch`, `resources/`,
`licenses/`. Everything else in `port/` is per-game configuration.

## Launchers

Each game gets its own desktop file with a unique name, for example
`~/.local/share/applications/settlers2-sailfish.desktop`, with absolute
`Exec` and `Icon` paths into that game's folder. Unique file names and
unique paths mean launchers never collide either.

## Migrating from the legacy ~/settlers2 layout

Releases up to v0.1.1-rc.2 installed to `~/settlers2/` with `port/` and the
game data inside. Current releases default to `~/games/<game>/` as shown
above. Moving a legacy install only requires moving the folder and
rewriting the absolute paths, because the internal structure stays
identical:

```sh
mkdir -p ~/games
mv ~/settlers2 ~/games/settlers2
sed -i 's|/home/defaultuser/settlers2|/home/defaultuser/games/settlers2|g' \
    ~/games/settlers2/port/s2.conf \
    ~/games/settlers2/port/dosbox.env \
    ~/.local/share/applications/settlers2-sailfish.desktop
```

If the game data directory is a symlink into an older install, replace it
with a real copy first (`cp -rL` dereferences it), so the new folder does
not depend on the old one.

## Adding the next game

1. Copy the distribution template (`dosbox-touch`, `resources/`,
   `licenses/`) into `~/games/<game>/port/`.
2. Add the game data as `~/games/<game>/<GAME>/`.
3. Write a per-game `<game>.conf` (mounts, autoexec) and `dosbox.env`
   (touch layout, calibration) in `port/`.
4. Add per-game overlay images if the game uses touch buttons.
5. Add a uniquely named desktop file with absolute paths into the folder.
