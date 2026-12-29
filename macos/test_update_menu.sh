#!/bin/bash
# Test the production Cocoa menu under isolated bundle identifiers. No game data.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
framework="${DONPACHI_SPARKLE_FRAMEWORK:?Point to a local Sparkle 2.9+ framework}"
export DONPACHI_SPARKLE_FEED=https://example.invalid/donpachi/appcast.xml
export DONPACHI_SPARKLE_PUBLIC_KEY="$(openssl rand -base64 32)"
export DONPACHI_SPARKLE_BUILD=1
for mode in plain unconfigured configured; do
    app="$tmp/$mode.app"
    id="org.example.donpachi-check-$(uuidgen)"
    mkdir -p "$app/Contents/"{MacOS,Frameworks}
    args=(-framework Cocoa)
    if [[ "$mode" != plain ]]; then
        args+=(-DDONPACHI_WITH_SPARKLE=1 -F"$(dirname "$framework")" -framework Sparkle
               -Wl,-rpath,@executable_path/../Frameworks)
        ditto "$framework" "$app/Contents/Frameworks/Sparkle.framework"
    fi
    clang "${args[@]}" macos/about.m macos/test_update_menu.m -o "$app/Contents/MacOS/MenuCheck"
    plist="$app/Contents/Info.plist"
    python3 -B - "$id" "$plist" <<'PY'
from pathlib import Path
import plistlib, sys
info = dict(CFBundleIdentifier=sys.argv[1], CFBundleExecutable="MenuCheck", CFBundleName="MenuCheck",
            CFBundlePackageType="APPL", CFBundleVersion="1", CFBundleShortVersionString="1.0")
Path(sys.argv[2]).write_bytes(plistlib.dumps(info))
PY
    if [[ "$mode" == configured ]]; then
        python3 -B macos/sparkle_config.py "$plist"
        python3 -B shared/sparkle/check_bundle.py "$app" --bundle-id "$id" --feed-url "$DONPACHI_SPARKLE_FEED"
    fi
    codesign --force --sign - "$app"
    "$app/Contents/MacOS/MenuCheck"
    if [[ "$mode" == configured ]]; then
        "$app/Contents/MacOS/MenuCheck" relaunch
    fi
    codesign --verify --deep --strict "$app"
done
