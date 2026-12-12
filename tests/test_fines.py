"""Synthetic controls and replay of the published fine-level projection."""
import json
import unittest
from xml.etree import ElementTree as ET

from scripts import fines as f


def main_body(*sections):
    return ET.fromstring("<law><main>" + "".join(sections) + "</main></law>")


def part(body, status="operational"):
    return f'<section status="{status}"><num>2.</num>{body}</section>'


def mentions(s, lang=f.EN):
    return f.inspect(main_body(part("<content>" + s + "</content>")), lang)


class FineTests(unittest.TestCase):
    def test_filters(self):
        for s in ("fine at level 10", "fine at level 4.1", "fine at tier 4", "fine at level l",
                  "fine at leve1 4", "fine at level 7", "fine <ref>at</ref> level 4",
                  '<span xml:lang="zh-Hant">fine at level 2</span>',
                  "<quotedText>fine at level 4</quotedText>", "<table>fine at level 4</table>"):
            self.assertEqual(mentions(s), {}, s)
        self.assertEqual(mentions("fine at <b>level</b> 6.")["s2"][0].level, 6)

    def test_status_and_uniqueness(self):
        body = "<subsection><num>(1)</num><content>fine at level 2</content></subsection>"
        for note in ("partially commenced", "not yet in operation", "部分生效"):
            self.assertFalse(f.inspect(main_body(part(body + f"<editorialNote>{note}</editorialNote>")), f.EN))
        self.assertFalse(f.inspect(main_body(part(body, "repealed")), f.EN))
        self.assertFalse(f.inspect(main_body(part(body), part("")), f.EN))
        self.assertFalse(f.inspect(main_body(part(body * 2)), f.EN))
        self.assertFalse(f.inspect(main_body("<schedule>" + part(body) + "</schedule>"), f.EN))
        self.assertEqual(list(f.inspect(main_body(part(body)), f.EN)), ["s2_1"])

    def test_alignment(self):
        en = mentions("liable to a fine at level 2 or a fine at level 3 and imprisonment")
        tc = mentions("可處第2級罰款或第3級的罰款", f.TC)
        rows, withheld = f.align("10", "2026-01-01", en, tc)
        self.assertFalse(withheld)
        self.assertEqual([r[3:6] for r in rows], [(1, 2, 5000), (2, 3, 10000)])
        self.assertEqual(rows[0][6:], ("liability", "custody"))
        for other in ({"s2": tc["s2"][::-1]}, {"s2": tc["s2"][:1]}, {}):
            rows, withheld = f.align("10", "2026-01-01", en, other)
            self.assertFalse(rows)
            self.assertEqual(withheld[0]["en"], [2, 3])

    def test_delegated_marker(self):
        en = mentions("regulations may prescribe a fine not exceeding level 4")
        tc = mentions("可訂明罰款不超過第4級", f.TC)
        rows, _ = f.align("10", "2026-01-01", en, tc)
        self.assertEqual(rows[0][6], "prescription")

    def test_schedule(self):
        for language in f.EN, f.TC:
            labels = [f"Level {n}" if language == f.EN else f"第{n}級" for n in range(1, 7)]
            body = "".join(f"<tr><td>{level}</td><td>" + "$" + f"{amount:,}</td></tr>"
                           for level, amount in zip(labels, f.AMOUNTS))
            tree = main_body('<section temporalId="s113B" status="operational"/>',
                             '<schedule temporalId="sch8" status="operational">' + body + "</schedule>")
            self.assertEqual(f.schedule(tree, language), f.AMOUNTS)
            tree.find(".//tr/td[2]").text = "$2,001"
            with self.assertRaises(ValueError):
                f.schedule(tree, language)

    def test_bad_projection(self):
        row = ["11", "2026-01-01", "s2_3", 1, 5, 50000, "liability", "-"]
        for i, bad in enumerate(('11"', "2026-02-30", 's2_3"', 0, 6, 100000, "bad", "repeat,repeat")):
            edited = row.copy()
            edited[i] = bad
            with self.assertRaises(ValueError):
                f.read_rows(f.tabulate([edited]))
        with self.assertRaises(ValueError):
            f.read_rows(f.tabulate([row, row]))

    def test_release(self):
        rows = f.read_rows(f.TABLE.read_text(encoding="utf-8"))
        result = json.loads(f.REPORT.read_text(encoding="utf-8"))
        self.assertEqual(f.report(rows, result["withheld"]), result)
        self.assertEqual(f.emit(rows), f.LEAN.read_text(encoding="utf-8"))
        self.assertEqual([r[4] for r in rows if (r[0], r[2]) == ("106B", "s3_2")], [2, 3])
        self.assertFalse(any(r[0] == "155" for r in rows))
        blocked = {(i["chapter"], i["source"]): (i["en"], i["tc"]) for i in result["withheld"]}
        for chapter, source, _, level in f.SPELLINGS:
            self.assertEqual(blocked[chapter, source], ([], [level]))
        self.assertEqual(blocked["155", "s101E_5_b"], ([], [5]))
        self.assertTrue(all(set(a) == set(b) for a, b in blocked.values() if a and b))


if __name__ == "__main__":
    unittest.main()
