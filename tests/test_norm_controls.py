"""Controls for false equivalents, partial age comparisons and retained exception review."""
from copy import deepcopy
from dataclasses import replace
import unittest
import xml.etree.ElementTree as ET

from scripts import norm_controls as controls


class NormControlTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        _, cls.editions = controls.pinned()
        cls.data = controls.release.read(controls.DATA)
        cls.ledger = controls.selected_ledger(controls.locations(cls.data))

    def test_every_control_bound_to_two_actual_ledger_positions(self):
        controls.validate(self.data, self.editions, self.ledger)
        text = controls.release.dumps(self.data)
        self.assertEqual(controls.current.text_hash(text), controls.SHA256)
        self.assertEqual(text.encode("utf-8"), controls.DATA.read_bytes())
        self.assertEqual(len(self.ledger), 10)
        self.assertEqual(sum(c.keep for c in controls.CASES), 1)
        for case, item in zip(controls.CASES, self.data["cases"], strict=True):
            for side in item["evidence"].values():
                self.assertEqual(tuple(side["raw"]), case.raw)
                self.assertEqual(tuple(side["screened"]), case.expected)
                self.assertRegex(side["body_sha256"], r"^[a-f0-9]{64}$")
                for digest in side["context_sha256"].values():
                    self.assertRegex(digest, r"^[a-f0-9]{64}$")

    def test_synthetic_parallels_and_neighbours(self):
        # Tests the grammar itself with fresh examples, independent of XML coordinates.
        examples = [
            ("This choice shall bind the parties.", "本條無規定須出席。", "The parties shall file.", "雙方須呈交。"),
            ("The act shall not be invalid for this cause.", "決定不得僅因延誤而無效。",
             "The clerk shall not issue a permit.", "文員不得發出許可證。"),
            ("Count days that may be authorized.", "計算可獲授權的日數。",
             "The Board may authorize the trip.", "委員會可授權進行該旅程。"),
            ("A person above the age of 12 and under 16 years of age.", "12歲以上但未滿16歲的人。",
             "A person under 16 years of age.", "未滿16歲的人。"),
        ]
        for case, (en, tc, clean_en, clean_tc) in zip(controls.CASES[:-1], examples, strict=True):
            for lang, bad, clean in ((controls.EN, en, clean_en), (controls.TC, tc, clean_tc)):
                with self.subTest(chapter=case.chapter, lang=lang):
                    self.assertEqual(controls.norms.cues(bad, lang), case.raw)
                    self.assertEqual(controls.norms.screened(bad, lang), controls.ABSENT)
                    self.assertEqual(controls.norms.screened(clean, lang), case.raw)

    def test_retained_clause_still_has_exception(self):
        case = controls.CASES[-1]
        self.assertTrue(case.keep)
        self.assertEqual(case.context, ("s37ZT_1", "s37ZT_3"))
        self.assertEqual(case.expected, ("duty", "14", "-"))
        for lang, text in (
                (controls.EN, "A must apply within 14 days after notice unless extended."),
                (controls.TC, "甲須在通知後14日內申請,但如獲延期則屬例外。")):
            self.assertEqual(controls.norms.screened(text, lang), case.expected)

    def test_altered_observation_or_target_cannot_pass(self):
        case = controls.CASES[0]
        raw = {lang: case.raw for lang in controls.hkel.LANGUAGES}
        # A one-sided veto could still yield an empty pair. Require both.
        with self.assertRaises(ValueError):
            controls.verify_operands(case, raw, {**raw, controls.EN: controls.ABSENT})
        for field, value in (("raw", ["-", "0", "-"]), ("screened", ["duty", "0", "-"]),
                             ("signals", ["shall bind"]), ("xml_sha256", "0" * 64)):
            data = deepcopy(self.data)
            data["cases"][0]["evidence"][controls.EN][field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                controls.validate(data, self.editions, self.ledger)
        key = next(iter(self.ledger))
        changed = dict(self.ledger)
        changed[key] = replace(changed[key], route="context")
        with self.assertRaises(ValueError):
            controls.validate(self.data, self.editions, changed)
        data = deepcopy(self.data)
        data["cases"][-1]["evidence"][controls.TC]["context_sha256"].pop("s37ZT_3")
        with self.assertRaises(ValueError):
            controls.validate(data, self.editions, self.ledger)

    def test_missing_ambiguous_and_nonoperational_sources(self):
        element = '<subsection temporalId="s5_6" status="operational"/>'
        for payload in ("", element*2, element.replace("operational", "pending")):
            root = ET.fromstring(f'<doc xmlns="urn:fixture"><main>{payload}</main></doc>')
            with self.assertRaises(ValueError):
                controls.one_node(root, "s5_6")
        self.assertTrue(controls.anchored("A x B y C", ["A", "B", "C"]))
        self.assertFalse(controls.anchored("A x B y C", ["B", "A"]))
        self.assertFalse(controls.anchored("A x B y C", ["A", "A"]))


if __name__ == "__main__":
    unittest.main()
