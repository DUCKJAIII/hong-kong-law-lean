"""Chapter and paired section counts measure different things."""
from collections import Counter
import csv
import gzip
import hashlib
import io
import json
import unittest

from scripts import coverage_index as c


def node(i, parent, tag, key="", mark="operational", scope="operationalPath", printed=None, route="container"):
    return (i, parent, tag, key, mark, scope, printed if printed is not None else key, route)


class CoverageIndexTests(unittest.TestCase):
    def test_only_independent_unambiguous_section_pairs(self):
        root = node(1,0,"main")
        normal = [root, node(2,1,"part"), node(3,2,"division"), node(4,3,"section","s12A")]
        self.assertEqual(c.main_sections(normal,True), {"s12A":(4,False)})
        self.assertFalse(c.main_sections(normal,False))
        self.assertFalse(c.main_sections(normal+[node(5,1,"section","s12A",printed="")], True))
        self.assertFalse(c.main_sections([root,node(2,1,"section","s7",printed="s1")],True))
        self.assertFalse(c.main_sections([root,node(2,1,"section","s7",mark="suspended")],True))
        self.assertFalse(c.main_sections([root,node(2,1,"section","s7",scope="checkStatus")],True))
        for tag in ["schedule","annex","section","paragraph","table"]:
            self.assertFalse(c.main_sections([root,node(2,1,tag),node(3,2,"section","s7")],True))
        self.assertEqual(c.main_sections([root,node(2,1,"section","s7",route="caution")],True),
                         {"s7":(2,True)})
        with self.assertRaises(ValueError):
            c.main_sections([root, node(2,3,"section","s7")],True)

    def test_addresses_do_not_confuse_instruments_with_ordinance_sections(self):
        for book, item, chapter, key in [
            ("Cap1","10B","1","s10B"),("BOR","23","383","s8"),("BL","75","A101",""),
            ("AnnexI","1","A118A",""),("AnnexIII","3","A102",""),("AnnexIII","13","A109","")]:
            self.assertEqual(c.reader_key(book,item), (chapter,key))
        for x in ["0","-1","16"]:
            with self.assertRaises(ValueError):
                c.reader_key("AnnexIII",x)

    def test_one_position_with_multiple_signals_counts_once(self):
        rows = Counter()
        c.join_patterns({"s1_a":("duty","7","ge18"), "s1_b":("-", "0", "-"), "s1@ab":("means","0","-")},
                        {"s1_a":("duty","8","ge18"), "s1_b":("power","0","-"), "s1@ab":("means","0","-")},rows)
        self.assertEqual(rows,{("s1","patterns"):2})

    def test_all_identifiers_including_inactive_and_english_only(self):
        rows = list(c.tsv(c.TABLE))
        self.assertEqual([r["chapter"] for r in rows], [r["chapter"] for _,r,_ in c.editions()])
        self.assertEqual(len(rows),3174)
        self.assertTrue(all(int(r["edition_tc"])==int(r["edition_en"])+1 for r in rows))
        for r in rows:
            self.assertEqual(int(r["paired_main"]),int(r["paired_with_reader"])+int(r["paired_without_reader"]))
        by_cap={r["chapter"]:r for r in rows}
        self.assertEqual((by_cap["622"]["reader"], by_cap["622"]["paired_with_reader"]),("16","4"))
        self.assertEqual((by_cap["383"]["reader"],by_cap["383"]["paired_with_reader"]),("147","13"))
        self.assertEqual(by_cap["448C"]["paired_main"],"0")
        self.assertEqual(by_cap["100"]["reader"],"0")
        self.assertEqual(by_cap["151"]["caution_sections"],"3")

    def test_section_totals_reconcile_and_never_certify_completeness(self):
        summary=c.release.read(c.SUMMARY)
        self.assertIsNone(summary["legal_completeness"])
        raw=gzip.decompress(c.SECTIONS.read_bytes())
        self.assertEqual(hashlib.sha256(raw).hexdigest(),summary["sections_uncompressed_sha256"])
        counts=Counter()
        found=set()
        for r in csv.DictReader(io.StringIO(raw.decode()),delimiter="\t"):
            self.assertNotIn((r["chapter"],r["section"]),found)
            found.add((r["chapter"],r["section"]))
            if int(r["caution"]):
                self.assertEqual(r["patterns"],"0")
            counts.update({k:int(r[k]) for k in c.METRICS})
        self.assertEqual(len(found),summary["totals"]["paired_main"])
        for k in c.METRICS:
            if k != "reader":
                self.assertEqual(counts[k],summary["totals"][k])
        reader=c.release.read(c.rulebook.SUMMARY)["books"]
        outside=sum(reader[b]["readings"] for b in ("BL","AnnexI","AnnexII","AnnexIII")) + 1
        self.assertEqual(counts["reader"]+outside,summary["totals"]["reader"])
        self.assertNotIn(("622","s403"),found)
        self.assertEqual({key for cap,key in found if cap=="1014A"}, {f"s{i}" for i in range(1,20)})
        self.assertNotIn(("336H","s12C"),found)
        self.assertNotIn(("383","s4"),found)
        self.assertEqual(Counter(r["other_side_review"] for r in c.tsv(c.ASYMMETRIES)),summary["unpaired"])
