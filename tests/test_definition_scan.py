"""Synthetic bilingual HKLM and consistency checks for the committed graph witnesses."""
from __future__ import annotations

import hashlib
import io
import json
import tempfile
import unittest
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter
from pathlib import Path

from scripts import definition_scan as scan, hkel

if __package__:
    from .test_hkel import full_sample
else:
    from test_hkel import full_sample

ROOT = Path(__file__).resolve().parents[1]
EN, TC = hkel.LANGUAGES
TICKET = ("ticket", "票證", "means a voucher", "指禮券")
VOUCHER = ("voucher", "禮券", "means a ticket", "指票證")
PAIR = [TICKET, VOUCHER]


def items(lang, rows):
    result = []
    for en, tc, body, chinese in rows:
        if lang == EN:
            head, other, label = en, tc, "zh-Hant-HK"
        else:
            head, other, label, body = tc, en, "en", chinese
        result.append(f'<def><term>{head}</term> (<term xml:lang="{label}">{other}</term>) {body}</def>')
    return "".join(result)


def section(lang, rows, n=2, sub=""):
    lead = "In this Ordinance—" if lang == EN else "在本條例中 ——"
    body = f"<leadIn>{lead}</leadIn>" + items(lang, rows)
    if sub:
        body = (f'<subsection name="{sub}" temporalId="s{n}_{sub}"><num value="{sub}"/>'
                f'{body}</subsection>')
    return (f'<section name="s{n}" temporalId="s{n}" status="operational">'
            f'<num value="{n}"/>{body}</section>')


def document(lang, body):
    return ET.fromstring(f'<ordinance xmlns="{scan.NS[1:-1]}" xml:lang="{scan.LANG[lang]}">'
                         '<meta><docNumber>1</docNumber><docStatus>In effect</docStatus></meta>'
                         f'<main><part status="operational">{body}</part></main></ordinance>')


def run(rows, chinese=None):
    counts = Counter()
    result = scan.analyze(document(EN, section(EN, rows, sub="1")),
                          document(TC, section(TC, rows if chinese is None else chinese, sub="1")), counts)
    return result, counts


class ExtractionTests(unittest.TestCase):
    def test_reordered_translations_and_newlines(self):
        groups, counts = run(PAIR, list(reversed(PAIR)))
        self.assertEqual(counts["paired_terms"], 2)
        self.assertEqual(counts["self_repetitions"], 0)
        self.assertEqual(groups, [{"unit": "s2_1", "scope": "條例",
                                  "terms": [["ticket", "票證"], ["voucher", "禮券"]],
                                  "arrows": [[0, 1], [1, 0]], "after_marker": [[0, 1], [1, 0]]}])
        self.assertEqual(counts["reciprocal_after_marker"], 1)
        self.assertEqual(scan.norm("  entry\n   Ticket", EN), "entry ticket")
        self.assertEqual(scan.norm("票\n    證", TC), "票證")

    def test_scope_only_and_self_are_distinct(self):
        qualification = ("ticket", "票證", "in relation to a voucher, means a ticket", "就禮券而言，指票證")
        groups, counts = run([qualification, VOUCHER])
        self.assertEqual(counts["reciprocal_pairs"], 1)
        self.assertEqual(counts["reciprocal_after_marker"], 0)
        self.assertEqual(groups[0]["after_marker"], [[0, 0], [1, 0]])
        self.assertEqual(counts["self_repetitions"], 1)
        self.assertEqual(counts["isolated_self_components"], 0)
        _, counts = run([qualification])
        self.assertEqual(counts["isolated_self_components"], 1)
        self.assertEqual(counts["multi_term_components"], 0)

    def test_three_nodes_no_reciprocal_pair(self):
        groups, counts = run([TICKET, ("voucher", "禮券", "includes a coupon", "包括優惠券"),
                              ("coupon", "優惠券", "means a ticket", "指票證")])
        self.assertEqual(len(groups[0]["terms"]), 3)
        self.assertEqual(counts["reciprocal_pairs"], 0)
        self.assertEqual(counts["between_terms"], 3)

    def test_notes_headings_and_statutory_references_do_not_form_edges(self):
        for tag in ("ref", "sourceNote", "editorialNote", "quotedText", "quotedStructure", "del", "table"):
            with self.subTest(tag=tag):
                a = ("ticket", "票證", f"means a <{tag}>voucher</{tag}>",
                     f"指<{tag}>禮券</{tag}>")
                groups, counts = run([a, VOUCHER])
                self.assertFalse(groups)
                self.assertEqual(counts["between_terms"], 1)
                self.assertEqual(counts["self_repetitions"], 0)
        a = ("ticket", "票證", "means a <ref/>voucher", "指<ref/>禮券")
        self.assertEqual(run([a, VOUCHER])[1]["reciprocal_pairs"], 1)

    def test_english_boundaries_names_and_chinese_titles(self):
        for words in ("vouchers", "pre-voucher", "City Voucher Office"):
            with self.subTest(words=words):
                result, counts = run([("ticket", "票證", f"means {words}", "指禮券"), VOUCHER])
                self.assertFalse(result)
                self.assertEqual(counts["only_zh-Hant"], 1)
        self.assertEqual(counts["embedded_name_occurrences_skipped"], 1)
        _, counts = run([("ticket", "票證", "means a voucher", "指《禮券規則》"), VOUCHER])
        self.assertEqual(counts["only_en"], 1)

    def test_longer_term_blocks_the_shorter_one(self):
        result, counts = run([("ticket", "票證", "means a bonus voucher", "指特別禮券"),
                              VOUCHER, ("bonus voucher", "特別禮券", "means a card", "指卡片")])
        self.assertEqual(counts["between_terms"], 2)
        self.assertFalse(result)  # voucher -> ticket -> bonus voucher

    def test_ambiguous_translations_missing_marker_and_generic_words(self):
        for chinese in ([TICKET, VOUCHER, ("ticket", "證件", "means a pass", "指通行證")],
                        [TICKET, VOUCHER, ("coupon", "票證", "means a pass", "指通行證")],
                        [TICKET, ("voucher", "證件", "means a ticket", "指票證")],
                        [TICKET, ("voucher", "禮券", "means a ticket", "另見票證")]):
            with self.subTest(chinese=chinese):
                result, counts = run(PAIR, chinese)
                self.assertFalse(result)
                self.assertEqual(counts["paired_terms"], 1)
        for en, tc in [("person", "人士"), ("tax", "稅項"), ("ticket", "票"), ("form 1", "表格")]:
            self.assertFalse(scan.eligible(en, tc))

    def test_disjoint_lists_and_citations_across_sections(self):
        docs = [document(lang, section(lang, [TICKET]) + section(lang, [VOUCHER], n=3))
                for lang in hkel.LANGUAGES]
        counts = Counter()
        self.assertFalse(scan.analyze(*docs, counts))
        self.assertEqual(counts["other_section"], 2)
        self.assertEqual(counts["between_terms"], 0)
        for doc, lang in zip(docs, hkel.LANGUAGES):
            first, second = doc.findall(".//" + scan.NS + "section")
            first.append(ET.fromstring(f'<subsection xmlns="{scan.NS[1:-1]}" name="2" temporalId="s2_2">'
                                       f'<num value="2"/></subsection>'))
            first[-1].extend(list(second)[1:])
            second.clear()
        counts.clear()
        self.assertFalse(scan.analyze(*docs, counts))
        self.assertEqual(counts["same_section_other_unit"], 2)

    def test_incompatible_scopes_and_unsupported_structure(self):
        body = section(TC, PAIR)
        left = document(EN, section(EN, PAIR))
        for right in (body.replace("在本條例中", "在本條中"), body.replace("operational", "pending"),
                      body.replace('name="s2"', 'name="s3"'), body + body,
                      "<schedule>" + body + "</schedule>",
                      body.replace("</leadIn>", "</leadIn><leadIn>在本條例中</leadIn>"),
                      body.replace('xml:lang="en"', 'xml:lang="zh-Hant"'),
                      body.replace("<term>禮券", "<term>票券</term><term>禮券")):
            with self.subTest(right=right):
                self.assertEqual(scan.analyze(left, document(TC, right), Counter()), [])

    def test_definition_in_lead_in_and_paragraphs(self):
        docs = []
        for lang in hkel.LANGUAGES:
            body = section(lang, PAIR).replace("<def>", "<def><leadIn>")
            lead = "means" if lang == EN else "指"
            body = body.replace(lead, lead + "</leadIn><paragraph><content>")
            body = body.replace("</def>", "</content></paragraph></def>")
            docs.append(document(lang, body))
        counts = Counter()
        scan.analyze(*docs, counts)
        self.assertEqual(counts["reciprocal_pairs"], 1)


class SnapshotTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.path = Path(temporary.name)
        for lang in hkel.LANGUAGES:
            files = full_sample(lang)
            name, = hkel.archive_names(lang, "1-300")
            listing = hkel.listing_name(lang)
            root = ET.fromstring(files[listing])
            member = root.findtext("Chapter/Version/FileName")
            buf = io.BytesIO()
            with zipfile.ZipFile(buf, "w") as z:
                z.writestr(member, ET.tostring(document(lang, section(lang, PAIR)), encoding="utf-8"))
            files[name] = buf.getvalue()
            resource = root.find(f".//DataResource[@url='{hkel.BASE}{name}']")
            resource.set("sha256", hashlib.sha256(files[name]).hexdigest())
            files[listing] = ET.tostring(root, encoding="utf-8")
            for filename, data in files.items():
                (self.path / filename).write_bytes(data)

    def test_end_to_end_and_digest_failure(self):
        output, tsv, lean = (self.path / name for name in ("out.json", "pairs.tsv", "Checks.lean"))
        args = [str(self.path), "-o", str(output), "--pairs", str(tsv), "--lean", str(lean)]
        scan.main(args)
        report = json.loads(output.read_text(encoding="utf-8"))
        self.assertEqual(report["counts"]["active_ordinary_pairs"], 1)
        self.assertEqual(report["counts"]["listed_chapters"], 4)
        self.assertEqual(report["counts"]["reciprocal_pairs"], 1)
        self.assertEqual(len(tsv.read_text(encoding="utf-8").splitlines()), 2)
        self.assertEqual(lean.read_text(encoding="utf-8"), scan.lean_source(report))
        self.assertEqual(report, scan.scan(self.path))
        (self.path / "hkel_c_instruments_en.zip").write_bytes(b"broken")
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            scan.scan(self.path)

    def test_listing_exclusions_and_document_identity(self):
        listing = self.path / hkel.listing_name(TC)
        data = listing.read_bytes()
        for old, new, count in ((b'statusCode="1"', b'statusCode="5"', "active_ordinary_pairs"),
                                (b'isPencilMarked="false"', b'isPencilMarked="true"', "chapters_scanned"),
                                (b"2024-01-01<", b"2024-01-02<", "chapters_scanned")):
            listing.write_bytes(data.replace(old, new))
            report = scan.scan(self.path)
            self.assertFalse(report["findings"])
            self.assertEqual(report["counts"].get(count, 0), 0)
        doc = document(EN, section(EN, PAIR))
        self.assertTrue(scan.identity(doc, "1", EN))
        self.assertFalse(scan.identity(doc, "1", TC))
        self.assertFalse(scan.identity(doc, "2", EN))

    def test_lean_export_checks_both_directions(self):
        report = scan.scan(self.path)
        group = report["findings"][0]["components"][0]
        for arrows in ([[1, 0]], [[0, 1]], [[1, 0], [0, 2]]):
            with self.subTest(arrows=arrows), self.assertRaises(ValueError):
                group["arrows"] = arrows
                scan.lean_source(report)

    def test_committed_witnesses_reproduce(self):
        report = json.loads((ROOT / "results/definition-scan.json").read_text(encoding="utf-8"))
        # Recompute reachability from every vertex, including singletons outside Lean's scope.
        repetitions = multi_terms = 0
        for entry in report["findings"]:
            for group in entry["components"]:
                nodes = set(range(len(group["terms"])))
                edges = set(map(tuple, group["arrows"]))
                self.assertEqual(len(edges), len(group["arrows"]))
                self.assertTrue(set(map(tuple, group["after_marker"])) <= edges)
                self.assertTrue(all(i in nodes and j in nodes for i, j in edges))
                if len(nodes) == 1:
                    self.assertEqual(edges, {(0, 0)})
                else:
                    multi_terms += len(nodes)
                repetitions += sum(i == j for i, j in edges)
                for start in nodes:
                    reached = {start}
                    for _ in nodes:
                        reached |= {j for i, j in edges if i in reached}
                    self.assertEqual(reached, nodes)
        self.assertEqual(repetitions, report["counts"]["self_repetitions"])
        self.assertEqual(multi_terms, report["counts"]["terms_in_multi_term_components"])
        self.assertEqual((ROOT / "HKLaw/DefinitionChecks.lean").read_text(encoding="utf-8"),
                         scan.lean_source(report))
        generated = self.path / "pairs.tsv"
        scan.write_pairs(report, generated)
        self.assertEqual(generated.read_bytes(), (ROOT / "results/definition-pairs.tsv").read_bytes())
        rows = generated.read_text(encoding="utf-8").splitlines()[1:]
        self.assertEqual(len(rows), report["counts"]["reciprocal_pairs"])
        self.assertEqual(sum(r.endswith("\t1") for r in rows), report["counts"]["reciprocal_after_marker"])
        self.assertTrue(any("contract of employment\t僱傭合約\temployer\t僱主" in r for r in rows))
        self.assertTrue(any("tips and service charges\t小費及服務費\twages\t工資" in r for r in rows))


if __name__ == "__main__":
    unittest.main()
