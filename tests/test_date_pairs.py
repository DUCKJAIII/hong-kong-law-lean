"""Date-token grammar, negative controls and the pinned bilingual review queue."""
import csv
import unittest
from xml.etree import ElementTree as ET

from scripts import date_pairs as d


def section(text, number="1", status="operational", key="s1"):
    return (f'<section temporalId="{key}" status="{status}"><num>{number}.</num>'
            + text + "</section>")


def project(inner, lang=d.EN):
    return d.projections(ET.fromstring(section(inner)), "s1", lang)


class GregorianTokens(unittest.TestCase):
    def test_supported_forms(self):
        self.assertEqual(d.dates("31st day of December, 1998. Sept. 2, 2000. 1 Mar 2012.", d.EN),
                         ["19981231", "20000902", "20120301"])
        self.assertEqual(d.dates(d.scan.normal("２０２４年２月２９日， 2000 年 2 月 29 日"), d.TC),
                         ["20240229", "20000229"])
        self.assertEqual(d.dates("1 March 2020 to 2 March 2020", d.EN), ["20200301", "20200302"])

    def test_invalid_does_not_count_as_agreement(self):
        bad = d.dates("29 February 1900", d.EN)
        self.assertEqual(bad, ["!19000229"])
        self.assertEqual(d.compare(bad, bad), "invalid")
        self.assertEqual(d.decode("!19000229"), bad)
        for encoded in ("19000229", "!20000229", "19970532", "1997-05-03", "00112233", ""):
            with self.subTest(encoded=encoded), self.assertRaises(ValueError):
                d.decode(encoded)

    def test_no_implied_components(self):
        self.assertEqual(d.dates("26 September to 4 October 1977", d.EN), ["19771004"])
        self.assertEqual(d.dates("1977年9月26日至10月4日", d.TC), ["19770926"])
        self.assertEqual(d.dates("1987年7月之前 1.10.1988", d.TC), [])
        self.assertEqual(d.dates("1.10.1988 or 1/10/1988", d.EN), [])
        self.assertEqual(d.dates("1 May 0001 126 May 2100 1 May 20241", d.EN), [])

    def test_multisets_with_repetition(self):
        a, b, c = "20200101", "20200102", "20200103"
        self.assertEqual(d.compare([a], [a]), "same")
        self.assertEqual(d.compare([a, b, b], [b, a, b]), "reordered")
        self.assertEqual(d.compare([a, b, b], [b, a, a]), "multiplicity")
        self.assertEqual(d.compare([a, a], [b, a]), "subset")
        self.assertEqual(d.compare([a, b, b], [a, c]), "different")
        self.assertEqual(d.compare([a], []), "englishOnly")
        self.assertEqual(d.compare([], [a]), "chineseOnly")
        with self.assertRaises(ValueError):
            d.compare([], [])


class Projection(unittest.TestCase):
    def test_editorial_notes_and_body_stay_separate(self):
        observed = project("""
          <heading>2 January 2000</heading>
          <content>before <ref>3 January 2000</ref>
            <sourceNote>4 January 2000</sourceNote>
            <commencementNote>5 January 2000</commencementNote>
            <quotedStructure>6 January 2000</quotedStructure>
            <quotedText>7 January 2000</quotedText>
            <ref xml:lang="zh-Hant">8 January 2000</ref>
            <editorialNote>9 January 2000 <sourceNote>6 January 2000</sourceNote></editorialNote>
          </content>
          <editorialNote>and<br/>10 January 2000</editorialNote>""")
        self.assertEqual(d.dates(observed["body", "s1"], d.EN), ["20000103"])
        self.assertEqual(d.dates(observed["note", "s1"], d.EN), ["20000109", "20000110"])

    def test_no_crossing_a_break_or_borrowing_a_sibling(self):
        observed = project("""
          <content>1 <sourceNote>ignored</sourceNote> May 2020</content>
          <subsection temporalId="s1_1"><num>(1)</num><content>2 May 2020</content></subsection>
          <subsection temporalId="s1_2"><num>(3)</num><content>3 May 2020</content></subsection>
          <subsection temporalId="s1_4" status="repealed"><num>(4)</num><content>4 May 2020</content></subsection>""")
        self.assertEqual(d.dates(observed["body", "s1"], d.EN), [])
        self.assertEqual(d.dates(observed["body", "s1_1"], d.EN), ["20200502"])
        self.assertNotIn(("body", "s1_2"), observed)
        self.assertNotIn(("body", "s1_3"), observed)
        self.assertNotIn(("body", "s1_4"), observed)

    def test_duplicated_child_path_withheld(self):
        x = '<paragraph temporalId="s1_a"><num>(a)</num><content>3 July 2001</content></paragraph>'
        self.assertNotIn(("body", "s1_a"), project(x * 2))
        extra = ('<paragraph temporalId="s1_a"><num>(a)</num>'
                 '<subparagraph temporalId="s1_a_i"><num>(i)</num><content>4 July 2001</content>'
                 '</subparagraph></paragraph>')
        self.assertNotIn(("body", "s1_a_i"), project(x + extra))

    def test_definition_sibling_layout(self):
        body = '<paragraph temporalId="s1_a"><num>(a)</num><content>3 July 2001</content></paragraph>'
        title = "<term>term</term>"
        a = project("<def>" + title + body + "</def>")
        b = project("<def>" + title + "</def>" + body)
        for observed in (a, b):
            self.assertEqual(d.dates(observed["body", "s1"], d.EN), ["20010703"])
            self.assertNotIn(("body", "s1_a"), observed)

    def test_main_section_does_not_collide_with_an_appendix(self):
        eligible = {"current": "true", "pencil_marked": "false", "status": "InEffect", "status_code": "1"}
        def keys(main):
            root = ET.fromstring("<law><main>" + main + "</main></law>")
            return set(d.sections(root, eligible, 1))
        one = section("<content>15 June 1995</content>")
        self.assertEqual(keys(one + "<appendix>" + section("", key="app0_s1") + "</appendix>"), {"s1"})
        self.assertEqual(keys(one + one), set())
        self.assertEqual(keys(section("", number="2")), set())
        self.assertEqual(keys(section("", status="pending")), set())


class DatedEvidence(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with d.DATA.open(encoding="utf-8") as source:
            rows = list(csv.reader(source, delimiter="\t"))
        cls.rows = rows[1:]

    def test_all_dates_replay_offline(self):
        summary = d.check()
        self.assertEqual(summary["date_sites"], 3464)
        self.assertEqual(summary["date_bearing_sections"], 2410)
        self.assertEqual(summary["tokens"], {d.EN: 4447, d.TC: 4447})
        self.assertFalse(summary["legal_date_selected"])
        controls = {r["chapter"]: r for r in summary["contextual_review"]}
        self.assertEqual(len(summary["contextual_review"]), 7)
        self.assertEqual(controls["282"]["en_unmatched"], ["19970101"])
        self.assertEqual(controls["282"]["tc_unmatched"], ["19970701"])
        self.assertEqual(controls["413H"]["question"], "interval")
        self.assertEqual(controls["558N"]["question"], "sharedYear")
        self.assertEqual(controls["50A"]["source"], "s38_4")

    def test_wrong_metadata_or_classification(self):
        for index, new in ((1, "s3"), (3, "note"), (4, "2"), (10, "invalid"), (11, "00")):
            row = list(self.rows[0])
            row[index] = new
            with self.subTest(index=index), self.assertRaises(ValueError):
                d.verify_rows([row, *self.rows[1:]])
        with self.assertRaises(ValueError):
            d.verify_rows([self.rows[0], *self.rows])

    def test_generation_is_bounded(self):
        original = "before\n" + d.BEGIN + "\nold\n" + d.END + "\nafter"
        updated = d.generated(original, self.rows)
        self.assertEqual(updated, d.generated(updated, self.rows))
        self.assertTrue(updated.startswith("before\n"))
        self.assertTrue(updated.endswith("\nafter"))
        with self.assertRaises(ValueError):
            d.generated(original + d.BEGIN, self.rows)


if __name__ == "__main__":
    unittest.main()
