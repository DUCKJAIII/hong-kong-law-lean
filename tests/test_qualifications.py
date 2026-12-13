"""Frozen evidence, asymmetric cue coverage, paired control and marker regressions."""
from collections import Counter
import unittest
from xml.etree import ElementTree as ET

from scripts import qualifications as q


def section(key, child):
    return ET.fromstring(f'<section temporalId="{key}"><num>{key[1:]}.</num>{child}</section>')


class Inventory(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = q.read_table(q.BOOK, q.REVIEW_SHA)
        cls.editions = dict(enumerate(q.read_table(q.release.EDITION, q.EDITION_SHA), 1))
        cls.warnings = q.read_table(q.norms.CAUTIONS, q.INPUT_SHA)
        cls.by_key = {(r["chapter"], r["section"]): r for r in cls.rows}

    def test_offline(self):
        locations, cues, pairs = q.check()
        self.assertEqual((locations, cues), (254, 246))
        self.assertEqual(pairs, Counter(bothCues=119, singleCue=7, englishNoteOnly=1))
        self.assertEqual(len({c for c, _ in self.by_key}), 68)
        self.assertEqual(Counter(x["action"] for x in self.rows),
                         Counter(readSaving=48, readCommencement=19, traceOrders=3,
                                 traceMarker=15, traceHistory=1, testConditions=41))

    def test_review_scope(self):
        get = lambda cap, key: self.by_key[cap, key]
        self.assertEqual(get("4", "s21F")["tc_notes_sha256"], "-")
        self.assertEqual(get("25", "s23")["kind"], "endedSuspension")
        self.assertEqual(get("283", "s20")["target"], "7A-amendment")
        self.assertEqual(get("622", "s54")["target"], "54(1)(a)(ii)")
        self.assertEqual(get("620", "s7A")["kind"], "externalPending")
        self.assertEqual(get("400", "s7")["kind"], "pendingWhole")
        self.assertEqual(get("179", "s20")["pair"], "singleCue")
        self.assertIn("repealed", get("542", "s3")["target"])
        self.assertEqual(sum(r["kind"] == "transfer" for r in self.rows), 23)
        self.assertTrue(all(r["authority"].endswith("+12") for r in self.rows
                            if r["kind"] == "transfer"))

    def test_no_shortcuts_for_one_sided_hits(self):
        address = q.paired(self.rows, self.warnings, self.editions)
        self.assertEqual(len(address), 254)
        for change in (dict(en_cues="-"), dict(tc_notes_sha256="-"),
                       dict(en_edition="1"), dict(tc_position="0"),
                       dict(action="readCommencement"), dict(pair="singleCue")):
            with self.subTest(change=change), self.assertRaises(ValueError):
                q.paired([dict(self.rows[0], **change), *self.rows[1:]], self.warnings, self.editions)
        for invalid in (self.rows[:-1], self.rows + [self.rows[0]]):
            with self.assertRaises(ValueError):
                q.paired(invalid, self.warnings, self.editions)

    def test_existing_cue_digest_is_binding(self):
        bad = [dict(self.warnings[0], notes_sha256="f" * 64), *self.warnings[1:]]
        with self.assertRaises(ValueError):
            q.paired(self.rows, bad, self.editions)
        with self.assertRaises(ValueError):
            q.read_table(q.BOOK, "0" * 64)

    def test_generation_preserves_handwritten_logic(self):
        base = f"keep\n{q.BEGIN}\nstale\n{q.END}\nend"
        result = q.generated(base, self.rows)
        self.assertTrue(result.startswith("keep\n"))
        self.assertTrue(result.endswith("\nend"))
        self.assertEqual(q.generated(result, self.rows), result)
        self.assertNotIn("stale", result)
        for incorrect in (base + q.END, q.END + q.BEGIN, "", base + q.BEGIN):
            with self.assertRaises(ValueError):
                q.generated(incorrect, self.rows)


class LocalSignals(unittest.TestCase):
    def test_double_dagger_distinguishes_the_two_instruments(self):
        text = "†† Commencement date: 1 January 1997."
        content = '<subsection temporalId="s55_7">67 of 1996 ††</subsection>'
        n = section("s55", content)
        q.accident_markers(n, q.EN, [text])
        for day in (text.replace("January", "July"), text.replace("††", "†"), text + text):
            with self.assertRaises(ValueError):
                q.accident_markers(n, q.EN, [day])
        for body in (content.replace("67 of 1996", "1 of 1995"), content + content,
                     content + '<subsection temporalId="s55_8">††</subsection>'):
            with self.assertRaises(ValueError):
                q.accident_markers(section("s55", body), q.EN, [text])
        tc = section("s55", '<subsection temporalId="s55_7">1996年第67號 ††</subsection>')
        q.accident_markers(tc, q.TC, ["†† 生效日期:1997年7月1日。"])
        with self.assertRaises(ValueError):
            q.accident_markers(tc, q.TC, ["†† 生效日期:1997年1月1日。"])

    def test_scope_control(self):
        for key, term, wrong in (("s47", "本條", "本條例"), ("s48", "本條例", "本條")):
            body = f'<subsection temporalId="{key}_3">就第45條而言，如{term}的規定</subsection>'
            q.execution_scope(section(key, body), key, q.TC)
            for bad in (body.replace(term, wrong), body + body, body.replace("45", "46")):
                with self.assertRaises(ValueError):
                    q.execution_scope(section(key, bad), key, q.TC)

    def test_marker_is_not_section_wide(self):
        text = "*Not yet in operation."
        body = ('<subparagraph temporalId="s54_1_a_ii">*(ii) text</subparagraph>'
                f'<editorialNote>{text}</editorialNote>')
        row = dict(chapter="622", section="s54", kind="pendingPart", en_cues="commencement",
                   en_notes_sha256=q.current.text_hash(text))
        q.inspect(row, q.EN, section("s54", body))
        for bad in (body.replace("_ii", "_i"), body.replace("*(ii)", "(ii)"),
                    body.replace("Not yet in operation", "In operation")):
            with self.assertRaises(ValueError):
                q.inspect(row, q.EN, section("s54", bad))

    def test_cue_without_a_note_cannot_be_evidence(self):
        hit = dict(cues="transition", notes_sha256="0" * 64)
        absent = dict(cues="-", notes_sha256="-")
        with self.assertRaises(ValueError):
            q.classify_pair(absent, absent)
        with self.assertRaises(ValueError):
            q.classify_pair(hit, dict(hit, notes_sha256="-"))
        self.assertEqual(q.classify_pair(hit, absent), "englishNoteOnly")
        self.assertEqual(q.classify_pair(hit, dict(hit, cues="-")), "singleCue")


if __name__ == "__main__":
    unittest.main()
