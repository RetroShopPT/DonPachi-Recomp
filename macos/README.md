# DonPachi on Apple Silicon (macOS ARM64)

Unofficial macOS port by RickDangerous, based on CapsLock4284's DonPachi-Recomp v0.19.2 (commit `01ca47c82823a45471b357df8cffcf4a95714424`). Original game: CAVE / Atlus, 1995. All upstream credits and notices remain in place. The project's own code is BSD-3-Clause per the upstream notices.

## Local build

Requires an Apple Silicon Mac, Xcode Command Line Tools, Homebrew, Python 3.10 or later, CMake, Ninja, SDL2-compat and SDL3, and your own US MAME ROM set (`donpachi.zip`). No ROM, generated source, game assets or precompiled game executable is distributed here.

```sh
brew install cmake ninja python sdl2-compat sdl3
git clone --recurse-submodules -b experimental/shared-metal-pacing https://github.com/RetroShopPT/DonPachi-Recomp.git
cd DonPachi-Recomp
bash macos/build.sh /path/to/donpachi.zip
open build/macos-package/DonPachi.app
```

On first launch, provide the same ROM through the ROM drop window. Game data, settings and saves are stored in `~/Library/Application Support/DonPachi/`. You can copy the app to Applications. The app bundles the SDL libraries and uses a local ad-hoc signature; it is not notarized. The required macOS version depends on the compiler SDK and linked libraries; the tested build requires macOS 27.2 or newer.

## Experimental Metal pacing

The macOS renderer uses [Ultimate Metal Pacing 1.0](../shared/metal_pacing/ump.h) for its queue policy and timing summaries. With VSync on and a display rate of at least 90 Hz, it requests three drawables. Other known rates and VSync-off modes use two. If the refresh rate is unknown or SDL cannot set VSync, the current queue is left alone. The board clock stays at 57.55 Hz. Slowdown and input timing are unchanged.

- Set `DONPACHI_DEFAULT_QUEUE=1` before launch to keep the driver's queue settings.
- Set `DONPACHI_FRAME_STATS=1` to log the median, p95, p99 and worst interval between CPU returns from `SDL_RenderPresent`. Each summary covers 240 consecutive intervals. A repeated or backwards timestamp or a change in timer frequency starts a new window. These timings do not measure display scanout or input latency.

Run the portable tests from the repository root with a C11 compiler. They need no SDL, ROM or Metal device.

```sh
out=$(mktemp -d)
cc -std=c11 -O2 -Wall -Wextra -Werror shared/metal_pacing/test_ump.c -o "$out/common"
cc -std=c11 -O2 -Wall -Wextra -Werror macos/pace_test.c -o "$out/port"
"$out/common" && "$out/port"
```

Both tests passed on Apple Silicon, including runs with AddressSanitizer and UndefinedBehaviorSanitizer. Both the SDL and headless Release targets built for arm64. Two headless runs matched the state hashes from the parent commit (`d1bb6a4`) on all 3,600 frames. All three runs reported zero unmapped reads and six unmapped writes (last address `0x408002`). Headless tests bypass Metal. Live display pacing still needs verification on hardware.

## Verified on 12 December 2026

- Apple Silicon, macOS 27.3: ARM64 native executable, no Rosetta.
- Headless test: 3,600 frames, no unmapped reads or writes on that run; generated image and audio files.
- Two graphical startup tests, Metal renderer, game controller database loaded, normal process exit.
- App bundle includes both SDL2-compat and SDL3; loaded libraries verified from the bundle.
- Upstream Linux/Windows auto-updater is disabled on macOS, data kept outside the signed bundle.
- Only the US ROM was compiled and tested. A full playthrough and physical controller input remain untested. The compiler reported a self-comparison warning in generated code.

## Source-only distribution

Build locally with your own legitimately obtained game data. Do not commit the ROM, generated `src/`, build output, extracted data, or test media. The upstream project and third-party notices are retained; game rights belong to their owners. No binary release is included.

## macOS improvements, build 4

- Native About panel with RickDangerous port credit; double-click the game logo to toggle the hidden neon mode.
- ARM64 NEON vector composition, retaining the upstream scalar fallback and original rotation. On the tested M1 Pro, synthetic composition at 1280 × 960 ran 4.81× faster (median of five alternating runs). This measures the composition routine, not total game FPS.
- Regression: 360 tail cases, 10 full synthetic compositions and the 3,600-frame US-ROM run produced identical output, including state hashes, audio and sampled images. Tested LTO with M1 tuning separately (about 2% improvement in a headless microbenchmark); not enabled by default to keep the portable build and avoid marginal gains.

## macOS build 5: animated Easter Egg

Double-click the game logo or the DONPACHI title in the About window to toggle a continuous right-to-left neon scroller featuring RICKDANGEROUS. The animation uses a monotonic clock and is redrawn only while the panel and scroller are visible. The test dispatches the click through the native window, checks the hit target and verifies the changing scroll offset and rendered bitmap.

## Optional frame timer on macOS

Set `DONPACHI_MAC_WAIT=1` to try a one-shot macOS timer during focused gameplay. Leave it unset for normal play. VSync and the board clock (57.55 Hz) are unchanged. During boot, menu use, minimisation, focus loss, replay pause or fast-forward the original wait applies. If timer creation or the wait fails, the port uses SDL for the remaining time. No system or thread priority is changed.

With `DONPACHI_FRAME_STATS=1`, check for `Frame timer: macOS one-shot` before attributing results to the timer. The message confirms first use only. Compare the same replay, display, focus and VSync settings. A frame that has already missed its deadline will not request a sleep.

Run from the checkout root on macOS with a temporary output directory.

```sh
out=$(mktemp -d)
clang -std=gnu11 -O1 -fsanitize=address,undefined shared/mac_wait/test_mac_wait.c -o "$out/wait" && "$out/wait"
clang -std=c11 -O1 -fsanitize=address,undefined macos/pace_test.c -o "$out/pace" && "$out/pace"
```

On an Apple M1 Pro, seven isolated 250-frame checks on the US set reached the same board frame (497) and produced the same rolling image digest. A diagnostic pass confirmed native timer use without VSync. Window focus varied across runs, so these checks establish image parity only. Keep the timer opt-in until a controlled performance comparison is available.

## Optional private updates on macOS

In an update-enabled build, save your progress and open the **DonPachi** menu.

- **Check for Updates…** checks immediately. The default channel is stable.
- **Automatically Check for Updates** enables scheduled checks. It starts off.
- **Include Beta Updates** allows previews alongside stable releases and remembers
  your choice between launches. Turn it off to stop receiving new previews. This
  leaves the current build installed until a newer stable build is available.

Plain builds omit these controls. To enable them in a private build, supply
all three environment variables when running the normal build command.

| Variable | Required value |
| --- | --- |
| `DONPACHI_SPARKLE_FRAMEWORK` | Absolute path to the macOS `Sparkle.framework` inside a local Sparkle 2.x SDK (2.9 or newer) |
| `DONPACHI_SPARKLE_FEED` | Dedicated HTTPS appcast URL for this app, without credentials or query parameters |
| `DONPACHI_SPARKLE_PUBLIC_KEY` | Base64 EdDSA public key corresponding to that feed's signed updates |

Use an increasing positive integer for `DONPACHI_SPARKLE_BUILD`. Leave stable
items untagged and use `beta` for preview items. Sign the appcast, release notes
and archives with the dedicated signing key. Keep it outside the build and
back it up securely. The updater requires a signed feed without a timed fallback
and checks downloaded updates before extraction. No appcast or binaries are
published here. The generated app contains game-specific material and must stay private.

Run `python3 -B macos/test_sparkle_config.py` for offline configuration tests.
With `DONPACHI_SPARKLE_FRAMEWORK` set, run `bash macos/test_update_menu.sh` to
test plain and configured menus, repeated setup, beta persistence across launches
and the automatic check toggle. The test uses disposable app identities and
requires no ROM or private key.

Packaging includes the Sparkle binary when computing the minimum macOS version.
The shared preflight verifies the feed URL, bundle ID, key format, embedded
framework and executable linkage. The final app signature is checked separately.
Test delivery from your private signed feed before distributing an update.
