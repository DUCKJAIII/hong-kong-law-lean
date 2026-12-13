"""Compact review material is optional. No external requests or credentials."""
import os
from pathlib import Path
import unittest
import xml.etree.ElementTree as ET
from scripts import review_pack as p


class PackTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = p.index()
        cls.src = ('<section temporalId="s5" status="operational"><num>5.</num>'
                   '<heading>Application</heading><editorialNote>Check date</editorialNote>'
                   '<leadIn>If X</leadIn><paragraph temporalId="s5_1"><num>(a)</num>'
                   '<content>Do <em>this</em> within 5 days.<sourceNote>Former</sourceNote></content>'
                   '</paragraph><paragraph><num>(b)</num><content>Separate</content></paragraph>'
                   '<continued>unless Y.</continued></section>')

    def test_disjoint_progress(self):
        a = p.progress(self.rows)
        self.assertEqual(a["paired_main"], a["reader_absent"]+a["reader_present"])
        self.assertEqual(a["reader_absent"], a["absent_with_pattern"]+a["absent_without_pattern"])
        self.assertIsNone(a["legal_completeness"])
        counts = p.release.read(p.coverage.SUMMARY)["totals"]
        self.assertEqual((a["reader_present"], a["reader_absent"]),
                         (counts["paired_with_reader"], counts["paired_without_reader"]))

    def test_frame_and_literal_print(self):
        x = p.context(ET.fromstring(self.src),"s5_a",p.EN)
        self.assertEqual(x["target"],"(a) Do this within 5 days.")
        self.assertEqual(x["omitted"],["s5_b"])
        self.assertEqual(x["key"],"s5_1")
        self.assertIn(("s5","leadIn","If X"), x["frames"])
        self.assertIn(("s5","continued","unless Y."), x["frames"])
        self.assertEqual(x["notes"],[("editorialNote","Check date"),("sourceNote","Former")])
        meta = {lang: {"version":"2026-01-01","title":"Synthetic"} for lang in p.hkel.LANGUAGES}
        parts = dict.fromkeys(p.hkel.LANGUAGES,x)
        item = dict(reader="0",patterns="0",caution="1")
        args = ("888","s5_a",meta,parts,item)
        s = p.render(*args,6000)
        self.assertIn("HOLD",s)
        self.assertNotIn("Separate",s)
        with self.assertRaises(ValueError):
            p.render(*args,len(s)-1)

    def test_no_fuzzy_match(self):
        for xml,key in [(self.src,"s5_1"),(self.src,"s5_A"),(self.src,"s6_a"),
                        (self.src.replace("(b)","(a)"),"s5_a"),
                        (self.src.replace('temporalId="s5_1"', 'status="pending"'),"s5_a")]:
            with self.assertRaises(ValueError):
                p.context(ET.fromstring(xml),key,p.EN)

    def test_nested_proviso_keeps_both_introductions(self):
        xml = self.src.replace("<paragraph temporalId", "<content><proviso><leadIn>Provided</leadIn><paragraph temporalId")
        xml = xml.replace("<continued>", "</proviso></content><continued>")
        result = p.context(ET.fromstring(xml), "s5_a",p.EN)
        self.assertIn(("s5","content/proviso/leadIn","Provided"),result["frames"])
        self.assertIn(("s5","leadIn","If X"),result["frames"])
        self.assertEqual(result["levels"],["section","content","proviso","paragraph"])
        with self.assertRaises(ValueError):
            p.context(ET.fromstring(xml.replace("<content><proviso>",'<content><proviso status="pending">')),
                      "s5_a",p.EN)

    @unittest.skipUnless(os.getenv("HKLAW_ALIGNMENT_DIR"), "use the pinned archives for source checks")
    def test_originals(self):
        folder=Path(os.environ["HKLAW_ALIGNMENT_DIR"])
        for cap,key,flag in [("622","s107_2","0"),("511","s48_3","1"),("1014A","s3","0"),
                             ("59","s6BA_5_b_i","0"),("21","s7_3_c","0")]:
            meta,parts,item = p.load_pair(folder,cap,key,self.rows)
            self.assertEqual(item["caution"],flag)
            self.assertTrue(all(parts[lang]["target"] for lang in p.hkel.LANGUAGES))
            if cap == "59":
                self.assertTrue(any("1 May 2001" in t for tag,t in parts[p.EN]["notes"] if tag=="editorialNote"))
            self.assertIn("HKeL",p.render(cap,key,meta,parts,item,15000))
