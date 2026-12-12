"""Small source-level counterexamples. No external archives are needed for these tests."""

import csv
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
import xml.etree.ElementTree as ET

from scripts import paired


def scope(text, number="1", definition=None):
    body = f'<paragraph temporalId="s8_1"><num>({number})</num>{text}</paragraph>'
    if definition is not None:
        body = f'<def>{definition}{body}</def>'
    root = ET.fromstring('<doc xmlns="urn:test"><main><section status="operational" temporalId="s8">'
                         '<num>8.</num>' + body + '</section></main></doc>')
    return paired.scopes(root, {"s8_1"})["s8_1"]


class PairedTests(unittest.TestCase):
    def test_reference_can_end_before_the_visible_text(self):
        en = scope("<ref>section 11</ref>(7)")
        tc = scope("<ref>第11(7)條</ref>")
        self.assertEqual(paired.route(en, tc, "11", "11(7)"), "same_tokens")
        self.assertEqual(en.tokens, {"11(7)": 1})

    def test_parts_enumerated_with_different_tag_boundaries(self):
        en = scope("<ref>Parts 2A</ref> and <ref>3AA</ref>")
        tc = scope("<ref>第2A</ref>及<ref>3AA部</ref>")
        self.assertEqual(paired.route(en, tc, "3AA", "2A"), "same_tokens")

    def test_repeated_mentions_have_different_counts(self):
        en = scope("<ref>section 5</ref> and 8 and 8")
        tc = scope("第5條及<ref>第8條</ref>")
        self.assertEqual(paired.route(en, tc, "5", "8"), "both_present")

    def test_nested_sources_and_editorial_text_do_not_leak(self):
        en = scope('<ref href="hk/cap3">3</ref><ref idref="id">4</ref>'
                   '<note><ref>19</ref></note><ref>6</ref>'
                   '<subparagraph><ref>7</ref></subparagraph> 8')
        self.assertEqual(en.signatures, ["6"])
        self.assertNotIn("7", en.tokens)
        self.assertNotIn("19", en.tokens)
        self.assertIn("8", en.tokens)

    def test_distinct_terms_at_same_id_need_alignment(self):
        en = scope("<ref>section 2(1)</ref>", definition="<leadIn><term>dentist</term></leadIn>")
        tc = scope("<ref>(1)(b)(ii)</ref>", definition="<term>subsequent conviction</term>")
        self.assertEqual(paired.route(en, tc, "2(1)", "(1)(b)(ii)"), "check_definition")

    def test_matched_definition_ignores_headword_order(self):
        en = scope("<ref>section 481(1)</ref>", definition="<term>specified record</term><term>指明紀錄</term>")
        tc = scope("<ref>第483(1)條</ref>", definition="<term>指明紀錄</term><term>specified record</term>")
        self.assertEqual(paired.route(en, tc, "481(1)", "483(1)"), "read_context")

    def test_distinct_printed_locations(self):
        en = scope("<ref>7</ref>", number="i")
        tc = scope("<ref>8</ref>", number="1")
        self.assertEqual(en.printed, "s8_i")
        self.assertEqual(paired.route(en, tc, "7", "8"), "check_address")

    def test_lookalike_characters_and_parentheses_are_preserved(self):
        for a, b in [("5(1)", "5(l)"), ("(4)", "4"), ("27A(3)", "27(3)"), ("3(b)", "3(a)")]:
            with self.subTest(a=a, b=b):
                self.assertEqual(paired.route(scope(f"<ref>{a}</ref>"), scope(f"<ref>{b}</ref>"), a, b),
                                 "read_context")

    def test_stale_or_reversed_exchange_fails(self):
        with self.assertRaises(ValueError):
            paired.route(scope("<ref>7</ref>"), scope("<ref>8</ref>"), "8", "7")
        with self.assertRaises(ValueError):
            paired.route(scope("<ref>7</ref>"), scope("<ref>7</ref>"), "7", "8")

    def test_ambiguous_missing_or_inactive_sources_fail(self):
        body = '<section temporalId="s1" status="operational"><num>1.</num></section>'
        for content in (body + body, body.replace("operational", "repealed"), f"<note>{body}</note>", ""):
            with self.subTest(content=content), self.assertRaises(ValueError):
                paired.scopes(ET.fromstring(f"<main>{content}</main>"), {"s1"})

    def test_analysis_release_and_count_are_required(self):
        with TemporaryDirectory() as temp:
            directory = Path(temp)
            path = directory / "analysis"
            path.mkdir()
            (path / "findings.json").write_text(json.dumps({
                "release": "fixture", "checks": {"paired_label_single_exchange": 1}}), encoding="utf-8")
            header = "chapter\tlanguage\twhere\tcheck\tobserved\tcomparison\tcount\n"
            row = "7\tboth\ts141_2\tpaired_label\t3(b)\t3(a)\t1\n"
            for text in (header, header + row + row):
                (path / "findings.tsv").write_text(text, encoding="utf-8")
                with self.assertRaises(ValueError):
                    paired.load_pairs(directory, "fixture")
            (path / "findings.tsv").write_text(header + row, encoding="utf-8")
            with self.assertRaises(ValueError):
                paired.load_pairs(directory, "other")
            self.assertEqual(paired.load_pairs(directory, "fixture")["7"]["s141_2"], ("3(b)", "3(a)"))

    def test_committed_review_is_pinned_to_the_checked_selections(self):
        path = Path(__file__).resolve().parents[1] / "results" / "paired-review.tsv"
        with path.open(encoding="utf-8", newline="") as stream:
            rows = list(csv.DictReader(stream, delimiter="\t"))
        self.assertEqual(len(rows), len(paired.REVIEW))
        self.assertEqual({r["release"] for r in rows}, {paired.RELEASE})
        self.assertEqual({(r["chapter"], r["temporalId"], r["en"], r["tc"]):
                          (r["review"], r["basis"], r["next_step"]) for r in rows}, paired.REVIEW)
        self.assertTrue(all(r["printed_en"] and r["printed_en"] == r["printed_tc"] for r in rows))


if __name__ == "__main__":
    unittest.main()
