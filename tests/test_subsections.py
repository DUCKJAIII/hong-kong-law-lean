"""Offline tests for the 2014 same-section reference pilot. All prose snippets are synthetic."""
from __future__ import annotations

import json
import unittest

from scripts import subsections as ss


def load():
    return json.loads(ss.SNAPSHOT.read_text(encoding="utf-8"))


def pair(en: str, tc: str):
    return ss.compare({"section": 1, "en": ss.scan(ss.co.normalize(en, "en"), "en"),
                       "tc": ss.scan(ss.co.normalize(tc, "tc"), "tc")})


class ExtractionTests(unittest.TestCase):
    def test_numeric_parent_count_and_abbreviated_paragraphs(self):
        result = pair(
            "(1) See subsections (2)(a), (b) and (3)(d) or (4). See subsection (2). "
            "(2) Two. (3) Three. (4) Four.",
            "(1) 見第（2）(a)、(b)及(3)(d)或(4)款及第(2)款。(2)乙。(3)丙。(4)丁。")
        self.assertEqual(result["differences"], [])
        self.assertEqual(result["en"], [[1, 2], [1, 2], [1, 3], [1, 4]])
        self.assertEqual(result["withheld"], {})

    def test_excludes_headers_and_other_section_syntax(self):
        result = pair(
            "Heading 03/03/2014 Remarks: Subsection (4) is pending. "
            "(1) See section 9(2), (3) and (4) and paragraph (a). (2) See this subsection.",
            "標題03/03/2014附註：第(4)款待定。(1)見第9(2)、(3)和(4)條及(a)段。(2)見本款。")
        self.assertEqual(result["labels"], [1, 2])
        self.assertFalse(result["en"] or result["tc"])

    def test_quotation_masking_and_unbalanced_quotes(self):
        row = pair('(1) “Example. (9) See subsection (7).” (2) End.',
                   '(1)「例子。(9)『見第(7)款』。」(2)完。')
        # The period inside the quote cannot act as a structural boundary.
        self.assertEqual(row["labels"], [1])
        self.assertFalse(row["en"] or row["tc"])
        with self.assertRaisesRegex(ValueError, "unbalanced"):
            ss.scan('(1) “Subsection (2).', 'en')

    def test_paired_filter_for_other_instruments_or_sections(self):
        for en, tc in [
            ("subsection (2) of that section", "第(2)款"),
            ("section 7 (except subsection (2)(a)) of Schedule 1", "附表1第7條(第(2)(a)款除外)"),
            ("subsection (2) of the Sweets Ordinance", "《糖果條例》(第11章)第(2)款"),
            ("subsection (2) of section 42", "第42條第(2)款"),
            ("subsection (2)", "該條第(2)款"),
        ]:
            with self.subTest(en=en):
                row = pair(f"(1) Apply {en}. (2) See subsection (1).",
                           f"(1)適用{tc}。(2)見第(1)款。")
                self.assertIn("1", row["withheld"])
                self.assertEqual(row["en"], [[2, 1]])
                self.assertEqual(row["tc"], [[2, 1]])

    def test_range_and_note_cannot_become_accepted_local_links(self):
        result = pair("(1) See subsections (2) to (4). (2) Two. Note— See subsection (2). "
                      "(3) Three. (4) Four.",
                      "(1)見第(2)至(4)款。(2)乙。附註—見第(2)款。(3)丙。(4)丁。")
        self.assertEqual(result["withheld"]["1"]["en"], ["range"])
        self.assertEqual(result["withheld"]["2"]["tc"], ["note_or_tail"])
        self.assertFalse(result["en"] or result["tc"])

    def test_marker_damage_missing_last_marker_and_unsegmented_references(self):
        for text in ["(1) A. (2 B.", "(1) A. (3) C.", "(1) A. (1) Repeated.", "(1) A."]:
            with self.subTest(text=text):
                self.assertIn("excluded", pair(text, "(1)甲。(2)乙。"))
        self.assertIn("excluded", pair("See subsection (1).", "見第(1)款。"))

    def test_combined_text_schedule_boundary_and_missing_headings(self):
        text = "".join(f"Section: {n} Example heading 03/03/2014 (1) See subsection (1).\n"
                       for n in range(1, 922))
        text += "Schedule: 1 subsection (2)\n"
        text += "".join(f"條： {n} 測試標題 03/03/2014 (1)見第(1)款。\n" for n in range(1, 922))
        text += "附表： 1 第(2)款\n"
        data = ss.extract(text, text)
        for lang in ss.LANGS:
            self.assertEqual(data["sections"][-1][lang]["candidates"], {"1": [1]})
        damaged = ss.extract(text.replace("(1) See", "(1 See", 1), text)
        self.assertEqual(data["fingerprints"], damaged["fingerprints"])
        self.assertNotEqual(data["render_hashes"]["en"], damaged["render_hashes"]["en"])
        with self.assertRaisesRegex(ValueError, "fingerprints"):
            ss.audit(data)
        with self.assertRaisesRegex(ValueError, "boundary"):
            ss.extract(text.replace("Schedule: 1", "Appendix:"), text)
        with self.assertRaisesRegex(ValueError, "ordered"):
            ss.extract(text, text.replace("條： 3 ", "條： 2 "))


class SnapshotTests(unittest.TestCase):
    def test_counts_and_reproducible_projection(self):
        data = load()
        self.assertEqual(ss.render(data), ss.SNAPSHOT.read_text(encoding="utf-8"))
        report = ss.audit(data)
        self.assertEqual([report[k] for k in ("sections", "paired_numbered_sections",
                                              "paired_unnumbered_sections", "paired_labels")],
                         [921, 776, 141, 3333])
        for lang, occurrences, links in [("en", 1986, 1857), ("tc", 2003, 1858)]:
            self.assertEqual(report[lang], {
                "source_sections": 573, "source_subsections": 1349,
                "occurrences": occurrences, "distinct_links": links, "unresolved": []})
        self.assertEqual(report["shared_links"], 1855)
        self.assertEqual(report["shared_reciprocal_pairs"], 152)
        self.assertEqual(report["shared_reciprocal_sections"], 78)

    def test_scope_and_structure_exceptions_are_preserved(self):
        report = ss.audit(load())
        self.assertEqual(set(report["excluded_sections"]), {"73", "116", "300", "341"})
        for n, lang, damaged in [(73, "en", 3), (116, "en", 3), (300, "tc", 2), (341, "tc", 10)]:
            self.assertEqual(report["excluded_sections"][str(n)][lang]["damaged"], [damaged])
        self.assertEqual([(row["section"], row["source"]) for row in report["withheld_sources"]],
                         [(5, 3), (85, 1), (170, 3), (360, 2), (750, 6), (751, 1), (774, 3)])

    def test_repetition_and_different_target_sets(self):
        report = ss.audit(load())
        self.assertEqual(report["difference_counts"], {"targets": 5, "multiplicity": 13})
        targets = {(r["section"], r["source"]): (r["en"], r["tc"])
                   for r in report["differences"] if r["kind"] == "targets"}
        self.assertEqual(targets, {(219, 2): ([], [1]), (262, 2): ([], [1]),
                                   (303, 1): ([4], [3, 4]), (369, 3): ([1], []), (388, 4): ([3], [])})
        repeated = next(r for r in report["differences"] if r["section"] == 445)
        self.assertEqual((repeated["en"], repeated["tc"]), ([1, 2], [1, 1, 2, 2]))

    def test_missing_target_checked_even_if_languages_agree(self):
        data = load()
        for lang in ss.LANGS:
            data["sections"][0][lang]["candidates"] = {"1": [3, 3]}
        report = ss.audit(data)
        self.assertEqual(report["en"]["unresolved"], [[1, 1, 3]])
        self.assertEqual(report["tc"]["unresolved"], [[1, 1, 3]])
        self.assertFalse(any(r["section"] == 1 for r in report["differences"]))

    def test_invalid_records_fail_closed(self):
        for change in [
            lambda d: d["sections"].pop(),
            lambda d: d.update(edition="2026"),
            lambda d: d["fingerprints"].update(en="0" * 64),
            lambda d: d["sections"][0]["en"].update(candidates={"9": [1]}),
            lambda d: d["sections"][0]["tc"].update(candidates={"1": [False]}),
            lambda d: d["sections"][0]["en"].update(guards={"1": ["unknown"]}),
            lambda d: d["sections"][4]["en"].update(guards={"3": ["unknown"]}),
        ]:
            data = load()
            change(data)
            with self.assertRaises(ValueError):
                ss.audit(data)


if __name__ == "__main__":
    unittest.main()
