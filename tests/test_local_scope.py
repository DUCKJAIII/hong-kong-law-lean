"""Tests for bilingual scope words, controls, withheld context and printed ancestry."""
from collections import Counter
import gzip
from unittest import TestCase
import xml.etree.ElementTree as ET

from scripts import local_scope as s

META={"current":"true","status":"InEffect","status_code":"1","pencil_marked":"false"}


def main(inner):
    return ET.fromstring('<doc xmlns="urn:test"><main>'+inner+'</main></doc>')


def section(inner):
    return '<section status="operational" temporalId="s4"><num>4.</num>'+inner+'</section>'


def read(xml,lang=s.EN):
    return s.contexts(main(xml),META,1,lang)


class LocalScopeTests(TestCase):
    def test_whole_word_longest_labels_and_inline_spacing(self):
        for word,result in [("本條","section"),("本條例","ordinance"),("本分部","division"),
                            ("本次分部","subdivision"),("本附表","schedule")]:
            self.assertEqual(s.label(word,s.TC),result)
        for word,result in [("this Sub-Division","subdivision"),("This sub-section","subsection"),
                            ("these regulations","regulations"),("this Rule","rule")]:
            self.assertEqual(s.label(word,s.EN),result)
        for invalid in ("this Ordinances","this sections","provision","this Rule of Court"):
            with self.assertRaises(ValueError):
                s.label(invalid,s.EN)
        article=section("<leadIn>在本 <ref>附表</ref> 中——</leadIn>")
        row,=read(article,s.TC).values()
        self.assertEqual(row.label,"本附表")
        self.assertEqual(s.compare("O","part","schedule","plain"),"contrast")

    def test_one_label_in_one_direct_block(self):
        own=section("<leadIn>This Part—</leadIn><subsection><num>(1)</num>"
                    "<content>This section<sourceNote>this Ordinance</sourceNote></content></subsection>")
        rows=read(own)
        self.assertEqual(rows["s4","leadIn"].label,"This Part")
        self.assertEqual(rows["s4_1","content"].label,"This section")
        for blocks in ("<content>This section of this Ordinance.</content>",
                       "<content>This section</content><content>nothing else</content>",
                       "<content><def>This section</def></content>",
                       '<content xml:lang="fr">This section</content>'):
            self.assertFalse(read(section(blocks)))

    def test_nonmain_and_ambiguous_paths(self):
        own=section("<content>This Part</content>")
        app=own.replace("s4","app0_s4").replace("This Part","This section")
        main_row,=read(own+"<appendix>"+app+"</appendix>").values()
        self.assertEqual(main_row.label,"This Part")
        self.assertFalse(read(own+own.replace("operational","pending")))
        for source in [own+own, "<schedule>"+own+"</schedule>",'<part status="repealed">'+own+'</part>',
                       '<note xml:lang="fr">'+own+'</note>',own.replace("s4","s12"),
                       own.replace("operational","pending"),'<table>'+own+'</table>']:
            self.assertFalse(read(source))
        doc=main(own)
        self.assertFalse(s.contexts(doc,dict(META,pencil_marked="true"),1,s.EN))

    def test_numbering_and_distributed_phrase_controls(self):
        key=("s14_2_f","leadIn")
        en=s.Block("this subsection","4","in this subsection (2)—","paragraph")
        tc=s.Block("本條","5","在本條第(2)款中——","paragraph")
        self.assertEqual(s.qualification(key,en,tc,{},{},"O"),"numbered")
        self.assertEqual(s.qualification(("s14_3_f","leadIn"),en,tc,{},{},"O"),"plain")
        en=s.Block("this Ordinance","4","for the purposes of this Ordinance","subparagraph")
        tc=s.Block("本款","5","在本款生效日期","subparagraph")
        left={("s4_2_b","leadIn"):s.Block("this subsection","3","commencement of this subsection","paragraph")}
        right={("s4_2_b","continued"):s.Block("本條例","3","就本條例而言","paragraph")}
        pair=("s4_2_b_i","content")
        self.assertEqual(s.qualification(pair,en,tc,left,right,"O"),"distributed")
        self.assertEqual(s.qualification(pair,en,tc,left,{},"O"),"plain")
        self.assertEqual(s.qualification(pair,en,tc,{},right,"O"),"plain")

    def test_subsidiary_forms_and_mixed_frames(self):
        for en,tc,expected in [
                ("regulation","section","localNumber"),("rule","section","localNumber"),
                ("regulation","regulations","collectiveOrSingle"),("paragraph","subsection","layout"),
                ("regulations","regulations","same"),("regulation","ordinance","contrast")]:
            self.assertEqual(s.compare("S",en,tc,"plain"),expected)
        self.assertEqual(s.compare("O","paragraph","subsection","plain"),"contrast")
        en=s.Block("this regulation","4","Under section 2 of the Ordinance, this regulation","section")
        tc=s.Block("本條例","5","本條例第2條","section")
        self.assertEqual(s.qualification(("s4","content"),en,tc,{},{},"S"),"otherOrdinance")

    def test_ledger_concordance_and_hold(self):
        text=gzip.decompress(s.DATA.read_bytes()).decode("utf8")
        rows=s.parse_rows(text)
        queue=s.parse_rows(s.QUEUE.read_text(encoding="utf8"))
        self.assertEqual(queue,[r for r in rows if r["route"] in s.QUEUE_ROUTES])
        self.assertEqual(s.summary(rows,queue),s.release.read(s.REPORT))
        self.assertIsNone(s.summary(rows,queue)["legal_differences"])
        self.assertEqual(Counter(r["route"] for r in queue),
                         {"contrast":36,"numbered":1,"distributed":1,"otherOrdinance":3})
        look={(r["chapter"],r["printed"]):r for r in rows}
        self.assertEqual(look["21","s7_3_c"]["route"],"contrast")
        self.assertEqual(look["511","s47_3"]["route"],"same")
        self.assertEqual(look["511","s48_3"]["caution"],"1")
        self.assertEqual(look["511","s48_3"]["route"],"contrast")
        self.assertEqual(look["514","s159_1"]["tc_scope"],"schedule")
        self.assertEqual(look["622","s625"]["en_scope"],"division")
        self.assertEqual(look["155S","s78"]["tc_scope"],"subdivision")
        for wrong in [dict(rows[0],en_scope="different"),dict(rows[0],en_position="0"),
                      dict(rows[0],version="2011-02-04"),dict(rows[0],caution="1"),dict(rows[0],type="S")]:
            with self.assertRaises(ValueError):
                s.verify([wrong])
        with self.assertRaises(ValueError):
            s.verify([rows[0],rows[0]])

    def test_ancestry_key_must_be_unique(self):
        def node(i,parent,tag,key):
            return (i,parent,tag,key,"operational","operationalPath",key,"container")
        base=[node(1,0,"main",""),node(2,1,"part","P7"),node(3,2,"division","P7_D6"),
              node(4,3,"section","s78")]
        self.assertEqual(s.places("155S",base)["155S","s78"],
                         [("section","s78"),("division","P7_D6"),("part","P7")])
        for bad in [base+[node(5,2,"division","P7_D6")],base+[node(5,3,"section","s78")],
                    base[:-2]+[node(3,2,"schedule","sch2"),base[3]]]:
            with self.assertRaises(ValueError):
                s.places("155S",bad)
