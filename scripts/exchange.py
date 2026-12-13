#!/usr/bin/env python3
"""Recover and verify numeric HKLM label sequences for the dated paired-label findings."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import hashlib
import json
from pathlib import Path
import re
import sys
import zipfile

if __package__:
    from . import current, hkel, release, scan
else:
    import current
    import hkel
    import release
    import scan


require = release.require
TABLE = current.ROOT / "results/findings.tsv"
DATA = current.ROOT / "data/exchange_20261207.json"
LEAN = current.ROOT / "HKLaw/ExchangeData.lean"
LANGS = hkel.LANGUAGES
COUNT = 471
LABELS = 1197
FRAGMENTS_SHA256 = "00f8da15a26baf943964dd6fa11fac23918ba39d939e9f5eefaf44e866e6312d"
SAFE_LABEL = re.compile(r"[A-Za-z0-9()第條款 \t\n\r]{1,120}")
ROW_FIELDS = {"chapter", "version", "temporalId", "level", "en_sha256", "tc_sha256",
              "en", "tc", "observed", "comparison"}


def pinned():
    """Use only the reviewed table and the original XML byte index."""
    meta = release.read(release.SOURCES)
    require(meta["release"] == release.RELEASE == current.release_id(meta["sources"])
            and current.file_hash(TABLE) == meta["tables"]["findings.tsv"]
            and current.file_hash(release.EDITION) == meta["editions_sha256"],
            "Changed release, edition index or findings")
    rows = release.checked_rows(release.EDITION.read_text(encoding="utf-8"))
    editions = {(row["chapter"], row["language"]): row for row in rows}
    expected = {}
    with TABLE.open(encoding="utf-8", newline="") as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            if row["check"] != "paired_label":
                continue
            cap, key = row["chapter"], row["where"]
            require(row["language"] == "both" and row["count"] == "1"
                    and (cap, key) not in expected and scan.ADDRESS.fullmatch(key)
                    and re.fullmatch(r"A?[0-9]+[A-Z]{0,2}", cap), f"Invalid paired row {cap} {key}")
            en, tc = (editions[cap, lang] for lang in LANGS)
            require(all(x["current"] == "true" and x["status_code"] == "1" for x in (en, tc))
                    and en["version"] == tc["version"], f"Unaligned editions for {cap}")
            expected[cap, key] = {
                "chapter": cap, "version": en["version"], "temporalId": key,
                "en_sha256": en["sha256"], "tc_sha256": tc["sha256"],
                "observed": row["observed"], "comparison": row["comparison"],
            }
    require(len(expected) == COUNT, "Wrong number of paired findings")
    return meta, editions, expected


def extract(root, wanted):
    """Revisit the source tree in document order without consuming scanner results.

    A nested numbered node changes scope. No link resolution, text-tail
    concatenation or source-order alignment across languages takes place.
    """
    main = root.findall("{*}main")
    require(len(main) == 1, "Expected one main body")
    hits = {}
    stack = [(main[0], "", "", "")]
    while stack:
        node, section, status, key = stack.pop()
        tag = hkel.local(node.tag)
        if tag in scan.OMIT:
            continue
        if tag in scan.LEVELS:
            key = node.get("temporalId", "")
            if tag == "section":
                section, status = key, node.get("status")
            if key in wanted:
                require(key not in hits and status == "operational"
                        and key.split("_", 1)[0] == section and scan.SECTION.fullmatch(section),
                        f"Duplicate, misplaced or non-operational source {key}")
                hits[key] = (tag, [])
        if tag == "ref" and key in hits and not node.get("idref"):
            href = (node.get("href") or node.get(hkel.XLINK + "href") or "").strip()
            if not href:
                label = "".join(node.itertext())
                if scan.point(label):
                    hits[key][1].append(label)
        stack.extend((child, section, status, key) for child in reversed(node))
    require(hits.keys() == set(wanted), "Missing numbered source")
    return hits


def replay(directory, meta, editions, expected):
    """Bind every fragment to its catalogue, ZIP member, XML bytes and numbered scope."""
    raw = directory / "raw"
    wanted = defaultdict(set)
    for cap, key in expected:
        wanted[cap].add(key)
    selected = {}
    for lang in LANGS:
        src, catalogue = hkel.read_catalogue(raw, lang, "all")
        require(src == meta["sources"][lang], f"Wrong {lang} catalogue")
        groups = defaultdict(list)
        for cap in wanted:
            groups[catalogue[cap]["archive"]].append(cap)
        for name, chapters in sorted(groups.items()):
            with (raw / name).open("rb") as stream:
                require(hkel.digest_stream(stream, hkel.MAX_ZIP) == src["archives"][name],
                        f"Wrong archive digest for {name}")
                stream.seek(0)
                with zipfile.ZipFile(stream) as archive:
                    members = hkel.xml_members(archive)
                    for cap in chapters:
                        edition, record = editions[cap, lang], catalogue[cap]
                        filename = record["filename"]
                        if edition["member_match"] == "instrument_without_cap_prefix":
                            filename = filename.removeprefix("cap_")
                        member = members[filename]
                        require(record["version"] == edition["version"]
                                and record["status_code"] == "1"
                                and member.file_size == edition["bytes"], f"Wrong member {cap} {lang}")
                        xml = archive.read(member)
                        require(hashlib.sha256(xml).hexdigest() == edition["sha256"],
                                f"Wrong XML digest for {cap} {lang}")
                        selected[cap, lang] = extract(hkel.parse_xml(xml, member.filename), wanted[cap])
    rows = []
    for (cap, key), identity in expected.items():
        (level, en), (parallel, tc) = (selected[cap, lang][key] for lang in LANGS)
        require(level == parallel, f"Different node types at {cap} {key}")
        rows.append({**identity, "level": level, "en": en, "tc": tc})
    return {"release": release.RELEASE, "rows": rows}


def signatures(labels):
    """Independent arithmetic using the scanner's point-selection grammar."""
    require(type(labels) is list and 0 < len(labels) <= LABELS, "Empty or oversized scope")
    counts = Counter()
    for label in labels:
        require(isinstance(label, str) and SAFE_LABEL.fullmatch(label), "Invalid label characters")
        parsed = scan.point(label)
        require(parsed is not None, "Non-numeric reference fragment")
        counts[parsed[1]] += 1
    return counts


def validate_row(row, identity):
    require(isinstance(row, dict) and row.keys() == ROW_FIELDS and row["level"] in scan.LEVELS
            and all(row[field] == value for field, value in identity.items()), "Wrong evidence identity")
    en, tc = signatures(row["en"]), signatures(row["tc"])
    require(en - tc == Counter([row["observed"]]) and tc - en == Counter([row["comparison"]]),
            f"Not the recorded single exchange at {row['chapter']} {row['temporalId']}")


def validate(data, expected):
    require(isinstance(data, dict) and data.keys() == {"release", "rows"}
            and data["release"] == release.RELEASE and type(data["rows"]) is list
            and len(data["rows"]) == len(expected) == COUNT, "Incomplete or incorrect exchange data")
    for row, identity in zip(data["rows"], expected.values(), strict=True):
        validate_row(row, identity)
    require(all(sum(len(r[k]) for r in data["rows"]) == LABELS for k in ("en", "tc")),
            "Fragment totals have changed")


def render(data):
    """One JSON object per line within the array keeps raw whitespace escaped."""
    lines = [json.dumps(row, ensure_ascii=False) for row in data["rows"]]
    return '{"release": "' + data["release"] + '", "rows": [\n' + ",\n".join(lines) + "\n]}\n"


def lean(rows):
    """Each witness carries a proof, including for the largest reordered lists."""
    lines = ["import HKLaw.Exchange", "",
             "-- Generated by scripts/exchange.py from data/exchange_20261207.json.",
             "-- Department of Justice, HKeL via DATA.GOV.HK. Source rights remain with the providers.",
             "namespace HKLaw.Exchange.Snapshot", "",
             "set_option maxRecDepth 8192", "set_option maxHeartbeats 16000000", ""]
    names = []
    for row in rows:
        name = "cap" + row["chapter"] + "_" + row["temporalId"]
        names.append(name)
        lines.append(f"def {name} : Witness where")
        for field in ("chapter", "version", "temporalId", "level", "en", "tc", "observed", "comparison"):
            lines.append("  " + field + " := " + json.dumps(row[field], ensure_ascii=False))
        lines += ["  checked := by decide +kernel", ""]
    lines += ["def witnesses : List Witness := [",
              ",\n".join("  " + ", ".join(names[i:i+5]) for i in range(0, len(names), 5)) + "]", "",
              "theorem totals :",
              f"    witnesses.length = {COUNT} ∧",
              f"    (witnesses.map (·.en.length)).sum = {LABELS} ∧",
              f"    (witnesses.map (·.tc.length)).sum = {LABELS} := by decide +kernel",
              "", "end HKLaw.Exchange.Snapshot", ""]
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Release directory containing raw/")
    parser.add_argument("--check", action="store_true", help="Compare without writing")
    args = parser.parse_args(argv)
    if not args.directory and not args.check:
        parser.error("Use --from DIRECTORY to regenerate, or --check for the offline evidence check")
    try:
        meta, editions, expected = pinned()
        data = replay(args.directory, meta, editions, expected) if args.directory else release.read(DATA)
        validate(data, expected)
        encoded = render(data)
        require(current.text_hash(encoded) == FRAGMENTS_SHA256, "Changed fragment digest")
        files = [(DATA, encoded), (LEAN, lean(data["rows"]))]
        for path, text in files:
            if args.check:
                require(path.read_bytes() == text.encode("utf-8"), f"Stale file {path.name}")
            else:
                path.write_bytes(text.encode("utf-8"))
        source = "verified XML" if args.directory else "frozen evidence"
        print(f"Paired labels from {source} · {COUNT} scopes · {LABELS} labels per language")
    except (OSError, ValueError, KeyError, TypeError, zipfile.BadZipFile) as error:
        print(f"Exchange check failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
