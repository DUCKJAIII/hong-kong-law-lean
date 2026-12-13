"""A numbered parent cannot establish its own power or an unresolved child."""
from collections import Counter
from copy import deepcopy
from unittest import TestCase
from unittest.mock import patch
import xml.etree.ElementTree as ET

from scripts import authority as a


def document(body):
    return ET.fromstring(f'<doc xmlns="urn:fixture"><main>{body}</main></doc>')


def caption(text, link, *, before="", attributes=""):
    return (f'<enactingFormula role="empoweringSection">({before}<ref href="{link}" '
            f'{attributes}>{text}</ref>)</enactingFormula>')


def path_row(index, parent, label, actual=None, route="fragment", scope="operationalPath"):
    return (index,parent,"subsection" if "_" in label else "section",
            actual if actual is not None else label,"operational",scope,label,route)


class AuthorityTests(TestCase):
    def test_child_path_and_section_link_are_distinct(self):
        for lang, label in [(a.EN,"Cap. 151, section 26N(3)"),(a.TC,"第151章第26N（3）條")]:
            xml = caption(label,"/hk/cap151/s26N")
            self.assertEqual(a.extract_formula(document(xml),lang)[:3],[1,"151/s26N_3","151/s26N"])
            self.assertEqual(a.extract_formula(document(xml+xml),lang)[:3],[2,"-","-"])
            self.assertEqual(a.extract_formula(document(xml.replace('href=', 'idref="x" href=')),lang)[1:3],
                             ["-","-"])
            self.assertEqual(a.extract_formula(document(xml.replace("</ref>", "<marker/></ref>")),lang)[1:3],
                             ["-","-"])
        self.assertEqual(a.extract_formula(document(""),a.TC)[:3],[0,"-","-"])

    def test_no_guess_from_unpaired_captions(self):
        bad = [
            caption("Cap. 151, section 26N","/hk/cap151/s26N",before="and "),
            caption("Cap. 151, section 26N","/hk/cap151/s26N",attributes='status="repealed"'),
            caption("Cap. 151, section 26N","/hk/cap151/s26N",attributes='xml:lang="fr"'),
            caption("Cap. 151, section 26N","/hk/cap151/s26N",before='<ref>Cap. 2</ref>'),
        ]
        for example in bad:
            self.assertEqual(a.extract_formula(document(example),a.EN)[:3],[1,"-","-"])
        for bad_link in ("/hk/cap151/s26N_3","/hk/cap151/s26N?a","/hk/cap151/s26N#"):
            xml = document(caption("Cap. 151, section 26N",bad_link))
            self.assertEqual(a.extract_formula(xml,a.EN)[:3],[1,"151/s26N","-"])
        row = dict(screened="1",en_count="1",tc_count="1",en_label="171A/s4A",tc_label="171A/s4",
                   en_link="171/s4A",tc_link="171/s4A",parent="171",target="byBoth")
        self.assertEqual(a.to_review(row,{}),"labelsDiffer")
        row["tc_label"]=row["en_label"]
        self.assertEqual(a.to_review(row,{}),"linkConflict")
        row["tc_link"]=row["en_link"]=row["en_label"]
        self.assertEqual(a.to_review(row,{}),"reviewAuthority")

    def test_mention_requires_one_supported_occurrence(self):
        for lang, good in [(a.EN,"under section 2(1)(a) of the Ordinance"),(a.TC,"依據本條例第2(1)(a)條")]:
            rows = [a.norms.Row(4,"s1_1","ready",text=good),
                    a.norms.Row(5,"s1_2","ready",text=good+" / "+good),
                    a.norms.Row(6,"s1_2@"+24*"a","ready",text=good),
                    a.norms.Row(7,"s2","caution",text=good)]
            self.assertEqual(a.local_refs(rows,lang),{"s1_1":("s2_1_a",4,a.current.text_hash(good))})
        self.assertFalse(a.local_refs([a.norms.Row(1,"s1","ready",text="subsection 2 of the Ordinance")],a.EN))

    def test_parent_and_key_conflicts_are_separate(self):
        nodes = [path_row(1,0,"s4"),path_row(2,1,"s4_1"),path_row(3,2,"s4_1_a")]
        self.assertEqual(a.witnesses(nodes,{"s4"}),{"s4":True,"s4_1":True,"s4_1_a":True})
        self.assertFalse(a.witnesses(nodes,set()))
        reused = nodes+[path_row(4,1,"s4_1A","s4_1")]
        self.assertEqual(a.witnesses(reused,{"s4"}),{"s4":True,"s4_1":False,"s4_1_a":False,"s4_1A":False})
        for mismatch in [path_row(2,1,"s4_1",scope="checkStatus"),path_row(2,1,"s4_1",route="caution"),
                         path_row(2,0,"s4_1")]:
            self.assertEqual(a.witnesses([nodes[0],mismatch,nodes[-1]],{"s4"}),{"s4":True})
        self.assertEqual(a.witnesses(nodes+[path_row(4,1,"s4_1")],{"s4"}),{"s4":True})
        heads, paths = {"4":{"s1"}},{"4/s1":"byBoth","4/s1_a":"byPrint"}
        for key, result in [("4/s1","byBoth"),("4/s1_a","byPrint"),("4/s1_b","sectionOnly"),("4/s2","noSection")]:
            self.assertEqual(a.path_check((heads,paths),key),result)

    def test_visible_words_survive_both_notice_trials(self):
        labels = ["Cap. 171 sub. leg. A, regulation 4A","第171章，附屬法例A，第4A條"]
        for i, lang in enumerate((a.EN,a.TC)):
            main = ("The Secretary may","局長可")[i]
            power = ("Director may specify by notice published in the Gazette","署長可為施行第(1)款而藉憲報刊登的公告指明")[i]
            src = document(caption(labels[i],a.OLD) + f'<ref href="{a.OLD}">other</ref>')
            result = {"171B":src,"171":document(
                f'<section temporalId="s4A" status="operational"><num>4A.</num>{main}</section>'),
                "171A":document(f'<section status="operational"><num>4A.</num>'
                    f'<subsection temporalId="s4A_2"><num>(2)</num>{power}</subsection></section>')}
            before = ET.tostring(src)
            digest = a.current.text_hash("".join(src.itertext()))
            with patch.dict(a.TEXT_DIGEST,{lang:digest}):
                a.trial(result,lang)
                self.assertEqual(before,ET.tostring(src))
                modified = deepcopy(result)
                modified["171B"].find(".//{*}ref").set("href",a.NEW)
                with self.assertRaises(ValueError):
                    a.trial(modified,lang)
                modified = deepcopy(result)
                modified["171A"].find(".//{*}subsection").set("status","repealed")
                with self.assertRaises(ValueError):
                    a.trial(modified,lang)

    def test_star_is_not_a_deletion_or_a_broad_normalization(self):
        section = document('<section temporalId="s6BA" status="operational"><num>6BA.</num>'
                           '<subsection temporalId="s6BA_17"><num value="17">*(17)</num>'
                           'appoint a day</subsection><editorialNote>1 May 2001'
                           '<ref href="/hk/cap59AH">59AH</ref></editorialNote></section>')
        notice = document(caption("Cap. 59, section 6BA(17)","/hk/cap59/s6BA")+
                          "<content>section 6BA(17), 1 May 2001</content>")
        a.starred({"59":section,"59AH":notice},a.EN)
        section.find(".//{*}subsection/{*}num").text="*(16)"
        with self.assertRaises(ValueError):
            a.starred({"59":section,"59AH":notice},a.EN)

    def test_dated_witnesses_and_tampering(self):
        tab, refs = a.DATA.read_text(encoding="utf8"), a.CITES.read_text(encoding="utf8")
        chapters = a.parse_table(tab,a.COLUMNS)
        cites = a.parse_table(refs,a.REF_FIELDS)
        record = a.report(tab,refs,chapters,cites)
        self.assertEqual(record,a.release.read(a.REPORT))
        self.assertEqual(record["offered_path_checks"],{"byBoth":791,"byPrint":19})
        self.assertEqual([r["chapter"] for r in chapters if r["route"]=="linkConflict"],["171B"])
        self.assertEqual(Counter(r["route"] for r in cites),{"candidate":810,"review":558})
        self.assertIsNone(record["legal_error_count"])
        for corrupted, wrong in [(tab.replace("171/s4A\t171/s4A","171A/s4A\t171A/s4A",1),refs),
                                 (tab, refs.replace("\ts4\t6\t6\t","\ts4\t0\t6\t",1)),
                                 (tab, refs+refs.splitlines()[1]+"\n")]:
            self.assertNotEqual((tab,refs),(corrupted,wrong))
            with self.assertRaises(ValueError):
                a.validate(corrupted,wrong)
