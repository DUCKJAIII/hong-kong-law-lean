"""Offline controls. Full paired replay uses scripts/renumbering.py --from DIR --check."""
import unittest
import xml.etree.ElementTree as ET

from scripts import renumbering as rn


def notes():
    return {
        rn.EN: ET.fromstring(
            '<editorialNote>Editorial Note: The original section 5 has been renumbered as '
            'section 18—see <ref href="/hk/2008/5">5 of 2008 s. 3</ref>.</editorialNote>'),
        rn.TC: ET.fromstring(
            '<editorialNote>編輯附註：原來的第5條已重編為第18條——見'
            '<ref href="/hk/2008/5">2008年第5號第3條</ref>。</editorialNote>'),
    }


class LanguageChecks(unittest.TestCase):
    def test_same_direction_with_distinct_hosts(self):
        claim, en, tc = rn.pair("1117", "s5", notes())
        self.assertEqual(claim, rn.Claim("renumbered", "former", "1117", "s5", "1117", "s18", "2008/5/3"))
        self.assertNotEqual(en, tc)
        destination = rn.parse("1117", "s18", rn.TC, "編輯附註: 本條原為第5條,現已重編為第18條——見2008年第5號第3條。")
        self.assertEqual(destination, claim._replace(role="destination"))
        with self.assertRaises(ValueError):
            rn.pair("1117", "s18", notes())

    def test_disagreement_or_inconsistent_href_fails(self):
        for field in ("direction", "event", "href", "extra"):
            n = notes()
            ref = n[rn.TC].find("ref")
            if field == "direction":
                n[rn.TC].text = n[rn.TC].text.replace("第18條", "第19條")
            elif field == "event":
                ref.text = ref.text.replace("第3條", "第4條")
            elif field == "href":
                ref.set("href", "/hk/2008/6")
            else:
                ref.tail += "另見第10條。"
            with self.subTest(field=field), self.assertRaises(ValueError):
                rn.pair("1117", "s5", n)

    def test_cross_chapter_requires_both_links(self):
        en = ET.fromstring(
            '<editorialNote>Editorial Note: This provision previously appeared in s. 93 of '
            '<ref href="/hk/cap1">Cap. 1</ref>. By virtue of <ref href="/hk/1993/89">89 of 1993 '
            's. 27</ref>, it was re-enacted as s. 17A of this Ordinance.</editorialNote>')
        tc = ET.fromstring(
            '<editorialNote>編輯附註: 本條文先前見於<ref href="/hk/cap1">第1章</ref>第93條,'
            '但憑藉<ref href="/hk/1993/89">1993年第89號第27條</ref>重制定為本條例的第17A條。</editorialNote>')
        pair = {rn.EN: en, rn.TC: tc}
        claim, _, _ = rn.pair("2", "s17A", pair)
        self.assertEqual(claim, rn.Claim("reenacted", "destination", "1", "s93", "2", "s17A", "1993/89/27"))
        del tc.find("ref").attrib["href"]
        with self.assertRaises(ValueError):
            rn.pair("2", "s17A", pair)

    def test_control_and_separate_star(self):
        control = "編輯附註: * 已重編為第599章,附編法例B。"
        self.assertTrue(rn.CUES[rn.TC].search(control))
        with self.assertRaises(ValueError):
            rn.parse("599", "s17", rn.TC, control)
        note = "編輯附註: 本條原為第13條,現已重編為第26條——見2008年第5號第3條。 * 生效日期..1967年2月17日。"
        self.assertEqual(rn.parse("1117", "s26", rn.TC, note).amendment, "2008/5/3")
        with self.assertRaises(ValueError):
            rn.parse("1117", "s26", rn.TC, note.replace("1967", "2008"))

    def test_duplicate_and_nonoperational_sections(self):
        section = '<section temporalId="s5" status="operational"><num value="5">5.</num></section>'
        for bad in (section + section, section.replace("5.", "6."), section.replace("operational", "repealed"),
                    section + section.replace('temporalId="s5"', 'temporalId="s6"'),
                    section + section.replace("s5", "unexpected").replace('value="5"', 'value="6"')):
            root = ET.fromstring("<law><main>" + bad + "</main></law>")
            with self.subTest(xml=bad), self.assertRaises(ValueError):
                rn.section(root, "s5")
        root = ET.fromstring("<law><main>" + section + "</main></law>")
        self.assertIsNone(rn.section(root, "s88A", "absent"))
        with self.assertRaises(ValueError):
            rn.section(root, "s5", "absent")

    def test_same_number_in_quotes_or_schedule_is_outside_the_main_body(self):
        stub = '<section temporalId="s88A" status="operational"><num value="88A">88A.</num></section>'
        for tag in ("quotedStructure", "schedule", "annex", "editorialNote"):
            root = ET.fromstring(f"<law><main><{tag}>{stub}</{tag}></main></law>")
            with self.subTest(tag=tag):
                self.assertIsNone(rn.section(root, "s88A", "absent"))
        root = ET.fromstring("<law><main>" + stub.replace("s88A", "other") + "</main></law>")
        with self.assertRaises(ValueError):
            rn.section(root, "s88A", "absent")

    def test_only_direct_addition_supports_reuse(self):
        note = '<sourceNote>(Added <ref href="/hk/2008/5">5 of 2008 s. 8</ref>)</sourceNote>'
        rn.basis(ET.fromstring("<section>" + note + "</section>"), rn.EN, "2008/5/8")
        for bad in ("<subsection>" + note + "</subsection>", note.replace("Added", "Amended"),
                    note.replace("/2008/5", "/2008/4"), note.replace("s. 8", "s. 80")):
            with self.subTest(xml=bad), self.assertRaises(ValueError):
                rn.basis(ET.fromstring("<section>" + bad + "</section>"), rn.EN, "2008/5/8")


class FrozenHistory(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.editions = rn.pinned()
        cls.rows = rn.decode(rn.TABLE.read_bytes().decode("utf-8"))

    def test_frozen_projection(self):
        moves = rn.validate(self.rows, self.editions)
        report = rn.summary(self.rows, moves)
        self.assertEqual(report["projection_sha256"], rn.SHA256)
        self.assertEqual((len(self.rows), len(moves)), (34, 26))
        self.assertEqual(report["by_kind"], {"renumbered": 8, "reenacted": 18})
        self.assertEqual(report["former_status"], {"operational": 17, "repealed": 8, "absent": 1})
        self.assertEqual(report["across_chapters"], 17)
        self.assertEqual(report, rn.release.read(rn.RESULT))
        code = rn.LEAN.read_text(encoding="utf-8")
        self.assertEqual(rn.with_projection(code, moves), code)
        self.assertNotEqual(rn.with_projection(code, moves[:-1]), code)

    def test_missing_companion_or_changed_status(self):
        r = next(r for r in self.rows if r.chapter == "1117" and r.host == "s5")
        rest = [x for x in self.rows if x != r]
        for bad in (rest, sorted(rest + [r, r]), sorted(rest + [r._replace(former_status="repealed")]),
                    sorted(rest + [r._replace(version="1967-02-17")])):
            with self.assertRaises(ValueError):
                rn.validate(bad, self.editions)

    def test_scope_is_explicit(self):
        moves = rn.validate(self.rows, self.editions)
        lookup = {(r.claim.former_cap, r.claim.former): r for r in moves}
        self.assertEqual(lookup["290", "s25"].claim.destination, "s33")
        self.assertEqual(lookup["1", "s88A"].former_status, "absent")
        self.assertEqual(lookup["1", "s82"].former_basis, "1995/88/2")
        self.assertEqual(lookup["1", "s91"].former_status, "repealed")
        for control in (("1", "s81"), ("1", "s92"), ("599", "s17")):
            self.assertNotIn(control, lookup)


if __name__ == "__main__":
    unittest.main()
