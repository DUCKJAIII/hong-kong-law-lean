"""Boundary cases for recovering whole clauses from previously withheld fragments."""
from dataclasses import replace
import unittest
import xml.etree.ElementTree as ET

from scripts import clause_lists as cl


def clause(lead="A notice must—", items=("include the name; and", "bear the date."), tail=""):
    parts = "".join(f'<paragraph temporalId="s3_1_{k}"><num>({k})</num>'
                    f'<content>{value}</content></paragraph>'
                    for k, value in zip("abcdefghijklmnopqrstuvwxyz", items))
    return ('<doc xmlns="urn:sample"><main><section temporalId="s3" status="operational">'
            '<num>3.</num><subsection temporalId="s3_1"><num>(1)</num>'
            f'<leadIn>{lead}</leadIn>{parts}{tail}</subsection></section></main></doc>')


def scan(text, lang=cl.EN):
    return cl.inspect(ET.fromstring(text), lang).get("s3_1")


class ClauseListTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = cl.decode(cl.TABLE.read_bytes().decode("utf-8"))
        cls.editions = cl.editions()
        cls.index = {(r.chapter, r.printed): r for r in cls.rows}

    def test_provenance_and_reproduction(self):
        wanted = cl.validate(self.rows, self.editions)
        self.assertEqual(len(wanted), 4120)
        cl.crosswalk(wanted)
        report = cl.summary(self.rows)
        self.assertEqual(report["projection_sha256"], cl.SHA256)
        self.assertEqual(report["paired_lists"], 585)
        self.assertEqual(report["paired_items"], 1475)
        self.assertEqual(report["chapters"], 235)
        self.assertEqual(report["links"], {"all": 510, "any": 75})
        self.assertEqual(cl.release.dumps(report).encode(), cl.RESULT.read_bytes())
        self.assertEqual(cl.lean(self.rows).encode(), cl.LEAN.read_bytes())

    def test_named_sources_and_units(self):
        for location, family in [
                (("10", "s60K_3"), ("checklist", "all")),
                (("610", "s10_2"), ("refusal", "any")),
                (("106AG", "s7_1"), ("applicability", "all")),
                (("374", "s63_1"), ("applicability", "any")),
                (("228", "s7_2"), ("elements", "all"))]:
            self.assertEqual(self.index[location].model, family)
        self.assertEqual(self.index["610", "s10_2"].tc, "keJuJueAny")
        self.assertEqual(self.index["106AG", "s7_1"].letters, "abc")
        # These require an exception, a nested clause, or a different connector.
        for loc in (("622", "s107_3"), ("10", "s60K_2"), ("115", "s37ZT_3")):
            self.assertNotIn(loc, self.index)

    def test_connectors(self):
        self.assertEqual(scan(clause())[:2], ("must", "; and"))
        self.assertEqual(scan(clause("通知須——", ("列明姓名；及", "註明日期。")), cl.TC)[:2], ("xu", ";及"))
        self.assertEqual(cl.connector(cl.EN, ["A;", "B; or", "C."], False), "; or")
        for xs in (["A; and", "B; or", "C."], ["A", "B; and", "C."], ["A;", "B."],
                   ["A; but", "B."], ["A; or", "B;"], ["A; and", "B. Unless C."],
                   ["; or", "B."], ["A; and", "B; and", "C."], ["A; or", "B; C."]):
            self.assertIsNone(cl.connector(cl.EN, xs, False))
        self.assertIsNone(cl.classify("must", "xu", "; and", ";或"))
        self.assertIsNone(cl.classify("must", "xu", "; or", ";或"))
        self.assertIsNone(cl.classify("must", "shiYong", "; and", ";及"))
        self.assertIsNone(cl.classify("mayRefuseIf", "keJuJue", "; and", ";及"))

    def test_closed_and_unambiguous_lead(self):
        for lead in ("A person may—", "A person must not—", "A person who commits an offence is liable—",
                     "This section applies only if—", "The document must include—", "An order may require—",
                     "The clerk must, unless exempted—", "A person commits an offence if he, without excuse—"):
            self.assertIsNone(scan(clause(lead)))
        self.assertIsNone(scan(clause(items=("do X unless exempted; and", "do Y."))))
        self.assertIsNone(scan(clause("無須——", ("甲；及", "乙。")), cl.TC))
        self.assertIsNone(scan(clause("如符合以下所有情況,則本條適用——", ("甲；或", "乙。")), cl.TC))
        self.assertIsNone(scan(clause(tail="<continued>unless excused.</continued>")))
        self.assertIsNone(scan(clause("任何人——", ("甲；及", "乙，")), cl.TC))
        chinese = clause("任何人——", ("甲；及", "乙，"), "<continued>即屬犯罪。</continued>")
        self.assertEqual(scan(chinese, cl.TC)[:2], ("jiShuFanZui", ";及"))
        self.assertIsNone(scan(chinese.replace("即屬犯罪。", "可處罰款。"), cl.TC))

    def test_no_repair_of_xml_or_status(self):
        for bad in (
            clause().replace("(b)", "(c)"),
            clause().replace("s3_1_a", "s3_1_b"),
            clause().replace("operational", "repealed"),
            clause().replace("<paragraph ", '<paragraph status="pending" ', 1),
            clause().replace("<content>", '<content xml:lang="zh-Hant">', 1),
            clause().replace("date.", "date.<subparagraph><content>X</content></subparagraph>"),
            clause().replace("</section>", "<editorialNote>Review.</editorialNote></section>"),
            clause().replace("</section>", "<commencementNote>[Day]</commencementNote></section>"),
            clause().replace("</subsection>", "<proviso>More.</proviso></subsection>"),
            clause().replace("</leadIn>", "</leadIn> other words"),
            clause().replace("</paragraph>", "<continued>more</continued></paragraph>", 1),
            clause(items=["A."]), clause(items=["A;"]*7+["A; and", "B."]),
        ):
            self.assertIsNone(scan(bad))

    def test_bad_frozen_inputs(self):
        src = self.index["610", "s10_2"]
        for changed in (dict(version="1900-01-01"), dict(printed="s10_2#"),
                        dict(positions_en="161,161,163"), dict(positions_tc="164,165"),
                        dict(link_en="; and"), dict(en="must"), dict(letters="ac"), dict(digest_en="bad")):
            with self.subTest(changed=changed), self.assertRaises(ValueError):
                cl.validate([replace(src, **changed)], self.editions)
        with self.assertRaises(ValueError):
            cl.validate([src, src], self.editions)


if __name__ == "__main__":
    unittest.main()
