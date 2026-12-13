#!/usr/bin/env python3
"""Dated chapter and section coverage for models with machine-readable addresses.

A tally of evidence is never a percentage of legal meaning. A 0 in the reader
column concerns one list of models. Other HKLaw modules have their own scopes.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
import io
import json
import re
import sys

if __package__:
    from . import current, fines, hkel, norms, provisions, release, rulebook
else:
    import current
    import fines
    import hkel
    import norms
    import provisions
    import release
    import rulebook

ROOT = current.ROOT
TABLE = ROOT / "results/coverage.tsv"
SUMMARY = ROOT / "results/coverage.json"
ASYMMETRIES = ROOT / "results/coverage-unpaired.tsv"
SECTIONS = ROOT / "data/sections_20261207.tsv.gz"
SITE = ROOT / "site/coverage-data.js"
SCOPE = "Only the named data sets are counted. A section can have models in several columns. All legal completeness claims remain open."
BOOK_ID = {"BL":"A101", "AnnexI":"A118A", "AnnexII":"A118B", "BOR":"383"}
ANNEX_III = ["A101"] * 6 + ["A102"] * 5 + ["A103", "A109", "A116", "A117"]
# The removed order (index 3) is counted under the deleting decision.
ANNEX_III[2] = "A102"
NUMBER = re.compile(r"s[0-9]+[A-Z]{0,5}")
STRUCTURE = {"main", "chapter", "part", "division", "subdivision"}
EN, TC = hkel.LANGUAGES
require = release.require
METRICS = ("reader", "patterns", "fine_mentions", "appointments", "company_clauses", "reference_cues")
HEAD = ["chapter", "type", "version", "status", "status_code", "pencil_marked", "edition_en", "edition_tc",
        "main_en", "main_tc", "paired_main", "paired_with_reader", "paired_without_reader", "caution_sections",
        *METRICS]
SECTION_HEAD = ["chapter", "section", "position_en", "position_tc", "caution", *METRICS]


def tsv(path):
    with path.open(encoding="utf-8") as f:
        yield from csv.DictReader(f, delimiter="\t")


def reader_key(book, address):
    if book in {"BL", "AnnexI", "AnnexII"}:
        return BOOK_ID[book], ""
    if book == "AnnexIII":
        i = int(address)
        require(1 <= i <= len(ANNEX_III), "Unknown project index for Annex III")
        return ANNEX_III[i-1], ""
    if book == "BOR":
        return "383", "s8"
    require(bool(re.fullmatch(r"Cap[0-9]+", book)), "Unknown reader family")
    return book[3:], "s"+address


def signals():
    """Index the printed references separately from the operational XML sample."""
    by_cap = defaultdict(Counter)
    def add(cap, key, field, count=1):
        require(key == "" or NUMBER.fullmatch(key), f"Unrecognised section key {cap}/{key}")
        by_cap[cap][key, field] += count
    for r in tsv(rulebook.INDEX):
        add(*reader_key(r["book"], r["address"]), "reader", int(r["readings"]))
    for name, path, target in [
            ("reference_cues", ROOT / "results/role-evidence.tsv", "source"),
            ("fine_mentions", fines.TABLE, "source"),
            ("appointments", ROOT / "data/appointments_20261207.tsv", "printed"),
            ("company_clauses", ROOT / "data/corporate_20261207.tsv", "source")]:
        for r in tsv(path):
            if name != "company_clauses" or r["en"] == r[TC] == "match":
                add(r["chapter"], r[target].partition("_")[0], name)
    return by_cap


def editions():
    items = list(tsv(release.EDITION))
    require(len(items) % 2 == 0, "Missing paired XML")
    seen = set()
    for i in range(0, len(items), 2):
        a, b = items[i:i+2]
        require(all(a[k] == b[k] for k in ("chapter", "type", "version", "status", "status_code",
                                           "current", "pencil_marked")), "Inconsistent catalogue pair")
        require(a["chapter"] not in seen and (a["language"], b["language"]) == (EN, TC),
                "Duplicated chapter or swapped language")
        seen.add(a["chapter"])
        yield i+1, a, b


def main_sections(nodes, eligible):
    """Main-body paths must exclude schedules and all non-standard parents.
    Reuse of an XML section label in a second main section blocks the key.
    The printed section path must independently match the XML label.
    """
    parent_ok = [True]
    seen = Counter()
    positions = {}
    for pos, parent, tag, key, mark, scope, path, route in nodes:
        require(pos == len(parent_ok) and 0 <= parent < pos, "Broken hierarchy")
        ok = parent_ok[parent]
        parent_ok.append(ok and tag in STRUCTURE)
        if eligible and ok and tag == "section" and NUMBER.fullmatch(key):
            seen[key] += 1
            if scope == "operationalPath" and mark == "operational" and path == key:
                positions[key] = (pos, route == "caution")
    return {k: x for k, x in positions.items() if seen[k] == 1}


def other_side(nodes, key, title):
    """Explain why a structural key is unavailable without deciding its meaning."""
    if any(cue in title for cue in ("只有英文文本", "只有英文本")):
        return "title_indicates_english_only"
    hits = [r for r in nodes if r[2] == "section" and r[3] == key]
    if not hits:
        return "label_absent"
    if len(hits) > 1:
        return "reused_xml_label"
    _, _, _, _, status, scope, path, _ = hits[0]
    if status != "operational" or scope != "operationalPath":
        return "check_status"
    return "check_printed_label" if path != key else "check_enclosing_scope"


def inventories(ns, ps):
    sums = (hashlib.sha256(norms.HEADER.encode()), hashlib.sha256(provisions.HEADER.encode()))
    require(ns.readline() == norms.HEADER and ps.readline() == provisions.HEADER, "Bad source header")
    previous, nodes, ready = 1, [], {}
    for line, record in zip(ns, ps, strict=True):
        sums[0].update(line.encode())
        sums[1].update(record.encode())
        e, i, path, route, form, days, age = line.rstrip("\n").split("\t")
        ed, pos, parent, kind, key, status, scope = record.rstrip("\n").split("\t")
        require((ed, pos) == (e, i), "Operand and source positions differ")
        if int(ed) != previous:
            require(int(ed) == previous + 1 and nodes, "Nonconsecutive editions")
            yield previous, nodes, ready
            previous, nodes, ready = int(ed), [], {}
        nodes.append((int(pos), int(parent), kind, key, status, scope, path, route))
        if route == "ready":
            require(path not in ready, "Ambiguous printed path")
            ready[path] = (form, days, age)
    if nodes:
        yield previous, nodes, ready
    for digest, file in zip(sums, (norms.REPORT, provisions.RESULT)):
        require(release.read(file)["uncompressed_sha256"] == digest.hexdigest(), "Crosswalk input changed")


def join_patterns(left, right, amounts):
    for key in left.keys() & right.keys():
        if any(x == y and x != missing for x, y, missing in zip(left[key], right[key], ("-", "0", "-"), strict=True)):
            amounts[re.split("[@_]", key, maxsplit=1)[0], "patterns"] += 1


def encode(values):
    return "\t".join(map(str, values)) + "\n"


def generate():
    inputs = signals()
    reg = {}
    rows, sections = [encode(HEAD)], [encode(SECTION_HEAD)]
    exceptions = ["chapter\tsection\tside_passing_screen\tposition\tother_side_review\n"]
    reasons = Counter()
    totals, chapters, paired = Counter(), Counter(), Counter()
    sample = release.read(norms.REPORT)
    with gzip.open(norms.DATA, "rt", encoding="utf-8") as ns, gzip.open(provisions.DATA, "rt", encoding="utf-8") as ps:
        inv = inventories(ns, ps)
        for ed, entry, tc in editions():
            cap = entry["chapter"]
            active = entry["type"] in {"O", "S"} and provisions.initial(entry) != "checkEdition"
            le, en_nodes, left = next(inv, (0,[],{}))
            te, tc_nodes, right = next(inv, (0,[],{}))
            require((le, te) == (ed, ed+1), "Missing edition of "+cap)
            main_en, main_tc = main_sections(en_nodes, active), main_sections(tc_nodes, active)
            for k in sorted(main_en.keys() ^ main_tc.keys()):
                if k in main_en:
                    side, pos, reason = EN, main_en[k][0], other_side(tc_nodes, k, tc["title"])
                else:
                    side, pos, reason = TC, main_tc[k][0], other_side(en_nodes, k, entry["title"])
                reasons[reason] += 1
                exceptions.append(encode([cap, k, side, pos, reason]))
            amounts = inputs.pop(cap, Counter())
            join_patterns(left, right, amounts)
            metrics = Counter()
            for (k, field), number in amounts.items():
                metrics[field] += number
            pairs = [k for k in main_en if k in main_tc]
            warnings = sum(main_en[k][1] or main_tc[k][1] for k in pairs)
            reads = sum(bool(amounts[k,"reader"]) for k in pairs)
            for k in pairs:
                flag = int(main_en[k][1] or main_tc[k][1])
                require(not flag or not amounts[k,"patterns"], "Editorial warning was bypassed")
                sections.append(encode([cap, k, main_en[k][0], main_tc[k][0], flag,
                                        *(amounts[k,m] for m in METRICS)]))
                for m in METRICS:
                    paired[m] += int(amounts[k,m] > 0)
            row = [entry[k] for k in ("chapter","type")] + [entry["version"][:10], entry["status"],
                   entry["status_code"], entry["pencil_marked"], ed, ed+1, len(main_en), len(main_tc),
                   len(pairs), reads, len(pairs)-reads, warnings, *(metrics[m] for m in METRICS)]
            rows.append(encode(row))
            reg[cap] = row[10:]
            for label, value in zip(HEAD[8:], row[8:], strict=True):
                totals[label] += value
                if value:
                    chapters[label] += 1
        require(next(inv, None) is None and not inputs, "Unmatched edition or evidence")
    require(len(reg) == sample["chapter_pairs"] and totals["paired_main"] == len(sections)-1,
            "Lost chapter or section")
    ref = release.read(ROOT / "results/role-scan.json")
    for label, count in [
        ("patterns", sample["matched"]["unions"]),
        ("reader", release.read(rulebook.SUMMARY)["total_readings"]),
        ("fine_mentions", release.read(ROOT / "results/fines.json")["paired_mentions"]),
        ("company_clauses", release.read(ROOT / "results/corporate.json")["clauses"]),
        ("appointments", release.read(ROOT / "results/appointments.json")["paired_blocks"]),
        ("reference_cues", sum(ref["bilingual_cues"].values()))]:
        require(totals[label] == count, f"Total disagrees with evidence for {label}")
    require(totals["main_en"] + totals["main_tc"] == 2*totals["paired_main"] + sum(reasons.values()),
            "Unpaired section count mismatch")
    table, detailed, mismatches = "".join(rows), "".join(sections), "".join(exceptions)
    summary = {"release":release.RELEASE, "credit":hkel.CREDIT, "identifiers":len(reg),
               "table_sha256":current.text_hash(table), "sections_uncompressed_sha256":current.text_hash(detailed),
               "totals":dict(totals), "identifiers_with_evidence":dict(chapters),
               "paired_main_sections_with_evidence":dict(paired),
               "unpaired":dict(reasons), "unpaired_sha256":current.text_hash(mismatches),
               "legal_completeness":None, "note":SCOPE}
    obj = {"columns":HEAD[10:], "rows":reg}
    js = "window.HK_COVERAGE = " + json.dumps(obj, separators=(",",":")) + ";\n"
    return summary, table, detailed, js, mismatches


def show(cap, gaps):
    lines = TABLE.read_text(encoding="utf8")
    summary = release.read(SUMMARY)
    require(current.text_hash(lines) == summary["table_sha256"], "Wrong chapter index")
    matches = [x for x in csv.DictReader(io.StringIO(lines), delimiter="\t") if x["chapter"] == cap]
    require(len(matches) == 1, f"Expected a unique catalogue entry for {cap}")
    row, = matches
    print(hkel.CREDIT)
    print(SCOPE)
    print(encode(HEAD).strip())
    print(encode(row.values()).strip())
    raw = gzip.decompress(SECTIONS.read_bytes())
    require(hashlib.sha256(raw).hexdigest() == summary["sections_uncompressed_sha256"], "Wrong section index")
    print(encode(SECTION_HEAD).strip())
    for s in csv.DictReader(io.StringIO(raw.decode("utf8")), delimiter="\t"):
        if s["chapter"] == cap and (not gaps or s["reader"] == "0"):
            print(encode(s.values()).strip())


def main():
    p = argparse.ArgumentParser(description=__doc__)
    mode = p.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write",action="store_true")
    mode.add_argument("--check",action="store_true")
    mode.add_argument("--chapter",metavar="ID")
    p.add_argument("--gaps",action="store_true",help="Only paired sections without a reader entry")
    args = p.parse_args()
    if args.gaps and not args.chapter:
        p.error("--gaps requires --chapter")
    if args.chapter:
        show(args.chapter, args.gaps)
        return
    summary, table, sections, js, unmatched = generate()
    if args.write:
        current.write_json(SUMMARY, summary)
        current.save(TABLE, table)
        current.save(SITE, js)
        current.save(ASYMMETRIES, unmatched)
        with SECTIONS.open("wb") as raw, gzip.GzipFile(filename="", mode="wb", fileobj=raw, mtime=0) as f:
            f.write(sections.encode())
    else:
        require(release.read(SUMMARY) == summary and TABLE.read_text(encoding="utf8") == table
                and gzip.decompress(SECTIONS.read_bytes()) == sections.encode()
                and ASYMMETRIES.read_text(encoding="utf8") == unmatched
                and SITE.read_text(encoding="utf8") == js, "Coverage artifacts differ")
    print(f"{summary['identifiers']:,} chapters and instruments, {summary['totals']['paired_main']:,} paired main sections.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, KeyError) as e:
        sys.exit(f"Coverage check failed. {e}")
