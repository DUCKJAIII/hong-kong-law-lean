"""Offline release, hierarchy and reproducibility checks."""
from collections import Counter
from copy import deepcopy
import csv
import gzip
import json
from pathlib import Path
import tempfile
import unittest
import xml.etree.ElementTree as ET

from scripts import catalogue, current, lookup, provisions, release

ROOT = current.ROOT


class ReleaseTests(unittest.TestCase):
    def test_english_registry_and_xml_inventory_correspond(self):
        data = catalogue.load()
        self.assertEqual(json.loads(catalogue.saved(data)), data)
        rows = catalogue.records(data)
        self.assertEqual(catalogue.counts(rows), [3174, 3174, 2361, 789, 24, 4, 13, 6, 7])
        self.assertEqual(len({r["number"] for r in rows}), len(rows))
        self.assertEqual(catalogue.url("A118A"), "https://www.elegislation.gov.hk/hk/A118A!en")
        self.assertEqual(catalogue.url("118A"), "https://www.elegislation.gov.hk/hk/cap118A!en")
        for field, value in (("type", "U"), ("number", "a/b"), ("version", "tomorrow"),
                             ("status_code", "9000"), ("archive", "unknown"), ("current", "yes")):
            with self.subTest(field=field):
                broken = deepcopy(data)
                broken["rows"][0][catalogue.FIELDS.index(field)] = value
                with self.assertRaises(ValueError):
                    catalogue.validate(broken)
        data["rows"].append(data["rows"][0])
        with self.assertRaises(ValueError):
            catalogue.validate(data)

    def test_rebuild_index_from_frozen_editions(self):
        inputs = release.frozen_files()
        outputs = release.outputs(inputs)
        for path, value in outputs.items():
            self.assertEqual(value.encode(), path.read_bytes(), path.name)
        info = json.loads(outputs[ROOT / "results/release.json"])
        self.assertEqual(info["verification"]["xml_bytes"], 521542271)
        self.assertEqual(info["archive_bytes"], 1927065291)
        self.assertEqual(info["ref_elements"], 659426)
        for path in [release.EDITION, ROOT / "results/findings.tsv"]:
            with self.subTest(path=path), self.assertRaisesRegex(ValueError, "Changed|stale"):
                release.outputs({**inputs, path: inputs[path] + "extra"})

    def test_no_implicit_pass_after_partial_run(self):
        data = release.frozen_files()
        meta = json.loads(data[release.SOURCES])
        meta["verification"]["xml_verified"] -= 1
        data[release.SOURCES] = release.dumps(meta)
        with self.assertRaisesRegex(ValueError, "recorded run"):
            release.outputs(data)

    def test_reject_negative_counts_alias_and_changed_paths(self):
        text = release.EDITION.read_text(encoding="utf-8")
        header, first = text.splitlines()[:2]
        for field, value in (("section", "-1"), ("member_match", "instrument_without_cap_prefix"),
                             ("file", "texts/../X.lean"), ("sha256", "0"), ("bytes", "0")):
            values = first.split("\t")
            values[release.FIELDS.index(field)] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                release.checked_rows(header + "\n" + "\t".join(values) + "\n")

    def test_metadata_overlap_and_review_routes(self):
        def rows(name):
            with (ROOT / "results" / name).open(encoding="utf-8", newline="") as f:
                return list(csv.DictReader(f, delimiter="\t"))
        observed = rows("findings.tsv")
        releases = rows("release-review.tsv")
        self.assertEqual(len(releases), 719)
        self.assertEqual(Counter(r["check"] for r in observed),
                         release.read(ROOT / "results/findings.json")["grouped_review_items"])
        self.assertEqual(len({(r["chapter"], r["language"]) for r in observed
                              if r["check"] in {"identifier", "docNumber", "main_language", "root_language"}}), 39)
        inactive = rows("inactive-review.tsv")
        self.assertEqual(len(inactive), 60)
        self.assertEqual(sum(int(r["matched"]) for r in inactive), 63)
        self.assertEqual([(r["chapter"], r["where"], r["observed"], r["comparison"]) for r in inactive],
                         [(r["chapter"], r["where"], r["observed"], r["comparison"]) for r in observed
                          if r["check"] == "local_inactive"])
        self.assertEqual({r["chapter"] for r in inactive if r["decision"] == "stale_candidate"}, {"132", "347"})


class StructureTests(unittest.TestCase):
    ordinary = {"current": "true", "status": "InEffect", "status_code": "1", "pencil_marked": "false"}

    def test_nested_section_and_sibling_scopes(self):
        root = ET.fromstring("""<doc><main>
           <section temporalId="s2" status="pending"><content><paragraph temporalId="s2_a" status="operational"/>
             <quotedText><section temporalId="s3"/></quotedText></content></section>
           <section status="operational" temporalId="s2"><td><num>4</num></td></section>
           <content><subsection temporalId="sü&#9;bb"/></content>
        </main></doc>""")
        rows = list(provisions.project(root, self.ordinary, 19))
        self.assertEqual([r[2] for r in rows], ["0", "1", "2", "1", "4", "1"])
        self.assertEqual([r[6] for r in rows], ["unmarked", "checkStatus", "checkStatus",
                                               "operationalPath", "operationalPath", "unmarked"])
        self.assertEqual(rows[-1][4], "s%C3%BC%09bb")
        self.assertEqual([r[4] for r in rows].count("s2"), 2)
        for override in ({"current": "false"}, {"pencil_marked": "true"}, {"status": "NotYetInEffect"},
                         {"status_code": "5"}):
            rows = list(provisions.project(root, {**self.ordinary, **override}, 19))
            self.assertEqual({r[-1] for r in rows}, {"checkEdition"})

    def test_invalid_hierarchy_and_unrecognized_status(self):
        for text in ("<doc/>", "<doc><main/><main/></doc>", '<doc><main status="unknown"/></doc>'):
            with self.subTest(text=text), self.assertRaises(ValueError):
                list(provisions.project(ET.fromstring(text), self.ordinary, 2))

    def test_lookup_keeps_duplicate_labels_in_each_edition(self):
        rows = lookup.matches("122", "s4A_1")
        self.assertEqual(set(rows), {909, 910})
        for result in rows.values():
            self.assertEqual([p[-1]["position"] for p in result["paths"]], [30, 35])
        self.assertEqual(lookup.lean(rows).count("by decide +kernel"), 4)
        self.assertIn("subsection s4A_1", lookup.display(rows, "s4A_1"))
        with self.assertRaises(ValueError):
            lookup.documents("../122")
        with self.assertRaisesRegex(ValueError, "No exact key"):
            lookup.lean(lookup.matches("290", "s27_3"))

    def test_bad_projection_detected_even_if_gzip_is_valid(self):
        summary = release.read(provisions.RESULT)
        with tempfile.TemporaryDirectory() as temp:
            forged = Path(temp) / "table.gz"
            forged.write_bytes(gzip.compress((provisions.HEADER + "1\n").encode()))
            with self.assertRaisesRegex(ValueError, "Changed hierarchy"):
                provisions.inspect(forged, summary)


if __name__ == "__main__":
    unittest.main()
