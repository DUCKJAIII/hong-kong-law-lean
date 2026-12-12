"""Offline checks of the selected historical amendments and transitional rules."""

from __future__ import annotations

import json
import subprocess
import sys
import unittest
from datetime import date, datetime, timedelta
from itertools import product

from scripts import continuity as c


START = date(2014, 3, 3)
BEFORE = date(2014, 3, 2)
AFTER = date(2014, 3, 4)
UNKNOWN_FALSE_TRUE = (None, False, True)


class ContinuityTests(unittest.TestCase):
    def check_result(self, name, status, suggested=None, *, as_of=AFTER, **facts):
        result = c.review(name, as_of=as_of, **facts)
        self.assertEqual((result["status"], result["suggested_text"]), (status, suggested))
        self.assertEqual(result["as_of"], as_of.isoformat())
        row = c.cases()[name]
        self.assertEqual(result["literal"], row["old"])
        for key in ("authority", "url", "source", "candidates"):
            self.assertEqual(result[key], row[key])
        return result

    def test_history_before_each_change_and_snapshot_limit(self):
        cutoff = date.fromisoformat(json.loads((c.DATA / "timeline.json").read_text(encoding="utf-8"))["until"])
        for name, row in c.cases().items():
            with self.subTest(name=name):
                when = date(2008, 7, 11) if name == "architects" else START
                self.assertEqual(row["date"], when.isoformat())
                self.check_result(name, "consult_historical_text", as_of=when - timedelta(days=1))
                self.check_result(name, "outside_snapshot", as_of=cutoff + timedelta(days=1))
        self.check_result("tax", "amendment_recorded", "Cap. 622 s.750", as_of=cutoff)

    def test_architects_disciplinary_costs(self):
        result = self.check_result("architects", "amendment_recorded", "Cap. 336H O.62 Sch.1 Part I",
                                   as_of=date(2008, 7, 11))
        self.assertEqual(result["literal"], "Cap. 336B First Schedule")
        self.assertEqual(result["source"], "Cap. 408 s.24(3)(b)")
        self.assertEqual(result["authority"], "Ord. 25 of 2008 s.14")

    def test_same_old_address_amended_in_tax_and_saved_for_earlier_application(self):
        updated = self.check_result("tax", "amendment_recorded", "Cap. 622 s.750", as_of=START)
        saved = self.check_result("deregistration", "specific_saving", "Cap. 32 s.291AA",
                                  event=BEFORE, as_of=START)
        self.assertEqual(updated["literal"], saved["literal"])
        self.assertNotEqual(updated["source"], saved["source"])
        for event in (None, START, AFTER):
            self.check_result("deregistration", "review_required", event=event)

    def test_notice_saving_and_all_27_evidence_combinations(self):
        for event, reenacted, context, fit in product((None, BEFORE, START, AFTER),
                                                      *[UNKNOWN_FALSE_TRUE] * 3):
            facts = dict(event=event, reenacted=reenacted, context=context, temporal_fit=fit)
            with self.subTest(**facts):
                if event == BEFORE:
                    self.check_result("notice", "specific_saving", "Cap. 32 s.114", **facts)
                elif event is not None and reenacted and context and fit:
                    self.check_result("notice", "corresponding_provision", "Cap. 622 s.571", **facts)
                else:
                    self.check_result("notice", "review_required", **facts)

    def test_accounts_meeting_and_subsequent_meeting(self):
        unresolved = self.check_result("agm", "multiple_candidates")
        self.assertEqual(unresolved["candidates"], ["Cap. 622 s.576", "Cap. 622 s.610", "Cap. 622 s.612"])
        self.check_result("agm", "specific_saving_with_modification",
                          "Cap. 32 s.111(1),(5),(6) as modified", meeting="accounts78")
        self.check_result("agm", "specified_successor", "Cap. 622 s.610", meeting="subsequent")

    def test_pending_at_commencement_is_a_separate_fact_for_all_three_references(self):
        for name, old, new in (
            ("registration", "333(1)", "776(2)"),
            ("certificateFee", "333AA(2)(c)", "777(4)(a)"),
            ("registrationFee", "333", "776"),
        ):
            with self.subTest(name=name):
                result = self.check_result(name, "express_redirect", "Cap. 622 s." + new,
                                           pending=True, as_of=START)
                self.assertEqual(result["literal"], "Cap. 32 s." + old)
                self.check_result(name, "express_redirect", "Cap. 622 s." + new, pending=True, event=BEFORE)
                for pending in (None, False):
                    self.check_result(name, "review_required", pending=pending, event=BEFORE)
                for event in (START, AFTER):
                    with self.assertRaisesRegex(ValueError, "predate"):
                        c.review(name, as_of=AFTER, pending=True, event=event)

    def test_reject_inapplicable_or_malformed_facts(self):
        for name, facts in (
            ("unknown", {}), ("architects", {"event": BEFORE}), ("tax", {"pending": False}),
            ("deregistration", {"pending": True}), ("registration", {"context": False}),
            ("notice", {"meeting": "accounts78"}), ("notice", {"context": 1}),
            ("notice", {"event": "2014-03-02"}), ("notice", {"event": AFTER}),
            ("agm", {"meeting": "other"}), ("registration", {"pending": "yes"}),
        ):
            with self.subTest(name=name, facts=facts), self.assertRaises(ValueError):
                c.review(name, as_of=START, **facts)
        with self.assertRaises(ValueError):
            c.review("tax", as_of=datetime(2014, 3, 3))

    def test_record_validation_rejects_incomplete_or_ambiguous_evidence(self):
        cases = c.cases()
        row = cases["notice"]
        invalid = [None, [], [None], [row, row], [dict(cases["agm"], candidates=["x", "y"])]]
        for key in row:
            invalid.append([{k: v for k, v in row.items() if k != key}])
        for key, value in (
            ("id", " "), ("tc", None), ("en", 0), ("kind", "unspecified"), ("authority", "  "),
            ("date", "2014-02-29"), ("date", "20140303"), ("date", "2014-W10-1"),
            ("url", "https://"), ("url", "http://example.org"),
            ("candidates", "one"), ("candidates", [""]), ("candidates", []),
            ("candidates", [None]), ("candidates", ["one", "two"]),
        ):
            invalid.append([{**row, key: value}])
        invalid.append([dict(cases["agm"], candidates=[c.AGM_SUCCESSOR] * 2)])
        for rows in invalid:
            with self.subTest(rows=rows), self.assertRaises(ValueError):
                c.index_cases(rows)

    def test_cli_preserves_missing_and_negative_evidence(self):
        cmd = [sys.executable, "-B", c.__file__, "notice", "--as-of", "2014-03-03"]
        proc = subprocess.run([*cmd, "--event", "2014-03-03", "--no-context", "--temporal-fit"],
                              capture_output=True, text=True, check=True)
        result = json.loads(proc.stdout)
        self.assertEqual(result["status"], "review_required")
        self.assertEqual(result["facts"], {"event": "2014-03-03", "pending": None, "meeting": None,
                                           "reenacted": None, "context": False, "temporal_fit": True})
        for extra in (["--event", "2014-02-29"], ["--event", "2014-03-04"], ["--pending"],
                      ["--context", "--no-context"]):
            with self.subTest(extra=extra):
                proc = subprocess.run([*cmd, *extra], capture_output=True, text=True)
                self.assertEqual(proc.returncode, 2)
                self.assertEqual(proc.stdout, "")
                self.assertNotIn("Traceback", proc.stderr)


if __name__ == "__main__":
    unittest.main()
