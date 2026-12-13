#!/usr/bin/env python3
"""Reconcile the Lean rule lists, source addresses and offline evaluator.

Synthetic witnesses exercise propositions. They do not describe real people,
provide evidence, or validate the author's legal premises.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
from datetime import date, timedelta
import gzip
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import zipfile

if __package__:
    from . import basic_law, current, hkel, provisions, release, scan
else:
    import basic_law
    import current
    import hkel
    import provisions
    import release
    import scan

ROOT = current.ROOT
RULES = ROOT / "site/rule-data.js"
SUMMARY = ROOT / "results/rules.json"
INDEX = ROOT / "results/rules-by-section.tsv"
BINARY = ROOT / ".lake/build/bin/hkrules"
INTRO = "globalThis.HK_RULES = "
BOOKS = ("BL", "AnnexI", "AnnexII", "AnnexIII", "Cap1", "Cap383", "BOR", "Cap622")
PROPS = {"yes", "no", "fact", "neg", "both", "either"}
NUMBERS = {"atLeast", "atMost", "equalTo"}
FRACTIONS = {"share", "majority", "atMostShare"}
MODES = {"status", "duty", "power", "prohibition", "right", "principle", "procedure",
         "definition", "objective"}
require = release.require


def key(r):
    """Preserve the official letter suffix. Article 10 is not section 10B."""
    if r["book"] == "Cap1":
        token = r["slug"].partition("-")[0]
        if not re.fullmatch(str(r["article"]) + r"[a-z]*", token):
            raise ValueError("Invalid Cap. 1 section prefix")
        return token.upper()
    return str(r["article"])


def saved_rules():
    raw = RULES.read_text(encoding="utf-8")
    require(raw.startswith(INTRO) and raw.endswith(";\n"), "Unexpected rule export")
    return json.loads(raw[len(INTRO):-2])


def inputs(g, fields):
    require(isinstance(g, list) and g and isinstance(g[0], str), "Malformed test expression")
    op, *args = g
    if op == "sumEq":
        require(len(args) == 2, "Wrong arity for partition")
        total, parts = args
        require(isinstance(parts, list) and parts and total not in parts and
                all(isinstance(p, str) for p in parts) and len(set(parts)) == len(parts),
                "A partition needs distinct inputs")
        for k in [total, *parts]:
            inputs(["atLeast", k, 0], fields)
        return
    require(op in PROPS | NUMBERS | FRACTIONS, f"Unknown test {op}")
    if op in {"both", "either", "neg"}:
        require(len(args) == (1 if op == "neg" else 2), f"Wrong arity in {op}")
        for child in args:
            inputs(child, fields)
        return
    if op in {"yes", "no"}:
        require(not args, "Unexpected arguments")
        return
    n = 2 if op in FRACTIONS else 1
    if op == "majority" or op == "fact":
        extra = 0
    elif op in NUMBERS:
        extra = 1
    else:
        extra = 2
    require(len(args) == n + extra, f"Bad arity for {op}")
    for k in args[:n]:
        require(isinstance(k, str) and bool(re.fullmatch(r"[a-zA-Z][a-zA-Z0-9_-]*", k)), f"Invalid key {k}")
        require(fields.setdefault(k, op == "fact") == (op == "fact"), f"Type conflict at {k}")
    require(all(type(i) is int and 0 <= i < 2**53 for i in args[n:]), f"Invalid bound for {op}")
    if op in FRACTIONS:
        require(args[0] != args[1], "A ratio needs two distinct fields")
        if op != "majority":
            require(args[2] <= args[3] and args[3] > 0, "Invalid fraction")


def validate(rules):
    by_book = defaultdict(list)
    ids = set()
    for r in rules:
        require(set(r) == {"book", "article", "slug", "mode", "actor", "action", "trigger", "exception"},
                "Unexpected rule fields")
        require(r["book"] in BOOKS and type(r["article"]) is int and r["article"] > 0, "Unknown address")
        require(bool(re.fullmatch("[a-z0-9]+(?:-[a-z0-9]+)*", r["slug"])), "Invalid reading identifier")
        require(r["mode"] in MODES and all(isinstance(r[k], str) and r[k].strip() for k in ("actor", "action")),
                "Invalid effect")
        identity = (r["book"], key(r), r["slug"])
        require(identity not in ids, f"Duplicate reading {identity}")
        ids.add(identity)
        fields = {}
        inputs(r["trigger"], fields)
        inputs(r["exception"], fields)
        by_book[r["book"]].append(r)
    require(tuple(by_book) == BOOKS, "Missing or reordered rulebooks")
    return by_book


def source_numbers():
    catalogue = release.read(ROOT / "data/basic_law.json")["articles"]
    listing = release.read(ROOT / "data/timeline.json")["annexIII"]
    sources = {"AnnexIII": [str(i) for i, _ in enumerate(listing, 1)],
               "BL": [str(x["number"]) for x in catalogue], "BOR": list(map(str, range(1, 24))),
               "AnnexI": list(map(str, range(1, 13))), "AnnexII": list(map(str, range(1, 10)))}
    require(sources["BL"] == list(map(str, range(1, 161))), "Missing Basic Law article")
    edition_ids = {}
    with release.EDITION.open(encoding="utf-8") as f:
        for ed, row in enumerate(csv.DictReader(f, delimiter="\t"), 1):
            if row["chapter"] in ("1", "383", "622"):
                edition_ids[ed] = (row["chapter"], row["language"])
    positions = defaultdict(list)
    with gzip.open(provisions.DATA, "rt", encoding="utf-8") as f:
        next(f)
        last = max(edition_ids)
        for line in f:
            ed = int(line.partition("\t")[0])
            if ed in edition_ids:
                cap, lang = edition_ids[ed]
                _, _, _, tag, tid, status, _ = line.rstrip("\n").split("\t")
                if tag == "section" and re.fullmatch(r"s[0-9]+[A-Z]*", tid):
                    if cap == "383" or status == "operational":
                        positions[(cap, lang)].append(tid[1:])
            if ed > last:
                break
    for cap in ("1", "383", "622"):
        en, zh = [positions[cap, lang] for lang in hkel.LANGUAGES]
        if cap == "622":
            targets = {"3", "100", "101", "107"}
            en, zh = ([k for k in seq if k in targets] for seq in [en, zh])
            require(set(en) == targets, "Company name provision missing")
        require(en == zh and len(en) == len(set(en)), f"Check Cap. {cap} addresses")
        sources["Cap" + cap] = en
    return sources


def confirm_articles(directory):
    audit = directory / "complete/audit.json"
    require(current.file_hash(audit) == release.read(release.SOURCES)["audit_sha256"], "Check release")
    for lang, row in ((l, release.read(audit)["chapters"]["383"][l]) for l in hkel.LANGUAGES):
        with zipfile.ZipFile(directory / "raw" / row["archive"]) as z:
            xml = z.read(row["member"])
        require(hashlib.sha256(xml).hexdigest() == row["sha256"], "Check Cap. 383")
        root = hkel.parse_xml(xml, row["filename"])
        s8, = root.findall(".//{*}section[@temporalId='s8']")
        pattern = r"Article\s*([0-9]+)" if lang == "en" else r"第([一二三四五六七八九十]+)條"
        numbers = []
        for heading in s8.findall("{*}crossHeading"):
            if m := re.fullmatch(pattern, scan.inner(heading)):
                numbers.append(int(m[1]) if lang == "en" else basic_law.decode_number(m[1]))
        require(numbers == list(range(1, 24)), f"Unexpected Bill of Rights article headings {lang}")


def combine(world, additions):
    if all(world.get(k, v) == v for k, v in additions.items()):
        yield world | additions


def partition_bounds(g):
    """For sums, also try a balanced partition of each threshold."""
    counts, sums, hints = defaultdict(list), [], defaultdict(list)

    def visit(node):
        op, *values = node
        if op in NUMBERS:
            counts[values[0]].append(values[1])
        elif op == "sumEq":
            sums.append(values)
        elif op in ("both", "either", "neg"):
            for child in values:
                visit(child)

    visit(g)
    for k, thresholds in counts.items():
        hints[k].extend(thresholds)
    for total, parts in sums:
        for n in counts[total]:
            q, r = divmod(n, len(parts))
            for i, k in enumerate(parts):
                hints[k].append(q + (i < r))
    return hints


def probes(key, n):
    """Use actual calendar neighbours for witnesses, including at month boundaries."""
    if not key.endswith("Date"):
        return [n, n-1, n+1, 0]
    day = date(n//10000, n//100%100, n%100)
    return [int((day + timedelta(days=i)).strftime("%Y%m%d")) for i in (0,-1,1)]


def witnesses(g, goal, world, hints=None):
    """Find assignments for a target branch. The Lean and JS evaluators must agree
    on the result independently. Boundary values are arithmetic probes only."""
    op, *args = g
    if hints is None:
        hints = partition_bounds(g)
    if op == "yes" or op == "no":
        if goal == (op == "yes"):
            yield world
    elif op == "fact":
        yield from combine(world, {args[0]: goal})
    elif op == "neg":
        yield from witnesses(args[0], not goal, world, hints)
    elif op in {"both", "either"}:
        if (op == "both") == goal:
            for first in witnesses(args[0], goal, world, hints):
                yield from witnesses(args[1], goal, first, hints)
        else:
            for child in args:
                yield from witnesses(child, goal, world, hints)
    elif op == "sumEq":
        k, parts = args
        missing = [p for p in parts if p not in world]
        known = sum(world.get(p, 0) for p in parts)
        for total in dict.fromkeys([world.get(k), *hints.get(k, []), known, known+1]):
            if total is None:
                continue
            q, rem = divmod(max(0, total-known), max(1, len(missing)))
            for delta in [0, 1]:
                values = {p: q + (i < rem) + delta for i, p in enumerate(missing)}
                if (known + sum(values.values()) == total) == goal:
                    yield from combine(world, {k: total, **values})
    elif op in NUMBERS:
        k, n = args
        for t in dict.fromkeys([world.get(k), *hints.get(k, []), *probes(k,n)]):
            if k == "minuteOfDay" and t is not None and t >= 1440:
                continue
            if t is not None and t >= 0 and {"equalTo": t == n, "atLeast": t >= n, "atMost": t <= n}[op] == goal:
                yield from combine(world, {k: t})
    elif op in FRACTIONS:
        x, y = args[:2]
        p, q = (1, 2) if op == "majority" else args[2:]
        for d in dict.fromkeys([world.get(y), q, 90, 1]):
            if not d:
                continue
            mid = d * p // q
            for n in dict.fromkeys([world.get(x), mid, mid-1, mid+1, d, 0]):
                if n is None or not 0 <= n <= d:
                    continue
                if {"share": n*q >= d*p, "atMostShare": n*q <= d*p, "majority": 2*n > d}[op] == goal:
                    yield from combine(world, {x: n, y: d})


def trials(r):
    """Produce one engaged witness, every single-input omission and perturbation,
    plus isolated samples for outside and exceptions where constructible."""
    guard = ["both", r["trigger"], ["neg", r["exception"]]]
    positive = next(witnesses(guard, True, {}), None)
    if positive is None:
        raise ValueError(f"Unable to exercise {r['book']} {r['article']} {r['slug']}")
    yield positive, "engaged"
    if positive:
        yield {}, ""
    # Vary every written threshold, including ones in disjuncts not needed
    # by the first positive witness. Never prescribe the outcome of these probes.
    for k, values in partition_bounds(guard).items():
        for n in dict.fromkeys(values):
            for near in probes(k, n):
                if near >= 0:
                    yield positive | {k: near}, ""
    if r["book"] == "AnnexIII" and r["article"] == 15 and r["slug"] != "listed":
        for m in (1379, 1380, 1439, 1440):
            yield positive | {"eventDate":20200630, "minuteOfDay":m}, ""
    for k, v in positive.items():
        empty = positive.copy()
        del empty[k]
        if empty:
            yield empty, ""
        alternatives = [not v] if type(v) is bool else [v-1, v+1, 0]
        if k.endswith("Date") and type(v) is int:
            alternatives.extend([*probes(k,v)[1:], 19000229, 20000229, 20261213, 20261301])
        if k == "minuteOfDay":
            alternatives.extend([1379, 1380, 1439, 1440])
        for val in alternatives:
            if val >= 0:
                yield positive | {k: val}, ""
    for expr, goal, expected in [(r["trigger"], False, "outside"),
            (["both", r["trigger"], r["exception"]], True, "excluded")]:
        example = next((w for w in witnesses(expr, goal, {}) if
                       r["book"] != "AnnexIII" or w.get("eventDate", 0) <= 20261212), None)
        if example is not None:
            yield example, expected


def scenario_data(rules):
    cases = []
    for idx, r in enumerate(rules):
        group = {}
        for w, expected in trials(r):
            observation = tuple(sorted(w.items()))
            if expected or observation not in group:
                group[observation] = expected
        for w, target in group.items():
            cases.append((idx, w, target))
    return cases


def check_evaluators(cases):
    encoded = ["\t".join([str(idx), *(k + "=" + str(v).lower() for k, v in w)]) for idx, w, _ in cases]
    data = "\n".join(encoded) + "\n"
    def run(cmd):
        return subprocess.run(cmd, input=data, text=True, capture_output=False, stdout=subprocess.PIPE,
                              cwd=ROOT, check=True).stdout.splitlines()
    lean = run([BINARY, "--batch"])
    js = run(["node", "scripts/rule_trials.cjs"])
    for i, (a, b, (_, _, expected)) in enumerate(zip(lean, js, cases, strict=True)):
        if a != b or expected and a != expected:
            raise ValueError(f"Case {encoded[i]} expected {expected or 'agreement'} but got {a} / {b}")
    print(f"Lean and browser agreed in {len(lean):,} synthetic cases. Outcomes {dict(Counter(lean))}")


def report(rules):
    groups, addresses = validate(rules), source_numbers()
    result = {}
    index = ["book\taddress\treadings\twith_inputs\twithout_inputs\n"]
    for book in BOOKS:
        counts = Counter(key(r) for r in groups[book])
        fixed = Counter(key(r) for r in groups[book] if r["trigger"] == ["yes"] and r["exception"] == ["no"])
        require(set(counts) == set(addresses[book]), f"{book} unmatched identifiers {set(counts)^set(addresses[book])}")
        for k in addresses[book]:
            index.append(f"{book}\t{k}\t{counts[k]}\t{counts[k]-fixed[k]}\t{fixed[k]}\n")
        result[book] = {"readings": sum(counts.values()), "addresses": len(counts),
                        "without_inputs": sum(fixed.values()),
                        "with_inputs": sum(counts.values()) - sum(fixed.values()),
                        "modes": dict(Counter(r["mode"] for r in groups[book]))}
    cases = scenario_data(rules)
    summary = {"release": release.RELEASE, "books": result, "total_readings": len(rules),
               "synthetic_cases": len(cases), "legal_completeness": None,
               "note": "A reading is a conditional interpretation or declaration. One address may have several.",
               "sha256": current.text_hash(json.dumps(rules, sort_keys=True, separators=(",", ":")))}
    return summary, "".join(index), cases


def main():
    p = argparse.ArgumentParser(description=__doc__)
    actions = p.add_mutually_exclusive_group(required=True)
    actions.add_argument("--write", action="store_true")
    actions.add_argument("--verify", action="store_true", help="Use the built Lean binary and Node")
    actions.add_argument("--check", action="store_true", help="Offline replay of the saved projection")
    p.add_argument("--from", type=Path, dest="directory")
    args = p.parse_args()
    if args.directory:
        confirm_articles(args.directory)
    if args.check:
        rules = saved_rules()
    else:
        raw = subprocess.check_output([BINARY, "--json"], text=True, cwd=ROOT).strip()
        rules = json.loads(raw)
        if not args.write:
            require(rules == saved_rules(), "The site differs from the Lean rule lists")
    summary, index, tests = report(rules)
    if args.write:
        current.save(RULES, INTRO + raw + ";\n")
        current.write_json(SUMMARY, summary)
        current.save(INDEX, index)
    else:
        require(summary == release.read(SUMMARY) and index == INDEX.read_text(encoding="utf-8"),
                "Rule summary or section counts differ")
    if args.verify:
        check_evaluators(tests)
    print(f"{len(rules):,} readings aligned with {len(BOOKS)} source inventories.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, KeyError, subprocess.CalledProcessError) as exc:
        sys.exit(f"Rulebook check failed. {exc}")
