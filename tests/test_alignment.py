"""Bind the 30 reviewed rows to the observation table. Optionally replay the 32 XML inputs."""

from collections import Counter, defaultdict
import csv
import hashlib
import json
import os
from pathlib import Path
import unittest
import zipfile

from scripts import current, findings, hkel, scan

RESULTS = Path(__file__).resolve().parents[1] / "results"
RELEASE = "a06088fd2679d2bf48262ac6"


def read(name):
    with (RESULTS / name).open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f, delimiter="\t"))


def printed_index(root):
    """Index printed paths in document order. Keep the two blank nodes in the reverse map."""
    printed, keys = defaultdict(list), defaultdict(list)
    stack = [(root.find("{*}main"), "")]
    while stack:
        node, path = stack.pop()
        tag = hkel.local(node.tag)
        if tag in scan.OMIT:
            continue
        if tag in scan.LEVELS:
            path = scan.printed_path(tag, node, path)
            key = node.get("temporalId")
            printed[path].append(key)
            keys[key].append(path or ("unparsed" if scan.inner(node) else "empty"))
        stack.extend((child, path) for child in reversed(node))
    return printed, keys


class AlignmentTests(unittest.TestCase):
    def test_one_row_per_group(self):
        review = read("alignment-review.tsv")
        observations = [r for r in read("findings.tsv") if r["check"] == "different_local"]
        fields = ("chapter", "where", "observed", "comparison", "count")
        self.assertEqual([tuple(r[f] for f in fields) for r in review],
                         [tuple(r[f] for f in fields) for r in observations])
        self.assertEqual(len({(r["chapter"], r["where"], r["observed"]) for r in review}), 30)
        self.assertEqual(len({(r["chapter"], r["observed"]) for r in review}), 22)
        self.assertEqual(len({r["chapter"] for r in review}), 16)
        self.assertEqual(Counter(r["route"] for r in review),
                         dict(shared_key=15, other_key=9, empty_duplicate=5, former_text=1))
        self.assertEqual([r["chapter"] for r in review if r["route"] == "former_text"], ["122"])
        for r in review:
            self.assertTrue(r["basis"])
            for lang in ("en", "tc"):
                self.assertEqual(r[lang + "_labels"].split(",").count(r["observed"]), 1)

    def test_pinned_release(self):
        self.assertEqual(json.loads((RESULTS / "findings.json").read_text(encoding="utf-8"))["release"],
                         RELEASE)
        if directory := os.environ.get("HKLAW_ALIGNMENT_DIR"):
            self.replay(Path(directory))

    def replay(self, directory):
        audit = json.loads((directory / "complete/audit.json").read_text(encoding="utf-8"))
        self.assertEqual(current.release_id(audit["sources"]), RELEASE)
        cases = defaultdict(list)
        for r in read("alignment-review.tsv"):
            cases[r["chapter"]].append(r)
        for cap, group in cases.items():
            for lang, col, pos in (("en", "en", 0), ("zh-Hant", "tc", 1)):
                entry = audit["chapters"][cap][lang]
                self.assertIn(entry["archive"], hkel.archive_names(lang, "all"))
                with zipfile.ZipFile(directory / "raw" / entry["archive"]) as archive:
                    info = hkel.xml_members(archive)[entry["filename"]]
                    self.assertEqual(info.filename, entry["member"])
                    raw = archive.read(info)
                self.assertEqual(hashlib.sha256(raw).hexdigest(), entry["sha256"])
                doc = scan.inspect(raw, entry, lang)
                printed, keys = printed_index(hkel.parse_xml(raw, entry["filename"]))
                for r in group:
                    target, source = r["observed"], r["where"]
                    self.assertEqual(entry["version"][:10], r["version"])
                    self.assertEqual(findings.status_of(doc, target), r["comparison"].split(" / ")[pos])
                    self.assertEqual(keys[source], [r["printed_source"]])
                    self.assertEqual(printed[target], [r[col + "_key"]])
                    self.assertEqual(keys[r[col + "_key"]], r[col + "_labels"].split(","))
                    self.assertTrue(any(src == source and dst == target and not veto
                                        for src, _, _, dst, veto in doc["plain"]))
