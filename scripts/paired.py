#!/usr/bin/env python3
"""Revisit single bilingual label exchanges in the source XML. Never edits legislation."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from contextlib import ExitStack
import csv
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import re
import sys
import zipfile

if __package__:
    from . import current, findings, hkel, scan
else:
    import current
    import findings
    import hkel
    import scan


# Human judgements attach to these exact catalogue digests, sources and signatures only.
RELEASE = "a06088fd2679d2bf48262ac6"
REVIEW = {
    ("290", "s28_1_b", "27A(3)", "27(3)"): (
        "address", "Section 27 ends at (2). Section 27A(3) provides for designation.",
        "Check TC against s.27A(3) and s.28(4)."),
    ("622", "s619_6_b", "481(1)", "483(1)"): (
        "address", "Section 481(1)(b) covers resolutions without a meeting. Section 483(1) concerns sole directors.",
        "Review TC against s.481(1) in specified record (b) only. Retain separate (c) for review in context."),
    ("375", "s2_2_a_1", "(4)", "4"): (
        "level", "Cap.240 s.3(4) concerns service. Section 4 concerns withdrawal.",
        "Check whether TC should read 第3(3)或(4)條 in this notice provision."),
    ("7", "s141_2", "3(b)", "3(a)"): (
        "historical", "The exception for agreements lodged before 1 July 1985 cites Ord.32/1985.",
        "Retrieve the 1985 instrument ss.3 and 28 and the applicable text of Cap.7 s.18 before choosing a branch."),
    ("113", "s11_5", "5(1)", "5(l)"): (
        "glyph", "Section 5 has a grants power in lettered paragraph (l).",
        "Verify EN numeral 1 against lowercase l in the printed source."),
}
for _path in ("s129_3", "s129_4"):
    REVIEW["6", _path, "(1)(i)", "(l)(i)"] = (
        "glyph", "Section 129(1)(i) addresses books and documents.",
        "Verify TC lowercase l against digit 1 in the printed source.")
for _path, _rule in (("s28_1_a_i", "7"), ("s28_2_b_i", "7"), ("s28_2_b_iii", "26")):
    REVIEW["51D", _path, _rule + "(l)(a)", _rule + "(1)(a)"] = (
        "glyph", f"Regulation {_rule}(1)(a) has a numbered subregulation.",
        "Verify EN lowercase l against digit 1 in the printed source.")

# Retain (l) and (1) as distinct, and join spaced parenthetical suffixes only.
TOKEN = re.compile(r"[0-9]+[A-Z]*(?:\s*\([a-zA-Z0-9]+\))*|\([a-zA-Z0-9]+\)(?:\s*\([a-zA-Z0-9]+\))*")


@dataclass
class Scope:
    tag: str
    printed: str
    terms: frozenset[str] | None
    signatures: list[str]
    tokens: Counter


def read_scope(node, printed, definition):
    """Keep surrounding text and tails. Stop at nested numbered nodes as the scanner does."""
    parts, signatures = [], []

    def walk(n):
        if hkel.local(n.tag) == "ref" and not any(n.get(k) for k in ("idref", "href", hkel.XLINK + "href")):
            parsed = scan.point(scan.inner(n))
            if parsed:
                signatures.append(parsed[1])
        parts.append(n.text or "")
        for child in n:
            tag = hkel.local(child.tag)
            if tag in scan.OMIT or tag in scan.LEVELS or tag == "num":
                parts.append(" ")
            else:
                walk(child)
            parts.append(child.tail or "")

    walk(node)
    visible = scan.normal("".join(parts))
    tokens = Counter(t.replace(" ", "") for t in TOKEN.findall(visible))
    terms = None
    if definition is not None:
        terms = frozenset(scan.inner(n).casefold() for n in definition.iter()
                          if hkel.local(n.tag) == "term" and scan.inner(n))
    return Scope(hkel.local(node.tag), printed, terms, signatures, tokens)


def scopes(root, wanted):
    """Identify the printed address independently of the XML key, including (i) versus _1."""
    hits = {}
    stack = [(root, False, "", "", None)]
    while stack:
        node, inside, status, printed, definition = stack.pop()
        tag = hkel.local(node.tag)
        if tag in scan.OMIT:
            continue
        inside = inside or tag == "main"
        if inside:
            if tag == "section":
                status = node.get("status")
            if tag == "def":
                definition = node
            if tag in scan.LEVELS:
                printed = scan.printed_path(tag, node, printed)
                key = node.get("temporalId")
                if key in wanted:
                    if key in hits or status != "operational":
                        raise ValueError(f"Duplicate or non-operational source {key}")
                    hits[key] = read_scope(node, printed, definition)
        stack.extend((child, inside, status, printed, definition) for child in node)
    if missing := set(wanted) - hits.keys():
        raise ValueError(f"Missing source {sorted(missing)}")
    return hits


def route(en: Scope, tc: Scope, a: str, b: str) -> str:
    """Deterministic triage only. Equal token counts do not establish matching legal meanings."""
    if en.tag != tc.tag or findings.same_signal(en.signatures, tc.signatures) != (a, b):
        raise ValueError("The XML does not reproduce the reported exchange")
    if not en.printed or en.printed != tc.printed:
        return "check_address"
    if en.terms is not None or tc.terms is not None:
        if not en.terms or not tc.terms or en.terms != tc.terms:
            return "check_definition"
    if en.tokens == tc.tokens:
        return "same_tokens"
    if all(x in doc.tokens for doc in (en, tc) for x in (a, b)):
        return "both_present"
    return "read_context"


def load_pairs(directory, release):
    path = directory / "analysis"
    summary = json.loads((path / "findings.json").read_text(encoding="utf-8"))
    pairs = defaultdict(dict)
    with (path / "findings.tsv").open(encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f, delimiter="\t"):
            if row["check"] != "paired_label":
                continue
            chapter, source = row["chapter"], row["where"]
            if row["count"] != "1" or row["language"] != "both" or source in pairs[chapter]:
                raise ValueError(f"Invalid exchange at {chapter} {source}")
            pairs[chapter][source] = row["observed"], row["comparison"]
    if (summary["release"] != release or
            sum(map(len, pairs.values())) != summary["checks"].get("paired_label_single_exchange", 0)):
        raise ValueError("Mismatched findings release or count")
    return pairs


def check(directory: Path, triage=False):
    audit = json.loads((directory / "complete/audit.json").read_text(encoding="utf-8"))
    release = current.release_id(audit["sources"])
    if not triage and release != RELEASE:
        raise ValueError("The review applies to a different release. Use --triage for new data.")
    pairs = load_pairs(directory, release)
    raw, stats, rows = directory / "raw", Counter(), {}
    with ExitStack() as stack:
        archives, catalogues = {}, {}
        for lang in hkel.LANGUAGES:
            meta, catalogue = hkel.read_catalogue(raw, lang, "all")
            if meta != audit["sources"][lang] or catalogue.keys() != audit["chapters"].keys():
                raise ValueError(f"Mismatched {lang} catalogue")
            catalogues[lang] = catalogue
            for name, digest in meta["archives"].items():
                f = stack.enter_context((raw / name).open("rb"))
                if hkel.digest_stream(f, hkel.MAX_ZIP) != digest:
                    raise ValueError(f"Wrong ZIP digest for {name}")
                f.seek(0)
                archive = stack.enter_context(zipfile.ZipFile(f))
                archives[name] = archive, hkel.xml_members(archive)
        for cap, cases in pairs.items():
            editions, sides = audit["chapters"][cap], []
            if (not hkel.same_version(*(editions[lang]["version"] for lang in hkel.LANGUAGES))
                    or any(cue in (editions["zh-Hant"]["title"] or "") for cue in findings.CUES)):
                raise ValueError(f"Unaligned versions for {cap}")
            for lang in hkel.LANGUAGES:
                entry = editions[lang]
                if entry["status_code"] != "1" or any(
                        entry[k] != v for k, v in catalogues[lang][cap].items()):
                    raise ValueError(f"Ineligible {cap} {lang} edition")
                archive, index = archives[entry["archive"]]
                filename = entry["filename"]
                if entry["type"] == "I" and filename not in index:
                    filename = filename.removeprefix("cap_")
                member = index[filename]
                if member.filename != entry["member"]:
                    raise ValueError(f"Unexpected XML member for {cap} {lang}")
                with archive.open(member) as stream:
                    data = stream.read(hkel.MAX_XML + 1)
                if len(data) > hkel.MAX_XML or hashlib.sha256(data).hexdigest() != entry["sha256"]:
                    raise ValueError(f"Wrong XML digest for {cap} {lang}")
                sides.append(scopes(hkel.parse_xml(data, filename), cases))
            for source, (a, b) in cases.items():
                en, tc = (side[source] for side in sides)
                key = cap, source, a, b
                bucket = route(en, tc, a, b)
                stats[bucket] += 1
                if triage or key in REVIEW:
                    if not triage and bucket != "read_context":
                        raise ValueError(f"Recheck alignment for {key}")
                    rows[key] = [release, cap, editions["en"]["version"], source, en.printed, tc.printed,
                                 a, b, bucket] + ([] if triage else list(REVIEW[key]))
    if not triage and rows.keys() != REVIEW.keys():
        raise ValueError("Reviewed examples are missing from these findings")
    return list(rows.values()) if triage else [rows[k] for k in REVIEW], stats


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="Release containing raw, complete and analysis")
    parser.add_argument("--triage", action="store_true", help="List all exchanges without curated annotations")
    args = parser.parse_args(argv)
    try:
        rows, stats = check(args.directory, args.triage)
    except (ValueError, OSError, KeyError, zipfile.BadZipFile) as exc:
        parser.error(str(exc))
    print(json.dumps(stats, sort_keys=True), file=sys.stderr)
    writer = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
    writer.writerow(["release", "chapter", "version", "temporalId", "printed_en", "printed_tc",
                     "en", "tc", "triage"] + ([] if args.triage else ["review", "basis", "next_step"]))
    for row in rows:
        writer.writerow([current.tsv_cell(cell) for cell in row])


if __name__ == "__main__":
    main()
