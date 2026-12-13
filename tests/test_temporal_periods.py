"""Bilingual time limits, profiles and deliberately unclassified examples."""
from collections import Counter
from dataclasses import replace
import unittest
import xml.etree.ElementTree as ET

from scripts import temporal_periods as p


class TimeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = p.decode(p.TABLE.read_bytes().decode())
        cls.items = {(r.chapter, r.printed): r for r in cls.rows}
        cls.index = p.anchors()

    def test_reconcile(self):
        p.validate(self.rows, self.index)
        s = p.summary(self.rows)
        self.assertEqual(s, p.release.read(p.RESULT))
        self.assertEqual(s["projection_sha256"], p.SHA256)
        self.assertEqual(p.lean(self.rows), p.LEAN.read_text())
        self.assertEqual((s["paired_blocks"], s["chapters"], s["sections"]), (2785,585,2122))
        self.assertEqual(s["routes"], {"after":2397,"startReview":370,"ordinal":5,"review":13})
        self.assertEqual(sum(s["profiles"].values()), len(self.items))
        self.assertEqual(s["unconditional_deadlines"],0)

    def test_anchored(self):
        src = self.items["652","s30_2"]
        self.assertEqual((src.part,src.en_unit,src.en_n,src.profile), ("P3","working","1","weatherSaturday"))
        other = self.items["652","s59_5_e"]
        self.assertEqual((other.part,other.definition,other.profile), ("P4","s58","weather"))
        self.assertEqual(p.local_definition("652","P5","working"), ("-","unresolved"))
        self.assertEqual(p.local_definition("652","P3","business"), ("-","unresolved"))
        self.assertEqual(p.local_definition("615","P1","business"), ("sch1_P2_s1","weather"))
        self.assertEqual(self.items["622","s107_2"].en_n,"15")
        self.assertEqual(self.items["115","s37ZS_1"].en_n,"14")
        self.assertEqual(self.items["59","s6BA_8_b"].route, "startReview")
        self.assertEqual(self.items["20","s8"].route, "review")
        self.assertEqual(Counter(self.items[k].route for k in p.POSTAL), {"ordinal":5})

    def test_strict_failures(self):
        src = self.items["652","s30_2"]
        for mod in [dict(part="P4"),dict(profile="ordinary"),dict(en_digest="0"),
                    dict(block="note"),dict(en_n="0"),dict(printed="s999"),
                    dict(version="2022-01-12"),dict(tc_origin="inclusive")]:
            with self.subTest(mod=mod), self.assertRaises(ValueError):
                p.validate([replace(src,**mod)] + [self.items[k] for k in p.POSTAL|p.REPEAT], self.index)
        with self.assertRaises(ValueError):
            p.validate(self.rows + [src], self.index)
        with self.assertRaises(ValueError):
            p.validate([r for r in self.rows if r.route != "ordinal"], self.index)

    def test_terms(self):
        s = p.pair("X","s1","within a period of 7 days after notice","通知後7日內")
        self.assertEqual(p.classify(*s), "after")
        self.assertEqual(p.classify(*p.pair("X","s1","within 7 days after notice","通知後8日內")), "review")
        self.assertEqual(p.classify(*p.pair("X","s1","within 7 weeks from notice","通知後7星期內")), "startReview")
        self.assertEqual(p.classify(*p.pair("X","s1","within 7 working days after notice","通知後7日內")), "review")
        self.assertIsNone(p.pair("X","s1","not within 7 days after notice","通知後7日內"))
        self.assertIsNone(p.pair("X","s1","within 7 days after X or within 2 days after Y","通知後7日內"))
        self.assertIsNone(p.pair("X","s1","registered post 2 days after","掛號送出當天起計的第3天"))
        posted = p.pair("159M","s8A_6","registered post 2 days after","掛號送出當天起計的第3天")
        self.assertEqual(p.classify(*posted),"ordinal")
        self.assertEqual(p.classify(posted[0],replace(posted[1],n="2")),"review")

    def test_main_only(self):
        s = '<section temporalId="s8" status="operational"><num>8.</num><content>within 7 days after notice</content></section>'
        def keys(t):
            return set(p.blocks(ET.fromstring('<doc xmlns="urn:test"><main>'+t+'</main></doc>'),p.EN))
        self.assertEqual(keys(s+"<appendix>"+s+"</appendix>"), {"s8"})
        for t in [s+s, s+s.replace("operational","pending"), "<schedule>"+s+"</schedule>",
                  "<table>"+s+"</table>", s.replace("s8","s7"), s.replace("operational","pending"),
                  s.replace("<content>",'<content xml:lang="fr">')]:
            self.assertFalse(keys(t))
