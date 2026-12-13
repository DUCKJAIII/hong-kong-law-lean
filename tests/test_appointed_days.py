from dataclasses import replace
import unittest
import xml.etree.ElementTree as ET

from scripts import appointed_days as a


def chapter(text):
    return ET.fromstring("<ordinance><main>" + text + "</main></ordinance>")


class AppointedDays(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = a.decode(a.TABLE.read_bytes().decode())
        cls.index = a.editions()

    def test_release_and_generation(self):
        a.validate(self.rows, self.index)
        report = a.summary(self.rows)
        self.assertEqual(report["projection_sha256"], a.SHA256)
        self.assertEqual(a.release.dumps(report).encode(), a.RESULT.read_bytes())
        self.assertEqual(a.lean(self.rows).encode(), a.LEAN.read_bytes())
        self.assertEqual(report["paired_heading_dates"], 2222)
        self.assertEqual(report["body_source_chapters"], 56)
        self.assertEqual(report["body_source_locations"], 78)
        self.assertEqual(report["body_scopes_with_bilingual_date"], 62)
        self.assertEqual({k: v["rows"] for k, v in report["groups"].items()},
                         {"heading": 2277, "notice": 25, "clause": 83, "comparison": 350})

    def test_calendar_and_ambiguous_headings(self):
        self.assertEqual(a.parse_day("29 February 2000", a.EN), "2000-02-29")
        self.assertEqual(a.parse_day("2000年2月29日", a.TC), "2000-02-29")
        for d in ("29 February 1900", "31 June 2026", "12 May 2026 at noon"):
            with self.assertRaises(ValueError):
                a.parse_day(d, a.EN)
        bare = "<commencementNote>[1 March 2026]</commencementNote>"
        head = chapter("<commencementNote><br/></commencementNote>" + bare)
        self.assertEqual(a.note(head, a.EN)[:2], ("2026-03-01", "bare"))
        self.assertEqual(a.note(chapter(""), a.TC), ("-", "-", "-"))
        with self.assertRaises(ValueError):
            a.note(chapter(bare + bare), a.EN)
        with self.assertRaises(ValueError):
            a.note(chapter("<commencementNote>[1 March 2026] except on "
                           "2 March 2026</commencementNote>"), a.EN)
        with self.assertRaises(ValueError):
            a.heading("X", {"version": "2026-08-01", "type": "S"},
                      {a.EN: head, a.TC: chapter("<commencementNote>[2026年4月1日]</commencementNote>")})

    def test_stated_day_is_not_notice_day(self):
        source = [r for r in self.rows if r.chapter == "59AH"]
        self.assertEqual(source[0].en_day, "2001-03-09")
        self.assertEqual({r.provision for r in source[1:]}, {"s6BA_5", "s6BA_7", "s6BA_8"})
        self.assertTrue(all((r.en_day, r.tc_day, r.version, r.target_version) ==
                            ("2001-05-01", "2001-05-01", "2021-01-28", "2023-04-28")
                            for r in source[1:]))
        notice = chapter("<commencementNote>[9 March 2001]</commencementNote>"
                         "<content>I appoint 1 May 2001 for these purposes.</content>")
        self.assertEqual(a.notice_text(notice, a.EN)[0], "2001-05-01")
        with self.assertRaises(ValueError):
            a.notice_text(chapter("<content>I appoint 1 May 2001 or 2 May 2001.</content>"), a.EN)
        with self.assertRaises(ValueError):
            a.direct("This Order comes into operation on 3 July 1973, except section 2.", a.EN)

    def test_classes_staggering_and_expiry(self):
        roles = {(r.chapter, r.provision): (r.limit, r.route, r.en_day)
                 for r in self.rows if r.source in {"notice", "clause"}}
        self.assertEqual(roles["354E", "s17"][0], "s38-chemical-1992-two")
        self.assertEqual(roles["354E", "s16"][0], "s38-chemical-1992-three")
        self.assertEqual(roles["354I", "s4"][0], "s5-chemical-354I-A")
        self.assertEqual(roles["354I", "P3"][0], "s5-chemical-354I-A-or-B")
        self.assertEqual(roles["374Z", "s5"], ("transport-re-s4", "gazette", "-"))
        self.assertEqual(roles["651", "s73"][1:], ("dependency", "-"))
        self.assertEqual(roles["658", "P2"][1:], ("postponable", "2027-03-01"))
        self.assertEqual(roles["538", "s2_1"][1:], ("extended", "1997-10-31"))
        self.assertEqual(roles["599K", "s10_4"][1:], ("saving", "2023-12-23"))
        self.assertNotEqual(roles["591", "whole"][1], roles["659", "whole"][1])

    def test_marked_relations(self):
        self.assertEqual(a.relation("made before the commencement* of this section", "*", a.EN), "before")
        self.assertEqual(a.relation("在本條生效日期*前訂立", "*", a.TC), "before")
        self.assertEqual(a.relation("on or after the commencement date#", "#", a.EN), "fromDay")
        self.assertEqual(a.relation("生效日期#當日或之後", "#", a.TC), "fromDay")
        for text, lang in (("immediately before the commencement*", a.EN),
                           ("before the commencement* or after that date*", a.EN),
                           ("one month after the commencement*", a.EN),
                           ("緊接本條生效日期*之前", a.TC),
                           ("在生效日期*之前或之後", a.TC)):
            self.assertIsNone(a.relation(text, "*", lang))
        row = next(r for r in self.rows if r.chapter == "622" and r.provision == "s359_6")
        self.assertEqual((row.route, row.en_day, row.tc_day), ("fromDay", "2019-02-01", "2019-02-01"))

    def test_requires_same_mark_address_date_and_active_path(self):
        def section(phrase, note, status="operational"):
            return chapter(f'<section temporalId="s5" status="{status}"><subsection temporalId="s5_1">'
                           f'<content>{phrase}</content></subsection><editorialNote>{note}</editorialNote></section>')

        rec = {lang: self.index["59", lang] for lang in a.hkel.LANGUAGES}
        en = section("made before the commencement* of this section",
                     "Editorial Note: * Commencement date: 3 March 2014.")
        for phrase, note, status, count in [
            ("生效日期*前", "* 生效日期：2014年3月3日。", "operational", 1),
            ("生效日期*前", "* 生效日期：2014年3月4日。", "operational", 0),
            ("生效日期*前", "* 生效日期：2014年3月3日。", "pending", 0),
            ("生效日期#前", "# 生效日期：2014年3月3日。", "operational", 0),
            ("生效日期*後", "* 生效日期：2014年3月3日。", "operational", 0),
            ("生效日期*前", "* 生效日期：2014年3月3日。* 另有規定。", "operational", 0),
        ]:
            pair = {a.EN: en, a.TC: section(phrase, note, status)}
            self.assertEqual(len(list(a.comparisons("59", rec, pair))), count)

    def test_tampering_rejected(self):
        i = next(i for i, r in enumerate(self.rows) if r.chapter == "59AH" and r.source == "notice")
        for change in ({"en_day": "2001-03-09"}, {"target_version": "2021-01-28"},
                       {"provision": "s6BA_6"}, {"en_sha256": "-"}, {"source": "clause"}):
            altered = self.rows.copy()
            altered[i] = replace(altered[i], **change)
            with self.assertRaises(ValueError):
                a.validate(altered, self.index)
        for altered in (self.rows + [self.rows[-1]], self.rows[:i] + self.rows[i+1:]):
            with self.assertRaises(ValueError):
                a.validate(altered, self.index)


if __name__ == "__main__":
    unittest.main()
