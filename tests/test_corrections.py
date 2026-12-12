"""Historical amendment fragments, amended forms and synthetic negative controls."""

from __future__ import annotations

import hashlib
import json
import subprocess
import sys
import tempfile
import unittest
import zipfile
from itertools import product
from pathlib import Path

from scripts import corrections as c


class CorrectionsTests(unittest.TestCase):
    def test_registered_designs_cap522a_s20_2(self):
        # The committee verified that the English text already referred to 33.
        before = c.numbers("section 33", "第34條", aligned=True)
        amended = c.numbers("section 33", "第33條", aligned=True)
        control = c.numbers("section 34", "第34條", aligned=True)
        self.assertEqual(before, {"status": "flag", "reason": "different_paths"})
        self.assertEqual(amended["status"], "no_match")
        self.assertEqual(control["status"], "no_match")

    def test_matching_requires_alignment_and_a_complete_single_path(self):
        for aligned in (None, False):
            self.assertEqual(c.numbers("33", "第34條", aligned)["status"], "unassessed")
        en = "s. 6A(1)(a)"
        self.assertEqual(c.numbers(en, "第 ６A （１）（a）條", True)["status"], "no_match")
        self.assertEqual(c.numbers(en, "第6A(1)(b)條", True)["status"], "flag")
        for left, right in (("section 33 or 34", "第33條"), ("33²", "第33條"),
                            ("33", "第33至34條"), ("33", "第3 4條"), ("33", None),
                            ("ss. 33, 34", "第33條"), ("Cap. 33", "第34條")):
            with self.subTest(left=left, right=right):
                self.assertEqual(c.numbers(left, right, True)["status"], "unassessed")

    def test_sex_discrimination_cap480_s46_3(self):
        en = ["that act", "acts of that description"]
        before = c.acts(en, ["該作為", "該作為，"], aligned=True)
        amended = c.acts(en, ["該作為", "該類別的作為，"], aligned=True)
        control = c.acts(["that act", "that act"], ["該作為", "該作為"], aligned=True)
        self.assertEqual(before, {"status": "flag", "reason": "different_scope", "positions": [2]})
        self.assertEqual(amended["status"], "no_match")
        self.assertEqual(control["status"], "no_match")
        # Replacing every occurrence wrongly changes the first one.
        self.assertEqual(c.acts(en, ["該類別的作為"] * 2, True)["positions"], [1])

    def test_distinct_meanings_remain_ordered(self):
        meanings = [("that act", "該作為"), ("acts of that description", "該類別的作為")]
        for a, b, c1, d in product(range(2), repeat=4):
            en = [meanings[a][0], meanings[b][0]]
            tc = [meanings[c1][1], meanings[d][1]]
            out = c.acts(en, tc, aligned=True)
            self.assertEqual(out["status"], "flag" if (a, b) != (c1, d) else "no_match")
            self.assertEqual(out.get("positions", []),
                             [i for i, mismatch in enumerate((a != c1, b != d), 1) if mismatch])
        self.assertEqual(c.acts(en, tc)["status"], "unassessed")
        self.assertEqual(c.acts(en, ["該作為"], True)["status"], "unassessed")
        self.assertEqual(c.acts(en, ["該作為", "其他"], True)["status"], "unassessed")

    def test_matrimonial_cap192_s10_1_a(self):
        # Minimal reviewed branch for this comparison, not a transcription of s.6.
        before = c.level("6(a)", ["6(1)(a)"], layout_checked=True)
        amended = c.level("6(1)(a)", ["6(1)(a)"], layout_checked=True)
        control = c.level("6(a)", ["6(a)", "6(1)(a)"], layout_checked=True)
        self.assertEqual(before, {"status": "flag", "reason": "possible_skipped_subsection",
                                  "candidates": ["6(1)(a)"]})
        self.assertEqual(amended["status"], "no_match")
        self.assertEqual(control["status"], "no_match")

    def test_multiple_leads_are_retained_and_uncertain_layout_is_withheld(self):
        paths = ["6(3)(a)", "6(1)(a)", "6(2)(b)"]
        self.assertEqual(c.level("6(a)", paths, True)["candidates"], ["6(1)(a)", "6(3)(a)"])
        for checked in (None, False):
            self.assertEqual(c.level("6(a)", paths, checked)["status"], "unassessed")
        for branch in ([], ["7(1)(a)"], ["6(1)(b)"], ["6(1)(a)", "6("], None):
            self.assertEqual(c.level("6(a)", branch, True)["status"], "unassessed")
        self.assertEqual(c.level("6(2)(a)", paths, True)["status"], "unassessed")

    def test_discovery_bay_cap520a_s8_2_b(self):
        # Falsity of the classification comes from the committee record.
        before = c.label("(Cap. 358 sub. leg.)", is_subsidiary=False)
        amended = c.label("", is_subsidiary=False)
        control = c.label("(Cap. 358 sub. leg.)", is_subsidiary=True)
        self.assertEqual(before, {"status": "flag", "reason": "incompatible_document_type"})
        self.assertEqual(amended["status"], "no_match")
        self.assertEqual(control["status"], "no_match")
        self.assertEqual(c.label("（第 358 章，附屬法例）", False), before)

    def test_document_type_cannot_be_inferred_from_label(self):
        for text, evidence in product([None, "", "(Cap. 358 sub. leg.)"], [None, False, True]):
            expected = ("no_match" if text == "" else
                        "unassessed" if text is None or evidence is None else
                        "no_match" if evidence else "flag")
            self.assertEqual(c.label(text, evidence)["status"], expected)
        for unsupported in (" ", "(Cap. 358)", "Technical memorandum", "Cap. 358 sub. leg."):
            self.assertEqual(c.label(unsupported, False)["status"], "unassessed")

    def test_default_report_replays_each_variation(self):
        proc = subprocess.run([sys.executable, "-B", c.__file__], check=True, capture_output=True, text=True)
        data = json.loads(proc.stdout)
        self.assertEqual(data["scope"], "historical_regressions")
        self.assertEqual(data["legal_assessment"], "not_performed")
        self.assertEqual(len(data["results"]), 12)
        self.assertEqual({(r["check"], r["version"]): r["status"] for r in data["results"]},
                         {(key, version): "flag" if version == "before" else "no_match"
                          for key in ("numbers", "acts", "level", "label")
                          for version in ("before", "amended", "control")})
        for row in data["results"]:
            self.assertEqual(row["source"] == "synthetic", row["version"] == "control")

    def test_custom_excerpts_and_invalid_evidence(self):
        cmd = [sys.executable, "-B", c.__file__, "--input", "-"]
        row = {"source": "example", "version": "v1", "check": "numbers",
               "facts": {"en": "section 17", "tc": "第18條"}}
        proc = subprocess.run(cmd, input=json.dumps([row]), capture_output=True, text=True, check=True)
        data = json.loads(proc.stdout)
        self.assertEqual(data["scope"], "selected_excerpts")
        self.assertEqual(data["results"], [{**row, "status": "unassessed",
                                            "reason": "need_aligned_single_citations"}])
        for invalid in (None, {}, {**row, "check": "unknown"}, {**row, "source": ""},
                        {**row, "facts": {}}, {**row, "facts": {**row["facts"], "extra": 1}},
                        {**row, "facts": {**row["facts"], "aligned": 1}}):
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                c.review(invalid)
        bad = subprocess.run(cmd, input="[]", capture_output=True, text=True)
        self.assertEqual(bad.returncode, 2)
        self.assertEqual(bad.stdout, "")
        self.assertNotIn("Traceback", bad.stderr)


class CurrentCorrectionsTests(unittest.TestCase):
    """Tiny synthetic releases use real HKLM selectors, never real chapter bodies."""

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.directory = Path(temp.name)

    def release(self, lang, *, before=False, date="2025-09-01"):
        en = lang == "en"
        tc_number = 34 if before else 33
        second = "該作為" if before else "該類別的作為"
        reference = "6(a)" if before else "6(1)(a)"
        memorandum = ("Technical Memorandum Standards for Effluents Discharged into Drainage and "
                      "Sewerage Systems, Inland and Coastal Waters" if en else
                      "《技術備忘錄：排放入排水及排污系統、內陸及海岸水域的流出物的標準》")
        claim = (" (Cap. 358 sub. leg.)" if en else "(第358章，附屬法例)") if before else ""
        snippets = {
            "522A": ("subsection", "s20_2", "<ref>Section 33(2)</ref> to (4) ... <ref>section 33</ref>"
                     if en else f"第33(2)至(4)條 ... <ref>第{tc_number}條</ref>"),
            "480": ("subsection", "s46_3", "that act, or acts of that description"
                    if en else f"該作為或{second}"),
            "192": ("paragraph", "s10_1_a", f"<ref>5</ref> <ref>{reference}</ref> <ref>8</ref>"),
            "520A": ("paragraph", "s8_2_b", memorandum + claim + ("." if en else "內")),
        }
        branch = ('<section temporalId="s6"><subsection temporalId="s6_1" name="1">'
                  '<paragraph temporalId="s6_1_a" name="a"/></subsection></section>')
        dataset, chapters = [], []
        for group, numbers in (("1-300", ["192"]), ("301-600", ["480", "520A", "522A"]),
                               ("601-end", []), ("instruments", [])):
            archive, = c.hkel.archive_names(lang, group)
            path = self.directory / archive
            if numbers:
                with zipfile.ZipFile(path, "w") as z:
                    for n in numbers:
                        tag, tid, body = snippets[n]
                        root, kind = ("subLeg", "S") if n.endswith("A") else ("ordinance", "O")
                        folder = f"cap_{n}_{lang}_c"
                        filename = f"cap_{n}_{date.replace('-', '')}000000_{lang}_c.xml"
                        doc = f"""<{root} xmlns="urn:test" xml:lang="{'en' if en else 'zh-Hant-HK'}">
                          <toc><{tag} temporalId="{tid}"/></toc>
                          <main>{branch if n == '192' else ''}
                          <{tag} temporalId="{tid}"><content>{body}
                          <sourceNote>that act 該作為 <ref>section 34</ref><ref>6(a)</ref></sourceNote>
                          </content></{tag}></main></{root}>"""
                        z.writestr(f"{folder}\\{filename}", doc.encode())
                        chapters.append(f"""<Chapter><CapNo>{n}</CapNo><LegislationType>{kind}</LegislationType>
                          <Version><VersionDate isCurrentVersion="true" statusCode="1"
                           statusCategory="InEffect">{date}</VersionDate>
                          <DataResourceURL>{c.hkel.BASE}{archive}</DataResourceURL>
                          <FileLocation>{folder}</FileLocation><FileName>{filename}</FileName>
                          </Version></Chapter>""")
            data = path.read_bytes() if numbers else b""
            dataset.append(f'<DataResource url="{c.hkel.BASE}{archive}" fileSize="{len(data)}" '
                           f'sha256="{hashlib.sha256(data).hexdigest()}"/>')
        listing = (f'<Listing lang="{lang}" pointOfTime="c"><DataSet>{"".join(dataset)}</DataSet>'
                   f'{"".join(chapters)}</Listing>')
        (self.directory / c.hkel.listing_name(lang)).write_text(listing, encoding="utf-8")

    def test_eight_xml_nodes_before_and_after_with_source_note_and_toc_decoys(self):
        for before in (True, False):
            for lang in c.hkel.LANGUAGES:
                self.release(lang, before=before)
            proc = subprocess.run([sys.executable, "-B", c.__file__, "--current", self.directory],
                                  text=True, capture_output=True, check=True)
            report = json.loads(proc.stdout)
            self.assertEqual(report["scope"], "selected_current_nodes")
            self.assertEqual((report["verified_archives"], report["extracted_nodes"]), (4, 8))
            self.assertNotIn("Technical Memorandum", proc.stdout)
            self.assertNotIn("該作為", proc.stdout)
            results = {r["chapter"]: r for r in report["results"]}
            self.assertEqual(set(results), {"522A", "480", "520A", "192"})
            self.assertEqual({r["status"] for r in results.values()}, {"flag" if before else "no_match"})
            if before:
                self.assertEqual(results["480"]["positions"], [2])
                self.assertEqual(results["192"]["candidates"], ["6(1)(a)"])
            else:
                self.assertEqual(results["522A"]["signals"], {"en": "33", "zh-Hant": "33"})
                self.assertEqual(results["520A"]["signals"], {"en": False, "zh-Hant": False})

    def test_version_mismatch_withheld_and_archive_tampering_rejected(self):
        self.release("en")
        self.release("zh-Hant", before=True, date="2025-09-02")
        report = c.audit_current(self.directory)
        self.assertEqual({r["reason"] for r in report["results"]}, {"unaligned_versions"})
        archive, = c.hkel.archive_names("en", "301-600")
        with (self.directory / archive).open("ab") as stream:
            stream.write(b"changed")
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            c.audit_current(self.directory)

    def test_unknown_missing_or_ambiguous_passage_is_withheld(self):
        node = '<subsection temporalId="s20_2"><content><ref>section 33</ref></content></subsection>'
        for xml in ("", node * 2, f"<quotedStructure>{node}</quotedStructure>",
                    node.replace("section 33", "sections 33 to 34"),
                    node.replace("<ref>", '<ref href="/hk/cap1">')):
            root = c.hkel.parse_xml(f"<main>{xml}</main>".encode(), "test")
            self.assertIsNone(c._extract(root, "522A", "en"))
        root = c.hkel.parse_xml(b'<main><paragraph temporalId="s8_2_b"><content>Different '
                                b'Technical Memorandum.</content></paragraph></main>', "test")
        self.assertIsNone(c._extract(root, "520A", "en"))
        self.assertEqual(c._joint("label", "", None)["status"], "unassessed")


if __name__ == "__main__":
    unittest.main()
