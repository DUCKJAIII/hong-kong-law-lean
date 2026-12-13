"""Boundaries between stored readings, source inventories and scenario checks."""
import copy
from collections import Counter
import json
import unittest
from unittest.mock import patch

from scripts import rulebook as rules


class RulebookTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.items = rules.saved_rules()
        cls.by_book = rules.validate(cls.items)
        cls.summary = json.loads(rules.SUMMARY.read_text(encoding="utf-8"))

    def test_article_addresses_and_model_scope(self):
        self.assertEqual(tuple(self.by_book), rules.BOOKS)
        for book, count in [("BL",160), ("BOR",23), ("AnnexI",12), ("AnnexII",9), ("AnnexIII",15)]:
            self.assertEqual({r["article"] for r in self.by_book[book]}, set(range(1, count+1)))
        self.assertEqual(len(self.by_book["BL"]), 512)
        self.assertIsNone(self.summary["legal_completeness"])
        self.assertEqual(len(self.items), self.summary["total_readings"])
        for name, group in self.by_book.items():
            summary = self.summary["books"][name]
            self.assertEqual(summary["readings"], summary["with_inputs"]+summary["without_inputs"])
            self.assertEqual(summary["modes"], Counter(r["mode"] for r in group))
            self.assertEqual(summary["readings"], len(group))
        cap = self.by_book["Cap1"]
        self.assertTrue({"2", "2A", "10A", "10B"}.issubset({rules.key(r) for r in cap}))
        self.assertNotIn("10", {rules.key(r) for r in cap})
        self.assertEqual({rules.key(r) for r in self.by_book["Cap622"]}, {"3","100","101","107"})
        with self.assertRaises(ValueError):
            rules.key(dict(book="Cap1", article=10, slug="11b-mixed"))

    def test_reject_duplicate_and_mislabelled_rules(self):
        for extra in [self.items[0], {**self.items[0], "article":False},
                      {**self.items[0], "slug":"path/unsafe"},
                      {**self.items[0], "mode":"granted"},
                      {**self.items[0], "actor":""},
                      {**self.items[0], "book":"Other"},
                      {**self.items[0], "hidden":True}]:
            with self.assertRaises(ValueError):
                rules.validate([*self.items, extra])
        with self.assertRaises(ValueError):
            rules.validate(self.items[::-1])
        with patch.object(rules, "source_numbers", return_value={k:[] for k in rules.BOOKS}), \
                self.assertRaisesRegex(ValueError, "unmatched identifiers"):
            rules.report(self.items)

    def test_fail_closed_on_mixed_types_bad_bounds_or_repeated_part(self):
        for g in [[], ["yes",1], ["neg"], ["fact", 42], ["fact", "has space"], ["x"],
                  ["both",["fact","a"],["atMost","a",1]], ["atLeast","age",-1], ["equalTo","n",True],
                  ["atLeast","age",2**53], ["share","n","m",1,0], ["atMostShare","n","m",3,2],
                  ["majority","n","n"], ["sumEq", "n", ["a","a"]], ["sumEq","n",["a","n"]],
                  ["sumEq","n",[]], ["sumEq","n","a"], ["sumEq","n",["a",1]]]:
            with self.subTest(g=g), self.assertRaises(ValueError):
                rules.inputs(g,{})

    def test_witnesses_cannot_overwrite_evidence(self):
        self.assertFalse(list(rules.witnesses(["fact","present"], True, {"present":False})))
        self.assertFalse(list(rules.witnesses(["equalTo","seats",40], True, {"seats":39})))
        self.assertFalse(list(rules.witnesses(["majority","votes","all"], True, {"all":0})))
        self.assertFalse(list(rules.witnesses(["sumEq","n",["a","b"]], True, {"a":1,"b":1,"n":1})))
        self.assertTrue(list(rules.witnesses(["sumEq","n",["a","b"]], False, {"a":1,"b":1,"n":1})))
        with self.assertRaisesRegex(ValueError, "Unable to exercise"):
            list(rules.trials({**self.items[0], "trigger":["fact","a"], "exception":["fact","a"]}))

    def test_every_reading_has_a_positive_probe_and_no_duplicate_world(self):
        items = copy.deepcopy(self.items)
        cases = rules.scenario_data(items)
        self.assertEqual(items, self.items)
        self.assertEqual(len(cases), self.summary["synthetic_cases"])
        self.assertEqual({r for r,w,v in cases if v=="engaged"},set(range(len(items))))
        self.assertEqual(len({(r,w) for r,w,v in cases}), len(cases))
        self.assertTrue({"outside","excluded"}.issubset({v for r,w,v in cases}))
        for i, world, result in cases:
            if items[i]["slug"] == "member-majorities" and result == "engaged":
                w = dict(world)
                self.assertEqual(w["membersPresent"],w["ecPresent"]+w["otherPresent"])
                self.assertTrue(45 <= w["membersPresent"] <= 90)
                self.assertTrue(2*w["ecYes"] > w["ecPresent"] and 2*w["otherYes"] > w["otherPresent"])

    def test_evaluator_disagreement_missing_output_and_false_concordance(self):
        from types import SimpleNamespace
        for a, b in (("engaged", "outside"), ("unknown", "unknown"), ("", ""), ("engaged", "engaged\nextra")):
            with patch.object(rules.subprocess, "run", side_effect=[SimpleNamespace(stdout=a),SimpleNamespace(stdout=b)]), \
                    self.assertRaises(ValueError):
                rules.check_evaluators([(0, (), "engaged")])
