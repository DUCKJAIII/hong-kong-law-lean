"""Offline cue tests, including a synthetic eight-archive run and all committed edition rows."""
from __future__ import annotations

import csv
import hashlib
import io
import json
import tempfile
import unittest
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter
from pathlib import Path

from scripts import hkel, role_scan as rs

if __package__:
    from .test_hkel import full_sample
else:
    from test_hkel import full_sample

ROOT = Path(__file__).resolve().parents[1]
EN, TC = hkel.LANGUAGES


def section(number, text, status="operational", wrapper="content"):
    return (f'<section status="{status}" temporalId="s{number}"><num>{number}.</num>'
            f'<{wrapper}>{text}</{wrapper}></section>')


def document(lang, body):
    return ET.fromstring(f'<ordinance xmlns="http://www.xml.gov.hk/schemas/hklm/1.0" xml:lang="{lang}">'
                         '<meta><docNumber>1</docNumber><docStatus>In effect</docStatus></meta>'
                         f'<main><part status="operational">{body}</part></main></ordinance>')


def observe(body, lang=EN, wrapper="content", second=None):
    if second is None:
        second = section(2, "example")
    return rs.inspect(document(lang, section(1, body, wrapper=wrapper) + second), lang)


def table(path, header):
    with path.open(encoding="utf-8") as stream:
        reader = csv.reader(stream, delimiter="\t")
        if tuple(next(reader)) != header:
            raise ValueError("unexpected table header")
        return list(reader)


class CueTests(unittest.TestCase):
    def test_tagged_and_plain_are_disjoint(self):
        counts, hits, reasons = observe(
            '<ref>Section 2</ref> shall apply to that case. An application under section 2 may be lodged.'
            '<sourceNote>Amended <ref href="/hk/2020/2">2 of 2020</ref></sourceNote>')
        self.assertEqual(counts["tagged"], {"conditions": 1, "unresolved": 0, "history": 1})
        self.assertEqual(counts["plain"], {"procedure": 1, "unresolved": 0})
        self.assertEqual([hit.channel for hit in hits], ["tagged", "plain"])
        self.assertEqual({hit.target for hit in hits}, {"s2"})
        self.assertEqual(sum(reasons.values()), 0)
        self.assertEqual(hits[0].digest, hits[1].digest)

    def test_bilingual_subsection_application(self):
        pair = {}
        for lang, text in [(EN, "Subsection (2) shall apply to a new case."),
                           (TC, "第（2）款適用於另一情況。")]:
            body = ('<section status="operational"><num>39.</num>'
                    '<subsection><num>(2)</num><content/></subsection>'
                    f'<subsection><num>(2A)</num><content>{text}</content></subsection></section>')
            counts, hits, _ = rs.inspect(document(lang, body), lang)
            self.assertEqual(counts["plain"]["conditions"], 1)
            self.assertEqual(hits[0][:5], ("s39_2A", "s39_2", "conditions", "apply", "plain"))
            pair[lang] = hits
        self.assertEqual(next(rs.align(pair))[0], "same_cue")

    def test_hypothetical_payment_needs_specific_words_on_both_sides(self):
        left = "a sum equal to the amount that would have been payable had it ended in accordance with "
        right = " shall be payable"
        self.assertEqual(rs.cues(left, right, EN, False), ("consequence", "hypothetical_amount"))
        self.assertEqual(rs.cues("款額相等於假若已按照", "終止則本須支付", TC, False)[0], "consequence")
        self.assertEqual(rs.cues("otherwise than in accordance with ", right, EN, False)[0], "unresolved")
        self.assertEqual(rs.cues(left, " may be relevant", EN, False)[0], "unresolved")

    def test_amount_alone_is_not_a_consequence_reading(self):
        for left, right, lang in [("may amend the amount specified in", "", EN),
                                  ("at least the sum specified in", "", EN),
                                  ("根據決議修訂", "所指明的款額", TC)]:
            self.assertEqual(rs.cues(left, right, lang, False), ("quantity", "specified_quantity"))

    def test_inadequate_or_negative_cues(self):
        for left, right, lang in [("subject to", "", EN), ("under", "", EN),
                                  ("whether", "applies to", EN), ("", "does not apply to", EN),
                                  ("儘管", "的規定", TC), ("", "不適用於", TC)]:
            self.assertEqual(rs.cues(left, right, lang, False)[0], "unresolved")
        self.assertEqual(rs.cues("遵守", "的規定", TC, False)[0], "conditions")

    def test_definition_context_and_competing_cues(self):
        _, hits, _ = observe("means a filing within the meaning of section 2", wrapper="def")
        self.assertEqual(hits[0][2:4], ("definition", "definition_context+meaning"))
        _, hits, _ = observe("means an application under section 2", wrapper="def")
        self.assertEqual(hits[0][2:4], ("mixed", "definition_context+filing"))
        _, hits, _ = observe("按第2條所指明的方式辦理", TC)
        self.assertEqual(hits[0][2:4], ("procedure", "manner"))

    def test_vetoes_external_links_notes_tables_and_unknown_targets(self):
        for text in ('an application under <ref href="/hk/cap3">section 2</ref>',
                     "an application under section 2 of another Act",
                     "under the Schedule, an application under section 2",
                     "<quotedStructure>an application under <ref>section 2</ref></quotedStructure>",
                     "<table>an application under <ref>section 2</ref></table>",
                     "an application under section 27A(3)",
                     "an application under section 2(b)(missing)",
                     'an application under <ref idref="wrong">section 2</ref>',
                     "an application under <ref>2</ref>"):
            with self.subTest(text=text):
                counts, hits, reasons = observe(text)
                self.assertFalse(hits)
                self.assertEqual(sum(reasons.values()), 1)
                self.assertEqual(sum(c["unresolved"] for c in counts.values()), 1)
        for secondary in (section(2, "", "repealed"), section(2, "a") + section(2, "b")):
            _, hits, why = observe("an appeal under section 2", second=secondary)
            self.assertFalse(hits)
            self.assertEqual(why["no_unique_active_address"], 1)

    def test_withheld_editions_still_account_for_every_tagged_ref(self):
        body = '<sourceNote><ref>history</ref></sourceNote>application under <ref>section 2</ref>'
        doc = document(EN, section(1, body) + section(2, "Section 1 applies to this."))
        counts, hits, reasons = rs.inspect(doc, EN, False)
        self.assertFalse(hits)
        self.assertEqual(counts["tagged"], {"history": 1, "unresolved": 1})
        self.assertFalse(counts["plain"])
        self.assertEqual(reasons["edition_withheld"], 1)
        self.assertEqual(rs.inspect(document(EN, ""), EN)[0]["tagged"]["unresolved"], 0)

    def test_block_and_language_boundaries(self):
        body = "application under <sourceNote>other</sourceNote>section 2"
        self.assertFalse(observe(body)[1])
        body = '<leadIn>an appeal under section 2</leadIn><inline xml:lang="zh-Hant">section 2</inline>'
        counts, hits, _ = observe(body)
        self.assertEqual(len(hits), 1)
        self.assertEqual(sum(counts["plain"].values()), 1)

    def test_alignment_rejects_repeated_and_different_cues(self):
        hit = observe("section 2 applies to this")[1][0]
        for en, tc, expected in [([hit], [], "one_language_only"),
                                 ([hit, hit], [hit], "repeated"),
                                 ([hit], [hit._replace(rule="requirements")], "different_cues"),
                                 ([hit], [hit._replace(channel="tagged")], "same_cue")]:
            state, _ = next(rs.align({EN: en, TC: tc}))
            self.assertEqual(state, expected)


class RoleDataTests(unittest.TestCase):
    def test_synthetic_release_and_corruption(self):
        with tempfile.TemporaryDirectory() as tmp:
            release = Path(tmp)
            raw = release / "raw"
            raw.mkdir()
            complete = release / "complete"
            complete.mkdir()
            for lang in hkel.LANGUAGES:
                files = full_sample(lang)
                text = "section 2 applies to a claim" if lang == EN else "第2條適用於一項申索"
                xml = ET.tostring(document(lang, section(1, text) + section(2, "")), encoding="utf-8")
                listing = hkel.listing_name(lang)
                root = ET.fromstring(files[listing])
                archive, = hkel.archive_names(lang, "1-300")
                buf = io.BytesIO()
                with zipfile.ZipFile(buf, "w") as z:
                    z.writestr(root.findtext("Chapter/Version/FileName"), xml)
                files[archive] = buf.getvalue()
                resource = root.find(f".//DataResource[@url='{hkel.BASE}{archive}']")
                resource.set("sha256", hashlib.sha256(files[archive]).hexdigest())
                files[listing] = ET.tostring(root)
                for name, data in files.items():
                    (raw / name).write_bytes(data)
            audit = hkel.audit(raw)
            audit_path = complete / "audit.json"
            audit_path.write_text(json.dumps(audit))
            report, rows, evidence = rs.analyze(release)
            self.assertEqual(len(rows), 8)
            self.assertEqual(report["bilingual_cues"], {"conditions": 1})
            self.assertEqual(evidence[0][2:6], ["s1", "s2", "conditions", "apply"])
            with self.assertRaisesRegex(ValueError, "statutory example"):
                rs.lean_source(rows, evidence)
            audit["chapters"]["1"][TC]["status_code"] = "5"
            audit_path.write_text(json.dumps(audit))
            with self.assertRaisesRegex(ValueError, "metadata differs"):
                rs.analyze(release)
            audit_path.write_text(json.dumps(hkel.audit(raw)))
            (raw / "hkel_c_instruments_en.zip").write_bytes(b"broken")
            with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
                rs.analyze(release)

    def test_count_and_locator_guards(self):
        with self.assertRaises(ValueError):
            rs.values([0, 1, 1] + [0] * (len(rs.COLUMNS) - 3))  # history must be tagged
        with self.assertRaises(ValueError):
            rs.locator("conditions", "plain", 1, 0, "x")
        with self.assertRaises(ValueError):
            rs.values([1, 1] + [0] * len(rs.ROLES))

    def test_all_committed_edition_counts_and_lean_module(self):
        report = json.loads((ROOT / "results/role-scan.json").read_text(encoding="utf-8"))
        raw = table(ROOT / "data/role_counts.tsv", rs.HEADER)
        rows = [[ch, lang, *map(int, numbers)] for ch, lang, *numbers in raw]
        evidence = table(ROOT / "results/role-evidence.tsv", rs.EVIDENCE)
        for row in evidence:
            for column in (7, 8, 11, 12):
                row[column] = int(row[column])
        self.assertEqual([r[:2] for r in rows], sorted([r[:2] for r in rows]))
        self.assertEqual(len({(r[0], r[1]) for r in rows}), report["editions"])
        self.assertEqual(sum(not r[2] for r in rows), report["zero_tagged"])
        self.assertEqual(len({(r[0], r[2], r[3]) for r in evidence}), report["alignment"]["same_cue"])
        self.assertEqual(Counter(r[4] for r in evidence), report["bilingual_cues"])
        for lang in hkel.LANGUAGES:
            total = Counter()
            for _, language, *numbers in rows:
                if lang == language:
                    total.update(dict(zip(rs.COLUMNS, numbers, strict=True)))
            for channel in rs.CHANNELS:
                self.assertEqual(total[channel], sum(report["totals"][lang][channel].values()))
            for role in rs.ROLES:
                self.assertEqual(total[role], sum(g.get(role, 0) for g in report["totals"][lang].values()))
            self.assertEqual(total["unresolved"], sum(report["unresolved_reasons"][lang].values()))
        self.assertEqual(rs.lean_source(rows, evidence),
                         (ROOT / "HKLaw/RoleData.lean").read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
