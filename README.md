# tupivins-d455-macos

Setup bundle for running [Tupi VINS](https://github.com/VultureAI-LA/tupi_vins)
live on an Intel RealSense D455 on Apple Silicon macOS. Resolves the long-
standing librealsense IMU gap on macOS by packaging the maintainer's intended
workflow (sudo'd bridge) with the macOS-specific fixes.

## Prereqs

- Apple Silicon Mac (tested on macOS 15)
- Intel RealSense D455 (firmware 5.17.0.10 or newer)
- `brew install librealsense opencv eigen cmake`

## Build Tupi VINS

```bash
git clone https://github.com/VultureAI-LA/tupi_vins.git ~/tupivins
cd ~/tupivins
cmake -S . -B build -DENABLE_ROS=OFF -DOV_BUILD_CALIB=ON \
    -DOV_BUILD_ZSTUDIO=ON -DZSTUDIO_STANDALONE=ON -DOV_ZCALIB_BUILD_TESTS=OFF
cmake --build build -j"$(sysctl -n hw.ncpu)"
cmake --install build --prefix "$HOME/.local"
```

## Install this bundle

```bash
# viz dylib stub (one-time; brew opencv@5 doesn't ship viz)
sudo ./scripts/install-opencv-viz-stub.sh

# launcher
install -m755 scripts/tupivins-start ~/.local/bin/tupivins-start

# zstudio auto-connect profile (RGB + IMU, matches the d455 preset)
mkdir -p ~/.config/zstudio
cp config/d455_direct_rgb.json ~/.config/zstudio/
```

## Run

```bash
tupivins-start
```

Brings up the bridge (as sudo) and zstudio, auto-connected. In zstudio,
VIO page → pick `d455` preset → Start. Hold still ~2 s, then move.

Ctrl+C in the launcher terminal cleans up the bridge.

## Why each piece exists

See [`notes/macos-gotchas.md`](notes/macos-gotchas.md) — root-only HID,
VDC/UVCAssistant race, bridge reconfig trap, viz dylib absence, PATH
requirement, and the self-cal motion recipe.
