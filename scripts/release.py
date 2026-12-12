#!/usr/bin/env python3
"""Record the dated HKeL run. Reconstruct the exact Lean index offline without the XML."""
from __future__ import annotations

import argparse
from collections import Counter
import csv
import io
import json
from pathlib import Path
import re
import sys

if __package__:
    from . import catalogue, current, hkel
else:
    import catalogue
    import current
    import hkel

ROOT = current.ROOT
RELEASE = "a06088fd2679d2bf48262ac6"
EDITION = ROOT / "data/editions_20261207.tsv"
SOURCES = ROOT / "data/release_20261207.json"
TABLES = ["release-review.tsv", "findings.json", "findings.tsv"]
FIELDS = ["chapter", "language", "type", "principal", "version", "current", "pencil_marked",
          "status", "status_code", "member_match", "sha256", "bytes", "file", "lean_sha256",
          *current.BODY, *current.COLUMNS, "title"]


def dumps(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False, indent=2) + "\n"


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def require(test, message):
    if not test:
        raise ValueError(message)


def extract(directory):
    """Use the audited member map and a successful run, never an in-progress directory."""
    folder = directory / "complete"
    audit, run = read(folder / "audit.json"), read(folder / "verification.json")
    manifest = read(folder / "manifest.json")
    require(audit["group"] == "all" and current.release_id(audit["sources"]) == RELEASE
            and run["release"] == RELEASE, "Expected the dated complete release")
    require(run["status"] == "passed" and run["method"] == "Lean XML round-trip"
            and not run["index_only"] and run["checked"] == run["expected"] == len(manifest) + 1
            and run["xml_verified"] == len(manifest) and 0 <= run["reused"] <= len(manifest)
            and run["toolchain"].startswith("Lean (version 4.36.0,")
            and re.fullmatch("[0-9a-f]{64}", run["library"]), "Require every XML round trip to pass")
    require(current.file_hash(folder / "Index.lean") == run["index_sha256"], "Index has changed")
    require(current.file_hash(folder / "audit.json") == current.text_hash(dumps(audit)),
            "Audit file is not in canonical format")
    for lang in current.LANG:
        src, records = hkel.read_catalogue(directory / "raw", lang, "all")
        require(src == audit["sources"][lang] and set(records) == set(audit["chapters"]),
                "The XML list has changed")
        for name, digest in src["archives"].items():
            path = directory / "raw" / name
            require(path.stat().st_size == src["file_size"][name] and current.file_hash(path) == digest,
                    f"Archive changed {name}")
        for cap, fields in records.items():
            entry = audit["chapters"][cap][lang]
            require(all(entry[k] == v for k, v in fields.items()), f"Listing changed for {cap}")
    out = io.StringIO(newline="")
    writer = csv.DictWriter(out, FIELDS, dialect="excel-tab", lineterminator="\n")
    writer.writeheader()
    for index, ((cap, lang, row), entry) in enumerate(
            zip(current.documents(audit), manifest, strict=True), 1):
        require((entry["chapter"], entry["language"], entry["sha256"], entry["file"])
                == (cap, lang, row["sha256"], f"texts/Doc{index:05}.lean"),
                f"Manifest identity mismatch at row {index}")
        require(current.file_hash(folder / entry["file"]) == entry["lean_sha256"],
                f"Generated Lean changed for {cap} {lang}")
        values = {**row, **entry}
        record = {k: values[k] for k in FIELDS if k in values}
        record.update({k: row["links"].get(k, 0) for k in current.COLUMNS})
        record.update({k: row["main_structure"].get(k, 0) for k in current.BODY})
        require(current.tsv_cell(record["title"]) == record["title"], "Review non-text title")
        writer.writerow(record)
    tables = {"release-review.tsv": folder / "review.tsv", "findings.json": directory / "analysis/findings.json",
              "findings.tsv": directory / "analysis/findings.tsv"}
    require(read(tables["findings.json"])["release"] == RELEASE, "Wrong findings release")
    evidence = {"sources": audit["sources"], "credit": hkel.CREDIT, "release": RELEASE,
                "audit_sha256": current.file_hash(folder / "audit.json"),
                "manifest_sha256": current.file_hash(folder / "manifest.json"),
                "verification": run, "editions_sha256": current.text_hash(out.getvalue()),
                "tables": {k: current.file_hash(p) for k, p in tables.items()}}
    return {EDITION: out.getvalue(), SOURCES: dumps(evidence),
            **{ROOT / "results" / name: p.read_text(encoding="utf-8") for name, p in tables.items()}}


def checked_rows(text):
    reader = csv.DictReader(io.StringIO(text), delimiter="\t")
    require(reader.fieldnames == FIELDS, "Wrong edition fields")
    rows = []
    for i, r in enumerate(reader, 1):
        require(None not in r and all(r.values()), f"Missing or extra field at {i}")
        require(r["file"] == f"texts/Doc{i:05}.lean" and r["language"] in current.LANG,
                "Invalid file mapping")
        require(all(re.fullmatch(r"[a-f0-9]{64}", r[k]) for k in ["sha256", "lean_sha256"]),
                "Invalid source digest")
        require(r["member_match"] == ("instrument_without_cap_prefix" if r["type"] == "I" else "exact"),
                "Unexpected instrument alias")
        for k in [*current.BODY, *current.COLUMNS, "bytes"]:
            require(re.fullmatch("0|[1-9][0-9]{0,9}", r[k]), "Invalid count")
            r[k] = int(r[k])
        require(0 < r["bytes"] <= hkel.MAX_XML and r["type"] in current.KIND, "Invalid edition")
        r["main_structure"] = {k: r[k] for k in current.BODY}
        r["links"] = {k: r[k] for k in current.COLUMNS}
        rows.append(r)
    return rows


def outputs(files):
    meta = json.loads(files[SOURCES])
    require(meta["credit"] == hkel.CREDIT and meta["release"] == RELEASE
            and current.release_id(meta["sources"]) == RELEASE, "Mismatch in attribution or release")
    require(current.text_hash(files[EDITION]) == meta["editions_sha256"], "Changed edition projection")
    for name in TABLES:
        require(current.text_hash(files[ROOT / "results" / name]) == meta["tables"][name],
                f"Review output is stale {name}")
    rows = checked_rows(files[EDITION])
    frozen = catalogue.load()
    inventory = {r["number"]: r for r in catalogue.records(frozen)}
    pairs, languages, titles = {}, {}, {}
    require([(r["chapter"], r["language"]) for r in rows] ==
            [(cap, lang) for cap in sorted(inventory) for lang in current.LANG], "Incomplete edition pairs")
    for r in rows:
        cap, lang = r["chapter"], r["language"]
        require(all(r[k] == inventory[cap][k] for k in FIELDS[2:9]),
                f"Check the two XML lists against English JSON for {cap}")
        pairs.setdefault(cap, {})[lang] = r
        titles.setdefault(cap, []).append(r["title"])
    for lang in current.LANG:
        selected = [r for r in rows if r["language"] == lang]
        links = {k: sum(r[k] for r in selected) for k in current.COLUMNS}
        languages[lang] = {"documents": len(selected), "ref_elements": sum(links.values()),
                           "links": links, "main_structure": {k: sum(r[k] for r in selected) for k in current.BODY}}
    index = current.lean_index({"chapters": pairs, "summary": {"languages": languages}})
    run = meta["verification"]
    total = sum(r["bytes"] for r in rows)
    require(current.text_hash(index) == run["index_sha256"] and run["release"] == RELEASE
            and run["xml_verified"] == len(rows) and run["xml_bytes"] == total
            and run["checked"] == run["expected"] == len(rows) + 1
            and run["status"] == "passed" and not run["index_only"]
            and run["method"] == "Lean XML round-trip", "The recorded run differs from the projection")
    archives = {key: n for source in meta["sources"].values() for key, n in source["file_size"].items()}
    require(len(archives) == 8, "Incomplete archive membership")
    for info in frozen["resources"].values():
        key = info["filename"]
        require(archives[key] == info["bytes"] and
                meta["sources"]["en"]["archives"][key] == info["sha256"], "English ZIP differs")
    summary = {**meta, "identifiers": len(pairs), "editions": len(rows),
               "archives": len(archives), "archive_bytes": sum(archives.values()),
               "member_match": dict(Counter(row["member_match"] for row in rows)),
               "languages": languages, "ref_elements": sum(v["ref_elements"] for v in languages.values()),
               "legal_defect_count": None, "semantic_coverage": "selected rules only"}
    js = ("// Department of Justice via DATA.GOV.HK. See data/release_20261207.json for rights and hashes.\n"
          "window.HK_TITLES = " + json.dumps(titles, ensure_ascii=False, separators=(",", ":")).replace(
              "<", "\\u003c").replace("\u2028","\\u2028").replace("\u2029","\\u2029") + ";\n")
    return {ROOT / "results/release.json": dumps(summary), ROOT / "HKLaw/EditionData.lean": index,
            ROOT / "site/titles.js": js}


def frozen_files():
    return {p: p.read_text(encoding="utf-8") for p in
            [EDITION, SOURCES, *(ROOT / "results" / name for name in TABLES)]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="release folder after findings.py")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    args = parser.parse_args()
    files = extract(args.directory) if args.directory else frozen_files()
    if args.directory and args.check:
        # The same pinned Lean release on another platform and the same files
        # in a warm cache can yield different execution metadata.
        meta = json.loads(files[SOURCES])
        recorded = read(SOURCES)["verification"]
        for key in ("reused", "toolchain", "library"):
            meta["verification"][key] = recorded[key]
        files[SOURCES] = dumps(meta)
    files.update(outputs(files))
    for path, text in files.items():
        if not path.exists() or path.read_bytes() != text.encode("utf-8"):
            if args.write:
                current.save(path, text)
            else:
                raise ValueError(f"Difference in {path.name}")
    print(f"Verified edition projection and Lean index for {RELEASE}.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, ValueError) as exc:
        sys.exit(str(exc))
