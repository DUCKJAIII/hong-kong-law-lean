"""Controls for Cap. 151 XML markers, dated orders and independent note evidence."""
from contextlib import redirect_stdout
from datetime import date
from io import StringIO
from pathlib import Path
import tempfile
import unittest
from xml.etree import ElementTree as ET

from scripts import societies as s

B, C = s.OBSERVATIONS


def section(key, body):
    return (f'<section name="{key}" temporalId="{key}" status="operational" role="paragraph">'
            f'<num value="{key[1:]}">{key[1:]}.</num><heading>Test</heading>{body}</section>')


def order_b():
    return ('<main><docTitle>Societies (Suspension of Section 26C) Order</docTitle>'
            '<enactingFormula role="empoweringSection">(<ref href="/hk/cap151/s26N">'
            'Cap. 151 section 26N(1)</ref>)</enactingFormula>'
            '<commencementNote>[1 April 1991]</commencementNote>'
            + section("s2", '<content>It is declared that with effect from 1 April 1991 '
                      '<ref>section 26C</ref> of the Societies Ordinance '
                      '(<ref href="/hk/cap151">Cap. 151</ref>) shall cease to be in operation.'
                      '</content>') + '</main>')


def order_c():
    return ('<main><docTitle>《社團(第26A及26B條暫停施行)令》</docTitle>'
            '<enactingFormula role="empoweringSection">(<ref href="/hk/cap151/s26N">'
            '第151章第26N(3)條</ref>)</enactingFormula>'
            '<commencementNote>[1991年8月16日]</commencementNote>'
            + section("s2", "<content>現宣布自1991年8月16日起，本條例<ref>第26A</ref>及"
                      "<ref>26B條</ref>停止施行。</content>") + "</main>")


def note(key):
    if key == "s26C":
        content = ('Editorial Note: This section ceased to operate with effect from 1 April 1991'
                   '—see the Societies (Suspension of Section 26C) Order '
                   '(<ref href="/hk/cap151B">Cap. 151 sub. leg. B</ref>).')
    else:
        content = ('編輯附註: 本條自1991年8月16日起停止施行——見《社團(第26A及26B條暫停施行)令》'
                   '(<ref href="/hk/cap151C">第151章，附屬法例C</ref>)。')
    return ("<main>" + section(key, f'<editorialNote type="footnote"><content>{content}</content>'
                                '</editorialNote>') + "</main>")


class SocietiesTests(unittest.TestCase):
    def test_source_dates(self):
        self.assertEqual(s.parse_date("1 April 1991", s.EN), date(1991, 4, 1))
        self.assertEqual(s.parse_date("1991年8月16日", s.TC), date(1991, 8, 16))
        for value, lang in (("31 April 1991", s.EN), ("1991年2月29日", s.TC),
                            ("1991年13月1日", s.TC), ("1 April 1991", s.TC), ("19910401", s.EN)):
            with self.assertRaises(ValueError):
                s.parse_date(value, lang)

    def test_declaration_distinct_from_edition(self):
        self.assertEqual(s.check_order(ET.fromstring(order_b()), B, s.EN), date(1991, 4, 1))
        self.assertEqual(s.check_order(ET.fromstring(order_c()), C, s.TC), date(1991, 8, 16))
        with self.assertRaises(ValueError):
            s.check_order(ET.fromstring(order_b()), B._replace(effective=date(2018, 4, 26)), s.EN)

    def test_qualification_quotation_and_wrong_polarity(self):
        for text in (order_b().replace("operation.", "operation unless otherwise ordered."),
                     order_b().replace("shall cease to be", "shall be"),
                     order_b().replace("<ref>section 26C</ref>", "<quote>section 26C</quote>"),
                     order_b().replace("26N(1)", "26N(3)"), order_b().replace("/s26N", "/s26C"),
                     order_b().replace("operational", "suspended"),
                     order_b().replace('value="2"', 'value="3"'),
                     order_b().replace("1 April", "2 April", 1),
                     order_b().replace("1 April 1991", "26 April 2018"),
                     order_b().replace("</main>", section("s2", "") + "</main>")):
            with self.assertRaises(ValueError):
                s.check_order(ET.fromstring(text), B, s.EN)
        for old, new in (("停止施行", "再次施行"), ("26B條</ref>", "26C條</ref>"),
                         ("自1991年8月16日", "自1991年8月17日"), ("第26N(3)", "第26N(1)")):
            with self.assertRaises(ValueError):
                s.check_order(ET.fromstring(order_c().replace(old, new)), C, s.TC)

    def test_editorial_notes_and_markup_are_separate_observations(self):
        self.assertEqual(s.check_note(ET.fromstring(note("s26C")), B, "s26C", s.EN),
                         ("s26C", date(1991, 4, 1)))
        for key in ("s26A", "s26B"):
            self.assertEqual(s.check_note(ET.fromstring(note(key)), C, key, s.TC),
                             (key, date(1991, 8, 16)))
        for old, new in (("operational", "repealed"), ("editorialNote", "note"),
                         ("cap151B", "cap151C"), ("1 April", "2 April"),
                         ("ceased to operate", "began to operate")):
            with self.assertRaises(ValueError):
                s.check_note(ET.fromstring(note("s26C").replace(old, new)), B, "s26C", s.EN)
        with self.assertRaises(ValueError):
            s.check_note(ET.fromstring(note("s26A")), B, "s26A", s.TC)

    def test_lean_event_binding(self):
        text = s.LEAN.read_text(encoding="utf-8")
        s.check_lean(text)
        for old, new in (("19910401", "19910402"), ("19910816", "19910815"),
                         ("19910401, .suspendC", "19910401, .reviveC"), ("20261207", "20261208")):
            with self.assertRaises(ValueError):
                s.check_lean(text.replace(old, new))

    def test_frozen_release_required(self):
        docs = s.editions()
        self.assertEqual(len(docs), 6)
        with tempfile.TemporaryDirectory() as directory:
            d = Path(directory)
            (d / "complete").mkdir()
            (d / "complete/audit.json").write_bytes(b"{}")
            with self.assertRaisesRegex(ValueError, "Audit differs"):
                s.extract(d, docs)
        output = StringIO()
        with redirect_stdout(output):
            s.main(["--check"])
        self.assertIn("Offline check only", output.getvalue())


if __name__ == "__main__":
    unittest.main()
