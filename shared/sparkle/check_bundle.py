"""Offline preflight for macOS apps that embed and link Sparkle 2."""
import argparse
import base64
from pathlib import Path
import plistlib
import re
import subprocess
from urllib.parse import urlsplit


def require(condition, message):
    if not condition:
        raise ValueError(message)


def validate_settings(info, bundle_id, feed_url=None):
    require(info.get("CFBundleIdentifier") == bundle_id and bundle_id, "unexpected bundle identifier")
    build = info.get("CFBundleVersion")
    require(isinstance(build, str) and re.fullmatch(r"[0-9]+(?:\.[0-9]+)*", build), "invalid build number")
    url = info.get("SUFeedURL")
    require(isinstance(url, str) and url.isascii() and all(32 < ord(c) < 127 for c in url),
            "missing or invalid feed URL")
    parts = urlsplit(url)
    require(parts.scheme == "https" and parts.hostname and parts.username is None
            and not parts.fragment and "\\" not in url and parts.port != 0, "expected HTTPS feed without credentials")
    require(feed_url is None or feed_url == url, "feed differs from build configuration")
    key = info.get("SUPublicEDKey")
    require(isinstance(key, str) and len(base64.b64decode(key, validate=True)) == 32,
            "expected a base64 Sparkle public key (32 bytes)")
    for name in ("SUEnableAutomaticChecks", "SUAutomaticallyUpdate"):
        require(isinstance(info.get(name, False), bool), name + " must be a boolean")


def check(app, bundle_id, feed_url=None):
    root = app / "Contents"
    info = plistlib.loads((root / "Info.plist").read_bytes())
    validate_settings(info, bundle_id, feed_url)
    name = info.get("CFBundleExecutable")
    require(isinstance(name, str) and name and Path(name).name == name, "invalid executable")
    binary = root / "MacOS" / name
    fw = root / "Frameworks" / "Sparkle.framework"
    for path in (binary, fw / "Sparkle", fw / "Resources/Info.plist"):
        require(path.is_file() and root.resolve() in path.resolve().parents, "missing or external " + path.name)
    sdk = plistlib.loads((fw / "Resources/Info.plist").read_bytes())
    require(sdk.get("CFBundleIdentifier") == "org.sparkle-project.Sparkle" and
            str(sdk.get("CFBundleShortVersionString", "")).startswith("2."), "expected Sparkle 2")
    links = subprocess.check_output(["/usr/bin/otool", "-L", str(binary)], text=True)
    require(re.search(r"^\s*@(rpath|executable_path/\.\./Frameworks)/Sparkle\.framework/(Versions/[^/]+/)?Sparkle\s",
                      links, re.M), "missing embedded Sparkle linkage")
    if "@rpath/Sparkle.framework/" in links:
        commands = subprocess.check_output(["/usr/bin/otool", "-l", str(binary)], text=True)
        require(re.search(r"path @(executable_path|loader_path)/\.\./Frameworks/? ", commands),
                "missing Frameworks runpath")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    parser.add_argument("--bundle-id", required=True)
    parser.add_argument("--feed-url")
    args = parser.parse_args()
    try:
        check(args.app, args.bundle_id, args.feed_url)
    except (OSError, ValueError, plistlib.InvalidFileException, subprocess.CalledProcessError) as error:
        parser.exit(1, f"Sparkle preflight failed: {error}\n")
    print("Sparkle bundle preflight passed. Verify signing and delivery separately.")
