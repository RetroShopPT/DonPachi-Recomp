"""Configure a private macOS build. No updater is enabled by default."""
import base64
import os
from pathlib import Path
import plistlib
import sys
from urllib.parse import urlsplit


def settings(env):
    framework, feed, key = [env.get("DONPACHI_SPARKLE_" + name, "")
                            for name in ("FRAMEWORK", "FEED", "PUBLIC_KEY")]
    if not any((framework, feed, key)):
        return {}
    sdk = Path(framework)
    if (not sdk.is_absolute() or sdk.name != "Sparkle.framework"
            or not (sdk / "Sparkle").is_file()
            or not (sdk / "Headers/Sparkle.h").is_file()):
        raise ValueError("Provide the absolute path to the macOS Sparkle 2 framework")
    try:
        version = plistlib.loads((sdk / "Resources/Info.plist").read_bytes())["CFBundleShortVersionString"]
        major, minor = map(int, version.split(".")[:2])
    except (AttributeError, OSError, KeyError, TypeError, ValueError, plistlib.InvalidFileException) as exc:
        raise ValueError("Cannot verify the Sparkle SDK version") from exc
    if major != 2 or minor < 9:
        raise ValueError("Signed feeds require Sparkle 2.9 or later in the 2.x series")
    url = urlsplit(feed)
    if (url.scheme != "https" or not url.hostname or url.username is not None
            or url.query or url.fragment or any(c.isspace() for c in feed)):
        raise ValueError("Provide an HTTPS appcast URL without embedded credentials or tokens")
    if len(base64.b64decode(key, validate=True)) != 32:
        raise ValueError("Expected a base64-encoded Sparkle public key")
    info = {"SUFeedURL": feed, "SUPublicEDKey": key, "SUEnableAutomaticChecks": False,
            "SUAutomaticallyUpdate": False, "SUSendProfileInfo": False,
            "SURequireSignedFeed": True, "SUVerifyUpdateBeforeExtraction": True,
            "SUSignedFeedFailureExpirationInterval": 0}
    if "DONPACHI_SPARKLE_BUILD" in env:
        build = env["DONPACHI_SPARKLE_BUILD"]
        if not (build.isascii() and build.isdigit() and int(build) > 0):
            raise ValueError("Expected a positive build number")
        info["CFBundleVersion"] = build
    return info


if __name__ == "__main__":
    try:
        extra = settings(os.environ)
        if extra and len(sys.argv) == 2:
            plist = Path(sys.argv[1])
            info = plistlib.loads(plist.read_bytes())
            info.update(extra)
            plist.write_bytes(plistlib.dumps(info))
    except ValueError as exc:
        sys.exit(f"Sparkle configuration: {exc}")
