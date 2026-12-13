#!/usr/bin/env python3
"""Retain the hierarchy and explicit status of every selected HKLM structural node.

Rows use edition number, local preorder position and structural parent position.
The temporalId is a label, never the unique key. A missing label has an empty field.
"""
from __future__ import annotations

import argparse
from collections import Counter
import gzip
import hashlib
from pathlib import Path
import sys
import tempfile
import urllib.parse

if __package__:
    from . import current, hkel, release, role_scan
else:
    import current
    import hkel
    import release
    import role_scan

ROOT = current.ROOT
DATA = ROOT / "data/provisions_20261207.tsv.gz"
RESULT = ROOT / "results/provisions.json"
HEADER = "edition\tposition\tparent\tkind\ttemporalId\tstatus\tscope\n"
# Within main, retain all these elements as well as any node with an identifier
# or explicit status. Include numbered cells and other parents of a num child.
KINDS = frozenset("""main chapter part division subdivision section subsection paragraph
subparagraph subsubparagraph article schedule annex appendix proviso def item preamble
statutoryNote""".split())
ROUTES = ("unmarked", "operationalPath", "checkStatus", "checkEdition")
STATUS = {"operational", "pending", "repealed", "suspended", "omitted", "expiredSpent",
          "superseded", "other", "-"}


def step(parent, status):
    if parent in ("checkEdition", "checkStatus"):
        return parent
    if status == "-":
        return parent
    return "operationalPath" if status == "operational" else "checkStatus"


def initial(row):
    return ("unmarked" if row["current"] == "true" and row["status"] == "InEffect" and
            row["status_code"] == "1" and row["pencil_marked"] == "false" else "checkEdition")


def walk(root, row, serial):
    """Yield each retained XML element and its row using one shared traversal."""
    mains = root.findall("{*}main")
    if len(mains) != 1:
        raise ValueError(f"Expected one main body in edition {serial}")
    todo = [(mains[0], 0, initial(row))]
    number = 0
    while todo:
        node, parent, scope = todo.pop()
        kind = hkel.local(node.tag)
        if kind in hkel.EXCLUDED_FROM_MAIN:
            continue
        key, status = node.get("temporalId", ""), node.get("status", "-")
        if kind in KINDS or key or status != "-" or any(hkel.local(c.tag) == "num" for c in node):
            if status not in STATUS or not kind.isascii() or not kind.isalpha():
                raise ValueError(f"Unexpected status or kind {kind} {status} in {serial}")
            number += 1
            scope = step(scope, status)
            yield node, (str(serial), str(number), str(parent), kind,
                         urllib.parse.quote(key, safe="._-"), status, scope)
            parent = number
        todo.extend((c, parent, scope) for c in reversed(node))


def project(root, row, serial):
    for _, item in walk(root, row, serial):
        yield item


def extract(directory, output):
    audit_file = directory / "complete/audit.json"
    audit = release.read(audit_file)
    frozen = release.read(release.SOURCES)
    if current.file_hash(audit_file) != frozen["audit_sha256"]:
        raise ValueError("A new audit requires a new, separately reviewed projection")
    digest = hashlib.sha256()
    counts, kinds, statuses = Counter(), Counter(), Counter()
    scopes = {lang: Counter() for lang in hkel.LANGUAGES}
    serial = 0
    with gzip.GzipFile(filename="", mode="wb", fileobj=output, mtime=0, compresslevel=6) as gz:
        gz.write(HEADER.encode())
        digest.update(HEADER.encode())
        for _, editions, docs in role_scan.pairs(directory, audit):
            for lang, root in docs.items():
                serial += 1
                body, status, group = Counter(), Counter(), Counter()
                lines = []
                for item in project(root, editions[lang], serial):
                    body[item[3]] += 1
                    status[item[5]] += 1
                    group[item[6]] += 1
                    lines.append("\t".join(item) + "\n")
                if any(body[tag] != editions[lang]["main_structure"].get(tag, 0) for tag in current.BODY):
                    raise ValueError(f"Main structure differs from audited edition {serial}")
                if body["main"] != 1:
                    raise ValueError(f"More than one main element in {serial}")
                counts.update(group)
                scopes[lang].update(group)
                kinds.update(body)
                statuses.update(status)
                chunk = "".join(lines).encode()
                digest.update(chunk)
                gz.write(chunk)
                if serial % 1000 == 0:
                    current.say(f"Projected {serial:,} editions")
    if serial != frozen["verification"]["xml_verified"]:
        raise ValueError("Incomplete edition traversal")
    return {"release": release.RELEASE, "credit": hkel.CREDIT, "editions": serial,
            "nodes": sum(kinds.values()), "kind": dict(kinds), "recorded_status": dict(statuses),
            "scope": dict(counts), "scope_by_language": scopes, "uncompressed_sha256": digest.hexdigest(),
            "scope_definition": "Metadata screening path through the retained main-body hierarchy only",
            "legal_assessment": "not_performed"}


def inspect(path, summary, *, stream=None):
    if summary["release"] != release.RELEASE or summary["credit"] != hkel.CREDIT:
        raise ValueError("Check release or attribution")
    sha = hashlib.sha256()
    lines = 0
    with gzip.open(path, "rb") as f:
        while chunk := f.read(1024 * 1024):
            if not lines and not chunk.startswith(HEADER.encode()):
                raise ValueError("Unexpected header")
            sha.update(chunk)
            lines += chunk.count(b"\n")
            if stream is not None:
                stream.write(chunk)
    if sha.hexdigest() != summary["uncompressed_sha256"] or lines != summary["nodes"] + 1:
        raise ValueError("Changed hierarchy table or row count")
    expected = release.read(ROOT / "results/release.json")
    if (summary["editions"] != expected["editions"] or summary["kind"]["main"] != summary["editions"]
            or any(sum(summary[k].values()) != summary["nodes"] for k in ["scope", "kind", "recorded_status"])
            or set(summary["scope"]) != set(ROUTES)
            or any(summary["kind"][key] != sum(r["main_structure"][key] for r in expected["languages"].values())
                   for key in current.BODY)):
        raise ValueError("Totals differ from the edition inventory")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", type=Path, dest="directory", help="release folder with raw and complete")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--stream", action="store_true", help="feed the checked table to hkprovisions")
    args = parser.parse_args()
    if args.write and not args.directory:
        parser.error("--write requires --from")
    if args.stream and args.directory:
        parser.error("--stream reads the checked-in data")
    if args.directory:
        with tempfile.TemporaryDirectory(dir=DATA.parent if args.write else None) as temp:
            path = Path(temp) / DATA.name
            with path.open("wb") as f:
                summary = extract(args.directory, f)
            inspect(path, summary)
            if args.write:
                path.replace(DATA)
                current.write_json(RESULT, summary)
            elif release.read(RESULT) != summary:
                raise ValueError("Original XML yields a different hierarchy")
    summary = release.read(RESULT)
    inspect(DATA, summary, stream=sys.stdout.buffer if args.stream else None)
    if not args.stream:
        print(f"{summary['nodes']:,} structural nodes from {summary['editions']:,} XML editions.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, ValueError) as exc:
        sys.exit(str(exc))
