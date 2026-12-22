# macOS gotchas running Tupi VINS live on D455

Discovered 2026-12-21 on Apple Silicon (M-series, macOS 15, brew opencv 5.1.0,
brew librealsense 2.59.2, D455 firmware 5.17.0.10).

## 1. IMU on macOS needs the bridge to run as root

librealsense exposes the D455 Motion Module (Accel 100/200/400 Hz, Gyro
200/400 Hz) only when the process has root access to the HID interface. This
is what `zstudio_d455_bridge` is for: a small sudo'd helper that streams the
camera over loopback TCP to the unprivileged zstudio GUI.

`sudo rs-enumerate-devices` → shows Motion Module.
Normal user `rs-enumerate-devices` → "cannot access depth sensor".

## 2. Kill VDCAssistant + UVCAssistant before starting the bridge

macOS silently reclaims the D455 UVC interface through these two daemons.
Killing just UVCAssistant is not enough. The launcher does both.

## 3. Don't change camera settings in the zstudio GUI during a session

Any CONFIG request (e.g. toggling --auto-exposure or --ir after the bridge
is already streaming) triggers a `pipeline.start()` reconfig that fails with
"RealSense: failed to set power state" and ends the session. The auto-connect
profile is written to match the bridge's startup args exactly, so zstudio's
initial CONFIG is a no-op match.

## 4. libopencv_viz.501.dylib is missing

brew opencv@5 (5.1.0) doesn't ship the `viz` module. Tupi VINS's
ov_msckf_replay links against it via `${OpenCV_LIBRARIES}` but calls no
viz symbols. Fix: `scripts/install-opencv-viz-stub.sh` writes an empty
dylib with the right install_name. dyld is satisfied; the binary runs clean.

## 5. zstudio needs ~/.local/bin on PATH

The installed `zstudio` looks for `ov_msckf_replay` via `shutil.which`. Run
with `PATH=$HOME/.local/bin:$PATH zstudio` or use the launcher.

## 6. ov_zcalibrate ABORTs unless motion is diverse

The targetless calibrator wants three-axis excitation. Pure rotation fails
with `accel: SPLIT_FAILED` and `tg: PRECISION_WEAK`. Do figure-8 translations
while tilting, mix speeds, cluttered close scene (1-2 m).
