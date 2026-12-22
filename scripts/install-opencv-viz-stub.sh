#!/bin/bash
# Build an empty libopencv_viz.501.dylib so tupi_vins binaries linked against
# the (unused) viz module can load on macOS where brew's opencv@5 doesn't
# ship viz. No symbols are called from viz; this is a stub to satisfy dyld.
set -e
STUB_PATH=${1:-/opt/homebrew/opt/opencv/lib/libopencv_viz.501.dylib}
printf 'void __opencv_viz_stub(void){}\n' > /tmp/_viz_stub.c
clang -dynamiclib /tmp/_viz_stub.c \
    -install_name "$STUB_PATH" \
    -compatibility_version 501.0 -current_version 5.1.0 \
    -o "$STUB_PATH"
rm /tmp/_viz_stub.c
echo "wrote $STUB_PATH"
