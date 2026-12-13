"""Offline integrity, XML scoping and negative controls for numeric label pairs."""
from collections import Counter
from copy import deepcopy
import json
import unittest
import xml.etree.ElementTree as ET

from scripts import exchange as ex


def tree(body, status="operational"):
    return ET.fromstring(
        '<doc xmlns="urn:test" xmlns:xlink="http://www.w3.org/1999/xlink"><main>'
        f'<section temporalId="s9" status="{status}">{body}</section></main></doc>')


class ExchangeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.meta, cls.editions, cls.expected = ex.pinned()
        cls.data = json.loads(ex.DATA.read_bytes())
        cls.rows = cls.data["rows"]
        cls.by_id = {(r["chapter"], r["temporalId"]): r for r in cls.rows}

    def test_every_observation_reproduces_both_artifacts(self):
        ex.validate(self.data, self.expected)
        self.assertEqual(len(self.by_id), 471)
        self.assertEqual(len({cap for cap, _ in self.by_id}), 139)
        self.assertEqual(Counter(r["level"] for r in self.rows),
                         {"section": 50, "subsection": 237, "paragraph": 148, "subparagraph": 36})
        self.assertEqual([sum(len(r[k]) for r in self.rows) for k in ("en", "tc")], [1197, 1197])
        self.assertEqual(max(len(r["en"]) for r in self.rows), 147)
        self.assertEqual(ex.render(self.data).encode(), ex.DATA.read_bytes())
        self.assertEqual(ex.current.file_hash(ex.DATA), ex.FRAGMENTS_SHA256)
        generated = ex.lean(self.rows)
        self.assertEqual(generated.count("checked := by decide +kernel"), 471)
        self.assertEqual(generated.encode(), ex.LEAN.read_bytes())

    def test_priority_pairs_include_the_shared_labels(self):
        adoption = self.by_id["290", "s28_1_b"]
        self.assertEqual(adoption["en"], ["section 27A(3)"])
        self.assertEqual(adoption["tc"], ["第27(3)條"])
        records = self.by_id["622", "s619_6_b"]
        self.assertEqual(records["en"], ["section 64", "section 481(1)"])
        self.assertEqual(records["tc"], ["第483(1)條", "第64條"])
        self.assertEqual((records["observed"], records["comparison"]), ("481(1)", "483(1)"))
        title = self.by_id["369C", "s271"]
        self.assertEqual((title["en"], title["tc"]), (["Regulations 1935"], ["第6條"]))

    def test_source_order_unlinked_labels_and_raw_whitespace(self):
        doc = tree('<content><ref>section\n   3(i)</ref> <ref href="/hk/cap2">2</ref>'
                   '<ref xlink:href="url">14</ref><ref idref="x">17</ref><ref>7, 8</ref>'
                   '<ref>2<em>(b)</em></ref></content><heading><ref>88</ref></heading>'
                   '<note><ref>33</ref></note><subsection temporalId="s9_1"><ref>1</ref></subsection>'
                   '<continued><ref>(b)</ref></continued><schedule><ref>44</ref></schedule>')
        self.assertEqual(ex.extract(doc, {"s9", "s9_1"}), {
            "s9": ("section", ["section\n   3(i)", "2(b)", "(b)"]),
            "s9_1": ("subsection", ["1"])})

    def test_reject_missing_duplicate_misplaced_and_non_operational_scopes(self):
        node = '<subsection temporalId="s9_1"><ref>1</ref></subsection>'
        for doc, wanted in [
            (tree(""), "s9_1"), (tree(node * 2), "s9_1"),
            (tree(node.replace("s9_1", "s8_1")), "s8_1"),
            (tree(node, "pending"), "s9_1"), (tree(node, "repealed"), "s9_1"),
            (ET.fromstring("<doc><main/><main/></doc>"), "s9"),
        ]:
            with self.subTest(scope=wanted), self.assertRaises(ValueError):
                ex.extract(doc, {wanted})

    def test_counts_preserve_repetition_parentheses_and_case(self):
        labels = ex.signatures(["rule 5(l)", "第5(l)條", "5(1)", "(4)", "4條", "第5(A)", "5(a)"])
        self.assertEqual(labels, {"5(l)": 2, "5(1)": 1, "(4)": 1, "4": 1, "5(A)": 1, "5(a)": 1})
        for malformed in ([], ["2)"], ["《條例》"], ["3.2"], ['a"b'], ["1", 3], ["2(a)(b)(c)(d)(e)(f)"]):
            with self.subTest(labels=malformed), self.assertRaises(ValueError):
                ex.signatures(malformed)
        original = self.by_id["290", "s28_1_b"]
        identity = self.expected["290", "s28_1_b"]
        with_self_match = dict(original, en=["27(3)", "27A(3)"], tc=["27(3)", "27(3)"])
        ex.validate_row(with_self_match, identity)
        for candidate in (
            dict(original, en=["27(3)"]), dict(original, tc=["27A(3)"]),
            dict(original, en=original["en"] * 2, tc=original["tc"] * 2),
            dict(original, tc=original["tc"] + ["3"]),
        ):
            with self.assertRaises(ValueError):
                ex.validate_row(candidate, identity)

    def test_frozen_record_identity_and_unchanged_pairs(self):
        original = self.by_id["622", "s619_6_b"]
        identity = self.expected["622", "s619_6_b"]
        for field, bad in (("chapter","290"), ("temporalId","s619_6_c"), ("version","2018-01-01"),
                           ("en_sha256","0" * 64), ("tc_sha256","0" * 64), ("level","schedule"),
                           ("observed","483(1)"), ("comparison","481(1)")):
            with self.subTest(field=field), self.assertRaises(ValueError):
                ex.validate_row({**original, field:bad}, identity)
        for changes in ({"release":"another"}, {"rows":self.rows[:-1]},
                        {"rows":[self.rows[1], self.rows[0], *self.rows[2:]]}):
            with self.assertRaises(ValueError):
                ex.validate({**self.data, **changes}, self.expected)
        # Removing shared material from both sides could preserve the discrepancy.
        # Pin the raw fragments as well as the two residuals to detect this.
        altered = deepcopy(self.data)
        entry = next(r for r in altered["rows"] if r["chapter"] == "622" and r["temporalId"] == "s619_6_b")
        entry["en"][0], entry["tc"][1] = "section 65", "第65條"
        ex.validate(altered, self.expected)
        self.assertNotEqual(ex.current.text_hash(ex.render(altered)), ex.FRAGMENTS_SHA256)


if __name__ == "__main__":
    unittest.main()
