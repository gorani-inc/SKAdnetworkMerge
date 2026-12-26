import json
from pathlib import Path
import unittest
from unittest.mock import patch

from generate_licenses import generate, metadata, LOCK, OUTPUT, PACKAGES


class BundledLicenseTests(unittest.TestCase):
    def test_license_metadata_matches_resolved_packages_offline(self):
        pins = json.loads(LOCK.read_text(encoding="utf-8"))["pins"]
        expected = [metadata(item) for item in sorted(pins, key=lambda item: item["identity"])]
        entries = json.loads(OUTPUT.read_text(encoding="utf-8"))
        self.assertIsInstance(entries, list)
        for entry in entries:
            text = entry.pop("licenseText")
            self.assertIsInstance(text, str)
            self.assertTrue(text.strip(), f"Empty license for {entry['id']}")
        self.assertEqual(entries, expected, "Regenerate licenses.json after changing Package.resolved")


def pin(identity, **state):
    return {
        "identity": identity,
        "location": f"https://example.com/{identity}.git",
        "state": {"revision": "0123456789abcdef" * 2 + "01234567", **state},
    }


@patch.dict(PACKAGES, {"alpha": ("Alpha", "MIT", "LICENSE"), "beta": ("Beta", "MIT", "COPYING")}, clear=True)
class LicenseGeneratorTests(unittest.TestCase):
    def test_unknown_package_requires_review(self):
        with self.assertRaisesRegex(ValueError, "Review license metadata for unknown"):
            generate([pin("unknown")], Path("checkouts"))

    @patch("generate_licenses.subprocess.check_output", return_value=b" \n")
    def test_empty_license_rejected(self, read):
        with self.assertRaisesRegex(ValueError, "Empty license for alpha"):
            generate([pin("alpha")], Path("checkouts"))

    @patch("generate_licenses.subprocess.check_output", return_value=b"License text\n")
    def test_order_and_pinned_revision_fallback(self, read):
        branch = pin("beta", branch="main")
        entries = json.loads(generate([branch, pin("alpha", version="1.0.0")], Path("checkouts")))
        self.assertEqual([(e["id"], e["version"]) for e in entries],
                         [("alpha", "1.0.0"), ("beta", "0123456789ab")])
        read.assert_called_with(["git", "show", branch["state"]["revision"] + ":COPYING"],
                                cwd=Path("checkouts/beta"))
