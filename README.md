# tupivins-d455-macos

Setup bundle for running [Tupi VINS](https://github.com/VultureAI-LA/tupi_vins)
live on an Intel RealSense D455 on Apple Silicon macOS. Resolves the long-
standing librealsense IMU gap on macOS by packaging the maintainer's intended
workflow (sudo'd bridge) with the macOS-specific fixes.

## Prereqs

- Apple Silicon Mac (tested on macOS 15)
- Intel RealSense D455 (firmware 5.17.0.10 or newer)
- Homebrew: `librealsense` (≥ 2.59), `opencv` (5.x), `eigen`
- `tupi_vins` cloned and built with `-DOV_BUILD_ZSTUDIO=ON -DZSTUDIO_STANDALONE=ON`, installed to `~/.local/`

## Install

```bash
# viz dylib stub (one-time; brew opencv@5 doesn't ship viz)
sudo ./scripts/install-opencv-viz-stub.sh

# launcher on PATH
install -m755 scripts/tupivins-start ~/.local/bin/tupivins-start

# auto-connect profile for zstudio
mkdir -p ~/.config/zstudio
cp config/d455_direct_rgb.json ~/.config/zstudio/
```

## Run

```bash
tupivins-start
```

Brings up the D455 bridge (as sudo) and zstudio, auto-connected. In zstudio,
VIO page → pick `d455` preset → Start. Hold still ~2 s, then move.

## Why each piece exists

See [`notes/macos-gotchas.md`](notes/macos-gotchas.md) — root-only HID,
VDC/UVCAssistant race, bridge reconfig trap, viz dylib absence, PATH
requirement, and the self-cal motion recipe.
