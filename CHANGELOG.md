# Changelog

## 0.1.1-rc.3 · 2026-12-29

- The installer now defaults to `~/games/settlers2/` (with `port/` and the game data inside) instead of `~/settlers2/`, following the one-folder-per-game convention in [docs/layout.md](docs/layout.md). Existing installations keep working; see docs/layout.md for migrating a legacy `~/settlers2` install. Launchers, calibration docs and the `dosbox.env` template use the new paths.

## 0.1.1-rc.2 · 2026-12-29

- Harden the `dosbox.env` parser: only classic variable names are accepted, overlong lines are discarded instead of being torn into two variables.
- Validate environment values (`DOSBOX_ROTATE`, touch scales, stick parameters, `DOSBOX_TOUCH_DIRECT_WAIT`) and log a warning on invalid values instead of silently misbehaving. Unknown key names in `DOSBOX_TOUCH_BUTTONS` now produce a warning too.
- Fix a data race on the INT 33h mouse counters between the emulator thread and the GUI thread by using atomics.
- Reset the gesture tap flag on long presses, and guard pointer clamps against windows that are not measured yet.
- Pulse sink helper: fixed `PATH` for the child shell, sink name length limit, report `execl` failures, and log the correct PID after the double fork.
- Move mid-file includes to the top of `sdlmain.cpp`; rename `padl.last_ns` to `last_ms` (it holds milliseconds).

## 0.1.1-rc.1 · 2026-12-24

Release candidate for the Jolla Phone. Short on-device tests covered switching apps, closing a window at the top of the map and scrolling with sound. Longer play sessions are still pending.

- Keep touch targets aligned when Sailfish resizes the logical window on an app switch.
- Make close boxes near the top edge easier to tap. Adjust the extra correction with `DOSBOX_TOUCH_TOP`.
- Use a square scroll pad and thumb with rounded corners.
- Increase the default protected-mode CPU setting from 20,000 to 40,000 cycles for smoother scrolling. Updates preserve customised configurations.

## 0.1.0 · 2026-12-18

First public build for the Jolla Phone (2026) running Sailfish OS 5.2 on ARM64.

- Direct taps, fine aiming, two-finger right-click and map scrolling.
- Side panels with state indicators, a movable thumbstick and temporary building help.
- Razer Kishi V3 bindings and an on-screen reference for both layers.
- Portrait-locked landscape rendering, audio routing and a Sailfish launcher.
- User-level installer with data checks, a music configuration backup and rollback folders.

The original DOS game is required. See the [English](README.md) or [German](README.de.md) guide for known limitations.
