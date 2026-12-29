#!/bin/bash
# The tiled patch depends on the earlier composition patch. Allow both
# unmodified submodules and existing builds carrying that first patch.
set -euo pipefail
patches="$(cd "$(dirname "$0")" && pwd)"
cd "$1"
if git apply --reverse --check "$patches/video-tiles.patch" 2>/dev/null; then
    echo 'ARM64 tiled video patch already applied.'
    exit 0
fi
if ! git apply --reverse --check "$patches/video-neon.patch" 2>/dev/null; then
    git apply --check "$patches/video-neon.patch"
    git apply "$patches/video-neon.patch"
fi
git apply --check "$patches/video-tiles.patch"
git apply "$patches/video-tiles.patch"
