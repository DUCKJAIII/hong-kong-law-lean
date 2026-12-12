"""Offline tests for locally embedded source texts. Every XML input is synthetic."""

import hashlib
import json
import os
from pathlib import Path
import re
import tempfile
import unittest
from unittest.mock import patch

from scripts import hkel, text_lean


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


# The serializer uses the common subset of ordinary Lean and JSON escapes.
# A JSON decoder reads those literals independently of the Python encoder.
LITERAL = re.compile(r'"(?:[^"\\\x00-\x1f]|\\(?:["\\nrt]|u[0-9a-f]{4}))*"')


class SourceTextTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.output = self.root / "local" / "Input.lean"

    def recover(self, source, meta):
        """Follow the actual page/block/chunk references in the emitted document."""
        lists = {}
        for match in re.finditer(r"(?m)^def (chunks_\d+) : List String :=\n  ", source):
            pieces, _ = json.JSONDecoder().raw_decode(source, match.end())
            self.assertNotIn(match[1], lists)
            self.assertTrue(0 < len(pieces) <= 20)
            for piece in pieces:
                self.assertTrue(0 < len(piece.encode("utf-8")) <= text_lean.CHUNK_BYTES)
            lists[match[1]] = pieces

        blocks = {}
        for name, name_of_list, count in re.findall(
            r"(?m)^def (block_\d+) : Block :=\n  ⟨(chunks_\d+), (\d+), by decide \+kernel⟩$",
            source,
        ):
            self.assertEqual(len(lists[name_of_list]), int(count))
            self.assertNotIn(name, blocks)
            blocks[name] = lists[name_of_list]
        self.assertEqual(len(blocks), len(lists))
        self.assertEqual(len(blocks), meta["blocks"])

        pages = {}
        for name, members in re.findall(
            r"(?m)^def (page_\d+) : List Block :=\n  \[([^\n]+)\]$", source
        ):
            pages[name] = members.split(", ")
            self.assertTrue(0 < len(pages[name]) <= 20)
        order = re.search(r"(?m)^  blocks := List.flatten \[([^\n]+)\]$", source)
        self.assertIsNotNone(order)
        used = [name for page in order[1].split(", ") for name in pages[page]]
        self.assertEqual(used, list(blocks))
        pieces = [s for name in used for s in blocks[name]]
        self.assertEqual(len(pieces), meta["chunks"])
        text = "".join(pieces)
        self.assertEqual(len(text), meta["characters"])
        raw = text.encode("utf-8")
        self.assertEqual(len(raw), meta["bytes"])
        self.assertEqual(digest(raw), meta["sha256"])
        return raw

    def test_exact_xml_with_quotes_controls_unicode_and_false_directives(self):
        raw = (
            '\ufeff<?xml version="1.0" encoding="UTF-8"?>\r\n'
            '<law xml:lang="zh-Hant"><!-- 原文 "quote" /- comment -/ -->\r'
            '<FileName>../Stolen.lean</FileName>'
            '<x>香港𠮷😀\t&amp; &#x4e00; e\u0301 \\x41 \\u2028 \\\\</x>\n'
            '<![CDATA["]\nend Fake\n#eval "injected"\nimport FalseImport\n-- /- -/ \\]]>'
            '<y>\x7f\x85\u200f\u2028\u2029\u202e\u2066\ufeff</y></law>\r\n'
        ).encode("utf-8")
        checked = hkel.inspect_document(raw, "synthetic.xml", {})
        meta = text_lean.write_document(self.output, raw, "A101", "zh-Hant", checked["sha256"])
        source = self.output.read_bytes().decode("utf-8")
        self.assertEqual(self.recover(source, meta), raw)
        self.assertEqual([self.output], list(self.root.rglob("*.lean")))
        self.assertIn(f'namespace {meta["namespace"]}\n', source)
        self.assertIn('chapter := .instrument "A101"', source)
        self.assertIn("language := .traditionalChinese", source)
        self.assertIn(f'fingerprint := ⟨"{digest(raw)}"⟩', source)
        self.assertIn(f"bytes := {len(raw)}\n", source)
        self.assertIn(f'characters := {meta["characters"]}\n', source)
        self.assertEqual((meta["chapter"], meta["language"]), ("A101", "zh-Hant"))
        self.assertEqual((meta["blocks"], meta["chunks"]), (1, 1))
        self.assertNotRegex(source, r"[\r\t\x7f-\x9f\u200f\u2028\u2029\u202e\u2066\ufeff]")
        redacted = LITERAL.sub('""', source)
        for needle in ["injected", "#eval", "end Fake", "FalseImport", "Stolen", "/-", "-/"]:
            self.assertNotIn(needle, redacted)
        self.assertEqual(re.findall(r"(?m)^import .*$", redacted), ["import HKLaw.SourceText"])
        if os.name == "posix":
            self.assertEqual(self.output.stat().st_mode & 0o077, 0)

    def test_boundaries_in_four_byte_character_and_across_pages(self):
        size = text_lean.CHUNK_BYTES
        first = b"<x>" + b"a" * (size - 4)
        raw = first + "😀法".encode() * (size * 401 // 7 + 1) + b"</x>"
        meta = text_lean.write_document(self.output, raw, "374A", "en", digest(raw))
        source = self.output.read_text(encoding="utf-8")
        self.assertGreater(meta["blocks"], 20)
        self.assertIn("def page_000002", source)
        self.assertIn('chapter := .cap "374A"', source)
        self.assertIn("language := .english", source)
        self.assertEqual(self.recover(source, meta), raw)
        self.assertEqual(next(text_lean._chunks(raw)).encode(), first)

    def test_escape_alphabet_includes_controls_outside_xml(self):
        # Invalid XML controls are only tested at the literal encoder layer.
        text = '"\\\n\r\t\b\f' + "".join(chr(n) for n in range(160)) + "𠮷"
        literal = text_lean._lean_string(text)
        self.assertIsNotNone(LITERAL.fullmatch(literal))
        self.assertEqual(json.loads(literal), text)

    def test_instrument_suffix_is_preserved(self):
        raw = b"<instrument/>"
        for code in ("A118A", "A118B", "A217A", "A305A", "A305B", "A305C"):
            with self.subTest(code=code):
                destination = self.root / f"Sample{code}.lean"
                meta = text_lean.write_document(destination, raw, code, "en", digest(raw))
                source = destination.read_text(encoding="utf-8")
                self.assertEqual(meta["chapter"], code)
                self.assertIn(f'chapter := .instrument "{code}"', source)
                self.assertEqual(self.recover(source, meta), raw)

    def test_malformed_data_is_rejected_before_creation(self):
        for raw in [
            b"", b"<x>", b"<x/>\xff", b"<x>\xed\xa0\x80</x>", b"<x>\x00</x>",
            b"<x>\x0b</x>", b"<x/><y/>", b"<x><!-- missing end</x>",
            b"<!DOCTYPE x [<!ENTITY item 'bad'>]><x>&item;</x>",
            b'<?xml version="1.0" encoding="ISO-8859-1"?><x/>',
        ]:
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                text_lean.write_document(self.output, raw, "57", "en", digest(raw))
            self.assertFalse(self.output.exists())

    def test_metadata_and_digest_cannot_modify_source_or_path(self):
        raw = b"<x/>"
        sha = digest(raw)
        for code, language, value in [
            ("../57", "en", sha), ("A101\nend Bad", "zh-Hant", sha),
            ("A118a", "en", sha), ("A118ABC", "en", sha), ("A", "en", sha),
            ('57"\n#eval 1', "en", sha), ("５７", "en", sha), ("", "en", sha),
            ("57", "zh-Hans", sha), ("57", "en\n#eval 1", sha),
            ("57", "en", sha.upper()), ("57", "en", "0" * 64),
            ("57", "en", sha + "\n"), ("57", "en", digest(raw + b"\n")),
        ]:
            with self.subTest(code=code, language=language, value=value), self.assertRaises(ValueError):
                text_lean.write_document(self.output, raw, code, language, value)
        with self.assertRaises(ValueError):
            text_lean.write_document(self.root / "wrong.txt", raw, "57", "en", sha)
        with patch.object(text_lean, "MAX_XML", 1), self.assertRaises(ValueError):
            text_lean.write_document(self.output, raw, "57", "en", sha)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_exclusive_creation_and_failure_cleanup(self):
        raw = b"<x/>"
        args = (self.output, raw, "57", "en", digest(raw))
        with patch.object(text_lean, "_emit", side_effect=OSError("full")), self.assertRaises(OSError):
            text_lean.write_document(*args)
        self.assertFalse(self.output.exists())
        self.output.write_bytes(b"preserve this file")
        with self.assertRaises(FileExistsError):
            text_lean.write_document(*args)
        self.assertEqual(self.output.read_bytes(), b"preserve this file")

    def test_distinct_namespaces_and_deterministic_output(self):
        raw = b"<x/>"
        namespaces = []
        for n, (code, language) in enumerate([
            ("57", "en"), ("57", "zh-Hant"), ("101", "en"), ("A101", "en"), ("57", "en")
        ]):
            destination = self.root / f"Document{n}.lean"
            meta = text_lean.write_document(destination, raw, code, language, digest(raw))
            namespaces.append(meta["namespace"])
        self.assertEqual(len(set(namespaces)), 4)
        self.assertEqual((self.root / "Document0.lean").read_bytes(),
                         (self.root / "Document4.lean").read_bytes())


if __name__ == "__main__":
    unittest.main()
