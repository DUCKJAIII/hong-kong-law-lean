"""Synthetic XML stress cases and full offline replay of the dated headwords."""
from collections import Counter
import unittest
import xml.etree.ElementTree as ET

from scripts import definition_scope as ds


META = {"current": "true", "status": "InEffect", "status_code": "1",
        "pencil_marked": "false", "type": "O", "principal": "100"}
LABEL = '<term xml:lang="en">office</term> (<term xml:lang="zh-Hant">辦事處</term>)'
TC_LABEL = '<term xml:lang="zh-Hant">辦事處</term> (<term xml:lang="en">office</term>)'
DIRECT = f"<def>{LABEL} means X.</def>"
TC_DIRECT = f"<def>{TC_LABEL}指甲。</def>"


def project(definition=DIRECT, lead="In this section—", lang=ds.EN, part="operational", meta=META, note=""):
    raw = f"""<law><main><part temporalId="P1" status="{part}">
    <section temporalId="s4" status="operational"><num>4.</num>
    <subsection temporalId="s4_1"><num>(1)</num><leadIn>{lead}</leadIn>
    {definition}</subsection>{note}</section></part></main></law>"""
    root = ET.fromstring(raw)
    labels = {}
    rows = ds.norms.project(root, meta, 1, lang, True, labels=labels)
    return ds.structure(root, meta, 1, lang, rows, labels)


def pair(en, tc):
    key, = en.keys() & tc.keys()
    a, = en[key]
    b, = tc[key]
    return ds.Pair("100", *key, a, b)


def listed(lang, conjunction):
    label, op = (LABEL, "means") if lang == ds.EN else (TC_LABEL, "指")
    return (f"<def><leadIn>{label} {op}—</leadIn>"
            f"<paragraph><num>(a)</num>α；{conjunction}</paragraph>"
            "<paragraph><num>(b)</num>β。</paragraph></def>")


class ScopeTests(unittest.TestCase):
    def test_term_language_order_and_unique_key(self):
        en = project()
        tc = project(TC_DIRECT, "在本條內——", ds.TC)
        row = pair(en, tc)
        self.assertEqual((row.address, row.tc.anchor, ds.route(row)), ("s4_1", "s4", "candidate"))
        changed = project(TC_DIRECT.replace("辦事處", "辦公室"), "在本條內——", ds.TC)
        self.assertFalse(en.keys() & changed.keys())
        with self.assertRaises(ValueError):
            pair(project(DIRECT * 2), tc)
        self.assertFalse(project("<def><term>office</term> means X</def>"))

    def test_joint_label_does_not_silently_split(self):
        # A reduced example of the bilingual term grouping seen in Cap. 1 s. 3.
        direct = DIRECT.replace("office</term>", 'office</term> and <term xml:lang="en">bureau</term>')
        joint = TC_DIRECT.replace("office</term>", "office, bureau</term>")
        a = project(direct)
        b = project(joint, "在本條中——", ds.TC)
        self.assertTrue(a and b)
        self.assertFalse(a.keys() & b.keys())

    def test_whole_frame_in_both_languages(self):
        self.assertEqual(ds.frame("In this Part, unless the context otherwise requires—", ds.EN, {"part": "P2"}),
                         ("part", "P2", "context"))
        self.assertEqual(ds.frame("在本部中,除文意另有所指外——", ds.TC, {"part": "P2"}), ("part", "P2", "context"))
        self.assertEqual(ds.frame("In this section and Schedule 3—", ds.EN, {})[0], "unread")
        self.assertEqual(ds.frame("在本條及附表3中——", ds.TC, {})[0], "unread")
        self.assertEqual(ds.frame("In subsection (2A)—", ds.EN, {"section": "s1"})[:2],
                         ("subsection", "s1_2A"))
        self.assertEqual(ds.frame("在第(2A)款中——", ds.TC, {"section": "s1"})[:2],
                         ("subsection", "s1_2A"))
        self.assertEqual(ds.frame("In this Ordinance, unless otherwise defined or excluded or the context "
                                  "otherwise requires—", ds.EN, {})[2], "specialContext")

    def test_local_qualifier_and_unit_disagreement(self):
        tc = project(TC_DIRECT, "在本條例中——", ds.TC)
        self.assertEqual(ds.route(pair(project(), tc)), "differentScope")
        en = project(lead="In this Ordinance, unless the context otherwise requires—")
        self.assertEqual(ds.route(pair(en, tc)), "differentQualifier")
        sub = project(lead="In this Ordinance—", meta={**META, "type": "S"})
        self.assertEqual(next(iter(sub.values()))[0].unit, "ordinanceWord")
        bad = pair(project(), project(TC_DIRECT, "在本條中——", ds.TC))
        self.assertEqual(ds.route(bad._replace(en=bad.en._replace(anchor="-"))), "reviewAnchor")

    def test_notes_status_and_unread_scope(self):
        self.assertFalse(project(part="pending"))
        self.assertFalse(project(meta={**META, "pencil_marked": "true"}))
        self.assertFalse(project(note="<editorialNote>Not yet in operation.</editorialNote>"))
        self.assertFalse(project(definition="<quotedStructure>" + DIRECT + "</quotedStructure>"))
        self.assertEqual(ds.route(pair(project(lead=""), project(TC_DIRECT, "", ds.TC))), "reviewScope")
        v = project(definition=DIRECT.replace("means X", "means X<sourceNote>includes Y</sourceNote>"))
        self.assertEqual(next(iter(v.values()))[0].operator, "means")

    def test_operators(self):
        cases = [(ds.EN, "does not include X", "excludes"), (ds.TC, "不包括甲", "excludes"),
                 (ds.EN, "includes only X", "includesOnly"), (ds.TC, "只包括甲", "includesOnly"),
                 (ds.EN, "shall not include X", "unread"),
                 (ds.EN, "means X and includes Z", "meansPlus"), (ds.TC, "指甲,並包括乙", "meansPlus"),
                 (ds.EN, "includes X but excludes Z", "includesExcept"),
                 (ds.TC, "指甲(包括乙),但不包括丙", "meansExcept"),
                 (ds.EN, "means X or means Y", "unread"), (ds.TC, "指甲或指乙", "unread")]
        for lang, text, expected in cases:
            with self.subTest(text=text):
                self.assertEqual(ds.operator(text, lang), expected)
        diff = pair(project(), project(TC_DIRECT.replace("指", "包括"), "在本條中——", ds.TC))
        self.assertEqual(ds.route(diff), "differentForm")

    def test_structured_definition_needs_equal_labels_and_connector(self):
        en = project(listed(ds.EN, "or"))
        tc_text = listed(ds.TC, "或")
        tc = project(tc_text, "在本條中——", ds.TC)
        row = pair(en, tc)
        self.assertEqual((row.en.origin, row.en.mode, row.en.count, ds.route(row)),
                         ("lead", "anyOne", 2, "candidate"))
        for changed in (tc_text.replace("或", "及"), tc_text.replace("(b)", "(c)")):
            diff = pair(en, project(changed, "在本條中——", ds.TC))
            self.assertEqual(ds.route(diff), "differentList")
        for changed in (tc_text.replace("(b)", "(a)"),
                        tc_text.replace("</def>", "<continued>more</continued></def>"),
                        tc_text.replace("β。", "<subparagraph><num>(i)</num>β。</subparagraph>")):
            self.assertEqual(ds.alternatives(ET.fromstring(changed), ds.TC)[0], "listed")


class SnapshotTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.body = ds.TABLE.read_bytes().decode("utf-8")
        cls.rows = ds.decode(cls.body)
        cls.index = {d[:3]: d for d in cls.rows}

    def test_all_rows_and_positions(self):
        report = ds.summary(self.rows)
        self.assertEqual((len(self.index), report["chapters"], report["norms_ready_pairs"]),
                         (26718, 1547, 21537))
        self.assertEqual(report["norms_matched_operator"], 16211)
        self.assertEqual(sum(report["by_route"].values()), len(self.index))
        candidates = report["candidates"]
        self.assertEqual((candidates["pairs"], candidates["chapters"], candidates["listed"],
                          candidates["listed_limbs"]), (17437, 1445, 2286, 6301))
        self.assertEqual(ds.release.dumps(report).encode(), ds.RESULT.read_bytes())
        self.assertEqual(ds.lean(self.rows, report).encode(), ds.LEAN.read_bytes())

    def test_actual_scope_differences(self):
        for key, units in ds.CONTROLS.items():
            d = self.index[key]
            with self.subTest(key=key):
                self.assertEqual((d.en.unit, d.tc.unit), units)
                self.assertEqual(ds.route(d), "differentScope")
        self.assertEqual(Counter(d.chapter for d in self.rows if d[:3] in ds.CONTROLS),
                         {"480": 2, "514": 1, "622": 1, "653": 1})
        samples = {name: self.index[key] for key, name in ds.EXAMPLES.items()}
        self.assertEqual(samples["tipsTerm"].en.mode, "every")
        self.assertEqual(samples["wagesTerm"].tc.count, 11)
        self.assertEqual(samples["wagesTerm"].en.operator, "meansExcept")
        self.assertEqual(samples["subsidiaryTerm"].tc.anchor, "s34")
        self.assertEqual(samples["registrarTerm"].tc.qualifier, "context")
        self.assertEqual(samples["companyOfficialTerm"].en.operator, "includesOnly")
        self.assertNotIn(("1", "s3", "f28cb566cc3c528828d7c83c"), self.index)
        self.assertNotIn(("1", "s3", "3dee4aa2b081bf33e2b86fc0"), self.index)

    def test_stale_or_malformed_offline_input(self):
        with self.assertRaises(ValueError):
            ds.decode(self.body.replace("chapter", "bad", 1))
        with self.assertRaises(ValueError):
            ds.decode(self.body.splitlines()[0] + "\n1\ts3\n")
        with self.assertRaises(ValueError):
            ds.summary(self.rows[1:])


if __name__ == "__main__":
    unittest.main()
