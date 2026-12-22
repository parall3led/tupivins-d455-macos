#!/bin/bash
# Build an empty libopencv_viz stub so tupi_vins binaries linked against the
# (unused) viz module can load on macOS where brew's opencv@5 doesn't ship it.
# No viz symbols are actually called; this stub only satisfies dyld.
#
# The expected install_name is read from one of the installed tupi_vins
# binaries via otool, so the path and version match exactly whatever CMake
# linked against — portable across brew opencv bumps and Intel vs Apple Silicon.
set -euo pipefail

BIN=${1:-$HOME/.local/bin/ov_msckf_replay}
if [ ! -x "$BIN" ]; then
    echo "error: $BIN not found; pass a path to a tupi_vins binary as arg 1" >&2
    exit 1
fi

STUB_PATH=$(otool -L "$BIN" | awk '/libopencv_viz/ {print $1; exit}')
if [ -z "$STUB_PATH" ]; then
    echo "info: $BIN does not link libopencv_viz; nothing to do" >&2
    exit 0
fi
# Extract version from the dylib name: libopencv_viz.5XY.dylib -> 5XY -> 5.X.0
SONAME=$(basename "$STUB_PATH")
VERSION=$(echo "$SONAME" | sed -E 's/libopencv_viz\.([0-9]+)\.dylib/\1/')
COMPAT_VERSION="${VERSION}.0"

TMP=$(mktemp -t viz_stub).c
trap 'rm -f "$TMP"' EXIT
printf 'void __opencv_viz_stub(void){}\n' > "$TMP"

mkdir -p "$(dirname "$STUB_PATH")"
clang -dynamiclib "$TMP" \
    -install_name "$STUB_PATH" \
    -compatibility_version "$COMPAT_VERSION" -current_version "$COMPAT_VERSION" \
    -o "$STUB_PATH"
echo "wrote $STUB_PATH (compat/current $COMPAT_VERSION)"
