"""Small adversarial examples for the two distinct citation passes."""
from collections import Counter
import csv
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest import mock

from scripts import addresses, current, findings, scan


def inspect(content, lang="en", *, chapter="9", include_schedules=False, legacy_act_veto=False):
    body = f"""<doc xml:lang="{lang}"><meta><docNumber>{chapter}</docNumber>
        <identifier>/hk/cap{chapter}!{lang}</identifier></meta>
        <main xml:lang="{lang}">{content}</main></doc>"""
    return scan.inspect(body.encode(), {"filename": "fixture.xml"}, lang,
                        include_schedules=include_schedules,
                        legacy_act_veto=legacy_act_veto)


def pair(english, chinese, *, title="測試", version="2026-12-07", tc_code="1",
         include_schedules=False, legacy_act_veto=False):
    audit = {"sources": {l: {"sha256": "0" * 64} for l in scan.LANGS},
             "chapters": {"9": {
                 "en": {"version": "2026-12-07", "status_code": "1", "title": "Test"},
                 "zh-Hant": {"version": version, "status_code": tc_code, "title": title}}}}
    docs = {"en": inspect(english, include_schedules=include_schedules,
                          legacy_act_veto=legacy_act_veto),
            "zh-Hant": inspect(chinese, "zh-Hant", include_schedules=include_schedules,
                               legacy_act_veto=legacy_act_veto)}
    return findings.analysis([("9", docs)], audit)


def source(text):
    return f'<section temporalId="s1" status="operational"><num>1.</num><content>{text}</content></section>'


class ScanTests(unittest.TestCase):
    def test_recognized_uris_and_printed_chapters(self):
        for value in ("/hk/capA118A!en", "hk/A118A!en", "https://www.elegislation.gov.hk/hk/A118A!en"):
            self.assertEqual(scan.chapter_link(value), ("A118A", "!en"))
        self.assertEqual(scan.chapter_link("/hk/cap594B/s4D"), ("594B", "/s4D"))
        for bad in ("https://other.example/hk/cap1", "/hk/cap901AAabc", "/hk/1", "/hk/cap1.2"):
            self.assertIsNone(scan.chapter_link(bad))
        self.assertEqual(scan.label_chapter("（第 ６２２ 章）"), "622")
        self.assertEqual(scan.label_chapter("Cap. 61I"), "61I")
        self.assertIsNone(scan.label_chapter("Cap. 61I and Cap. 13"))

    def test_specific_bare_and_compound_labels(self):
        for item in ("section 27A(3)", "第２７Ａ（３）條", "rule 27A (3)"):
            self.assertEqual(scan.target_path(scan.point(item), "s5"), "s27A_3")
        self.assertEqual(scan.target_path(scan.point("第(4A)(ii)款"), "s9"), "s9_4A_ii")
        self.assertEqual(scan.point("27(3)"), ("bare", "27(3)"))
        self.assertIsNone(scan.target_path(scan.point("27(3)"), "s9"))
        for item in ("sections 27 to 29", "第3(3)或4條", "Section A", "subsection ()"):
            self.assertIsNone(scan.point(item))

    def test_two_links_and_unlisted_chapter_are_independent(self):
        en = source('<ref href="/hk/cap8">Cap. 9</ref>')
        tc = source('<ref href="/hk/cap9">第9章</ref>')
        result, warnings, _, details = pair(en, tc)
        self.assertEqual(result["grouped_review_items"], {"chapter_pair": 1, "unlisted_uri": 1, "uri_label": 1})
        self.assertFalse(details)
        self.assertIsNone(result["legal_defect_count"])
        self.assertEqual(len(warnings), 3)

    def test_missing_keyword_and_repeated_labels(self):
        en = source("<ref>section 4</ref> <ref>section 4</ref> <ref>3</ref>")
        tc = source("<ref>第4條</ref> <ref>3</ref>")
        result, _, _, details = pair(en, tc)
        self.assertEqual(details["9"], [["s1", "s4", 1, "missing", "missing"]])
        self.assertEqual(result["checks"]["common_explicit_occurrences"], 1)
        self.assertEqual(result["checks"]["paired_label_other_difference"], 1)
        for flags in ({"title": "只有英文本"}, {"version": "2026-12-06"}, {"tc_code": "5"}):
            self.assertFalse(pair(en, tc, **flags)[3])

    def test_label_order_and_single_exchanges(self):
        self.assertEqual(findings.same_signal(["1", "2", "1"], ["1", "3", "2"]), ("1", "3"))
        self.assertIsNone(findings.same_signal(["1", "2"], ["2", "1"]))
        self.assertIsNone(findings.same_signal(["1", "3"], ["2", "4"]))
        summary, _, _, _ = pair(source("<ref>27A(3)</ref>"), source("<ref>第27(3)條</ref>"))
        self.assertEqual(summary["grouped_review_items"], {"paired_label": 1})

    def test_source_note_and_external_context_veto(self):
        sample = ("<ref>section 5</ref> of another Ordinance" +
                  "<sourceNote><ref>section 9</ref></sourceNote>")
        self.assertEqual(inspect(source(sample))["plain"], [["s1", "section", "5", "s5", True]])
        self.assertFalse(inspect("<schedule>" + source(sample) + "</schedule>")["plain"])
        self.assertFalse(inspect("<quotedStructure>" + source(sample) + "</quotedStructure>")["plain"])
        self.assertFalse(pair(source(sample), source("<ref>第5條</ref>"))[3])

    def test_lowercase_act_verb_not_vetoed_while_capitalized_act_is(self):
        en = (
            '<section temporalId="s31" status="operational"><num>31.</num>'
            '<subsection temporalId="s31_7"><num>(7)</num>'
            '<leadIn>Subject to <ref>section 33</ref>:</leadIn>'
            '<continued>where an expert fails to act in accordance with <ref>section 33</ref>.</continued>'
            '</subsection></section>'
            '<section temporalId="s33" status="repealed"><num>33.</num></section>'
        )
        tc = (
            '<section temporalId="s31" status="operational"><num>31.</num>'
            '<subsection temporalId="s31_7"><num>(7)</num>'
            '<leadIn>除<ref>第33條</ref>另有規定外：</leadIn>'
            '<continued>如專家沒有按<ref>第33條</ref>行事。</continued>'
            '</subsection></section>'
            '<section temporalId="s33" status="repealed"><num>33.</num></section>'
        )
        result, _, _, details = pair(en, tc)
        self.assertEqual(details["9"], [["s31_7", "s33", 2, "repealed", "repealed"]])
        self.assertEqual(result["checks"]["common_explicit_inactive"], 2)

        legacy, _, _, legacy_details = pair(en, tc, legacy_act_veto=True)
        self.assertEqual(legacy_details["9"], [["s31_7", "s33", 1, "repealed", "repealed"]])
        self.assertEqual(legacy["checks"]["common_explicit_inactive"], 1)

        for external in ("the Merchant Shipping Act <ref>section 5</ref>",
                         "an ACT OF PARLIAMENT <ref>section 5</ref>"):
            self.assertEqual(inspect(source(external))["plain"],
                             [["s1", "section", "5", "s5", True]])

    def test_opt_in_include_schedules_citation_scanning(self):
        en = (
            '<section temporalId="s1" status="operational"><num>1.</num>'
            '<content>Main provision.</content></section>'
            '<section temporalId="s2" status="repealed"><num>2.</num></section>'
            '<schedule temporalId="sch1" status="operational"><num>Schedule 1</num>'
            '<section temporalId="sch1_s1"><num>1.</num>'
            '<subsection temporalId="sch1_s1_1"><num>(1)</num>'
            '<content>For <ref>section 2</ref>, see <ref>subsection (2)</ref>.</content></subsection>'
            '<subsection temporalId="sch1_s1_2"><num>(2)</num>'
            '<content>Compare <ref>section 2</ref> of this Schedule.</content>'
            '<sourceNote><ref>section 9</ref></sourceNote></subsection></section></schedule>'
            '<schedule temporalId="sch2" status="repealed"><num>Schedule 2</num>'
            '<section temporalId="sch2_s1"><num>1.</num>'
            '<content>Repealed <ref>section 2</ref>.</content></section></schedule>'
            '<schedule temporalId="sch3" status="operational"><num>Schedule 3</num>'
            '<paragraph temporalId="sch3_1"><num>1.</num>'
            '<content>Direct paragraph citing <ref>section 1</ref>.</content></paragraph></schedule>'
        )
        tc = (
            '<section temporalId="s1" status="operational"><num>1.</num>'
            '<content>主體條文。</content></section>'
            '<section temporalId="s2" status="repealed"><num>2.</num></section>'
            '<schedule temporalId="sch1" status="operational"><num>附表1</num>'
            '<section temporalId="sch1_s1"><num>1.</num>'
            '<subsection temporalId="sch1_s1_1"><num>(1)</num>'
            '<content>就<ref>第2條</ref>而言，見<ref>第(2)款</ref>。</content></subsection>'
            '<subsection temporalId="sch1_s1_2"><num>(2)</num>'
            '<content>比較本附表<ref>第2條</ref>。</content>'
            '<sourceNote><ref>第9條</ref></sourceNote></subsection></section></schedule>'
            '<schedule temporalId="sch2" status="repealed"><num>附表2</num>'
            '<section temporalId="sch2_s1"><num>1.</num>'
            '<content>已廢除<ref>第2條</ref>。</content></section></schedule>'
            '<schedule temporalId="sch3" status="operational"><num>附表3</num>'
            '<paragraph temporalId="sch3_1"><num>1.</num>'
            '<content>直接段落提述<ref>第1條</ref>。</content></paragraph></schedule>'
        )
        default_doc = inspect(en)
        self.assertEqual(set(default_doc["sections"]), {"s1", "s2"})
        self.assertFalse(default_doc["plain"])
        self.assertNotIn("sch1_s1_1", default_doc["nodes"])

        sched_doc = inspect(en, include_schedules=True)
        self.assertEqual(set(sched_doc["sections"]), {"s1", "s2"})
        self.assertEqual(sched_doc["nodes"]["sch1_s1_1"], ("subsection", "operational"))
        self.assertEqual(sched_doc["nodes"]["sch2_s1"], ("section", "repealed"))
        self.assertEqual(sched_doc["nodes"]["sch3_1"], ("paragraph", "operational"))
        self.assertNotIn("s1", sched_doc["aliases"])
        self.assertEqual(
            sched_doc["plain"],
            [
                ["sch1_s1_1", "section", "2", "s2", True],
                ["sch1_s1_1", "subsection", "(2)", "sch1_s1_2", False],
                ["sch1_s1_2", "section", "2", "s2", True],
                ["sch3_1", "section", "1", "s1", True],
            ],
        )

        result, _, _, details = pair(en, tc, include_schedules=True)
        self.assertEqual(
            details["9"],
            [
                ["sch1_s1_1", "sch1_s1_2", 1, "operational", "operational"],
            ],
        )
        self.assertEqual(result["checks"].get("common_explicit_inactive", 0), 0)
        self.assertEqual(result["checks"]["common_explicit_operational"], 1)

    def test_schedule_section_ref_cap155l_sch2_s2_left_unresolved(self):
        # Regression case modeled on Cap. 155L Schedule 2 s. 2: main-body s. 1 is omitted,
        # while sch2_s2 cites section 1 (the schedule provision, not main-body s1).
        en = (
            '<schedule temporalId="sch2" status="operational"><num>Schedule 2</num>'
            '<section temporalId="sch2_s1" status="operational"><num>1.</num>'
            '<content>Schedule definition.</content></section>'
            '<section temporalId="sch2_s2" status="operational"><num>2.</num>'
            '<subsection temporalId="sch2_s2_1"><num>(1)</num>'
            '<content>For <ref>section 1</ref>, apply <ref>subsection (2)</ref>.</content></subsection>'
            '<subsection temporalId="sch2_s2_2"><num>(2)</num>'
            '<content>Calculation rule.</content></subsection></section></schedule>'
        )
        tc = (
            '<schedule temporalId="sch2" status="operational"><num>附表2</num>'
            '<section temporalId="sch2_s1" status="operational"><num>1.</num>'
            '<content>附表定義。</content></section>'
            '<section temporalId="sch2_s2" status="operational"><num>2.</num>'
            '<subsection temporalId="sch2_s2_1"><num>(1)</num>'
            '<content>就<ref>第1條</ref>而言，適用<ref>第(2)款</ref>。</content></subsection>'
            '<subsection temporalId="sch2_s2_2"><num>(2)</num>'
            '<content>計算規則。</content></subsection></section></schedule>'
        )
        default_doc = inspect(en)
        self.assertFalse(default_doc["plain"])
        self.assertNotIn("sch2_s2_1", default_doc["nodes"])

        sched_doc = inspect(en, include_schedules=True)
        self.assertEqual(
            sched_doc["plain"],
            [
                ["sch2_s2_1", "section", "1", "s1", True],
                ["sch2_s2_1", "subsection", "(2)", "sch2_s2_2", False],
            ],
        )

        result, warnings, _, details = pair(en, tc, include_schedules=True)
        self.assertEqual(result["grouped_review_items"], {})
        self.assertFalse(any(row[3] == "local_missing" for row in warnings))
        self.assertEqual(details["9"], [["sch2_s2_1", "sch2_s2_2", 1, "operational", "operational"]])
        self.assertEqual(result["checks"]["common_explicit_operational"], 1)
        self.assertEqual(result["checks"].get("common_explicit_missing", 0), 0)

    def test_schedule_cache_files_remain_isolated(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "complete").mkdir()
            audit = {"group": "all", "sources": {}, "chapters": {}}
            (root / "complete/audit.json").write_text(json.dumps(audit), encoding="utf-8")
            with mock.patch.object(
                scan, "source_pairs", side_effect=lambda *a, **kw: iter([("9", {"ok": 1})])
            ) as mocked:
                self.assertEqual(list(scan.scan(root, audit)), [("9", {"ok": 1})])
                self.assertTrue((root / "scan.jsonl.gz").exists())
                self.assertFalse((root / "scan-schedules.jsonl.gz").exists())
                self.assertEqual(list(scan.scan(root, audit, include_schedules=True)), [("9", {"ok": 1})])
                self.assertTrue((root / "scan-schedules.jsonl.gz").exists())
                self.assertEqual(mocked.call_count, 2)
                # Cached reads deserialize without re-running source_pairs.
                self.assertEqual(list(scan.scan(root, audit, include_schedules=True)), [["9", {"ok": 1}]])
                self.assertEqual(mocked.call_count, 2)

    def test_schedule_paragraphs_inherit_pending_and_repealed_subsection_status(self):
        en = (
            '<section temporalId="s1" status="operational"><num>1.</num>'
            '<content>Main provision.</content></section>'
            '<schedule temporalId="sch1" status="operational"><num>Schedule 1</num>'
            '<section temporalId="sch1_s1"><num>1.</num>'
            '<subsection temporalId="sch1_s1_1" status="pending"><num>(1)</num>'
            '<leadIn>Deferred lead-in citing <ref>section 1</ref>:</leadIn>'
            '<paragraph temporalId="sch1_s1_1_a"><num>(a)</num>'
            '<content>Child under pending subsection citing <ref>section 1</ref>.</content>'
            '<subparagraph temporalId="sch1_s1_1_a_i"><num>(i)</num>'
            '<content>Grandchild citing <ref>section 1</ref>.</content></subparagraph></paragraph></subsection>'
            '<subsection temporalId="sch1_s1_2" status="repealed"><num>(2)</num>'
            '<paragraph temporalId="sch1_s1_2_a"><num>(a)</num>'
            '<content>Child under repealed subsection citing <ref>section 1</ref>.</content></paragraph></subsection>'
            '<subsection temporalId="sch1_s1_3"><num>(3)</num>'
            '<content>Operational sibling citing <ref>subsection (1)(a)</ref> and <ref>subsection (2)(a)</ref>.</content>'
            '</subsection></section></schedule>'
        )
        tc = (
            '<section temporalId="s1" status="operational"><num>1.</num>'
            '<content>主體條文。</content></section>'
            '<schedule temporalId="sch1" status="operational"><num>附表1</num>'
            '<section temporalId="sch1_s1"><num>1.</num>'
            '<subsection temporalId="sch1_s1_1" status="pending"><num>(1)</num>'
            '<leadIn>未實施引文提述<ref>第1條</ref>：</leadIn>'
            '<paragraph temporalId="sch1_s1_1_a"><num>(a)</num>'
            '<content>未實施款下段提述<ref>第1條</ref>。</content>'
            '<subparagraph temporalId="sch1_s1_1_a_i"><num>(i)</num>'
            '<content>未實施節提述<ref>第1條</ref>。</content></subparagraph></paragraph></subsection>'
            '<subsection temporalId="sch1_s1_2" status="repealed"><num>(2)</num>'
            '<paragraph temporalId="sch1_s1_2_a"><num>(a)</num>'
            '<content>已廢除款下段提述<ref>第1條</ref>。</content></paragraph></subsection>'
            '<subsection temporalId="sch1_s1_3"><num>(3)</num>'
            '<content>現行兄弟款提述<ref>第(1)(a)款</ref>及<ref>第(2)(a)款</ref>。</content>'
            '</subsection></section></schedule>'
        )
        sched_doc = inspect(en, include_schedules=True)
        self.assertEqual(sched_doc["nodes"]["sch1_s1_1"], ("subsection", "pending"))
        self.assertEqual(sched_doc["nodes"]["sch1_s1_1_a"], ("paragraph", "pending"))
        self.assertEqual(sched_doc["nodes"]["sch1_s1_1_a_i"], ("subparagraph", "pending"))
        self.assertEqual(sched_doc["nodes"]["sch1_s1_2"], ("subsection", "repealed"))
        self.assertEqual(sched_doc["nodes"]["sch1_s1_2_a"], ("paragraph", "repealed"))
        self.assertEqual(sched_doc["nodes"]["sch1_s1_3"], ("subsection", "operational"))
        self.assertEqual(
            sched_doc["plain"],
            [
                ["sch1_s1_3", "subsection", "(1)(a)", "sch1_s1_1_a", False],
                ["sch1_s1_3", "subsection", "(2)(a)", "sch1_s1_2_a", False],
            ],
        )

        result, _, _, details = pair(en, tc, include_schedules=True)
        self.assertEqual(
            details["9"],
            [
                ["sch1_s1_3", "sch1_s1_1_a", 1, "pending", "pending"],
                ["sch1_s1_3", "sch1_s1_2_a", 1, "repealed", "repealed"],
            ],
        )
        self.assertEqual(result["checks"]["common_explicit_inactive"], 2)
        self.assertEqual(result["checks"].get("common_explicit_operational", 0), 0)

    def test_printed_path_scope_and_repeated_identifiers(self):
        record = inspect("""<section status="operational" temporalId="s3"><num>3.</num>
            <paragraph temporalId="s3_1"><num>(i)</num></paragraph>
            <paragraph temporalId="s3_1"><num>(ii)</num></paragraph>
            <paragraph temporalId="s3_3" status="pending"><num>(iii)</num></paragraph></section>""")
        self.assertEqual(findings.status_of(record, "s3_1"), "ambiguous")
        self.assertEqual(findings.status_of(record, "s3_iii"), "missing")
        self.assertEqual(record["aliases"]["s3_iii"], [["s3_3", "pending"]])
        self.assertEqual(findings.status_of(record, "s3_3"), "pending")
        self.assertEqual(findings.status_of(record, "s3"), "operational")

    def test_rows_require_unique_valid_addresses(self):
        record = ["10", "s1", "s2_iii", 1, "operational", "missing", "", "s2_3"]
        self.assertEqual(addresses.read_rows(addresses.tabulate(addresses.FIELDS, [record]))[0]["occurrences"], 1)
        for rows in ([], [record, record], [[*record[:3], 0, *record[4:]]],
                     [[*record[:4], "active", *record[5:]]], [["1\n#eval", *record[1:]]]):
            with self.subTest(rows=rows), self.assertRaises(ValueError):
                addresses.read_rows(addresses.tabulate(addresses.FIELDS, rows))
        self.assertEqual(addresses.outcome("missing", "ambiguous"), "different")

    def test_frozen_routes_reconcile_with_scan(self):
        result = json.loads((current.ROOT / "results/findings.json").read_text(encoding="utf-8"))
        rows = addresses.read_rows(addresses.HITS.read_text(encoding="utf-8"))
        self.assertEqual(len(rows), result["checks"]["common_explicit_distinct"])
        self.assertEqual(sum(r["occurrences"] for r in rows), result["checks"]["common_explicit_occurrences"])
        routes, table = addresses.account(rows)
        self.assertEqual(sum(routes.values()), 400)
        self.assertEqual(routes["review"], 5)
        self.assertEqual(routes, Counter(r["route"] for r in csv.DictReader(io.StringIO(table), delimiter="\t")))


if __name__ == "__main__":
    unittest.main()
