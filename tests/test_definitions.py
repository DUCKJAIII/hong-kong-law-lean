"""Offline checks for term mentions, scope filtering and graph review prompts."""
from __future__ import annotations

import json
import subprocess
import sys
import unittest
from itertools import product
from pathlib import Path

from scripts import definitions as d


class ComponentsTests(unittest.TestCase):
    def test_every_three_node_graph_against_mutual_reachability(self):
        nodes = "abc"
        pairs = list(product(nodes, repeat=2))
        for mask in range(1 << len(pairs)):
            graph = {v: set() for v in nodes}
            for i, (a, b) in enumerate(pairs):
                if mask & (1 << i):
                    graph[a].add(b)
            reach = {v: graph[v] | {v} for v in nodes}
            for via, source in product(nodes, repeat=2):
                if via in reach[source]:
                    reach[source].update(reach[via])
            expected = {tuple(b for b in nodes if b in reach[a] and a in reach[b]) for a in nodes}
            self.assertEqual(d.components(graph), sorted(map(list, expected)), graph)

    def test_large_cycle_and_disconnected_term(self):
        graph = {str(n): {str((n + 1) % 3000)} for n in range(3000)}
        graph["isolated"] = set()
        self.assertEqual(d.components(graph), [sorted(map(str, range(3000))), ["isolated"]])
        self.assertEqual(d.components({}), [])

    def test_unknown_endpoints_fail(self):
        with self.assertRaisesRegex(ValueError, "unknown target"):
            d.components({"a": {"missing"}})


class DefinitionsTests(unittest.TestCase):
    def setUp(self):
        self.data = d.load()
        self.terms = {t["id"]: t for t in self.data["terms"]}

    def test_selected_six_terms(self):
        report = d.analyze(self.data)
        self.assertEqual(report["as_of"], "2022-01-01")
        self.assertEqual(report["coverage"], "selected_manual_annotations")
        self.assertEqual(report["legal_assessment"], "not_performed")
        self.assertEqual(report["term_count"], 6)
        self.assertEqual(report["clause_count"], 17)
        self.assertEqual(report["mention_count"], 19)
        self.assertEqual(report["reference_count"], 5)
        self.assertEqual(report["term_index"]["contract"]["clause_roles"]["apprenticeship"], "alternative")
        self.assertEqual(report["term_index"]["employer"]["clause_roles"]["authority"], "extension")
        self.assertEqual(report["term_index"]["employee"]["annex_b_pages"], {"en": [1], "tc": [5]})
        graph = report["lexical"]
        self.assertEqual(graph["edge_count"], 14)
        self.assertEqual(graph["adjacency"], {
            "employee": ["employee"],
            "contract": ["employee", "employer"],
            "employer": ["contract", "employee"],
            "wages": ["contract", "employee", "employer", "tips"],
            "tips": ["employee", "employer", "wages"],
            "wagePeriod": ["contract", "wages"],
        })
        self.assertEqual(graph["cyclic_components"],
                         [["contract", "employer"], ["employee"], ["tips", "wages"]])
        self.assertIn(["wagePeriod"], graph["components"])
        self.assertEqual([(x["members"], x["kind"]) for x in report["review"]], [
            (["contract", "employer"], "read_clauses"),
            (["employee"], "scope_only"),
            (["tips", "wages"], "read_clauses"),
        ])

    def test_ordinary_references_are_separate(self):
        original = d.analyze(self.data)
        self.assertEqual([(r["source"], r["provision"]) for r in original["references"]], [
            ("employee", "s. 4"), ("wagePeriod", "s. 22"), ("wages", "Part IIA"),
            ("wages", "s. 2(2)"), ("wages", "s. 2(3)"),
        ])
        for term in self.terms.values():
            for c in term["clauses"]:
                c.pop("references", None)
        changed = d.analyze(self.data)
        self.assertEqual(changed["references"], [])
        self.assertEqual(changed["lexical"], original["lexical"])

    def test_second_role_survives_removal_of_scope(self):
        report = d.analyze(self.data)
        restricted = report["without_scope"]
        self.assertEqual(restricted["edge_count"], 13)
        self.assertEqual(restricted["adjacency"]["employee"], [])
        self.assertEqual(restricted["cyclic_components"], [["contract", "employer"], ["tips", "wages"]])
        self.assertEqual({m["role"] for m in report["mentions"]
                          if m["source"] == "tips" and m["target"] == "wages"},
                         {"scope", "recognition"})
        # Simulate overlooking the second mention. Only the filtered graph changes.
        clauses = self.terms["tips"]["clauses"]
        clauses[:] = [c for c in clauses if c["role"] != "recognition"]
        changed = d.analyze(self.data)
        self.assertEqual(changed["lexical"], report["lexical"])
        self.assertEqual(changed["without_scope"]["cyclic_components"], [["contract", "employer"]])

    def test_synthetic_alias_pair_and_alternative_have_same_graph(self):
        self.data["instrument"] = "Hypothetical examples"
        self.data["terms"] = []
        for name, target in (("a", "b"), ("b", "a")):
            self.data["terms"].append({
                "id": name, "en": name, "tc": "甲" if name == "a" else "乙",
                "annex_b_pages": {"en": [1], "tc": [1]},
                "review": {"en": "Any other clauses?", "tc": "是否還有其他條文？"},
                "clauses": [{"id": "restatement", "role": "alias", "mentions": [target],
                             "en": f"Same as {target}", "tc": "同另一詞"}],
            })
        bare = d.analyze(self.data)
        self.assertEqual(bare["review"][0]["kind"], "aliases_only")
        self.data["terms"][0]["clauses"].append(
            {"id": "other", "role": "alternative", "mentions": [],
             "en": "Or a separate criterion", "tc": "或符合另一條件"})
        changed = d.analyze(self.data)
        self.assertEqual(changed["lexical"], bare["lexical"])
        self.assertEqual(changed["review"][0]["kind"], "read_clauses")
        self.assertEqual(changed["legal_assessment"], "not_performed")

    def test_malformed_clause_rejected(self):
        clause = self.terms["employee"]["clauses"][0]
        restore = clause.copy()
        for change in ({"role": "other"}, {"mentions": ["unknown"]}, {"mentions": ["s. 4"]},
                       {"mentions": ["employee", "employee"]}, {"references": ["employee"]},
                       {"role": "alias"}, {"tc": " "}, {"referneces": ["s. 22"]}):
            with self.subTest(change=change), self.assertRaises(ValueError):
                clause.clear()
                clause.update(restore, **change)
                d.analyze(self.data)

    def test_duplicate_identifiers_and_missing_sources_rejected(self):
        self.data["terms"].append(self.terms["contract"])
        with self.assertRaisesRegex(ValueError, "duplicate term"):
            d.analyze(self.data)
        self.data["terms"].pop()
        clauses = self.terms["contract"]["clauses"]
        clauses.append(clauses[0])
        with self.assertRaisesRegex(ValueError, "duplicate contract clause"):
            d.analyze(self.data)
        clauses.pop()
        del self.terms["contract"]["annex_b_pages"]["tc"]
        with self.assertRaisesRegex(ValueError, "tc page"):
            d.analyze(self.data)

    def test_deterministic_cli_and_reordered_input(self):
        expected = d.analyze(self.data)
        self.data["terms"].reverse()
        for term in self.data["terms"]:
            term["clauses"].reverse()
            for c in term["clauses"]:
                c["mentions"].reverse()
                c.get("references", []).reverse()
        self.assertEqual(d.analyze(self.data), expected)
        output = subprocess.check_output([sys.executable, str(Path(d.__file__).resolve())],
                                         cwd=d.SAMPLE.parent, encoding="utf-8")
        self.assertEqual(output, json.dumps(expected, ensure_ascii=False, indent=2, sort_keys=True) + "\n")


if __name__ == "__main__":
    unittest.main()
