# DonPachi on Apple Silicon (macOS ARM64)

Unofficial macOS port by RickDangerous, based on CapsLock4284's DonPachi-Recomp v0.19.2 (commit `01ca47c82823a45471b357df8cffcf4a95714424`). Original game: CAVE / Atlus, 1995. All upstream credits and notices remain in place. The project's own code is BSD-3-Clause per the upstream notices.

## Local build

Requires an Apple Silicon Mac, Xcode Command Line Tools, Homebrew, Python 3.10 or later, CMake, Ninja, SDL2-compat and SDL3, and your own US MAME ROM set (`donpachi.zip`). No ROM, generated source, game assets or precompiled game executable is distributed here.

```sh
brew install cmake ninja python sdl2-compat sdl3
git clone --recurse-submodules -b macos-arm64 https://github.com/RetroShopPT/DonPachi-Recomp.git
cd DonPachi-Recomp
bash macos/build.sh /path/to/donpachi.zip
open build/macos-package/DonPachi.app
```

On first launch, provide the same ROM through the ROM drop window. Game data, settings and saves are stored in `~/Library/Application Support/DonPachi/`. You can copy the app to Applications. The app bundles the SDL libraries and uses a local ad-hoc signature; it is not notarized. The required macOS version depends on the compiler SDK and linked libraries; the tested build requires macOS 27.2 or newer.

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
