"""Offline build configuration tests. No SDK, ROM or user profile required."""
import base64
from pathlib import Path
import tempfile
import unittest

from sparkle_config import settings


class SparkleTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        sdk = Path(tmp.name) / "Sparkle.framework"
        (sdk / "Headers").mkdir(parents=True)
        (sdk / "Headers/Sparkle.h").touch()
        (sdk / "Sparkle").touch()
        self.env = dict(DONPACHI_SPARKLE_FRAMEWORK=str(sdk),
                        DONPACHI_SPARKLE_FEED="https://updates.example.invalid/appcast.xml",
                        DONPACHI_SPARKLE_PUBLIC_KEY=base64.b64encode(bytes(range(32))).decode())

    def test_default(self):
        self.assertEqual(settings({}), {})

    def test_manual(self):
        opts = settings(self.env)
        self.assertEqual(opts["SUFeedURL"], self.env["DONPACHI_SPARKLE_FEED"])
        self.assertEqual(opts["SUPublicEDKey"], self.env["DONPACHI_SPARKLE_PUBLIC_KEY"])
        for key in ("SUEnableAutomaticChecks", "SUAutomaticallyUpdate", "SUSendProfileInfo"):
            self.assertIs(opts[key], False)

    def test_build(self):
        opts = settings(dict(self.env, DONPACHI_SPARKLE_BUILD="6"))
        self.assertEqual(opts["CFBundleVersion"], "6")
        for build in ("0", "-1", "beta"):
            with self.subTest(build=build), self.assertRaises(ValueError):
                settings(dict(self.env, DONPACHI_SPARKLE_BUILD=build))

    def test_partial(self):
        for key in self.env:
            with self.subTest(key=key), self.assertRaises(ValueError):
                settings({**self.env, key: ""})

    def test_bad_key(self):
        for key in ("not-base64", "YQ=="):
            with self.subTest(key=key), self.assertRaises(ValueError):
                settings(dict(self.env, DONPACHI_SPARKLE_PUBLIC_KEY=key))

    def test_invalid_urls(self):
        for url in ("http://example.invalid", "https:///empty", "https://u@example.invalid",
                    "https://example.invalid/?access=abc", "https://example.invalid/a b"):
            with self.subTest(url=url), self.assertRaises(ValueError):
                settings(dict(self.env, DONPACHI_SPARKLE_FEED=url))


if __name__ == "__main__":
    unittest.main()
