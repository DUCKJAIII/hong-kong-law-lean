"""Adversarial HKLM controls and offline replay of the Cap. 622 clause family."""
from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from xml.etree import ElementTree as ET

from scripts import corporate as c

# Synthetic local addresses and figures. Production inputs are verified XML.
ACTIVE = ("If a company contravenes subsection (1), the company, and every responsible person "
          "of the company, commit an offence, and each is liable to a fine at level 4")
DAILY = (" and, in the case of a continuing offence, to a further fine of $1,400 for each day "
         "during which the offence continues")
ZH = "如公司違反第(1)款，該公司及其每名責任人均屬犯罪，可各處第4級罰款"
PER_DAY = "，如有關罪行是持續的罪行，則可就該罪行持續期間的每一日，另各處罰款$1,400。"
EN_PASSIVE = ACTIVE.replace("a company contravenes subsection (1)", "subsection (1) is contravened")
TC_PASSIVE = ZH.replace("公司違反第(1)款，該", "第(1)款遭違反，有關")


def sub(n, content, extra=""):
    return (f'<subsection name="{n}" temporalId="s29_{n}"><num value="{n}">({n})</num>'
            f'<content>{content}</content>{extra}</subsection>')


def xml(sentence=ACTIVE + DAILY + ".", *, lang=c.EN, targets=None, tail="", wrap="part"):
    content = sub("1", "An example duty." if lang == c.EN else "某公司須交付通知。")
    if targets is not None:
        content = targets
    return (f'<ordinance xml:lang="{lang}"><meta><docNumber>622</docNumber>'
            f'<date>{c.VERSION}</date><docStatus>In effect</docStatus></meta>'
            f'<main xml:lang="{lang}"><{wrap} status="operational">'
            '<section name="s29" temporalId="s29" status="operational">'
            f'<num value="29">29.</num>{content}{sub("9", sentence)}{tail}'
            f'</section></{wrap}></main></ordinance>')


def inspect(text, lang=c.EN):
    return c.inspect(ET.fromstring(text), lang)


def paired(en, tc):
    return c.align(inspect(en), inspect(tc, c.TC))[0]


class CorporateTests(unittest.TestCase):
    def test_full_formula_bilingual_with_and_without_daily(self):
        row = paired(xml(), xml(ZH + PER_DAY, lang=c.TC))
        self.assertEqual(row, c.Row("s29_9", "match", "match", c.Clause("active", ("s29_1",), 4, 1400)))
        row = paired(xml(EN_PASSIVE + "."), xml(TC_PASSIVE + "。", lang=c.TC))
        self.assertEqual(row.clause, c.Clause("passive", ("s29_1",), 4, None))
        self.assertEqual(c.read_rows(c.tabulate([row])), [row])

    def test_alternatives_preserve_order_and_exact_paragraph(self):
        duty = sub("1", "Deliver", '<paragraph name="a" temporalId="s29_1_a">'
                   '<num value="a">(a)</num><content>A notice.</content></paragraph>')
        targets = duty + sub("2A", "Register.") + sub("3", "Publish.")
        en = xml(ACTIVE.replace("(1)", "<ref>(1)(a)</ref>, (2A) or (3)") + ".", targets=targets)
        tc = xml(ZH.replace("(1)", "(1)(a)、(2A)或(3)") + "。", lang=c.TC, targets=targets)
        self.assertEqual(paired(en, tc).clause.targets, ("s29_1_a", "s29_2A", "s29_3"))
        for modified in (en.replace("(2A) or (3)", "(3) or (2A)"),
                         en.replace("(2A) or (3)", "(2A) and (3)"),
                         en.replace("(2A) or (3)", "(2A) or (2A)"),
                         en.replace("(2A) or (3)", "(2A) or (4)"),
                         en.replace("(1)(a)", "(1)(b)"),
                         en.replace('name="a"', 'name="b"')):
            self.assertIsNone(paired(modified, tc).clause)
        self.assertEqual(paired(en.replace("(2A) or (3)", "(3) or (2A)"), tc).en, "disagree")

    def test_bilingual_disagreement_is_not_reconciled(self):
        for sentence in (ZH + "。", ZH.replace("第4級", "第5級") + PER_DAY,
                         TC_PASSIVE + PER_DAY, ZH + PER_DAY.replace("1,400", "1,000")):
            self.assertIsNone(paired(xml(), xml(sentence, lang=c.TC)).clause)
        self.assertEqual(c.align(inspect(xml()), {}), [c.Row("s29_9", "match", "absent", None)])

    def test_no_partial_quoted_or_qualified_sentences(self):
        for sentence in ("Unless exempt, " + ACTIVE + ".", ACTIVE + " unless exempt.",
                         ACTIVE + ". If charged, the person has a defence.",
                         "“" + ACTIVE + ".”", ACTIVE + " and imprisonment for 3 months.",
                         ACTIVE.replace("subsection", "section 10, subsection") + ".",
                         ACTIVE.replace("company contravenes", "company knowingly contravenes") + ".",
                         ACTIVE.replace("a company", "a registered non-Hong Kong company") + ".",
                         ACTIVE.replace("(1)", "(9)") + ".",
                         ACTIVE + DAILY.replace("1,400", "1,40") + ".",
                         ACTIVE.replace("level 4", "level 7") + "."):
            self.assertIsNone(inspect(xml(sentence))["s29_9"][1], sentence)
        for wrapper in ("quotedText", "schedule", "amendment", "statutoryNote", "table"):
            self.assertEqual(inspect(xml(wrap=wrapper)), {})
        for element in ('<ref href="hk/cap3">(1)</ref>', '<ref idref="other">(1)</ref>',
                        '<quotedText>(1)</quotedText>', '<term>(1)</term>',
                        '<span xml:lang="zh-Hant">(1)</span>'):
            self.assertIsNone(inspect(xml(ACTIVE.replace("(1)", element) + "."))["s29_9"][1])

    def test_duty_context_and_separate_defences(self):
        for extra in (sub("8", "It is a defence to establish that the company complied."),
                      sub("8", "Subsection (1) does not apply to a dormant company."),
                      sub("8", "No offence is committed in the following cases."),
                      "<proviso>Special case.</proviso>",
                      "<editorialNote>Not yet in operation</editorialNote>"):
            self.assertIsNone(inspect(xml(tail=extra))["s29_9"][1])
        tc = xml(ZH + PER_DAY, lang=c.TC, tail=sub("8", "這是免責辯護。"))
        self.assertIsNone(paired(xml(), tc).clause)
        for duty in ("Subject to subsection (4), a notice is required.",
                     "A company must file unless exempted.",
                     "<quotedText>A quoted provision.</quotedText>"):
            self.assertIsNone(inspect(xml(targets=sub("1", duty)))["s29_9"][1])

    def test_address_identity_and_status(self):
        base = xml()
        for changed in (
                xml(targets=""), xml(targets=sub("1", "")),
                base.replace('name="s29"', 'name="s28"'),
                base.replace('value="1"', 'value="2"'), base.replace(">(9)<", ">(8)<"),
                base.replace('temporalId="s29_1"', 'temporalId="s29_1" status="repealed"'),
                base.replace('name="9"', 'name="9" status="pending"'),
                base.replace('name="1"', 'name="1" xml:lang="zh-Hant"'),
                base.replace('temporalId="s29" status="operational"', 'temporalId="s29"'),
                xml(tail=sub("1", "Duplicate.")),
                xml(tail=sub("7", "Different printed key.").replace('value="7"', 'value="9"')),
                xml(tail=sub("2", "Different XML key.").replace(">(2)<", ">(1)<")),
                xml(tail=sub("9", "Another sentence."))):
            self.assertIsNone(inspect(changed)["s29_9"][1])
        self.assertEqual(inspect(base.replace('part status="operational"', 'part status="repealed"')), {})
        duplicate = '<section temporalId="s28"><num value="29">29.</num></section>'
        self.assertIsNone(inspect(base.replace("</part>", duplicate + "</part>"))["s29_9"][1])
        in_schedule = "<schedule>" + duplicate + "</schedule>"
        self.assertEqual(inspect(base.replace("</part>", in_schedule + "</part>")), inspect(base))

    def test_dated_identity_and_scope(self):
        for other in (xml().replace("622", "622A"), xml().replace("622", "32"),
                      xml().replace("In effect", "Suspended"), xml().replace(c.VERSION, "2014-03-03"),
                      xml().replace("ordinance", "subsidiaryLegislation")):
            with self.assertRaises(ValueError):
                inspect(other)
        with self.assertRaises(ValueError):
            inspect(xml(), c.TC)
        with tempfile.TemporaryDirectory() as d:
            p = Path(d)
            (p / "complete").mkdir()
            (p / "complete/audit.json").write_bytes(b"{}")
            with self.assertRaisesRegex(ValueError, "Audit differs"):
                c.extract(p)

    def test_offline_rows_are_constrained(self):
        table = c.tabulate([c.Row("s29_9", "match", "match", c.Clause("active", ("s29_1",), 4, 1400))])
        for old, new in (("622", "622A"), ("s29_1", "s39_1"), ("s29_1", "s29_9_a"),
                         ("s29_1", "s29_1|s29_1"), ("s29_1", "s29_1;"), ("1400", "0"),
                         ("1400", "001"), ("match", "wording"), ("active", "unexpected"),
                         ("s29_9", 's29_9"'), ("\t4\t", "\t7\t")):
            with self.assertRaises(ValueError):
                c.read_rows(table.replace(old, new))
        with self.assertRaises(ValueError):
            c.read_rows(table + table.splitlines(keepends=True)[1])
        with self.assertRaises(ValueError):
            c.witnesses(c.read_rows(table))

    def test_frozen_sources_and_targets(self):
        table = c.TABLE.read_bytes().decode()
        rows = c.read_rows(table)
        lookup = {r.source: r.clause for r in rows}
        self.assertEqual(c.current.text_hash(table), c.TABLE_SHA)
        self.assertEqual(len(rows), 200)
        self.assertEqual(sum(bool(r.clause) for r in rows), 52)
        self.assertEqual(sum(len(r.clause.targets) for r in rows if r.clause), 69)
        self.assertEqual(lookup["s107_6"], c.Clause("active", ("s107_2",), 3, 300))
        self.assertEqual(lookup["s94_4"], c.Clause("active", ("s94_2_b",), 5, 1000))
        self.assertEqual(lookup["s218_4"], c.Clause("active", ("s218_1", "s218_3"), 3, None))
        self.assertEqual(lookup["s124_3"], c.Clause("passive", ("s124_2",), 3, None))
        for key in ("s435_3", "s445_5", "s445_6", "s417_4", "s653P_4", "s653T_3", "s655_6"):
            self.assertIsNone(lookup[key])
        with self.assertRaises(ValueError):
            c.witnesses([c.Row("s107_6", "match", "match", lookup["s107_6"]._replace(level=4))])

    def test_offline_cli_cross_checks_archived_paths(self):
        with redirect_stdout(StringIO()):
            c.main(["--check"])
        with redirect_stderr(StringIO()), self.assertRaises(SystemExit):
            c.main(["--write"])
        with tempfile.TemporaryDirectory() as d:
            damaged = Path(d) / "corporate.tsv"
            damaged.write_bytes(c.TABLE.read_bytes().replace(b"\t300\n", b"\t301\n", 1))
            with patch.object(c, "TABLE", damaged), self.assertRaisesRegex(ValueError, "decision table"):
                c.main(["--check"])


if __name__ == "__main__":
    unittest.main()
