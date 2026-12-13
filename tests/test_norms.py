"""Projection boundaries. All example clauses here are synthetic."""
from collections import Counter
import hashlib
from io import StringIO
import unittest
import xml.etree.ElementTree as ET
from unittest.mock import patch

from scripts import norms as n, norm_evidence as evidence

ACTIVE = dict(current="true", status="InEffect", status_code="1", pencil_marked="false")
NONE = ("-", "0", "-")
EN, TC = n.EN, n.TC


def section(inner, mark='status="operational"', number="7A"):
    return f'<section {mark} temporalId="s{number}"><num>{number}.</num>{inner}</section>'


def rows(text, lang=EN, *, active=True, meta=ACTIVE, **options):
    doc = ET.fromstring('<doc xmlns="urn:test"><main>' + text + '</main></doc>')
    return n.project(doc, meta, 1 if lang == EN else 2, lang, active, **options)


def ready(*a, **kw):
    return [r for r in rows(*a, **kw) if r.route == "ready"]


def table(a, b):
    return n.classify(rows(section(f'<content>{a}</content>')),
                      rows(section(f'<content>{b}</content>'), TC))


class NormTests(unittest.TestCase):
    def test_independent_families_and_disagreement(self):
        t = table("A person under 18 years of age must file within 7 days after that event.",
                  "未滿18歲的人須在該事發生後7日內呈交。")
        self.assertEqual([t[k] for k in ("paired", "forms", "duty", "periods", "ages", "unions")], [1]*6)
        self.assertEqual((t["lt"], t["court_short"], t["ordinary_short"]), (1, 1, 0))
        t = table("A person under 18 years may file within 8 days after the event.",
                  "年滿18歲的人須在該事發生後8日內呈交。")
        self.assertEqual((t["forms"], t["periods"], t["ages"], t["unions"]), (0, 1, 0, 1))
        t = table("must apply within 8 days after the event", "可在該事發生後9日內申請")
        self.assertEqual((t["paired"], t["unions"]), (1, 0))

    def test_bounded_grammar_and_negation(self):
        self.assertEqual(n.cues("The person in section 3 may apply on 3 May 2026.", EN)[0], "power")
        self.assertEqual(n.cues("The person must apply before 1 May.", EN)[0], "duty")
        for text in ["A may not act.", "A need not act.", "A may act and B must ask.",
                     "within 5 working days after expiry", "within 7 days before expiry",
                     "within 8 days after X or within 8 days after Y", "in May 2026",
                     "under 18 years or under 16 years", "unless under 18 years",
                     "on 3 May", "a person shall not be deemed to be doing so."]:
            with self.subTest(text=text):
                self.assertEqual(n.cues(text, EN), NONE)
        for text in ["許可", "認可", "不可", "無須", "須或可", "之後7個工作日內", "除非年滿18歲", "年滿12歲而未滿16歲"]:
            with self.subTest(text=text):
                self.assertEqual(n.cues(text, TC), NONE)
        for a, b, expected in [
            ("No person shall apply", "任何人不得申請", "ban"),
            ("is deemed to be", "視為", "fiction"),
            ("commits an offence", "即屬犯罪", "offence"),
            ("is entitled to apply", "有權申請", "right")]:
            self.assertEqual(table(a, b)[expected], 1)

    def test_printed_path_overrides_opaque_key(self):
        chunk = ('<subsection temporalId="s9_1"><num>(i)</num><content>A <em>must</em> '
                 'apply<sourceNote>may</sourceNote> within 1 day after X.</content></subsection>')
        r, = ready(section(chunk))
        self.assertEqual((r.key, r.pos, r.form, r.days), ("s7A_i", 3, "duty", "1"))
        self.assertNotIn("may", r.text)
        self.assertEqual(list(n.ancestors("s7A_1_ii")), ["s7A_1_ii", "s7A_1", "s7A"])
        dup = rows(section(chunk) + section("<content>Redacted</content>", 'status="pending"'))
        self.assertEqual([r.route for r in dup], ["held", "container", "duplicate", "held"])
        self.assertEqual((dup[2].key, dup[2].form, dup[2].days), ("-", "-", "0"))

    def test_separate_numbering_schemes_do_not_shadow_the_main_section(self):
        own = section("<content>A person must act.</content>")
        nested = section("<content>A person may act.</content>").replace('="s7A"', '="app0_s7A"')
        for tag in ["appendix", "schedule", "annex", "article"]:
            with self.subTest(tag=tag):
                pair = own + f"<{tag}>{nested}</{tag}>"
                self.assertEqual([(r.key, r.form) for r in ready(pair)], [("s7A", "duty")])
        self.assertFalse(ready(own + own.replace("operational", "pending")))

    def test_no_repair_of_structural_or_language_gaps(self):
        content = "<content>Someone may act.</content>"
        self.assertFalse(ready(section(content).replace('temporalId="s7A"','temporalId="s9"')))
        self.assertFalse(ready(section(section(content), number="200")))
        self.assertFalse(ready(section(content)+'<section temporalId="s7A" status="operational"/>'))
        for fragment in ["<leadIn>Subject to</leadIn>" + content,
                         "<content><table>A must act</table></content>",
                         '<content xml:lang="zh-Hant">須</content>', content*2,
                         "<content><note>must</note> may act</content>",
                         '<content status="pending">A may act</content>',
                         '<subsection><content>A may act.</content></subsection>',
                         '<editorialNote>Partially commenced</editorialNote>' + content,
                         '<leadIn>Where</leadIn><paragraph><num>(a)</num>'+content+'</paragraph>']:
            with self.subTest(fragment=fragment):
                self.assertFalse(ready(section(fragment)))
        for wrapper in ["table","schedule","quotedText","note","amendingFormula"]:
            self.assertFalse(ready(f"<{wrapper}>{section(content)}</{wrapper}>"))
        self.assertFalse(ready('<part xml:lang="zh-Hant">' + section(content) + '</part>'))
        self.assertFalse(ready('<inline xml:lang="zh-Hant">' + section(content) + '</inline>'))
        self.assertFalse(ready(section(content, 'status="repealed"')))
        self.assertFalse(ready(section(content, '')))
        self.assertFalse(ready(section(content), active=False))
        self.assertFalse(ready(section(content), meta={**ACTIVE, "pencil_marked": "true"}))
        self.assertFalse(ready(section(content, number="I.")))

    def test_definition_alignment_is_independent_of_source_order(self):
        def definition(x, y, lang):
            if lang == TC:
                return f'<def><term>{y}</term>(<term xml:lang="en">{x}</term>)指年滿18歲的人</def>'
            return f'<def><term>{x}</term>(<term xml:lang="zh-Hant">{y}</term>) means a person who has attained the age of 18 years.</def>'
        terms = [("means","資產"), ("mature","已成年")]
        labels = {}
        a, b = [ready(section("".join(definition(x, y, lang) for x, y in seq)), lang, labels=labels)
                for seq, lang in [(terms, EN), (reversed(terms), TC)]]
        self.assertEqual((a[0].key, a[1].key), (b[1].key, b[0].key))
        self.assertIn("means", a[0].text)
        self.assertEqual([n.agree(x,y) for x,y in n.paired(a,b)], [("means","0","ge18")]*2)
        self.assertEqual(len(labels), 2)
        self.assertEqual(n.classify(a,b)["definitions"], 2)
        self.assertEqual(n.classify(a, ready(section(definition("means","詞",TC)), TC))["paired"], 0)
        self.assertFalse(ready(section("<def><term>A</term> means B</def>")))
        self.assertFalse(ready(section(definition(*terms[0],EN)*2)))
        with patch.object(n.current, "text_hash", return_value="d"*64), self.assertRaisesRegex(ValueError, "collision"):
            ready(section("".join(definition(x,y,EN) for x,y in terms)))

    def test_operational_metadata_cannot_bypass_suspension_or_savings_notes(self):
        for lang, note, expected in [(EN, "This section ceased to operate.", "cessation"),
                                     (TC, "自該日起停止施行。", "cessation"),
                                     (EN, "This section does not apply to earlier transactions.", "scope"),
                                     (TC, "受過渡性條文影響", "transition"),
                                     (EN, "Not yet in force", "commencement")]:
            evidence = []
            sub = "<subsection><num>(1)</num><content>A may apply</content></subsection>"
            sample = section(sub + "<editorialNote>" + note + "</editorialNote>")
            result = rows(sample, lang, cautions=evidence)
            self.assertEqual([r.route for r in result], ["held","caution","context"])
            self.assertEqual(evidence[0][1:4], (2, "s7A", expected))
            self.assertEqual(evidence[0][-1], n.current.text_hash(n.scan.normal(note)))
        clear = section("<content>A may apply.</content><editorialNote>Commencement date 1 May 2011.</editorialNote>")
        self.assertEqual(ready(clear)[0].form, "power")

    def test_decode_and_dependency_checks(self):
        src = "1\t2\ts1_2\tready\tduty\t15\t-\n"
        ed, r = n.decode(src)
        self.assertEqual(r.line(ed), src)
        for bad in ["1\t0\ts1", "1\t2\t../s1\tready\t-\t0\t-", src.replace("ready","context"),
                    src.replace("s1_2","-"), src.replace("duty","means"), src.replace("15","-2"),
                    src.replace("duty", "permission"), src.replace("15","1000"), src.replace("-\n","ge00\n"),
                    src.replace("1\t2", "1\t02"), src.replace("s1_2", "s1@" + "a"*24)]:
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                n.decode(bad)
        self.assertEqual(evidence.lean_tuple(("duty","15","lt18")), "⟨some .duty, some 15, some (.below 18)⟩")
        self.assertEqual(evidence.lean_tuple(NONE), "⟨none, none, none⟩")

    def test_no_drop_reorder_or_resurrect_in_ledger(self):
        lines = n.HEADER + "1\t1\t-\theld\t-\t0\t-\n1\t2\ts3\tready\tban\t0\t-\n"
        nodes = n.provisions.HEADER + "1\t1\t0\tmain\t\t-\tunmarked\n1\t2\t1\tsection\ts3\toperational\toperationalPath\n"
        def check(ledger, tree):
            return list(n.read_editions(StringIO(ledger), StringIO(tree), hashlib.sha256(), Counter()))
        self.assertEqual(len(check(lines, nodes)[0][1]), 2)
        for a, b in [(lines, nodes.replace("operationalPath", "checkEdition")),
                     (lines, nodes.replace("section", "def")), (lines.replace("1\t2", "1\t3"), nodes),
                     (lines.split("1\t2")[0], nodes), (lines, nodes.rsplit("1\t2",1)[0]),
                     (lines + lines.splitlines(True)[-1].replace("1\t2","1\t3"),
                      nodes + nodes.splitlines(True)[-1].replace("1\t2","1\t3"))]:
            with self.assertRaises(ValueError):
                check(a,b)
