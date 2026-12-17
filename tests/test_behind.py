import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import behind  # noqa: E402


def lock(**versions):
    return {"contents": {"packages": [{"architecture": a, "name": n.replace("_", "-"), "version": v}
                                      for a in ("x86_64", "aarch64") for n, v in versions.items()]}}


ISSUE = {"title": "CVE-1 in nodejs-24", "body": (
    "The re-scan found CVE-1 (High) in `nodejs-24 24.22.3-r2`.\n\nImages: `ghcr.io/jaturu/mongosh:2.14`.\n\n"
    "Fixed in 24.24.0-r0. An exception rebuild with the images workflow picks it up.\n")}


class Behind(unittest.TestCase):
    def test_changed_lists_updates_additions_and_removals(self):
        got = behind.changed(lock(glibc="2-r1", gone="1-r0", same="1-r0"), lock(glibc="2-r2", new="1-r0", same="1-r0"))
        self.assertEqual(got, {"glibc": "2-r2", "gone": "", "new": "1-r0"})

    def test_nothing_changed(self):
        self.assertEqual(behind.changed(lock(a="1"), lock(a="1")), {})

    def test_fix_needs_the_fixed_version(self):
        self.assertEqual(behind.fixes([ISSUE], "mongosh:2.14", {"nodejs-24": "24.23.0-r0"}), [])
        self.assertEqual(behind.fixes([ISSUE], "mongosh:2.14", {"nodejs-24": "24.24.0-r0"}), ["CVE-1 in nodejs-24"])

    def test_fix_ignores_other_images_and_packages(self):
        self.assertEqual(behind.fixes([ISSUE], "mongod:8.0", {"nodejs-24": "24.24.0-r0"}), [])
        self.assertEqual(behind.fixes([ISSUE], "mongosh:2.14", {"glibc": "99"}), [])

    def test_due(self):
        self.assertFalse(behind.due(30, {}, []))
        self.assertFalse(behind.due(6, {"a": "2"}, []))
        self.assertTrue(behind.due(7, {"a": "2"}, []))
        self.assertTrue(behind.due(0, {"a": "2"}, ["CVE-1"]))


if __name__ == "__main__":
    unittest.main()
