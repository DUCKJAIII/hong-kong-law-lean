"""Offline checks for exported files and release handoff."""
import base64
import gzip
from pathlib import Path
import tempfile
import unittest

from scripts import privacy_checks as privacy, share


class ShareTests(unittest.TestCase):
    def test_private_data_inside_reading_copies(self):
        def page(data):
            encoded = base64.b64encode(gzip.compress(data, mtime=0))
            return b'<script type="application/octet-stream" id="book-1">' + encoded + b'</script>'

        self.assertEqual(privacy.scan(page(b"public"), "START.html"), 1)
        for sample in [b"sample" + b"@" + b"example.invalid", b"/" + b"home" + b"/example/doc",
                       b"ghp_" + b"z" * 32, b"https://github.com/" + b"test-account/project"]:
            with self.assertRaises(ValueError) as err:
                privacy.scan(page(sample), "START.html", b"test-account")
            self.assertNotIn(sample.decode(), str(err.exception))
        with self.assertRaisesRegex(ValueError, "Duplicate"):
            privacy.scan(page(b"text") * 2, "START.html")
        with self.assertRaisesRegex(ValueError, "Unrecognised"):
            privacy.scan(page(b"text").replace(b"book-1", b"book-1/path"), "START.html")

    def test_private_members_and_metadata(self):
        for path in [".git/HEAD", "folder/../file", "contribute/WORK/a.json", ".DS_Store",
                     "secrets.PEM", "._data", "contribute/outbox/proposal.json", "x/.env.local"]:
            with self.assertRaises(ValueError):
                privacy.check_name(path)
        archive = bytearray(gzip.compress(b"test", mtime=0))
        archive[3] |= 0x08
        with self.assertRaisesRegex(ValueError, "gzip"):
            privacy.scan(bytes(archive), "sources.gz")
        with self.assertRaises(ValueError):
            privacy.scan(b"", "sources.gz")

    def test_handoff_rejects_edited_unknown_and_stale_files(self):
        with tempfile.TemporaryDirectory() as name:
            stage, dest = Path(name) / "stage", Path(name) / "Share"
            stage.mkdir()

            def build(text):
                (stage / "guide").write_text(text, encoding="utf-8")
                (stage / share.SUMS).write_bytes(privacy.sums(stage, ["guide"]))

            build("original")
            share.sync(stage, dest, True)
            build("original")
            share.sync(stage, dest, False)
            build("new")
            with self.assertRaisesRegex(ValueError, "differs"):
                share.sync(stage, dest, False)
            (stage / "guide").write_bytes(b"modified")
            with self.assertRaisesRegex(ValueError, "staged manifest"):
                share.sync(stage, dest, True)
            self.assertEqual((dest / "guide").read_bytes(), b"original")
            build("new")
            (dest / "guide").write_bytes(b"user edit")
            with self.assertRaisesRegex(ValueError, "edited"):
                share.sync(stage, dest, True)
            self.assertEqual((dest / "guide").read_bytes(), b"user edit")
            (dest / "extra").write_bytes(b"user note")
            with self.assertRaisesRegex(ValueError, "Unexpected files"):
                share.sync(stage, dest, True)
            self.assertEqual((dest / "extra").read_bytes(), b"user note")
