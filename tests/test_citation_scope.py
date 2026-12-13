"""Scope controls for the 7 December 2026 HKeL address projection."""
import unittest
import xml.etree.ElementTree as ET

from scripts import citation_scope as cs


META = {"current": "true", "status": "InEffect", "status_code": "1", "pencil_marked": "false"}
WANTED = {("s1_1", "s1_2")}
ROW = dict(chapter="42", source="s1_1", target="s1_2", occurrences=1, en="operational",
           tc="operational", printed_en="", printed_tc="")


def side(ref, lead="", tail="", meta=META, key="s1_2", parent="operational"):
    xml = f"""<law><main><part status="{parent}"><section temporalId="s1" status="operational">
    <num>1.</num>{lead}
    <subsection temporalId="s1_1"><num>(1)</num><content>{ref}</content></subsection>
    <subsection temporalId="{key}"><num>(2)</num><content>Text</content></subsection>
    {tail}</section></part></main></law>"""
    return cs.inspect(ET.fromstring(xml), meta, WANTED)


def combine(en, tc, row=ROW):
    return cs.combine("42", row, {cs.EN: en, cs.TC: tc})


class FormTests(unittest.TestCase):
    def test_explicit_section_in_identical_container(self):
        en, tc = side("<ref>section 1(2)</ref>"), side("<ref>第1(2)條</ref>")
        e = combine(en, tc)
        p = cs.profile(ROW, e, "O", None, set())
        self.assertEqual((p.relation, p.rule()), ("sameProvision", "s17_2"))
        self.assertEqual(cs.profile(ROW, e, "S", None, set()).rule(), "s31_2")
        sub = combine(side("<ref>subsection (2)</ref>"), side("<ref>第(2)款</ref>"))
        self.assertEqual(cs.profile(ROW, sub, "O", None, set()).rule(), "s17_3")
        self.assertEqual(cs.profile(ROW, sub, "S", None, set()).rule(), "s31_3")
        with self.assertRaises(ValueError):
            combine(en, side("<ref>第(2)款</ref>"))

    def test_other_chapter_across_a_list(self):
        en = side("<ref>section 1(2)</ref>", tail="<continued>of the Road Traffic Ordinance</continued>")
        tc = side("<ref>第1(2)條</ref>", lead="<leadIn>《道路交通條例》——</leadIn>")
        e = combine(en, tc)
        self.assertEqual((e.flags_en, e.flags_tc), ("frame", "frame"))
        p = cs.profile(ROW, e, "O", None, set())
        self.assertFalse(p.possible(ROW, all_checks=False))

    def test_status_and_former_are_independent(self):
        en = side("former <ref>section 1(2)</ref>", parent="pending")
        tc = side("原有<ref>第1(2)條</ref>", meta={**META, "pencil_marked": "true"})
        p = cs.profile(ROW, combine(en, tc), "O", None, set())
        self.assertEqual(p.path, "statusHold")
        self.assertTrue(p.time)
        self.assertFalse(p.possible(ROW, all_checks=True))

    def test_repeated_and_different_multiplicity(self):
        e = combine(side("<ref>section 1(2)</ref>" * 2), side("<ref>第1(2)條</ref>"))
        self.assertEqual((e.en_count, e.tc_count), (2, 1))
        p = cs.profile(ROW, e, "O", None, set())
        self.assertTrue(p.repeated)
        self.assertFalse(p.possible(ROW, all_checks=False))
        with self.assertRaises(ValueError):
            cs.profile({**ROW, "occurrences": 2}, e, "O", None, set())

    def test_unlinked_ref_and_context_veto(self):
        for bad in ('<ref href="/hk/cap1">section 1(2)</ref>', '<ref idref="target">section 1(2)</ref>',
                    "<ref>section 1(2)</ref> of Part I", "<ref>1(2)</ref>",
                    "<quotedStructure><ref>section 1(2)</ref></quotedStructure>"):
            with self.subTest(xml=bad):
                self.assertFalse(side(bad).hits)

    def test_printed_alternatives_need_both_editions(self):
        en, tc = side("<ref>section 1(2)</ref>", key="s1_3"), side("<ref>第1(2)條</ref>", key="s1_4")
        row = {**ROW, "en": "missing", "tc": "missing", "printed_en": "s1_3", "printed_tc": "s1_4"}
        e = combine(en, tc, row)
        p = cs.profile(row, e, "S", None, set())
        self.assertEqual(p.path, "printedAlternative")
        self.assertFalse(p.possible(row, all_checks=False))
        self.assertTrue(p.possible(row, all_checks=True))
        with self.assertRaises(ValueError):
            combine(en, tc, {**row, "printed_tc": ""})

    def test_statutory_note_requires_its_own_review(self):
        n = "<statutoryNote><ref>section 1(2)</ref></statutoryNote>"
        p = cs.profile(ROW, combine(side(n), side(n)), "O", None, set())
        self.assertTrue(p.note)
        self.assertEqual(p.direction, "ordinary")
        self.assertFalse(p.possible(ROW, all_checks=False))


class FrozenCitationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = cs.addresses.read_rows(cs.addresses.HITS.read_text(encoding="utf-8"))
        cls.entries = cs.decode(cs.TABLE.read_text(encoding="utf-8"))
        cls.profiles = cs.project(cls.rows, cls.entries)
        cls.index = {e[:3]: p for e, p in zip(cls.entries, cls.profiles, strict=True)}

    def test_controls(self):
        p = self.index
        self.assertEqual(p["444", "s3_1", "s3_1"].direction, "university")
        self.assertEqual(p["625", "s5_1", "s5_1"].direction, "ehealth")
        self.assertEqual(p["625", "s26P", "s12"].direction, "ehealth")
        self.assertEqual(p["109", "s46AA_6_a_i", "s44"].direction, "roadTraffic")
        self.assertEqual(p["109", "s46AA_6_a_iv", "s111"].direction, "roadTraffic")
        self.assertEqual(p["A305", "s123", "s3"].direction, "amendsCapOne")
        self.assertEqual(p["A601", "s6_2", "s1"].direction, "schedule")
        self.assertEqual(p["155M", "s28_2_b", "s63"].direction, "outsideInstrument")
        self.assertTrue(p["1117", "s8_1", "s6_1_h"].reused)
        self.assertTrue(p["571", "s307A_2", "s307G_2"].note)

    def test_no_silent_scope_change(self):
        changed = list(self.entries)
        changed[0], changed[1] = changed[1], changed[0]
        with self.assertRaises(ValueError):
            cs.project(self.rows, changed)
        with self.assertRaises(ValueError):
            cs.profile(ROW, cs.Evidence("42", "s1_1", "s1_2", "section", 1, 1, "-", "-"), "I", None, set())

    def test_every_hit_and_scenario(self):
        report = cs.summary(self.rows, self.entries, self.profiles)
        self.assertEqual(report, cs.release.read(cs.RESULT))
        self.assertEqual(len(self.index), 22639)
        self.assertEqual(report["by_form"]["subdivision"], 31)
        self.assertEqual(report["by_relation"]["identicalKey"], 2)
        self.assertEqual(report["reused_target_number"], 8)
        self.assertEqual(report["both_operational_by_flag"]["amendment"], 68)
        self.assertEqual(report["hypothetical_candidates"]["basicChecks"]["groups"], 16077)
        self.assertEqual(report["hypothetical_candidates"]["allChecks"]["groups"], 20378)
        self.assertEqual(cs.lean(self.rows, self.profiles, report), cs.LEAN.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
