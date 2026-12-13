"""Offline bilingual appointment controls. Full replay is scripts/appointments.py --from D --check."""
from dataclasses import replace
import unittest
import xml.etree.ElementTree as ET

from scripts import appointments as ap


def pair(en, tc, key="s7_1", tc_key=None, route="ready"):
    return ap.project("9", "2001-01-01",
                      ap.norms.Row(4, key, "ready", text=en),
                      ap.norms.Row(6, tc_key or key, route, text=tc))


class AppointmentTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.editions = ap.pinned()
        cls.rows = ap.decode(ap.TABLE.read_bytes().decode("utf-8"))
        cls.index = {(r.chapter, r.printed): r for r in cls.rows}

    def test_frozen_evidence(self):
        ap.validate(self.rows, self.editions)
        report = ap.summary(self.rows, self.editions)
        self.assertEqual(report["projection_sha256"], ap.SHA256)
        self.assertEqual(ap.release.dumps(report).encode(), ap.RESULT.read_bytes())
        self.assertEqual(ap.lean(self.rows).encode(), ap.LEAN.read_bytes())
        self.assertEqual((len(self.index), report["chapters"]), (116, 88))
        self.assertEqual(report["source_mandates"], {"authority": 65, "duty": 51})
        self.assertEqual(report["visible_conditions"]["unmarked"], 103)
        self.assertEqual(report["years_ceiling"], {"3": 1})
        self.assertNotIn(("151", "s26B_1"), self.index)

    def test_real_locations(self):
        ma = self.index["66", "s5A_1"]
        self.assertEqual((ma.actor_en, ma.actor_tc, ma.modal_en, ma.modal_tc),
                         ("Financial Secretary", "財政司司長", "shall", "須"))
        university = self.index["1132", "s4_4"]
        self.assertEqual((university.modal_en, university.modal_tc, university.hint_en, university.hint_tc),
                         ("may", "可", "councilRecommendation", "councilRecommendation"))
        self.assertEqual(self.index["581", "s19_1"].hint_tc, "priorFSApproval")
        self.assertEqual(self.index["261", "s3_5_a"].years_tc, "3")

    def test_both_languages_must_supply_matching_cues(self):
        en, tc = "The Chief Executive may appoint any public officer.", "行政長官可委任任何公職人員。"
        self.assertEqual(pair(en, tc).object_en, "publicOfficer")
        for bad in ("行政長官須委任任何公職人員。", "局長可委任任何公職人員。",
                    "行政長官可委任任何人。", "行政長官不可委任任何公職人員。", ""):
            self.assertIsNone(pair(en, bad))
        for bad in ("The Chief Executive may not appoint any public officer.",
                    "The Chief Executive may ask the Board to appoint any public officer.",
                    "The Chief Executive may appoint a panel of public officers.",
                    "The Chief Executive may appoint any public officer, subject to section 9.",
                    "The Chief Executive may appoint any public officer and may appoint another.",
                    "The Chief Executive may appoint any public officer with the consent of the Board."):
            self.assertIsNone(pair(bad, tc))
        self.assertIsNone(pair(en, tc, tc_key="s7_2"))
        self.assertIsNone(pair(en, tc, key="s7_1@abc"))
        for route in ("fragment", "container", "duplicate", "held"):
            self.assertIsNone(pair(en, tc, route=route))

    def test_condition_type_actor_and_timing(self):
        en = "The Board must, with the prior approval of the Financial Secretary, appoint an auditor."
        tc = "管理局必須在獲得財政司司長的事先批准下,委任一名核數師。"
        self.assertEqual(pair(en, tc).hint_en, "priorFSApproval")
        self.assertIsNone(pair(en, "管理局須委任一名核數師。"))
        self.assertIsNone(pair(en, "管理局須在財政司司長批准下,委任一名核數師。"))
        self.assertIsNone(pair(en, tc.replace("財政司司長", "行政長官")))
        self.assertIsNone(pair(en, "管理局須根據校董會的推薦而委任一名核數師。"))
        self.assertIsNone(pair(en, tc.replace("批准", "同意")))

    def test_term_needs_both_explicit_bounds(self):
        en = "The Board shall appoint a member for a term not exceeding 3 years."
        tc = "管理局須委任一名委員,其任期不超過3年。"
        self.assertEqual(pair(en, tc).years_en, "3")
        self.assertIsNone(pair(en, tc.replace("3年", "5年")))
        self.assertIsNone(pair(en, "管理局須委任一名委員。"))
        self.assertIsNone(pair(en.replace("not exceeding", "of"), tc.replace("不超過", "為")))

    def test_whole_section_hold_including_notes_outside_subsection(self):
        for kind in ("editorialNote", "commencementNote"):
            root = ET.fromstring('<doc xmlns="urn:test"><main><part>'
                                 '<section status="operational"><num>26B.</num>'
                                 '<subsection><num>(1)</num><content>Text</content></subsection>'
                                 f'<{kind}>停止施行</{kind}></section>'
                                 '<section status="operational"><num>27.</num><sourceNote>Old</sourceNote>'
                                 '</section></part></main></doc>')
            self.assertEqual(ap.withheld_sections(root), {"s26B"})

    def test_metadata_digest_and_lean_inputs(self):
        row = self.index["1132", "s4_4"]
        for problem in (dict(version="2000-01-01"), dict(printed='s4_4"'), dict(hint_en="unmarked"),
                        dict(actor_en="Council"), dict(modal_en="must"), dict(years_tc="5"),
                        dict(tc_sha256="broken"), dict(en_pos=0)):
            with self.subTest(problem=problem), self.assertRaises(ValueError):
                ap.validate([replace(row, **problem)], self.editions)
        with self.assertRaises(ValueError):
            ap.validate([row, row], self.editions)
        with self.assertRaises(ValueError):
            ap.decode(ap.render([row]).replace("\t25\t", "\t025\t", 1))
        changed = [replace(r, tc_sha256="0" * 64) if r == row else r for r in self.rows]
        self.assertNotEqual(ap.current.text_hash(ap.render(changed)), ap.SHA256)


if __name__ == "__main__":
    unittest.main()
