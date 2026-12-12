"""Cross-file integrity checks. These cannot replace compiling Lean."""
from collections import Counter
import csv
import json
from pathlib import Path
import re
import unittest

from scripts import generate, report

ROOT = Path(__file__).resolve().parents[1]


class ProjectTests(unittest.TestCase):
    def test_documentation_links(self):
        for path in [*ROOT.glob("*.md"), *(ROOT / "docs").glob("*.md")]:
            for target in re.findall(r"\]\(([^)]+)\)", path.read_text(encoding="utf-8")):
                if target.startswith(("https://", "#")):
                    continue
                resolved = (path.parent / target.split("#")[0]).resolve()
                self.assertTrue(resolved.is_relative_to(ROOT) and resolved.exists(),
                                f"{path.name} points to missing {target}")

    def test_library_imports(self):
        files = {f"HKLaw.{p.stem}": p for p in (ROOT / "HKLaw").glob("*.lean")}
        files["HKLaw"] = ROOT / "HKLaw.lean"
        reached = set()

        def visit(name, stack):
            self.assertNotIn(name, stack)
            if name in reached:
                return
            source = files[name].read_text(encoding="utf-8")
            self.assertNotRegex(source, r"\b(sorry|sorryAx|admit|axiom|native_decide)\b")
            for child in re.findall(r"(?m)^import (HKLaw\S*)", source):
                visit(child, stack + [name])
            reached.add(name)

        visit("HKLaw", [])
        self.assertEqual(reached, set(files))

    def test_export_and_site_share_all_group_names(self):
        source = (ROOT / "Export.lean").read_text(encoding="utf-8")
        groups = re.findall(r'(?m)^    \("(\w+)", toJson', source)
        self.assertEqual(len(groups), len(set(groups)))
        site = (ROOT / "scripts/compare.cjs").read_text(encoding="utf-8")
        self.assertEqual(set(groups), set(re.findall(r"(?m)^    (\w+): ", site)))
        self.assertEqual(len(groups), 17)

    def test_reports_distinguish_an_unassessed_legal_claim(self):
        data = generate.load_inputs()
        summary = report.summarize(data)
        self.assertIsNone(summary["legal_defect_count"])
        self.assertEqual(summary["current_hkel_corpus"]["editions"], 6348)
        self.assertEqual(summary["lean_validation"]["xml_verified"], 6348)
        self.assertEqual(summary["lean_validation"]["status"], "passed")
        self.assertEqual(summary["bilingual_addresses"]["groups"], 22639)
        # JSON object keys are strings even when a source section number was an integer.
        self.assertEqual(json.loads(json.dumps(summary)),
                         json.loads((ROOT / "results/summary.json").read_text(encoding="utf-8")))
        with (ROOT / "results/references.tsv").open(encoding="utf-8") as table:
            rows = list(csv.DictReader(table, delimiter="\t"))
        self.assertEqual(Counter(r["proposed_role"] for r in rows),
                         summary["basic_law"]["proposed_roles"])
        self.assertEqual({(int(r["source"]), r["target"]) for r in rows},
                         {(r["article"], r["target"]) for r in data["citations"]})

    def test_every_local_match_exported_in_bounds_and_not_withheld(self):
        local = generate.local_groups()
        rows = local["groups"]
        omitted = {(r["section"],r["source"]) for r in local["report"]["withheld_sources"]}
        keys = {(n,src) for n,_,src,_,_ in rows}
        self.assertFalse(keys & omitted)
        self.assertEqual(len(rows), len(keys))
        self.assertEqual(len(rows), 1351)
        self.assertEqual(sum(len(row[3]) for row in rows), 1986)
        self.assertEqual(sum(len(row[4]) for row in rows), 2003)
        for n, high, src, en, tc in rows:
            self.assertEqual(high, local["layout"][n-1])
            self.assertTrue(en or tc)
            self.assertTrue(all(1 <= x <= high for x in [src, *en, *tc]))
        source = (ROOT / "HKLaw/SubsectionData.lean").read_text(encoding="utf-8")
        self.assertEqual(source.count("checked := by decide +kernel"), 43)
        self.assertEqual(source.count("sizes := by decide +kernel"), 43)
        self.assertEqual(source.count("⟨"), len(rows))
