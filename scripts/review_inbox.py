#!/usr/bin/env python3
"""Check each data-only proposal and report every problem. No publication or acceptance."""
from __future__ import annotations

import argparse
from collections import defaultdict
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from contribute import engine, work

ERRORS = (OSError, ValueError, KeyError, EOFError, RecursionError, subprocess.TimeoutExpired)


def problem(exc):
    """A review log may be shared. Leave out absolute paths and input contents."""
    if isinstance(exc, json.JSONDecodeError):
        return f"Invalid JSON at line {exc.lineno}, column {exc.colno}"
    if isinstance(exc, ValueError) and not isinstance(exc, UnicodeError):
        message = str(exc).split("\n", 1)[0][:180]
        if not engine.PRIVATE_TEXT.search(message):
            return message
    return f"Check the input or toolchain ({type(exc).__name__})"


def verify_batch(batch, failures):
    """A malformed proof in one batch must not suppress independent successes."""
    try:
        engine.verify_lean([(name, rule) for name, rule, _ in batch])
    except ERRORS as exc:
        if len(batch) > 1 and str(exc).startswith(("Lean check failed", "Unexpected proof report")):
            middle = len(batch) // 2
            verify_batch(batch[:middle], failures)
            verify_batch(batch[middle:], failures)
            return
        for _, _, receipt in batch:
            receipt["lean"] = "failed"
            failures.append({"file": receipt["file"], "reason": problem(exc)})
    else:
        for _, _, receipt in batch:
            receipt["lean"] = f"{engine.COMPILER} passed"


def review(folder, strict, lean):
    data = work.catalogue()
    engine.require(folder.is_dir() and not folder.is_symlink(), "Invalid inbox folder")
    prior = defaultdict(list)
    fingerprints = {}
    for p in sorted((work.DIR / "entries").glob("*.json")):
        rule = engine.load_file(p)
        prior[rule["chapter"], rule["anchor"]].append(p.name)
        fingerprints[work.digest(engine.encoded(rule))] = p.name

    results, failures, duplicates, queue = [], [], [], []
    for i, p in enumerate(sorted(folder.iterdir()), 1):
        if p.name in ("README.md", ".DS_Store"):
            continue
        label = p.name if not engine.PRIVATE_TEXT.search(p.name) else f"file {i}"
        try:
            engine.require(p.suffix == ".json", "Only JSON proposals belong here")
            rule = engine.load_file(p)
            receipt = work.check(data, rule, strict)
        except ERRORS as exc:
            failures.append({"file": label, "reason": problem(exc)})
            continue
        sha = receipt["file_sha256"]
        if sha in fingerprints:
            duplicates.append({"file": label, "duplicate_of": fingerprints[sha]})
            continue
        receipt["file"] = label
        results.append(receipt)
        prior[rule["chapter"], rule["anchor"]].append(label)
        fingerprints[sha] = label
        if lean and rule["type"] == "rule":
            queue.append((f"proposal{i}", rule, receipt))

    for receipt in results:
        matches = prior[receipt["chapter"], receipt["anchor"]].copy()
        matches.remove(receipt["file"])
        receipt["also_at_anchor"] = matches
    for start in range(0, len(queue), 12):
        verify_batch(queue[start:start + 12], failures)

    return {"release": data["release"],
            "pending": sum(r["lean"] != "failed" for r in results),
            "items": results, "duplicates": duplicates, "problems": failures}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--strict-source", action="store_true")
    parser.add_argument("--lean", action="store_true")
    args = parser.parse_args()
    report = review(work.DIR / "submissions", args.strict_source, args.lean)
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 1 if report["duplicates"] or report["problems"] else 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except ERRORS as exc:
        sys.exit(f"Inbox check failed. {problem(exc)}")
