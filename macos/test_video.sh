#!/bin/bash
# ROM-free Apple Silicon regression and timings. Run from the checkout root
# after initializing the runtime submodule. No edits to that checkout.
set -euo pipefail
root="$(cd "$(dirname "$0")"/.. && pwd)"
runtime="$(cd "${1:-$root/runtime}" && pwd)"
[[ $(uname -s) == Darwin && $(uname -m) == arm64 ]] || { echo "Apple Silicon required" >&2; exit 2; }
[[ $(git -C "$runtime" rev-parse HEAD) == "$(git -C "$root" rev-parse HEAD:runtime)" ]] ||
    { echo "Run with this checkout's pinned runtime revision" >&2; exit 2; }
work="$(mktemp -d "${TMPDIR:-/tmp}/cave-video.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir -p current/src upgrade/src
git -C "$runtime" show HEAD:src/video.c > current/src/video.c
cp current/src/video.c upgrade/src
(cd upgrade && git apply "$root/macos/video-neon.patch")
cp upgrade/src/video.c previous.c
bash "$root/macos/apply-video.sh" current
bash "$root/macos/apply-video.sh" upgrade
cmp current/src/video.c upgrade/src/video.c
bash "$root/macos/apply-video.sh" upgrade
cmp current/src/video.c upgrade/src/video.c

# Compile the complete patched translation unit, then isolate the two kernels
# from board state so that this comparison never needs game data.
flags=(-std=c11 -O3 -Wall -Wextra -Werror -I"$runtime/include")
clang "${flags[@]}" -c current/src/video.c -o full.o
for src in previous.c current/src/video.c; do
    { echo '#include "cave/video.h"'
      sed -n '/^#if defined(__APPLE__)/,/^#endif/p; /^void video_compose(/,$p' "$src"
    } > "$(basename "$src" .c)-isolated.c"
done
rename=(-Dvideo_compose=baseline_video_compose -Dvideo_rotated=baseline_video_rotated)
clang "${flags[@]}" "${rename[@]}" -c previous-isolated.c -o prev.o
clang "${flags[@]}" video-isolated.c prev.o "$root/macos/neon-benchmark.c" -o speed
echo 'Previous NEON vs tiled NEON, synthetic CPU kernels'
./speed
san=(-O1 -fsanitize=address,undefined -fno-sanitize-recover=all)
clang "${flags[@]}" "${san[@]}" "${rename[@]}" -DCAVE_DISABLE_MAC_NEON -c video-isolated.c -o reference.o
clang "${flags[@]}" "${san[@]}" -DCAVE_CHECK_ONLY video-isolated.c reference.o "$root/macos/neon-benchmark.c" -o parity
echo 'Scalar vs tiled NEON, ASan and UBSan'
./parity
